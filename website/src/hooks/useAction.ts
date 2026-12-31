import { useState } from 'react';
import { errorText } from '../lib/format';

/** Runs one action at a time and keeps the reason when it fails. */
export function useAction() {
  const [isBusy, setIsBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const run = async (action: () => Promise<void>) => {
    setIsBusy(true);
    setError(null);
    try {
      await action();
    } catch (err) {
      setError(errorText(err));
    } finally {
      setIsBusy(false);
    }
  };

  return { isBusy, error, run };
}
