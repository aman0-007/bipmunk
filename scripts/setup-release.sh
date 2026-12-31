#!/usr/bin/env bash
# Makes the signing key of the app and gives it to GitHub, so that every release is signed with the
# same key. Android only installs an update over an app that was signed with the same key.
#
#   ./scripts/setup-release.sh https://api.example.com
#
# Running it again keeps the key and only sends the settings again. Works in Git Bash on Windows too.
set -euo pipefail

folder="${BIPMUNK_KEY_FOLDER:-$HOME/bipmunk-key}"
api_url="${1:-}"

if [ -n "$api_url" ] && [[ "$api_url" != https://* ]]; then
  echo "The address of the API must start with https://" >&2
  exit 1
fi
command -v openssl > /dev/null || { echo "Install openssl first." >&2; exit 1; }
cd "$(dirname "$0")/.."

umask 077
mkdir -p "$folder"
if [ -s "$folder/release.jks" ]; then
  echo "Using the key that is already in $folder"
else
  password=$(openssl rand -hex 24)
  # Git Bash would turn /CN=bipmunk into a Windows path.
  pem=$(MSYS2_ARG_CONV_EXCL='/CN=' openssl req -x509 -newkey rsa:2048 -nodes -days 10000 \
    -subj '/CN=bipmunk' -keyout - -out - 2> /dev/null)
  key=$(openssl pkcs12 -export -name bipmunk -passout "file:"<(printf '%s' "$password") <<< "$pem" \
    | openssl base64 -A)
  printf '%s' "$password" > "$folder/password.txt"
  printf '%s' "$key" > "$folder/release.base64.txt"
  openssl base64 -d -A -in "$folder/release.base64.txt" -out "$folder/release.jks"
  echo "Made a new key in $folder"
fi

if command -v gh > /dev/null && gh auth status > /dev/null 2>&1; then
  gh secret set ANDROID_KEYSTORE < "$folder/release.base64.txt"
  gh secret set ANDROID_KEYSTORE_PASSWORD < "$folder/password.txt"
  if [ -n "$api_url" ]; then
    gh variable set API_URL --body "${api_url%/}"
    gh workflow run release.yml --ref main
    echo "All set. GitHub is building the app now: gh run watch"
  else
    echo "The key is set. Run this again with the address of your API to get the first release."
  fi
else
  cat << END

The GitHub command line tool is not signed in, so add these by hand in the repository under
Settings, Secrets and variables, Actions:

  Secret    ANDROID_KEYSTORE           everything in $folder/release.base64.txt
  Secret    ANDROID_KEYSTORE_PASSWORD  everything in $folder/password.txt
  Variable  API_URL                    ${api_url:-the address of your API, with https}

Then open Actions, Release the app, Run workflow.
END
fi

echo
echo "Keep a copy of $folder somewhere safe, and never put it in git."
echo "Without it, nobody can update the app on phones that already have it."
