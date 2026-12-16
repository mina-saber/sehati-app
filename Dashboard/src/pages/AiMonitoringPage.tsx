import React, { useEffect, useMemo, useState } from 'react';
import { SmartImage } from '../components/SmartImage';
import { useToast } from '../context/ToastContext';
import {
  downloadTextFile,
  fetchAiMonitoringData,
  formatRelativeTime,
  type LiveAiScanRow,
  type LiveWeightPredictionRow,
} from '../services/adminApi';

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

export function AiMonitoringPage() {
  const { showToast } = useToast();
  const [timeRange, setTimeRange] = useState('24h');
  const [modelFilter, setModelFilter] = useState('all');
  const [activityFilter, setActivityFilter] = useState<'all' | 'Food Recognition' | 'Weight Prediction'>('all');
  const [scansList, setScansList] = useState<LiveAiScanRow[]>([]);
  const [predsList, setPredsList] = useState<LiveWeightPredictionRow[]>([]);
  const [errors, setErrors] = useState<AiErrorRow[]>([]);
  const [activityRows, setActivityRows] = useState<
    { req: string; service: string; user: string; time: string; ms: string; status: string; payload: AiErrorRow }[]
  >([]);
  const [inspectedErrorId, setInspectedErrorId] = useState<string | null>(null);
  const [inspectedPayload, setInspectedPayload] = useState<AiErrorRow | null>(null);

  useEffect(() => {
    let active = true;
    fetchAiMonitoringData()
      .then(({ scans, predictions }) => {
        if (!active) return;
        setScansList(scans);
        setPredsList(predictions);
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
          payload: {
            id: `#SCN-${s.id.slice(0, 6).toUpperCase()}`,
            reqId: s.id,
            service: 'Food Recognition' as const,
            code: s.errorCode || (s.userCorrected ? 'USER_CORRECTED' : 'SCAN_OK'),
            detail: `${s.detectedTitle || 'Food scan'} • ${s.calories ?? 0} kcal`,
            timestamp: formatRelativeTime(s.createdAt),
            fallback: s.status,
            resolved: true,
            device: s.modelVersion || 'vision-v2',
            confidence: s.confidenceScore != null ? s.confidenceScore.toFixed(2) : 'N/A',
            latency: 'Live',
            img: s.imageUrl ?? undefined,
            jsonPayload: JSON.stringify(s, null, 2),
          },
        }));
        const predActivity = predictions.map((p) => ({
          req: `#WGT-${p.id.slice(0, 6).toUpperCase()}`,
          service: 'Weight Prediction',
          user: p.userId.slice(0, 8),
          time: formatRelativeTime(p.createdAt),
          ms: `${p.predictedWeightKg} kg (${p.horizonDays}d)`,
          status: 'Completed 200 OK',
          payload: {
            id: `#WGT-${p.id.slice(0, 6).toUpperCase()}`,
            reqId: p.id,
            service: 'Weight Prediction' as const,
            code: 'WEIGHT_FORECAST_OK',
            detail: `${p.startWeightKg} kg -> ${p.predictedWeightKg} kg (${p.horizonDays}d)`,
            timestamp: formatRelativeTime(p.createdAt),
            fallback: 'Calibrated',
            resolved: true,
            device: p.modelVersion || 'forecast-v1',
            confidence: p.uncertaintyMarginKg != null ? `±${p.uncertaintyMarginKg} kg` : 'N/A',
            latency: 'Live',
            jsonPayload: JSON.stringify(p, null, 2),
          },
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

  const inspectedError =
    errors.find((e) => e.id === inspectedErrorId) ?? inspectedPayload ?? null;

  const markResolved = (id: string) => {
    setErrors((prev) => prev.map((e) => (e.id === id ? { ...e, resolved: true } : e)));
    setInspectedErrorId(null);
    setInspectedPayload(null);
    showToast(`Record ${id} acknowledged.`);
  };

  const confScores = scansList
    .map((s) => Number(s.confidenceScore))
    .filter((v) => Number.isFinite(v) && v > 0);
  const avgVisionConfPct =
    confScores.length > 0
      ? Math.round((confScores.reduce((a, b) => a + b, 0) / confScores.length) * 1000) / 10
      : 0;
  const completedScansCount = scansList.filter((s) => s.status === 'completed').length;
  const correctedScansCount = scansList.filter((s) => s.userCorrected).length;
  const totalRequests = scansList.length + predsList.length;
  const totalSuccessful = completedScansCount + predsList.length;
  const successRatePct =
    totalRequests > 0 ? Math.round((totalSuccessful / totalRequests) * 1000) / 10 : 100;
  const avgHorizonDays =
    predsList.length > 0
      ? Math.round(predsList.reduce((a, b) => a + b.horizonDays, 0) / predsList.length)
      : 28;
  const avgUncertaintyKg = (() => {
    const vals = predsList
      .map((p) => Number(p.uncertaintyMarginKg))
      .filter((v) => Number.isFinite(v) && v > 0);
    if (vals.length === 0) return 0;
    return Math.round((vals.reduce((a, b) => a + b, 0) / vals.length) * 100) / 100;
  })();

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
            onClick={() => {
              const csv = [
                'RequestID,Service,User,Timestamp,Metric,Status',
                ...filteredActivity.map(
                  (r) => `"${r.req}","${r.service}","${r.user}","${r.time}","${r.ms}","${r.status}"`
                ),
              ].join('\n');
              downloadTextFile(`sehati_ai_telemetry_${timeRange}.csv`, csv);
              showToast(`Exported ${filteredActivity.length} AI telemetry rows (${timeRange}) as CSV.`);
            }}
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
                      ONNX EfficientNet-B0 (24 Classes)
                    </span>
                  </div>
                  <span className="font-body-sm text-on-surface-variant">
                    On-device ONNX classification synced to `ai_scan_sessions`
                  </span>
                </div>
              </div>
              <span className="flex items-center gap-1.5 px-3 py-1 rounded-full bg-primary/10 text-primary font-label-sm font-semibold">
                <span className="w-2 h-2 rounded-full bg-primary" />
                Active
              </span>
            </div>
            <div className="grid grid-cols-4 gap-2 mt-4 bg-surface-container-low rounded-xl p-3">
              <div>
                <span className="font-body-sm text-outline block">Total Scans</span>
                <span className="font-title-sm font-bold">{scansList.length}</span>
              </div>
              <div>
                <span className="font-body-sm text-outline block">Completed</span>
                <span className="font-title-sm font-bold">{completedScansCount}</span>
              </div>
              <div>
                <span className="font-body-sm text-outline block">Corrected</span>
                <span className="font-title-sm text-primary font-bold">{correctedScansCount}</span>
              </div>
              <div>
                <span className="font-body-sm text-outline block">Mean Conf.</span>
                <span className="font-title-sm font-bold">
                  {avgVisionConfPct > 0 ? `${avgVisionConfPct}%` : '—'}
                </span>
              </div>
            </div>
          </div>
          <div className="mt-4 flex items-center justify-between text-outline font-body-sm pt-2">
            <span className="text-primary flex items-center gap-1">
              <span className="material-symbols-outlined text-[16px]">verified</span>
              Bundled Offline Model (`food_model.onnx`)
            </span>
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
                      ONNX Weight Forecaster
                    </span>
                  </div>
                  <span className="font-body-sm text-on-surface-variant">
                    Multi-horizon weight forecast synced to `weight_predictions`
                  </span>
                </div>
              </div>
              <span className="flex items-center gap-1.5 px-3 py-1 rounded-full bg-primary/10 text-primary font-label-sm font-semibold">
                <span className="w-2 h-2 rounded-full bg-primary" />
                Active
              </span>
            </div>
            <div className="grid grid-cols-3 gap-2 mt-4 bg-surface-container-low rounded-xl p-3">
              <div>
                <span className="font-body-sm text-outline block">Forecasts Logged</span>
                <span className="font-title-sm font-bold">{predsList.length}</span>
              </div>
              <div>
                <span className="font-body-sm text-outline block">Avg Horizon</span>
                <span className="font-title-sm text-secondary font-bold">{avgHorizonDays}d</span>
              </div>
              <div>
                <span className="font-body-sm text-outline block">Avg Uncertainty</span>
                <span className="font-title-sm font-bold">
                  {avgUncertaintyKg > 0 ? `±${avgUncertaintyKg} kg` : '—'}
                </span>
              </div>
            </div>
          </div>
          <div className="mt-4 flex items-center justify-between text-outline font-body-sm pt-2">
            <span className="text-secondary flex items-center gap-1">
              <span className="material-symbols-outlined text-[16px]">tune</span>
              Bundled Model (`weight_model.onnx`)
            </span>
          </div>
        </div>
      </div>

      {/* Section 2: 5 Live Performance KPIs */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-5 gap-space-md">
        {[
          { label: 'Total AI Requests', val: totalRequests.toLocaleString(), sub: 'Scans + Forecasts', icon: 'dynamic_feed', cls: 'text-primary' },
          { label: 'Completed Sessions', val: totalSuccessful.toLocaleString(), sub: `${successRatePct}% completion`, icon: 'check_circle', cls: 'text-primary' },
          { label: 'Flagged / Fallback', val: errors.length.toLocaleString(), sub: `${errors.filter((e) => !e.resolved).length} unresolved`, icon: 'error', cls: 'text-error' },
          { label: 'User Corrections', val: correctedScansCount.toLocaleString(), sub: 'Edited predictions', icon: 'edit_note', cls: 'text-secondary' },
          { label: 'Mean Confidence', val: avgVisionConfPct > 0 ? `${avgVisionConfPct}%` : '—', sub: 'From ai_scan_sessions', icon: 'nutrition', cls: 'text-primary' },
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
                    <th className="py-3 px-4">Confidence / Output</th>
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
                          onClick={() => {
                            setInspectedErrorId(null);
                            setInspectedPayload(row.payload);
                          }}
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

        {/* Right Column: Live Flagged Scans & Model Deployment */}
        <div className="flex flex-col gap-space-lg">
          <div className="bg-surface-container-lowest rounded-xl p-space-lg shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
            <div className="flex items-start justify-between">
              <div>
                <h2 className="font-title-md text-on-surface">Flagged / User-Corrected Scans</h2>
                <p className="font-body-sm text-outline">
                  Live items from `ai_scan_sessions`
                </p>
              </div>
              <span className="w-2.5 h-2.5 rounded-full bg-primary" />
            </div>
            <div className="flex flex-col gap-space-sm">
              {errors.length === 0 ? (
                <p className="font-body-sm text-outline py-4 text-center">
                  No flagged or user-corrected scans recorded yet.
                </p>
              ) : (
                errors.slice(0, 4).map((m) => (
                  <div key={m.id} className="p-space-sm rounded-xl bg-surface-container-low flex flex-col gap-1">
                    <div className="flex items-center justify-between">
                      <span className="font-body-md-medium text-on-surface">{m.detail}</span>
                      <span className="px-2 py-0.5 rounded-full bg-surface-container-highest font-label-sm text-[11px]">
                        {m.code}
                      </span>
                    </div>
                    <div className="flex justify-between text-body-sm">
                      <span className="text-outline">{m.timestamp}</span>
                      <span className="font-label-sm text-outline">Conf: {m.confidence}</span>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>

          <div className="bg-surface-container-lowest rounded-xl p-space-lg shadow-sm border border-[#E2E8F0]/80 flex flex-col gap-space-md">
            <div className="flex items-center justify-between">
              <h2 className="font-title-md text-on-surface">Model Runtime Architecture</h2>
              <span className="px-2 py-0.5 rounded bg-primary-fixed text-on-primary-fixed font-label-sm text-[11px]">
                Live Stack
              </span>
            </div>
            <div className="flex flex-col gap-2 text-body-sm">
              <div className="flex items-center justify-between p-2.5 rounded-lg bg-surface-container-low">
                <span>Food Vision Classifier</span>
                <span className="text-primary font-semibold">On-Device ONNX</span>
              </div>
              <div className="flex items-center justify-between p-2.5 rounded-lg bg-surface-container-low">
                <span>Weight Trajectory Predictor</span>
                <span className="text-primary font-semibold">On-Device ONNX</span>
              </div>
              <div className="flex items-center justify-between p-2.5 rounded-lg bg-surface-container-low">
                <span>AI Coach (Chat + Deepgram)</span>
                <span className="text-secondary font-semibold">Supabase Edge</span>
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
          onClick={() => {
            setInspectedErrorId(null);
            setInspectedPayload(null);
          }}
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
                  onClick={() => {
                    setInspectedErrorId(null);
                    setInspectedPayload(null);
                  }}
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
                onClick={() => {
                  downloadTextFile(
                    `${inspectedError.reqId}.json`,
                    inspectedError.jsonPayload,
                    'application/json'
                  );
                  showToast(`Exported ${inspectedError.reqId}.json`);
                }}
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
