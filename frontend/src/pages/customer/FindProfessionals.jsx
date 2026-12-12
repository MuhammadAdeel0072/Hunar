/**
 * Customer — Find Professionals
 *
 * Browse professionals with search, speciality / city filters, verified-only
 * toggle and sorting. Cards link to the professional's public profile.
 * API: GET /providers
 */
import React, { useCallback, useEffect, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import { BadgeCheck, MapPin, Star, Search, PlusCircle } from 'lucide-react';
import toast from 'react-hot-toast';
import * as providerService from '../../services/providers/provider.service.js';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import SearchInput from '../../components/common/SearchInput.jsx';
import Avatar from '../../components/common/Avatar.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import Pagination from '../../components/common/Pagination.jsx';
import useDebounce from '../../hooks/useDebounce.js';
import { PROVIDER_SPECIALITIES } from '../../utils/constants.js';
import { EXAMPLE_CITY } from '../../config/app.js';

const LIMIT = 12;

const ProfessionalCard = ({ p }) => (
  <div className="card flex flex-col p-5 transition hover:border-gray-300 hover:shadow-card-hover">
    <div className="flex items-start gap-3">
      <Avatar name={p.name} src={p.avatar} size="lg" />
      <div className="min-w-0 flex-1">
        <div className="flex items-center gap-1.5">
          <p className="truncate font-semibold text-gray-900">{p.name}</p>
          {p.verified && <BadgeCheck className="h-4 w-4 shrink-0 text-brand-600" aria-label="Verified" />}
        </div>
        <p className="truncate text-sm capitalize text-gray-600">{p.speciality || 'Professional'}</p>
        <p className="mt-1 flex items-center gap-1 truncate text-xs text-gray-500">
          <MapPin className="h-3.5 w-3.5 shrink-0" /> {p.city || 'Location not set'}
        </p>
      </div>
    </div>
    <div className="mt-4 flex items-center gap-2 text-sm">
      {p.totalReviews > 0 ? (
        <>
          <Star className="h-4 w-4 fill-amber-400 text-amber-400" />
          <span className="font-medium text-gray-900 tabular-nums">{Number(p.rating).toFixed(1)}</span>
          <span className="text-gray-500">({p.totalReviews} review{p.totalReviews === 1 ? '' : 's'})</span>
        </>
      ) : (
        <span className="text-gray-500">New on Hunar · no reviews yet</span>
      )}
    </div>
    <div className="mt-5 grid grid-cols-2 gap-2">
      <Link to={`/customer/providers/${p._id}`} className="btn-secondary btn-sm">View profile</Link>
      <Link to={`/customer/post-job?category=${encodeURIComponent(p.speciality || '')}`} className="btn-primary btn-sm">
        <PlusCircle className="h-3.5 w-3.5" /> Post a job
      </Link>
    </div>
  </div>
);

const FindProfessionals = () => {
  const [items, setItems] = useState([]);
  const [pagination, setPagination] = useState({ page: 1, pages: 1, total: 0 });
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState('');
  const [city, setCity] = useState('');
  const [speciality, setSpeciality] = useState('');
  const [verifiedOnly, setVerifiedOnly] = useState(false);
  const [sort, setSort] = useState('rating');
  const [page, setPage] = useState(1);
  const debouncedSearch = useDebounce(search, 400);
  const debouncedCity = useDebounce(city, 400);
  const requestId = useRef(0);

  const fetchItems = useCallback(async () => {
    const id = ++requestId.current;
    setLoading(true);
    try {
      const params = { page, limit: LIMIT, sort };
      if (debouncedSearch) params.search = debouncedSearch;
      if (debouncedCity) params.city = debouncedCity;
      if (speciality) params.speciality = speciality;
      if (verifiedOnly) params.verified = 'true';
      const res = await providerService.listProviders(params);
      if (id !== requestId.current) return;
      setItems(res.data.data);
      setPagination(res.data.pagination || { page: 1, pages: 1, total: res.data.data.length });
    } catch {
      toast.error('Failed to load professionals');
    } finally {
      if (id === requestId.current) setLoading(false);
    }
  }, [page, sort, debouncedSearch, debouncedCity, speciality, verifiedOnly]);

  useEffect(() => { fetchItems(); }, [fetchItems]);
  useEffect(() => { setPage(1); }, [sort, debouncedSearch, debouncedCity, speciality, verifiedOnly]);

  const hasFilters = search || city || speciality || verifiedOnly;

  return (
    <PageWrapper
      title="Find professionals"
      subtitle="Browse skilled professionals near you. Post a job to receive their bids."
      actions={<Link to="/customer/post-job" className="btn-primary"><PlusCircle className="h-4 w-4" /> Post a job</Link>}
    >
      <div className="card p-4">
        <div className="grid gap-3 md:grid-cols-2 lg:grid-cols-[1.5fr_1fr_1fr_auto]">
          <SearchInput value={search} onChange={setSearch} placeholder="Search by name or service…" />
          <select value={speciality} onChange={(e) => setSpeciality(e.target.value)} className="input" aria-label="Speciality">
            <option value="">All services</option>
            {PROVIDER_SPECIALITIES.map((s) => <option key={s} value={s.toLowerCase()}>{s}</option>)}
          </select>
          <div className="relative">
            <MapPin className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-400" />
            <input value={city} onChange={(e) => setCity(e.target.value)} placeholder={`City, e.g. ${EXAMPLE_CITY}`} className="input pl-9" aria-label="City" />
          </div>
          <select value={sort} onChange={(e) => setSort(e.target.value)} className="input" aria-label="Sort by">
            <option value="rating">Top rated</option>
            <option value="reviews">Most reviewed</option>
            <option value="newest">Newest</option>
          </select>
        </div>
        <div className="mt-3 flex flex-wrap items-center justify-between gap-3">
          <label className="inline-flex cursor-pointer items-center gap-2 text-sm text-gray-700">
            <input type="checkbox" checked={verifiedOnly} onChange={(e) => setVerifiedOnly(e.target.checked)} className="h-4 w-4 rounded border-gray-300 text-brand-600 focus:ring-brand-500" />
            Verified professionals only
          </label>
          {hasFilters && (
            <button onClick={() => { setSearch(''); setCity(''); setSpeciality(''); setVerifiedOnly(false); }} className="btn-ghost btn-sm">
              Clear filters
            </button>
          )}
        </div>
      </div>

      {loading && items.length === 0 ? (
        <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
          {Array.from({ length: 6 }).map((_, i) => <div key={i} className="card h-48 animate-pulse bg-gray-50" />)}
        </div>
      ) : items.length === 0 ? (
        <div className="card">
          <EmptyState
            icon={Search}
            title="No professionals match your search"
            description="Try another service or city — or post your job and let professionals come to you."
            action={<Link to="/customer/post-job" className="btn-primary">Post a job</Link>}
          />
        </div>
      ) : (
        <>
          <p className="text-sm text-gray-500">{pagination.total} professional{pagination.total === 1 ? '' : 's'} found</p>
          <div className={`grid gap-4 sm:grid-cols-2 xl:grid-cols-3 transition-opacity ${loading ? 'opacity-60' : ''}`}>
            {items.map((p) => <ProfessionalCard key={p._id} p={p} />)}
          </div>
          {pagination.pages > 1 && (
            <div className="card overflow-hidden">
              <Pagination page={pagination.page} pages={pagination.pages} total={pagination.total} limit={LIMIT} onChange={setPage} />
            </div>
          )}
        </>
      )}
    </PageWrapper>
  );
};

export default FindProfessionals;
