/**
 * Provider Public Profile
 *
 * Responsibilities:
 *  - Display name, speciality, city, rating, totalReviews
 *  - Verified badge if verified
 *  - Review list
 *  - Edit profile link (if viewing own profile)
 */
import React, { useState, useEffect } from 'react';
import { useParams } from 'react-router-dom';
import { BadgeCheck, MapPin, Star, AlertCircle, Edit2, Briefcase, Phone, Save, Camera, Trash2, Loader2, Calendar } from 'lucide-react';
import * as providerService from '../../services/providers/provider.service.js';
import * as providerAuthService from '../../services/auth/providerAuth.service.js';
import useAuthStore from '../../store/auth/authStore.js';
import toast from 'react-hot-toast';
import Spinner from '../../components/common/Spinner.jsx';
import ReviewCard from '../../components/booking/ReviewCard.jsx';
import * as avatarService from '../../services/auth/avatar.service.js';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import Avatar from '../../components/common/Avatar.jsx';
import EmptyState from '../../components/common/EmptyState.jsx';
import PhoneInput from '../../components/common/PhoneInput.jsx';
import { formatPhone, isValidPhone } from '../../utils/phone.js';
import { formatDate } from '../../utils/formatters.js';
import { PROVIDER_SPECIALITIES } from '../../utils/constants.js';

const ProviderProfile = () => {
  const { id } = useParams();
  const { user } = useAuthStore();
  
  const [provider, setProvider] = useState(null);
  const [reviews, setReviews] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  // If no ID is provided in URL, assume viewing own profile (requires auth)
  const targetId = id || user?._id;
  const isOwnProfile = user?._id === targetId;
  const { updateUser } = useAuthStore();

  const [isEditing, setIsEditing] = useState(false);
  const [formData, setFormData] = useState({
    name: '',
    phone: '',
    city: '',
    speciality: '',
    bio: '',
  });
  const [saveLoading, setSaveLoading] = useState(false);
  const [phoneError, setPhoneError] = useState('');
  const [avatarLoading, setAvatarLoading] = useState(false);
  const fileInputRef = React.useRef(null);

  useEffect(() => {
    if (!targetId) {
      setError('Provider ID not found.');
      setLoading(false);
      return;
    }

    const fetchProfile = async () => {
      setLoading(true);
      setError(null);
      try {
        const res = await providerService.getProviderProfile(targetId);
        const p = res.data.data.provider;
        setProvider(p);
        setReviews(res.data.data.reviews || []);
        if (isOwnProfile) {
          // Phone is private and not returned by the public profile endpoint — use the signed-in user's record
          setFormData({
            name: p.name || '',
            phone: user?.phone || '',
            city: p.city || '',
            speciality: (p.speciality || '').toLowerCase(),
            bio: p.bio || '',
          });
        }
      } catch (err) {
        console.error(err);
        setError(err.response?.data?.message || 'Failed to load profile');
      } finally {
        setLoading(false);
      }
    };

    fetchProfile();
  }, [targetId]);

  if (loading) {
    return (
      <div className="flex h-64 items-center justify-center">
        <Spinner size="lg" />
      </div>
    );
  }

  if (error || !provider) {
    return (
      <PageWrapper width="narrow">
        <div className="card">
          <EmptyState icon={AlertCircle} title="Profile unavailable" description={error || 'Professional not found'} />
        </div>
      </PageWrapper>
    );
  }


  const handleSave = async () => {
    if (formData.phone && formData.phone !== user?.phone && !isValidPhone(formData.phone)) {
      setPhoneError('Enter a valid phone number for the selected country');
      return;
    }
    setSaveLoading(true);
    try {
      const res = await providerAuthService.updateProfile(formData);
      updateUser(res.data.data.user);
      setProvider(prev => ({ ...prev, ...formData, phone: res.data.data.user.phone }));
      setIsEditing(false);
      toast.success('Profile updated successfully!');
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to update profile');
    } finally {
      setSaveLoading(false);
    }
  };

  const handleAvatarUpload = async (e) => {
    const file = e.target.files[0];
    if (!file) return;

    setAvatarLoading(true);
    try {
      const res = await avatarService.uploadAvatar('provider', file);
      updateUser(res.data.data.user);
      setProvider(prev => ({ ...prev, avatar: res.data.data.user.avatar }));
      toast.success('Profile picture updated!');
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to upload image');
    } finally {
      setAvatarLoading(false);
    }
  };

  const handleAvatarDelete = async () => {
    if (!window.confirm('Are you sure you want to remove your profile picture?')) return;
    
    setAvatarLoading(true);
    try {
      const res = await avatarService.deleteAvatar('provider');
      updateUser(res.data.data.user);
      setProvider(prev => ({ ...prev, avatar: null }));
      toast.success('Profile picture removed!');
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to remove image');
    } finally {
      setAvatarLoading(false);
    }
  };

  const ownPhone = isOwnProfile ? user?.phone : provider.phone;

  return (
    <PageWrapper
      title={isOwnProfile ? 'Profile & reviews' : 'Professional profile'}
      subtitle={isOwnProfile ? 'This is how customers see you on Hunar.' : undefined}
      width="narrow"
    >
      {/* Identity card */}
      <section className="card">
        <div className="flex flex-col gap-5 p-5 sm:flex-row sm:items-start sm:p-6">
          <div className={`shrink-0 ${avatarLoading ? 'opacity-50' : ''}`}>
            <Avatar name={provider.name} src={provider.avatar} size="xl" />
          </div>

          <div className="min-w-0 flex-1">
            <div className="flex flex-wrap items-center gap-2">
              <h2 className="truncate text-xl font-semibold text-gray-900">{provider.name}</h2>
              {provider.verified && (
                <span className="badge-green"><BadgeCheck className="h-3.5 w-3.5" /> Verified</span>
              )}
            </div>
            <div className="mt-2 flex flex-wrap items-center gap-x-5 gap-y-1.5 text-sm text-gray-600">
              {provider.speciality && (
                <span className="flex items-center gap-1.5 capitalize"><Briefcase className="h-4 w-4 text-gray-400" /> {provider.speciality}</span>
              )}
              {provider.city && (
                <span className="flex items-center gap-1.5"><MapPin className="h-4 w-4 text-gray-400" /> {provider.city}</span>
              )}
              {provider.createdAt && (
                <span className="flex items-center gap-1.5"><Calendar className="h-4 w-4 text-gray-400" /> Joined {formatDate(provider.createdAt)}</span>
              )}
            </div>
            <div className="mt-3 flex items-center gap-1.5 text-sm">
              {provider.totalReviews > 0 ? (
                <>
                  <Star className="h-4 w-4 fill-amber-400 text-amber-400" />
                  <span className="font-semibold text-gray-900 tabular-nums">{Number(provider.rating).toFixed(1)}</span>
                  <span className="text-gray-500">· {provider.totalReviews} review{provider.totalReviews === 1 ? '' : 's'}</span>
                </>
              ) : (
                <span className="text-gray-500">No reviews yet</span>
              )}
            </div>

            {isOwnProfile && (
              <div className="mt-4 flex flex-wrap gap-2">
                {!isEditing && (
                  <button onClick={() => { setPhoneError(''); setIsEditing(true); }} className="btn-secondary btn-sm">
                    <Edit2 className="h-3.5 w-3.5" /> Edit profile
                  </button>
                )}
                <button onClick={() => fileInputRef.current?.click()} disabled={avatarLoading} className="btn-secondary btn-sm">
                  <Camera className="h-3.5 w-3.5" /> {provider.avatar ? 'Change photo' : 'Upload photo'}
                </button>
                {provider.avatar && (
                  <button onClick={handleAvatarDelete} disabled={avatarLoading} className="btn-ghost btn-sm text-red-600 hover:bg-red-50 hover:text-red-700">
                    <Trash2 className="h-3.5 w-3.5" /> Remove photo
                  </button>
                )}
                <input type="file" ref={fileInputRef} onChange={handleAvatarUpload} accept="image/*" className="hidden" />
              </div>
            )}
          </div>
        </div>

        {isEditing ? (
          <div className="space-y-5 border-t border-gray-200 p-5 sm:p-6">
            <div className="grid gap-5 sm:grid-cols-2">
              <div>
                <label htmlFor="pp-name" className="label">Full name</label>
                <input id="pp-name" type="text" value={formData.name} onChange={(e) => setFormData({ ...formData, name: e.target.value })} className="input" />
              </div>
              <div>
                <label htmlFor="pp-speciality" className="label">Speciality</label>
                <select id="pp-speciality" value={formData.speciality} onChange={(e) => setFormData({ ...formData, speciality: e.target.value })} className="input">
                  {formData.speciality && !PROVIDER_SPECIALITIES.some((sp) => sp.toLowerCase() === formData.speciality) && (
                    <option value={formData.speciality}>{formData.speciality}</option>
                  )}
                  {PROVIDER_SPECIALITIES.map((sp) => <option key={sp} value={sp.toLowerCase()}>{sp}</option>)}
                </select>
              </div>
              <div>
                <label htmlFor="pp-city" className="label">City</label>
                <input id="pp-city" type="text" value={formData.city} onChange={(e) => setFormData({ ...formData, city: e.target.value })} className="input" />
              </div>
              <div>
                <label htmlFor="phone" className="label">Phone number</label>
                <PhoneInput value={formData.phone} onChange={(v) => { setFormData((f) => ({ ...f, phone: v })); setPhoneError(''); }} error={phoneError} />
                {phoneError && <p className="field-error">{phoneError}</p>}
              </div>
              <div className="sm:col-span-2">
                <label htmlFor="pp-bio" className="label">About you</label>
                <textarea id="pp-bio" value={formData.bio} onChange={(e) => setFormData({ ...formData, bio: e.target.value })} rows={4} maxLength={1000} className="input" placeholder="Your experience, the work you specialise in, areas you cover…" />
                <p className="field-hint">{(formData.bio || '').length}/1000</p>
              </div>
            </div>
            <div className="flex justify-end gap-2 border-t border-gray-100 pt-5">
              <button onClick={() => setIsEditing(false)} className="btn-ghost">Cancel</button>
              <button onClick={handleSave} disabled={saveLoading} className="btn-primary">
                {saveLoading ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />} Save changes
              </button>
            </div>
          </div>
        ) : (
          <div className="border-t border-gray-200 p-5 text-sm sm:p-6">
            <h3 className="mb-2 font-semibold text-gray-900">About</h3>
            {provider.bio ? (
              <p className="whitespace-pre-wrap leading-relaxed text-gray-700">{provider.bio}</p>
            ) : (
              <p className="text-gray-500">{isOwnProfile ? 'Add a short bio so customers know more about your experience.' : 'This professional has not added a bio yet.'}</p>
            )}
            {ownPhone && (
              <p className="mt-4 flex items-center gap-2 text-gray-600"><Phone className="h-4 w-4 text-gray-400" /> {formatPhone(ownPhone)}</p>
            )}
          </div>
        )}
      </section>

      {/* Reviews */}
      <section className="card">
        <div className="card-header">
          <h2 className="card-title">Recent reviews</h2>
          {provider.totalReviews > 0 && <span className="text-sm text-gray-500">{provider.totalReviews} total</span>}
        </div>
        {reviews.length === 0 ? (
          <EmptyState
            icon={Star}
            title="No reviews yet"
            description={isOwnProfile ? 'Complete bookings to start receiving customer feedback.' : 'Reviews appear after completed bookings.'}
          />
        ) : (
          <div className="space-y-4 p-5 sm:p-6">
            {reviews.map((review) => <ReviewCard key={review._id} review={review} />)}
          </div>
        )}
      </section>
    </PageWrapper>
  );
};

export default ProviderProfile;

