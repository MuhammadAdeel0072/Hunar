/**
 * Customer App Shell — sidebar navigation shared by all customer pages.
 */
import React from 'react';
import { Outlet } from 'react-router-dom';
import {
  LayoutDashboard, PlusCircle, Search, CalendarCheck, Wallet, Scale, UserCircle,
} from 'lucide-react';
import DashboardShell from './DashboardShell.jsx';

const SECTIONS = [
  {
    items: [
      { label: 'Dashboard', to: '/customer/dashboard', icon: LayoutDashboard },
      { label: 'Post a Job', to: '/customer/post-job', icon: PlusCircle },
      { label: 'Find Professionals', to: '/customer/professionals', icon: Search },
      { label: 'My Bookings', to: '/customer/bookings', icon: CalendarCheck },
    ],
  },
  {
    label: 'Account',
    items: [
      { label: 'Wallet', to: '/customer/wallet', icon: Wallet },
      { label: 'Disputes', to: '/customer/disputes', icon: Scale },
      { label: 'Profile & Settings', to: '/customer/profile', icon: UserCircle },
    ],
  },
];

const CustomerLayout = () => (
  <DashboardShell sections={SECTIONS} portalLabel="Customer" walletPath="/customer/wallet">
    <Outlet />
  </DashboardShell>
);

export default CustomerLayout;
