import React, { createContext, useContext, useMemo, useSyncExternalStore } from 'react';
import { User } from '../types';
import {
  getSession,
  getUserFromToken,
  logoutUser,
  subscribeToSession,
} from '../services/api';

interface AuthContextType {
  /** Null when signed out. */
  user: User | null;
  logout: () => void;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export const AuthProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  // Follows the stored session, so an expired session or a sign-out in another tab signs out here too.
  const token = useSyncExternalStore(subscribeToSession, getSession)?.accessToken;
  const user = useMemo(() => (token ? getUserFromToken(token) : null), [token]);
  const value = useMemo(() => ({ user, logout: logoutUser }), [user]);

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
};

export function useAuth() {
  const context = useContext(AuthContext);
  if (!context) {
    throw new Error('useAuth must be used within an AuthProvider');
  }
  return context;
}
