/**
 * Admin chart primitives (Recharts).
 *
 * Single-series charts: one brand hue (#249678, validated for contrast/chroma),
 * recessive grid, hover tooltip, rounded bar ends anchored to the baseline.
 */
import React from 'react';
import {
  AreaChart, Area, BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer,
} from 'recharts';
import { formatCurrency, formatCurrencyCompact } from '../../utils/formatters.js';

export const CHART_COLOR = '#249678';
const AXIS = { fontSize: 12, fill: '#667085' };
const GRID = '#eaedf1';

/** Fill a list of { _id|date: 'YYYY-MM-DD', ...values } into a continuous last-N-days series. */
export const fillDailySeries = (rows = [], days = 30, keyField = 'date', fields = []) => {
  const map = new Map(rows.map((r) => [r[keyField] ?? r._id, r]));
  const out = [];
  const today = new Date();
  for (let i = days - 1; i >= 0; i -= 1) {
    const d = new Date(today);
    d.setDate(today.getDate() - i);
    const key = d.toISOString().split('T')[0];
    const row = map.get(key) || {};
    const entry = { date: key, label: d.toLocaleDateString('en-GB', { day: 'numeric', month: 'short' }) };
    fields.forEach((f) => { entry[f] = row[f] || 0; });
    out.push(entry);
  }
  return out;
};

const ChartTooltip = ({ active, payload, render }) => {
  if (!active || !payload?.length) return null;
  const p = payload[0].payload;
  return (
    <div className="rounded-lg border border-gray-200 bg-white px-3 py-2 text-xs shadow-lg">
      <p className="font-medium text-gray-900">{p.label}</p>
      <div className="mt-1 space-y-0.5 text-gray-600">{render(p)}</div>
    </div>
  );
};

export const ActivityBarChart = ({ data, dataKey = 'bookings', name = 'Bookings', height = 260 }) => (
  <div style={{ height }} className="w-full">
    <ResponsiveContainer width="100%" height="100%">
      <BarChart data={data} margin={{ top: 8, right: 8, left: -16, bottom: 0 }} barCategoryGap={2}>
        <CartesianGrid vertical={false} stroke={GRID} />
        <XAxis dataKey="label" axisLine={false} tickLine={false} tick={AXIS} interval="preserveStartEnd" minTickGap={24} dy={6} />
        <YAxis axisLine={false} tickLine={false} tick={AXIS} allowDecimals={false} width={44} />
        <Tooltip
          cursor={{ fill: '#f1f3f6' }}
          content={<ChartTooltip render={(p) => <p><span className="font-semibold text-gray-900 tabular-nums">{p[dataKey]}</span> {name.toLowerCase()}</p>} />}
        />
        <Bar dataKey={dataKey} name={name} fill={CHART_COLOR} radius={[4, 4, 0, 0]} maxBarSize={18} />
      </BarChart>
    </ResponsiveContainer>
  </div>
);

export const RevenueAreaChart = ({ data, height = 260 }) => (
  <div style={{ height }} className="w-full">
    <ResponsiveContainer width="100%" height="100%">
      <AreaChart data={data} margin={{ top: 8, right: 8, left: -4, bottom: 0 }}>
        <defs>
          <linearGradient id="hunarRevenueFill" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor={CHART_COLOR} stopOpacity={0.18} />
            <stop offset="100%" stopColor={CHART_COLOR} stopOpacity={0} />
          </linearGradient>
        </defs>
        <CartesianGrid vertical={false} stroke={GRID} />
        <XAxis dataKey="label" axisLine={false} tickLine={false} tick={AXIS} interval="preserveStartEnd" minTickGap={24} dy={6} />
        <YAxis axisLine={false} tickLine={false} tick={AXIS} width={64} tickFormatter={formatCurrencyCompact} />
        <Tooltip
          cursor={{ stroke: '#98a2b3', strokeDasharray: '3 3' }}
          content={
            <ChartTooltip
              render={(p) => (
                <>
                  <p>Platform revenue: <span className="font-semibold text-gray-900 tabular-nums">{formatCurrency(p.revenue)}</span></p>
                  <p>Booking volume: <span className="tabular-nums">{formatCurrency(p.totalBookingValue)}</span></p>
                </>
              )}
            />
          }
        />
        <Area type="monotone" dataKey="revenue" name="Revenue" stroke={CHART_COLOR} strokeWidth={2} fill="url(#hunarRevenueFill)" activeDot={{ r: 4, strokeWidth: 2, stroke: '#fff' }} />
      </AreaChart>
    </ResponsiveContainer>
  </div>
);
