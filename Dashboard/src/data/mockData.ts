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

export const INITIAL_USERS: AdminUser[] = [
  {
    id: '#US-904128',
    name: 'Sarah Jenkins',
    email: 'sarah.wellness@sehati.app',
    avatar:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCBU1e9RUmgVXgf_pzOQQTkz1aKYopZZWYP8hjCbyDwAkFR5Ej0aDhbovjyUZjZ67gZj-7C0o6VIgqSthWc3607fKiSci-sIfXV_0xdHqUZTOau8dVfi3MuZEK2HxrK0ff-RhFByc9m5grOe4r_EhYLxGSkyUG6RGzikcJGlRdg7vINEnqzyGpRN55faIncMuujvyIUFcS_UWBv42jVq7O2Orhf5X7qre_o3JsBFb8B',
    initials: 'SJ',
    joined: 'Oct 01, 2024',
    joinedAgo: '28 days ago',
    age: 28,
    gender: 'F',
    heightCm: 168,
    goal: 'Weight Loss',
    goalDetail: 'Weight Loss (58.0 kg target)',
    targetWeightKg: 58.0,
    currentWeightKg: 61.2,
    baselineWeightKg: 64.5,
    caloriesTarget: 1750,
    proteinG: 110,
    carbsG: 195,
    fatsG: 58,
    streakDays: 12,
    streakBadge: 'Top 5% Consistency',
    activityLevel: 'Moderate',
    status: 'Active',
    recentScansCount: 94,
    recentMeals: [
      { name: 'Hass Avocado & Poached Eggs', time: 'Today, 08:30 AM', confidence: '98.4%', kcal: 410, icon: 'nutrition' },
      { name: 'Grilled Salmon & Wild Rice', time: 'Yesterday, 07:15 PM', confidence: '96.1%', kcal: 580, icon: 'set_meal' },
    ],
  },
  {
    id: '#US-904129',
    name: 'Marcus Vance',
    email: 'marcus.v@example.com',
    avatar:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuCXyXf2aN0ERWerMA3figTgO1uzbRa8JKZk4POCiL-4g_j4blWInntit1n-jXL9Wz31EPXrCXXL7Go0LmBjD6KzMd_xKYBvlMDXCj5HMONuATfuQhBDHG-VAsG-yKkJT1yxWZeMtQBeK3Lowqm4h3-5BrtXaZ0cPvJqhi4UQsbvTuoo95lzlMhm9PBC6hRG87rX_X8117qNeoIOmcBbGZof3slOgSS34JVo_Po4GwTk',
    initials: 'MV',
    joined: 'Sep 14, 2024',
    joinedAgo: '45 days ago',
    age: 26,
    gender: 'M',
    heightCm: 181,
    goal: 'Muscle Gain',
    goalDetail: 'Muscle Gain (75.0 kg target)',
    targetWeightKg: 75.0,
    currentWeightKg: 71.4,
    baselineWeightKg: 68.8,
    caloriesTarget: 2400,
    proteinG: 185,
    carbsG: 260,
    fatsG: 70,
    streakDays: 28,
    streakBadge: 'Hypertrophy Cohort',
    activityLevel: 'Very Active',
    status: 'Active',
    recentScansCount: 142,
    recentMeals: [
      { name: 'Lean Beef Stir-Fry & Brown Rice', time: 'Today, 01:10 PM', confidence: '97.2%', kcal: 620, icon: 'skillet' },
      { name: 'Whey Isolate & Almond Smoothie', time: 'Today, 09:45 AM', confidence: '99.0%', kcal: 390, icon: 'local_drink' },
    ],
  },
  {
    id: '#US-882310',
    name: 'Elena Rostova',
    email: 'elena.r@example.org',
    avatar:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuBVRS6toSEDL4ii9veLA2zpEBZTtB1C5SazTHT46nrkW7VhLAG4kOWwSdT2sLwJfp7te8lcZnRyC-e9NyHH3jk91XKyVUUbSw4eA4PGCwmCG58WJ8gn9Ja9GG0H40I4YRl6hB8Nlupp05n9EtVcJ0p5wbNrxXFYIZz8T9C49Zw2MWp2Dth2HZA1UL2S3eMNxc0zwvMaM781z8-ct4kwRfZm44k7nZ_KjLHMRAdUHBWa',
    initials: 'ER',
    joined: 'Aug 20, 2024',
    joinedAgo: '70 days ago',
    age: 31,
    gender: 'F',
    heightCm: 170,
    goal: 'Weight Loss',
    goalDetail: 'Weight Loss (62.0 kg target)',
    targetWeightKg: 62.0,
    currentWeightKg: 66.8,
    baselineWeightKg: 69.5,
    caloriesTarget: 1600,
    proteinG: 105,
    carbsG: 160,
    fatsG: 55,
    streakDays: 3,
    activityLevel: 'Light',
    status: 'Active',
    recentScansCount: 51,
    recentMeals: [
      { name: 'Mediterranean Quinoa Salad', time: 'Today, 12:35 PM', confidence: '94.8%', kcal: 440, icon: 'eco' },
    ],
  },
  {
    id: '#US-771924',
    name: 'David Kim',
    email: 'd.kim99@example.net',
    initials: 'DK',
    joined: 'Jul 08, 2024',
    joinedAgo: '112 days ago',
    age: 34,
    gender: 'M',
    heightCm: 176,
    goal: 'Maintenance',
    goalDetail: 'Maintenance',
    targetWeightKg: 68.0,
    currentWeightKg: 68.0,
    baselineWeightKg: 68.4,
    caloriesTarget: 2100,
    proteinG: 130,
    carbsG: 230,
    fatsG: 70,
    streakDays: 0,
    activityLevel: 'Sedentary',
    status: 'Inactive',
    inactiveNote: 'Inactive (42 days)',
    recentScansCount: 19,
  },
  {
    id: '#US-652011',
    name: 'Tyler Brooks',
    email: 'tyler.spam99@example.com',
    initials: 'TB',
    joined: 'Oct 12, 2024',
    joinedAgo: '16 days ago',
    age: 24,
    gender: 'M',
    heightCm: 178,
    goal: 'Undefined',
    goalDetail: 'Undefined',
    streakDays: 0,
    activityLevel: 'Sedentary',
    status: 'Suspended',
    inactiveNote: 'Flagged automated spam uploads',
    recentScansCount: 0,
  },
  {
    id: '#US-912044',
    name: 'Amira Al-Mansoor',
    email: 'amira.m@sehati.app',
    avatar:
      'https://lh3.googleusercontent.com/aida-public/AB6AXuB00GBsoFl4aTWuxxYYVIy8CSFmacaR7t6kUQnJ6iO3aLYOJpjxul_5fPXAICKGMqwybCGCCK882tjjVEBGiIoC8lcqkjBfRINzP6RR9nO7xwc3BFDPlATjoxgVc5mUhYsZWKcD98wr1cP6YnK51irZy2RXDFf2M3ZdYww7jA0JqvSXpSe-c2ov3LELrTky-gzmK_Dpjt9jd4Jt1GIeylG4qG0tRQasq4qpqkJgY8ap',
    initials: 'AM',
    joined: 'Oct 05, 2024',
    joinedAgo: '24 days ago',
    age: 32,
    gender: 'F',
    heightCm: 165,
    goal: 'Weight Loss',
    goalDetail: 'Weight Loss (55.0 kg target)',
    targetWeightKg: 55.0,
    currentWeightKg: 59.4,
    baselineWeightKg: 62.0,
    caloriesTarget: 1650,
    proteinG: 115,
    carbsG: 170,
    fatsG: 54,
    streakDays: 19,
    streakBadge: 'Consistent Logger',
    activityLevel: 'Moderate',
    status: 'Active',
    recentScansCount: 78,
    recentMeals: [
      { name: 'Overnight Oats with Chia & Berries', time: 'Today, 07:50 AM', confidence: '98.9%', kcal: 350, icon: 'breakfast_dining' },
    ],
  },
];

export interface HeaderNotification {
  id: string;
  title: string;
  detail: string;
  time: string;
  type: 'report' | 'submission' | 'ai' | 'system';
  route: string;
  unread: boolean;
}

export const INITIAL_NOTIFICATIONS: HeaderNotification[] = [
  {
    id: 'n1',
    title: 'High-Priority Calorie Discrepancy (#REP-2024-881)',
    detail: 'Sarah Jenkins flagged Almond Granola Bar (+85 kcal mismatch).',
    time: '12 mins ago',
    type: 'report',
    route: '/admin/reports-management',
    unread: true,
  },
  {
    id: 'n2',
    title: '12 Product Submissions Awaiting Review',
    detail: 'NutriCrunch Almond Protein Bar (94% OCR match) ready for approval.',
    time: '14 mins ago',
    type: 'submission',
    route: '/admin/product-submissions',
    unread: true,
  },
  {
    id: 'n3',
    title: 'Vision AI Fallback Intercept (#ERR-3091)',
    detail: 'ERR_BLURRY_IMAGE triggered safe manual fallback (Conf: 0.284).',
    time: '22 mins ago',
    type: 'ai',
    route: '/admin/ai-monitoring',
    unread: true,
  },
  {
    id: 'n4',
    title: 'Security Guardbot Blocked Brute Attempt',
    detail: '3 invalid OTP rounds from 185.220.101.5 mitigated automatically.',
    time: '1 hr ago',
    type: 'system',
    route: '/admin/activity-logs',
    unread: true,
  },
];

export const SEARCHABLE_ENTITIES = [
  { label: 'Admin Dashboard', sub: 'Core Overview • Real-time KPIs & charts', route: '/admin', icon: 'grid_view' },
  { label: 'Reports & Analytics', sub: 'Core Overview • Cohort adherence & scheduled digests', route: '/admin/reports-analytics', icon: 'trending_up' },
  { label: 'Sarah Jenkins (#US-904128)', sub: 'User Management • Active Tracker • 1,750 kcal', route: '/admin/users?user=sarah', icon: 'person' },
  { label: 'Marcus Vance (#US-904129)', sub: 'User Management • Muscle Gain • 2,400 kcal', route: '/admin/users?user=marcus', icon: 'person' },
  { label: 'Almond Granola Bar (#REP-2024-881)', sub: 'Reports Management • High Severity Flag', route: '/admin/reports-management', icon: 'flag' },
  { label: 'Activity Logs & Audit Trail', sub: 'User & Safety • SHA-256 Verified Events', route: '/admin/activity-logs', icon: 'description' },
  { label: 'Organic Hass Avocado (033383002159)', sub: 'Food & Products • Verified • 160 kcal', route: '/admin/food-products', icon: 'restaurant' },
  { label: 'NutriCrunch Almond Protein Bar (#SUB-2024-8842)', sub: 'Product Submissions • 94% OCR Match', route: '/admin/product-submissions', icon: 'barcode_scanner' },
  { label: 'Understanding Macronutrient Ratios', sub: 'Nutrition Content • Published Article • EN + AR', route: '/admin/nutrition-content', icon: 'menu_book' },
  { label: 'High-Protein Mediterranean Cut', sub: 'Meal Plans • 1,800 kcal/day • 12,400 active users', route: '/admin/meal-plans', icon: 'calendar_today' },
  { label: 'Smart Swap: Greek Yogurt for Sour Cream', sub: 'Tips & Recommendations • 84% Engagement', route: '/admin/tips-recommendations', icon: 'lightbulb' },
  { label: 'AI Monitoring & #ERR-3091 Trace', sub: 'Engine & System • Vision v2.4 & Forecaster v1.9', route: '/admin/ai-monitoring', icon: 'memory' },
  { label: 'Roles & Access Permissions (RBAC)', sub: 'Engine & System • 4 Roles • 27 Staff', route: '/admin/roles-permissions', icon: 'admin_panel_settings' },
  { label: 'System Settings & Calibration', sub: 'Engine & System • Confidence Threshold & Webhooks', route: '/admin/system-settings', icon: 'settings' },
  { label: 'Web Admin Shell Architecture', sub: 'Design & Layout Spec • 4 Domains', route: '/admin/shell-architecture', icon: 'desktop_windows' },
  { label: 'Mobile Companion Profile Settings', sub: 'Screen 23 • Sarah Al-Mansoor Mobile Preview', route: '/admin/mobile-profile-preview', icon: 'smartphone' },
];
