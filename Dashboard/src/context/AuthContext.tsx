import React, { createContext, useCallback, useContext, useEffect, useRef, useState } from 'react';
import type { Session, User } from '@supabase/supabase-js';
import { supabase } from '../lib/supabase';

export interface AdminProfile {
  id: string;
  fullName: string;
  email: string;
  avatarUrl: string | null;
  roleId: number;
  roleSlug: string;
  roleName: string;
  status: string;
}

interface AuthContextValue {
  session: Session | null;
  user: User | null;
  profile: AdminProfile | null;
  isAdmin: boolean;
  loading: boolean;
  authError: string | null;
  signIn: (email: string, password: string) => Promise<{ ok: boolean; error?: string }>;
  signOut: () => Promise<void>;
  refreshProfile: () => Promise<void>;
}

const ADMIN_ROLE_IDS = new Set([2, 3, 4]); // moderator, admin, super_admin

const AuthContext = createContext<AuthContextValue | null>(null);

type ProfileCheckResult = {
  profile: AdminProfile | null;
  isAdmin: boolean;
  error?: string;
};

async function fetchAdminProfileForUser(user: User): Promise<ProfileCheckResult> {
  const { data: profileRow, error } = await supabase
    .from('user_profiles')
    .select('id, full_name, email, avatar_url, role_id, status')
    .eq('id', user.id)
    .maybeSingle();

  if (error) {
    return {
      profile: null,
      isAdmin: false,
      error: error.message || 'Unable to verify admin privileges.',
    };
  }

  if (!profileRow) {
    return {
      profile: null,
      isAdmin: false,
      error: 'No profile record found for this account.',
    };
  }

  const roleId = Number(profileRow.role_id ?? 1);
  let roleSlug =
    roleId === 4
      ? 'super_admin'
      : roleId === 3
      ? 'admin'
      : roleId === 2
      ? 'nutrition_moderator'
      : 'regular_user';
  let roleName =
    roleId === 4
      ? 'Super Admin'
      : roleId === 3
      ? 'Administrator'
      : roleId === 2
      ? 'Nutrition Moderator'
      : 'Regular User';

  if (roleId < 1 || roleId > 4) {
    const { data: roleRow } = await supabase
      .from('roles')
      .select('slug, name')
      .eq('id', roleId)
      .maybeSingle();
    if (roleRow) {
      roleSlug = String(roleRow.slug ?? roleSlug);
      roleName = String(roleRow.name ?? roleName);
    }
  }

  const isAdmin =
    ADMIN_ROLE_IDS.has(roleId) &&
    String(profileRow.status ?? 'active').toLowerCase() !== 'suspended';

  return {
    profile: {
      id: String(profileRow.id),
      fullName: String(profileRow.full_name || 'Admin'),
      email: String(profileRow.email || user.email || ''),
      avatarUrl: (profileRow.avatar_url as string | null) ?? null,
      roleId,
      roleSlug,
      roleName,
      status: String(profileRow.status ?? 'active'),
    },
    isAdmin,
  };
}

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [session, setSession] = useState<Session | null>(null);
  const [profile, setProfile] = useState<AdminProfile | null>(null);
  const [isAdmin, setIsAdmin] = useState(false);
  const [loading, setLoading] = useState(true);
  const [authError, setAuthError] = useState<string | null>(null);
  const verifiedUserIdRef = useRef<string | null>(null);
  const inFlightCheckRef = useRef<{ userId: string; promise: Promise<ProfileCheckResult> } | null>(
    null
  );

  const getOrVerifyProfile = useCallback((user: User): Promise<ProfileCheckResult> => {
    const existing = inFlightCheckRef.current;
    if (existing && existing.userId === user.id) {
      return existing.promise;
    }
    const promise = fetchAdminProfileForUser(user).finally(() => {
      if (inFlightCheckRef.current?.userId === user.id) {
        inFlightCheckRef.current = null;
      }
    });
    inFlightCheckRef.current = { userId: user.id, promise };
    return promise;
  }, []);

  const syncUserState = useCallback(
    async (nextSession: Session | null, force = false) => {
      setSession(nextSession);
      if (!nextSession?.user) {
        verifiedUserIdRef.current = null;
        setProfile(null);
        setIsAdmin(false);
        setAuthError(null);
        setLoading(false);
        return;
      }

      if (!force && verifiedUserIdRef.current === nextSession.user.id) {
        setLoading(false);
        return;
      }

      const res = await getOrVerifyProfile(nextSession.user);
      verifiedUserIdRef.current = res.isAdmin ? nextSession.user.id : null;
      setProfile(res.profile);
      setIsAdmin(res.isAdmin);
      setAuthError(res.error ?? null);
      setLoading(false);
    },
    [getOrVerifyProfile]
  );

  useEffect(() => {
    let mounted = true;

    supabase.auth.getSession().then(({ data }) => {
      if (!mounted) return;
      void syncUserState(data.session);
    });

    const { data: listener } = supabase.auth.onAuthStateChange((_event, nextSession) => {
      if (!mounted) return;
      void syncUserState(nextSession);
    });

    return () => {
      mounted = false;
      listener.subscription.unsubscribe();
    };
  }, [syncUserState]);

  const signIn = useCallback(
    async (email: string, password: string) => {
      setAuthError(null);
      const { data, error } = await supabase.auth.signInWithPassword({
        email: email.trim(),
        password,
      });

      if (error || !data.user) {
        const message = error?.message || 'Sign in failed. Please check your credentials.';
        setAuthError(message);
        return { ok: false, error: message };
      }

      const check = await getOrVerifyProfile(data.user);
      if (!check.isAdmin) {
        verifiedUserIdRef.current = null;
        await supabase.auth.signOut();
        setSession(null);
        setProfile(null);
        setIsAdmin(false);
        const deniedMsg =
          check.error ||
          'Access denied: this portal is restricted to SEHATI Administrators.';
        setAuthError(deniedMsg);
        return { ok: false, error: deniedMsg };
      }

      verifiedUserIdRef.current = data.user.id;
      setSession(data.session);
      setProfile(check.profile);
      setIsAdmin(true);
      setLoading(false);
      return { ok: true };
    },
    [getOrVerifyProfile]
  );

  const signOut = useCallback(async () => {
    verifiedUserIdRef.current = null;
    await supabase.auth.signOut();
    setSession(null);
    setProfile(null);
    setIsAdmin(false);
    setAuthError(null);
  }, []);

  const refreshProfile = useCallback(async () => {
    if (!session?.user) return;
    await syncUserState(session, true);
  }, [session, syncUserState]);

  return (
    <AuthContext.Provider
      value={{
        session,
        user: session?.user ?? null,
        profile,
        isAdmin,
        loading,
        authError,
        signIn,
        signOut,
        refreshProfile,
      }}
    >
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error('useAuth must be used inside AuthProvider.');
  }
  return ctx;
}
