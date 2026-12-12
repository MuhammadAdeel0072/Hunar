/**
 * KPI / statistic card.
 * Props: label, value, icon, hint, to (optional link), tone ('brand'|'amber'|'red'|'blue'|'gray')
 */
import React from 'react';
import { Link } from 'react-router-dom';
import { ArrowUpRight } from 'lucide-react';

const TONES = {
  brand: 'bg-brand-50 text-brand-700',
  amber: 'bg-amber-50 text-amber-700',
  red: 'bg-red-50 text-red-600',
  blue: 'bg-sky-50 text-sky-700',
  violet: 'bg-violet-50 text-violet-700',
  gray: 'bg-gray-100 text-gray-600',
};

const StatCard = ({ label, value, icon: Icon, hint, to, tone = 'brand' }) => {
  const body = (
    <>
      <div className="flex items-start justify-between gap-3">
        <p className="text-sm font-medium text-gray-500">{label}</p>
        {Icon && (
          <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-lg ${TONES[tone] || TONES.brand}`}>
            <Icon className="h-[18px] w-[18px]" />
          </span>
        )}
      </div>
      <p className="mt-1 text-2xl font-semibold tracking-tight text-gray-900 tabular-nums">{value}</p>
      {(hint || to) && (
        <div className="mt-2 flex items-center justify-between gap-2 text-xs text-gray-500">
          <span className="truncate">{hint}</span>
          {to && <ArrowUpRight className="h-4 w-4 shrink-0 text-gray-400 transition group-hover:text-brand-600" />}
        </div>
      )}
    </>
  );

  if (to) {
    return (
      <Link to={to} className="group card p-5 block transition hover:border-gray-300 hover:shadow-card-hover">
        {body}
      </Link>
    );
  }
  return <div className="card p-5">{body}</div>;
};

export default StatCard;
