import React from 'react';

export type Mood = 'singing' | 'listening' | 'happy' | 'curious';

const Cap = () => (
  <>
    <path d="M15 35C13 10 27-5 50-5S87 10 85 35z" fill="#c6e04f" />
    <rect x="8" y="30" width="84" height="10" rx="5" fill="#a9c233" />
    <g transform="translate(40 3) scale(.235)" fill="#231a15">
      <rect width="7" height="96" rx="3.5" />
      <path d="M24 0a9 9 0 0 1 9 9V65H15V9a9 9 0 0 1 9-9z" />
      <circle cx="46" cy="65" r="31" />
      <circle cx="54" cy="58" r="6.5" fill="#c6e04f" />
    </g>
  </>
);

/** Round specs. The eyes behind them turn to whatever Bip is looking at. */
const Specs: React.FC<{ look: [x: number, y: number] }> = ({ look: [x, y] }) => (
  <>
    <g fill="#fff" stroke="#231a15" strokeWidth="2.6" strokeLinecap="round">
      <path d="M46.4 52.5q3.6-3 7.2 0M24.5 51l-8.5-2.5M75.5 51l8.5-2.5" fill="none" />
      <circle cx="35.5" cy="54" r="11" />
      <circle cx="64.5" cy="54" r="11" />
    </g>
    <g
      fill="#231a15"
      className="transition-transform duration-300 motion-reduce:transition-none"
      style={{ transform: `translate(${x}px, ${y}px)` }}
    >
      <circle cx="35.5" cy="54" r="5" />
      <circle cx="64.5" cy="54" r="5" />
      <g fill="#fff">
        <circle cx="37" cy="52.3" r="1.5" />
        <circle cx="66" cy="52.3" r="1.5" />
      </g>
    </g>
    <circle cx="50" cy="76" r="2.6" fill="#231a15" />
  </>
);

const EarsAndStripes = () => (
  <>
    <g fill="#d96a33">
      <circle cx="30" cy="27" r="11" />
      <circle cx="70" cy="27" r="11" />
    </g>
    <path
      d="M37 17.5q3-2 6-2.8V34a3 3 0 0 1-6 0zM47 14.1h6V41a3 3 0 0 1-6 0zM57 14.7q3 .8 6 2.8V34a3 3 0 0 1-6 0z"
      fill="#231a15"
    />
  </>
);

/** Bip, or with a cap the colleague at the door. The same drawings as in the app. */
export const Chipmunk: React.FC<{
  mood: Mood;
  hasCap?: boolean;
  /** Where a curious Bip looks, up to 4 to each side. */
  look?: [x: number, y: number];
  className?: string;
}> = ({
  mood,
  hasCap,
  look = [0, 0],
  className,
}) => (
  <svg viewBox={hasCap ? '2 -8 96 98' : '2 11 96 79'} className={className} aria-hidden="true">
    <path
      d="M50 14C68 14 76 27 76 42C88 44 95 53 95 64C95 78 85 87 72 87H28C15 87 5 78 5 64C5 53 12 44 24 42C24 27 32 14 50 14z"
      fill={hasCap ? '#8a5636' : '#d96a33'}
    />
    {hasCap ? <Cap /> : <EarsAndStripes />}
    {mood === 'listening' ? (
      <g fill="#231a15">
        <circle cx="36" cy="55" r="4.5" />
        <circle cx="64" cy="55" r="4.5" />
        <circle cx="50" cy="76" r="2.6" />
      </g>
    ) : mood === 'curious' ? null : (
      <path
        d="M30.5 56.5q5.5-6 11 0M58.5 56.5q5.5-6 11 0"
        fill="none"
        stroke="#231a15"
        strokeWidth="3"
        strokeLinecap="round"
      />
    )}
    <g fill="#fff1d8">
      <circle cx="28" cy="70" r="11.5" />
      <circle cx="72" cy="70" r="11.5" />
    </g>
    <path
      d="M45.5 62h9L50 67.5z"
      fill="#231a15"
      stroke="#231a15"
      strokeWidth="2"
      strokeLinejoin="round"
    />
    {mood === 'curious' && <Specs look={look} />}
    {mood === 'singing' && (
      <>
        <ellipse cx="50" cy="77" rx="6.5" ry="7" fill="#231a15" />
        <ellipse cx="50" cy="80.5" rx="4" ry="2.8" fill="#f08a66" />
      </>
    )}
    {mood === 'happy' && (
      <path d="M44 74q6 6 12 0" fill="none" stroke="#231a15" strokeWidth="3" strokeLinecap="round" />
    )}
  </svg>
);
