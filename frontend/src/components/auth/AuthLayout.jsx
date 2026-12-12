/**
 * Split-screen layout for sign-in / sign-up pages.
 * Left: brand panel (desktop only). Right: form content.
 */
import React from 'react';
import { Link } from 'react-router-dom';
import { ShieldCheck, Zap, BadgeCheck } from 'lucide-react';
import { Logo } from '../brand/Logo.jsx';
import { APP_NAME } from '../../config/app.js';

const POINTS = [
  { icon: Zap, title: 'Live competitive bids', text: 'Professionals nearby compete for your job in real time.' },
  { icon: BadgeCheck, title: 'Verified professionals', text: 'Identity-checked pros with genuine customer reviews.' },
  { icon: ShieldCheck, title: 'Escrow-protected payments', text: 'Funds are released only when the work is complete.' },
];

const AuthLayout = ({ title, subtitle, children, footer }) => (
  <div className="min-h-screen bg-white lg:grid lg:grid-cols-[minmax(0,5fr)_minmax(0,6fr)]">
    {/* Brand panel */}
    <aside className="relative hidden overflow-hidden bg-brand-950 lg:flex lg:flex-col lg:justify-between p-12 xl:p-16">
      <div
        className="pointer-events-none absolute inset-0 opacity-[0.07]"
        style={{ backgroundImage: 'radial-gradient(#fff 1px, transparent 1px)', backgroundSize: '22px 22px' }}
        aria-hidden="true"
      />
      <Link to="/" className="relative">
        <Logo size="md" inverted />
      </Link>
      <div className="relative max-w-md">
        <h2 className="text-3xl font-semibold leading-tight tracking-tight text-white">
          Skilled hands for every job, at a fair price.
        </h2>
        <p className="mt-3 text-sm leading-relaxed text-brand-100/80">
          {APP_NAME} connects you with trusted local professionals — electricians, plumbers, cleaners and more.
        </p>
        <ul className="mt-10 space-y-6">
          {POINTS.map(({ icon: Icon, title, text }) => (
            <li key={title} className="flex gap-4">
              <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-white/10 text-brand-200 ring-1 ring-white/10">
                <Icon className="h-[18px] w-[18px]" />
              </span>
              <div>
                <p className="text-sm font-semibold text-white">{title}</p>
                <p className="mt-0.5 text-sm text-brand-100/70">{text}</p>
              </div>
            </li>
          ))}
        </ul>
      </div>
      <p className="relative text-xs text-brand-100/50">© {new Date().getFullYear()} {APP_NAME}. All rights reserved.</p>
    </aside>

    {/* Form panel */}
    <main className="flex min-h-screen flex-col px-4 py-8 sm:px-6 lg:px-12">
      <div className="lg:hidden">
        <Link to="/"><Logo size="md" /></Link>
      </div>
      <div className="mx-auto flex w-full max-w-md flex-1 flex-col justify-center py-10">
        <div className="mb-8">
          <h1 className="text-2xl font-semibold tracking-tight text-gray-900">{title}</h1>
          {subtitle && <p className="mt-1.5 text-sm text-gray-500">{subtitle}</p>}
        </div>
        {children}
        {footer && <div className="mt-8 text-center text-sm text-gray-600">{footer}</div>}
      </div>
    </main>
  </div>
);

export default AuthLayout;
