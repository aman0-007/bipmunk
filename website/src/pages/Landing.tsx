import React, { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  AudioLines,
  ChartColumn,
  ChevronDown,
  DoorOpen,
  LucideIcon,
  QrCode,
  ReceiptText,
  RefreshCw,
  ShieldCheck,
  ShoppingBag,
  TicketCheck,
  WifiOff,
} from 'lucide-react';
import QRCode from 'qrcode';
import bag from '../assets/screens/bag.webp';
import bagDark from '../assets/screens/bag-dark.webp';
import dashboard from '../assets/screens/dashboard.webp';
import dashboardDark from '../assets/screens/dashboard-dark.webp';
import door from '../assets/screens/door.webp';
import doorDark from '../assets/screens/door-dark.webp';
import offline from '../assets/screens/offline.webp';
import offlineDark from '../assets/screens/offline-dark.webp';
import products from '../assets/screens/products.webp';
import productsDark from '../assets/screens/products-dark.webp';
import receipt from '../assets/screens/receipt.webp';
import receiptDark from '../assets/screens/receipt-dark.webp';
import retry from '../assets/screens/retry.webp';
import retryDark from '../assets/screens/retry-dark.webp';
import { AppTour, Stop } from '../components/AppTour';
import { Wordmark } from '../components/brand';
import { DoorDemo } from '../components/DoorDemo';
import { DownloadButton } from '../components/DownloadButton';
import { FeedBip } from '../components/FeedBip';
import { Steps } from '../components/Steps';
import { buttonClass } from '../components/ui';
import { useRelease } from '../hooks/useRelease';

interface Point {
  icon: LucideIcon;
  title: string;
  text: string;
}

const DOOR_FEATURES: Point[] = [
  { icon: AudioLines, title: 'Sung, not shown', text: 'Hold two phones within 20 cm. The sound is almost too high to hear.' },
  { icon: QrCode, title: 'Or a QR code', text: 'It is always there, on every phone and in a noisy shop.' },
  { icon: TicketCheck, title: 'Works once', text: 'Scanned or heard, a pass lets one shopper out one time.' },
];

const FOR_SHOPPERS: Stop[] = [
  {
    icon: ShoppingBag,
    title: 'A bag that adds up',
    text: 'Change how many you want and the total follows.',
    screen: { light: bag, dark: bagDark, alt: 'The bag with three products, how many of each, and the total' },
    mood: 'happy',
  },
  {
    icon: ReceiptText,
    title: 'Receipts in one place',
    text: 'They look like the paper ones, with everything you bought.',
    screen: { light: receipt, dark: receiptDark, alt: 'A receipt that looks like paper' },
    mood: 'happy',
  },
  {
    icon: ShieldCheck,
    title: 'Never paid twice',
    text: 'If the connection drops while you pay, the app picks up the same order.',
    screen: { light: retry, dark: retryDark, alt: 'The pay page says that the phone is offline, and Pay can be tapped again' },
    mood: 'listening',
  },
  {
    icon: WifiOff,
    title: 'Your bag stays put',
    text: 'Lose signal or close the app. Your things are still there.',
    screen: { light: offline, dark: offlineDark, alt: 'The scan page without signal, with four things still in the bag' },
    mood: 'listening',
  },
];

const FOR_STORES: Stop[] = [
  {
    icon: DoorOpen,
    title: 'A quick door check',
    text: 'Staff scan the pass or listen for it, one shopper after another.',
    screen: { light: door, dark: doorDark, alt: 'The door check says: Let them go. Paid, four things' },
    mood: 'happy',
  },
  {
    icon: RefreshCw,
    title: 'Stock that keeps up',
    text: 'Each sale comes off the shelf count, and low stock stands out.',
    screen: { light: products, dark: productsDark, alt: 'The products with their prices and what is left. One has none left' },
    mood: 'listening',
  },
  {
    icon: ChartColumn,
    title: 'Sales at a glance',
    text: 'See today, the last 7 days and what needs a look, on your phone or the web.',
    screen: { light: dashboard, dark: dashboardDark, alt: 'The dashboard with the sales of today and a chart of the last 7 days' },
    mood: 'happy',
  },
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
  { href: '#shoppers', label: 'For shoppers' },
  { href: '#stores', label: 'For stores' },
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

const SECTION = 'scroll-mt-20 border-t border-line py-16 lg:py-20';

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
      <header className="sticky top-0 z-30 flex items-center justify-between gap-4 bg-bg py-4">
        <Wordmark />
        <nav aria-label="Page" className="hidden gap-7 lg:flex">
          {LINKS.map(({ href, label }) => (
            <a key={href} href={href} className="grid min-h-12 place-items-center">
              {label}
            </a>
          ))}
        </nav>
        <a href="#download" className={buttonClass('main', 'min-h-12!')}>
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
            <p className="mt-5 max-w-sm text-xl text-muted">
              Scan as you shop, pay on your phone and skip the till.
            </p>
          </div>
          <FeedBip />
        </section>

        <section id="how" className={SECTION}>
          <Heading>How it works</Heading>
          <Steps />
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

        <section id="shoppers" className={SECTION}>
          <AppTour title="For shoppers" stops={FOR_SHOPPERS} />
        </section>

        <section id="stores" className={SECTION}>
          <AppTour title="For stores" stops={FOR_STORES} hasCap isPhoneLast />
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
