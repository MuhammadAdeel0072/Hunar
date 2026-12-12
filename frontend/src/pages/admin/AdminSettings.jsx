/**
 * Admin — Settings
 *
 *  - Profile photo (upload / remove)              → POST/DELETE /auth/admin/avatar
 *  - Change password                               → PUT /auth/admin/password
 *  - System status: API round-trip + real-time socket connection
 *  - Read-only regional configuration (currency, default country)
 */
import React, { useCallback, useEffect, useRef, useState } from 'react';
import { Camera, Trash2, KeyRound, Server, Radio, Globe2, Loader2, RefreshCw } from 'lucide-react';
import toast from 'react-hot-toast';
import useAuthStore from '../../store/auth/authStore.js';
import * as avatarService from '../../services/auth/avatar.service.js';
import * as adminAuth from '../../services/auth/adminAuth.service.js';
import { getSocket } from '../../utils/socket.js';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import Avatar from '../../components/common/Avatar.jsx';
import Badge from '../../components/common/Badge.jsx';
import { CURRENCY, DEFAULT_COUNTRY } from '../../config/app.js';
import { COUNTRY_OPTIONS } from '../../utils/phone.js';

const Section = ({ title, description, children }) => (
  <section className="grid gap-6 border-b border-gray-200 py-8 first:pt-0 last:border-b-0 lg:grid-cols-3">
    <div>
      <h2 className="text-base font-semibold text-gray-900">{title}</h2>
      {description && <p className="mt-1 text-sm text-gray-500">{description}</p>}
    </div>
    <div className="lg:col-span-2">{children}</div>
  </section>
);

const AdminSettings = () => {
  const { user, updateUser } = useAuthStore();
  const fileInputRef = useRef(null);
  const [avatarLoading, setAvatarLoading] = useState(false);

  const [pw, setPw] = useState({ currentPassword: '', newPassword: '', confirm: '' });
  const [pwLoading, setPwLoading] = useState(false);

  const [status, setStatus] = useState({ checking: true, apiOk: null, latency: null, socket: false });

  const checkStatus = useCallback(async () => {
    setStatus((s) => ({ ...s, checking: true }));
    const start = performance.now();
    let apiOk = false;
    try {
      await adminAuth.getMe();
      apiOk = true;
    } catch {
      apiOk = false;
    }
    setStatus({
      checking: false,
      apiOk,
      latency: Math.round(performance.now() - start),
      socket: Boolean(getSocket()?.connected),
    });
  }, []);

  useEffect(() => { checkStatus(); }, [checkStatus]);

  const handleAvatarUpload = async (e) => {
    const file = e.target.files[0];
    e.target.value = '';
    if (!file) return;
    setAvatarLoading(true);
    try {
      const res = await avatarService.uploadAvatar('admin', file);
      updateUser(res.data.data.user);
      toast.success('Profile photo updated');
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to upload image');
    } finally {
      setAvatarLoading(false);
    }
  };

  const handleAvatarDelete = async () => {
    if (!window.confirm('Remove your profile photo?')) return;
    setAvatarLoading(true);
    try {
      const res = await avatarService.deleteAvatar('admin');
      updateUser(res.data.data.user);
      toast.success('Profile photo removed');
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to remove image');
    } finally {
      setAvatarLoading(false);
    }
  };

  const handlePasswordChange = async (e) => {
    e.preventDefault();
    if (pw.newPassword.length < 8) return toast.error('New password must be at least 8 characters');
    if (pw.newPassword !== pw.confirm) return toast.error('New passwords do not match');
    setPwLoading(true);
    try {
      const res = await adminAuth.changePassword({ currentPassword: pw.currentPassword, newPassword: pw.newPassword });
      toast.success(res.data.message || 'Password updated');
      setPw({ currentPassword: '', newPassword: '', confirm: '' });
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to update password');
    } finally {
      setPwLoading(false);
    }
  };

  const country = COUNTRY_OPTIONS.find((c) => c.iso === DEFAULT_COUNTRY);

  return (
    <PageWrapper title="Settings" subtitle="Manage your admin account and review system status." width="narrow">
      <div className="card p-6 sm:p-8">
        <Section title="Profile" description="Your photo is shown in the sidebar and admin activity.">
          <div className="flex flex-col gap-5 sm:flex-row sm:items-center">
            <div className={avatarLoading ? 'opacity-50' : ''}>
              <Avatar name={user?.name} src={user?.avatar} size="xl" />
            </div>
            <div className="min-w-0 flex-1">
              <p className="font-medium text-gray-900">{user?.name}</p>
              <p className="truncate text-sm text-gray-500">{user?.email}</p>
              <div className="mt-3 flex flex-wrap gap-2">
                <button onClick={() => fileInputRef.current?.click()} disabled={avatarLoading} className="btn-secondary btn-sm">
                  <Camera className="h-3.5 w-3.5" /> {user?.avatar ? 'Change photo' : 'Upload photo'}
                </button>
                {user?.avatar && (
                  <button onClick={handleAvatarDelete} disabled={avatarLoading} className="btn-ghost btn-sm text-red-600 hover:bg-red-50 hover:text-red-700">
                    <Trash2 className="h-3.5 w-3.5" /> Remove
                  </button>
                )}
              </div>
              <input type="file" ref={fileInputRef} onChange={handleAvatarUpload} accept="image/*" className="hidden" />
            </div>
          </div>
        </Section>

        <Section title="Password" description="Use at least 8 characters. You'll stay signed in on this device.">
          <form onSubmit={handlePasswordChange} className="space-y-4">
            <div>
              <label htmlFor="current-password" className="label">Current password</label>
              <input id="current-password" type="password" autoComplete="current-password" required value={pw.currentPassword}
                onChange={(e) => setPw({ ...pw, currentPassword: e.target.value })} className="input" />
            </div>
            <div className="grid gap-4 sm:grid-cols-2">
              <div>
                <label htmlFor="new-password" className="label">New password</label>
                <input id="new-password" type="password" autoComplete="new-password" required minLength={8} value={pw.newPassword}
                  onChange={(e) => setPw({ ...pw, newPassword: e.target.value })} className="input" />
              </div>
              <div>
                <label htmlFor="confirm-password" className="label">Confirm new password</label>
                <input id="confirm-password" type="password" autoComplete="new-password" required minLength={8} value={pw.confirm}
                  onChange={(e) => setPw({ ...pw, confirm: e.target.value })}
                  className={`input ${pw.confirm && pw.confirm !== pw.newPassword ? 'input-error' : ''}`} />
              </div>
            </div>
            <div className="flex justify-end">
              <button type="submit" disabled={pwLoading} className="btn-primary">
                {pwLoading ? <Loader2 className="h-4 w-4 animate-spin" /> : <KeyRound className="h-4 w-4" />} Update password
              </button>
            </div>
          </form>
        </Section>

        <Section title="System status" description="Live connectivity from this browser to the Hunar backend.">
          <div className="divide-y divide-gray-100 rounded-lg border border-gray-200">
            <div className="flex items-center justify-between gap-4 px-4 py-3">
              <span className="flex items-center gap-2.5 text-sm text-gray-700"><Server className="h-4 w-4 text-gray-400" /> REST API</span>
              {status.checking ? <Loader2 className="h-4 w-4 animate-spin text-gray-400" /> : status.apiOk
                ? <Badge tone="green" dot label={`Operational · ${status.latency} ms`} />
                : <Badge tone="red" dot label="Unreachable" />}
            </div>
            <div className="flex items-center justify-between gap-4 px-4 py-3">
              <span className="flex items-center gap-2.5 text-sm text-gray-700"><Radio className="h-4 w-4 text-gray-400" /> Real-time (Socket.IO)</span>
              {status.checking ? <Loader2 className="h-4 w-4 animate-spin text-gray-400" /> : status.socket
                ? <Badge tone="green" dot label="Connected" />
                : <Badge tone="amber" dot label="Disconnected" />}
            </div>
          </div>
          <div className="mt-3 flex justify-end">
            <button onClick={checkStatus} disabled={status.checking} className="btn-ghost btn-sm">
              <RefreshCw className={`h-3.5 w-3.5 ${status.checking ? 'animate-spin' : ''}`} /> Re-check
            </button>
          </div>
        </Section>

        <Section title="Regional settings" description="Set per deployment through environment variables (VITE_CURRENCY_CODE, VITE_CURRENCY_SYMBOL, VITE_DEFAULT_COUNTRY).">
          <dl className="grid gap-4 sm:grid-cols-2">
            <div className="rounded-lg bg-gray-50 p-4">
              <dt className="flex items-center gap-1.5 text-xs text-gray-500"><Globe2 className="h-3.5 w-3.5" /> Default country</dt>
              <dd className="mt-1 text-sm font-medium text-gray-900">{country ? `${country.flag} ${country.name} (${country.dialCode})` : DEFAULT_COUNTRY}</dd>
            </div>
            <div className="rounded-lg bg-gray-50 p-4">
              <dt className="text-xs text-gray-500">Display currency</dt>
              <dd className="mt-1 text-sm font-medium text-gray-900">{CURRENCY.code} ({CURRENCY.symbol})</dd>
            </div>
          </dl>
        </Section>
      </div>
    </PageWrapper>
  );
};

export default AdminSettings;
