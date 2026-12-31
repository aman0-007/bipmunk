import { AuditLog, Order, OrderStatus, PagedResult, RefundResult } from '../types';
import { apiClient } from './apiClient';
import { toOrder } from './orderService';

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
