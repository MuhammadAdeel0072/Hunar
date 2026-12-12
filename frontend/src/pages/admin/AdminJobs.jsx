/**
 * Admin — Jobs & Services Management
 *
 * Browse every job posted on the platform, filter by status / service, search,
 * and expire open jobs (e.g. spam or policy violations).
 * API: GET /admin/jobs, PATCH /jobs/:id/expire
 */

import React, { useCallback, useEffect, useRef, useState } from 'react';
import { Briefcase, MapPin, TimerOff, Image as ImageIcon, Users } from 'lucide-react';
import toast from 'react-hot-toast';
import * as adminService from '../../services/admin/admin.service.js';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import SearchInput from '../../components/common/SearchInput.jsx';
import Segmented from '../../components/common/Segmented.jsx';
import Pagination from '../../components/common/Pagination.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import Badge from '../../components/common/Badge.jsx';
import Modal from '../../components/common/Modal.jsx';
import Spinner from '../../components/common/Spinner.jsx';
import useDebounce from '../../hooks/useDebounce.js';
import { formatCurrency, formatDateTime, formatTimeAgo } from '../../utils/formatters.js';

const LIMIT = 15;
const STATUS_OPTIONS = [
  { value: '', label: 'All' },
  { value: 'open', label: 'Open' },
  { value: 'accepted', label: 'Booked' },
  { value: 'expired', label: 'Expired' },
  { value: 'cancelled', label: 'Cancelled' },
];

const STATUS_LABEL = { accepted: 'Booked' };

const AdminJobs = () => {
  const [jobs, setJobs] = useState([]);
  const [pagination, setPagination] = useState({ page: 1, pages: 1, total: 0 });
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState('');
  const [page, setPage] = useState(1);
  const [selected, setSelected] = useState(null);
  const [expiring, setExpiring] = useState(false);
  const debouncedSearch = useDebounce(search, 400);
  const requestId = useRef(0);

  const fetchJobs = useCallback(async () => {
    const id = ++requestId.current;
    setLoading(true);
    try {
      const params = { page, limit: LIMIT };
      if (status) params.status = status;
      if (debouncedSearch) params.search = debouncedSearch;
      const res = await adminService.getAllJobs(params);
      if (id !== requestId.current) return;
      setJobs(res.data.data);
      setPagination(res.data.pagination || { page: 1, pages: 1, total: res.data.data.length });
    } catch {
      toast.error('Failed to load jobs');
    } finally {
      if (id === requestId.current) setLoading(false);
    }
  }, [page, status, debouncedSearch]);

  useEffect(() => { fetchJobs(); }, [fetchJobs]);
  useEffect(() => { setPage(1); }, [status, debouncedSearch]);

  const handleExpire = async (job) => {
    if (!window.confirm('Close this job to new bids? Professionals will no longer see it in their feed.')) return;
    setExpiring(true);
    try {
      await adminService.expireJob(job._id);
      toast.success('Job closed');
      setSelected(null);
      fetchJobs();
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to close job');
    } finally {
      setExpiring(false);
    }
  };

  return (
    <PageWrapper title="Jobs & Services" subtitle="Monitor every service request posted on the platform.">
      <div className="card overflow-hidden">
        <div className="flex flex-col gap-3 border-b border-gray-200 p-4 lg:flex-row lg:items-center lg:justify-between">
          <Segmented value={status} onChange={setStatus} options={STATUS_OPTIONS} />
          <SearchInput value={search} onChange={setSearch} placeholder="Search service, description or city…" className="w-full lg:w-80" />
        </div>

        {loading && jobs.length === 0 ? (
          <div className="flex h-64 items-center justify-center"><Spinner size="md" /></div>
        ) : jobs.length === 0 ? (
          <EmptyState icon={Briefcase} title="No jobs found" description="Jobs posted by customers will appear here." />
        ) : (
          <div className={`table-container transition-opacity ${loading ? 'opacity-60' : ''}`}>
            <table className="data-table">
              <thead>
                <tr>
                  <th>Job</th>
                  <th className="hidden md:table-cell">Customer</th>
                  <th className="hidden lg:table-cell">Location</th>
                  <th className="text-right">Budget</th>
                  <th className="hidden sm:table-cell text-right">Bids</th>
                  <th>Status</th>
                  <th className="hidden xl:table-cell">Posted</th>
                </tr>
              </thead>
              <tbody>
                {jobs.map((j) => (
                  <tr key={j._id} className="cursor-pointer" onClick={() => setSelected(j)}>
                    <td className="max-w-[18rem]">
                      <p className="font-medium capitalize text-gray-900">{j.service}</p>
                      <p className="truncate text-xs text-gray-500">{j.description}</p>
                    </td>
                    <td className="hidden whitespace-nowrap md:table-cell">{j.customerId?.name || '—'}</td>
                    <td className="hidden whitespace-nowrap lg:table-cell">{j.address?.city || '—'}</td>
                    <td className="whitespace-nowrap text-right font-medium text-gray-900 tabular-nums">{formatCurrency(j.budget)}</td>
                    <td className="hidden text-right tabular-nums sm:table-cell">{j.bidCount || 0}</td>
                    <td><Badge status={j.status} label={STATUS_LABEL[j.status]} /></td>
                    <td className="hidden whitespace-nowrap text-gray-500 xl:table-cell">{formatTimeAgo(j.createdAt)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
        <Pagination page={pagination.page} pages={pagination.pages} total={pagination.total} limit={LIMIT} onChange={setPage} />
      </div>

      <Modal
        isOpen={Boolean(selected)}
        onClose={() => setSelected(null)}
        size="lg"
        title={<span className="capitalize">{selected?.service} job</span>}
        subtitle={selected ? `Posted ${formatDateTime(selected.createdAt)}` : ''}
        footer={
          selected && (
            <>
              <button onClick={() => setSelected(null)} className="btn-ghost">Close</button>
              {selected.status === 'open' && (
                <button onClick={() => handleExpire(selected)} disabled={expiring} className="btn-danger-soft">
                  <TimerOff className="h-4 w-4" /> Close to new bids
                </button>
              )}
            </>
          )
        }
      >
        {selected && (
          <div className="space-y-5">
            <div className="flex flex-wrap items-center gap-2">
              <Badge status={selected.status} label={STATUS_LABEL[selected.status]} />
              <Badge tone="gray" label={`${selected.urgency} urgency`} />
            </div>
            <p className="whitespace-pre-line text-sm leading-relaxed text-gray-700">{selected.description}</p>
            {selected.imageUrl && (
              <a href={selected.imageUrl} target="_blank" rel="noreferrer" className="inline-flex items-center gap-1.5 text-sm font-medium text-brand-700 hover:text-brand-800">
                <ImageIcon className="h-4 w-4" /> View attached photo
              </a>
            )}
            <dl className="grid grid-cols-2 gap-4 rounded-lg bg-gray-50 p-4 sm:grid-cols-3">
              <div><dt className="text-xs text-gray-500">Budget</dt><dd className="mt-0.5 text-sm font-medium text-gray-900">{formatCurrency(selected.budget)}</dd></div>
              <div><dt className="text-xs text-gray-500">Bids received</dt><dd className="mt-0.5 flex items-center gap-1 text-sm font-medium text-gray-900"><Users className="h-3.5 w-3.5 text-gray-400" />{selected.bidCount || 0}</dd></div>
              <div><dt className="text-xs text-gray-500">Customer</dt><dd className="mt-0.5 truncate text-sm font-medium text-gray-900">{selected.customerId?.name || '—'}</dd></div>
              <div className="col-span-2 sm:col-span-3"><dt className="text-xs text-gray-500">Address</dt>
                <dd className="mt-0.5 flex items-start gap-1 text-sm text-gray-900"><MapPin className="mt-0.5 h-3.5 w-3.5 shrink-0 text-gray-400" />{selected.address?.full || [selected.address?.city, selected.address?.pincode].filter(Boolean).join(', ') || '—'}</dd>
              </div>
            </dl>
          </div>
        )}
      </Modal>
    </PageWrapper>
  );
};

export default AdminJobs;
