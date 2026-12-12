/**
 * Admin — Disputes
 *
 * Mediate conflicts: read the booking chat log, record a resolution and
 * optionally refund the customer.
 * API: GET /admin/disputes, GET /admin/disputes/:id, GET /admin/disputes/chat/:bookingId,
 *      PATCH /admin/disputes/:id/resolve
 */

import React, { useCallback, useEffect, useRef, useState } from 'react';
import { Scale, CheckCircle, MessageSquare, AlertTriangle } from 'lucide-react';
import toast from 'react-hot-toast';
import * as adminService from '../../services/admin/admin.service.js';
import * as walletService from '../../services/wallet/wallet.service.js';
import useAuthStore from '../../store/auth/authStore.js';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import Segmented from '../../components/common/Segmented.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import Badge from '../../components/common/Badge.jsx';
import Modal from '../../components/common/Modal.jsx';
import Spinner from '../../components/common/Spinner.jsx';
import { CURRENCY } from '../../config/app.js';
import { formatCurrency, formatDate, formatDateTime } from '../../utils/formatters.js';

const STATUS_OPTIONS = [
  { value: 'open', label: 'Open' },
  { value: 'under_review', label: 'Under review' },
  { value: 'resolved', label: 'Resolved' },
  { value: 'closed', label: 'Closed' },
  { value: '', label: 'All' },
];

const AdminDisputes = () => {
  const { updateUser } = useAuthStore();
  const [disputes, setDisputes] = useState([]);
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState('open');
  const requestId = useRef(0);

  const [selected, setSelected] = useState(null);
  const [chatMessages, setChatMessages] = useState([]);
  const [chatLoading, setChatLoading] = useState(false);

  const [resolution, setResolution] = useState('');
  const [issueRefund, setIssueRefund] = useState(false);
  const [refundAmount, setRefundAmount] = useState('');
  const [actionLoading, setActionLoading] = useState(false);

  const fetchDisputes = useCallback(async () => {
    const id = ++requestId.current;
    setLoading(true);
    try {
      const params = { limit: 50 };
      if (statusFilter) params.status = statusFilter;
      const res = await adminService.getAllDisputes(params);
      if (id !== requestId.current) return;
      setDisputes(res.data.data);
    } catch {
      toast.error('Failed to load disputes');
    } finally {
      if (id === requestId.current) setLoading(false);
    }
  }, [statusFilter]);

  useEffect(() => { fetchDisputes(); }, [fetchDisputes]);

  const handleReviewClick = async (disputeId) => {
    try {
      const res = await adminService.getAdminDisputeById(disputeId);
      const dispute = res.data.data;
      setSelected(dispute);
      setResolution('');
      setIssueRefund(false);
      setRefundAmount(dispute.bookingId?.totalAmount || '');

      setChatLoading(true);
      const bookingIdForChat = dispute.bookingId?._id || dispute.bookingId;
      if (bookingIdForChat) {
        const chatRes = await adminService.getBookingChat(bookingIdForChat);
        setChatMessages(chatRes.data.data);
      } else {
        setChatMessages([]);
      }
    } catch {
      toast.error('Failed to fetch dispute details');
    } finally {
      setChatLoading(false);
    }
  };

  const handleResolve = async () => {
    if (!resolution.trim()) {
      toast.error('Resolution note is required');
      return;
    }

    const payload = { resolution, issueRefund };
    if (issueRefund) {
      const amt = Number(refundAmount);
      if (!amt || amt <= 0) return toast.error('Enter a valid refund amount');
      if (amt > selected.bookingId.totalAmount) {
        return toast.error('Refund cannot exceed total booking amount');
      }
      payload.refundAmount = amt;
    }

    setActionLoading(true);
    try {
      await adminService.resolveDispute(selected._id, payload);
      toast.success('Dispute resolved successfully');
      setSelected(null);
      fetchDisputes();

      try {
        const walletRes = await walletService.getWallet();
        updateUser({ walletBalance: walletRes.data.data.walletBalance });
      } catch (err) {
        console.error('Failed to sync wallet after dispute resolution', err);
      }
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to resolve dispute');
    } finally {
      setActionLoading(false);
    }
  };

  const isOpen = selected && (selected.status === 'open' || selected.status === 'under_review');

  return (
    <PageWrapper title="Disputes" subtitle="Mediate conflicts, review chat history and issue refunds.">
      <div className="card overflow-hidden">
        <div className="border-b border-gray-200 p-4">
          <Segmented value={statusFilter} onChange={setStatusFilter} options={STATUS_OPTIONS} />
        </div>

        {loading && disputes.length === 0 ? (
          <div className="flex h-64 items-center justify-center"><Spinner size="md" /></div>
        ) : disputes.length === 0 ? (
          <EmptyState icon={Scale} title="No disputes here" description={statusFilter === 'open' ? 'There are no open disputes right now.' : 'No disputes match this filter.'} />
        ) : (
          <div className={`table-container transition-opacity ${loading ? 'opacity-60' : ''}`}>
            <table className="data-table">
              <thead>
                <tr>
                  <th>Raised by</th>
                  <th className="hidden sm:table-cell">Against</th>
                  <th className="hidden lg:table-cell">Reason</th>
                  <th className="text-right">Booking total</th>
                  <th>Status</th>
                  <th className="text-right">Action</th>
                </tr>
              </thead>
              <tbody>
                {disputes.map((d) => {
                  const against = d.raisedByRole === 'customer' ? d.bookingId?.providerId : d.bookingId?.customerId;
                  const done = d.status === 'resolved' || d.status === 'closed';
                  return (
                    <tr key={d._id}>
                      <td>
                        <p className="font-medium text-gray-900">{d.raisedBy?.name || 'Unknown'}</p>
                        <p className="text-xs capitalize text-gray-500">{d.raisedByRole === 'provider' ? 'Professional' : d.raisedByRole} · {formatDate(d.createdAt)}</p>
                      </td>
                      <td className="hidden sm:table-cell">
                        <p className="font-medium text-gray-900">{against?.name || 'Unknown'}</p>
                        <p className="text-xs text-gray-500">{d.raisedByRole === 'customer' ? 'Professional' : 'Customer'}</p>
                      </td>
                      <td className="hidden max-w-xs lg:table-cell"><p className="truncate">{d.reason}</p></td>
                      <td className="whitespace-nowrap text-right font-medium text-gray-900 tabular-nums">{formatCurrency(d.bookingId?.totalAmount || 0)}</td>
                      <td><Badge status={d.status} /></td>
                      <td className="text-right">
                        <button onClick={() => handleReviewClick(d._id)} className={done ? 'btn-secondary btn-sm' : 'btn-primary btn-sm'}>
                          {done ? 'View' : 'Resolve'}
                        </button>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </div>

      <Modal
        isOpen={Boolean(selected)}
        onClose={() => setSelected(null)}
        size="xl"
        title={isOpen ? 'Resolve dispute' : 'Dispute details'}
        subtitle={selected ? `Raised by ${selected.raisedBy?.name || 'Unknown'} · ${formatDateTime(selected.createdAt)}` : ''}
        padded={false}
        footer={
          selected && (
            <>
              <button onClick={() => setSelected(null)} className="btn-ghost">Close</button>
              {isOpen && (
                <button onClick={handleResolve} disabled={actionLoading} className="btn-primary">
                  <Scale className="h-4 w-4" /> Resolve dispute
                </button>
              )}
            </>
          )
        }
      >
        {selected && (
          <div className="grid md:grid-cols-2 md:divide-x md:divide-gray-200">
            {/* Case + resolution */}
            <div className="space-y-5 p-5 sm:p-6">
              <div className="rounded-lg border border-amber-200 bg-amber-50 p-4">
                <p className="flex items-center gap-1.5 text-xs font-medium text-amber-800"><AlertTriangle className="h-3.5 w-3.5" /> Reason given</p>
                <p className="mt-1 text-sm text-amber-950">“{selected.reason}”</p>
              </div>

              <dl className="grid grid-cols-2 gap-4 rounded-lg bg-gray-50 p-4">
                <div><dt className="text-xs text-gray-500">Customer</dt><dd className="mt-0.5 truncate text-sm font-medium text-gray-900">{selected.bookingId?.customerId?.name}</dd></div>
                <div><dt className="text-xs text-gray-500">Professional</dt><dd className="mt-0.5 truncate text-sm font-medium text-gray-900">{selected.bookingId?.providerId?.name}</dd></div>
                <div><dt className="text-xs text-gray-500">Total charged</dt><dd className="mt-0.5 text-sm font-medium text-gray-900 tabular-nums">{formatCurrency(selected.bookingId?.totalAmount)}</dd></div>
                <div><dt className="text-xs text-gray-500">Escrow</dt><dd className="mt-0.5"><Badge status={selected.bookingId?.escrowStatus} /></dd></div>
              </dl>

              {isOpen ? (
                <div className="space-y-4">
                  <div>
                    <label htmlFor="resolution" className="label">Resolution note</label>
                    <textarea
                      id="resolution"
                      rows={3}
                      value={resolution}
                      onChange={(e) => setResolution(e.target.value)}
                      placeholder="Explain the decision. Both parties will see this."
                      className="input"
                    />
                  </div>
                  <div className="rounded-lg border border-gray-200 p-4">
                    <label className="flex cursor-pointer items-center gap-2.5">
                      <input
                        type="checkbox"
                        checked={issueRefund}
                        onChange={(e) => setIssueRefund(e.target.checked)}
                        className="h-4 w-4 rounded border-gray-300 text-brand-600 focus:ring-brand-500"
                      />
                      <span className="text-sm font-medium text-gray-900">Issue a refund to the customer</span>
                    </label>
                    {issueRefund && (
                      <div className="mt-3">
                        <label htmlFor="refund" className="label">Refund amount ({CURRENCY.symbol})</label>
                        <input
                          id="refund"
                          type="number"
                          min="1"
                          max={selected.bookingId?.totalAmount}
                          value={refundAmount}
                          onChange={(e) => setRefundAmount(e.target.value)}
                          className="input"
                        />
                        <p className="field-hint">Maximum refundable: {formatCurrency(selected.bookingId?.totalAmount)}</p>
                      </div>
                    )}
                  </div>
                </div>
              ) : (
                <div className="rounded-lg border border-brand-200 bg-brand-50 p-4">
                  <p className="flex items-center gap-1.5 text-xs font-medium text-brand-700"><CheckCircle className="h-3.5 w-3.5" /> Resolution</p>
                  <p className="mt-1 text-sm text-brand-950">{selected.resolution}</p>
                  {selected.refundIssued && (
                    <p className="mt-3 border-t border-brand-200 pt-2 text-sm font-medium text-brand-800">
                      Refunded: {formatCurrency(selected.refundAmount)}
                    </p>
                  )}
                </div>
              )}
            </div>

            {/* Chat log */}
            <div className="flex min-h-[18rem] flex-col border-t border-gray-200 bg-gray-50 md:border-t-0">
              <div className="flex items-center gap-2 border-b border-gray-200 bg-white px-5 py-3">
                <MessageSquare className="h-4 w-4 text-gray-400" />
                <h3 className="text-sm font-semibold text-gray-900">Booking chat log</h3>
                <span className="ml-auto text-xs text-gray-500">Read-only</span>
              </div>
              <div className="max-h-[50vh] flex-1 space-y-2.5 overflow-y-auto p-4 scrollbar-thin">
                {chatLoading ? (
                  <div className="flex justify-center py-8"><Spinner size="sm" /></div>
                ) : chatMessages.length === 0 ? (
                  <p className="py-8 text-center text-sm text-gray-500">No messages in this booking.</p>
                ) : (
                  chatMessages.map((msg) => (
                    <div key={msg._id} className="rounded-lg border border-gray-200 bg-white p-3">
                      <div className="mb-1 flex items-start justify-between gap-2">
                        <span className="text-xs font-medium text-gray-900">
                          {msg.senderId?.name} <span className="font-normal capitalize text-gray-500">· {msg.senderId?.role === 'provider' ? 'professional' : msg.senderId?.role}</span>
                        </span>
                        <span className="shrink-0 text-[11px] text-gray-400">{formatDateTime(msg.createdAt)}</span>
                      </div>
                      <p className="text-sm text-gray-700">{msg.text}</p>
                    </div>
                  ))
                )}
              </div>
            </div>
          </div>
        )}
      </Modal>
    </PageWrapper>
  );
};

export default AdminDisputes;
