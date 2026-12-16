import React, { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useToast } from '../context/ToastContext';
import { downloadTextFile, fetchAppSettings, upsertAppSetting } from '../services/adminApi';

export function SystemSettingsPage() {
  const navigate = useNavigate();
  const { showToast } = useToast();

  const [activeCat, setActiveCat] = useState('General & Platform');
  const [platformName, setPlatformName] = useState('SEHATI Admin Console');
  const [supportEmail, setSupportEmail] = useState('support@sehati.app');
  const [maintenanceMode, setMaintenanceMode] = useState(false);
  const [clientLang, setClientLang] = useState('English / Arabic (Bilingual Auto-Detection)');
  const [confidence, setConfidence] = useState(85);
  const [checksumVerify, setChecksumVerify] = useState(true);
  const [aiEndpoint, setAiEndpoint] = useState('SEHATI-Assist-v3-Turbo (Active & Calibrated)');
  const [archivalPeriod, setArchivalPeriod] = useState('180 Days (Standard Dormancy Cycle)');
  const [researchSharing, setResearchSharing] = useState(false);
  const [emailAlerts, setEmailAlerts] = useState(true);
  const [webhookUrl, setWebhookUrl] = useState('https://hooks.sehati.internal/alerts/admin');
  const [digestTime, setDigestTime] = useState('07:00');
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    let active = true;
    fetchAppSettings()
      .then((rows) => {
        if (!active) return;
        const aiVision = rows.find((r) => r.key === 'ai_vision')?.value;
        if (aiVision && typeof aiVision.confidence_threshold === 'number') {
          setConfidence(Math.round(aiVision.confidence_threshold * 100));
        }
        const general = rows.find((r) => r.key === 'platform_general')?.value;
        if (general) {
          if (typeof general.platform_name === 'string') setPlatformName(general.platform_name);
          if (typeof general.support_email === 'string') setSupportEmail(general.support_email);
          if (typeof general.maintenance_mode === 'boolean') setMaintenanceMode(general.maintenance_mode);
        }
      })
      .catch(() => {});
    return () => {
      active = false;
    };
  }, []);

  const handleSaveSettings = async () => {
    setSaving(true);
    try {
      await Promise.all([
        upsertAppSetting(
          'ai_vision',
          {
            model_version: 'vision-v2.4',
            confidence_threshold: Number((confidence / 100).toFixed(2)),
            fallback_mode: 'manual_review',
          },
          'Food recognition vision service configuration'
        ),
        upsertAppSetting(
          'platform_general',
          {
            platform_name: platformName,
            support_email: supportEmail,
            maintenance_mode: maintenanceMode,
          },
          'General SEHATI platform preferences'
        ),
      ]);
      showToast('Configuration saved to Supabase app_settings.');
    } catch (err) {
      showToast(`Failed to save settings: ${String(err)}`, 'error');
    } finally {
      setSaving(false);
    }
  };

  const handleRevert = () => {
    setPlatformName('SEHATI Admin Console');
    setSupportEmail('support@sehati.app');
    setMaintenanceMode(false);
    setConfidence(85);
    setChecksumVerify(true);
    setResearchSharing(false);
    setEmailAlerts(true);
    showToast('Reverted configuration changes to last saved baseline.', 'info');
  };

  return (
    <div className="px-4 lg:px-space-xl py-space-lg flex flex-col gap-space-lg max-w-[1440px] mx-auto w-full">
      {/* Page Action Header */}
      <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-space-md bg-surface-container-lowest p-space-lg rounded-xl shadow-sm border border-[#E2E8F0]/80">
        <div className="flex flex-col gap-1">
          <div className="flex items-center gap-space-xs text-outline font-label-sm uppercase tracking-wider">
            <span>Engine &amp; System</span>
            <span className="material-symbols-outlined text-[14px]">chevron_right</span>
            <span className="text-primary font-bold">System Settings</span>
          </div>
          <h1 className="font-headline-md text-headline-md text-on-surface tracking-tight">
            System Configuration &amp; Platform Settings
          </h1>
          <p className="font-body-md text-on-surface-variant max-w-3xl">
            Configure global platform parameters, AI model confidence thresholds, data retention
            policies, localization, and notifications.
          </p>
        </div>
        <div className="flex items-center gap-space-sm self-start lg:self-center">
          <button
            type="button"
            onClick={handleRevert}
            className="h-12 px-space-md rounded-xl bg-surface-container text-on-surface hover:bg-surface-container-high font-label-md flex items-center gap-space-xs cursor-pointer"
          >
            <span className="material-symbols-outlined text-[20px]">restart_alt</span>
            <span>Revert Changes</span>
          </button>
          <button
            type="button"
            disabled={saving}
            onClick={() => void handleSaveSettings()}
            className="h-12 px-space-lg rounded-xl bg-primary text-on-primary hover:bg-primary-container shadow-md font-label-md flex items-center gap-space-xs cursor-pointer disabled:opacity-60"
          >
            <span className="material-symbols-outlined text-[20px] icon-filled">save</span>
            <span>{saving ? 'Saving...' : 'Save Configuration'}</span>
          </button>
        </div>
      </div>

      {/* Category Pills */}
      <div className="flex items-center gap-space-xs overflow-x-auto pb-space-xs">
        {[
          { label: 'General & Platform', icon: 'tune' },
          { label: 'AI & Inference Engine', icon: 'psychology' },
          { label: 'Nutrition & Clinical Standards', icon: 'medical_services' },
          { label: 'Data Governance & Privacy', icon: 'security' },
          { label: 'Notifications & Alerts', icon: 'notifications_active' },
        ].map((tab) => (
          <button
            key={tab.label}
            type="button"
            onClick={() => setActiveCat(tab.label)}
            className={`px-space-md py-2.5 rounded-full font-label-md flex items-center gap-2 whitespace-nowrap transition-all cursor-pointer ${
              activeCat === tab.label
                ? 'bg-primary text-on-primary shadow-sm'
                : 'bg-surface-container text-on-surface-variant hover:bg-surface-container-high'
            }`}
          >
            <span className="material-symbols-outlined text-[18px]">{tab.icon}</span>
            <span>{tab.label}</span>
          </button>
        ))}
      </div>

      {/* Settings Cards Grid */}
      <div className="grid grid-cols-1 xl:grid-cols-2 gap-space-lg">
        {/* Card 1: General Platform */}
        <section className="bg-surface-container-lowest p-space-lg rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between gap-space-lg">
          <div className="flex flex-col gap-space-md">
            <div className="flex items-start justify-between">
              <div className="flex items-center gap-space-sm">
                <div className="w-10 h-10 rounded-xl bg-surface-container-high text-primary flex items-center justify-center">
                  <span className="material-symbols-outlined text-[24px]">dvr</span>
                </div>
                <div>
                  <h2 className="font-title-md text-on-surface">General Platform Settings</h2>
                  <span className="font-body-sm text-outline">
                    Application environment variables and workspace metadata
                  </span>
                </div>
              </div>
              <span className="flex items-center gap-1.5 px-3 py-1 rounded-full bg-primary-fixed text-on-primary-fixed font-label-sm">
                <span className="w-2 h-2 rounded-full bg-primary animate-pulse" />
                Online
              </span>
            </div>

            <div className="space-y-space-md">
              <div>
                <label className="font-label-sm text-on-surface-variant uppercase tracking-wider block mb-1">
                  Platform Display Name
                </label>
                <input
                  value={platformName}
                  onChange={(e) => setPlatformName(e.target.value)}
                  className="w-full h-11 px-4 rounded-xl bg-surface-container-low font-body-md text-on-surface outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
              <div>
                <label className="font-label-sm text-on-surface-variant uppercase tracking-wider block mb-1">
                  Primary Support Email
                </label>
                <input
                  value={supportEmail}
                  onChange={(e) => setSupportEmail(e.target.value)}
                  type="email"
                  className="w-full h-11 px-4 rounded-xl bg-surface-container-low font-body-md text-on-surface outline-none focus:ring-2 focus:ring-primary"
                />
              </div>
              <div className="flex items-center justify-between p-space-md rounded-xl bg-surface-container-low">
                <div>
                  <span className="font-label-md text-on-surface block">System Environment</span>
                  <span className="font-body-sm text-outline">
                    Production runtime immutable configuration
                  </span>
                </div>
                <span className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-surface-container-lowest shadow-sm font-label-sm text-on-surface whitespace-nowrap">
                  <span className="w-2 h-2 rounded-full bg-primary" />
                  Production (v2.4.1 – Build 892)
                </span>
              </div>
              <div className="flex items-center justify-between p-space-md rounded-xl bg-surface-container-low">
                <div>
                  <span className="font-label-md text-on-surface block">Maintenance Mode</span>
                  <span className="font-body-sm text-outline">
                    Block patient telemetry sync &amp; serve maintenance splash screen
                  </span>
                </div>
                <input
                  type="checkbox"
                  checked={maintenanceMode}
                  onChange={(e) => setMaintenanceMode(e.target.checked)}
                  className="w-5 h-5 accent-error cursor-pointer"
                />
              </div>
              <div>
                <label className="font-label-sm text-on-surface-variant uppercase tracking-wider block mb-1">
                  Default Mobile Client Language
                </label>
                <select
                  value={clientLang}
                  onChange={(e) => setClientLang(e.target.value)}
                  className="w-full h-11 px-4 rounded-xl bg-surface-container-low font-body-md text-on-surface outline-none cursor-pointer"
                >
                  <option>English / Arabic (Bilingual Auto-Detection)</option>
                  <option>English (Strict En-US)</option>
                  <option>Arabic (العربية - Standard Gulf / MENA)</option>
                  <option>French (Français)</option>
                </select>
              </div>
            </div>
          </div>
          <div className="text-outline font-body-sm flex justify-between">
            <span>
              Namespace: <code className="bg-surface-container px-1.5 py-0.5 rounded">sehati-core-prod-01</code>
            </span>
            <span>Last modified 14 hrs ago</span>
          </div>
        </section>

        {/* Card 2: AI Vision Calibration */}
        <section className="bg-surface-container-lowest p-space-lg rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between gap-space-lg">
          <div className="flex flex-col gap-space-md">
            <div className="flex items-start justify-between">
              <div className="flex items-center gap-space-sm">
                <div className="w-10 h-10 rounded-xl bg-tertiary-fixed text-on-tertiary-fixed flex items-center justify-center">
                  <span className="material-symbols-outlined text-[24px]">visibility</span>
                </div>
                <div>
                  <h2 className="font-title-md text-on-surface">
                    AI Vision &amp; Algorithm Calibration
                  </h2>
                  <span className="font-body-sm text-outline">
                    Real-time computer vision inference gates and clinical tolerances
                  </span>
                </div>
              </div>
              <span className="px-3 py-1 rounded-full bg-tertiary-fixed text-on-tertiary-fixed font-label-sm">
                Vision Engine Online
              </span>
            </div>

            <div className="flex flex-col gap-2 p-space-md rounded-xl bg-surface-container-low">
              <div className="flex items-center justify-between">
                <div>
                  <span className="font-label-md text-on-surface block">
                    Recognition Minimum Confidence Threshold
                  </span>
                  <span className="font-body-sm text-outline">
                    Images below threshold route to Product Submissions queue
                  </span>
                </div>
                <div className="flex items-center gap-1 bg-surface-container-lowest px-3 py-1 rounded-lg shadow-sm">
                  <input
                    type="number"
                    min={50}
                    max={99}
                    value={confidence}
                    onChange={(e) => setConfidence(Number(e.target.value))}
                    className="w-10 text-right font-title-sm text-tertiary font-bold outline-none bg-transparent"
                  />
                  <span className="font-title-sm text-tertiary font-bold">%</span>
                </div>
              </div>
              <input
                type="range"
                min={50}
                max={99}
                value={confidence}
                onChange={(e) => setConfidence(Number(e.target.value))}
                className="w-full accent-tertiary cursor-pointer h-2"
              />
              <div className="flex justify-between font-label-sm text-outline">
                <span>50% (Permissive)</span>
                <span className="text-tertiary font-semibold">85% Recommended</span>
                <span>99% (Strict)</span>
              </div>
            </div>

            <div className="flex items-center justify-between p-space-md rounded-xl bg-surface-container-low">
              <div>
                <span className="font-label-md text-on-surface block">
                  Portion Estimation Tolerance Bracket
                </span>
                <span className="font-body-sm text-outline">
                  Clinical volumetric deviation window before manual prompt
                </span>
              </div>
              <span className="px-3 py-1.5 rounded-lg bg-surface-container-lowest shadow-sm font-label-sm font-bold text-tertiary whitespace-nowrap">
                ±15% Clinical Strict
              </span>
            </div>

            <div className="flex items-center justify-between p-space-md rounded-xl bg-surface-container-low">
              <div>
                <span className="font-label-md text-on-surface block">
                  OCR Nutrition Fact Checksum Verification
                </span>
                <span className="font-body-sm text-outline">
                  Automatically validate 4-4-9 calorie/macro arithmetic (Atwater system)
                </span>
              </div>
              <input
                type="checkbox"
                checked={checksumVerify}
                onChange={(e) => setChecksumVerify(e.target.checked)}
                className="w-5 h-5 accent-primary cursor-pointer"
              />
            </div>

            <div>
              <label className="font-label-sm text-on-surface-variant uppercase tracking-wider block mb-1">
                AI Assistant Model Endpoint
              </label>
              <select
                value={aiEndpoint}
                onChange={(e) => setAiEndpoint(e.target.value)}
                className="w-full h-11 px-4 rounded-xl bg-surface-container-low font-body-md text-on-surface outline-none cursor-pointer"
              >
                <option>SEHATI-Assist-v3-Turbo (Active &amp; Calibrated)</option>
                <option>SEHATI-Assist-v2.9-Legacy</option>
                <option>SEHATI-Clinical-DeepReason-Exp</option>
              </select>
            </div>
          </div>

          <div className="flex items-center justify-between text-outline font-body-sm">
            <span>
              Average Latency: <strong className="text-on-surface">312ms</strong>
            </span>
            <button
              type="button"
              onClick={() => navigate('/admin/ai-monitoring')}
              className="text-tertiary font-semibold hover:underline cursor-pointer"
            >
              View Latency Telemetry →
            </button>
          </div>
        </section>

        {/* Card 3: Data Governance */}
        <section className="bg-surface-container-lowest p-space-lg rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between gap-space-lg">
          <div className="flex flex-col gap-space-md">
            <div className="flex items-start justify-between">
              <div className="flex items-center gap-space-sm">
                <div className="w-10 h-10 rounded-xl bg-surface-container-high text-secondary flex items-center justify-center">
                  <span className="material-symbols-outlined text-[24px]">verified_user</span>
                </div>
                <div>
                  <h2 className="font-title-md text-on-surface">
                    Data Governance &amp; User Privacy
                  </h2>
                  <span className="font-body-sm text-outline">
                    HIPAA / GDPR compliant retention schedules and sanitization
                  </span>
                </div>
              </div>
              <span className="px-3 py-1 rounded-full bg-secondary-container text-on-secondary-container font-label-sm">
                Encrypted
              </span>
            </div>

            <div>
              <label className="font-label-sm text-on-surface-variant uppercase tracking-wider block mb-1">
                Inactive Account Archival Period
              </label>
              <select
                value={archivalPeriod}
                onChange={(e) => setArchivalPeriod(e.target.value)}
                className="w-full h-11 px-4 rounded-xl bg-surface-container-low font-body-md text-on-surface outline-none cursor-pointer"
              >
                <option>180 Days (Standard Dormancy Cycle)</option>
                <option>90 Days (Aggressive Privacy Profile)</option>
                <option>365 Days (Annual Clinical Review Window)</option>
              </select>
            </div>

            <div className="flex items-center justify-between p-space-md rounded-xl bg-surface-container-low">
              <div>
                <span className="font-label-md text-on-surface block">
                  Food Log Image Retention Window
                </span>
                <span className="font-body-sm text-outline">
                  Automatic purging of raw meal photos post feature-extraction
                </span>
              </div>
              <span className="px-3 py-1.5 rounded-lg bg-surface-container-lowest shadow-sm font-label-sm font-semibold text-on-surface whitespace-nowrap">
                30 Days Post-Analysis
              </span>
            </div>

            <div className="flex items-center justify-between p-space-md rounded-xl bg-surface-container-low">
              <div>
                <span className="font-label-md text-on-surface block">
                  Anonymous Nutrition Research Data Sharing
                </span>
                <span className="font-body-sm text-outline">
                  De-identified macro telemetry sent to academic health registries
                </span>
              </div>
              <input
                type="checkbox"
                checked={researchSharing}
                onChange={(e) => setResearchSharing(e.target.checked)}
                className="w-5 h-5 accent-primary cursor-pointer"
              />
            </div>

            <div className="p-space-md rounded-xl bg-surface-container-low flex items-start gap-3">
              <span className="material-symbols-outlined text-secondary text-[20px]">info</span>
              <p className="font-body-sm text-on-surface-variant">
                All changes to retention policies trigger a mandatory cryptographic audit trail log
                in Activity Logs.
              </p>
            </div>
          </div>

          <div className="flex items-center justify-between text-outline font-body-sm">
            <span>
              Compliance Framework: <strong className="text-on-surface">GDPR / HIPAA Tier 3</strong>
            </span>
            <button
              type="button"
              onClick={() => {
                downloadTextFile(
                  'sehati_privacy_audit.json',
                  JSON.stringify(
                    {
                      generatedAt: new Date().toISOString(),
                      platformName,
                      supportEmail,
                      maintenanceMode,
                      clientLang,
                      confidenceThreshold: confidence,
                      checksumVerify,
                      archivalPeriod,
                      researchSharing,
                      emailAlerts,
                      webhookUrl,
                      digestTime,
                    },
                    null,
                    2
                  ),
                  'application/json'
                );
                showToast('Downloaded Privacy & Config Audit JSON.');
              }}
              className="text-secondary font-semibold hover:underline cursor-pointer"
            >
              Download Privacy Audit →
            </button>
          </div>
        </section>

        {/* Card 4: Notification Webhooks */}
        <section className="bg-surface-container-lowest p-space-lg rounded-xl shadow-sm border border-[#E2E8F0]/80 flex flex-col justify-between gap-space-lg">
          <div className="flex flex-col gap-space-md">
            <div className="flex items-start justify-between">
              <div className="flex items-center gap-space-sm">
                <div className="w-10 h-10 rounded-xl bg-error-container text-on-error-container flex items-center justify-center">
                  <span className="material-symbols-outlined text-[24px]">campaign</span>
                </div>
                <div>
                  <h2 className="font-title-md text-on-surface">
                    Notification &amp; Alert Webhooks
                  </h2>
                  <span className="font-body-sm text-outline">
                    Real-time incident dispatching and admin digest triggers
                  </span>
                </div>
              </div>
              <span className="px-3 py-1 rounded-full bg-surface-container-high font-label-sm">
                2 Webhooks Bound
              </span>
            </div>

            <div className="flex items-center justify-between p-space-md rounded-xl bg-surface-container-low">
              <div>
                <span className="font-label-md text-on-surface block">
                  Email Alerts for Critical System Exceptions
                </span>
                <span className="font-body-sm text-outline">
                  Immediate dispatch to on-call security and infrastructure teams
                </span>
              </div>
              <input
                type="checkbox"
                checked={emailAlerts}
                onChange={(e) => setEmailAlerts(e.target.checked)}
                className="w-5 h-5 accent-primary cursor-pointer"
              />
            </div>

            <div>
              <label className="font-label-sm text-on-surface-variant uppercase tracking-wider block mb-1">
                Moderation Queue Spike Webhook (&gt;50 Pending)
              </label>
              <div className="relative">
                <input
                  value={webhookUrl}
                  onChange={(e) => setWebhookUrl(e.target.value)}
                  className="w-full h-11 pl-4 pr-24 rounded-xl bg-surface-container-low font-body-md text-on-surface outline-none focus:ring-2 focus:ring-primary"
                />
                <button
                  type="button"
                  onClick={async () => {
                    try {
                      const u = new URL(webhookUrl.trim());
                      if (!u.protocol.startsWith('http')) throw new Error('Invalid protocol');
                      showToast(`Validated webhook URL syntax (${u.hostname}). Sending test...`, 'info');
                      await fetch(u.toString(), { method: 'HEAD', mode: 'no-cors' });
                      showToast(`Reachability probe dispatched to ${u.hostname}.`);
                    } catch (err) {
                      showToast(`Invalid or unreachable webhook URL: ${String(err)}`, 'error');
                    }
                  }}
                  className="absolute right-2 top-1.5 h-8 px-3 rounded-lg bg-surface-container-high hover:bg-surface-container font-label-sm cursor-pointer"
                >
                  Test Ping
                </button>
              </div>
            </div>

            <div>
              <label className="font-label-sm text-on-surface-variant uppercase tracking-wider block mb-1">
                Daily Operational Digest Dispatch Time (UTC)
              </label>
              <input
                type="time"
                value={digestTime}
                onChange={(e) => setDigestTime(e.target.value)}
                className="w-full h-11 px-4 rounded-xl bg-surface-container-low font-body-md text-on-surface outline-none focus:ring-2 focus:ring-primary"
              />
              <span className="font-body-sm text-outline mt-1.5 block">
                Scheduled in Universal Coordinated Time (UTC)
              </span>
            </div>
          </div>

          <div className="flex items-center justify-between text-outline font-body-sm">
            <span>
              Pipeline Status: <strong className="text-primary font-semibold">Live Dispatch Active</strong>
            </span>
            <button
              type="button"
              onClick={() => showToast('All webhook escalation rules follow Supabase Edge settings.', 'info')}
              className="text-primary font-semibold hover:underline cursor-pointer"
            >
              View Escalation Policy →
            </button>
          </div>
        </section>
      </div>
    </div>
  );
}
