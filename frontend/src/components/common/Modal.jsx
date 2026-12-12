/**
 * Reusable Modal
 *
 * Props: isOpen, onClose, title, subtitle, children, footer, size ('sm'|'md'|'lg'|'xl'), padded
 * Closes on Escape and backdrop click; locks body scroll while open.
 */
import React, { useEffect } from 'react';
import { X } from 'lucide-react';

const SIZES = { sm: 'max-w-md', md: 'max-w-lg', lg: 'max-w-2xl', xl: 'max-w-4xl' };

const Modal = ({ isOpen, onClose, title, subtitle, children, footer, size = 'md', padded = true }) => {
  useEffect(() => {
    if (!isOpen) return undefined;
    const onKey = (e) => e.key === 'Escape' && onClose?.();
    document.addEventListener('keydown', onKey);
    const prev = document.body.style.overflow;
    document.body.style.overflow = 'hidden';
    return () => {
      document.removeEventListener('keydown', onKey);
      document.body.style.overflow = prev;
    };
  }, [isOpen, onClose]);

  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 z-[60] flex items-end sm:items-center justify-center p-0 sm:p-4" role="dialog" aria-modal="true">
      <div className="absolute inset-0 bg-gray-950/40 backdrop-blur-[2px] animate-fade-in" onClick={onClose} />
      <div className={`relative flex w-full ${SIZES[size] || SIZES.md} max-h-[92vh] flex-col rounded-t-2xl sm:rounded-2xl bg-white shadow-modal animate-scale-in`}>
        {(title || onClose) && (
          <div className="flex items-start justify-between gap-4 border-b border-gray-200 px-5 sm:px-6 py-4">
            <div className="min-w-0">
              {title && <h2 className="text-base font-semibold text-gray-900">{title}</h2>}
              {subtitle && <p className="mt-0.5 text-sm text-gray-500 truncate">{subtitle}</p>}
            </div>
            {onClose && (
              <button onClick={onClose} className="icon-btn -mr-2 -mt-1" aria-label="Close">
                <X className="h-5 w-5" />
              </button>
            )}
          </div>
        )}
        <div className={`flex-1 overflow-y-auto ${padded ? 'px-5 sm:px-6 py-5' : ''}`}>{children}</div>
        {footer && (
          <div className="flex flex-col-reverse sm:flex-row sm:justify-end gap-2 border-t border-gray-200 bg-gray-50 px-5 sm:px-6 py-4 rounded-b-2xl">
            {footer}
          </div>
        )}
      </div>
    </div>
  );
};

export default Modal;
