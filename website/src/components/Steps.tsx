import React, { useCallback, useEffect, useRef, useState } from 'react';
import { Check, QrCode, RotateCcw } from 'lucide-react';
import { Chipmunk } from './Chipmunk';
import { SHELF } from './FeedBip';

// The milk, the apple and the bread
const BOUGHT = SHELF.slice(0, 3);
const TOTAL = `₹${BOUGHT.reduce((sum, { rupees }) => sum + rupees, 0)}`;

const Picture: React.FC<{ index: number }> = ({ index }) => (
  <svg viewBox="0 0 70 60" className="w-full">
    {BOUGHT[index].picture}
  </svg>
);

const Tick: React.FC<{ className: string }> = ({ className }) => (
  <span
    className={`absolute grid animate-pop place-items-center rounded-full bg-lime text-onlime ${className}`}
  >
    <Check className="size-3/5" strokeWidth={3} />
  </span>
);

const FLOOR = 'bottom-[11%]';

/** The phone goes from one thing to the next. */
const ScanScene: React.FC<{ moment: number }> = ({ moment }) => (
  <>
    <div key={moment} className={`absolute left-[4%] w-[29%] ${FLOOR} ${moment ? 'animate-munch' : ''}`}>
      <Chipmunk mood={moment ? 'happy' : 'listening'} />
    </div>
    {BOUGHT.map(({ name }, index) => (
      <div key={name} className={`absolute w-[17%] ${FLOOR}`} style={{ left: `${39 + index * 19.5}%` }}>
        <Picture index={index} />
        {moment > index + 1 && <Tick className="-top-7 left-1/2 -ml-3 size-6" />}
      </div>
    ))}
    <div
      className="absolute bottom-[5%] h-[54%] w-[20%] rounded-2xl border-[5px] border-onlime p-1 transition-[left,opacity] duration-500 dark:border-[#4a413b]"
      style={{
        left: `${37.5 + (Math.min(Math.max(moment, 1), BOUGHT.length) - 1) * 19.5}%`,
        opacity: moment && moment <= BOUGHT.length ? 1 : 0,
      }}
    >
      <div className="h-full rounded-lg border-[3px] border-lime" />
      {moment > 0 && moment <= BOUGHT.length && (
        <span
          key={moment}
          className="absolute bottom-full left-1/2 mb-2 -translate-x-1/2 animate-appear rounded-xl rounded-bl-sm bg-lime px-2.5 py-0.5 font-brand text-lg font-bold tracking-[-0.03em] text-onlime"
        >
          bip!
        </span>
      )}
    </div>
  </>
);

/** The total adds up, and one tap pays it. */
const PayScene: React.FC<{ moment: number }> = ({ moment }) => {
  const count = Math.min(moment, BOUGHT.length);
  const total = BOUGHT.slice(0, count).reduce((sum, { rupees }) => sum + rupees, 0);
  const isPaid = moment > 4;
  return (
    <>
      <div className={`absolute left-[8%] w-[32%] ${FLOOR}`}>
        <Chipmunk mood={isPaid ? 'happy' : 'listening'} />
      </div>
      <div className="absolute -bottom-3 left-[45%] flex h-[88%] w-[42%] flex-col rounded-t-3xl border-[5px] border-onlime bg-bg px-3 pt-4 pb-6 text-left text-[13px] dark:border-[#4a413b]">
        {isPaid ? (
          <div className="relative grid flex-1 animate-appear content-center justify-items-center gap-2 text-base font-semibold">
            <Tick className="static! size-12" />
            Paid {TOTAL}
          </div>
        ) : (
          <>
            <ul className="flex-1">
              {BOUGHT.slice(0, count).map(({ name, rupees }) => (
                <li key={name} className="flex animate-appear justify-between gap-1 py-0.5 whitespace-nowrap">
                  <span className="truncate text-muted">{name}</span>₹{rupees}
                </li>
              ))}
            </ul>
            <p className="flex justify-between text-[15px] font-bold">
              Total <span>₹{total}</span>
            </p>
            <span
              className={`mt-2 rounded-xl bg-lime py-1.5 text-center font-semibold text-onlime transition-transform duration-200 ${moment === 4 ? 'scale-90' : ''}`}
            >
              Pay
            </span>
          </>
        )}
      </div>
    </>
  );
};

/** Bip shows the pass and walks on, past the door. */
const LeaveScene: React.FC<{ moment: number }> = ({ moment }) => {
  const isChecked = moment > 1;
  return (
    <>
      <div className={`absolute left-[36%] h-[80%] w-[31%] rounded-t-full bg-onlime dark:bg-[#4a413b] ${FLOOR}`}>
        <Chipmunk
          mood={isChecked ? 'happy' : 'listening'}
          hasCap
          className="absolute bottom-0 left-[11%] w-[78%]"
        />
        {isChecked && <Tick className="top-[7%] left-1/2 -ml-4 size-8" />}
      </div>
      <div
        className={`absolute w-[27%] transition-[left] duration-1000 ease-in-out ${FLOOR}`}
        style={{ left: moment > 2 ? '70%' : moment ? '7%' : '2%' }}
      >
        <Chipmunk mood={isChecked ? 'happy' : 'listening'} />
        {moment > 0 && moment < 3 && (
          <span className="absolute -top-16 left-1/2 -ml-6 grid h-14 w-11 animate-appear place-items-center rounded-lg border-4 border-onlime bg-white text-onlime dark:border-[#4a413b]">
            <QrCode className="size-7" />
          </span>
        )}
      </div>
    </>
  );
};

interface Step {
  title: string;
  text: string;
  Scene: React.FC<{ moment: number }>;
  /** Milliseconds until each next moment. */
  moments: number[];
}

const STEPS: Step[] = [
  {
    title: 'Scan',
    text: 'Point your phone at the barcode as you pick things up.',
    Scene: ScanScene,
    moments: [300, 800, 800, 800],
  },
  {
    title: 'Pay',
    text: 'See your total the whole time and pay on your phone.',
    Scene: PayScene,
    moments: [300, 600, 600, 900, 250],
  },
  {
    title: 'Walk out',
    text: 'Show your exit pass at the door, or let your phone sing it.',
    Scene: LeaveScene,
    moments: [300, 1300, 1000],
  },
];

/** Plays once when it comes into view, and again on a tap. */
const StepItem: React.FC<Step & { wait: number }> = ({ title, text, Scene, moments, wait }) => {
  const [moment, setMoment] = useState(0);
  const panel = useRef<HTMLButtonElement>(null);
  const timers = useRef<number[]>([]);

  const stop = () => timers.current.forEach((timer) => window.clearTimeout(timer));
  const play = useCallback(
    (after: number) => {
      stop();
      if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
        setMoment(moments.length);
        return;
      }
      setMoment(0);
      let at = after;
      timers.current = moments.map((pause, index) =>
        window.setTimeout(() => setMoment(index + 1), (at += pause))
      );
    },
    [moments]
  );

  useEffect(() => {
    const watcher = new IntersectionObserver(
      ([entry]) => {
        if (!entry.isIntersecting) return;
        watcher.disconnect();
        // Next to each other the three play as one story. Below each other there is nothing to wait for.
        play(window.matchMedia('(min-width: 768px)').matches ? wait : 0);
      },
      { threshold: 0.6 }
    );
    watcher.observe(panel.current!);
    return () => {
      watcher.disconnect();
      stop();
    };
  }, [play, wait]);

  return (
    <li>
      <button
        ref={panel}
        type="button"
        aria-label={`Play again: ${title}`}
        onClick={() => play(0)}
        className="relative block aspect-4/3 w-full overflow-hidden rounded-3xl bg-surface"
      >
        <span aria-hidden="true">
          <span className="absolute inset-x-0 bottom-0 h-[11%] bg-line" />
          <Scene moment={moment} />
          <RotateCcw
            className={`absolute top-4 left-4 size-5 text-muted transition-opacity ${moment === moments.length ? '' : 'opacity-0'}`}
          />
        </span>
      </button>
      <h3 className="mt-5 text-xl font-semibold">{title}</h3>
      <p className="mt-1 max-w-xs text-muted">{text}</p>
    </li>
  );
};

/** How it works, acted out by Bip. */
export const Steps: React.FC = () => {
  let wait = 0;
  return (
    <ol className="mt-8 grid gap-x-8 gap-y-12 md:grid-cols-3">
      {STEPS.map((step) => {
        const start = wait;
        wait += step.moments.reduce((sum, pause) => sum + pause, 0) + 300;
        return <StepItem key={step.title} {...step} wait={start} />;
      })}
    </ol>
  );
};
