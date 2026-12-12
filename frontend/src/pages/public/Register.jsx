/**
 * Unified Register Page
 *
 * Responsibilities:
 *  - Role selector: Customer | Professional (provider)
 *  - Customer: name, email, phone, city, password + Google OAuth option
 *  - Provider: name, email, phone, city, speciality, password
 *  - Admin registration NOT available publicly
 *  - On success: auto-login and navigate to dashboard
 */
import React, { useState, useEffect } from 'react';
import { useNavigate, Link, useSearchParams } from 'react-router-dom';
import RegisterForm from '../../components/auth/RegisterForm.jsx';
import GoogleOAuthButton, { AuthDivider } from '../../components/auth/GoogleOAuthButton.jsx';
import RoleSelector from '../../components/auth/RoleSelector.jsx';
import AuthLayout from '../../components/auth/AuthLayout.jsx';
import useAuthStore from '@store/auth/authStore.js';
import { APP_NAME } from '../../config/app.js';

const Register = () => {
  const [searchParams] = useSearchParams();
  const [role, setRole] = useState(searchParams.get('role') === 'provider' ? 'provider' : 'customer');
  const { isAuthenticated, user } = useAuthStore();
  const navigate = useNavigate();

  // Redirect to correct dashboard if already logged in
  useEffect(() => {
    if (isAuthenticated && user) {
      navigate(`/${user.role}/dashboard`, { replace: true });
    }
  }, [isAuthenticated, user, navigate]);

  const handleSuccess = (registeredUser) => {
    navigate(`/${registeredUser.role}/dashboard`, { replace: true });
  };

  return (
    <AuthLayout
      title={role === 'provider' ? 'Join as a professional' : 'Create your account'}
      subtitle={
        role === 'provider'
          ? 'Find local customers, bid on jobs and get paid securely.'
          : `Post jobs and hire trusted professionals on ${APP_NAME}.`
      }
      footer={
        <>
          Already have an account?{' '}
          <Link to="/login" className="font-semibold text-brand-700 hover:text-brand-800">
            Sign in
          </Link>
        </>
      }
    >
      <RoleSelector selectedRole={role} onChange={(selected) => setRole(selected)} roles={['customer', 'provider']} />

      {/* key forces a fresh form per role so validation state doesn't leak between roles */}
      <RegisterForm key={role} role={role} onSuccess={handleSuccess} />

      {role === 'customer' && (
        <>
          <AuthDivider />
          <GoogleOAuthButton />
        </>
      )}
    </AuthLayout>
  );
};

export default Register;
