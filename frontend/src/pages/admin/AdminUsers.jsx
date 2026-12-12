/**
 * Admin User Management
 *
 * Search, filter by role, paginate, and suspend/activate accounts.
 * API: GET /admin/users, PATCH /admin/users/:id/suspend|activate
 */

import React, { useCallback, useEffect, useRef, useState } from 'react';
import { Users, Ban, CheckCircle } from 'lucide-react';
import toast from 'react-hot-toast';
import * as adminService from '../../services/admin/admin.service.js';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import SearchInput from '../../components/common/SearchInput.jsx';
import Segmented from '../../components/common/Segmented.jsx';
import Pagination from '../../components/common/Pagination.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import Badge from '../../components/common/Badge.jsx';
import Avatar from '../../components/common/Avatar.jsx';
import Spinner from '../../components/common/Spinner.jsx';
import useDebounce from '../../hooks/useDebounce.js';
import { formatDate } from '../../utils/formatters.js';
import { formatPhone } from '../../utils/phone.js';

const LIMIT = 15;
const ROLE_OPTIONS = [
  { value: '', label: 'All' },
  { value: 'customer', label: 'Customers' },
  { value: 'provider', label: 'Professionals' },
];

const AdminUsers = () => {
  const [users, setUsers] = useState([]);
  const [pagination, setPagination] = useState({ page: 1, pages: 1, total: 0 });
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [roleFilter, setRoleFilter] = useState('');
  const [page, setPage] = useState(1);
  const [busyId, setBusyId] = useState(null);
  const debouncedSearch = useDebounce(search, 400);
  const requestId = useRef(0);

  const fetchUsers = useCallback(async () => {
    const id = ++requestId.current;
    setLoading(true);
    try {
      const params = { page, limit: LIMIT };
      if (debouncedSearch) params.search = debouncedSearch;
      if (roleFilter) params.role = roleFilter;
      const res = await adminService.getAllUsers(params);
      if (id !== requestId.current) return; // a newer request superseded this one
      setUsers(res.data.data);
      setPagination(res.data.pagination || { page: 1, pages: 1, total: res.data.data.length });
    } catch {
      toast.error('Failed to load users');
    } finally {
      if (id === requestId.current) setLoading(false);
    }
  }, [page, debouncedSearch, roleFilter]);

  useEffect(() => { fetchUsers(); }, [fetchUsers]);
  useEffect(() => { setPage(1); }, [debouncedSearch, roleFilter]);

  const handleToggleSuspend = async (user) => {
    const isSuspending = !user.isSuspended;
    if (!window.confirm(`Are you sure you want to ${isSuspending ? 'suspend' : 'activate'} ${user.name}?`)) return;

    setBusyId(user._id);
    try {
      if (isSuspending) await adminService.suspendUser(user._id);
      else await adminService.activateUser(user._id);
      toast.success(`User ${isSuspending ? 'suspended' : 'activated'} successfully.`);
      fetchUsers();
    } catch (err) {
      toast.error(err.response?.data?.message || 'Action failed.');
    } finally {
      setBusyId(null);
    }
  };

  return (
    <PageWrapper title="User Management" subtitle="Search, review and manage access for customers and professionals.">
      <div className="card overflow-hidden">
        <div className="flex flex-col gap-3 border-b border-gray-200 p-4 sm:flex-row sm:items-center sm:justify-between">
          <Segmented value={roleFilter} onChange={setRoleFilter} options={ROLE_OPTIONS} />
          <SearchInput value={search} onChange={setSearch} placeholder="Search name or email…" className="w-full sm:w-72" />
        </div>

        {loading && users.length === 0 ? (
          <div className="flex h-64 items-center justify-center"><Spinner size="md" /></div>
        ) : users.length === 0 ? (
          <EmptyState icon={Users} title="No users found" description="Try a different search term or filter." />
        ) : (
          <div className={`table-container transition-opacity ${loading ? 'opacity-60' : ''}`}>
            <table className="data-table">
              <thead>
                <tr>
                  <th>User</th>
                  <th>Role</th>
                  <th className="hidden lg:table-cell">Phone</th>
                  <th className="hidden md:table-cell">City</th>
                  <th className="hidden md:table-cell">Joined</th>
                  <th>Status</th>
                  <th className="text-right">Actions</th>
                </tr>
              </thead>
              <tbody>
                {users.map((u) => (
                  <tr key={u._id}>
                    <td>
                      <div className="flex items-center gap-3">
                        <Avatar name={u.name} src={u.avatar} size="sm" />
                        <div className="min-w-0">
                          <p className="truncate font-medium text-gray-900">{u.name}</p>
                          <p className="truncate text-xs text-gray-500">{u.email}</p>
                        </div>
                      </div>
                    </td>
                    <td><Badge status={u.role} label={u.role === 'provider' ? 'Professional' : u.role} /></td>
                    <td className="hidden whitespace-nowrap lg:table-cell tabular-nums">{u.phone ? formatPhone(u.phone) : '—'}</td>
                    <td className="hidden md:table-cell">{u.city || '—'}</td>
                    <td className="hidden whitespace-nowrap md:table-cell">{formatDate(u.createdAt)}</td>
                    <td>
                      {u.isSuspended ? <Badge status="suspended" dot /> : <Badge status="active" label="Active" tone="green" dot />}
                    </td>
                    <td className="text-right">
                      {u.role !== 'admin' && (
                        <button
                          onClick={() => handleToggleSuspend(u)}
                          disabled={busyId === u._id}
                          className={u.isSuspended ? 'btn-secondary btn-sm' : 'btn-danger-soft btn-sm'}
                        >
                          {u.isSuspended ? <><CheckCircle className="h-3.5 w-3.5" /> Activate</> : <><Ban className="h-3.5 w-3.5" /> Suspend</>}
                        </button>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
        <Pagination page={pagination.page} pages={pagination.pages} total={pagination.total} limit={LIMIT} onChange={setPage} />
      </div>
    </PageWrapper>
  );
};

export default AdminUsers;
