export type UserRole = 'Admin' | 'Staff' | 'Shopper';
export type OrderStatus = 'Pending' | 'Completed' | 'Cancelled' | 'Refunded';

export interface PagedResult<T> {
  items: T[];
  page: number;
  pageSize: number;
  totalCount: number;
  totalPages: number;
  hasNextPage: boolean;
  hasPreviousPage: boolean;
}

export interface Product {
  id: string;
  storeId: string;
  barcode: string;
  name: string;
  price: number;
  stockQuantity: number;
  category: string;
  isActive: boolean;
  updatedAt: string;
}

/** With fewer than this, a product is running low. */
export const LOW_STOCK = 10;

export interface OrderItem {
  productId: string;
  productName: string;
  quantity: number;
  unitPrice: number;
}

export interface Order {
  id: string;
  userId: string;
  storeId: string;
  subtotalAmount: number;
  taxAmount: number;
  discountAmount: number;
  totalAmount: number;
  status: OrderStatus;
  paymentReference: string | null;
  paymentProvider: string | null;
  providerPaymentId: string | null;
  refundReference: string | null;
  paidAt: string | null;
  refundedAt: string | null;
  exitedAt: string | null;
  createdAt: string;
  items: OrderItem[];
  /** Short form of the id for display, e.g. ORD-D492708B. */
  orderNumber: string;
}

export interface User {
  id: string;
  email: string;
  role: UserRole;
}

export interface AuthResponse {
  accessToken: string;
  tokenType: string;
  expiresInSeconds: number;
  refreshToken: string;
  refreshTokenExpiresAt: string;
}

export interface RefundResult {
  orderId: string;
  status: OrderStatus;
  provider: string;
  refundReference: string;
  refundedAt: string;
}

export interface AuditLog {
  id: string;
  actorUserId: string | null;
  action: string;
  entityType: string;
  entityId: string | null;
  details: string | null;
  correlationId: string | null;
  createdAt: string;
}
