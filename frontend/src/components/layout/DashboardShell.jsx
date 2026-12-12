/**
 * Dashboard application shell
 *
 * Shared by the admin, customer and professional portals:
 *  - Persistent left sidebar on desktop (collapsible, state remembered per browser)
 *  - Off-canvas drawer on tablet/mobile (closes on navigation, Escape or backdrop)
 *  - Sticky top bar with wallet balance and the signed-in user
 *
 * Props:
 *  - sections: [{ label?: string, items: [{ label, to, icon, badge?, end? }] }]
 *  - portalLabel: short label shown under the logo (e.g. "Admin console")
 *  - walletPath: route of the role's wallet page (omit to hide the wallet chip)
 *  - children: page content (usually <Outlet />)
 */

import React, { useCallback, useEffect, useState } from 'react';
import { Link, NavLink, useLocation, useNavigate } from 'react-router-dom';
import { LogOut, Menu, PanelLeftClose, PanelLeftOpen, Wallet, X } from 'lucide-react';
import toast from 'react-hot-toast';
import useAuthStore from '../../store/auth/authStore.js';
import { Logo, LogoMark } from '../brand/Logo.jsx';
import Avatar from '../common/Avatar.jsx';
import { formatCurrency } from '../../utils/formatters.js';

const COLLAPSE_KEY = 'hunar-sidebar-collapsed';

const ROLE_LABEL = { admin: 'Administrator', customer: 'Customer', provider: 'Professional' };

const NavItem = ({ item, collapsed, onNavigate }) => {
  const Icon = item.icon;
  return (
    <NavLink
      to={item.to}
      end={item.end}
      onClick={onNavigate}
      title={collapsed ? item.label : undefined}
      className={({ isActive }) =>
        `group relative flex items-center gap-3 rounded-lg px-3 py-2 text-sm font-medium transition-colors duration-150 ${
          collapsed ? 'lg:justify-center lg:px-0' : ''
        } ${
          isActive
            ? 'bg-brand-50 text-brand-700'
            : 'text-gray-600 hover:bg-gray-100 hover:text-gray-900'
        }`
      }
    >
      {({ isActive }) => (
        <>
          {isActive && <span className="absolute left-0 top-1.5 bottom-1.5 w-[3px] rounded-r-full bg-brand-600" aria-hidden="true" />}
          <Icon className={`h-[18px] w-[18px] shrink-0 ${isActive ? 'text-brand-600' : 'text-gray-400 group-hover:text-gray-600'}`} />
          <span className={`truncate ${collapsed ? 'lg:hidden' : ''}`}>{item.label}</span>
          {item.badge > 0 && (
            <>
              <span
                className={`ml-auto inline-flex min-w-[1.25rem] items-center justify-center rounded-full bg-red-50 px-1.5 text-[11px] font-semibold text-red-700 ring-1 ring-inset ring-red-600/15 tabular-nums ${
                  collapsed ? 'lg:hidden' : ''
                }`}
              >
                {item.badge > 99 ? '99+' : item.badge}
              </span>
              {collapsed && <span className="absolute right-3 top-1.5 hidden h-2 w-2 rounded-full bg-red-500 ring-2 ring-white lg:block" />}
            </>
          )}
        </>
      )}
    </NavLink>
  );
};

const SidebarContent = ({ sections, portalLabel, collapsed, onNavigate, onLogout, user }) => (
  <div className="flex h-full flex-col">
    {/* Brand */}
    <div className={`flex h-16 shrink-0 items-center border-b border-gray-200 px-4 ${collapsed ? 'lg:justify-center lg:px-0' : ''}`}>
      <Link to={`/${user?.role}/dashboard`} onClick={onNavigate} className="flex items-center gap-2.5 min-w-0">
        <LogoMark className="h-8 w-8 shrink-0" />
        <span className={`min-w-0 ${collapsed ? 'lg:hidden' : ''}`}>
          <span className="block text-base font-bold leading-tight tracking-tight text-gray-900">Hunar</span>
          {portalLabel && <span className="block truncate text-[11px] font-medium leading-tight text-gray-500">{portalLabel}</span>}
        </span>
      </Link>
    </div>

    {/* Navigation */}
    <nav className="flex-1 overflow-y-auto scrollbar-thin px-3 py-4 space-y-6" aria-label="Main">
      {sections.map((section, idx) => (
        <div key={section.label || idx}>
          {section.label && (
            <p className={`mb-1.5 px-3 text-[11px] font-semibold uppercase tracking-wider text-gray-400 ${collapsed ? 'lg:hidden' : ''}`}>
              {section.label}
            </p>
          )}
          {collapsed && idx > 0 && <div className="mx-3 mb-2 hidden border-t border-gray-200 lg:block" />}
          <div className="space-y-0.5">
            {section.items.map((item) => (
              <NavItem key={item.to} item={item} collapsed={collapsed} onNavigate={onNavigate} />
            ))}
          </div>
        </div>
      ))}
    </nav>

    {/* User + logout */}
    <div className="shrink-0 border-t border-gray-200 p-3 space-y-1">
      <div className={`flex items-center gap-3 rounded-lg px-2 py-2 ${collapsed ? 'lg:justify-center lg:px-0' : ''}`}>
        <Avatar name={user?.name} src={user?.avatar} size="sm" />
        <div className={`min-w-0 ${collapsed ? 'lg:hidden' : ''}`}>
          <p className="truncate text-sm font-medium text-gray-900">{user?.name}</p>
          <p className="truncate text-xs text-gray-500">{user?.email}</p>
        </div>
      </div>
      <button
        onClick={onLogout}
        title={collapsed ? 'Log out' : undefined}
        className={`flex w-full items-center gap-3 rounded-lg px-3 py-2 text-sm font-medium text-gray-600 transition-colors hover:bg-red-50 hover:text-red-700 ${
          collapsed ? 'lg:justify-center lg:px-0' : ''
        }`}
      >
        <LogOut className="h-[18px] w-[18px] shrink-0" />
        <span className={collapsed ? 'lg:hidden' : ''}>Log out</span>
      </button>
    </div>
  </div>
);

const DashboardShell = ({ sections, portalLabel, walletPath, children }) => {
  const { user, logout } = useAuthStore();
  const navigate = useNavigate();
  const location = useLocation();

  const [collapsed, setCollapsed] = useState(() => {
    try {
      return localStorage.getItem(COLLAPSE_KEY) === '1';
    } catch {
      return false;
    }
  });
  const [mobileOpen, setMobileOpen] = useState(false);

  useEffect(() => {
    try {
      localStorage.setItem(COLLAPSE_KEY, collapsed ? '1' : '0');
    } catch {
      /* storage unavailable — preference simply isn't remembered */
    }
  }, [collapsed]);

  // Close the mobile drawer whenever the route changes
  useEffect(() => {
    setMobileOpen(false);
  }, [location.pathname]);

  // Escape closes the drawer; lock body scroll while it is open
  useEffect(() => {
    if (!mobileOpen) return undefined;
    const onKey = (e) => e.key === 'Escape' && setMobileOpen(false);
    document.addEventListener('keydown', onKey);
    const prev = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    return () => {
      document.removeEventListener('keydown', onKey);
      document.body.style.overflow = prev;
    };
  }, [mobileOpen]);

  const handleLogout = useCallback(() => {
    logout();
    toast.success('Logged out successfully.');
    navigate('/');
  }, [logout, navigate]);

  // Title of the current page for the top bar
  const current = sections
    .flatMap((s) => s.items)
    .filter((i) => location.pathname === i.to || location.pathname.startsWith(`${i.to}/`))
    .sort((a, b) => b.to.length - a.to.length)[0];

  return (
    <div className="min-h-screen bg-bg">
      {/* Desktop sidebar */}
      <aside
        className={`fixed inset-y-0 left-0 z-40 hidden border-r border-gray-200 bg-white transition-[width] duration-200 ease-out lg:block ${
          collapsed ? 'w-[72px]' : 'w-64'
        }`}
      >
        <SidebarContent
          sections={sections}
          portalLabel={portalLabel}
          collapsed={collapsed}
          onLogout={handleLogout}
          user={user}
        />
      </aside>

      {/* Mobile drawer */}
      {mobileOpen && (
        <div className="fixed inset-0 z-50 lg:hidden" role="dialog" aria-modal="true" aria-label="Navigation">
          <div className="absolute inset-0 bg-gray-950/40 animate-fade-in" onClick={() => setMobileOpen(false)} />
          <aside className="relative h-full w-72 max-w-[85vw] bg-white shadow-2xl animate-slide-in-left">
            <button
              onClick={() => setMobileOpen(false)}
              className="icon-btn absolute right-3 top-3.5 z-10"
              aria-label="Close navigation"
            >
              <X className="h-5 w-5" />
            </button>
            <SidebarContent
              sections={sections}
              portalLabel={portalLabel}
              collapsed={false}
              onNavigate={() => setMobileOpen(false)}
              onLogout={handleLogout}
              user={user}
            />
          </aside>
        </div>
      )}

      {/* Main column */}
      <div className={`flex min-h-screen flex-col transition-[padding] duration-200 ease-out ${collapsed ? 'lg:pl-[72px]' : 'lg:pl-64'}`}>
        <header className="sticky top-0 z-30 flex h-16 shrink-0 items-center gap-3 border-b border-gray-200 bg-white/90 px-4 backdrop-blur sm:px-6 lg:px-8">
          <button onClick={() => setMobileOpen(true)} className="icon-btn -ml-2 lg:hidden" aria-label="Open navigation">
            <Menu className="h-5 w-5" />
          </button>
          <button
            onClick={() => setCollapsed((c) => !c)}
            className="icon-btn -ml-2 hidden lg:inline-flex"
            aria-label={collapsed ? 'Expand sidebar' : 'Collapse sidebar'}
            title={collapsed ? 'Expand sidebar' : 'Collapse sidebar'}
          >
            {collapsed ? <PanelLeftOpen className="h-5 w-5" /> : <PanelLeftClose className="h-5 w-5" />}
          </button>

          <Link to={`/${user?.role}/dashboard`} className="lg:hidden">
            <Logo size="sm" />
          </Link>

          <div className="hidden min-w-0 lg:block">
            <p className="truncate text-sm font-medium text-gray-900">{current?.label || ''}</p>
          </div>

          <div className="ml-auto flex items-center gap-2 sm:gap-3">
            {walletPath && (
              <Link
                to={walletPath}
                className="inline-flex items-center gap-1.5 rounded-lg border border-gray-200 bg-white px-2.5 py-1.5 text-xs font-semibold text-gray-700 shadow-sm transition hover:border-gray-300 hover:bg-gray-50"
                title="Wallet balance"
              >
                <Wallet className="h-3.5 w-3.5 text-brand-600" />
                <span className="tabular-nums">{formatCurrency(user?.walletBalance || 0)}</span>
              </Link>
            )}
            <div className="hidden items-center gap-2.5 border-l border-gray-200 pl-3 sm:flex">
              <Avatar name={user?.name} src={user?.avatar} size="sm" />
              <div className="hidden leading-tight md:block">
                <p className="max-w-[10rem] truncate text-sm font-medium text-gray-900">{user?.name}</p>
                <p className="text-xs text-gray-500">{ROLE_LABEL[user?.role] || user?.role}</p>
              </div>
            </div>
          </div>
        </header>

        <main className="flex-1">{children}</main>
      </div>
    </div>
  );
};

export default DashboardShell;
