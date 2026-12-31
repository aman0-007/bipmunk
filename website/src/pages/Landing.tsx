import React, { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  AudioLines,
  ChevronDown,
  CreditCard,
  DoorOpen,
  LucideIcon,
  QrCode,
  ReceiptText,
  RefreshCw,
  ScanBarcode,
  ShieldCheck,
  ShoppingBag,
  TicketCheck,
  WifiOff,
} from 'lucide-react';
import QRCode from 'qrcode';
import { Wordmark } from '../components/brand';
import { DoorDemo } from '../components/DoorDemo';
import { DownloadButton } from '../components/DownloadButton';
import { FeedBip } from '../components/FeedBip';
import { useRelease } from '../hooks/useRelease';

interface Point {
  icon: LucideIcon;
  title: string;
  text: string;
}

const STEPS: Point[] = [
  { icon: ScanBarcode, title: 'Scan', text: 'Point your phone at the barcode as you pick things up.' },
  { icon: CreditCard, title: 'Pay', text: 'See your total the whole time and pay on your phone.' },
  { icon: QrCode, title: 'Walk out', text: 'Show your exit pass at the door, or let your phone sing it.' },
];

const DOOR_FEATURES: Point[] = [
  { icon: AudioLines, title: 'Sung, not shown', text: 'Hold two phones within 20 cm. The sound is almost too high to hear.' },
  { icon: QrCode, title: 'Or a QR code', text: 'It is always there, on every phone and in a noisy shop.' },
  { icon: TicketCheck, title: 'Works once', text: 'Scanned or heard, a pass lets one shopper out one time.' },
];

const FEATURES: Point[] = [
  { icon: ShoppingBag, title: 'A bag that adds up', text: 'Change how many you want and the total follows.' },
  { icon: ReceiptText, title: 'Receipts in one place', text: 'They look like the paper ones, with everything you bought.' },
  { icon: ShieldCheck, title: 'Never paid twice', text: 'If the connection drops while you pay, the app picks up the same order.' },
  { icon: WifiOff, title: 'Your bag stays put', text: 'Lose signal or close the app. Your things are still there.' },
];

const STORE_FEATURES: Point[] = [
  { icon: DoorOpen, title: 'A quick door check', text: 'Staff scan the pass or listen for it, one shopper after another.' },
  { icon: RefreshCw, title: 'Stock that keeps up', text: 'Each sale comes off the shelf count, and low stock stands out.' },
];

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
    answer: 'Not in the App Store yet. The Android app comes first, for Android 8 or newer.',
  },
];

const LINKS = [
  { href: '#how', label: 'How it works' },
  { href: '#door', label: 'At the door' },
  { href: '#features', label: 'Features' },
  { href: '#questions', label: 'Questions' },
];

const Heading: React.FC<{ children: React.ReactNode }> = ({ children }) => (
  <h2 className="text-[32px] font-bold tracking-[-0.02em]">{children}</h2>
);

const PointItem: React.FC<Point> = ({ icon: Icon, title, text }) => (
  <li>
    <Icon className="size-7" aria-hidden="true" />
    <h3 className="mt-3 text-xl font-semibold">{title}</h3>
    <p className="mt-1 max-w-sm text-muted">{text}</p>
  </li>
);

const Points: React.FC<{ points: Point[] }> = ({ points }) => (
  <ul className="mt-8 grid gap-x-10 gap-y-9 sm:grid-cols-2">
    {points.map((point) => (
      <PointItem key={point.title} {...point} />
    ))}
  </ul>
);

const SECTION = 'scroll-mt-4 border-t border-line py-16 lg:py-20';

export const Landing: React.FC = () => {
  const release = useRelease();
  const [downloadCode, setDownloadCode] = useState<string>();
  const navigate = useNavigate();
  const taps = useRef({ count: 0, at: 0 });

  useEffect(() => {
    document.title = 'bipmunk · Scan, pay, walk out';
  }, []);

  useEffect(() => {
    if (!release) return;
    QRCode.toDataURL(release.url, { width: 360, margin: 2 }).then(setDownloadCode, () => {});
  }, [release]);

  // Store admins get in by tapping the name in the footer five times, or at /admin.
  // This only keeps the door out of sight; the API decides who may do anything there.
  const tapName = () => {
    const now = Date.now();
    const count = now - taps.current.at < 800 ? taps.current.count + 1 : 1;
    taps.current = { count, at: now };
    if (count === 5) navigate('/admin');
  };

  return (
    <div className="mx-auto max-w-6xl px-6">
      <header className="flex items-center justify-between gap-4 py-5">
        <Wordmark />
        <nav aria-label="Page" className="hidden gap-8 md:flex">
          {LINKS.map(({ href, label }) => (
            <a key={href} href={href} className="grid min-h-12 place-items-center">
              {label}
            </a>
          ))}
        </nav>
        <a href="#download" className="grid min-h-12 place-items-center font-semibold">
          Get the app
        </a>
      </header>

      <main>
        <section className="grid items-center gap-14 pt-10 pb-20 md:grid-cols-2 lg:pt-14">
          <div>
            <h1 className="text-5xl lg:text-7xl">
              Scan, pay,
              <br />
              walk out.
            </h1>
            <p className="mt-5 mb-8 max-w-sm text-xl text-muted">
              Scan as you shop and skip the till.
            </p>
            <DownloadButton release={release} />
          </div>
          <FeedBip />
        </section>

        <section id="how" className={SECTION}>
          <Heading>How it works</Heading>
          <ol className="mt-8 grid gap-10 md:grid-cols-3">
            {STEPS.map(({ icon: Icon, title, text }) => (
              <li key={title}>
                <Icon className="size-8" aria-hidden="true" />
                <h3 className="mt-4 text-xl font-semibold">{title}</h3>
                <p className="mt-1 max-w-xs text-muted">{text}</p>
              </li>
            ))}
          </ol>
        </section>

        <section id="door" className={SECTION}>
          <Heading>Leave with a song</Heading>
          <DoorDemo />
          <ul className="mt-12 grid gap-9 md:grid-cols-3 md:gap-10">
            {DOOR_FEATURES.map((point) => (
              <PointItem key={point.title} {...point} />
            ))}
          </ul>
        </section>

        <section id="features" className={`${SECTION} grid gap-16 lg:grid-cols-2`}>
          <div>
            <Heading>For shoppers</Heading>
            <Points points={FEATURES} />
          </div>
          <div>
            <Heading>For stores</Heading>
            <Points points={STORE_FEATURES} />
          </div>
        </section>

        <section id="questions" className={SECTION}>
          <Heading>Questions</Heading>
          <div className="mt-6 max-w-3xl">
            {QUESTIONS.map(({ question, answer }) => (
              <details key={question} name="questions" className="group border-b border-line">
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
        </section>

        <section
          id="download"
          className={`${SECTION} flex flex-wrap items-center justify-between gap-10`}
        >
          <div>
            <Heading>Get the app</Heading>
            <p className="mt-2 mb-7 max-w-md text-muted">
              Your phone may ask if it can install apps from the browser. Say yes to finish.
            </p>
            <DownloadButton release={release} />
          </div>
          {downloadCode && (
            <div className="hidden items-center gap-5 md:flex">
              <img src={downloadCode} alt="QR code of the download" className="size-36 rounded-xl" />
              <p className="max-w-40 text-muted">Or point your phone here to download it.</p>
            </div>
          )}
        </section>
      </main>

      <footer className="border-t border-line py-8 text-[15px] text-muted">
        <p>
          © {new Date().getFullYear()} <span onClick={tapName}>bipmunk</span>
        </p>
      </footer>
    </div>
  );
};
