/**
 * Status badge — maps domain statuses to a consistent colour language.
 *
 * Props: status (string), label (optional override), dot (show leading dot)
 */
import React from 'react';

const TONES = {
  green: 'badge-green',
  gray: 'badge-gray',
  red: 'badge-red',
  amber: 'badge-amber',
  blue: 'badge-blue',
  violet: 'badge-violet',
};

const STATUS_TONE = {
  // bookings
  active: 'blue',
  completed: 'green',
  cancelled: 'gray',
  // jobs
  open: 'green',
  accepted: 'blue',
  expired: 'gray',
  // verification
  approved: 'green',
  verified: 'green',
  pending: 'amber',
  rejected: 'red',
  unsubmitted: 'gray',
  not_submitted: 'gray',
  // disputes
  under_review: 'amber',
  resolved: 'green',
  closed: 'gray',
  // escrow
  held: 'amber',
  released: 'green',
  refunded: 'violet',
  // accounts
  suspended: 'red',
  // roles
  customer: 'blue',
  provider: 'violet',
  admin: 'gray',
};

const DOT = {
  green: 'bg-brand-500', gray: 'bg-gray-400', red: 'bg-red-500',
  amber: 'bg-amber-500', blue: 'bg-sky-500', violet: 'bg-violet-500',
};

export const Badge = ({ status, label, tone, dot = false, className = '' }) => {
  const t = tone || STATUS_TONE[status] || 'gray';
  const text = label || String(status || '').replace(/_/g, ' ');
  return (
    <span className={`${TONES[t]} capitalize ${className}`}>
      {dot && <span className={`h-1.5 w-1.5 rounded-full ${DOT[t]}`} />}
      {text}
    </span>
  );
};

export default Badge;
