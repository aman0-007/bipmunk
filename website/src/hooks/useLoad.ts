import { useCallback, useEffect, useRef, useState } from 'react';
import { errorText } from '../lib/format';

/**
 * Loads data and loads it again when load changes, so wrap load in useCallback.
 * The previous data stays while newer data is on its way, and late answers are ignored.
 */
export function useLoad<T>(load: () => Promise<T>) {
  const [data, setData] = useState<T>();
  const [error, setError] = useState<string | null>(null);
  const [isLoading, setIsLoading] = useState(true);
  const latest = useRef(0);

  const reload = useCallback(async () => {
    const request = ++latest.current;
    setIsLoading(true);
    try {
      const result = await load();
      if (request !== latest.current) return;
      setData(result);
      setError(null);
    } catch (err) {
      if (request === latest.current) setError(errorText(err));
    } finally {
      if (request === latest.current) setIsLoading(false);
    }
  }, [load]);

  useEffect(() => {
    reload();
    return () => {
      latest.current++;
    };
  }, [reload]);

  return { data, error, isLoading, reload };
}
