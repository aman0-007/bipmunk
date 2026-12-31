import { useEffect, useState } from 'react';

const REPO = import.meta.env.VITE_APP_REPO || 'aman0-007/bipmunk';

export interface Release {
  url: string;
  /** Such as 1.2.0. Missing when GitHub could not be asked. */
  version?: string;
  megabytes?: number;
}

interface GitHubRelease {
  tag_name: string;
  assets: { name: string; size: number; browser_download_url: string }[];
}

/** Known when the site was built after a release. See .github/workflows/website.yml. */
const BUILT_WITH: Release | undefined = import.meta.env.VITE_APP_URL
  ? {
      url: import.meta.env.VITE_APP_URL,
      version: import.meta.env.VITE_APP_VERSION,
      megabytes: Number(import.meta.env.VITE_APP_MEGABYTES),
    }
  : undefined;

/** The newest Android app on GitHub: undefined while looking, null when there is none yet. */
export function useRelease(): Release | null | undefined {
  const [release, setRelease] = useState<Release | null | undefined>(BUILT_WITH);

  useEffect(() => {
    if (BUILT_WITH) return;
    let isActive = true;
    const load = async (): Promise<Release | null> => {
      const response = await fetch(`https://api.github.com/repos/${REPO}/releases/latest`);
      if (response.status === 404) return null;
      if (!response.ok) throw new Error(`GitHub answered ${response.status}`);
      const { tag_name, assets } = (await response.json()) as GitHubRelease;
      const apk = assets.find(({ name }) => name.endsWith('.apk'));
      return apk
        ? {
            url: apk.browser_download_url,
            version: tag_name.replace(/^v/, ''),
            megabytes: Math.round(apk.size / 1_000_000),
          }
        : null;
    };
    load()
      // GitHub limits how often it can be asked. Its own page still has the download.
      .catch(() => ({ url: `https://github.com/${REPO}/releases/latest` }))
      .then((result) => isActive && setRelease(result));
    return () => {
      isActive = false;
    };
  }, []);

  return release;
}
