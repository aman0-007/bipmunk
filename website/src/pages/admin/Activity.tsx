import React, { useCallback, useState } from 'react';
import { Filter, Pager, StoreHead } from '../../components/store';
import { LoadFailed, Loading, Message } from '../../components/ui';
import { useLoad } from '../../hooks/useLoad';
import { dayAndTime } from '../../lib/format';
import { getAuditLogs } from '../../services/api';
import { AuditLog } from '../../types';

const ACTIONS: Record<string, string> = {
  'payment.succeeded': 'Order paid',
  'payment.failed': 'Payment failed',
  'payment.cancelled': 'Payment cancelled',
  'payment.amount_mismatch': 'Payment had the wrong amount',
  'payment.succeeded_after_cancel': 'Payment arrived after the order was cancelled',
  'order.exit_verified': 'Exit pass checked',
  'order.refunded': 'Order refunded',
  'order.cancelled_by_admin': 'Order cancelled',
  'product.created': 'Product added',
  'product.updated': 'Product changed',
  'product.stock_adjusted': 'Stock changed',
  'product.deleted': 'Product deleted',
  'user.registered': 'Account created',
  'user.role_changed': 'Role changed',
  'user.anonymized': 'Account deleted',
  'auth.login_succeeded': 'Signed in',
  'auth.login_failed': 'Sign-in failed',
  'auth.login_locked': 'Account locked after failed sign-ins',
  'auth.logout_all': 'Signed out on every device',
  'auth.password_changed': 'Password changed',
  'auth.password_change_failed': 'Password change failed',
  'auth.password_reset_requested': 'Password reset asked for',
  'auth.password_reset_completed': 'Password reset',
  'auth.refresh_reuse_detected': 'Old session reused, so it was ended',
};
const FILTERS = [
  { value: '', label: 'Everything' },
  ...Object.entries(ACTIONS).map(([value, label]) => ({ value, label })),
];

const words = (key: string) => {
  const spaced = key.replace(/([a-z])([A-Z])/g, '$1 $2').toLowerCase();
  return spaced[0].toUpperCase() + spaced.slice(1);
};
const plain = (value: unknown) =>
  value === true ? 'yes' : value === false ? 'no' : String(value).replace(/_/g, ' ');

/** The details are JSON whose fields depend on the action. */
function describeDetails({ details }: AuditLog): string {
  if (!details) return '';
  try {
    return Object.entries(JSON.parse(details) as Record<string, unknown>)
      .filter(([key, value]) => value !== null && !/id$|reference$/i.test(key))
      .map(([key, value]) => `${words(key)}: ${plain(value)}`)
      .join(', ');
  } catch {
    return details;
  }
}

export const Activity: React.FC = () => {
  const [query, setQuery] = useState({ action: '', page: 1 });
  const { data, error, isLoading, reload } = useLoad(
    useCallback(
      () => getAuditLogs({ page: query.page, action: query.action || undefined, pageSize: 25 }),
      [query]
    )
  );

  return (
    <>
      <StoreHead title="Activity" text="What happened in the store, newest first.">
        <Filter
          label="Show"
          value={query.action}
          options={FILTERS}
          onChange={(action) => setQuery({ action, page: 1 })}
        />
      </StoreHead>

      {error ? (
        <LoadFailed error={error} onRetry={reload} />
      ) : !data ? (
        <Loading />
      ) : data.items.length === 0 ? (
        <Message title="Nothing here yet" />
      ) : (
        <>
          <ul aria-busy={isLoading} className={`text-base ${isLoading ? 'opacity-50' : ''}`}>
            {data.items.map((log) => (
              <li
                key={log.id}
                className="flex min-h-16 flex-wrap items-center justify-between gap-x-6 border-b border-line py-2.5"
              >
                <div className="min-w-0">
                  <p className="font-semibold">{ACTIONS[log.action] ?? log.action}</p>
                  <p className="text-[15px] break-words text-muted">{describeDetails(log)}</p>
                </div>
                <time dateTime={log.createdAt} className="text-[15px] text-muted">
                  {dayAndTime(log.createdAt)}
                </time>
              </li>
            ))}
          </ul>
          <Pager result={data} onPage={(page) => setQuery({ ...query, page })} />
        </>
      )}
    </>
  );
};
