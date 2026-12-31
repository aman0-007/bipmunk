import React from 'react';

const DIGITS = [
  '0001101', '0011001', '0010011', '0111101', '0100011',
  '0110001', '0101111', '0111011', '0110111', '0001011',
];
/** Which of the left digits are mirrored tells the first digit of an EAN-13. */
const MIRRORED = [
  '000000', '001011', '001101', '001110', '010011',
  '011001', '011100', '010101', '010110', '011010',
];

const right = (digit: string) => DIGITS[+digit].replace(/./g, (bit) => (bit === '0' ? '1' : '0'));
const mirrored = (digit: string) => [...right(digit)].reverse().join('');

/** The bars of an EAN-13, EAN-8 or UPC-A as ones and zeros, or null for any other code. */
export function barsOf(code: string): string | null {
  if (!/^(\d{8}|\d{12}|\d{13})$/.test(code)) return null;
  const sum = [...code]
    .reverse()
    .reduce((total, digit, index) => total + +digit * (index % 2 ? 3 : 1), 0);
  if (sum % 10) return null;

  const all = code.length === 12 ? `0${code}` : code;
  const pattern = all.length === 13 ? MIRRORED[+all[0]] : '0000';
  const digits = all.length === 13 ? all.slice(1) : all;
  const half = digits.length / 2;
  const left = [...digits.slice(0, half)].map((digit, index) =>
    pattern[index] === '1' ? mirrored(digit) : DIGITS[+digit]
  );
  return `101${left.join('')}01010${[...digits.slice(half)].map(right).join('')}101`;
}

/** The barcode as printed on the pack, always dark on white so that scanners can read it. */
export const Barcode: React.FC<{ code: string }> = ({ code }) => {
  const bars = barsOf(code);
  if (!bars) return <p className="text-muted">Barcode {code}</p>;
  return (
    <div className="rounded-2xl border border-line bg-white p-4 text-center text-onlime">
      <svg
        viewBox={`0 0 ${bars.length} 30`}
        preserveAspectRatio="none"
        shapeRendering="crispEdges"
        className="mx-auto h-20 w-full max-w-72"
        aria-hidden="true"
      >
        {[...bars.matchAll(/1+/g)].map((bar) => (
          <rect key={bar.index} x={bar.index} width={bar[0].length} height="30" fill="#000" />
        ))}
      </svg>
      <p className="mt-2 font-semibold tracking-widest">
        <span className="sr-only">Barcode </span>
        {code}
      </p>
    </div>
  );
};
