import { AuthResponse, User, UserRole } from '../types';

export interface Session {
  accessToken: string;
  refreshToken: string;
}

const SESSION_KEY = 'swiftscan_session';

// Kept in memory too, so the app still works where localStorage is blocked.
let cachedRaw: string | null = null;
let cachedSession: Session | null = null;
const listeners = new Set<() => void>();

function notify() {
  listeners.forEach((listener) => listener());
}

/** Always reads storage, so a sign-in, refresh or sign-out in another tab is picked up. */
export function getSession(): Session | null {
  try {
    const raw = localStorage.getItem(SESSION_KEY);
    if (raw !== cachedRaw) {
      cachedRaw = raw;
      cachedSession = raw ? JSON.parse(raw) : null;
    }
  } catch {
    // Fall back to the in-memory copy
  }
  return cachedSession;
}

export function setSession({ accessToken, refreshToken }: AuthResponse) {
  cachedSession = { accessToken, refreshToken };
  cachedRaw = JSON.stringify(cachedSession);
  try {
    localStorage.setItem(SESSION_KEY, cachedRaw);
  } catch {
    // In-memory only
  }
  notify();
}

export function clearSession() {
  cachedSession = null;
  cachedRaw = null;
  try {
    localStorage.removeItem(SESSION_KEY);
  } catch {
    // In-memory only
  }
  notify();
}

export function subscribeToSession(listener: () => void) {
  listeners.add(listener);
  window.addEventListener('storage', listener);
  return () => {
    listeners.delete(listener);
    window.removeEventListener('storage', listener);
  };
}

/** The API has no profile endpoint, so the signed-in user comes from the access token's claims. */
export function getUserFromToken(accessToken: string): User | null {
  try {
    const payload = accessToken.split('.')[1].replace(/-/g, '+').replace(/_/g, '/');
    const bytes = Uint8Array.from(atob(payload), (char) => char.charCodeAt(0));
    const claims = JSON.parse(new TextDecoder().decode(bytes)) as {
      sub: string;
      email: string;
      role: UserRole;
    };
    return {
      id: claims.sub,
      email: claims.email,
      role: claims.role,
    };
  } catch {
    return null;
  }
}
