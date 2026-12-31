import React, { useCallback, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { toast } from 'sonner';
import { OrderSummary } from '../../components/OrderSummary';
import { Filter, Pager, RowButton, StoreHead, Table } from '../../components/store';
import {
  Button,
  Checkbox,
  ErrorNote,
  Field,
  LoadFailed,
  Loading,
  Message,
  Sheet,
} from '../../components/ui';
import { useAction } from '../../hooks/useAction';
import { useLoad } from '../../hooks/useLoad';
import { countItems, dayAndTime, money } from '../../lib/format';
import { cancelOrder, getAllOrders, refundOrder } from '../../services/api';
import { Order, OrderStatus } from '../../types';

export const STATUS: Record<OrderStatus, string> = {
  Pending: 'Not paid',
  Completed: 'Paid',
  Refunded: 'Refunded',
  Cancelled: 'Cancelled',
};
const FILTERS = [
  { value: '', label: 'All' },
  ...Object.entries(STATUS).map(([value, label]) => ({ value, label })),
];

const COLUMNS = [
  { label: 'Order' },
  { label: 'When', className: 'text-left hidden md:table-cell' },
  { label: 'Things', className: 'text-right hidden sm:table-cell' },
  { label: 'Total', className: 'text-right' },
  { label: 'Status', className: 'text-right' },
];

export const Orders: React.FC = () => {
  // The dashboard links to one status.
  const [params] = useSearchParams();
  const [query, setQuery] = useState<{ status: OrderStatus | ''; page: number }>(() => {
    const status = params.get('status') ?? '';
    return { status: status in STATUS ? (status as OrderStatus) : '', page: 1 };
  });
  const [openOrder, setOpenOrder] = useState<Order | null>(null);
  const { data, error, isLoading, reload } = useLoad(
    useCallback(
      () => getAllOrders({ page: query.page, status: query.status || undefined, pageSize: 25 }),
      [query]
    )
  );

  return (
    <>
      <StoreHead
        title="Orders"
        text={data && `${data.totalCount} ${data.totalCount === 1 ? 'order' : 'orders'}`}
      >
        <Filter
          label="Show"
          value={query.status}
          options={FILTERS}
          onChange={(status) => setQuery({ status: status as OrderStatus | '', page: 1 })}
        />
      </StoreHead>

      {error ? (
        <LoadFailed error={error} onRetry={reload} />
      ) : !data ? (
        <Loading />
      ) : data.items.length === 0 ? (
        <Message title="No orders here" />
      ) : (
        <>
          <Table label="Orders" columns={COLUMNS} isStale={isLoading}>
            {data.items.map((order) => (
              <tr key={order.id} className="border-b border-line">
                <th scope="row" className="text-left">
                  <RowButton className="text-left" onClick={() => setOpenOrder(order)}>
                    {order.orderNumber}
                  </RowButton>
                  <span className="block text-sm font-medium text-muted md:hidden">
                    {dayAndTime(order.createdAt)}
                  </span>
                </th>
                <td className="hidden md:table-cell">{dayAndTime(order.createdAt)}</td>
                <td className="hidden text-right sm:table-cell">{countItems(order)}</td>
                <td className="text-right">{money(order.totalAmount)}</td>
                <td
                  className={`text-right ${order.status === 'Completed' ? 'font-semibold' : 'text-muted'}`}
                >
                  {STATUS[order.status]}
                </td>
              </tr>
            ))}
          </Table>
          <Pager result={data} onPage={(page) => setQuery({ ...query, page })} />
        </>
      )}

      {openOrder && (
        <OrderSheet
          order={openOrder}
          onClose={() => setOpenOrder(null)}
          onChanged={() => {
            setOpenOrder(null);
            reload();
          }}
        />
      )}
    </>
  );
};

export const OrderSheet: React.FC<{ order: Order; onClose: () => void; onChanged: () => void }> = ({
  order,
  onClose,
  onChanged,
}) => {
  const [isAsking, setIsAsking] = useState(false);
  const [reason, setReason] = useState('');
  const [restock, setRestock] = useState(!order.exitedAt);
  const { isBusy, error, run } = useAction();
  const isPaid = order.status === 'Completed';
  const canChange = isPaid || order.status === 'Pending';

  const submit = (event: React.FormEvent) => {
    event.preventDefault();
    run(async () => {
      if (isPaid) await refundOrder(order.id, { reason: reason.trim() || undefined, restock });
      else await cancelOrder(order.id);
      toast.success(`${order.orderNumber} ${isPaid ? 'refunded' : 'cancelled'}.`);
      onChanged();
    });
  };

  if (!isAsking) {
    return (
      <Sheet title={STATUS[order.status]} onClose={onClose}>
        <OrderSummary order={order} />
        {canChange && (
          <Button look="danger" className="mt-4 w-full" onClick={() => setIsAsking(true)}>
            {isPaid ? 'Refund' : 'Cancel order'}
          </Button>
        )}
      </Sheet>
    );
  }

  return (
    <Sheet
      title={isPaid ? `Refund ${money(order.totalAmount)}?` : `Cancel ${order.orderNumber}?`}
      onClose={onClose}
    >
      <form onSubmit={submit} className="grid gap-5">
        <p className="text-muted">
          {isPaid
            ? 'The whole order is refunded and its exit pass stops working. This cannot be undone.'
            : 'The shopper can no longer pay for it, and the things go back into stock.'}
        </p>
        {isPaid && (
          <>
            <Field
              label="Reason (optional)"
              autoComplete="off"
              maxLength={255}
              value={reason}
              onChange={(event) => setReason(event.target.value)}
            />
            <Checkbox label="Put the things back into stock" checked={restock} onChange={setRestock} />
          </>
        )}
        {error && <ErrorNote>{error}</ErrorNote>}
        <div className="grid gap-1.5">
          <Button type="submit" look="dark" isBusy={isBusy}>
            {isPaid ? 'Refund' : 'Cancel order'}
          </Button>
          <Button look="quiet" onClick={() => setIsAsking(false)}>
            Go back
          </Button>
        </div>
      </form>
    </Sheet>
  );
};
