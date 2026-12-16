import React, { Suspense, lazy } from 'react';
import { Navigate, Route, Routes } from 'react-router-dom';
import { AdminGuard } from './components/AdminGuard';
import { AdminShell } from './components/AdminShell';
import { AuthProvider } from './context/AuthContext';
import { LanguageProvider } from './context/LanguageContext';
import { ToastProvider } from './context/ToastContext';

const LandingPage = lazy(() =>
  import('./pages/LandingPage').then((m) => ({ default: m.LandingPage }))
);
const AdminLoginPage = lazy(() =>
  import('./pages/AdminLoginPage').then((m) => ({ default: m.AdminLoginPage }))
);
const AdminDashboardPage = lazy(() =>
  import('./pages/AdminDashboardPage').then((m) => ({ default: m.AdminDashboardPage }))
);
const ReportsAnalyticsPage = lazy(() =>
  import('./pages/ReportsAnalyticsPage').then((m) => ({ default: m.ReportsAnalyticsPage }))
);
const UserManagementPage = lazy(() =>
  import('./pages/UserManagementPage').then((m) => ({ default: m.UserManagementPage }))
);
const ReportsManagementPage = lazy(() =>
  import('./pages/ReportsManagementPage').then((m) => ({ default: m.ReportsManagementPage }))
);
const ActivityLogsPage = lazy(() =>
  import('./pages/ActivityLogsPage').then((m) => ({ default: m.ActivityLogsPage }))
);
const FoodProductsPage = lazy(() =>
  import('./pages/FoodProductsPage').then((m) => ({ default: m.FoodProductsPage }))
);
const ProductSubmissionsPage = lazy(() =>
  import('./pages/ProductSubmissionsPage').then((m) => ({ default: m.ProductSubmissionsPage }))
);
const NutritionContentPage = lazy(() =>
  import('./pages/NutritionContentPage').then((m) => ({ default: m.NutritionContentPage }))
);
const MealPlansPage = lazy(() =>
  import('./pages/MealPlansPage').then((m) => ({ default: m.MealPlansPage }))
);
const TipsRecommendationsPage = lazy(() =>
  import('./pages/TipsRecommendationsPage').then((m) => ({ default: m.TipsRecommendationsPage }))
);
const AiMonitoringPage = lazy(() =>
  import('./pages/AiMonitoringPage').then((m) => ({ default: m.AiMonitoringPage }))
);
const RolesPermissionsPage = lazy(() =>
  import('./pages/RolesPermissionsPage').then((m) => ({ default: m.RolesPermissionsPage }))
);
const SystemSettingsPage = lazy(() =>
  import('./pages/SystemSettingsPage').then((m) => ({ default: m.SystemSettingsPage }))
);
const ShellArchitecturePage = lazy(() =>
  import('./pages/ShellArchitecturePage').then((m) => ({ default: m.ShellArchitecturePage }))
);
const MobileProfilePreviewPage = lazy(() =>
  import('./pages/MobileProfilePreviewPage').then((m) => ({ default: m.MobileProfilePreviewPage }))
);

function RouteLoadingFallback() {
  return (
    <div className="min-h-[45vh] flex items-center justify-center p-8">
      <div className="flex items-center gap-3 px-4 py-2.5 rounded-2xl bg-surface-container-lowest border border-[#E2E8F0] shadow-xs">
        <div className="w-4 h-4 rounded-full border-2 border-primary border-t-transparent animate-spin" />
        <span className="font-body-sm text-on-surface-variant">Loading view...</span>
      </div>
    </div>
  );
}

function AdminRoutes() {
  return (
    <AdminGuard>
      <AdminShell>
        <Suspense fallback={<RouteLoadingFallback />}>
          <Routes>
            <Route index element={<AdminDashboardPage />} />
            <Route path="reports-analytics" element={<ReportsAnalyticsPage />} />
            <Route path="users" element={<UserManagementPage />} />
            <Route path="reports-management" element={<ReportsManagementPage />} />
            <Route path="activity-logs" element={<ActivityLogsPage />} />
            <Route path="food-products" element={<FoodProductsPage />} />
            <Route path="product-submissions" element={<ProductSubmissionsPage />} />
            <Route path="nutrition-content" element={<NutritionContentPage />} />
            <Route path="meal-plans" element={<MealPlansPage />} />
            <Route path="tips-recommendations" element={<TipsRecommendationsPage />} />
            <Route path="ai-monitoring" element={<AiMonitoringPage />} />
            <Route path="roles-permissions" element={<RolesPermissionsPage />} />
            <Route path="system-settings" element={<SystemSettingsPage />} />
            <Route path="shell-architecture" element={<ShellArchitecturePage />} />
            <Route path="mobile-profile-preview" element={<MobileProfilePreviewPage />} />
            <Route path="*" element={<Navigate to="/admin" replace />} />
          </Routes>
        </Suspense>
      </AdminShell>
    </AdminGuard>
  );
}

export function App() {
  return (
    <LanguageProvider>
      <ToastProvider>
        <AuthProvider>
          <Suspense fallback={<RouteLoadingFallback />}>
            <Routes>
              <Route path="/" element={<LandingPage />} />
              <Route path="/login" element={<AdminLoginPage />} />
              <Route path="/admin/*" element={<AdminRoutes />} />
              <Route path="*" element={<Navigate to="/" replace />} />
            </Routes>
          </Suspense>
        </AuthProvider>
      </ToastProvider>
    </LanguageProvider>
  );
}

export default App;
