import React from 'react';
import { Navigate, Route, Routes } from 'react-router-dom';
import { AdminShell } from './components/AdminShell';
import { ToastProvider } from './context/ToastContext';
import { ActivityLogsPage } from './pages/ActivityLogsPage';
import { AdminDashboardPage } from './pages/AdminDashboardPage';
import { AiMonitoringPage } from './pages/AiMonitoringPage';
import { FoodProductsPage } from './pages/FoodProductsPage';
import { MealPlansPage } from './pages/MealPlansPage';
import { MobileProfilePreviewPage } from './pages/MobileProfilePreviewPage';
import { NutritionContentPage } from './pages/NutritionContentPage';
import { ProductSubmissionsPage } from './pages/ProductSubmissionsPage';
import { ReportsAnalyticsPage } from './pages/ReportsAnalyticsPage';
import { ReportsManagementPage } from './pages/ReportsManagementPage';
import { RolesPermissionsPage } from './pages/RolesPermissionsPage';
import { ShellArchitecturePage } from './pages/ShellArchitecturePage';
import { SystemSettingsPage } from './pages/SystemSettingsPage';
import { TipsRecommendationsPage } from './pages/TipsRecommendationsPage';
import { UserManagementPage } from './pages/UserManagementPage';

export function App() {
  return (
    <ToastProvider>
      <AdminShell>
        <Routes>
          <Route path="/" element={<AdminDashboardPage />} />
          <Route path="/reports-analytics" element={<ReportsAnalyticsPage />} />
          <Route path="/users" element={<UserManagementPage />} />
          <Route path="/reports-management" element={<ReportsManagementPage />} />
          <Route path="/activity-logs" element={<ActivityLogsPage />} />
          <Route path="/food-products" element={<FoodProductsPage />} />
          <Route path="/product-submissions" element={<ProductSubmissionsPage />} />
          <Route path="/nutrition-content" element={<NutritionContentPage />} />
          <Route path="/meal-plans" element={<MealPlansPage />} />
          <Route path="/tips-recommendations" element={<TipsRecommendationsPage />} />
          <Route path="/ai-monitoring" element={<AiMonitoringPage />} />
          <Route path="/roles-permissions" element={<RolesPermissionsPage />} />
          <Route path="/system-settings" element={<SystemSettingsPage />} />
          <Route path="/shell-architecture" element={<ShellArchitecturePage />} />
          <Route path="/mobile-profile-preview" element={<MobileProfilePreviewPage />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </AdminShell>
    </ToastProvider>
  );
}

export default App;
