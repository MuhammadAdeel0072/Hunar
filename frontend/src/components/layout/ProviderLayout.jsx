/**
 * Professional (provider) App Shell — sidebar navigation shared by all provider pages.
 */
import React from 'react';
import { Outlet } from 'react-router-dom';
import {
  LayoutDashboard, Radar, CalendarCheck, Wallet, ShieldCheck, Scale, UserCircle,
} from 'lucide-react';
import DashboardShell from './DashboardShell.jsx';
import useAuthStore from '../../store/auth/authStore.js';

const ProviderLayout = () => {
  const verified = useAuthStore((s) => s.user?.verified);

  const sections = [
    {
      items: [
        { label: 'Dashboard', to: '/provider/dashboard', icon: LayoutDashboard },
        { label: 'Job Requests', to: '/provider/jobs', icon: Radar },
        { label: 'My Bookings', to: '/provider/bookings', icon: CalendarCheck },
      ],
    },
    {
      label: 'Business',
      items: [
        { label: 'Earnings & Wallet', to: '/provider/wallet', icon: Wallet },
        { label: 'Profile & Reviews', to: '/provider/profile', icon: UserCircle },
        { label: 'Verification', to: '/provider/verification', icon: ShieldCheck, badge: verified ? 0 : 1 },
        { label: 'Disputes', to: '/provider/disputes', icon: Scale },
      ],
    },
  ];

  return (
    <DashboardShell sections={sections} portalLabel="Professional" walletPath="/provider/wallet">
      <Outlet />
    </DashboardShell>
  );
};

export default ProviderLayout;
