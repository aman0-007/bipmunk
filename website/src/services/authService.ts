import { AuthResponse } from '../types';
import { apiClient, publicClient } from './apiClient';
import { clearSession, getSession, setSession } from './session';

export async function loginUser(email: string, password: string): Promise<void> {
  const { data } = await publicClient.post<AuthResponse>('/auth/login', {
    email: email.trim(),
    password,
  });
  setSession(data);
}

/** Signs out on this device at once; revoking the refresh token on the server is best effort. */
export function logoutUser(): void {
  const refreshToken = getSession()?.refreshToken;
  clearSession();
  if (refreshToken) {
    publicClient.post('/auth/logout', { refreshToken }).catch(() => {});
  }
}

/** The API ends all sessions after a password change, so the user must sign in again. */
export async function changePassword(currentPassword: string, newPassword: string): Promise<void> {
  await apiClient.post('/auth/change-password', { currentPassword, newPassword });
  clearSession();
}
