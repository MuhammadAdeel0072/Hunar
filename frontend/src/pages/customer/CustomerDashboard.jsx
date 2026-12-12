/**
 * Customer Dashboard
 *
 *  - Greeting with primary "Post a job" action
 *  - Wallet balance, active bookings, open jobs (live API data)
 *  - Quick service shortcuts → Post Job pre-filled with the category
 *  - Recently posted jobs with status and bid count
 */

import React, { useState, useEffect } from 'react';
import { useNavigate, Link } from 'react-router-dom';
import toast from 'react-hot-toast';
import {
  Wallet, PlusCircle, ArrowRight, Wrench, PlugZap, Sparkles, Snowflake, Hammer, Paintbrush,
  CalendarCheck, Briefcase, ChevronRight, Search, Users,
} from 'lucide-react';
import useAuthStore from '../../store/auth/authStore.js';
import * as jobService from '../../services/jobs/job.service.js';
import * as walletService from '../../services/wallet/wallet.service.js';
import * as bookingService from '../../services/bookings/booking.service.js';
import StatCard from '../../components/common/StatCard.jsx';
import Badge from '../../components/common/Badge.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import Spinner from '../../components/common/Spinner.jsx';
import { formatCurrency, formatTimeAgo } from '../../utils/formatters.js';

const QUICK_SERVICES = [
  { value: 'plumber', label: 'Plumber', icon: Wrench },
  { value: 'electrician', label: 'Electrician', icon: PlugZap },
  { value: 'ac repair', label: 'AC Repair', icon: Snowflake },
  { value: 'cleaning', label: 'Cleaning', icon: Sparkles },
  { value: 'carpentry', label: 'Carpentry', icon: Hammer },
  { value: 'painter', label: 'Painter', icon: Paintbrush },
];

const JOB_STATUS_LABEL = { accepted: 'Booked' };

export const CustomerDashboard = () => {
  const { user, updateUser } = useAuthStore();
  const navigate = useNavigate();

  const [jobs, setJobs] = useState([]);
  const [bookingsCount, setBookingsCount] = useState(0);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const controller = new AbortController();
    const fetchDashboardData = async () => {
      setLoading(true);
      try {
        const [walletRes, jobsRes, bookingsRes] = await Promise.all([
          walletService.getWallet(),
          jobService.getMyJobs(),
          bookingService.getCustomerBookings({ status: 'active' }),
        ]);
        if (controller.signal.aborted) return;
        updateUser({ walletBalance: walletRes.data.data.walletBalance });
        setJobs(jobsRes.data.data || []);
        setBookingsCount(bookingsRes.data.pagination?.total || bookingsRes.data.data?.length || 0);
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
  }, [updateUser]);

  const openJobs = jobs.filter((j) => j.status === 'open').length;

  return (
    <div className="page">
      {/* Greeting */}
      <div className="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="text-xl font-semibold tracking-tight text-gray-900 sm:text-2xl">
            Welcome back, {user?.name?.split(' ')[0]}
          </h1>
          <p className="mt-1 text-sm text-gray-500">What do you need help with today?</p>
        </div>
        <div className="flex gap-2">
          <Link to="/customer/professionals" className="btn-secondary"><Search className="h-4 w-4" /> Find professionals</Link>
          <Link to="/customer/post-job" className="btn-primary"><PlusCircle className="h-4 w-4" /> Post a job</Link>
        </div>
      </div>

      {/* Stats */}
      {loading ? (
        <div className="flex h-28 items-center justify-center"><Spinner size="md" /></div>
      ) : (
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
          <StatCard label="Wallet balance" value={formatCurrency(user?.walletBalance || 0)} icon={Wallet} tone="brand" hint="Top up to book faster" to="/customer/wallet" />
          <StatCard label="Active bookings" value={bookingsCount} icon={CalendarCheck} tone="blue" hint="Jobs in progress" to="/customer/bookings" />
          <StatCard label="Open jobs" value={openJobs} icon={Briefcase} tone="amber" hint="Receiving bids right now" />
        </div>
      )}

      {/* Quick services */}
      <section className="card">
        <div className="card-header">
          <div>
            <h2 className="card-title">Book a service</h2>
            <p className="mt-0.5 text-xs text-gray-500">Pick a category to start a job request</p>
          </div>
        </div>
        <div className="grid grid-cols-2 gap-3 p-4 sm:grid-cols-3 sm:p-5 lg:grid-cols-6">
          {QUICK_SERVICES.map(({ value, label, icon: Icon }) => (
            <button
              key={value}
              onClick={() => navigate(`/customer/post-job?category=${encodeURIComponent(value)}`)}
              className="group flex flex-col items-center gap-2 rounded-lg border border-gray-200 px-3 py-4 text-center transition hover:border-brand-300 hover:bg-brand-50/40"
            >
              <span className="flex h-10 w-10 items-center justify-center rounded-lg bg-gray-100 text-gray-600 transition group-hover:bg-white group-hover:text-brand-700">
                <Icon className="h-5 w-5" />
              </span>
              <span className="text-sm font-medium text-gray-800">{label}</span>
            </button>
          ))}
        </div>
      </section>

      {/* Recent jobs */}
      <section className="card overflow-hidden">
        <div className="card-header">
          <h2 className="card-title">Your recent jobs</h2>
          <Link to="/customer/post-job" className="inline-flex items-center gap-1 text-sm font-medium text-brand-700 hover:text-brand-800">
            New job <ArrowRight className="h-3.5 w-3.5" />
          </Link>
        </div>

        {loading ? (
          <div className="flex h-40 items-center justify-center"><Spinner size="md" /></div>
        ) : jobs.length === 0 ? (
          <EmptyState
            icon={Briefcase}
            title="You haven't posted any jobs yet"
            description="Describe what you need and verified professionals nearby will send you offers."
            action={<Link to="/customer/post-job" className="btn-primary"><PlusCircle className="h-4 w-4" /> Post your first job</Link>}
          />
        ) : (
          <ul className="divide-y divide-gray-100">
            {jobs.slice(0, 6).map((job) => (
              <li key={job._id}>
                <button
                  onClick={() => navigate(`/customer/jobs/${job._id}`)}
                  className="flex w-full items-center gap-4 px-5 py-4 text-left transition hover:bg-gray-50 sm:px-6"
                >
                  <div className="min-w-0 flex-1">
                    <div className="flex flex-wrap items-center gap-2">
                      <span className="text-sm font-medium capitalize text-gray-900">{job.service}</span>
                      <Badge status={job.status} label={JOB_STATUS_LABEL[job.status]} />
                    </div>
                    <p className="mt-1 truncate text-sm text-gray-500">{job.description}</p>
                  </div>
                  <div className="hidden shrink-0 text-right sm:block">
                    <p className="text-sm font-medium text-gray-900 tabular-nums">{formatCurrency(job.budget)}</p>
                    <p className="text-xs text-gray-500">{formatTimeAgo(job.createdAt)}</p>
                  </div>
                  <div className="flex shrink-0 items-center gap-1.5 rounded-md bg-gray-100 px-2 py-1 text-xs font-medium text-gray-700" title="Bids received">
                    <Users className="h-3.5 w-3.5 text-gray-500" /> {job.bidCount || job.bids?.length || 0}
                  </div>
                  <ChevronRight className="h-4 w-4 shrink-0 text-gray-300" />
                </button>
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  );
};

export default CustomerDashboard;
