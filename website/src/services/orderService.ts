import { Order } from '../types';

/** Adds the short order number the pages show to an order returned by the API. */
export const toOrder = (order: Omit<Order, 'orderNumber'>): Order => ({
  ...order,
  orderNumber: `ORD-${order.id.slice(0, 8).toUpperCase()}`,
});
