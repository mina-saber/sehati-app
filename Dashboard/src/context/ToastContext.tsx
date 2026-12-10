import React, { createContext, useCallback, useContext, useState } from 'react';

export interface ToastItem {
  id: number;
  message: string;
  tone?: 'success' | 'info' | 'warning' | 'error';
}

interface ToastContextValue {
  showToast: (message: string, tone?: ToastItem['tone']) => void;
}

const ToastContext = createContext<ToastContextValue>({
  showToast: () => {},
});

export function ToastProvider({ children }: { children: React.ReactNode }) {
  const [toasts, setToasts] = useState<ToastItem[]>([]);

  const showToast = useCallback((message: string, tone: ToastItem['tone'] = 'success') => {
    const id = Date.now() + Math.random();
    setToasts((prev) => [...prev.slice(-2), { id, message, tone }]);
    setTimeout(() => {
      setToasts((prev) => prev.filter((t) => t.id !== id));
    }, 3200);
  }, []);

  const iconByTone: Record<NonNullable<ToastItem['tone']>, { icon: string; color: string }> = {
    success: { icon: 'check_circle', color: 'text-primary-fixed' },
    info: { icon: 'info', color: 'text-secondary-fixed' },
    warning: { icon: 'warning', color: 'text-amber-300' },
    error: { icon: 'error', color: 'text-error-container' },
  };

  return (
    <ToastContext.Provider value={{ showToast }}>
      {children}
      <div className="fixed bottom-6 right-6 z-[100] flex flex-col gap-2 pointer-events-none">
        {toasts.map((t) => {
          const meta = iconByTone[t.tone ?? 'success'];
          return (
            <div
              key={t.id}
              className="pointer-events-auto flex items-center gap-2.5 bg-inverse-surface text-inverse-on-surface px-4 py-3 rounded-xl shadow-2xl border border-white/10 animate-[fadeIn_0.2s_ease-out]"
            >
              <span className={`material-symbols-outlined text-[20px] icon-filled ${meta.color}`}>
                {meta.icon}
              </span>
              <span className="font-label-md text-label-md">{t.message}</span>
            </div>
          );
        })}
      </div>
    </ToastContext.Provider>
  );
}

export function useToast() {
  return useContext(ToastContext);
}
