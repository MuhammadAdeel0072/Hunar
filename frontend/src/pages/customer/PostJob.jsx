import React, { useState, useEffect } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { MapPin, LocateFixed, ImagePlus, Loader2, Send } from 'lucide-react';
import { MapContainer, TileLayer, Marker, useMapEvents } from 'react-leaflet';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import useGeolocation from '../../hooks/useGeolocation.js';
import useJobMap from '../../features/jobs/useJobMap.js';
import * as jobService from '../../services/jobs/job.service.js';
import toast from 'react-hot-toast';
import PageWrapper from '../../components/layout/PageWrapper.jsx';
import { PROVIDER_SPECIALITIES } from '../../utils/constants.js';
import { CURRENCY, DEFAULT_MAP_CENTER } from '../../config/app.js';

// default Leaflet icon paths
delete L.Icon.Default.prototype._getIconUrl;
L.Icon.Default.mergeOptions({
  iconUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png',
  iconRetinaUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon-2x.png',
  shadowUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png',
});

// Helper component to handle map clicks and sync position
function MapEventsHandler({ position, setPosition, onLocationSelected }) {
  const map = useMapEvents({
    click(e) {
      const { lat, lng } = e.latlng;
      setPosition([lat, lng]);
      onLocationSelected(lat, lng);
    },
  });

  useEffect(() => {
    if (position) {
      map.flyTo(position, 14);
    }
  }, [position, map]);

  return position ? (
    <Marker
      position={position}
      draggable={true}
      eventHandlers={{
        dragend(e) {
          const marker = e.target;
          const coords = marker.getLatLng();
          setPosition([coords.lat, coords.lng]);
          onLocationSelected(coords.lat, coords.lng);
        },
      }}
    />
  ) : null;
}

export const PostJob = () => {
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const { coords, error: geoError, loading: geoLoading, requestLocation } = useGeolocation();
  const { address, handleMarkerDragEnd, loading: geocodeLoading } = useJobMap();

  const [position, setPosition] = useState(null); // [lat, lng]
  const categories = PROVIDER_SPECIALITIES;
  // Pre-select the category when arriving from a "Book a service" shortcut (?category=plumber)
  const requestedCategory = (searchParams.get('category') || '').toLowerCase();
  const initialCategory = categories.find((c) => c.toLowerCase() === requestedCategory) || categories[0];

  const [service, setService] = useState(initialCategory.toLowerCase());
  const [description, setDescription] = useState('');
  const [budget, setBudget] = useState('');
  const [urgency, setUrgency] = useState('today');
  const [scheduledDate, setScheduledDate] = useState('');
  const [imageFile, setImageFile] = useState(null);

  // Address subfields state
  const [fullAddress, setFullAddress] = useState('');
  const [city, setCity] = useState('');
  const [stateName, setStateName] = useState('');
  const [pincode, setPincode] = useState('');

  const [submitting, setSubmitting] = useState(false);

  // Request user geolocation on mount
  useEffect(() => {
    requestLocation();
  }, [requestLocation]);

  // Set position when browser geolocation succeeds
  useEffect(() => {
    if (coords) {
      const latlng = [coords.lat, coords.lng];
      setPosition(latlng);
      handleLocationChange(coords.lat, coords.lng);
    }
  }, [coords]);

  // Populate address inputs when reverse geocoding finishes
  useEffect(() => {
    if (address) {
      setFullAddress(address.full || '');
      setCity(address.city || '');
      setStateName(address.state || '');
      setPincode(address.pincode || '');
    }
  }, [address]);

  const handleLocationChange = async (lat, lng) => {
    await handleMarkerDragEnd(lat, lng);
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!position) {
      toast.error('Please select a location on the map.');
      return;
    }
    if (!description || !budget || !city) {
      toast.error('Please fill in all required fields.');
      return;
    }

    setSubmitting(true);
    try {
      const formData = new FormData();
      formData.append('service', service);
      formData.append('description', description);
      formData.append('budget', budget);
      formData.append('urgency', urgency);
      if (urgency === 'scheduled' && scheduledDate) {
        formData.append('scheduledDate', scheduledDate);
      }
      if (imageFile) {
        formData.append('image', imageFile);
      }
      formData.append('address', JSON.stringify({
        full: fullAddress,
        city,
        state: stateName,
        pincode,
      }));
      formData.append('location', JSON.stringify({
        type: 'Point',
        coordinates: [position[1], position[0]],
      }));

      const response = await jobService.createJob(formData);
      toast.success('Job posted successfully!');
      const newJob = response.data.data;
      navigate(`/customer/jobs/${newJob._id}`);
    } catch (err) {
      console.error(err);
      toast.error(err.response?.data?.message || 'Failed to post job.');
    } finally {
      setSubmitting(false);
    }
  };

  const defaultCenter = DEFAULT_MAP_CENTER;

  return (
    <PageWrapper
      title="Post a job"
      subtitle="Describe the work and receive live bids from verified professionals nearby."
      width="narrow"
    >
      <form onSubmit={handleSubmit} className="space-y-6">
        {/* Job details */}
        <section className="card">
          <div className="card-header">
            <div>
              <h2 className="card-title">1. Job details</h2>
              <p className="mt-0.5 text-xs text-gray-500">What do you need done?</p>
            </div>
          </div>
          <div className="card-body space-y-5">
            <div className="grid gap-5 sm:grid-cols-2">
              <div>
                <label htmlFor="job-service" className="label">Service category</label>
                <select id="job-service" value={service} onChange={(e) => setService(e.target.value)} className="input">
                  {categories.map((cat) => (
                    <option key={cat} value={cat.toLowerCase()}>{cat}</option>
                  ))}
                </select>
              </div>
              <div>
                <label htmlFor="job-urgency" className="label">When do you need it?</label>
                <select id="job-urgency" value={urgency} onChange={(e) => setUrgency(e.target.value)} className="input">
                  <option value="immediate">Immediately (within an hour)</option>
                  <option value="today">Today</option>
                  <option value="scheduled">Schedule for later</option>
                </select>
              </div>
            </div>

            {urgency === 'scheduled' && (
              <div>
                <label htmlFor="job-date" className="label">Preferred date & time</label>
                <input id="job-date" type="datetime-local" value={scheduledDate} onChange={(e) => setScheduledDate(e.target.value)} className="input sm:max-w-xs" required />
              </div>
            )}

            <div>
              <label htmlFor="job-desc" className="label">Description</label>
              <textarea
                id="job-desc"
                value={description}
                onChange={(e) => setDescription(e.target.value)}
                rows={4}
                className="input"
                placeholder="e.g. Kitchen sink is leaking from the pipe underneath. Need it fixed and the joint resealed."
                required
              />
              <p className="field-hint">Clear details help professionals send accurate bids.</p>
            </div>

            <div className="grid gap-5 sm:grid-cols-2">
              <div>
                <label htmlFor="job-budget" className="label">Your budget ({CURRENCY.symbol})</label>
                <div className="relative">
                  <span className="pointer-events-none absolute inset-y-0 left-0 flex items-center pl-3.5 text-sm text-gray-500">{CURRENCY.symbol}</span>
                  <input
                    id="job-budget"
                    type="number"
                    value={budget}
                    onChange={(e) => setBudget(e.target.value)}
                    className="input pl-11 tabular-nums"
                    placeholder="2500"
                    min="100"
                    required
                  />
                </div>
                <p className="field-hint">Professionals may bid above or below this.</p>
              </div>
              <div>
                <label htmlFor="job-image" className="label">Photo <span className="font-normal text-gray-400">(optional, max 8 MB)</span></label>
                <label
                  htmlFor="job-image"
                  className="flex cursor-pointer items-center gap-3 rounded-lg border border-dashed border-gray-300 px-3.5 py-2.5 text-sm text-gray-600 transition hover:border-brand-400 hover:bg-brand-50/40"
                >
                  <ImagePlus className="h-4 w-4 shrink-0 text-gray-400" />
                  <span className="truncate">{imageFile ? imageFile.name : 'Choose a photo of the issue'}</span>
                </label>
                <input
                  id="job-image"
                  type="file"
                  accept="image/png, image/jpeg, image/jpg"
                  onChange={(e) => {
                    const file = e.target.files[0];
                    if (file && file.size > 8 * 1024 * 1024) {
                      toast.error('Image must be less than 8MB');
                      e.target.value = '';
                      setImageFile(null);
                    } else {
                      setImageFile(file);
                    }
                  }}
                  className="sr-only"
                />
              </div>
            </div>
          </div>
        </section>

        {/* Location */}
        <section className="card">
          <div className="card-header">
            <div>
              <h2 className="card-title">2. Location</h2>
              <p className="mt-0.5 text-xs text-gray-500">Click the map or drag the pin to the exact service address.</p>
            </div>
            <button type="button" onClick={requestLocation} disabled={geoLoading} className="btn-secondary btn-sm shrink-0">
              {geoLoading ? <Loader2 className="h-3.5 w-3.5 animate-spin" /> : <LocateFixed className="h-3.5 w-3.5" />} Use my location
            </button>
          </div>
          <div className="card-body space-y-5">
            {geoError && <p className="rounded-lg bg-amber-50 px-3 py-2 text-xs text-amber-800">{String(geoError)} — you can still pick a point on the map.</p>}
            <div className="relative z-10 h-72 overflow-hidden rounded-lg border border-gray-200">
              <MapContainer center={position || defaultCenter} zoom={position ? 18 : 11} style={{ height: '100%', width: '100%' }}>
                <TileLayer
                  attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
                  url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
                />
                <MapEventsHandler position={position} setPosition={setPosition} onLocationSelected={handleLocationChange} />
              </MapContainer>
            </div>

            <div>
              <label htmlFor="job-address" className="label">Address</label>
              <div className="relative">
                <MapPin className="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-gray-400" />
                <input
                  id="job-address"
                  type="text"
                  value={fullAddress}
                  onChange={(e) => setFullAddress(e.target.value)}
                  className="input pl-9"
                  placeholder={geocodeLoading ? 'Finding address…' : 'House, street, area'}
                />
              </div>
            </div>
            <div className="grid gap-4 sm:grid-cols-3">
              <div>
                <label htmlFor="job-city" className="label">City</label>
                <input id="job-city" type="text" value={city} onChange={(e) => setCity(e.target.value)} className="input" required />
              </div>
              <div>
                <label htmlFor="job-state" className="label">Province / state</label>
                <input id="job-state" type="text" value={stateName} onChange={(e) => setStateName(e.target.value)} className="input" />
              </div>
              <div>
                <label htmlFor="job-postal" className="label">Postal code <span className="font-normal text-gray-400">(optional)</span></label>
                <input id="job-postal" type="text" value={pincode} onChange={(e) => setPincode(e.target.value)} className="input" />
              </div>
            </div>
          </div>
        </section>

        <div className="flex flex-col-reverse gap-3 sm:flex-row sm:justify-end">
          <button type="button" onClick={() => navigate(-1)} className="btn-secondary">Cancel</button>
          <button type="submit" disabled={submitting} className="btn-primary px-6">
            {submitting ? <><Loader2 className="h-4 w-4 animate-spin" /> Posting…</> : <><Send className="h-4 w-4" /> Post job & get bids</>}
          </button>
        </div>
      </form>
    </PageWrapper>
  );
};

export default PostJob;
