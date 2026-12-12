/**
 * Reusable Login Form
 *
 * Props: role ('customer'|'provider'|'admin'), onSuccess
 * Uses React Hook Form, calls the appropriate auth service.
 */
import React, { useState } from 'react';
import { useForm } from 'react-hook-form';
import { toast } from 'react-hot-toast';
import { Eye, EyeOff, Loader2 } from 'lucide-react';
import useAuthStore from '@store/auth/authStore.js';
import * as customerAuth from '@services/auth/customerAuth.service.js';
import * as providerAuth from '@services/auth/providerAuth.service.js';
import * as adminAuth from '@services/auth/adminAuth.service.js';

const ROLE_LABEL = { customer: 'customer', provider: 'professional', admin: 'admin' };

export const LoginForm = ({ role, onSuccess }) => {
  const [loading, setLoading] = useState(false);
  const [showPassword, setShowPassword] = useState(false);
  const { setAuth } = useAuthStore();
  const {
    register,
    handleSubmit,
    formState: { errors },
  } = useForm();

  const onSubmit = async (data) => {
    setLoading(true);
    try {
      let response;
      if (role === 'customer') {
        response = await customerAuth.login(data);
      } else if (role === 'provider') {
        response = await providerAuth.login(data);
      } else {
        response = await adminAuth.login(data);
      }

      const { user, token } = response.data.data;
      setAuth(user, token);
      toast.success(response.data.message || 'Logged in successfully!');
      if (onSuccess) onSuccess(user);
    } catch (error) {
      console.error(error);
      const errMsg = error.response?.data?.message || 'Login failed. Please check your credentials.';
      toast.error(errMsg);
    } finally {
      setLoading(false);
    }
  };

  return (
    <form onSubmit={handleSubmit(onSubmit)} className="space-y-5" noValidate>
      <div>
        <label htmlFor="login-email" className="label">Email address</label>
        <input
          id="login-email"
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
        <label htmlFor="login-password" className="label">Password</label>
        <div className="relative">
          <input
            id="login-password"
            type={showPassword ? 'text' : 'password'}
            autoComplete="current-password"
            placeholder="Enter your password"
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
        {loading ? <Loader2 className="h-5 w-5 animate-spin" /> : `Sign in as ${ROLE_LABEL[role] || role}`}
      </button>
    </form>
  );
};

export default LoginForm;
