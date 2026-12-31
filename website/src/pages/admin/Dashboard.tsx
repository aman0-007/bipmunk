import React, { useState } from 'react';
import { Link } from 'react-router-dom';
import { ProductPicture, RowButton, StoreHead } from '../../components/store';
import { Button, LoadFailed, Loading } from '../../components/ui';
import { useLoad } from '../../hooks/useLoad';
import { day, dayAndTime, money } from '../../lib/format';
import { DaySales, getSummary } from '../../services/api';
import { Order, Product } from '../../types';
import { OrderSheet, STATUS } from './Orders';
import { ProductSheet, StockSheet } from './ProductSheets';

const FEW = 5;

type Open = { product: Product } | { order: Order } | 'new' | null;

/** How the store is doing. */
export const Dashboard: React.FC = () => {
  const { data, error, reload } = useLoad(getSummary);
  const [open, setOpen] = useState<Open>(null);
  const [showsAll, setShowsAll] = useState(false);

  const close = () => setOpen(null);
  const saved = () => {
    close();
    reload();
  };

  return (
    <>
      <StoreHead title="Dashboard">
        <Button className="min-h-12! text-base" onClick={() => setOpen('new')}>
          Add product
        </Button>
      </StoreHead>

      {error ? (
        <LoadFailed error={error} onRetry={reload} />
      ) : !data ? (
        <Loading />
      ) : (
        <div className="grid gap-x-12 gap-y-10 xl:grid-cols-2">
          <Sales days={data.days} isPartial={data.isPartial} />

          <div className="grid grid-cols-2 gap-3 self-start">
            <Tile
              count={data.inStore}
              label="Paid today, still in store"
              to="/admin/orders?status=Completed"
            />
            <Tile count={data.unpaid} label="Not paid yet" to="/admin/orders?status=Pending" />
            <Tile
              count={data.refunded}
              label="Refunded this week"
              to="/admin/orders?status=Refunded"
            />
            <Tile count={data.productCount} label="Products on sale" to="/admin/products" />
          </div>

          <section>
            <h2>Running low{data.low.length > 0 && ` (${data.low.length})`}</h2>
            {data.low.length === 0 && (
              <p className="mt-2 text-muted">Everything is well stocked.</p>
            )}
            <ul className="mt-2">
              {(showsAll ? data.low : data.low.slice(0, FEW)).map((product) => (
                <li
                  key={product.id}
                  className="flex items-center gap-4 border-b border-line py-2"
                >
                  <ProductPicture
                    name={product.name}
                    category={product.category}
                    className="size-12"
                  />
                  <span className="min-w-0 flex-1">
                    <span className="font-semibold">{product.name}</span>
                    <span className="block text-sm font-bold text-stop">
                      {product.stockQuantity === 0 ? 'None left' : `${product.stockQuantity} left`}
                    </span>
                  </span>
                  <RowButton
                    aria-label={`Restock ${product.name}`}
                    onClick={() => setOpen({ product })}
                  >
                    Restock
                  </RowButton>
                </li>
              ))}
            </ul>
            {!showsAll && data.low.length > FEW && (
              <Button look="quiet" onClick={() => setShowsAll(true)}>
                Show all {data.low.length}
              </Button>
            )}
          </section>

          <section>
            <h2>Latest orders</h2>
            {data.latest.length === 0 && <p className="mt-2 text-muted">No orders yet.</p>}
            <ul className="mt-2">
              {data.latest.map((order) => (
                <li
                  key={order.id}
                  className="flex items-center justify-between gap-4 border-b border-line py-1.5"
                >
                  <span>
                    <RowButton
                      className="min-h-0! text-left"
                      onClick={() => setOpen({ order })}
                    >
                      {order.orderNumber}
                    </RowButton>
                    <span className="block text-sm text-muted">{dayAndTime(order.createdAt)}</span>
                  </span>
                  <span className="text-right">
                    <span className="font-semibold">{money(order.totalAmount)}</span>
                    <span className="block text-sm text-muted">{STATUS[order.status]}</span>
                  </span>
                </li>
              ))}
            </ul>
          </section>
        </div>
      )}

      {open === 'new' && <ProductSheet onClose={close} onSaved={saved} />}
      {open && open !== 'new' && 'product' in open && (
        <StockSheet product={open.product} onClose={close} onSaved={saved} />
      )}
      {open && open !== 'new' && 'order' in open && (
        <OrderSheet order={open.order} onClose={close} onChanged={saved} />
      )}
    </>
  );
};

const Tile: React.FC<{ count: number; label: string; to: string }> = ({ count, label, to }) => (
  <Link to={to} className="rounded-2xl bg-surface p-4 no-underline! hover:bg-line">
    <span className="block text-3xl font-bold">{count}</span>
    <span className="block text-base text-muted">{label}</span>
  </Link>
);

/** The sales of one day in large, and a bar for each of the last seven days to choose from. */
const Sales: React.FC<{ days: DaySales[]; isPartial: boolean }> = ({ days, isPartial }) => {
  const [chosen, setChosen] = useState(days.length - 1);
  const top = Math.max(1, ...days.map(({ total }) => total));
  const { date, total, orders } = days[chosen];
  const name = day(date.toISOString());

  return (
    <section aria-label="Sales">
      <div aria-live="polite">
        <p className="text-muted">
          Sales, {name === 'Today' || name === 'Yesterday' ? name.toLowerCase() : name}
        </p>
        <p className="text-5xl font-bold tracking-tight">{money(total)}</p>
        <p className="text-muted">
          {orders} {orders === 1 ? 'order' : 'orders'}
        </p>
      </div>
      <div className="mt-5 flex">
        {days.map((item, index) => (
          <button
            key={index}
            type="button"
            aria-pressed={index === chosen}
            aria-label={`${day(item.date.toISOString())}, ${money(item.total)}`}
            className="group flex-1 text-sm text-muted aria-pressed:font-bold aria-pressed:text-ink"
            onClick={() => setChosen(index)}
            onMouseEnter={() => setChosen(index)}
          >
            <span className="flex h-28 items-end justify-center border-b border-line">
              <span
                className="w-6 rounded-t bg-field group-aria-pressed:bg-ink"
                style={{ height: item.total ? `max(3px, ${(item.total / top) * 100}%)` : 0 }}
              />
            </span>
            <span className="block py-1.5">
              {item.date.toLocaleDateString('en-GB', { weekday: 'short' })}
            </span>
          </button>
        ))}
      </div>
      <p className="mt-2 flex justify-between font-semibold">
        <span>Last 7 days</span>
        <span>{money(days.reduce((sum, item) => sum + item.total, 0))}</span>
      </p>
      {isPartial && <p className="text-sm text-muted">Counted from the latest 1,000 orders.</p>}
    </section>
  );
};
