/**
 * 404 Page
 */
import React from 'react';
import { Link } from 'react-router-dom';
import { ArrowLeft } from 'lucide-react';
import { Logo } from '../../components/brand/Logo.jsx';
import useAuthStore from '@store/auth/authStore.js';

const NotFound = () => {
  const { isAuthenticated, user } = useAuthStore();
  const home = isAuthenticated && user ? `/${user.role}/dashboard` : '/';

  return (
    <div className="flex min-h-screen flex-col bg-bg px-4 py-8 sm:px-6">
      <Link to="/" className="mx-auto"><Logo /></Link>
      <div className="mx-auto flex max-w-md flex-1 flex-col items-center justify-center text-center">
        <p className="text-sm font-semibold text-brand-700">404</p>
        <h1 className="mt-2 text-3xl font-semibold tracking-tight text-gray-900">Page not found</h1>
        <p className="mt-3 text-sm text-gray-500">The page you are looking for doesn't exist or has been moved.</p>
        <Link to={home} className="btn-primary mt-8">
          <ArrowLeft className="h-4 w-4" /> Back to {isAuthenticated ? 'dashboard' : 'home'}
        </Link>
      </div>
    </div>
  );
};

export default NotFound;
