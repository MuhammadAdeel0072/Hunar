/**
 * Authentication Zustand Store
 *
 * Responsibilities:
 *  - Store: user object, JWT token, role, isAuthenticated flag
 *  - Actions:
 *    * setAuth(user, token) — set after successful login/register/OAuth
 *    * logout() — clear user, token, role; disconnect socket
 *    * loadFromStorage() — rehydrate auth state from localStorage on app init
 *  - Persist auth state to localStorage using zustand/middleware persist
 *
 * Shape:
 *  {
 *    user: { _id, name, email, role, city, walletBalance, verified, ... } | null,
 *    token: string | null,
 *    isAuthenticated: boolean,
 *    setAuth: (user, token) => void,
 *    logout: () => void,
 *    updateUser: (updates) => void,
 *  }
 */

import { create } from 'zustand';
import { persist } from 'zustand/middleware';

const STORAGE_KEY = 'hunar-auth';
const LEGACY_STORAGE_KEY = 'bidzy-auth';

// One-time migration so users signed in before the Hunar rebrand stay signed in
try {
  if (typeof localStorage !== 'undefined' && !localStorage.getItem(STORAGE_KEY)) {
    const legacy = localStorage.getItem(LEGACY_STORAGE_KEY);
    if (legacy) {
      localStorage.setItem(STORAGE_KEY, legacy);
      localStorage.removeItem(LEGACY_STORAGE_KEY);
    }
  }
} catch {
  /* storage unavailable */
}

const useAuthStore = create(
  persist(
    (set) => ({
      user: null,
      token: null,
      isAuthenticated: false,
      setAuth: (user, token) => set({ user, token, isAuthenticated: !!token }),
      logout: () => set({ user: null, token: null, isAuthenticated: false }),
      updateUser: (updates) =>
        set((state) => ({
          user: state.user ? { ...state.user, ...updates } : null,
        })),
    }),
    { name: STORAGE_KEY }
  )
);

export default useAuthStore;

