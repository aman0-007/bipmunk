import { Order } from '../types';

const rupees = new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR' });
export const money = (amount: number) => rupees.format(amount);

export const countItems = (order: Order) =>
  order.items.reduce((total, item) => total + item.quantity, 0);

export const time = (date: string) =>
  new Date(date).toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' });

/** Today, Yesterday, the weekday within the last week, or the date. */
export function day(date: string): string {
  const then = new Date(date);
  const now = new Date();
  const midnight = (value: Date) =>
    new Date(value.getFullYear(), value.getMonth(), value.getDate()).getTime();
  const daysAgo = Math.round((midnight(now) - midnight(then)) / 86_400_000);
  if (daysAgo <= 0) return 'Today';
  if (daysAgo === 1) return 'Yesterday';
  if (daysAgo < 7) return then.toLocaleDateString('en-GB', { weekday: 'long' });
  return then.toLocaleDateString('en-GB', {
    day: 'numeric',
    month: 'long',
    year: then.getFullYear() === now.getFullYear() ? undefined : 'numeric',
  });
}

export const dayAndTime = (date: string) => `${day(date)}, ${time(date)}`;

export const errorText = (error: unknown) =>
  error instanceof Error ? error.message : 'Something went wrong. Please try again.';
