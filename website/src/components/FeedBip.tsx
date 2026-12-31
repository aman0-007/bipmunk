import React, { useEffect, useRef, useState } from 'react';
import { money } from '../lib/format';
import { Button } from './ui';

// Sample goods. Prices are in cents, so sums stay exact.
const SHELF: { name: string; cents: number; picture: React.ReactNode }[] = [
  {
    name: 'Oat milk',
    cents: 240,
    picture: (
      <>
        <path d="M20 22 27 8h16l7 14v34a3 3 0 0 1-3 3H23a3 3 0 0 1-3-3z" fill="#8e9aa3" />
        <path d="M27 4h16v6H27z" fill="#6f7c86" />
        <path d="M20 32h30v14H20z" fill="#fff1d8" />
      </>
    ),
  },
  {
    name: 'Red apple',
    cents: 65,
    picture: (
      <>
        <path
          d="M35 21c4-5 21-5 21 13 0 13-9 25-15 25-3 0-4-1-6-1s-3 1-6 1c-6 0-15-12-15-25 0-18 17-18 21-13z"
          fill="#c04a38"
        />
        <path d="M35 21c0-6 2-10 6-13" fill="none" stroke="#7a5636" strokeWidth="3.5" strokeLinecap="round" />
      </>
    ),
  },
  {
    name: 'Sourdough',
    cents: 380,
    picture: (
      <>
        <path d="M6 45c0-16 13-25 29-25s29 9 29 25c0 9-5 14-12 14H18C11 59 6 54 6 45z" fill="#b98a55" />
        <path
          d="m22 31 6 11M34 28l6 12M46 30l6 11"
          stroke="#f3dcb4"
          strokeWidth="4"
          strokeLinecap="round"
        />
      </>
    ),
  },
  {
    name: 'Cheese',
    cents: 425,
    picture: (
      <>
        <path d="M6 36 48 16c10 2 16 10 16 20z" fill="#f0cd6b" />
        <path d="M6 36h58v20a3 3 0 0 1-3 3H9a3 3 0 0 1-3-3z" fill="#e0b23e" />
        <g fill="#c2932a">
          <circle cx="20" cy="47" r="4.5" />
          <circle cx="37" cy="51" r="3" />
          <circle cx="52" cy="45" r="5" />
        </g>
      </>
    ),
  },
  {
    name: 'Avocado',
    cents: 150,
    picture: (
      <>
        <path d="M35 6c9 0 10 12 14 20 3 6 5 9 5 15a19 18 0 0 1-38 0c0-6 2-9 5-15C25 18 26 6 35 6z" fill="#5f7a3a" />
        <path d="M35 13c5 0 6 9 9 16 2 5 4 8 4 12a13 12.5 0 0 1-26 0c0-4 2-7 4-12 3-7 4-16 9-16z" fill="#dbe39a" />
        <circle cx="35" cy="41" r="7.5" fill="#7a5636" />
      </>
    ),
  },
];

const dollars = (cents: number) => money(cents / 100);
const isStill = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;

/** Bip with cheeks that fill up. `fullness` goes from 0 to 1. */
const HungryBip: React.FC<{ fullness: number; look: { x: number; y: number }; isFull: boolean }> = ({
  fullness,
  look,
  isFull,
}) => {
  // Cheeks grow outwards from the nose, so they never hide it.
  const grow = (by: number, origin: string): React.CSSProperties => ({
    transform: `scale(${1 + fullness * by})`,
    transformBox: 'fill-box',
    transformOrigin: origin,
    transition: 'transform 0.35s cubic-bezier(0.3, 1.8, 0.5, 1)',
  });
  return (
    <svg viewBox="-16 6 132 96" className="w-full" aria-hidden="true">
      <g fill="#d96a33">
        <circle cx="30" cy="27" r="11" />
        <circle cx="70" cy="27" r="11" />
        <path d="M50 14C68 14 76 27 76 42C88 44 95 53 95 64C95 78 85 87 72 87H28C15 87 5 78 5 64C5 53 12 44 24 42C24 27 32 14 50 14z" />
        <circle cx="24" cy="66" r="19" style={grow(0.5, '80% 90%')} />
        <circle cx="76" cy="66" r="19" style={grow(0.5, '20% 90%')} />
      </g>
      <path
        d="M37 17.5q3-2 6-2.8V34a3 3 0 0 1-6 0zM47 14.1h6V41a3 3 0 0 1-6 0zM57 14.7q3 .8 6 2.8V34a3 3 0 0 1-6 0z"
        fill="#231a15"
      />
      <g fill="#fff1d8">
        <circle cx="27" cy="70" r="11.5" style={grow(0.4, '85% 60%')} />
        <circle cx="73" cy="70" r="11.5" style={grow(0.4, '15% 60%')} />
      </g>
      {isFull ? (
        <path
          d="M31.5 56q4.5-6 9 0M59.5 56q4.5-6 9 0"
          fill="none"
          stroke="#231a15"
          strokeWidth="3.5"
          strokeLinecap="round"
        />
      ) : (
        <g fill="#231a15" style={{ transform: `translate(${look.x}px, ${look.y}px)` }}>
          <circle cx="36" cy="55" r="4.5" />
          <circle cx="64" cy="55" r="4.5" />
        </g>
      )}
      <path
        d="M45.5 62h9l-4.5 5.5z"
        fill="#231a15"
        stroke="#231a15"
        strokeWidth="2"
        strokeLinejoin="round"
      />
    </svg>
  );
};

/** A small game that shows the idea: each thing goes in with a "bip" and the total adds up. */
export const FeedBip: React.FC = () => {
  const [eaten, setEaten] = useState<number[]>([]);
  const [flying, setFlying] = useState<number[]>([]);
  const [look, setLook] = useState({ x: 0, y: 0 });
  const bip = useRef<HTMLDivElement>(null);

  // The eyes follow the pointer.
  useEffect(() => {
    if (isStill()) return;
    const follow = (event: PointerEvent) => {
      const box = bip.current?.getBoundingClientRect();
      if (!box) return;
      const x = event.clientX - (box.left + box.width / 2);
      const y = event.clientY - (box.top + box.height / 2);
      const reach = 2.5 / Math.max(Math.hypot(x, y), 120);
      setLook({ x: x * reach, y: y * reach });
    };
    window.addEventListener('pointermove', follow);
    return () => window.removeEventListener('pointermove', follow);
  }, []);

  const total = eaten.reduce((sum, index) => sum + SHELF[index].cents, 0);
  const last = eaten.length ? SHELF[eaten[eaten.length - 1]] : undefined;
  const isFull = eaten.length === SHELF.length;

  const feed = async (index: number, button: HTMLButtonElement) => {
    if (flying.includes(index) || eaten.includes(index)) return;
    setFlying((all) => [...all, index]);
    const picture = button.querySelector('svg');
    if (picture && bip.current && !isStill()) {
      const from = picture.getBoundingClientRect();
      const to = bip.current.getBoundingClientRect();
      const x = to.left + to.width / 2 - (from.left + from.width / 2);
      const y = to.top + to.height * 0.68 - (from.top + from.height / 2);
      await picture
        .animate(
          [
            { transform: 'none' },
            { transform: `translate(${x * 0.6}px, ${y * 1.05}px) scale(1.1)`, offset: 0.6 },
            { transform: `translate(${x}px, ${y}px) scale(0.1)` },
          ],
          { duration: 450, easing: 'ease-in-out' }
        )
        .finished.catch(() => {});
    }
    setFlying((all) => all.filter((other) => other !== index));
    setEaten((all) => [...all, index]);
  };

  return (
    <section aria-label="Feed Bip" className="mx-auto w-full max-w-lg text-center">
      <div ref={bip} className="relative mx-auto w-4/5">
        <div key={`bip-${eaten.length}`} className={eaten.length ? 'animate-munch' : ''}>
          <HungryBip fullness={eaten.length / SHELF.length} look={look} isFull={isFull} />
        </div>
        {last && (
          <span
            key={`word-${eaten.length}`}
            aria-hidden="true"
            className="absolute top-0 right-0 animate-bip rounded-2xl rounded-bl-sm bg-lime px-3.5 py-1.5 font-brand text-2xl font-bold tracking-[-0.03em] text-onlime"
          >
            bip!
          </span>
        )}
      </div>

      <ul className="mt-4 flex border-b-2 border-ink">
        {SHELF.map(({ name, cents, picture }, index) => {
          const isGone = eaten.includes(index);
          return (
            <li key={name} className="flex-1">
              <button
                type="button"
                aria-label={`Scan ${name.toLowerCase()}, ${dollars(cents)}`}
                aria-disabled={isGone}
                onClick={(event) => feed(index, event.currentTarget)}
                className="group relative w-full rounded-t-2xl px-1.5 pt-3 hover:z-10"
              >
                <svg
                  viewBox="0 0 70 60"
                  className={`relative z-10 w-full ${isGone ? 'invisible' : ''}`}
                  aria-hidden="true"
                >
                  <g className="origin-bottom transition-transform group-hover:-translate-y-1.5">
                    {picture}
                  </g>
                </svg>
              </button>
            </li>
          );
        })}
      </ul>
      <ul aria-hidden="true" className="mt-2 flex text-[15px] text-muted">
        {SHELF.map(({ name, cents }, index) => (
          <li key={name} className={`flex-1 ${eaten.includes(index) ? 'line-through' : ''}`}>
            {dollars(cents)}
          </li>
        ))}
      </ul>

      <div className="mt-5 grid min-h-26 content-start justify-items-center">
        <p aria-live="polite" className="text-xl font-semibold">
          {!last
            ? 'Bip is hungry. Tap something.'
            : isFull
              ? `${eaten.length} things, ${dollars(total)}. No till needed.`
              : `${last.name} in. Total ${dollars(total)}`}
        </p>
        {isFull && (
          <Button look="quiet" className="mt-1" onClick={() => setEaten([])}>
            Start again
          </Button>
        )}
      </div>
    </section>
  );
};
