/**
 * Admin — Professional Management
 *
 * Review identity documents, approve/reject verification, suspend/activate accounts.
 * Supports deep links: ?status=pending and ?open=<providerId>.
 * API: GET /admin/providers, GET /admin/providers/:id,
 *      PATCH /admin/providers/:id/verify | reject | suspend
 */

import React, { useCallback, useEffect, useRef, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { BadgeCheck, CheckCircle, XCircle, FileText, ExternalLink, ShieldAlert, Star, Ban } from 'lucide-react';
import toast from 'react-hot-toast';
import * as adminService from '../../services/admin/admin.service.js';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import SearchInput from '../../components/common/SearchInput.jsx';
import Segmented from '../../components/common/Segmented.jsx';
import Pagination from '../../components/common/Pagination.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import Badge from '../../components/common/Badge.jsx';
import Avatar from '../../components/common/Avatar.jsx';
import Modal from '../../components/common/Modal.jsx';
import Spinner from '../../components/common/Spinner.jsx';
import useDebounce from '../../hooks/useDebounce.js';
import { formatDate } from '../../utils/formatters.js';
import { formatPhone } from '../../utils/phone.js';

const LIMIT = 15;
const STATUS_OPTIONS = [
  { value: '', label: 'All' },
  { value: 'pending', label: 'Pending review' },
  { value: 'approved', label: 'Approved' },
  { value: 'rejected', label: 'Rejected' },
  { value: 'unsubmitted', label: 'Not submitted' },
];

const docUrl = (url) => {
  if (!url) return null;
  if (url.startsWith('http')) return url;
  const baseUrl = import.meta.env.VITE_API_BASE_URL?.replace('/api', '') || 'http://localhost:5000';
  return `${baseUrl}/${url.replace(/\\/g, '/').replace(/^\/+/, '')}`;
};

const DocLink = ({ label, url }) => (
  <a
    href={docUrl(url)}
    target="_blank"
    rel="noreferrer"
    className="group flex items-center gap-3 rounded-lg border border-gray-200 p-3 transition hover:border-brand-300 hover:bg-brand-50/40"
  >
    <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-gray-100 text-gray-500 group-hover:bg-white">
      <FileText className="h-4 w-4" />
    </span>
    <div className="min-w-0 flex-1">
      <p className="truncate text-sm font-medium text-gray-900">{label}</p>
      <p className="text-xs text-gray-500">Open document</p>
    </div>
    <ExternalLink className="h-4 w-4 text-gray-400 group-hover:text-brand-600" />
  </a>
);

const Detail = ({ label, children }) => (
  <div className="min-w-0">
    <dt className="text-xs text-gray-500">{label}</dt>
    <dd className="mt-0.5 truncate text-sm font-medium text-gray-900">{children || '—'}</dd>
  </div>
);

const AdminProviders = () => {
  const [searchParams, setSearchParams] = useSearchParams();
  const [providers, setProviders] = useState([]);
  const [pagination, setPagination] = useState({ page: 1, pages: 1, total: 0 });
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState(searchParams.get('status') || '');
  const [page, setPage] = useState(1);
  const debouncedSearch = useDebounce(search, 400);
  const requestId = useRef(0);

  const [selected, setSelected] = useState(null);
  const [actionLoading, setActionLoading] = useState(false);
  const [adminNote, setAdminNote] = useState('');

  const fetchProviders = useCallback(async () => {
    const id = ++requestId.current;
    setLoading(true);
    try {
      const params = { page, limit: LIMIT };
      if (debouncedSearch) params.search = debouncedSearch;
      if (statusFilter) params.status = statusFilter;
      const res = await adminService.getAllProviders(params);
      if (id !== requestId.current) return;
      setProviders(res.data.data);
      setPagination(res.data.pagination || { page: 1, pages: 1, total: res.data.data.length });
    } catch {
      toast.error('Failed to load professionals');
    } finally {
      if (id === requestId.current) setLoading(false);
    }
  }, [page, debouncedSearch, statusFilter]);

  useEffect(() => { fetchProviders(); }, [fetchProviders]);
  useEffect(() => { setPage(1); }, [debouncedSearch, statusFilter]);

  const openReview = useCallback(async (providerId) => {
    try {
      const res = await adminService.getProviderById(providerId);
      setSelected(res.data.data);
      setAdminNote('');
    } catch {
      toast.error('Failed to fetch professional details');
    }
  }, []);

  // Deep link from the dashboard: ?open=<id>
  useEffect(() => {
    const openId = searchParams.get('open');
    if (openId) {
      openReview(openId);
      const next = new URLSearchParams(searchParams);
      next.delete('open');
      setSearchParams(next, { replace: true });
    }
  }, [searchParams, setSearchParams, openReview]);

  const closeModal = () => setSelected(null);

  const handleVerify = async () => {
    if (!window.confirm('Approve this professional? They will receive a verified badge.')) return;
    setActionLoading(true);
    try {
      await adminService.verifyProvider(selected.provider._id);
      toast.success('Professional verified successfully');
      closeModal();
      fetchProviders();
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to verify professional');
    } finally {
      setActionLoading(false);
    }
  };

  const handleReject = async () => {
    if (!adminNote.trim()) {
      toast.error('Please add a reason for rejection.');
      return;
    }
    setActionLoading(true);
    try {
      await adminService.rejectProvider(selected.provider._id, { adminNote });
      toast.success('Verification rejected');
      closeModal();
      fetchProviders();
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to reject verification');
    } finally {
      setActionLoading(false);
    }
  };

  const handleToggleSuspend = async () => {
    const p = selected.provider;
    if (!window.confirm(`${p.isSuspended ? 'Activate' : 'Suspend'} ${p.name}?`)) return;
    setActionLoading(true);
    try {
      const res = await adminService.toggleSuspendProvider(p._id);
      toast.success(res.data.message || 'Account updated');
      setSelected((s) => ({ ...s, provider: { ...s.provider, isSuspended: res.data.data.isSuspended } }));
      fetchProviders();
    } catch (err) {
      toast.error(err.response?.data?.message || 'Action failed');
    } finally {
      setActionLoading(false);
    }
  };

  const v = selected?.verification;
  const canDecide = v && v.status !== 'approved';

  return (
    <PageWrapper title="Professional Management" subtitle="Review identity documents, verify professionals and manage their accounts.">
      <div className="card overflow-hidden">
        <div className="flex flex-col gap-3 border-b border-gray-200 p-4 lg:flex-row lg:items-center lg:justify-between">
          <Segmented value={statusFilter} onChange={setStatusFilter} options={STATUS_OPTIONS} />
          <SearchInput value={search} onChange={setSearch} placeholder="Search name or email…" className="w-full lg:w-72" />
        </div>

        {loading && providers.length === 0 ? (
          <div className="flex h-64 items-center justify-center"><Spinner size="md" /></div>
        ) : providers.length === 0 ? (
          <EmptyState icon={BadgeCheck} title="No professionals found" description="Try a different search term or filter." />
        ) : (
          <div className={`table-container transition-opacity ${loading ? 'opacity-60' : ''}`}>
            <table className="data-table">
              <thead>
                <tr>
                  <th>Professional</th>
                  <th className="hidden md:table-cell">Speciality</th>
                  <th className="hidden lg:table-cell">City</th>
                  <th className="hidden lg:table-cell">Rating</th>
                  <th>Verification</th>
                  <th className="hidden sm:table-cell">Account</th>
                  <th className="text-right">Actions</th>
                </tr>
              </thead>
              <tbody>
                {providers.map((p) => (
                  <tr key={p._id}>
                    <td>
                      <div className="flex items-center gap-3">
                        <Avatar name={p.name} src={p.avatar} size="sm" />
                        <div className="min-w-0">
                          <p className="truncate font-medium text-gray-900">{p.name}</p>
                          <p className="truncate text-xs text-gray-500">{p.email}</p>
                        </div>
                      </div>
                    </td>
                    <td className="hidden capitalize md:table-cell">{p.speciality || '—'}</td>
                    <td className="hidden lg:table-cell">{p.city || '—'}</td>
                    <td className="hidden lg:table-cell">
                      {p.totalReviews > 0 ? (
                        <span className="inline-flex items-center gap-1 tabular-nums">
                          <Star className="h-3.5 w-3.5 fill-amber-400 text-amber-400" /> {Number(p.rating).toFixed(1)}
                          <span className="text-xs text-gray-400">({p.totalReviews})</span>
                        </span>
                      ) : <span className="text-gray-400">No reviews</span>}
                    </td>
                    <td><Badge status={p.verificationStatus} label={p.verificationStatus === 'unsubmitted' ? 'Not submitted' : undefined} /></td>
                    <td className="hidden sm:table-cell">
                      {p.isSuspended ? <Badge status="suspended" dot /> : <Badge status="active" label="Active" tone="green" dot />}
                    </td>
                    <td className="text-right">
                      <button onClick={() => openReview(p._id)} className={p.verificationStatus === 'pending' ? 'btn-primary btn-sm' : 'btn-secondary btn-sm'}>
                        {p.verificationStatus === 'pending' ? 'Review' : 'View'}
                      </button>
                    </td>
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
        onClose={closeModal}
        size="lg"
        title="Professional details"
        subtitle={selected?.provider?.email}
        footer={
          selected && (
            <>
              <button onClick={handleToggleSuspend} disabled={actionLoading} className={`${selected.provider.isSuspended ? 'btn-secondary' : 'btn-danger-soft'} sm:mr-auto`}>
                {selected.provider.isSuspended ? <><CheckCircle className="h-4 w-4" /> Activate account</> : <><Ban className="h-4 w-4" /> Suspend account</>}
              </button>
              <button onClick={closeModal} className="btn-ghost">Close</button>
              {canDecide && (
                <>
                  <button onClick={handleReject} disabled={actionLoading} className="btn-danger-soft">
                    <XCircle className="h-4 w-4" /> Reject
                  </button>
                  <button onClick={handleVerify} disabled={actionLoading} className="btn-primary">
                    <CheckCircle className="h-4 w-4" /> Approve & verify
                  </button>
                </>
              )}
            </>
          )
        }
      >
        {selected && (
          <div className="space-y-6">
            <div className="flex items-center gap-4">
              <Avatar name={selected.provider.name} src={selected.provider.avatar} size="lg" />
              <div className="min-w-0">
                <p className="truncate text-lg font-semibold text-gray-900">{selected.provider.name}</p>
                <div className="mt-1 flex flex-wrap gap-1.5">
                  <Badge status={v?.status || 'unsubmitted'} label={v ? undefined : 'Not submitted'} />
                  {selected.provider.verified && <Badge status="verified" label="Verified badge" />}
                  {selected.provider.isSuspended && <Badge status="suspended" />}
                </div>
              </div>
            </div>

            <dl className="grid grid-cols-2 gap-4 rounded-lg bg-gray-50 p-4 sm:grid-cols-3">
              <Detail label="Speciality"><span className="capitalize">{selected.provider.speciality}</span></Detail>
              <Detail label="City">{selected.provider.city}</Detail>
              <Detail label="Phone">{formatPhone(selected.provider.phone)}</Detail>
              <Detail label="Rating">
                {selected.provider.totalReviews > 0 ? `${Number(selected.provider.rating).toFixed(1)} (${selected.provider.totalReviews})` : 'No reviews'}
              </Detail>
              <Detail label="Joined">{formatDate(selected.provider.createdAt)}</Detail>
              {v?.createdAt && <Detail label="Submitted">{formatDate(v.updatedAt || v.createdAt)}</Detail>}
            </dl>

            {!v ? (
              <div className="flex items-start gap-3 rounded-lg border border-amber-200 bg-amber-50 p-4">
                <ShieldAlert className="mt-0.5 h-5 w-5 shrink-0 text-amber-600" />
                <div>
                  <p className="text-sm font-medium text-amber-900">No documents submitted</p>
                  <p className="mt-0.5 text-sm text-amber-800">This professional has not uploaded identity documents yet.</p>
                </div>
              </div>
            ) : (
              <>
                <div>
                  <h3 className="mb-2 text-sm font-semibold text-gray-900">Submitted documents</h3>
                  <div className="grid gap-3 sm:grid-cols-2">
                    {v.aadhaarUrl && <DocLink label="Primary ID (CNIC / national ID / passport)" url={v.aadhaarUrl} />}
                    {v.panUrl && <DocLink label="Secondary ID / tax document" url={v.panUrl} />}
                    {(v.otherDocs || []).map((d, i) => (
                      <DocLink key={d.url || i} label={d.label || `Supporting document ${i + 1}`} url={d.url} />
                    ))}
                  </div>
                </div>

                {v.adminNote && v.status === 'rejected' && (
                  <div className="rounded-lg border border-red-200 bg-red-50 p-3 text-sm text-red-800">
                    <span className="font-medium">Previous rejection note:</span> {v.adminNote}
                  </div>
                )}

                {canDecide && (
                  <div>
                    <label htmlFor="reject-note" className="label">Rejection reason <span className="font-normal text-gray-400">(required to reject)</span></label>
                    <textarea
                      id="reject-note"
                      rows={2}
                      value={adminNote}
                      onChange={(e) => setAdminNote(e.target.value)}
                      placeholder="e.g. Document image is unreadable — please upload a clearer photo."
                      className="input"
                    />
                  </div>
                )}
              </>
            )}
          </div>
        )}
      </Modal>
    </PageWrapper>
  );
};

export default AdminProviders;
