import { PagedResult, Product } from '../types';
import { apiClient } from './apiClient';

export interface ProductQuery {
  page?: number;
  pageSize?: number;
  search?: string;
  category?: string;
  storeId?: string;
  /** Honoured for admins only. */
  includeInactive?: boolean;
}

export async function getProducts(query: ProductQuery = {}): Promise<PagedResult<Product>> {
  const { data } = await apiClient.get<PagedResult<Product>>('/products', { params: query });
  return data;
}

export async function createProduct(product: {
  barcode: string;
  name: string;
  category?: string;
  storeId?: string;
  price: number;
  stockQuantity: number;
}): Promise<Product> {
  const { data } = await apiClient.post<Product>('/products', product);
  return data;
}

export async function updateProduct(
  id: string,
  product: { name: string; category: string; price: number; isActive: boolean }
): Promise<Product> {
  const { data } = await apiClient.put<Product>(`/products/${id}`, product);
  return data;
}

/** Takes it off sale. The API keeps it, because past orders point to it. */
export async function removeProduct(id: string): Promise<void> {
  await apiClient.delete(`/products/${id}`);
}

/** Adds delta to the current stock; use a negative delta to remove stock. */
export async function adjustProductStock(id: string, delta: number): Promise<Product> {
  const { data } = await apiClient.patch<Product>(`/products/${id}/stock`, { delta });
  return data;
}
