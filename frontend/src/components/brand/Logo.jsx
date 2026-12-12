/**
 * Hunar brand mark + wordmark.
 *
 * Props:
 *  - size: 'sm' | 'md' | 'lg'
 *  - showText: render the "Hunar" wordmark next to the mark
 *  - inverted: light text for dark backgrounds
 */
import React from 'react';
import { APP_NAME } from '../../config/app.js';

const SIZES = {
  sm: { box: 'h-7 w-7', text: 'text-base' },
  md: { box: 'h-8 w-8', text: 'text-lg' },
  lg: { box: 'h-10 w-10', text: 'text-2xl' },
};

export const LogoMark = ({ className = 'h-8 w-8' }) => (
  <svg viewBox="0 0 32 32" className={className} aria-hidden="true">
    <rect width="32" height="32" rx="8" fill="#167a62" />
    <path d="M10 8.5h3.2v6.1h5.6V8.5H22v15h-3.2v-6.1h-5.6v6.1H10z" fill="#fff" />
    <circle cx="23.5" cy="8.5" r="2" fill="#7fcfb3" />
  </svg>
);

export const Logo = ({ size = 'md', showText = true, inverted = false, className = '' }) => {
  const s = SIZES[size] || SIZES.md;
  return (
    <span className={`inline-flex items-center gap-2.5 ${className}`}>
      <LogoMark className={`${s.box} shrink-0`} />
      {showText && (
        <span className={`${s.text} font-bold tracking-tight ${inverted ? 'text-white' : 'text-gray-900'}`}>
          {APP_NAME}
        </span>
      )}
    </span>
  );
};

export default Logo;
