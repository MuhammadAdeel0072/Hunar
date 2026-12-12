/**
 * Wallet balance card. Props: balance, label, footer (node)
 */
import React from 'react';
import { Wallet } from 'lucide-react';
import { formatCurrency } from '../../utils/formatters.js';

const WalletCard = ({ balance = 0, label = 'Available balance', note, children }) => (
  <section className="card relative overflow-hidden">
    <div className="absolute inset-y-0 left-0 w-1 bg-brand-600" aria-hidden="true" />
    <div className="p-6">
      <div className="flex items-center gap-2 text-sm font-medium text-gray-500">
        <Wallet className="h-4 w-4 text-brand-600" /> {label}
      </div>
      <p className="mt-2 text-4xl font-semibold tracking-tight text-gray-900 tabular-nums">{formatCurrency(balance)}</p>
      {note && <p className="mt-2 text-sm text-gray-500">{note}</p>}
      {children}
    </div>
  </section>
);

export default WalletCard;
