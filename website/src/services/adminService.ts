import {
  AuditLog,
  LOW_STOCK,
  Order,
  OrderStatus,
  PagedResult,
  Product,
  RefundResult,
} from '../types';
import { apiClient } from './apiClient';
import { toOrder } from './orderService';
import { getProducts } from './productService';

// Every call here needs an admin account.

export async function getAllOrders(
  query: {
    page?: number;
    pageSize?: number;
    status?: OrderStatus;
    userId?: string;
    storeId?: string;
  } = {}
): Promise<PagedResult<Order>> {
  const { data } = await apiClient.get<PagedResult<Order>>('/admin/orders', { params: query });
  return { ...data, items: data.items.map(toOrder) };
}

export async function cancelOrder(id: string): Promise<void> {
  await apiClient.post(`/admin/orders/${id}/cancel`);
}

export async function refundOrder(
  id: string,
  options: { reason?: string; restock?: boolean } = {}
): Promise<RefundResult> {
  const { data } = await apiClient.post<RefundResult>(`/admin/orders/${id}/refund`, options);
  return data;
}

/** The user is signed out everywhere and gets the new role at their next sign-in. */
export async function setUserRole(email: string, role: 'Staff' | 'Shopper'): Promise<void> {
  await apiClient.put('/admin/users/role', { email, role });
}

export async function getAuditLogs(
  query: { page?: number; pageSize?: number; action?: string } = {}
): Promise<PagedResult<AuditLog>> {
  const { data } = await apiClient.get<PagedResult<AuditLog>>('/admin/audit-logs', {
    params: query,
  });
  return data;
}

export interface DaySales {
  date: Date;
  total: number;
  orders: number;
}

export interface StoreSummary {
  /** The last seven days, today last, without refunded orders. */
  days: DaySales[];
  latest: Order[];
  /** Products that are running out, the emptiest first. */
  low: Product[];
  productCount: number;
  unpaid: number;
  refunded: number;
  /** Paid today, and not checked at the door yet. */
  inStore: number;
  /** There were too many orders to count them all. */
  isPartial: boolean;
}

const DAYS = 7;

/** Every order since the date, up to a thousand, newest first. */
async function readOrders(since: Date): Promise<{ orders: Order[]; isPartial: boolean }> {
  const orders: Order[] = [];
  for (let page = 1; page <= 10; page++) {
    const { items, hasNextPage } = await getAllOrders({ page, pageSize: 100 });
    orders.push(...items);
    if (!hasNextPage || new Date(items[items.length - 1].createdAt) < since) {
      return { orders, isPartial: false };
    }
  }
  return { orders, isPartial: true };
}

async function readProducts(): Promise<Product[]> {
  const products: Product[] = [];
  for (let page = 1; ; page++) {
    const { items, hasNextPage } = await getProducts({ page, pageSize: 100 });
    products.push(...items);
    if (!hasNextPage) return products.filter((product) => product.isActive);
  }
}

/** What the dashboard shows, worked out from the store's orders and products. */
export async function getSummary(): Promise<StoreSummary> {
  const now = new Date();
  const days = Array.from({ length: DAYS }, (_, index) => ({
    date: new Date(now.getFullYear(), now.getMonth(), now.getDate() - DAYS + 1 + index),
    total: 0,
    orders: 0,
  }));
  const [{ orders, isPartial }, products] = await Promise.all([
    readOrders(days[0].date),
    readProducts(),
  ]);

  let refunded = 0;
  let inStore = 0;
  for (const order of orders) {
    if (!order.paidAt) continue;
    const paidOn = new Date(order.paidAt).toDateString();
    const day = days.find(({ date }) => date.toDateString() === paidOn);
    if (!day) continue;
    if (order.status === 'Refunded') refunded++;
    if (order.status !== 'Completed') continue;
    day.total += order.totalAmount;
    day.orders++;
    if (!order.exitedAt && day === days[DAYS - 1]) inStore++;
  }

  return {
    days,
    latest: orders.slice(0, 5),
    low: products
      .filter((product) => product.stockQuantity < LOW_STOCK)
      .sort((a, b) => a.stockQuantity - b.stockQuantity),
    productCount: products.length,
    unpaid: orders.filter((order) => order.status === 'Pending').length,
    refunded,
    inStore,
    isPartial,
  };
}
