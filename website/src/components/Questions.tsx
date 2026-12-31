import React, { useState } from 'react';
import { ChevronDown } from 'lucide-react';
import { Chipmunk } from './Chipmunk';

const QUESTIONS = [
  {
    question: 'Do I need an account?',
    answer: 'Yes. An email and a password are enough. It keeps your receipts and exit passes yours.',
  },
  {
    question: 'What if a barcode does not scan?',
    answer: 'Turn on the light, or type the number printed under the black lines.',
  },
  {
    question: 'How do I pay?',
    answer: 'In the app, when you are done. Payments are in test mode for now, so no real money moves.',
  },
  {
    question: 'What happens at the door?',
    answer:
      'Staff scan the code on your phone, or their phone hears yours. It shows them that you paid, and you can go.',
  },
  {
    question: 'Does the app record me?',
    answer:
      'No. The microphone is only on while you send a pass by sound, to hear the door answer. Nothing is recorded, and the QR code works without it.',
  },
  {
    question: 'Is there an iPhone app?',
    answer: 'Not in the App Store yet. The Android app comes first, for 64-bit phones with Android 8 or newer.',
  },
];

/** The questions, with Bip in specs reading along. */
export const Questions: React.FC = () => {
  const [open, setOpen] = useState<number | null>(null);
  const [pointedAt, setPointedAt] = useState<number | null>(null);
  const reading = pointedAt ?? open;
  // On a small screen Bip sits above the questions, so all of them are further down.
  const top = window.matchMedia('(min-width: 1024px)').matches ? -3 : 1;

  return (
    <div className="grid grid-cols-[minmax(0,1fr)_auto] items-center gap-x-4 lg:grid-cols-[minmax(0,48rem)_1fr]">
      <h2 className="text-[32px] font-bold tracking-[-0.02em]">Questions</h2>
      <div className="relative w-24 sm:w-28 lg:row-span-2 lg:w-56 lg:justify-self-center">
        <div className="rotate-6">
          {/* From the first question down to the last. Without one, straight at you. */}
          <Chipmunk
            mood="curious"
            look={reading === null ? [0, 0] : [-3.5, top + (reading / (QUESTIONS.length - 1)) * (3 - top)]}
          />
        </div>
        <span
          aria-hidden="true"
          className="absolute -top-3 -right-1 rounded-xl rounded-bl-sm bg-lime px-2.5 font-brand text-xl font-bold text-onlime lg:-top-8 lg:-right-3 lg:rounded-2xl lg:rounded-bl-sm lg:px-4 lg:py-1 lg:text-3xl"
        >
          ?
        </span>
      </div>
      <div className="col-span-2 mt-6 lg:col-span-1" onPointerLeave={() => setPointedAt(null)}>
        {QUESTIONS.map(({ question, answer }, index) => (
          <details
            key={question}
            name="questions"
            className="group border-b border-line"
            onPointerEnter={(event) => event.pointerType === 'mouse' && setPointedAt(index)}
            onToggle={({ currentTarget: { open: isOpen } }) =>
              setOpen((before) => (isOpen ? index : before === index ? null : before))
            }
          >
            <summary className="flex min-h-16 list-none items-center justify-between gap-4 text-lg font-semibold [&::-webkit-details-marker]:hidden">
              {question}
              <ChevronDown
                className="size-5 shrink-0 transition-transform group-open:rotate-180"
                aria-hidden="true"
              />
            </summary>
            <p className="max-w-2xl pb-5 text-muted">{answer}</p>
          </details>
        ))}
      </div>
    </div>
  );
};
