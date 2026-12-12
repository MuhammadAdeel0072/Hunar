/**
 * Admin App Shell
 *
 * Persistent left sidebar for every admin page. Pending-dispute and
 * pending-verification counts are fetched from the dashboard metrics API
 * and shown as badges next to their menu items.
 */
import React, { useEffect, useState } from 'react';
import { Outlet } from 'react-router-dom';
import {
  LayoutDashboard, Users, BadgeCheck, Briefcase, CalendarCheck,
  Scale, BarChart3, Wallet, Settings,
} from 'lucide-react';
import DashboardShell from './DashboardShell.jsx';
import * as adminService from '../../services/admin/admin.service.js';

const AdminLayout = () => {
  const [counts, setCounts] = useState({ disputes: 0, verifications: 0 });

  useEffect(() => {
    let cancelled = false;
    const load = async () => {
      try {
        const res = await adminService.getDashboardMetrics();
        if (!cancelled) {
          setCounts({
            disputes: res.data.data?.actionable?.openDisputes || 0,
            verifications: res.data.data?.actionable?.pendingVerifications || 0,
          });
        }
      } catch {
        /* badges are optional; pages surface their own errors */
      }
    };
    load();
    const interval = setInterval(load, 60000);
    return () => {
      cancelled = true;
      clearInterval(interval);
    };
  }, []);

  const sections = [
    {
      items: [{ label: 'Dashboard', to: '/admin/dashboard', icon: LayoutDashboard }],
    },
    {
      label: 'Management',
      items: [
        { label: 'User Management', to: '/admin/users', icon: Users },
        { label: 'Professionals', to: '/admin/providers', icon: BadgeCheck, badge: counts.verifications },
        { label: 'Jobs & Services', to: '/admin/jobs', icon: Briefcase },
        { label: 'Bookings', to: '/admin/bookings', icon: CalendarCheck },
        { label: 'Disputes', to: '/admin/disputes', icon: Scale, badge: counts.disputes },
      ],
    },
    {
      label: 'Insights',
      items: [
        { label: 'Analytics', to: '/admin/analytics', icon: BarChart3 },
        { label: 'Revenue', to: '/admin/wallet', icon: Wallet },
      ],
    },
    {
      label: 'System',
      items: [{ label: 'Settings', to: '/admin/settings', icon: Settings }],
    },
  ];

  return (
    <DashboardShell sections={sections} portalLabel="Admin console">
      <Outlet />
    </DashboardShell>
  );
};

export default AdminLayout;
