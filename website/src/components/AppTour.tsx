import React, { useRef, useState } from 'react';
import { LucideIcon } from 'lucide-react';
import { Chipmunk, Mood } from './Chipmunk';

export interface Stop {
  icon: LucideIcon;
  title: string;
  text: string;
  screen: { light: string; dark: string; alt: string };
  mood: Mood;
}

/** Points to tap, and a phone that shows each one in the real app. */
export const AppTour: React.FC<{
  title: string;
  stops: Stop[];
  hasCap?: boolean;
  /** Puts the phone on the right where there is room. */
  isPhoneLast?: boolean;
}> = ({ title, stops, hasCap, isPhoneLast }) => {
  const [chosen, setChosen] = useState(0);
  const panel = useRef<HTMLDivElement>(null);

  const choose = (index: number) => {
    setChosen(index);
    // On a small screen the picture may have scrolled away above the points.
    if (panel.current!.getBoundingClientRect().top < 0) panel.current!.scrollIntoView();
  };

  return (
    <div className="grid items-center gap-x-14 gap-y-8 lg:grid-cols-2">
      <h2 className="text-[32px] font-bold tracking-[-0.02em] lg:hidden">{title}</h2>
      <div
        ref={panel}
        className={`relative flex scroll-mt-22 justify-center overflow-hidden rounded-3xl bg-surface py-8 lg:py-10 ${isPhoneLast ? 'lg:order-last' : ''}`}
      >
        <div className="absolute inset-x-0 bottom-0 h-8 bg-line" />
        <div
          key={chosen}
          className="absolute bottom-8 left-[1%] w-[29%] max-w-40 animate-munch sm:left-[3%]"
        >
          <Chipmunk mood={stops[chosen].mood} hasCap={hasCap} />
        </div>
        <div className="relative w-44 overflow-hidden rounded-[30px] border-[6px] border-onlime bg-bg sm:w-58 dark:border-[#4a413b]">
          {stops.map(({ screen }, index) => (
            <picture key={screen.light} aria-hidden={index !== chosen}>
              <source media="(prefers-color-scheme: dark)" srcSet={screen.dark} />
              <img
                src={screen.light}
                alt={screen.alt}
                width={480}
                height={1009}
                loading="lazy"
                className={`h-auto w-full transition-[opacity,transform] duration-300 ${index ? 'absolute inset-0' : ''} ${index === chosen ? '' : 'translate-y-3 opacity-0'}`}
              />
            </picture>
          ))}
        </div>
      </div>
      <div>
        <h2 className="mb-6 hidden px-5 text-[32px] font-bold tracking-[-0.02em] lg:block">{title}</h2>
        <ul className="grid gap-1.5">
          {stops.map(({ icon: Icon, title: name, text }, index) => (
            <li key={name}>
              <button
                type="button"
                aria-pressed={index === chosen}
                onClick={() => choose(index)}
                className={`flex w-full gap-4 rounded-2xl px-4 py-3.5 text-left transition-colors sm:px-5 ${index === chosen ? 'bg-surface' : 'hover:bg-surface/60'}`}
              >
                <Icon className="mt-0.5 size-6 shrink-0" aria-hidden="true" />
                <span>
                  <span className="block text-xl leading-tight font-semibold">{name}</span>
                  <span className="mt-1 block text-muted">{text}</span>
                </span>
              </button>
            </li>
          ))}
        </ul>
      </div>
    </div>
  );
};
