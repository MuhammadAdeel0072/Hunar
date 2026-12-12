/**
 * Admin Dashboard — live platform overview.
 *
 * All figures come from the API:
 *  - GET /admin/dashboard             → KPI counts, revenue, escrow, actionable items
 *  - GET /admin/analytics/overview    → 30-day booking activity
 *  - GET /admin/analytics/revenue     → 30-day platform revenue
 *  - GET /admin/bookings?limit=6      → recent bookings
 *  - GET /admin/users?limit=6         → recent registrations
 *  - GET /admin/providers?status=pending → verification queue
 */

import React, { useCallback, useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import {
  Users, BadgeCheck, CalendarCheck, Briefcase, Scale, Banknote,
  RefreshCw, ArrowRight, ShieldCheck, AlertCircle, UserPlus,
} from 'lucide-react';
import toast from 'react-hot-toast';
import * as adminService from '../../services/admin/admin.service.js';
import useAuthStore from '../../store/auth/authStore.js';
import StatCard from '../../components/common/StatCard.jsx';
import Badge from '../../components/common/Badge.jsx';
import Avatar from '../../components/common/Avatar.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import { ActivityBarChart, RevenueAreaChart, fillDailySeries } from '../../components/admin/Charts.jsx';
import { formatCurrency, formatDate, formatTimeAgo } from '../../utils/formatters.js';

const greeting = () => {
  const h = new Date().getHours();
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  return 'Good evening';
};

const Skeleton = ({ className = '' }) => <div className={`animate-pulse rounded-md bg-gray-100 ${className}`} />;

const Panel = ({ title, subtitle, action, children, className = '' }) => (
  <section className={`card flex flex-col ${className}`}>
    <div className="card-header">
      <div className="min-w-0">
        <h2 className="card-title">{title}</h2>
        {subtitle && <p className="mt-0.5 text-xs text-gray-500">{subtitle}</p>}
      </div>
      {action}
    </div>
    <div className="flex-1">{children}</div>
  </section>
);

const ViewAll = ({ to, label = 'View all' }) => (
  <Link to={to} className="inline-flex shrink-0 items-center gap-1 text-sm font-medium text-brand-700 hover:text-brand-800">
    {label} <ArrowRight className="h-3.5 w-3.5" />
  </Link>
);

const AdminDashboard = () => {
  const { user } = useAuthStore();
  const navigate = useNavigate();

  const [metrics, setMetrics] = useState(null);
  const [activity, setActivity] = useState([]);
  const [revenue, setRevenue] = useState([]);
  const [recentBookings, setRecentBookings] = useState([]);
  const [recentUsers, setRecentUsers] = useState([]);
  const [pendingProviders, setPendingProviders] = useState([]);
  const [loading, setLoading] = useState(true);
  const [refreshing, setRefreshing] = useState(false);
  const [error, setError] = useState(null);
  const [updatedAt, setUpdatedAt] = useState(null);

  const load = useCallback(async ({ silent = false } = {}) => {
    if (silent) setRefreshing(true);
    try {
      const [m, overview, rev, bookings, users, providers] = await Promise.allSettled([
        adminService.getDashboardMetrics(),
        adminService.getPlatformOverview(),
        adminService.getRevenueAnalytics(),
        adminService.getAllBookings({ limit: 6 }),
        adminService.getAllUsers({ limit: 6 }),
        adminService.getAllProviders({ status: 'pending', limit: 5 }),
      ]);

      if (m.status === 'rejected') throw m.reason;
      setMetrics(m.value.data.data);
      if (overview.status === 'fulfilled') {
        setActivity(fillDailySeries(overview.value.data.data.activityData, 30, '_id', ['bookings']));
      }
      if (rev.status === 'fulfilled') {
        setRevenue(fillDailySeries(rev.value.data.data, 30, 'date', ['revenue', 'totalBookingValue']));
      }
      if (bookings.status === 'fulfilled') setRecentBookings(bookings.value.data.data || []);
      if (users.status === 'fulfilled') setRecentUsers((users.value.data.data || []).filter((u) => u.role !== 'admin'));
      if (providers.status === 'fulfilled') setPendingProviders(providers.value.data.data || []);

      setError(null);
      setUpdatedAt(new Date());
    } catch (err) {
      setError(err.response?.data?.message || 'Failed to load dashboard data.');
      if (silent) toast.error('Failed to refresh dashboard.');
    } finally {
      setLoading(false);
      setRefreshing(false);
    }
  }, []);

  useEffect(() => {
    load();
    const interval = setInterval(() => load({ silent: true }), 30000);
    return () => clearInterval(interval);
  }, [load]);

  const totalBookings30d = activity.reduce((sum, d) => sum + d.bookings, 0);
  const revenue30d = revenue.reduce((sum, d) => sum + d.revenue, 0);

  return (
    <div className="page">
      {/* Welcome */}
      <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="text-xl font-semibold tracking-tight text-gray-900 sm:text-2xl">
            {greeting()}, {user?.name?.split(' ')[0] || 'Admin'}
          </h1>
          <p className="mt-1 text-sm text-gray-500">Here is what is happening on Hunar today.</p>
        </div>
        <div className="flex items-center gap-3">
          {updatedAt && (
            <span className="hidden items-center gap-2 text-xs text-gray-500 sm:inline-flex">
              <span className="relative flex h-2 w-2">
                <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-brand-400 opacity-60" />
                <span className="relative inline-flex h-2 w-2 rounded-full bg-brand-500" />
              </span>
              Live · updated {updatedAt.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
            </span>
          )}
          <button onClick={() => load({ silent: true })} disabled={refreshing || loading} className="btn-secondary">
            <RefreshCw className={`h-4 w-4 ${refreshing ? 'animate-spin' : ''}`} /> Refresh
          </button>
        </div>
      </div>

      {error && !metrics ? (
        <div className="card">
          <EmptyState
            icon={AlertCircle}
            title="We couldn't load the dashboard"
            description={error}
            action={<button onClick={() => { setLoading(true); load(); }} className="btn-primary">Try again</button>}
          />
        </div>
      ) : (
        <>
          {/* KPIs */}
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-3">
            {loading || !metrics ? (
              Array.from({ length: 6 }).map((_, i) => (
                <div key={i} className="card p-5 space-y-3">
                  <Skeleton className="h-4 w-28" />
                  <Skeleton className="h-7 w-20" />
                  <Skeleton className="h-3 w-36" />
                </div>
              ))
            ) : (
              <>
                <StatCard
                  label="Total users"
                  value={(metrics.users.customers + metrics.users.providers).toLocaleString()}
                  icon={Users}
                  tone="blue"
                  hint={`${metrics.users.customers.toLocaleString()} customers · ${metrics.users.providers.toLocaleString()} professionals`}
                  to="/admin/users"
                />
                <StatCard
                  label="Professionals"
                  value={metrics.users.providers.toLocaleString()}
                  icon={BadgeCheck}
                  tone="violet"
                  hint={`${metrics.users.verifiedProviders.toLocaleString()} verified · ${metrics.actionable.pendingVerifications} awaiting review`}
                  to="/admin/providers"
                />
                <StatCard
                  label="Total bookings"
                  value={metrics.bookings.total.toLocaleString()}
                  icon={CalendarCheck}
                  tone="brand"
                  hint={`${metrics.bookings.active.toLocaleString()} currently active`}
                  to="/admin/bookings"
                />
                <StatCard
                  label="Active jobs"
                  value={metrics.jobs.open.toLocaleString()}
                  icon={Briefcase}
                  tone="gray"
                  hint={`Open for bidding · ${metrics.jobs.total.toLocaleString()} posted in total`}
                  to="/admin/jobs"
                />
                <StatCard
                  label="Pending disputes"
                  value={metrics.actionable.openDisputes.toLocaleString()}
                  icon={Scale}
                  tone={metrics.actionable.openDisputes > 0 ? 'red' : 'gray'}
                  hint={metrics.actionable.openDisputes > 0 ? 'Require admin mediation' : 'No open disputes'}
                  to="/admin/disputes"
                />
                <StatCard
                  label="Platform revenue"
                  value={formatCurrency(metrics.finances.platformRevenue)}
                  icon={Banknote}
                  tone="amber"
                  hint={`From completed bookings · ${formatCurrency(metrics.finances.pendingEscrow)} in escrow`}
                  to="/admin/analytics"
                />
              </>
            )}
          </div>

          {/* Charts */}
          <div className="grid grid-cols-1 gap-6 xl:grid-cols-2">
            <Panel
              title="Booking activity"
              subtitle={loading ? 'Last 30 days' : `${totalBookings30d.toLocaleString()} bookings in the last 30 days`}
              action={<ViewAll to="/admin/analytics" label="Analytics" />}
            >
              <div className="p-4 sm:p-5">
                {loading ? <Skeleton className="h-[260px] w-full" /> : <ActivityBarChart data={activity} />}
              </div>
            </Panel>
            <Panel
              title="Platform revenue"
              subtitle={loading ? 'Last 30 days' : `${formatCurrency(revenue30d)} from completed bookings in the last 30 days`}
              action={<ViewAll to="/admin/wallet" label="Revenue" />}
            >
              <div className="p-4 sm:p-5">
                {loading ? <Skeleton className="h-[260px] w-full" /> : <RevenueAreaChart data={revenue} />}
              </div>
            </Panel>
          </div>

          {/* Recent bookings + verification queue */}
          <div className="grid grid-cols-1 gap-6 xl:grid-cols-3">
            <Panel title="Recent bookings" action={<ViewAll to="/admin/bookings" />} className="xl:col-span-2 overflow-hidden">
              {loading ? (
                <div className="space-y-3 p-5">{Array.from({ length: 5 }).map((_, i) => <Skeleton key={i} className="h-9 w-full" />)}</div>
              ) : recentBookings.length === 0 ? (
                <EmptyState icon={CalendarCheck} title="No bookings yet" description="Bookings will appear here once customers accept bids." compact />
              ) : (
                <div className="table-container">
                  <table className="data-table">
                    <thead>
                      <tr>
                        <th>Service</th>
                        <th>Customer</th>
                        <th className="hidden md:table-cell">Professional</th>
                        <th className="text-right">Amount</th>
                        <th>Status</th>
                      </tr>
                    </thead>
                    <tbody>
                      {recentBookings.map((b) => (
                        <tr key={b._id} className="cursor-pointer" onClick={() => navigate(`/admin/bookings?open=${b._id}`)}>
                          <td>
                            <p className="font-medium capitalize text-gray-900">{b.jobId?.service || '—'}</p>
                            <p className="text-xs text-gray-500">{formatDate(b.createdAt)}</p>
                          </td>
                          <td className="whitespace-nowrap">{b.customerId?.name || '—'}</td>
                          <td className="hidden whitespace-nowrap md:table-cell">{b.providerId?.name || '—'}</td>
                          <td className="whitespace-nowrap text-right font-medium text-gray-900 tabular-nums">{formatCurrency(b.totalAmount)}</td>
                          <td><Badge status={b.status} /></td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </Panel>

            <Panel
              title="Pending verification"
              subtitle={metrics ? `${metrics.actionable.pendingVerifications} professional(s) awaiting review` : undefined}
              action={<ViewAll to="/admin/providers?status=pending" label="Review" />}
            >
              {loading ? (
                <div className="space-y-3 p-5">{Array.from({ length: 4 }).map((_, i) => <Skeleton key={i} className="h-10 w-full" />)}</div>
              ) : pendingProviders.length === 0 ? (
                <EmptyState icon={ShieldCheck} title="All caught up" description="No professionals are waiting for verification." compact />
              ) : (
                <ul className="divide-y divide-gray-100">
                  {pendingProviders.map((p) => (
                    <li key={p._id}>
                      <Link to={`/admin/providers?status=pending&open=${p._id}`} className="flex items-center gap-3 px-5 py-3 transition hover:bg-gray-50">
                        <Avatar name={p.name} src={p.avatar} size="sm" />
                        <div className="min-w-0 flex-1">
                          <p className="truncate text-sm font-medium text-gray-900">{p.name}</p>
                          <p className="truncate text-xs capitalize text-gray-500">{p.speciality || 'No speciality'} · {p.city || '—'}</p>
                        </div>
                        <Badge status="pending" />
                      </Link>
                    </li>
                  ))}
                </ul>
              )}
            </Panel>
          </div>

          {/* Recent registrations */}
          <Panel title="Recent registrations" action={<ViewAll to="/admin/users" />}>
            {loading ? (
              <div className="grid gap-3 p-5 sm:grid-cols-2 lg:grid-cols-3">{Array.from({ length: 6 }).map((_, i) => <Skeleton key={i} className="h-12 w-full" />)}</div>
            ) : recentUsers.length === 0 ? (
              <EmptyState icon={UserPlus} title="No registrations yet" compact />
            ) : (
              <ul className="grid divide-y divide-gray-100 sm:grid-cols-2 sm:divide-y-0 lg:grid-cols-3">
                {recentUsers.map((u) => (
                  <li key={u._id} className="flex items-center gap-3 px-5 py-3.5">
                    <Avatar name={u.name} src={u.avatar} size="md" />
                    <div className="min-w-0 flex-1">
                      <p className="truncate text-sm font-medium text-gray-900">{u.name}</p>
                      <p className="truncate text-xs text-gray-500">{u.email}</p>
                    </div>
                    <div className="flex shrink-0 flex-col items-end gap-1">
                      <Badge status={u.role} label={u.role === 'provider' ? 'Professional' : u.role} />
                      <span className="text-[11px] text-gray-400">{formatTimeAgo(u.createdAt)}</span>
                    </div>
                  </li>
                ))}
              </ul>
            )}
          </Panel>
        </>
      )}
    </div>
  );
};

export default AdminDashboard;
