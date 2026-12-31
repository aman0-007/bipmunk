import React from 'react';

const Mark: React.FC<{ className?: string }> = ({ className }) => (
  <svg viewBox="-1 -1 79 98" className={className} aria-hidden="true">
    <g fill="currentColor">
      <rect width="7" height="96" rx="3.5" />
      <path d="M24 0a9 9 0 0 1 9 9V65H15V9a9 9 0 0 1 9-9z" />
      <circle cx="46" cy="65" r="31" />
    </g>
    <circle cx="54" cy="58" r="6.5" className="fill-lime" />
  </svg>
);

export const AppIcon: React.FC<{ size: number }> = ({ size }) => (
  <span
    className="grid shrink-0 place-items-center bg-lime text-onlime"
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

/** Bip the chipmunk, kept for rare moments: an empty bag and a paid one. */
export const Bip: React.FC<{ size: number }> = ({ size }) => (
  <svg viewBox="0 8 100 84" width={size} height={size * 0.84} aria-hidden="true">
    <g fill="#d96a33">
      <circle cx="30" cy="27" r="11" />
      <circle cx="70" cy="27" r="11" />
      <path d="M50 14C68 14 76 27 76 42C88 44 95 53 95 64C95 78 85 87 72 87H28C15 87 5 78 5 64C5 53 12 44 24 42C24 27 32 14 50 14z" />
    </g>
    <g fill="#231a15">
      <path d="M37 17.5q3-2 6-2.8V34a3 3 0 0 1-6 0zM47 14.1h6V41a3 3 0 0 1-6 0zM57 14.7q3 .8 6 2.8V34a3 3 0 0 1-6 0z" />
      <circle cx="36" cy="55" r="4.5" />
      <circle cx="64" cy="55" r="4.5" />
    </g>
    <g fill="#fff1d8">
      <circle cx="28" cy="70" r="11.5" />
      <circle cx="72" cy="70" r="11.5" />
    </g>
    <path
      d="M45.5 62h9l-4.5 5.5z"
      fill="#231a15"
      stroke="#231a15"
      strokeWidth="2"
      strokeLinejoin="round"
    />
  </svg>
);
