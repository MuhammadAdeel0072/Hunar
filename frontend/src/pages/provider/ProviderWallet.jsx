/**
 * Professional — Earnings & Wallet
 *
 * Wallet balance, earnings summary and transaction history.
 * API: GET /wallet, GET /wallet/transactions
 */
import React, { useState, useEffect } from 'react';
import { TrendingUp, Info } from 'lucide-react';
import toast from 'react-hot-toast';
import * as walletService from '../../services/wallet/wallet.service.js';
import useAuthStore from '../../store/auth/authStore.js';
import Spinner from '../../components/common/Spinner.jsx';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import WalletCard from '../../components/wallet/WalletCard.jsx';
import TransactionList from '../../components/wallet/TransactionList.jsx';
import { formatCurrency } from '../../utils/formatters.js';

export const ProviderWallet = () => {
  const updateUser = useAuthStore((s) => s.updateUser);
  const [walletBalance, setWalletBalance] = useState(0);
  const [transactions, setTransactions] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchWalletData = async () => {
      setLoading(true);
      try {
        const [walletRes, txRes] = await Promise.all([
          walletService.getWallet(),
          walletService.getTransactions({ page: 1, limit: 50 }),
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

  const earnings = transactions.filter((t) => t.type === 'credit');
  const earningsTotal = earnings.reduce((s, t) => s + t.amount, 0);

  return (
    <PageWrapper title="Earnings & wallet" subtitle="Payments for completed jobs are released from escrow into your wallet." width="narrow">
      <div className="grid gap-6 md:grid-cols-5">
        <div className="md:col-span-3">
          <WalletCard balance={walletBalance} label="Wallet balance">
            <p className="mt-3 flex items-start gap-1.5 text-xs text-gray-500">
              <Info className="mt-0.5 h-3.5 w-3.5 shrink-0" /> Withdrawals to a bank account are not yet available in-app.
            </p>
          </WalletCard>
        </div>
        <section className="card p-6 md:col-span-2">
          <div className="flex items-center gap-2 text-sm font-medium text-gray-500">
            <TrendingUp className="h-4 w-4 text-brand-600" /> Earnings received
          </div>
          <p className="mt-2 text-2xl font-semibold text-gray-900 tabular-nums">{formatCurrency(earningsTotal)}</p>
          <p className="mt-1 text-xs text-gray-500">{earnings.length} payout{earnings.length === 1 ? '' : 's'} in your last {transactions.length} transactions</p>
        </section>
      </div>

      <section className="card overflow-hidden">
        <div className="card-header"><h2 className="card-title">Transaction history</h2></div>
        <TransactionList transactions={transactions} />
      </section>
    </PageWrapper>
  );
};

export default ProviderWallet;
