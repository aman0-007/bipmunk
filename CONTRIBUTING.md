# Contributing

Thank you for helping. Bug reports, ideas, fixes and better wording are all welcome.

**Very welcome:** how well passes by sound work between your phones, and which models they are.

## Report a bug or share an idea

[Open an issue](https://github.com/aman0-007/swiftscan/issues/new). For a bug, say what you did, what you
expected and what happened, with your phone model and Android version. **Leave out passwords, exit passes
and other people's data.**

Found a security problem? Please use the
[private report form](https://github.com/aman0-007/swiftscan/security/advisories/new). If it is not there,
open an issue that only says you found one, without the details.

## Change something

For anything larger than a small fix, open an issue first, so you do not spend time on something that
will not fit.

1. Fork the repository and make a branch from `main`.
2. Set it up as in [Get started](README.md#get-started).
3. Make the change. Add a test if it fixes a bug or adds a rule.
4. Run the checks for the part you changed:

   ```sh
   # The app
   dart format --page-width 100 lib test
   flutter analyze
   flutter test

   # The website
   cd website
   npm run lint
   npm run build
   ```

5. Open a pull request that says what changes for the person using bipmunk. Add a picture if a screen
   looks different.

GitHub runs the same checks again.

## Good to know

- **Keep it small.** One change in each pull request, and no new package when a few lines will do.
- **The API** lives in [swiftscan_api](https://github.com/aman0-007/swiftscan_api). The app never decides
  whether something is paid or a pass is valid. The API does.
- **Look and wording:** use the colours in `lib/ui/theme.dart` and `website/src/index.css`. Write in plain
  words, and check light, dark and large text.
- **Releases** are made by GitHub when a change to the app reaches `main`. There is nothing to do by hand.

Your work is shared under the same [MIT licence](LICENSE) as the rest. The name, the logo and the
chipmunks [are not part of it](NOTICE.md).
