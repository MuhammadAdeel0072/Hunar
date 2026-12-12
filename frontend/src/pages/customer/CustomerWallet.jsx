import React, { useState, useEffect } from 'react';
import * as walletService from '../../services/wallet/wallet.service.js';
import useWalletStore from '../../store/wallet/walletStore.js';
import useAuthStore from '../../store/auth/authStore.js';
import Spinner from '../../components/common/Spinner.jsx';
import toast from 'react-hot-toast';
import { Loader2, ShieldCheck } from 'lucide-react';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import WalletCard from '../../components/wallet/WalletCard.jsx';
import TransactionList from '../../components/wallet/TransactionList.jsx';
import { APP_NAME, CURRENCY } from '../../config/app.js';
import { formatCurrency } from '../../utils/formatters.js';

// Pre-load Razorpay script on mount so checkout opens instantly
const loadRazorpayScript = () =>
  new Promise((resolve) => {
    if (document.getElementById('razorpay-script')) return resolve(true);
    const script = document.createElement('script');
    script.id = 'razorpay-script';
    script.src = 'https://checkout.razorpay.com/v1/checkout.js';
    script.onload = () => resolve(true);
    script.onerror = () => resolve(false);
    document.body.appendChild(script);
  });

export const CustomerWallet = () => {
  const { walletBalance, transactions, setBalance, setTransactions } =
    useWalletStore();
  const updateUser = useAuthStore((state) => state.updateUser);
  const [topUpAmount, setTopUpAmount] = useState('');
  const [loadingWallet, setLoadingWallet] = useState(true);
  const [topping, setTopping] = useState(false);

  useEffect(() => {
    fetchWalletData();
    loadRazorpayScript(); // pre-warm in background
  }, []);

  const fetchWalletData = async () => {
    setLoadingWallet(true);
    try {
      const [walletRes, txRes] = await Promise.all([
        walletService.getWallet(),
        walletService.getTransactions({ page: 1, limit: 20 }),
      ]);
      setBalance(walletRes.data.data.walletBalance);
      updateUser({ walletBalance: walletRes.data.data.walletBalance });
      setTransactions(txRes.data.data, txRes.data.pagination);
    } catch (err) {
      console.error(err);
      toast.error('Failed to load wallet data.');
    } finally {
      setLoadingWallet(false);
    }
  };

  const openRazorpayCheckout = ({ orderId, keyId, amount }) => {
    return new Promise((resolve, reject) => {
      const rzp = new window.Razorpay({
        // Use server-provided keyId; fall back to frontend env
        key: keyId || import.meta.env.VITE_RAZORPAY_KEY_ID,
        amount: amount * 100,
        currency: 'INR',
        name: APP_NAME,
        description: `Add ${formatCurrency(amount)} to your wallet`,
        order_id: orderId,
        prefill: {},
        theme: { color: '#16a34a' },
        handler: (response) => resolve(response),
        modal: {
          ondismiss: () => reject(new Error('DISMISSED')),
        },
      });
      rzp.open();
    });
  };

  const handleTopUp = async (e) => {
    e.preventDefault();
    const amount = Number(topUpAmount);
    if (!amount || amount < 100) {
      toast.error(`Minimum top-up amount is ${formatCurrency(100)}`);
      return;
    }

    setTopping(true);
    try {
      const orderRes = await walletService.createOrder(amount);
      const { orderId, isMock, keyId } = orderRes.data.data;

      if (isMock) {
        // Mock Mode (no Razorpay keys set)
        const verifyRes = await walletService.verifyPayment({
          orderId,
          paymentId: `mock_pay_${Date.now()}`,
        });
        const { walletBalance: newBalance, amountAdded } = verifyRes.data.data;
        setBalance(newBalance);
        updateUser({ walletBalance: newBalance });
        toast.success(`${formatCurrency(amountAdded)} added to your wallet! (Dev Mock)`);
        setTopUpAmount('');
        fetchWalletData();
        return;
      }

      // Live Razorpay checkout
      const scriptLoaded = await loadRazorpayScript();
      if (!scriptLoaded) {
        toast.error('Failed to load Razorpay. Check your internet connection.');
        return;
      }

      let razorpayResponse;
      try {
        razorpayResponse = await openRazorpayCheckout({ orderId, keyId, amount });
      } catch (dismissErr) {
        // User closed the modal — silently reset state
        toast('Payment cancelled.', { icon: 'ℹ️' });
        return;
      }

      // Verify payment with backend
      const verifyRes = await walletService.verifyPayment({
        orderId,
        paymentId: razorpayResponse.razorpay_payment_id,
        signature: razorpayResponse.razorpay_signature,
      });
      const { walletBalance: newBalance, amountAdded } = verifyRes.data.data;
      setBalance(newBalance);
      updateUser({ walletBalance: newBalance });
      toast.success(`${formatCurrency(amountAdded)} added to your wallet! 🎉`);
      setTopUpAmount('');
      fetchWalletData();
    } catch (err) {
      console.error(err);
      toast.error(err.response?.data?.message || 'Payment failed. Please try again.');
    } finally {
      setTopping(false);
    }
  };

  if (loadingWallet) {
    return (
      <div className="flex h-64 items-center justify-center">
        <Spinner size="lg" />
      </div>
    );
  }

  return (
    <PageWrapper title="Wallet" subtitle="Add money to book services instantly. Payments are held in escrow until jobs are complete." width="narrow">
      <div className="grid gap-6 md:grid-cols-5">
        <div className="md:col-span-2">
          <WalletCard balance={walletBalance} label={`${APP_NAME} wallet balance`} note="Used to pay for bookings and receive refunds." />
        </div>

        <section className="card md:col-span-3">
          <div className="card-header"><h2 className="card-title">Add money</h2></div>
          <div className="card-body">
            <form onSubmit={handleTopUp} className="flex flex-col gap-3 sm:flex-row">
              <div className="relative flex-1">
                <span className="pointer-events-none absolute inset-y-0 left-0 flex items-center pl-3.5 text-sm text-gray-500">{CURRENCY.symbol}</span>
                <input
                  type="number"
                  value={topUpAmount}
                  onChange={(e) => setTopUpAmount(e.target.value)}
                  placeholder="Amount"
                  min="100"
                  aria-label="Top-up amount"
                  className="input pl-11 tabular-nums"
                />
              </div>
              <button type="submit" disabled={topping} className="btn-primary">
                {topping ? <><Loader2 className="h-4 w-4 animate-spin" /> Processing…</> : 'Add money'}
              </button>
            </form>
            <div className="mt-3 flex flex-wrap items-center gap-2">
              {[500, 1000, 2000, 5000].map((preset) => (
                <button
                  key={preset}
                  type="button"
                  onClick={() => setTopUpAmount(String(preset))}
                  className={`rounded-md border px-2.5 py-1 text-xs font-medium transition ${
                    String(preset) === topUpAmount ? 'border-brand-300 bg-brand-50 text-brand-700' : 'border-gray-200 text-gray-600 hover:border-gray-300 hover:bg-gray-50'
                  }`}
                >
                  {formatCurrency(preset)}
                </button>
              ))}
            </div>
            <p className="mt-4 flex items-center gap-1.5 text-xs text-gray-500">
              <ShieldCheck className="h-3.5 w-3.5 text-brand-600" /> Minimum top-up {formatCurrency(100)}. Payments are processed securely.
            </p>
          </div>
        </section>
      </div>

      <section className="card overflow-hidden">
        <div className="card-header"><h2 className="card-title">Transaction history</h2></div>
        <TransactionList transactions={transactions} />
      </section>
    </PageWrapper>
  );
};

export default CustomerWallet;
