import React from 'react';
import { Order } from '../types';
import { dayAndTime, money } from '../lib/format';
import { Line } from './ui';

/** What was bought, the sums and what happened to the order. */
export const OrderSummary: React.FC<{ order: Order }> = ({ order }) => (
  <>
    <ul>
      {order.items.map((item) => (
        <li
          key={item.productId}
          className="flex min-h-16 items-center justify-between gap-4 border-b border-line py-2"
        >
          <div className="min-w-0">
            <p className="leading-tight font-semibold">{item.productName}</p>
            <p className="text-[15px] text-muted">
              {item.quantity} × {money(item.unitPrice)}
            </p>
          </div>
          <span>{money(item.quantity * item.unitPrice)}</span>
        </li>
      ))}
    </ul>
    <div className="mt-5 grid gap-2">
      <Line label="Subtotal" value={money(order.subtotalAmount)} className="text-muted" />
      <Line label="Tax" value={money(order.taxAmount)} className="text-muted" />
      <Line label="Total" value={money(order.totalAmount)} className="text-xl font-bold" />
    </div>
    <div className="mt-6 grid gap-2 text-[15px] text-muted">
      <Line label="Order" value={order.orderNumber} />
      {order.paidAt && <Line label="Paid" value={dayAndTime(order.paidAt)} />}
      {order.exitedAt && <Line label="Left the store" value={dayAndTime(order.exitedAt)} />}
      {order.refundedAt && <Line label="Refunded" value={dayAndTime(order.refundedAt)} />}
    </div>
  </>
);
