import React, { useEffect, useMemo, useState } from 'react';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import { fetchAiMonitoringData, formatRelativeTime } from '../services/adminApi';

interface AiErrorRow {
  id: string;
  reqId: string;
  service: 'Food Recognition' | 'Weight Prediction';
  code: string;
  detail: string;
  timestamp: string;
  fallback: string;
  resolved: boolean;
  device: string;
  confidence: string;
  latency: string;
  img?: string;
  jsonPayload: string;
}

const INITIAL_ERRORS: AiErrorRow[] = [
  {
    id: '#ERR-3091',
    reqId: '#REQ-89410',
    service: 'Food Recognition',
    code: 'ERR_BLURRY_IMAGE / Low Confidence',
    detail: 'Camera motion artifact (confidence score 0.28 < threshold 0.65)',
    timestamp: 'Today, 14:22:04',
    fallback: 'Handled (Fallback to Manual Prompt)',
    resolved: false,
    device: 'iPhone 15 Pro (iOS 17.5.1)',
    confidence: '0.284',
    latency: '264 ms',
    img: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCh_jNFe4VPEtcGYjTxgSEG5qNBNUENmPCc5Yh1zbClGEw2E_Dfqx1MguvI4fa2d_kRRf1x2ff2rXJzd5S1LLf8W_jwVTKHFinGXGGv7xJHuRHEw_Tlo-Ej9JBCh2y8uIdgo82QUCJIdMC7n71SIJuJCog_pxDL0fUY-1WvRSbAlcVkMQ9fe_A-f6Xi7fb-a2Ibc2kD5XNhyVpP7MfzoyIIBRvBMyob9gXV2ywrKbu5',
    jsonPayload: `{
  "error_id": "ERR-3091",
  "request_id": "REQ-89410",
  "service": "vision_classifier_v2.4",
  "error_code": "ERR_BLURRY_IMAGE",
  "severity": "LOW",
  "metrics": {
    "motion_blur_score": 0.742,
    "confidence_top1": 0.284,
    "suggested_candidates": ["Mixed Vegetable Curry", "Salona Stew"],
    "client_device": "iPhone15,2",
    "latency_ms": 264
  },
  "fallback_strategy": "MANUAL_CORRECTION_DIALOG",
  "resolved": false
}`,
  },
  {
    id: '#ERR-3088',
    reqId: '#REQ-89390',
    service: 'Weight Prediction',
    code: 'ERR_INPUT_OUT_OF_BOUNDS',
    detail: 'Negative Caloric Target entered by client app sync payload',
    timestamp: 'Today, 13:45:18',
    fallback: 'Logged & Discarded',
    resolved: false,
    device: 'Samsung S24 (Android 14)',
    confidence: 'N/A',
    latency: '98 ms',
    jsonPayload: `{
  "error_id": "ERR-3088",
  "request_id": "REQ-89390",
  "service": "metabolic_forecaster_v1.9",
  "error_code": "ERR_INPUT_OUT_OF_BOUNDS",
  "severity": "MEDIUM",
  "payload_field": "daily_kcal_target",
  "value_received": -420,
  "fallback_strategy": "DISCARD_AND_USE_PREVIOUS_BASELINE",
  "resolved": false
}`,
  },
  {
    id: '#ERR-3082',
    reqId: '#REQ-89355',
    service: 'Food Recognition',
    code: 'ERR_INFERENCE_TIMEOUT (>1200ms)',
    detail: 'Network ingress delay on 4K uncompressed payload stream',
    timestamp: 'Today, 11:12:30',
    fallback: 'Retried Successfully',
    resolved: true,
    device: 'Pixel 8 Pro (Android 14)',
    confidence: '0.941',
    latency: '1,240 ms',
    jsonPayload: `{
  "error_id": "ERR-3082",
  "request_id": "REQ-89355",
  "service": "vision_classifier_v2.4",
  "error_code": "ERR_INFERENCE_TIMEOUT",
  "retry_attempt": 1,
  "retry_status": "200 OK",
  "resolved": true
}`,
  },
  {
    id: '#ERR-3075',
    reqId: '#REQ-89312',
    service: 'Food Recognition',
    code: 'ERR_OCR_UNREADABLE_LABEL',
    detail: 'Package glare obstructed sodium and macronutrient table',
    timestamp: 'Today, 09:05:44',
    fallback: 'Routed to Product Moderation Queue',
    resolved: false,
    device: 'iPhone 14 (iOS 17.4)',
    confidence: '0.412',
    latency: '310 ms',
    jsonPayload: `{
  "error_id": "ERR-3075",
  "request_id": "REQ-89312",
  "service": "ocr_nutrition_scanner_v2.0",
  "error_code": "ERR_OCR_UNREADABLE_LABEL",
  "glare_index": 0.89,
  "routed_queue": "product_submissions",
  "resolved": false
}`,
  },
];

const ACTIVITY_ROWS = [
  { req: '#REQ-89410', service: 'Food Recognition', user: 'USR-41092', time: 'Today, 14:38:12', ms: '264ms', status: 'Completed 200 OK' },
  { req: '#REQ-89409', service: 'Weight Prediction', user: 'USR-88219', time: 'Today, 14:37:45', ms: '138ms', status: 'Completed 200 OK' },
  { req: '#REQ-89408', service: 'Food Recognition', user: 'USR-30914', time: 'Today, 14:36:10', ms: '312ms', status: 'Completed 200 OK' },
  { req: '#REQ-89407', service: 'Weight Prediction', user: 'USR-19920', time: 'Today, 14:35:22', ms: '145ms', status: 'Completed 200 OK' },
  { req: '#REQ-89406', service: 'Food Recognition', user: 'USR-76123', time: 'Today, 14:33:50', ms: '480ms', status: 'Completed 200 OK' },
];

export function AiMonitoringPage() {
  const { showToast } = useToast();
  const [timeRange, setTimeRange] = useState('24h');
  const [modelFilter, setModelFilter] = useState('all');
  const [activityFilter, setActivityFilter] = useState<'all' | 'Food Recognition' | 'Weight Prediction'>('all');
  const [errors, setErrors] = useState<AiErrorRow[]>([]);
  const [activityRows, setActivityRows] = useState<
    { req: string; service: string; user: string; time: string; ms: string; status: string }[]
  >([]);
  const [inspectedErrorId, setInspectedErrorId] = useState<string | null>(null);

  useEffect(() => {
    let active = true;
    fetchAiMonitoringData()
      .then(({ scans, predictions }) => {
        if (!active) return;
        const flaggedErrors: AiErrorRow[] = scans
          .filter((s) => s.status !== 'completed' || s.userCorrected || s.errorCode != null)
          .map((s) => ({
            id: `#${s.id.slice(0, 6).toUpperCase()}`,
            reqId: s.id.slice(0, 10),
            service: 'Food Recognition',
            code: s.errorCode || (s.userCorrected ? 'USER_CORRECTED_OUTPUT' : 'SCAN_FALLBACK'),
            detail: `${s.detectedTitle || 'Food scan'} • ${s.calories ?? 0} kcal`,
            timestamp: formatRelativeTime(s.createdAt),
            fallback: s.userCorrected ? 'User Corrected' : 'Fallback Applied',
            resolved: s.status === 'completed',
            device: s.modelVersion || 'vision-v2',
            confidence: s.confidenceScore != null ? s.confidenceScore.toFixed(2) : 'N/A',
            latency: 'Live',
            img: s.imageUrl ?? undefined,
            jsonPayload: JSON.stringify(s, null, 2),
          }));

        const scanActivity = scans.map((s) => ({
          req: `#SCN-${s.id.slice(0, 6).toUpperCase()}`,
          service: 'Food Recognition',
          user: s.userId.slice(0, 8),
          time: formatRelativeTime(s.createdAt),
          ms: s.confidenceScore != null ? `${Math.round(s.confidenceScore * 100)}% conf` : 'N/A',
          status: s.status,
        }));
        const predActivity = predictions.map((p) => ({
          req: `#WGT-${p.id.slice(0, 6).toUpperCase()}`,
          service: 'Weight Prediction',
          user: p.userId.slice(0, 8),
          time: formatRelativeTime(p.createdAt),
          ms: `${p.predictedWeightKg} kg (${p.horizonDays}d)`,
          status: 'Completed 200 OK',
        }));

        setErrors(flaggedErrors);
        setActivityRows([...scanActivity, ...predActivity]);
      })
      .catch((err) => {
        if (active) showToast(`Failed to load AI telemetry: ${String(err)}`, 'error');
      });
    return () => {
      active = false;
    };
  }, [showToast]);

  const filteredActivity = useMemo(
    () =>
      activityRows.filter(
        (r) => activityFilter === 'all' || r.service === activityFilter
      ),
    [activityRows, activityFilter]
  );

  const inspectedError = errors.find((e) => e.id === inspectedErrorId) ?? null;

  const markResolved = (id: string) => {
    setErrors((prev) => prev.map((e) => (e.id === id ? { ...e, resolved: true } : e)));
    setInspectedErrorId(null);
    showToast(`Inference error ${id} marked as resolved.`);
  };

  return (
    <div className="p-4 lg:p-space-lg max-w-[1440px] mx-auto w-full flex flex-col gap-space-lg">
      {/* Page Header */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-space-md">
        <div className="flex flex-col gap-1">
          <div className="flex items-center gap-2 text-outline font-label-sm uppercase tracking-wider">
            <span>Engine &amp; System</span>
            <span>/</span>
            <span className="text-primary font-bold">AI Monitoring</span>
          </div>
          <h1 className="font-headline-md text-headline-md text-on-surface tracking-tight">
            AI Engine Monitoring &amp; Telemetry
          </h1>
          <p className="font-body-md text-on-surface-variant max-w-3xl">
            Real-time operational health, inference throughput, latency distribution, model
            performance, and anomaly diagnostics for SEHATI Vision &amp; Metabolic engines.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-space-sm">
          <div className="flex items-center gap-2 px-3 py-2 rounded-full bg-surface-container-lowest shadow-sm border border-[#E2E8F0]">
            <span className="relative flex h-2.5 w-2.5">
              <span className="animate-ping absolute inline-flex h-full w-full rounded-full bg-primary opacity-75" />
              <span className="relative inline-flex rounded-full h-2.5 w-2.5 bg-primary" />
            </span>
            <span className="font-label-sm text-on-surface font-semibold">
              Telemetry Streaming Live
            </span>
          </div>

          <select
            value={timeRange}
            onChange={(e) => setTimeRange(e.target.value)}
            className="h-10 px-3.5 rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface shadow-sm font-label-sm cursor-pointer focus:outline-none"
          >
            <option value="1h">Last 1 Hour</option>
            <option value="6h">Last 6 Hours</option>
            <option value="24h">Last 24 Hours</option>
            <option value="7d">Last 7 Days</option>
          </select>

          <select
            value={modelFilter}
            onChange={(e) => setModelFilter(e.target.value)}
            className="h-10 px-3.5 rounded-xl bg-surface-container-lowest border border-[#E2E8F0] text-on-surface shadow-sm font-label-sm cursor-pointer focus:outline-none"
          >
            <option value="all">All Models</option>
            <option value="vision">Vision v2.4 (Food Recog)</option>
            <option value="forecaster">Forecaster v1.9 (Weight)</option>
            <option value="ocr">OCR Scanner v2.0</option>
          </select>

          <button
            type="button"
            onClick={() => showToast(`Exported AI telemetry metrics (${timeRange}).`)}
            className="h-10 px-4 rounded-xl bg-primary text-on-primary hover:bg-primary-container font-label-md flex items-center gap-2 shadow-sm cursor-pointer"
          >
            <span className="material-symbols-outlined text-[18px]">download</span>
            <span>Export Telemetry</span>
          </button>
        </div>
      </div>

      {/* Section 1: Core AI Services */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-space-md">
        <div className="rounded-xl bg-surface-container-lowest p-space-md shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div>
            <div className="flex items-start justify-between mb-space-sm">
              <div className="flex items-center gap-3">
                <div className="w-12 h-12 rounded-xl bg-primary/10 text-primary flex items-center justify-center">
                  <span className="material-symbols-outlined text-[26px]">
                    center_focus_strong
                  </span>
                </div>
                <div>
                  <div className="flex items-center gap-2 flex-wrap">
                    <h3 className="font-title-md text-on-surface font-semibold">
                      Food Recognition Engine
                    </h3>
                    <span className="px-2 py-0.5 rounded-full bg-surface-container font-label-sm text-[11px] text-outline">
                      Vision Model v2.4
                    </span>
                  </div>
                  <span className="font-body-sm text-on-surface-variant">
                    Convolutional visual nutrient classification &amp; volumetrics
                  </span>
                </div>
              </div>
              <span className="flex items-center gap-1.5 px-3 py-1 rounded-full bg-primary/10 text-primary font-label-sm font-semibold">
                <span className="w-2 h-2 rounded-full bg-primary" />
                Operational
              </span>
            </div>
            <div className="grid grid-cols-4 gap-2 mt-4 bg-surface-container-low rounded-xl p-3">
              <div>
                <span className="font-body-sm text-outline block">24h Uptime</span>
                <span className="font-title-sm font-bold">99.94%</span>
              </div>
              <div>
                <span className="font-body-sm text-outline block">Load / Today</span>
                <span className="font-title-sm font-bold">18,420</span>
              </div>
              <div>
                <span className="font-body-sm text-outline block">Avg Latency</span>
                <span className="font-title-sm text-primary font-bold">285ms</span>
              </div>
              <div>
                <span className="font-body-sm text-outline block">Accuracy</span>
                <span className="font-title-sm font-bold">95.4%</span>
              </div>
            </div>
          </div>
          <div className="mt-4 flex items-center justify-between text-outline font-body-sm pt-2">
            <span className="text-primary flex items-center gap-1">
              <span className="material-symbols-outlined text-[16px]">verified</span>
              Clinical Benchmark Certified (95.0% SLA)
            </span>
            <span className="font-label-sm text-[11px] uppercase">P95: 382ms</span>
          </div>
        </div>

        <div className="rounded-xl bg-surface-container-lowest p-space-md shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between">
          <div>
            <div className="flex items-start justify-between mb-space-sm">
              <div className="flex items-center gap-3">
                <div className="w-12 h-12 rounded-xl bg-tertiary-fixed text-tertiary flex items-center justify-center">
                  <span className="material-symbols-outlined text-[26px]">query_stats</span>
                </div>
                <div>
                  <div className="flex items-center gap-2 flex-wrap">
                    <h3 className="font-title-md text-on-surface font-semibold">
                      Weight &amp; Metabolic Prediction Engine
                    </h3>
                    <span className="px-2 py-0.5 rounded-full bg-surface-container font-label-sm text-[11px] text-outline">
                      Forecaster v1.9
                    </span>
                  </div>
                  <span className="font-body-sm text-on-surface-variant">
                    Caloric burn, metabolic inertia, and longitudinal delta predictor
                  </span>
                </div>
              </div>
              <span className="flex items-center gap-1.5 px-3 py-1 rounded-full bg-primary/10 text-primary font-label-sm font-semibold">
                <span className="w-2 h-2 rounded-full bg-primary" />
                Operational
              </span>
            </div>
            <div className="grid grid-cols-4 gap-2 mt-4 bg-surface-container-low rounded-xl p-3">
              <div>
                <span className="font-body-sm text-outline block">24h Uptime</span>
                <span className="font-title-sm font-bold">99.88%</span>
              </div>
              <div>
                <span className="font-body-sm text-outline block">Load / Today</span>
                <span className="font-title-sm font-bold">6,210</span>
              </div>
              <div>
                <span className="font-body-sm text-outline block">Avg Latency</span>
                <span className="font-title-sm text-secondary font-bold">142ms</span>
              </div>
              <div>
                <span className="font-body-sm text-outline block">Accuracy</span>
                <span className="font-title-sm font-bold">92.1%</span>
              </div>
            </div>
          </div>
          <div className="mt-4 flex items-center justify-between text-outline font-body-sm pt-2">
            <span className="text-secondary flex items-center gap-1">
              <span className="material-symbols-outlined text-[16px]">tune</span>
              Target Error Margin: ±0.5kg across 30d forecasts
            </span>
            <span className="font-label-sm text-[11px] uppercase">P95: 210ms</span>
          </div>
        </div>
      </div>

      {/* Section 2: 5 Performance KPIs */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-space-md">
        {[
          { label: 'Total AI Requests', val: '24,630', sub: '+14.2% vs yesterday', icon: 'dynamic_feed', cls: 'text-primary' },
          { label: 'Successful Requests', val: '24,574', sub: '99.77% success rate', icon: 'check_circle', cls: 'text-primary' },
          { label: 'Failed Requests', val: '56', sub: '0.23% graceful fallback', icon: 'error', cls: 'text-error' },
          { label: 'Avg Response Time', val: '248 ms', sub: 'P95: 390ms • SLA < 500ms', icon: 'speed', cls: 'text-secondary' },
          { label: 'Recognition Accuracy', val: '94.8%', sub: 'Verified Nutrition DB', icon: 'nutrition', cls: 'text-primary' },
        ].map((k) => (
          <div
            key={k.label}
            className="rounded-xl bg-surface-container-lowest p-space-md shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between"
          >
            <div className="flex items-center justify-between text-outline">
              <span className="font-body-sm font-medium">{k.label}</span>
              <span className={`material-symbols-outlined text-[20px] ${k.cls}`}>{k.icon}</span>
            </div>
            <div className="mt-3">
              <span className="font-metric-display text-on-surface block">{k.val}</span>
              <span className={`font-label-sm mt-1 block ${k.cls}`}>{k.sub}</span>
            </div>
          </div>
        ))}
      </div>

      {/* Section 3: Throughput Chart + Flagged Misclassifications & Infra */}
      <div className="grid grid-cols-1 xl:grid-cols-3 gap-space-lg items-start">
        <div className="xl:col-span-2 flex flex-col gap-space-lg">
          <div className="bg-surface-container-lowest rounded-xl p-space-lg shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-space-sm">
              <div>
                <h2 className="font-title-md text-on-surface">
                  Inference Throughput &amp; Latency Trends (24h)
                </h2>
                <p className="font-body-sm text-outline">
                  Hourly invocation volume across Breakfast, Lunch, and Dinner peaks
                </p>
              </div>
              <div className="flex items-center gap-4 text-body-sm">
                <span className="flex items-center gap-1.5">
                  <span className="w-3 h-3 rounded-full bg-primary" /> Vision Net
                </span>
                <span className="flex items-center gap-1.5">
                  <span className="w-3 h-3 rounded-full bg-tertiary" /> Weight Forecaster
                </span>
              </div>
            </div>

            <div className="relative w-full h-56 bg-surface-container-low rounded-xl p-4 flex flex-col justify-end overflow-hidden">
              <svg className="w-full h-44 overflow-visible" fill="none" preserveAspectRatio="none" viewBox="0 0 800 200">
                <defs>
                  <linearGradient id="aiVisionGrad" x1="0" x2="0" y1="0" y2="1">
                    <stop offset="0%" stopColor="#006948" stopOpacity="0.35" />
                    <stop offset="100%" stopColor="#006948" stopOpacity="0.0" />
                  </linearGradient>
                  <linearGradient id="aiNlpGrad" x1="0" x2="0" y1="0" y2="1">
                    <stop offset="0%" stopColor="#4648d4" stopOpacity="0.25" />
                    <stop offset="100%" stopColor="#4648d4" stopOpacity="0.0" />
                  </linearGradient>
                </defs>
                <path d="M0,170 C80,165 140,150 200,120 C260,70 320,50 380,85 C440,130 500,140 560,95 C620,40 680,60 740,110 L800,125 L800,200 L0,200 Z" fill="url(#aiVisionGrad)" />
                <path d="M0,170 C80,165 140,150 200,120 C260,70 320,50 380,85 C440,130 500,140 560,95 C620,40 680,60 740,110 L800,125" stroke="#006948" strokeLinecap="round" strokeWidth="3" />
                <path d="M0,185 C80,180 140,170 200,150 C260,120 320,110 380,130 C440,160 500,165 560,135 C620,95 680,115 740,150 L800,160 L800,200 L0,200 Z" fill="url(#aiNlpGrad)" />
                <path d="M0,185 C80,180 140,170 200,150 C260,120 320,110 380,130 C440,160 500,165 560,135 C620,95 680,115 740,150 L800,160" stroke="#4648d4" strokeDasharray="4 2" strokeLinecap="round" strokeWidth="2.5" />
              </svg>
              <div className="flex justify-between text-outline font-body-sm text-[11px] pt-1">
                <span>00:00</span>
                <span>04:00</span>
                <span>08:00</span>
                <span className="font-bold text-primary">12:00 (Lunch Peak)</span>
                <span>16:00</span>
                <span className="font-bold text-primary">20:00 (Dinner)</span>
                <span>23:59</span>
              </div>
            </div>
          </div>

          {/* Recent AI Activity Logs */}
          <div className="rounded-xl bg-surface-container-lowest p-space-md shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-space-sm">
              <div>
                <h3 className="font-title-md text-on-surface font-semibold">
                  Recent AI Activity Logs
                </h3>
                <span className="font-body-sm text-outline">
                  Real-time transactional audit log for inbound inference pipelines
                </span>
              </div>
              <div className="flex items-center bg-surface-container-low p-1 rounded-xl gap-1">
                {(['all', 'Food Recognition', 'Weight Prediction'] as const).map((f) => (
                  <button
                    key={f}
                    type="button"
                    onClick={() => setActivityFilter(f)}
                    className={`px-3 py-1 rounded-lg font-label-sm cursor-pointer ${
                      activityFilter === f
                        ? 'bg-primary text-on-primary'
                        : 'text-on-surface-variant hover:text-on-surface'
                    }`}
                  >
                    {f === 'all' ? 'All' : f}
                  </button>
                ))}
              </div>
            </div>

            <div className="overflow-x-auto">
              <table className="w-full text-left font-body-md text-on-surface">
                <thead className="bg-surface-container-low text-outline font-label-sm uppercase tracking-wider">
                  <tr>
                    <th className="py-3 px-4">Request ID</th>
                    <th className="py-3 px-4">AI Service</th>
                    <th className="py-3 px-4">User ID</th>
                    <th className="py-3 px-4">Date &amp; Time</th>
                    <th className="py-3 px-4">Processing Time</th>
                    <th className="py-3 px-4">Status</th>
                    <th className="py-3 px-4 text-right">Quick Action</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-surface-container-low">
                  {filteredActivity.map((row) => (
                    <tr key={row.req} className="hover:bg-surface-container-low/50">
                      <td className="py-3 px-4 font-mono font-medium text-primary">{row.req}</td>
                      <td className="py-3 px-4">{row.service}</td>
                      <td className="py-3 px-4 font-mono text-outline">{row.user}</td>
                      <td className="py-3 px-4 font-body-sm">{row.time}</td>
                      <td className="py-3 px-4 font-mono font-semibold">{row.ms}</td>
                      <td className="py-3 px-4">
                        <span className="px-2.5 py-0.5 rounded-full bg-primary/10 text-primary font-label-sm text-[11px]">
                          {row.status}
                        </span>
                      </td>
                      <td className="py-3 px-4 text-right">
                        <button
                          type="button"
                          onClick={() =>
                            showToast(`Inspecting payload for ${row.req} (${row.ms}, ${row.status}).`, 'info')
                          }
                          className="px-2.5 py-1 rounded-lg bg-surface-container hover:bg-surface-container-high text-on-surface font-label-sm text-[11px] transition-colors cursor-pointer"
                        >
                          Inspect Payload
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          </div>
        </div>

        {/* Right Column: Misclassifications & Server Infra */}
        <div className="flex flex-col gap-space-lg">
          <div className="bg-surface-container-lowest rounded-xl p-space-lg shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
            <div className="flex items-start justify-between">
              <div>
                <h2 className="font-title-md text-on-surface">Flagged Misclassifications</h2>
                <p className="font-body-sm text-outline">
                  Queued for human nutritionist annotation
                </p>
              </div>
              <span className="w-2.5 h-2.5 rounded-full bg-error animate-ping" />
            </div>
            <div className="flex flex-col gap-space-sm">
              {[
                { dish: 'Mixed Stew / Salona', vs: 'Curry Bowl', flags: '14 flags', conf: 72 },
                { dish: 'Arabic Flatbread / Khubz', vs: 'Garlic Naan', flags: '9 flags', conf: 76 },
                { dish: 'Date Smoothie', vs: 'Iced Latte', flags: '8 flags', conf: 74 },
                { dish: 'Quinoa Salad', vs: 'Couscous Bowl', flags: '6 flags', conf: 79 },
              ].map((m) => (
                <div key={m.dish} className="p-space-sm rounded-xl bg-surface-container-low flex flex-col gap-1">
                  <div className="flex items-center justify-between">
                    <span className="font-body-md-medium text-on-surface">{m.dish}</span>
                    <span className="px-2 py-0.5 rounded-full bg-surface-container-highest font-label-sm text-[11px]">
                      {m.flags}
                    </span>
                  </div>
                  <div className="flex justify-between text-body-sm">
                    <span className="text-outline">
                      Confused with: <strong className="text-on-surface">{m.vs}</strong>
                    </span>
                    <span className="font-label-sm text-outline">{m.conf}% conf</span>
                  </div>
                  <div className="w-full bg-surface-container-high h-1.5 rounded-full overflow-hidden">
                    <div className="bg-tertiary h-full rounded-full" style={{ width: `${m.conf}%` }} />
                  </div>
                </div>
              ))}
            </div>
            <button
              type="button"
              onClick={() => showToast('Dispatched 37 flagged samples to retraining pipeline.')}
              className="w-full py-3 rounded-xl bg-tertiary text-on-tertiary font-label-md hover:bg-tertiary-container flex items-center justify-center gap-2 shadow-sm cursor-pointer"
            >
              <span className="material-symbols-outlined text-[18px]">publish</span>
              <span>Send Samples to Retraining Pipeline</span>
            </button>
          </div>

          <div className="bg-surface-container-lowest rounded-xl p-space-lg shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
            <div className="flex items-center justify-between">
              <h2 className="font-title-md text-on-surface">Server Infrastructure</h2>
              <span className="px-2 py-0.5 rounded bg-primary-fixed text-on-primary-fixed font-label-sm text-[11px]">
                8/8 Pods Up
              </span>
            </div>
            <div className="space-y-3">
              <div>
                <div className="flex justify-between text-body-sm mb-1">
                  <span className="text-outline">NVIDIA A100 Compute Load</span>
                  <span className="font-semibold">58%</span>
                </div>
                <div className="w-full h-2 rounded-full bg-surface-container-low overflow-hidden">
                  <div className="bg-primary h-full rounded-full" style={{ width: '58%' }} />
                </div>
              </div>
              <div>
                <div className="flex justify-between text-body-sm mb-1">
                  <span className="text-outline">GPU VRAM Allocation (80GB)</span>
                  <span className="font-semibold">42% (33.6 GB)</span>
                </div>
                <div className="w-full h-2 rounded-full bg-surface-container-low overflow-hidden">
                  <div className="bg-secondary h-full rounded-full" style={{ width: '42%' }} />
                </div>
              </div>
            </div>
            <div className="flex flex-col gap-2 text-body-sm">
              <div className="flex items-center justify-between p-2 rounded-lg bg-surface-container-low">
                <span>ME-South (Dubai Cluster)</span>
                <span className="text-outline">Primary (82%)</span>
              </div>
              <div className="flex items-center justify-between p-2 rounded-lg bg-surface-container-low">
                <span>EU-Central (Frankfurt)</span>
                <span className="text-outline">Secondary (18%)</span>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Section 5: AI Errors & Fallback Interceptions */}
      <div className="rounded-xl bg-surface-container-lowest p-space-md shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
        <div className="flex items-center justify-between flex-wrap gap-2">
          <div>
            <div className="flex items-center gap-2 flex-wrap">
              <h3 className="font-title-md text-on-surface font-semibold">
                AI Errors &amp; Fallback Interceptions
              </h3>
              <span className="px-2.5 py-0.5 rounded-full bg-error-container text-on-error-container font-label-sm">
                {errors.filter((e) => !e.resolved).length} Unresolved Anomalies
              </span>
            </div>
            <span className="font-body-sm text-outline">
              Click Inspect Trace to open the Execution Waterfall &amp; Raw Diagnostic JSON Drawer
            </span>
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full text-left font-body-md text-on-surface">
            <thead className="bg-surface-container-low text-outline font-label-sm uppercase tracking-wider">
              <tr>
                <th className="py-3 px-4">Error ID</th>
                <th className="py-3 px-4">AI Service</th>
                <th className="py-3 px-4">Error Type &amp; Details</th>
                <th className="py-3 px-4">Timestamp</th>
                <th className="py-3 px-4">Fallback Handled</th>
                <th className="py-3 px-4 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-surface-container-low">
              {errors.map((err) => (
                <tr key={err.id} className="hover:bg-surface-container-low/50">
                  <td className="py-3.5 px-4 font-mono font-medium text-error">{err.id}</td>
                  <td className="py-3.5 px-4 font-label-sm text-primary">{err.service}</td>
                  <td className="py-3.5 px-4">
                    <span className="font-mono text-[12px] font-semibold text-error block">
                      {err.code}
                    </span>
                    <span className="text-outline font-body-sm text-[12px]">{err.detail}</span>
                  </td>
                  <td className="py-3.5 px-4 font-body-sm">{err.timestamp}</td>
                  <td className="py-3.5 px-4">
                    <span className="px-2.5 py-1 rounded-full bg-secondary-fixed text-on-secondary-fixed font-label-sm text-[11px]">
                      {err.fallback}
                    </span>
                  </td>
                  <td className="py-3.5 px-4 text-right whitespace-nowrap">
                    <div className="flex items-center justify-end gap-1.5">
                      <button
                        type="button"
                        onClick={() => setInspectedErrorId(err.id)}
                        className="px-2.5 py-1 rounded-lg bg-surface-container-low hover:bg-surface-container-high text-on-surface-variant font-label-sm text-[12px] cursor-pointer"
                      >
                        Inspect Trace
                      </button>
                      {err.resolved ? (
                        <span className="px-2.5 py-1 rounded-lg bg-surface-container text-on-surface font-label-sm text-[12px] opacity-60">
                          Resolved
                        </span>
                      ) : (
                        <button
                          type="button"
                          onClick={() => markResolved(err.id)}
                          className="px-2.5 py-1 rounded-lg bg-primary text-on-primary hover:bg-primary-container font-label-sm text-[12px] cursor-pointer"
                        >
                          Resolve
                        </button>
                      )}
                    </div>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </div>

      {/* Slide-Over Error Inspection Drawer */}
      {inspectedError && (
        <div
          className="fixed inset-0 z-50 bg-inverse-surface/40 backdrop-blur-sm flex justify-end"
          onClick={() => setInspectedErrorId(null)}
        >
          <div
            className="w-full max-w-2xl bg-surface h-full shadow-2xl flex flex-col overflow-hidden"
            onClick={(e) => e.stopPropagation()}
          >
            {/* Drawer Header */}
            <div className="px-space-lg py-space-md bg-surface-container-lowest border-b border-[#E2E8F0] flex flex-col gap-2">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2 flex-wrap">
                  <span className="px-2.5 py-1 rounded bg-error-container text-on-error-container font-mono text-[12px] font-semibold">
                    {inspectedError.code}
                  </span>
                  <span className="px-2.5 py-1 rounded-full bg-secondary-container text-on-secondary-container font-label-sm text-[11px]">
                    {inspectedError.fallback}
                  </span>
                </div>
                <button
                  type="button"
                  onClick={() => setInspectedErrorId(null)}
                  className="w-8 h-8 rounded-lg bg-surface-container-low hover:bg-surface-container-high flex items-center justify-center cursor-pointer"
                >
                  <span className="material-symbols-outlined text-[20px]">close</span>
                </button>
              </div>
              <h2 className="font-headline-sm text-on-surface">
                Inference Error Inspection: {inspectedError.id}
              </h2>
              <p className="font-body-sm text-outline">
                Linked Request: <span className="font-mono">{inspectedError.reqId}</span> •{' '}
                {inspectedError.timestamp}
              </p>
            </div>

            {/* Drawer Body */}
            <div className="flex-1 overflow-y-auto px-space-lg py-space-md flex flex-col gap-space-lg">
              <div className="grid grid-cols-3 gap-space-sm">
                <div className="bg-surface-container-lowest p-space-sm rounded-xl shadow-sm">
                  <span className="font-label-sm text-[11px] uppercase text-outline block">
                    Client Context
                  </span>
                  <span className="font-title-sm text-on-surface font-semibold">
                    {inspectedError.device}
                  </span>
                </div>
                <div className="bg-surface-container-lowest p-space-sm rounded-xl shadow-sm">
                  <span className="font-label-sm text-[11px] uppercase text-error block">
                    Confidence Score
                  </span>
                  <span className="font-title-md text-error font-bold">
                    {inspectedError.confidence}
                  </span>
                </div>
                <div className="bg-surface-container-lowest p-space-sm rounded-xl shadow-sm">
                  <span className="font-label-sm text-[11px] uppercase text-outline block">
                    Ingress Latency
                  </span>
                  <span className="font-title-sm text-on-surface font-semibold">
                    {inspectedError.latency}
                  </span>
                </div>
              </div>

              {inspectedError.img && (
                <div className="bg-surface-container-lowest rounded-xl p-space-md shadow-sm flex flex-col gap-space-sm">
                  <div className="flex items-center justify-between">
                    <span className="font-title-sm text-on-surface">
                      Submitted Input Payload &amp; Vision Scan
                    </span>
                    <span className="px-2 py-0.5 rounded bg-surface-container font-label-sm text-[11px]">
                      ✓ PII Sanitized
                    </span>
                  </div>
                  <div className="grid grid-cols-12 gap-space-md items-start">
                    <div className="col-span-5 relative rounded-xl overflow-hidden bg-surface-container-high aspect-[4/3]">
                      <SmartImage
                        src={inspectedError.img}
                        alt="Blurry submitted meal"
                        className="w-full h-full object-cover blur-[1.5px]"
                      />
                      <div className="absolute inset-2 rounded-lg border-2 border-dashed border-amber-400 bg-amber-500/10 flex flex-col justify-between p-1.5">
                        <span className="bg-amber-500 text-white px-1.5 py-0.5 rounded font-mono text-[10px] self-start">
                          Conf: {inspectedError.confidence}
                        </span>
                        <span className="bg-white/90 text-error px-1.5 py-0.5 rounded font-label-sm text-[10px] self-center">
                          Motion Blur: 0.74
                        </span>
                      </div>
                    </div>
                    <div className="col-span-7 bg-surface-container-low p-space-sm rounded-lg flex flex-col gap-1.5 text-[12px]">
                      <span className="font-label-sm font-semibold">Vision Pre-Processing Flags</span>
                      <div className="flex justify-between">
                        <span className="text-on-surface-variant">Input Resolution</span>
                        <span className="font-mono">1080 x 1440 px</span>
                      </div>
                      <div className="flex justify-between">
                        <span className="text-on-surface-variant">Glare Index</span>
                        <span className="text-error font-medium">0.82 (&gt;0.40)</span>
                      </div>
                      <div className="flex justify-between">
                        <span className="text-on-surface-variant">Atwater Macro Est.</span>
                        <span className="px-1.5 py-0.5 rounded bg-error-container text-on-error-container text-[10px] font-semibold">
                          ABORTED FOR SAFETY
                        </span>
                      </div>
                    </div>
                  </div>
                </div>
              )}

              {/* Execution Waterfall */}
              <div className="bg-surface-container-lowest rounded-xl p-space-md shadow-sm flex flex-col gap-3">
                <span className="font-title-sm text-on-surface">
                  Execution Waterfall &amp; Micro-Trace
                </span>
                {[
                  { ms: '00 ms', step: 'Ingress API Gateway (POST /v1/vision/classify-meal)', badge: '200 OK', cls: 'bg-primary-fixed text-on-primary-fixed' },
                  { ms: '42 ms', step: 'Pre-processing & CLAHE Contrast Normalization', badge: 'Completed', cls: 'bg-surface-container text-on-surface-variant' },
                  { ms: '180 ms', step: 'Tensor Core Inference (ViT-B/16 Core)', badge: 'FAILED CONF', cls: 'bg-error-container text-on-error-container' },
                  { ms: '195 ms', step: 'Clinical Safety Fallback Interceptor', badge: 'Intercepted', cls: 'bg-secondary-container text-on-secondary-container' },
                  { ms: '264 ms', step: 'Client Prompted for Manual Selection', badge: 'Dispatched', cls: 'bg-primary-fixed text-on-primary-fixed' },
                ].map((s) => (
                  <div key={s.ms} className="flex items-center justify-between gap-2 text-sm">
                    <div className="flex items-center gap-2 min-w-0">
                      <span className="font-mono text-[11px] text-outline w-12 shrink-0">
                        {s.ms}
                      </span>
                      <span className="text-on-surface truncate">{s.step}</span>
                    </div>
                    <span className={`px-2 py-0.5 rounded font-mono text-[11px] shrink-0 ${s.cls}`}>
                      {s.badge}
                    </span>
                  </div>
                ))}
              </div>

              {/* Raw Diagnostic JSON */}
              <div className="bg-surface-container-lowest rounded-xl p-space-md shadow-sm flex flex-col gap-2">
                <div className="flex items-center justify-between">
                  <span className="font-title-sm text-on-surface">Raw Diagnostic JSON Payload</span>
                  <button
                    type="button"
                    onClick={() => {
                      navigator.clipboard?.writeText(inspectedError.jsonPayload);
                      showToast('Copied diagnostic JSON.');
                    }}
                    className="px-2.5 py-1 rounded-lg bg-surface-container-low hover:bg-surface-container-high font-label-sm text-[12px] cursor-pointer"
                  >
                    Copy JSON
                  </button>
                </div>
                <pre className="w-full rounded-xl bg-inverse-surface text-inverse-on-surface p-space-md overflow-x-auto text-[12px] font-mono leading-relaxed">
                  {inspectedError.jsonPayload}
                </pre>
              </div>
            </div>

            {/* Footer */}
            <div className="px-space-lg py-space-md bg-surface-container-lowest border-t border-[#E2E8F0] flex items-center justify-between gap-space-md">
              <button
                type="button"
                onClick={() => showToast(`Exported ${inspectedError.id}.json`)}
                className="px-4 py-2.5 rounded-lg bg-surface-container-low hover:bg-surface-container-high font-label-md text-on-surface cursor-pointer"
              >
                Export Telemetry (.json)
              </button>
              <button
                type="button"
                onClick={() => markResolved(inspectedError.id)}
                className="px-5 py-2.5 rounded-lg bg-primary hover:bg-primary-container text-on-primary font-label-md shadow-sm cursor-pointer"
              >
                Mark Resolved &amp; Dismiss
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
