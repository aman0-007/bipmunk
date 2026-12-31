import React from 'react';
import { Download } from 'lucide-react';
import { Release } from '../hooks/useRelease';
import { buttonClass } from './ui';

const APP_ID = 'com.bipmunk.app';

/** Opens the app when it is installed, and otherwise comes back to the download. */
export const openAppUrl = () => {
  const fallback = encodeURIComponent(`${window.location.origin}${window.location.pathname}#download`);
  return `intent://open#Intent;scheme=bipmunk;package=${APP_ID};S.browser_fallback_url=${fallback};end`;
};

export const DownloadButton: React.FC<{ release: Release | null | undefined }> = ({ release }) => {
  const isAndroid = /android/i.test(navigator.userAgent);

  if (release === null) {
    return (
      <p className="inline-flex min-h-14 items-center rounded-2xl bg-surface px-6 font-semibold">
        The Android app is coming soon
      </p>
    );
  }
  return (
    <div>
      <div className="flex flex-wrap gap-x-2 gap-y-1.5">
        <a
          href={release?.url}
          aria-disabled={!release}
          className={buttonClass('main', 'w-full px-8! sm:w-auto')}
        >
          <Download className="size-5" aria-hidden="true" />
          Download for Android
        </a>
        {isAndroid && release && (
          <a href={openAppUrl()} className={buttonClass('quiet', 'w-full sm:w-auto')}>
            I have it, open the app
          </a>
        )}
      </div>
      <p className="mt-2.5 min-h-6 text-[15px] text-muted">
        {release?.version && `Version ${release.version}, ${release.megabytes} MB`}
      </p>
    </div>
  );
};
