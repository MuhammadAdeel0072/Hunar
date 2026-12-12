/**
 * Formatting Utility Functions
 *
 *  - formatCurrency(amount) — "Rs 1,000" (currency configured in config/app.js)
 *  - formatDate(date)       — "22 Jun 2026"
 *  - formatDateTime(date)   — "22 Jun 2026, 14:05"
 *  - formatTimeAgo(date)    — "2 hours ago"
 *  - formatDistance(km)     — "1.2 km away"
 */

import { CURRENCY, LOCALE } from '../config/app.js';

const numberFormatter = new Intl.NumberFormat('en-US', { maximumFractionDigits: 2 });

/**
 * formatCurrency
 * @param {number|string} amount
 * @param {{ sign?: boolean }} [options] — sign: prefix "+" for positive amounts
 */
export const formatCurrency = (amount, { sign = false } = {}) => {
  const value = Number(amount) || 0;
  const prefix = sign && value > 0 ? '+' : value < 0 ? '-' : '';
  return `${prefix}${CURRENCY.symbol} ${numberFormatter.format(Math.abs(value))}`;
};

/** Compact currency for chart axes: Rs 1.2k */
export const formatCurrencyCompact = (amount) => {
  const value = Number(amount) || 0;
  const compact = new Intl.NumberFormat('en-US', { notation: 'compact', maximumFractionDigits: 1 }).format(value);
  return `${CURRENCY.symbol} ${compact}`;
};

export const formatDate = (date) => {
  if (!date) return '—';
  return new Intl.DateTimeFormat(LOCALE, { day: 'numeric', month: 'short', year: 'numeric' }).format(new Date(date));
};

export const formatDateTime = (date) => {
  if (!date) return '—';
  return new Intl.DateTimeFormat(LOCALE, {
    day: 'numeric', month: 'short', year: 'numeric', hour: '2-digit', minute: '2-digit',
  }).format(new Date(date));
};

export const formatTimeAgo = (date) => {
  if (!date) return '';
  const seconds = Math.round((Date.now() - new Date(date).getTime()) / 1000);
  const rtf = new Intl.RelativeTimeFormat('en', { numeric: 'auto' });
  const units = [
    ['year', 31536000], ['month', 2592000], ['week', 604800],
    ['day', 86400], ['hour', 3600], ['minute', 60],
  ];
  for (const [unit, secs] of units) {
    if (Math.abs(seconds) >= secs) return rtf.format(-Math.round(seconds / secs), unit);
  }
  return 'just now';
};

export const formatDistance = (km) => {
  if (km < 1) return `${Math.round(km * 1000)}m away`;
  return `${km.toFixed(1)} km away`;
};

export const getInitials = (name = '') =>
  name.split(' ').filter(Boolean).map((n) => n[0]).join('').slice(0, 2).toUpperCase() || '?';

export default { formatCurrency, formatCurrencyCompact, formatDate, formatDateTime, formatTimeAgo, formatDistance, getInitials };
