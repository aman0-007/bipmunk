import axios, { AxiosError, InternalAxiosRequestConfig } from 'axios';
import { AuthResponse } from '../types';
import { clearSession, getSession, setSession } from './session';

// Empty means same-origin: server.ts forwards /api to the bipmunk API.
const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || '';

/** The drawing of a product, which the API makes from its name and category. It needs no sign-in. */
export const pictureUrl = (name: string, category: string) =>
  `${API_BASE_URL}/api/v1/product-pictures?${new URLSearchParams({ name, category })}`;

const clientConfig = {
  baseURL: `${API_BASE_URL}/api/v1`,
  timeout: 10000,
};

/** Error with a message that is safe to show to the user, plus the HTTP status when there was a response. */
export class ApiError extends Error {
  constructor(
    message: string,
    readonly status?: number
  ) {
    super(message);
    this.name = 'ApiError';
  }
}

interface ProblemDetails {
  title?: string;
  detail?: string;
  errors?: Record<string, string[]>;
}

function toApiError(error: unknown): Error {
  if (!axios.isAxiosError<ProblemDetails>(error)) {
    return error instanceof Error ? error : new Error('Something went wrong. Please try again.');
  }
  if (!error.response) {
    return new ApiError('You seem to be offline. Check your connection and try again.');
  }

  const { status, data } = error.response;
  const fallback =
    status === 401
      ? 'Your session has expired. Please sign in again.'
      : status === 403
        ? 'You do not have permission to do that.'
        : status === 429
          ? 'Too many attempts. Please wait a minute and try again.'
          : 'The store could not do that right now. Please try again.';
  const validationMessage = Object.values(data?.errors ?? {})[0]?.[0];
  return new ApiError(validationMessage || data?.detail || fallback, status);
}

/** For endpoints that need no sign-in: never sends a token and never triggers a refresh. */
export const publicClient = axios.create(clientConfig);

/** For signed-in endpoints: sends the access token and renews it once when it has expired. */
export const apiClient = axios.create(clientConfig);

publicClient.interceptors.response.use(undefined, (error) => Promise.reject(toApiError(error)));

let refreshInFlight: Promise<string | null> | null = null;

/**
 * Exchanges the refresh token for new tokens and returns the new access token, or null when signed out.
 * Refresh tokens are single use and the API ends the session if one is reused, so only one
 * refresh may run at a time, including across browser tabs.
 */
function refreshAccessToken(rejectedToken: string): Promise<string | null> {
  const refresh = async (): Promise<string | null> => {
    const session = getSession();
    if (!session) return null;
    if (session.accessToken !== rejectedToken) return session.accessToken;

    try {
      const { data } = await publicClient.post<AuthResponse>('/auth/refresh', {
        refreshToken: session.refreshToken,
      });
      if (getSession()?.refreshToken !== session.refreshToken) {
        // Signed out while refreshing: do not bring the session back.
        publicClient.post('/auth/logout', { refreshToken: data.refreshToken }).catch(() => {});
        return null;
      }
      setSession(data);
      return data.accessToken;
    } catch (error) {
      if (error instanceof ApiError && (error.status === 400 || error.status === 401)) {
        clearSession();
        return null;
      }
      throw error; // Offline or server trouble: stay signed in and let the caller retry.
    }
  };

  refreshInFlight ??= Promise.resolve(
    navigator.locks ? navigator.locks.request('swiftscan_refresh', refresh) : refresh()
  ).finally(() => {
    refreshInFlight = null;
  });
  return refreshInFlight;
}

type RetriableConfig = InternalAxiosRequestConfig & { sentToken?: string; isRetry?: boolean };

apiClient.interceptors.request.use((config: RetriableConfig) => {
  config.sentToken = getSession()?.accessToken;
  if (config.sentToken) {
    config.headers.Authorization = `Bearer ${config.sentToken}`;
  }
  return config;
});

apiClient.interceptors.response.use(undefined, async (error: AxiosError<ProblemDetails>) => {
  const config = error.config as RetriableConfig | undefined;
  // A 401 with a reason is about the request itself, such as a wrong current password or an
  // expired exit pass. Only one without a reason means the access token was refused.
  const isTokenRefused = error.response?.status === 401 && !error.response.data?.detail;
  if (isTokenRefused && config?.sentToken && !config.isRetry) {
    const newToken = await refreshAccessToken(config.sentToken);
    if (newToken) {
      config.isRetry = true;
      return apiClient(config);
    }
  }
  return Promise.reject(toApiError(error));
});
