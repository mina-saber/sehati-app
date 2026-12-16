export interface AdminUser {
  id: string;
  name: string;
  email: string;
  avatar?: string;
  initials: string;
  joined: string;
  joinedAgo: string;
  age: number;
  gender: string;
  heightCm: number;
  goal: 'Weight Loss' | 'Muscle Gain' | 'Maintenance' | 'Undefined';
  goalDetail: string;
  targetWeightKg?: number;
  currentWeightKg?: number;
  baselineWeightKg?: number;
  caloriesTarget?: number;
  proteinG?: number;
  carbsG?: number;
  fatsG?: number;
  streakDays: number;
  streakBadge?: string;
  activityLevel: 'Sedentary' | 'Light' | 'Moderate' | 'Very Active';
  status: 'Active' | 'Inactive' | 'Suspended';
  inactiveNote?: string;
  recentScansCount?: number;
  recentMeals?: { name: string; time: string; confidence: string; kcal: number; icon: string }[];
}

export interface HeaderNotification {
  id: string;
  title: string;
  detail: string;
  time: string;
  type: 'report' | 'submission' | 'ai' | 'system';
  route: string;
  unread: boolean;
}

export const SEARCHABLE_ENTITIES = [
  { label: 'Admin Dashboard', sub: 'Core Overview • Real-time KPIs & charts', route: '/admin', icon: 'grid_view' },
  { label: 'Reports & Analytics', sub: 'Core Overview • Live adherence & popular meals', route: '/admin/reports-analytics', icon: 'trending_up' },
  { label: 'User Management', sub: 'User & Safety • Directory & moderation', route: '/admin/users', icon: 'group' },
  { label: 'Reports Management', sub: 'User & Safety • Flagged items & complaints', route: '/admin/reports-management', icon: 'flag' },
  { label: 'Activity Logs & Audit Trail', sub: 'User & Safety • Live administrative events', route: '/admin/activity-logs', icon: 'description' },
  { label: 'Food & Products', sub: 'Food & Nutrition • Verified food database', route: '/admin/food-products', icon: 'restaurant' },
  { label: 'Product Submissions', sub: 'Food & Nutrition • Barcode review queue', route: '/admin/product-submissions', icon: 'barcode_scanner' },
  { label: 'Nutrition Content', sub: 'Food & Nutrition • Meals & recipes CMS', route: '/admin/nutrition-content', icon: 'menu_book' },
  { label: 'Meal Plans', sub: 'Food & Nutrition • Plan templates', route: '/admin/meal-plans', icon: 'calendar_today' },
  { label: 'Tips & Recommendations', sub: 'Food & Nutrition • Smart coaching nudges', route: '/admin/tips-recommendations', icon: 'lightbulb' },
  { label: 'AI Monitoring', sub: 'Engine & System • Scan & weight model telemetry', route: '/admin/ai-monitoring', icon: 'memory' },
  { label: 'Roles & Access Permissions (RBAC)', sub: 'Engine & System • Roles & staff access', route: '/admin/roles-permissions', icon: 'admin_panel_settings' },
  { label: 'System Settings', sub: 'Engine & System • Thresholds & platform config', route: '/admin/system-settings', icon: 'settings' },
];
