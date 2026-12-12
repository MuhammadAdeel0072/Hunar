/**
 * Reusable Register Form
 *
 * Props: role ('customer'|'provider'), onSuccess
 * Fields: name, email, phone (international, E.164), city, speciality (provider), password
 */
import React, { useState } from 'react';
import { Controller, useForm } from 'react-hook-form';
import { toast } from 'react-hot-toast';
import { Eye, EyeOff, Loader2 } from 'lucide-react';
import useAuthStore from '@store/auth/authStore.js';
import * as customerAuth from '@services/auth/customerAuth.service.js';
import * as providerAuth from '@services/auth/providerAuth.service.js';
import PhoneInput from '../common/PhoneInput.jsx';
import { isValidPhone } from '../../utils/phone.js';
import { PROVIDER_SPECIALITIES } from '../../utils/constants.js';
import { EXAMPLE_CITY } from '../../config/app.js';

export const RegisterForm = ({ role, onSuccess }) => {
  const [loading, setLoading] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const { setAuth } = useAuthStore();
  const {
    register,
    control,
    handleSubmit,
    formState: { errors },
  } = useForm({ defaultValues: { phone: '' } });

  const onSubmit = async (data) => {
    setLoading(true);
    try {
      let response;
      if (role === 'customer') {
        response = await customerAuth.register(data);
      } else {
        response = await providerAuth.register(data);
      }

      const { user, token } = response.data.data;
      setAuth(user, token);
      toast.success(response.data.message || 'Account created successfully!');
      if (onSuccess) onSuccess(user);
    } catch (error) {
      console.error(error);
      const errMsg = error.response?.data?.message || 'Registration failed. Please try again.';
      toast.error(errMsg);
    } finally {
      setLoading(false);
    }
  };

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="space-y-5" noValidate>
      <div>
        <label htmlFor="reg-name" className="label">Full name</label>
        <input
          id="reg-name"
          type="text"
          autoComplete="name"
          placeholder="e.g. Ayesha Khan"
          {...register('name', { required: 'Name is required' })}
          className={`input ${errors.name ? 'input-error' : ''}`}
        />
        {errors.name && <p className="field-error">{errors.name.message}</p>}
      </div>

      <div>
        <label htmlFor="reg-email" className="label">Email address</label>
        <input
          id="reg-email"
          type="email"
          autoComplete="email"
          placeholder="you@example.com"
          {...register('email', {
            required: 'Email is required',
            pattern: { value: /^\S+@\S+\.\S+$/i, message: 'Enter a valid email address' },
          })}
          className={`input ${errors.email ? 'input-error' : ''}`}
        />
        {errors.email && <p className="field-error">{errors.email.message}</p>}
      </div>

      <div>
        <label htmlFor="phone" className="label">Phone number</label>
        <Controller
          name="phone"
          control={control}
          rules={{
            required: 'Phone number is required',
            validate: (v) => isValidPhone(v) || 'Enter a valid phone number for the selected country',
          }}
          render={({ field }) => (
            <PhoneInput
              id="phone"
              value={field.value}
              onChange={field.onChange}
              onBlur={field.onBlur}
              error={errors.phone?.message}
            />
          )}
        />
        {errors.phone ? (
          <p className="field-error">{errors.phone.message}</p>
        ) : (
          <p className="field-hint">Choose your country code, then enter your number.</p>
        )}
      </div>

      <div className={`grid grid-cols-1 gap-5 ${role === 'provider' ? 'sm:grid-cols-2' : ''}`}>
        <div>
          <label htmlFor="reg-city" className="label">City</label>
          <input
            id="reg-city"
            type="text"
            autoComplete="address-level2"
            placeholder={EXAMPLE_CITY}
            {...register('city', { required: 'City is required' })}
            className={`input ${errors.city ? 'input-error' : ''}`}
          />
          {errors.city && <p className="field-error">{errors.city.message}</p>}
        </div>

        {role === 'provider' && (
          <div>
            <label htmlFor="reg-speciality" className="label">Speciality</label>
            <select
              id="reg-speciality"
              {...register('speciality', { required: 'Speciality is required' })}
              className={`input ${errors.speciality ? 'input-error' : ''}`}
            >
              <option value="">Select speciality</option>
              {PROVIDER_SPECIALITIES.map((spec) => (
                <option key={spec} value={spec.toLowerCase()}>
                  {spec}
                </option>
              ))}
            </select>
            {errors.speciality && <p className="field-error">{errors.speciality.message}</p>}
          </div>
        )}
      </div>

      <div>
        <label htmlFor="reg-password" className="label">Password</label>
        <div className="relative">
          <input
            id="reg-password"
            type={showPassword ? 'text' : 'password'}
            autoComplete="new-password"
            placeholder="At least 6 characters"
            {...register('password', {
              required: 'Password is required',
              minLength: { value: 6, message: 'Password must be at least 6 characters' },
            })}
            className={`input pr-10 ${errors.password ? 'input-error' : ''}`}
          />
          <button
            type="button"
            onClick={() => setShowPassword((s) => !s)}
            className="absolute inset-y-0 right-0 flex items-center px-3 text-gray-400 hover:text-gray-600"
            aria-label={showPassword ? 'Hide password' : 'Show password'}
          >
            {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
          </button>
        </div>
        {errors.password && <p className="field-error">{errors.password.message}</p>}
      </div>

      <button type="submit" disabled={loading} className="btn-primary w-full py-2.5">
        {loading ? (
          <Loader2 className="h-5 w-5 animate-spin" />
        ) : role === 'provider' ? (
          'Create professional account'
        ) : (
          'Create account'
        )}
      </button>
    </form>
  );
};

export default RegisterForm;
