/**
 * Wallet transaction history list (shared by customer & professional wallets).
 * Props: transactions, positiveTypes (types shown as incoming)
 */
import React from 'react';
import { ArrowDownLeft, ArrowUpRight, Wallet } from 'lucide-react';
import EmptyState from '../common/EmptyState.jsx';
import { formatCurrency, formatDateTime } from '../../utils/formatters.js';

const LABELS = {
  credit: 'Credit',
  debit: 'Payment',
  refund: 'Refund',
  commission: 'Commission',
  deposit_return: 'Deposit returned',
};

const TransactionList = ({ transactions = [], positiveTypes = ['credit', 'refund', 'deposit_return'] }) => {
  if (transactions.length === 0) {
    return <EmptyState icon={Wallet} title="No transactions yet" description="Top-ups, payments and refunds will appear here." />;
  }

  return (
    <ul className="divide-y divide-gray-100">
      {transactions.map((tx) => {
        const positive = positiveTypes.includes(tx.type);
        const Icon = positive ? ArrowDownLeft : ArrowUpRight;
        return (
          <li key={tx._id} className="flex items-center gap-3 px-5 py-3.5 sm:px-6">
            <span className={`flex h-9 w-9 shrink-0 items-center justify-center rounded-full ${positive ? 'bg-brand-50 text-brand-700' : 'bg-gray-100 text-gray-600'}`}>
              <Icon className="h-4 w-4" />
            </span>
            <div className="min-w-0 flex-1">
              <p className="text-sm font-medium text-gray-900">{LABELS[tx.type] || tx.type}</p>
              <p className="truncate text-xs text-gray-500">{tx.description}</p>
            </div>
            <div className="shrink-0 text-right">
              <p className={`text-sm font-semibold tabular-nums ${positive ? 'text-brand-700' : 'text-gray-900'}`}>
                {positive ? '+' : '−'}{formatCurrency(tx.amount)}
              </p>
              <p className="text-xs text-gray-500">{tx.createdAt ? formatDateTime(tx.createdAt) : `Bal ${formatCurrency(tx.balance)}`}</p>
            </div>
          </li>
        );
      })}
    </ul>
  );
};

export default TransactionList;
