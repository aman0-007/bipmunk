import React from 'react';

const Mark: React.FC<{ className?: string }> = ({ className }) => (
  <svg viewBox="-1 -1 79 98" className={className} aria-hidden="true">
    <g fill="currentColor">
      <rect width="7" height="96" rx="3.5" />
      <path d="M24 0a9 9 0 0 1 9 9V65H15V9a9 9 0 0 1 9-9z" />
      <circle cx="46" cy="65" r="31" />
    </g>
    <circle cx="54" cy="58" r="6.5" className="fill-lime dark:fill-surface" />
  </svg>
);

export const AppIcon: React.FC<{ size: number }> = ({ size }) => (
  <span
    className="grid shrink-0 place-items-center bg-lime text-onlime dark:bg-surface dark:text-lime"
    style={{ width: size, height: size, borderRadius: size * 0.24 }}
  >
    <Mark className="h-[55%]" />
  </span>
);

export const Wordmark: React.FC = () => (
  <span className="flex items-center gap-2.5 font-brand text-2xl leading-none font-bold tracking-[-0.03em]">
    <AppIcon size={36} />
    bipmunk
  </span>
);
