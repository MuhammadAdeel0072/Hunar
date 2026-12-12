/**
 * User avatar — image when available, otherwise initials on a soft brand tint.
 */
import React from 'react';
import { getInitials } from '../../utils/formatters.js';

const SIZES = {
  xs: 'h-6 w-6 text-[10px]',
  sm: 'h-8 w-8 text-xs',
  md: 'h-10 w-10 text-sm',
  lg: 'h-14 w-14 text-lg',
  xl: 'h-20 w-20 text-2xl',
};

const Avatar = ({ name, src, size = 'md', className = '' }) => {
  const s = SIZES[size] || SIZES.md;
  if (src) {
    return <img src={src} alt={name || 'Avatar'} className={`${s} shrink-0 rounded-full object-cover ring-1 ring-gray-200 ${className}`} />;
  }
  return (
    <span className={`${s} shrink-0 inline-flex items-center justify-center rounded-full bg-brand-50 font-semibold text-brand-700 ring-1 ring-brand-100 ${className}`}>
      {getInitials(name)}
    </span>
  );
};

export default Avatar;
