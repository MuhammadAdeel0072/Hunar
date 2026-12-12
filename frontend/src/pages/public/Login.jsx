/**
 * Unified Login Page
 *
 * Responsibilities:
 *  - Role selector tabs: Customer | Provider | Admin
 *  - Customer: email/password & Google OAuth button
 *  - Provider: email/password only
 *  - Admin: email/password only (separate section)
 *  - On success: navigate to role's dashboard
 *  - Link to Register page
 */
import React, { useState, useEffect, useRef } from 'react';
import { useNavigate, useSearchParams, Link } from 'react-router-dom';
import { toast } from 'react-hot-toast';
import LoginForm from '../../components/auth/LoginForm.jsx';
import GoogleOAuthButton, { AuthDivider } from '../../components/auth/GoogleOAuthButton.jsx';
import AuthLayout from '../../components/auth/AuthLayout.jsx';
import { APP_NAME } from '../../config/app.js';
import RoleSelector from '../../components/auth/RoleSelector.jsx';
import Spinner from '../../components/common/Spinner.jsx';
import useAuthStore from '@store/auth/authStore.js';

const Login = () => {
  const [role, setRole] = useState('customer');
  const { isAuthenticated, user, setAuth } = useAuthStore();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();

  const oauthHandled = useRef(false);

  // Parse Google OAuth redirect tokens on mount
  useEffect(() => {
    if (oauthHandled.current) return;

    const token = searchParams.get('token');
    const userDataStr = searchParams.get('user');
    const error = searchParams.get('error');

    if (error) {
      oauthHandled.current = true;
      toast.error('Google authentication failed. Please try again.');
    } else if (token && userDataStr) {
      oauthHandled.current = true;
      try {
        const parsedUser = JSON.parse(userDataStr);
        setAuth(parsedUser, token);
        toast.success(`Welcome back, ${parsedUser.name}!`);
        navigate('/customer/dashboard', { replace: true });
      } catch (err) {
        console.error('Failed to parse Google OAuth user', err);
        toast.error('Authentication parsing error.');
      }
    }
  }, [searchParams, setAuth, navigate]);

  // Redirect to correct dashboard if already logged in
  useEffect(() => {
    if (isAuthenticated && user) {
      navigate(`/${user.role}/dashboard`, { replace: true });
    }
  }, [isAuthenticated, user, navigate]);

  const handleSuccess = (loggedInUser) => {
    navigate(`/${loggedInUser.role}/dashboard`, { replace: true });
  };

  // If we've a token in the URL, we are processing an OAuth login. Don't flash the login form.
  if (searchParams.get('token')) {
    return (
      <div className="min-h-screen flex flex-col justify-center items-center bg-bg">
        <Spinner size="lg" />
        <p className="mt-4 text-sm text-gray-500">Signing you in with Google…</p>
      </div>
    );
  }

  return (
    <AuthLayout
      title="Welcome back"
      subtitle={`Sign in to your ${APP_NAME} account to continue.`}
      footer={
        <>
          New to {APP_NAME}?{' '}
          <Link to="/register" className="font-semibold text-brand-700 hover:text-brand-800">
            Create an account
          </Link>
        </>
      }
    >
      <RoleSelector selectedRole={role} onChange={(selected) => setRole(selected)} roles={['customer', 'provider', 'admin']} />

      <LoginForm role={role} onSuccess={handleSuccess} />

      {role === 'customer' && (
        <>
          <AuthDivider />
          <GoogleOAuthButton />
        </>
      )}
    </AuthLayout>
  );
};

export default Login;
