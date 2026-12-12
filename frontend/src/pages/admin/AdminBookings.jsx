/**
 * Admin — Bookings
 *
 * Monitor all bookings, escrow state and the transaction ledger per booking.
 * Supports deep link ?open=<bookingId>.
 * API: GET /admin/bookings, GET /admin/bookings/:id
 */

import React, { useCallback, useEffect, useRef, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { CalendarCheck, ShieldCheck } from 'lucide-react';
import toast from 'react-hot-toast';
import * as adminService from '../../services/admin/admin.service.js';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import Segmented from '../../components/common/Segmented.jsx';
import Pagination from '../../components/common/Pagination.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import Badge from '../../components/common/Badge.jsx';
import Modal from '../../components/common/Modal.jsx';
import Spinner from '../../components/common/Spinner.jsx';
import { formatCurrency, formatDate, formatDateTime } from '../../utils/formatters.js';
import { formatPhone } from '../../utils/phone.js';

const LIMIT = 15;
const STATUS_OPTIONS = [
  { value: '', label: 'All' },
  { value: 'active', label: 'Active' },
  { value: 'completed', label: 'Completed' },
  { value: 'cancelled', label: 'Cancelled' },
];

const PartyCard = ({ label, person }) => (
  <div className="rounded-lg border border-gray-200 p-4">
    <p className="text-xs font-medium text-gray-500">{label}</p>
    <p className="mt-1 font-medium text-gray-900">{person?.name || '—'}</p>
    <p className="truncate text-sm text-gray-600">{person?.email}</p>
    {person?.phone && <p className="text-sm text-gray-600 tabular-nums">{formatPhone(person.phone)}</p>}
  </div>
);

const Row = ({ label, value, strong }) => (
  <div className="flex items-center justify-between gap-4 py-1.5 text-sm">
    <span className={strong ? 'font-medium text-gray-900' : 'text-gray-600'}>{label}</span>
    <span className={`tabular-nums ${strong ? 'text-base font-semibold text-gray-900' : 'font-medium text-gray-900'}`}>{value}</span>
  </div>
);

const AdminBookings = () => {
  const [searchParams, setSearchParams] = useSearchParams();
  const [bookings, setBookings] = useState([]);
  const [pagination, setPagination] = useState({ page: 1, pages: 1, total: 0 });
  const [loading, setLoading] = useState(true);
  const [statusFilter, setStatusFilter] = useState('');
  const [page, setPage] = useState(1);
  const requestId = useRef(0);

  const [selected, setSelected] = useState(null);
  const [detailsLoading, setDetailsLoading] = useState(false);
  const [detailsOpen, setDetailsOpen] = useState(false);

  const fetchBookings = useCallback(async () => {
    const id = ++requestId.current;
    setLoading(true);
    try {
      const params = { page, limit: LIMIT };
      if (statusFilter) params.status = statusFilter;
      const res = await adminService.getAllBookings(params);
      if (id !== requestId.current) return;
      setBookings(res.data.data);
      setPagination(res.data.pagination || { page: 1, pages: 1, total: res.data.data.length });
    } catch {
      toast.error('Failed to load bookings');
    } finally {
      if (id === requestId.current) setLoading(false);
    }
  }, [page, statusFilter]);

  useEffect(() => { fetchBookings(); }, [fetchBookings]);
  useEffect(() => { setPage(1); }, [statusFilter]);

  const openDetails = useCallback(async (id) => {
    setDetailsOpen(true);
    setDetailsLoading(true);
    setSelected(null);
    try {
      const res = await adminService.getBookingById(id);
      setSelected(res.data.data); // { booking, transactions }
    } catch {
      toast.error('Failed to fetch booking details');
      setDetailsOpen(false);
    } finally {
      setDetailsLoading(false);
    }
  }, []);

  useEffect(() => {
    const openId = searchParams.get('open');
    if (openId) {
      openDetails(openId);
      setSearchParams({}, { replace: true });
    }
  }, [searchParams, setSearchParams, openDetails]);

  const b = selected?.booking;

  return (
    <PageWrapper title="Bookings" subtitle="Monitor platform bookings, escrow status and payment ledgers.">
      <div className="card overflow-hidden">
        <div className="border-b border-gray-200 p-4">
          <Segmented value={statusFilter} onChange={setStatusFilter} options={STATUS_OPTIONS} />
        </div>

        {loading && bookings.length === 0 ? (
          <div className="flex h-64 items-center justify-center"><Spinner size="md" /></div>
        ) : bookings.length === 0 ? (
          <EmptyState icon={CalendarCheck} title="No bookings found" description="Bookings appear here once a customer accepts a bid." />
        ) : (
          <div className={`table-container transition-opacity ${loading ? 'opacity-60' : ''}`}>
            <table className="data-table">
              <thead>
                <tr>
                  <th>Service</th>
                  <th className="hidden sm:table-cell">Customer</th>
                  <th className="hidden md:table-cell">Professional</th>
                  <th className="hidden lg:table-cell">Date</th>
                  <th className="text-right">Total</th>
                  <th>Status</th>
                  <th className="hidden xl:table-cell">Escrow</th>
                </tr>
              </thead>
              <tbody>
                {bookings.map((bk) => (
                  <tr key={bk._id} className="cursor-pointer" onClick={() => openDetails(bk._id)}>
                    <td className="max-w-[16rem]">
                      <p className="font-medium capitalize text-gray-900">{bk.jobId?.service || '—'}</p>
                      <p className="truncate text-xs text-gray-500">{bk.jobId?.description || ''}</p>
                    </td>
                    <td className="hidden whitespace-nowrap sm:table-cell">{bk.customerId?.name || '—'}</td>
                    <td className="hidden whitespace-nowrap md:table-cell">{bk.providerId?.name || '—'}</td>
                    <td className="hidden whitespace-nowrap lg:table-cell">{formatDate(bk.createdAt)}</td>
                    <td className="whitespace-nowrap text-right font-medium text-gray-900 tabular-nums">{formatCurrency(bk.totalAmount)}</td>
                    <td><Badge status={bk.status} /></td>
                    <td className="hidden xl:table-cell"><Badge status={bk.escrowStatus} /></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
        <Pagination page={pagination.page} pages={pagination.pages} total={pagination.total} limit={LIMIT} onChange={setPage} />
      </div>

      <Modal
        isOpen={detailsOpen}
        onClose={() => setDetailsOpen(false)}
        size="xl"
        title="Booking details"
        subtitle={b ? `#${b._id}` : ''}
      >
        {detailsLoading || !b ? (
          <div className="flex justify-center py-12"><Spinner size="lg" /></div>
        ) : (
          <div className="space-y-6">
            <div className="flex flex-wrap items-center gap-2">
              <span className="font-semibold capitalize text-gray-900">{b.jobId?.service}</span>
              <Badge status={b.status} />
              <span className="text-sm text-gray-500">· Booked {formatDateTime(b.createdAt)}</span>
            </div>

            <div className="grid gap-6 md:grid-cols-2">
              <div className="space-y-3">
                <PartyCard label="Customer" person={b.customerId} />
                <PartyCard label="Professional" person={b.providerId} />
              </div>
              <div className="rounded-lg border border-gray-200 p-4">
                <p className="mb-2 text-sm font-semibold text-gray-900">Payment breakdown</p>
                <div className="divide-y divide-gray-100">
                  <Row label="Professional's quote" value={formatCurrency(b.basePrice)} />
                  <Row label="Platform fee" value={formatCurrency(b.platformFee)} />
                  <Row label="Security deposit" value={formatCurrency(b.securityDeposit)} />
                  <Row label="Total charged" value={formatCurrency(b.totalAmount)} strong />
                </div>
                <div className="mt-3 flex items-center justify-between rounded-md bg-gray-50 px-3 py-2 text-sm">
                  <span className="flex items-center gap-1.5 text-gray-600"><ShieldCheck className="h-4 w-4 text-gray-400" /> Escrow</span>
                  <Badge status={b.escrowStatus} />
                </div>
              </div>
            </div>

            <div>
              <p className="mb-2 text-sm font-semibold text-gray-900">Transaction ledger</p>
              {selected.transactions.length === 0 ? (
                <p className="rounded-lg border border-dashed border-gray-200 p-4 text-center text-sm text-gray-500">No transactions recorded for this booking.</p>
              ) : (
                <div className="table-container rounded-lg border border-gray-200">
                  <table className="data-table">
                    <thead>
                      <tr>
                        <th>Date</th>
                        <th>Type</th>
                        <th className="text-right">Amount</th>
                        <th className="hidden md:table-cell">Description</th>
                      </tr>
                    </thead>
                    <tbody>
                      {selected.transactions.map((t) => {
                        const positive = t.type === 'credit';
                        return (
                          <tr key={t._id}>
                            <td className="whitespace-nowrap text-gray-500">{formatDateTime(t.createdAt)}</td>
                            <td><Badge tone={positive ? 'green' : 'red'} label={t.type.replace('_', ' ')} /></td>
                            <td className={`whitespace-nowrap text-right font-medium tabular-nums ${positive ? 'text-brand-700' : 'text-red-600'}`}>
                              {positive ? '+' : '−'}{formatCurrency(t.amount)}
                            </td>
                            <td className="hidden text-gray-700 md:table-cell">{t.description}</td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          </div>
        )}
      </Modal>
    </PageWrapper>
  );
};

export default AdminBookings;
