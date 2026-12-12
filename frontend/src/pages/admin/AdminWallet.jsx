/**
 * Admin — Revenue (platform wallet)
 *
 * Platform fees and commissions credited to the admin wallet.
 * API: GET /wallet, GET /wallet/transactions
 */
import React, { useState, useEffect } from 'react';
import { Wallet, ArrowDownLeft, ArrowUpRight, Info } from 'lucide-react';
import toast from 'react-hot-toast';
import * as walletService from '../../services/wallet/wallet.service.js';
import useAuthStore from '../../store/auth/authStore.js';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import Spinner from '../../components/common/Spinner.jsx';
import { formatCurrency, formatDateTime } from '../../utils/formatters.js';

const TYPE_LABEL = {
  credit: 'Credit',
  debit: 'Debit',
  refund: 'Refund',
  commission: 'Platform commission',
  deposit_return: 'Deposit returned',
};
const POSITIVE = ['credit', 'refund', 'deposit_return', 'commission'];

export const AdminWallet = () => {
  const { updateUser } = useAuthStore();
  const [walletBalance, setWalletBalance] = useState(0);
  const [transactions, setTransactions] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchWalletData = async () => {
      setLoading(true);
      try {
        const [walletRes, txRes] = await Promise.all([
          walletService.getWallet(),
          walletService.getTransactions({ page: 1, limit: 100 }),
        ]);
        setWalletBalance(walletRes.data.data.walletBalance);
        updateUser({ walletBalance: walletRes.data.data.walletBalance });
        setTransactions(txRes.data.data);
      } catch (err) {
        console.error(err);
        toast.error('Failed to load wallet data.');
      } finally {
        setLoading(false);
      }
    };
    fetchWalletData();
  }, [updateUser]);

  if (loading) {
    return <div className="flex min-h-[60vh] items-center justify-center"><Spinner size="lg" /></div>;
  }

  const commissionTotal = transactions.filter((t) => t.type === 'commission').reduce((s, t) => s + t.amount, 0);

  return (
    <PageWrapper title="Revenue" subtitle="Platform fees and commissions collected from completed bookings.">
      <div className="grid gap-4 md:grid-cols-3">
        <div className="card p-6 md:col-span-2">
          <div className="flex items-center gap-2 text-sm font-medium text-gray-500">
            <Wallet className="h-4 w-4 text-brand-600" /> Platform wallet balance
          </div>
          <p className="mt-2 text-4xl font-semibold tracking-tight text-gray-900 tabular-nums">{formatCurrency(walletBalance)}</p>
          <p className="mt-3 flex items-start gap-1.5 text-xs text-gray-500">
            <Info className="mt-0.5 h-3.5 w-3.5 shrink-0" /> Payouts to a company bank account are not yet supported in-app.
          </p>
        </div>
        <div className="card p-6">
          <p className="text-sm font-medium text-gray-500">Commission (last {transactions.length} entries)</p>
          <p className="mt-2 text-2xl font-semibold text-gray-900 tabular-nums">{formatCurrency(commissionTotal)}</p>
        </div>
      </div>

      <section className="card overflow-hidden">
        <div className="card-header"><h2 className="card-title">Ledger</h2></div>
        {transactions.length === 0 ? (
          <EmptyState icon={Wallet} title="No revenue yet" description="Commission is credited when bookings are completed." />
        ) : (
          <div className="table-container">
            <table className="data-table">
              <thead>
                <tr>
                  <th>Type</th>
                  <th className="hidden md:table-cell">Description</th>
                  <th className="hidden sm:table-cell">Date</th>
                  <th className="text-right">Amount</th>
                  <th className="hidden sm:table-cell text-right">Balance</th>
                </tr>
              </thead>
              <tbody>
                {transactions.map((tx) => {
                  const positive = POSITIVE.includes(tx.type);
                  const Icon = positive ? ArrowDownLeft : ArrowUpRight;
                  return (
                    <tr key={tx._id}>
                      <td>
                        <div className="flex items-center gap-2.5">
                          <span className={`flex h-7 w-7 items-center justify-center rounded-full ${positive ? 'bg-brand-50 text-brand-700' : 'bg-red-50 text-red-600'}`}>
                            <Icon className="h-3.5 w-3.5" />
                          </span>
                          <span className="whitespace-nowrap font-medium text-gray-900">{TYPE_LABEL[tx.type] || tx.type}</span>
                        </div>
                      </td>
                      <td className="hidden max-w-sm md:table-cell"><p className="truncate">{tx.description}</p></td>
                      <td className="hidden whitespace-nowrap text-gray-500 sm:table-cell">{formatDateTime(tx.createdAt)}</td>
                      <td className={`whitespace-nowrap text-right font-medium tabular-nums ${positive ? 'text-brand-700' : 'text-red-600'}`}>
                        {positive ? '+' : '−'}{formatCurrency(tx.amount)}
                      </td>
                      <td className="hidden whitespace-nowrap text-right text-gray-500 tabular-nums sm:table-cell">{formatCurrency(tx.balance)}</td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </PageWrapper>
  );
};

export default AdminWallet;
