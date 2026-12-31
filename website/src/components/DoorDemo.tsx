import React, { useEffect, useState } from 'react';
import { Check, X } from 'lucide-react';
import { money } from '../lib/format';
import { Chipmunk } from './Chipmunk';
import { Button } from './ui';

const START_CM = 60;
const NEAREST_CM = 5;
/** From here the two phones hear each other. */
const REACH_CM = 20;
const SINGING_MS = 1300;

// Prices are in cents, so sums stay exact.
const BOUGHT = [
  { name: 'Oat milk', cents: 240 },
  { name: 'Sourdough', cents: 380 },
  { name: 'Red apple', cents: 65 },
];
const TOTAL = money(BOUGHT.reduce((sum, { cents }) => sum + cents, 0) / 100);

type Answer = 'accepted' | 'used';

const Waves: React.FC<{ isHeard: boolean }> = ({ isHeard }) => (
  <svg viewBox="0 0 60 120" className="h-full" aria-hidden="true">
    {[24, 40, 56].map((radius, index) => (
      <path
        key={radius}
        d={`M${radius * 0.77} ${60 - radius * 0.64}A${radius} ${radius} 0 0 1 ${radius * 0.77} ${60 + radius * 0.64}`}
        fill="none"
        strokeWidth="5"
        strokeLinecap="round"
        className={`animate-sing ${isHeard ? 'stroke-ink' : 'stroke-field'}`}
        style={{ animationDelay: `${index * 0.2}s` }}
      />
    ))}
  </svg>
);

const Receipt: React.FC = () => (
  <div className="animate-print border-x border-b border-line bg-[#fffdf6] px-5 pt-5 pb-6 font-mono text-[15px] text-onlime">
    <p className="text-center font-bold">bipmunk</p>
    <ul className="mt-3 border-y border-dashed border-onlime/50 py-3">
      {BOUGHT.map(({ name, cents }) => (
        <li key={name} className="flex justify-between">
          <span>{name}</span>
          <span>{money(cents / 100)}</span>
        </li>
      ))}
    </ul>
    <p className="mt-3 flex justify-between font-bold">
      <span>Total</span>
      <span>{TOTAL}</span>
    </p>
    <p className="mt-4 text-center">Thank you!</p>
  </div>
);

/** The exit pass by sound, to try out: bring Bip to the door, and the pass works once. */
export const DoorDemo: React.FC = () => {
  const [distance, setDistance] = useState(START_CM);
  const [isOut, setIsOut] = useState(false);
  const [answer, setAnswer] = useState<Answer>();
  const isNear = distance <= REACH_CM;

  // The door needs a moment to hear the whole pass, and answers once each time Bip comes near.
  useEffect(() => {
    if (!isNear) {
      setAnswer(undefined);
      return;
    }
    const timer = setTimeout(() => {
      setAnswer(isOut ? 'used' : 'accepted');
      setIsOut(true);
    }, SINGING_MS);
    return () => clearTimeout(timer);
    // isOut changes with the answer, which must not start another one.
  }, [isNear]);

  const [title, text] =
    answer === 'accepted'
      ? ['Let them go', `Paid. ${BOUGHT.length} things, ${TOTAL}.`]
      : answer === 'used'
        ? ['Pass already used', 'The store remembers. Nobody gets out twice with one pass.']
        : isNear
          ? ['Listening', 'Keep the phones close until you see a tick.']
          : isOut
            ? ['Now try it again', 'Bring Bip back with the same pass.']
            : ['Bring Bip to the door', 'Move the slider. Bip sings the exit pass, and the door hears it.'];

  const startAgain = () => {
    setDistance(START_CM);
    setIsOut(false);
    setAnswer(undefined);
  };

  const progress = (START_CM - distance) / (START_CM - NEAREST_CM);

  return (
    <div className="mt-8 grid gap-x-12 gap-y-8 lg:grid-cols-[1fr_300px]">
      <div>
        <div className="relative h-60 overflow-hidden rounded-3xl bg-surface sm:h-80">
          <div className="absolute inset-x-0 bottom-0 h-8 bg-line" />
          <div className="absolute right-[5%] bottom-8 h-[78%] w-[31%] max-w-52 rounded-t-full bg-onlime dark:bg-[#4a413b]">
            <Chipmunk
              mood={answer === 'accepted' ? 'happy' : 'listening'}
              hasCap
              className="absolute bottom-0 left-[11%] w-[78%]"
            />
            {answer && (
              <span
                key={answer}
                className={`absolute top-[7%] left-1/2 -ml-6 grid size-12 animate-pop place-items-center rounded-full ${
                  answer === 'accepted' ? 'bg-lime text-onlime' : 'bg-refuse text-white'
                }`}
              >
                {answer === 'accepted' ? <Check strokeWidth={3} /> : <X strokeWidth={3} />}
              </span>
            )}
          </div>
          <div
            className="absolute bottom-8 w-[24%] max-w-40"
            style={{ left: `${3 + progress * 35}%` }}
          >
            <Chipmunk mood={answer === 'accepted' ? 'happy' : 'singing'} />
            {!answer && (
              <div className="absolute top-1/2 left-full h-full -translate-y-1/2">
                <Waves isHeard={isNear} />
              </div>
            )}
          </div>
        </div>

        <label className="mt-5 block">
          <span className="flex justify-between text-[15px] text-muted">
            <span>Distance between the phones</span>
            <span aria-hidden="true">{distance} cm</span>
          </span>
          {/* Right is nearer, so the value counts the steps towards the door. */}
          <input
            type="range"
            min={0}
            max={START_CM - NEAREST_CM}
            value={START_CM - distance}
            aria-valuetext={`${distance} centimetres`}
            onChange={(event) => setDistance(START_CM - Number(event.target.value))}
            className="slider mt-1"
          />
        </label>
      </div>

      <div className="flex flex-col">
        <div aria-live="polite" className="min-h-24">
          <h3 className="text-2xl font-semibold">{title}</h3>
          <p className="mt-1 text-muted">{text}</p>
        </div>
        <div className="mt-3 h-2 rounded-full bg-ink dark:bg-field" />
        <div className="mx-3 min-h-24 overflow-hidden lg:min-h-58">
          {isOut ? (
            <Receipt />
          ) : (
            <p className="pt-4 text-center text-[15px] text-muted">The receipt prints here</p>
          )}
        </div>
        {isOut && (
          <Button look="quiet" onClick={startAgain}>
            Start again
          </Button>
        )}
      </div>
    </div>
  );
};
