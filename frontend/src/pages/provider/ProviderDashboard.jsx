/**
 * Professional (provider) Dashboard
 *
 *  - Real-time job feed (Socket.IO `job:new`) with links to bid
 *  - Rating, wallet balance, active & completed bookings, verification status
 *  - Active bookings in progress
 */

import React, { useState, useEffect } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import toast from 'react-hot-toast';
import {
  Star, MapPin, ArrowRight, ShieldCheck, ChevronRight, Wallet, CalendarCheck, CheckCircle2, Radar, AlertTriangle,
} from 'lucide-react';
import useAuthStore from '../../store/auth/authStore.js';
import useSocket from '../../hooks/useSocket.js';
import * as jobService from '../../services/jobs/job.service.js';
import * as bookingService from '../../services/bookings/booking.service.js';
import StatCard from '../../components/common/StatCard.jsx';
import Badge from '../../components/common/Badge.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import Spinner from '../../components/common/Spinner.jsx';
import { formatCurrency, formatTimeAgo } from '../../utils/formatters.js';

const URGENCY_TONE = { immediate: 'red', today: 'amber', scheduled: 'gray' };

export const ProviderDashboard = () => {
  const { user } = useAuthStore();
  const navigate = useNavigate();
  const socket = useSocket();

  const [openJobs, setOpenJobs] = useState([]);
  const [activeBookings, setActiveBookings] = useState([]);
  const [completedCount, setCompletedCount] = useState(0);
  const [activeCount, setActiveCount] = useState(0);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();
    const fetchDashboardData = async () => {
      setLoading(true);
      try {
        const [jobsRes, bookingsRes, completedRes] = await Promise.all([
          jobService.getOpenJobs(),
          bookingService.getProviderBookings({ status: 'active' }),
          bookingService.getProviderBookings({ status: 'completed', limit: 1 }),
        ]);
        if (controller.signal.aborted) return;
        setOpenJobs(jobsRes.data.data || []);
        setActiveBookings(bookingsRes.data.data || []);
        setActiveCount(bookingsRes.data.pagination?.total ?? (bookingsRes.data.data || []).length);
        setCompletedCount(completedRes.data.pagination?.total ?? (completedRes.data.data || []).length);
      } catch (err) {
        if (!controller.signal.aborted) {
          console.error(err);
          toast.error('Failed to load dashboard data.');
        }
      } finally {
        if (!controller.signal.aborted) setLoading(false);
      }
    };
    fetchDashboardData();
    return () => controller.abort();
  }, []);

  // Real-time updates
  useEffect(() => {
    if (!socket) return undefined;

    const handleNewJob = (newJob) => setOpenJobs((prev) => [newJob, ...prev.filter((j) => j._id !== newJob._id)]);
    const removeJob = ({ jobId }) => setOpenJobs((prev) => prev.filter((j) => j._id !== jobId));
    const handleBookingUpdate = (data) => {
      if (data.status !== 'active') {
        setActiveBookings((prev) => prev.filter((b) => b._id !== data.bookingId));
        // Re-sync counters from the API rather than guessing locally
        Promise.all([
          bookingService.getProviderBookings({ status: 'active', limit: 1 }),
          bookingService.getProviderBookings({ status: 'completed', limit: 1 }),
        ])
          .then(([a, c]) => {
            setActiveCount(a.data.pagination?.total ?? 0);
            setCompletedCount(c.data.pagination?.total ?? 0);
          })
          .catch(() => {});
      }
    };
    const handleRatingUpdate = (data) => {
      useAuthStore.getState().updateUser({ rating: data.rating, totalReviews: data.totalReviews });
    };

    socket.on('job:new', handleNewJob);
    socket.on('job:expired', removeJob);
    socket.on('job:cancelled', removeJob);
    socket.on('booking:updated', handleBookingUpdate);
    socket.on('user:rating_updated', handleRatingUpdate);

    return () => {
      socket.off('job:new', handleNewJob);
      socket.off('job:expired', removeJob);
      socket.off('job:cancelled', removeJob);
      socket.off('booking:updated', handleBookingUpdate);
      socket.off('user:rating_updated', handleRatingUpdate);
    };
  }, [socket]);

  return (
    <div className="page">
      <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="text-xl font-semibold tracking-tight text-gray-900 sm:text-2xl">Welcome, {user?.name?.split(' ')[0]}</h1>
          <p className="mt-1 text-sm text-gray-500">New jobs near you appear here in real time.</p>
        </div>
        <Link to="/provider/jobs" className="btn-primary"><Radar className="h-4 w-4" /> Browse job requests</Link>
      </div>

      {!user?.verified && (
        <div className="flex flex-col gap-3 rounded-xl border border-amber-200 bg-amber-50 p-4 sm:flex-row sm:items-center">
          <AlertTriangle className="h-5 w-5 shrink-0 text-amber-600" />
          <div className="flex-1">
            <p className="text-sm font-medium text-amber-900">Get verified to win more jobs</p>
            <p className="text-sm text-amber-800">Upload an identity document — verified professionals earn a badge customers trust.</p>
          </div>
          <Link to="/provider/verification" className="btn-secondary btn-sm shrink-0">Verify now</Link>
        </div>
      )}

      {loading ? (
        <div className="flex h-28 items-center justify-center"><Spinner size="md" /></div>
      ) : (
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
          <StatCard
            label="Rating"
            value={user?.totalReviews > 0 ? `${Number(user.rating).toFixed(1)} / 5` : '—'}
            icon={Star}
            tone="amber"
            hint={user?.totalReviews > 0 ? `From ${user.totalReviews} review${user.totalReviews === 1 ? '' : 's'}` : 'No reviews yet'}
            to="/provider/profile"
          />
          <StatCard label="Wallet balance" value={formatCurrency(user?.walletBalance || 0)} icon={Wallet} tone="brand" hint="Earnings & payouts" to="/provider/wallet" />
          <StatCard label="Active bookings" value={activeCount} icon={CalendarCheck} tone="blue" hint="Jobs in progress" to="/provider/bookings" />
          <StatCard label="Completed jobs" value={completedCount} icon={CheckCircle2} tone="violet" hint={user?.verified ? 'Verified professional' : 'Verification pending'} />
        </div>
      )}

      <div className="grid grid-cols-1 gap-6 xl:grid-cols-5">
        {/* Live job feed */}
        <section className="card overflow-hidden xl:col-span-3">
          <div className="card-header">
            <div className="flex items-center gap-2">
              <h2 className="card-title">New job requests</h2>
              <span className="relative flex h-2 w-2" title="Live">
                <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-brand-400 opacity-60" />
                <span className="relative inline-flex h-2 w-2 rounded-full bg-brand-500" />
              </span>
            </div>
            <Link to="/provider/jobs" className="inline-flex items-center gap-1 text-sm font-medium text-brand-700 hover:text-brand-800">
              View all <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>
          {loading ? (
            <div className="flex h-40 items-center justify-center"><Spinner size="md" /></div>
          ) : openJobs.length === 0 ? (
            <EmptyState icon={Radar} title="No open jobs right now" description="We'll show new requests here the moment they're posted." />
          ) : (
            <ul className="divide-y divide-gray-100">
              {openJobs.slice(0, 6).map((job) => (
                <li key={job._id}>
                  <button onClick={() => navigate(`/provider/jobs/${job._id}`)} className="flex w-full items-center gap-4 px-5 py-4 text-left transition hover:bg-gray-50 sm:px-6">
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="text-sm font-medium capitalize text-gray-900">{job.service}</span>
                        <Badge tone={URGENCY_TONE[job.urgency] || 'gray'} label={job.urgency} />
                      </div>
                      <p className="mt-1 truncate text-sm text-gray-500">{job.description}</p>
                      <p className="mt-1 flex items-center gap-3 text-xs text-gray-500">
                        {job.address?.city && <span className="flex items-center gap-1"><MapPin className="h-3.5 w-3.5" /> {job.address.city}</span>}
                        <span>{formatTimeAgo(job.createdAt)}</span>
                      </p>
                    </div>
                    <div className="shrink-0 text-right">
                      <p className="text-sm font-semibold text-gray-900 tabular-nums">{formatCurrency(job.budget)}</p>
                      <p className="text-xs text-gray-500">budget</p>
                    </div>
                    <ChevronRight className="h-4 w-4 shrink-0 text-gray-300" />
                  </button>
                </li>
              ))}
            </ul>
          )}
        </section>

        {/* Active bookings */}
        <section className="card overflow-hidden xl:col-span-2">
          <div className="card-header">
            <h2 className="card-title">In progress</h2>
            <Link to="/provider/bookings" className="inline-flex items-center gap-1 text-sm font-medium text-brand-700 hover:text-brand-800">
              Bookings <ArrowRight className="h-3.5 w-3.5" />
            </Link>
          </div>
          {loading ? (
            <div className="flex h-40 items-center justify-center"><Spinner size="md" /></div>
          ) : activeBookings.length === 0 ? (
            <EmptyState icon={ShieldCheck} title="No active bookings" description="Win a bid and your booking will show up here." compact />
          ) : (
            <ul className="divide-y divide-gray-100">
              {activeBookings.slice(0, 5).map((booking) => (
                <li key={booking._id}>
                  <button onClick={() => navigate(`/provider/bookings/${booking._id}`)} className="flex w-full items-center gap-3 px-5 py-3.5 text-left transition hover:bg-gray-50">
                    <div className="min-w-0 flex-1">
                      <p className="truncate text-sm font-medium capitalize text-gray-900">{booking.jobId?.service}</p>
                      <p className="truncate text-xs text-gray-500">{booking.customerId?.name}</p>
                    </div>
                    <div className="shrink-0 text-right">
                      <p className="text-sm font-semibold text-gray-900 tabular-nums">{formatCurrency(booking.basePrice)}</p>
                      <p className="text-xs text-gray-500">your earnings</p>
                    </div>
                  </button>
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>
    </div>
  );
};

export default ProviderDashboard;
