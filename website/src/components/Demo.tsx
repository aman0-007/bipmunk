import React, { useEffect, useRef, useState } from 'react';
import { ReceiptText, ScanBarcode, ShoppingBag } from 'lucide-react';
import QRCode from 'qrcode';
import { money } from '../lib/format';
import { Bip } from './brand';
import { Button, Stepper } from './ui';

// Sample goods for the demo. Prices are in cents, so sums stay exact.
const SHELF = [
  { name: 'Oat milk', cents: 240, color: '#8e9aa3' },
  { name: 'Red apples', cents: 195, color: '#b9574a' },
  { name: 'Sourdough', cents: 380, color: '#b98a55' },
  { name: 'Six eggs', cents: 340, color: '#a89f8d' },
];
const BARS = [3, 1, 2, 1, 1, 4, 1, 2, 3, 1, 1, 2, 4, 1, 2, 1, 3, 1, 1, 2, 1, 3, 2, 1, 1, 3];

const dollars = (cents: number) => money(cents / 100);
const things = (count: number) => `${count} ${count === 1 ? 'thing' : 'things'}`;

type Screen = 'scan' | 'bag' | 'pass';

/** The app in miniature, with sample goods, so visitors can try a whole trip. */
export const Demo: React.FC = () => {
  const [screen, setScreen] = useState<Screen>('scan');
  const [bag, setBag] = useState<Record<string, number>>({});
  const [next, setNext] = useState(0);
  const [isBeeping, setIsBeeping] = useState(false);
  const [pass, setPass] = useState<string>();
  const beepTimer = useRef<number>(undefined);

  useEffect(() => {
    QRCode.toDataURL('A sample exit pass from the Bipmunk website', { width: 360, margin: 2 }).then(
      setPass,
      () => {}
    );
    return () => window.clearTimeout(beepTimer.current);
  }, []);

  const count = Object.values(bag).reduce((sum, quantity) => sum + quantity, 0);
  const total = SHELF.reduce((sum, { name, cents }) => sum + (bag[name] ?? 0) * cents, 0);
  const item = SHELF[next];
  const last = SHELF[(next + SHELF.length - 1) % SHELF.length];

  const setQuantity = (name: string, quantity: number) => setBag({ ...bag, [name]: quantity });
  const scan = () => {
    setQuantity(item.name, (bag[item.name] ?? 0) + 1);
    setNext((next + 1) % SHELF.length);
    setIsBeeping(true);
    window.clearTimeout(beepTimer.current);
    beepTimer.current = window.setTimeout(() => setIsBeeping(false), 250);
  };
  const restart = () => {
    setBag({});
    setNext(0);
    setScreen('scan');
  };

  const tabs = [
    { id: 'scan' as const, label: 'Scan', icon: ScanBarcode },
    { id: 'bag' as const, label: count ? `Bag (${count})` : 'Bag', icon: ShoppingBag },
  ];

  return (
    <section
      aria-label="Try the app"
      className="mx-auto flex h-[640px] w-full max-w-80 flex-col overflow-hidden rounded-[44px] border-8 border-ink bg-bg"
    >
      {screen === 'scan' && (
        <>
          <div className="relative grid flex-1 place-items-center overflow-hidden bg-camera">
            <div
              key={item.name}
              className="absolute top-14 -bottom-6 w-40 animate-slide-in rounded-t-3xl"
              style={{ background: item.color }}
              aria-hidden="true"
            />
            <div
              className={`relative grid h-28 w-56 place-items-center rounded-[20px] border-3 border-lime transition-colors ${isBeeping ? 'bg-lime/40' : ''}`}
            >
              <div
                key={item.name}
                className="grid animate-slide-in justify-items-center gap-1 rounded-md bg-white px-3 py-2 text-xs text-onlime"
              >
                <span className="flex h-10 gap-px" aria-hidden="true">
                  {BARS.map((width, index) => (
                    <i
                      key={index}
                      className={index % 2 ? 'bg-white' : 'bg-onlime'}
                      style={{ width: width * 1.6 }}
                    />
                  ))}
                </span>
                {item.name}
              </div>
            </div>
          </div>
          <div className="grid gap-2 px-4 py-3">
            <p aria-live="polite" className="min-h-6 text-center text-[15px] text-muted">
              {count === 0
                ? 'Try it. Scan a few things.'
                : `${last.name} added. Total ${dollars(total)}`}
            </p>
            <Button onClick={scan}>Scan {item.name.toLowerCase()}</Button>
          </div>
        </>
      )}

      {screen === 'bag' && (
        <div className="flex min-h-0 flex-1 flex-col px-5 pt-5 pb-3">
          <p className="text-2xl font-bold tracking-[-0.02em]">Bag</p>
          {count === 0 ? (
            <div className="grid flex-1 place-content-center justify-items-center text-center">
              <Bip size={104} />
              <p className="mt-4 text-lg font-semibold">Nothing in here yet</p>
              <p className="text-[15px] text-muted">Scan something to start.</p>
            </div>
          ) : (
            <>
              <ul className="-mr-5 min-h-0 flex-1 overflow-x-hidden overflow-y-auto pr-5">
                {SHELF.filter(({ name }) => bag[name] > 0).map(({ name, cents }) => (
                  <li
                    key={name}
                    className="flex items-center justify-between border-b border-line py-1.5 text-[15px]"
                  >
                    <div>
                      <p className="font-semibold">{name}</p>
                      <p className="text-muted">{dollars(cents)}</p>
                    </div>
                    <Stepper
                      name={name}
                      quantity={bag[name]}
                      onChange={(quantity) => setQuantity(name, quantity)}
                    />
                  </li>
                ))}
              </ul>
              <div className="flex justify-between py-3 text-xl font-bold">
                <span>Total</span>
                <span>{dollars(total)}</span>
              </div>
              <Button onClick={() => setScreen('pass')}>Pay {dollars(total)}</Button>
            </>
          )}
        </div>
      )}

      {screen === 'pass' ? (
        <div className="flex flex-1 flex-col items-center justify-center px-5 py-4 text-center">
          <Bip size={80} />
          <p className="mt-3 text-2xl font-bold tracking-[-0.02em]">Paid. Off you go.</p>
          <p className="text-[15px] text-muted">Show this at the door</p>
          {pass && <img src={pass} alt="A sample exit pass" className="my-4 size-48 rounded-xl" />}
          <p>
            {things(count)}, {dollars(total)}
          </p>
          <Button look="quiet" className="mt-3" onClick={restart}>
            Start again
          </Button>
        </div>
      ) : (
        <div className="flex border-t border-line px-3 pt-1 pb-2">
          {tabs.map(({ id, label, icon: Icon }) => (
            <button
              key={id}
              type="button"
              aria-pressed={screen === id}
              onClick={() => setScreen(id)}
              className="flex min-h-13 flex-1 flex-col items-center justify-center gap-0.5 rounded-2xl text-xs text-muted aria-pressed:font-bold aria-pressed:text-ink"
            >
              <Icon className="size-5" strokeWidth={screen === id ? 2.6 : 2} aria-hidden="true" />
              {label}
            </button>
          ))}
          <span
            aria-hidden="true"
            className="flex flex-1 flex-col items-center justify-center gap-0.5 text-xs text-muted"
          >
            <ReceiptText className="size-5" />
            Receipts
          </span>
        </div>
      )}
    </section>
  );
};
