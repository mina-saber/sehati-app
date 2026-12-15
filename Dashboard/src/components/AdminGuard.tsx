import React from 'react';
import { Navigate, useLocation } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

/**
 * Protects all `/admin/*` routes. Unauthenticated users or non-admin accounts
 * are redirected to `/login`.
 */
export function AdminGuard({ children }: { children: React.ReactNode }) {
  const { session, isAdmin, loading } = useAuth();
  const location = useLocation();

  if (loading) {
    return (
      <div className="min-h-screen bg-surface flex flex-col items-center justify-center gap-3 text-on-surface">
        <div className="w-10 h-10 rounded-full border-3 border-primary/25 border-t-primary animate-spin" />
        <p className="text-body-sm text-on-surface-variant font-medium">
          Verifying administrator session...
        </p>
      </div>
    );
  }

  if (!session || !isAdmin) {
    return <Navigate to="/login" state={{ from: location.pathname }} replace />;
  }

  return <>{children}</>;
}
