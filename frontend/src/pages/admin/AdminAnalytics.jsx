/**
 * Admin — Analytics
 *
 * 30-day growth and revenue metrics from the analytics API.
 * API: GET /admin/analytics/overview, GET /admin/analytics/revenue
 */

import React, { useEffect, useState } from 'react';
import { Users, Briefcase, CalendarCheck, Banknote, AlertCircle } from 'lucide-react';
import toast from 'react-hot-toast';
import * as adminService from '../../services/admin/admin.service.js';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import StatCard from '../../components/common/StatCard.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import Spinner from '../../components/common/Spinner.jsx';
import { ActivityBarChart, RevenueAreaChart, fillDailySeries } from '../../components/admin/Charts.jsx';
import { formatCurrency } from '../../utils/formatters.js';

const AdminAnalytics = () => {
  const [revenue, setRevenue] = useState([]);
  const [activity, setActivity] = useState([]);
  const [overview, setOverview] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(false);
  const [showTable, setShowTable] = useState(false);

  const fetchData = async () => {
    setLoading(true);
    setError(false);
    try {
      const [revRes, overRes] = await Promise.all([
        adminService.getRevenueAnalytics(),
        adminService.getPlatformOverview(),
      ]);
      setRevenue(fillDailySeries(revRes.data.data, 30, 'date', ['revenue', 'totalBookingValue']));
      setActivity(fillDailySeries(overRes.data.data.activityData, 30, '_id', ['bookings']));
      setOverview(overRes.data.data);
    } catch {
      setError(true);
      toast.error('Failed to load analytics data.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => { fetchData(); }, []);

  const revenueTotal = revenue.reduce((s, d) => s + d.revenue, 0);
  const volumeTotal = revenue.reduce((s, d) => s + d.totalBookingValue, 0);

  return (
    <PageWrapper title="Analytics" subtitle="Growth, activity and revenue over the last 30 days.">
      {loading ? (
        <div className="flex min-h-[50vh] items-center justify-center"><Spinner size="lg" /></div>
      ) : error ? (
        <div className="card">
          <EmptyState icon={AlertCircle} title="Analytics unavailable" description="We couldn't load analytics data." action={<button onClick={fetchData} className="btn-primary">Try again</button>} />
        </div>
      ) : (
        <>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
            <StatCard label="New users (30d)" value={overview.thirtyDayStats.newUsers.toLocaleString()} icon={Users} tone="blue" />
            <StatCard label="New jobs (30d)" value={overview.thirtyDayStats.newJobs.toLocaleString()} icon={Briefcase} tone="gray" />
            <StatCard label="New bookings (30d)" value={overview.thirtyDayStats.newBookings.toLocaleString()} icon={CalendarCheck} tone="brand" />
            <StatCard label="Revenue (30d)" value={formatCurrency(revenueTotal)} icon={Banknote} tone="amber" hint={`${formatCurrency(volumeTotal)} completed booking volume`} />
          </div>

          <section className="card">
            <div className="card-header">
              <div>
                <h2 className="card-title">Platform revenue</h2>
                <p className="mt-0.5 text-xs text-gray-500">Platform fees from completed bookings, per day</p>
              </div>
              <button onClick={() => setShowTable((s) => !s)} className="btn-ghost btn-sm">{showTable ? 'Hide table' : 'View as table'}</button>
            </div>
            <div className="p-4 sm:p-5"><RevenueAreaChart data={revenue} height={320} /></div>
            {showTable && (
              <div className="table-container max-h-80 overflow-y-auto border-t border-gray-200">
                <table className="data-table">
                  <thead><tr><th>Date</th><th className="text-right">Revenue</th><th className="text-right">Booking volume</th></tr></thead>
                  <tbody>
                    {[...revenue].reverse().map((d) => (
                      <tr key={d.date}>
                        <td>{d.label}</td>
                        <td className="text-right tabular-nums">{formatCurrency(d.revenue)}</td>
                        <td className="text-right tabular-nums">{formatCurrency(d.totalBookingValue)}</td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </section>

          <section className="card">
            <div className="card-header">
              <div>
                <h2 className="card-title">Booking activity</h2>
                <p className="mt-0.5 text-xs text-gray-500">New bookings created per day</p>
              </div>
            </div>
            <div className="p-4 sm:p-5"><ActivityBarChart data={activity} height={280} /></div>
          </section>
        </>
      )}
    </PageWrapper>
  );
};

export default AdminAnalytics;
