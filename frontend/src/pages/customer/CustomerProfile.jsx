/**
 * Customer Profile & Settings
 *
 * View/edit name, phone (international) and city; upload/remove avatar.
 * API: PUT /auth/customer/me, POST/DELETE /auth/customer/avatar
 */
import React, { useRef, useState } from 'react';
import { Mail, MapPin, Phone, Calendar, Edit2, Save, Camera, Trash2, Loader2 } from 'lucide-react';
import toast from 'react-hot-toast';
import useAuthStore from '../../store/auth/authStore.js';
import * as customerAuthService from '../../services/auth/customerAuth.service.js';
import * as avatarService from '../../services/auth/avatar.service.js';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import Avatar from '../../components/common/Avatar.jsx';
import PhoneInput from '../../components/common/PhoneInput.jsx';
import { formatPhone, isValidPhone } from '../../utils/phone.js';
import { formatDate } from '../../utils/formatters.js';
import { EXAMPLE_CITY } from '../../config/app.js';

const InfoRow = ({ icon: Icon, label, value }) => (
  <div className="flex items-start gap-3 py-3">
    <Icon className="mt-0.5 h-4 w-4 shrink-0 text-gray-400" />
    <div className="min-w-0">
      <p className="text-xs text-gray-500">{label}</p>
      <p className="truncate text-sm font-medium text-gray-900">{value || <span className="font-normal text-gray-400">Not provided</span>}</p>
    </div>
  </div>
);

const CustomerProfile = () => {
  const { user, updateUser } = useAuthStore();
  const [isEditing, setIsEditing] = useState(false);
  const [formData, setFormData] = useState({ name: user?.name || '', phone: user?.phone || '', city: user?.city || '' });
  const [phoneError, setPhoneError] = useState('');
  const [loading, setLoading] = useState(false);
  const [avatarLoading, setAvatarLoading] = useState(false);
  const fileInputRef = useRef(null);

  if (!user) return null;

  const startEditing = () => {
    setFormData({ name: user.name || '', phone: user.phone || '', city: user.city || '' });
    setPhoneError('');
    setIsEditing(true);
  };

  const handleSave = async () => {
    if (!formData.name.trim()) return toast.error('Name is required');
    // Validate only when the number was changed, so legacy numbers don't block other edits
    if (formData.phone && formData.phone !== user.phone && !isValidPhone(formData.phone)) {
      setPhoneError('Enter a valid phone number for the selected country');
      return;
    }
    setLoading(true);
    try {
      const res = await customerAuthService.updateProfile(formData);
      updateUser(res.data.data.user);
      setIsEditing(false);
      toast.success('Profile updated successfully!');
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to update profile');
    } finally {
      setLoading(false);
    }
  };

  const handleAvatarUpload = async (e) => {
    const file = e.target.files[0];
    e.target.value = '';
    if (!file) return;
    setAvatarLoading(true);
    try {
      const res = await avatarService.uploadAvatar('customer', file);
      updateUser(res.data.data.user);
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
      const res = await avatarService.deleteAvatar('customer');
      updateUser(res.data.data.user);
      toast.success('Profile picture removed!');
    } catch (err) {
      toast.error(err.response?.data?.message || 'Failed to remove image');
    } finally {
      setAvatarLoading(false);
    }
  };

  return (
    <PageWrapper title="Profile & settings" subtitle="Manage your personal details and profile photo." width="narrow">
      <section className="card">
        <div className="flex flex-col gap-5 p-5 sm:flex-row sm:items-center sm:p-6">
          <div className={`relative ${avatarLoading ? 'opacity-50' : ''}`}>
            <Avatar name={user.name} src={user.avatar} size="xl" />
          </div>
          <div className="min-w-0 flex-1">
            <h2 className="truncate text-lg font-semibold text-gray-900">{user.name}</h2>
            <p className="text-sm text-gray-500">Customer account</p>
            <div className="mt-3 flex flex-wrap gap-2">
              <button onClick={() => fileInputRef.current?.click()} disabled={avatarLoading} className="btn-secondary btn-sm">
                <Camera className="h-3.5 w-3.5" /> {user.avatar ? 'Change photo' : 'Upload photo'}
              </button>
              {user.avatar && (
                <button onClick={handleAvatarDelete} disabled={avatarLoading} className="btn-ghost btn-sm text-red-600 hover:bg-red-50 hover:text-red-700">
                  <Trash2 className="h-3.5 w-3.5" /> Remove
                </button>
              )}
            </div>
            <input type="file" ref={fileInputRef} onChange={handleAvatarUpload} accept="image/*" className="hidden" />
          </div>
        </div>
      </section>

      <section className="card">
        <div className="card-header">
          <h2 className="card-title">Personal details</h2>
          {!isEditing && (
            <button onClick={startEditing} className="btn-secondary btn-sm"><Edit2 className="h-3.5 w-3.5" /> Edit</button>
          )}
        </div>

        {isEditing ? (
          <div className="card-body space-y-5">
            <div className="grid gap-5 sm:grid-cols-2">
              <div>
                <label htmlFor="p-name" className="label">Full name</label>
                <input id="p-name" type="text" value={formData.name} onChange={(e) => setFormData({ ...formData, name: e.target.value })} className="input" />
              </div>
              <div>
                <label htmlFor="p-city" className="label">City</label>
                <input id="p-city" type="text" value={formData.city} placeholder={EXAMPLE_CITY} onChange={(e) => setFormData({ ...formData, city: e.target.value })} className="input" />
              </div>
              <div className="sm:col-span-2">
                <label htmlFor="phone" className="label">Phone number</label>
                <PhoneInput
                  value={formData.phone}
                  onChange={(v) => { setFormData((f) => ({ ...f, phone: v })); setPhoneError(''); }}
                  error={phoneError}
                />
                {phoneError ? <p className="field-error">{phoneError}</p> : <p className="field-hint">Select your country code, then enter your number.</p>}
              </div>
            </div>
            <div className="flex justify-end gap-2 border-t border-gray-100 pt-5">
              <button onClick={() => setIsEditing(false)} className="btn-ghost">Cancel</button>
              <button onClick={handleSave} disabled={loading} className="btn-primary">
                {loading ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />} Save changes
              </button>
            </div>
          </div>
        ) : (
          <div className="grid divide-y divide-gray-100 px-5 sm:grid-cols-2 sm:divide-y-0 sm:px-6 sm:py-2">
            <InfoRow icon={Mail} label="Email" value={user.email} />
            <InfoRow icon={Phone} label="Phone" value={formatPhone(user.phone)} />
            <InfoRow icon={MapPin} label="City" value={user.city} />
            <InfoRow icon={Calendar} label="Member since" value={user.createdAt ? formatDate(user.createdAt) : null} />
          </div>
        )}
      </section>
    </PageWrapper>
  );
};

export default CustomerProfile;
