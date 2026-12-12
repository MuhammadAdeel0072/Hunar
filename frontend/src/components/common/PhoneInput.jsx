/**
 * International phone input with a country-code selector.
 *
 * Props:
 *  - value: E.164 string (e.g. "+923001234567") or legacy local value
 *  - onChange(e164: string)
 *  - onBlur
 *  - error: string | undefined
 *  - id, disabled
 *
 * Pakistan is pre-selected (config DEFAULT_COUNTRY) but every country is available.
 */
import React, { useState } from 'react';
import { ChevronDown } from 'lucide-react';
import { COUNTRY_OPTIONS, PHONE_PLACEHOLDERS, splitPhone, toE164 } from '../../utils/phone.js';

export const PhoneInput = ({ value, onChange, onBlur, error, id = 'phone', disabled = false }) => {
  const initial = splitPhone(value);
  const [country, setCountry] = useState(initial.country);
  const [national, setNational] = useState(initial.national);

  const selected = COUNTRY_OPTIONS.find((c) => c.iso === country) || COUNTRY_OPTIONS[0];

  const emit = (nextCountry, nextNational) => onChange?.(toE164(nextCountry, nextNational));

  return (
    <div
      className={`flex w-full rounded-lg border bg-white shadow-sm transition-colors focus-within:ring-2 ${
        error
          ? 'border-red-400 focus-within:border-red-500 focus-within:ring-red-500/20'
          : 'border-gray-300 focus-within:border-brand-500 focus-within:ring-brand-500/30'
      } ${disabled ? 'bg-gray-50' : ''}`}
    >
      <div className="relative flex items-center border-r border-gray-200">
        <span className="pointer-events-none flex items-center gap-1.5 pl-3 pr-7 text-sm text-gray-700 whitespace-nowrap">
          <span aria-hidden="true">{selected.flag}</span>
          <span className="tabular-nums">{selected.dialCode}</span>
        </span>
        <ChevronDown className="pointer-events-none absolute right-2 h-3.5 w-3.5 text-gray-400" />
        <select
          aria-label="Country calling code"
          value={country}
          disabled={disabled}
          onChange={(e) => {
            setCountry(e.target.value);
            emit(e.target.value, national);
          }}
          className="absolute inset-0 w-full cursor-pointer opacity-0"
        >
          {COUNTRY_OPTIONS.map((c) => (
            <option key={c.iso} value={c.iso}>
              {c.name} ({c.dialCode})
            </option>
          ))}
        </select>
      </div>
      <input
        id={id}
        type="tel"
        inputMode="tel"
        autoComplete="tel-national"
        disabled={disabled}
        value={national}
        placeholder={PHONE_PLACEHOLDERS[country] || 'Phone number'}
        onChange={(e) => {
          const next = e.target.value.replace(/[^\d\s()-]/g, '');
          setNational(next);
          emit(country, next);
        }}
        onBlur={onBlur}
        aria-invalid={Boolean(error)}
        className="block w-full min-w-0 rounded-r-lg border-0 bg-transparent px-3 py-2.5 text-sm text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-0"
      />
    </div>
  );
};

export default PhoneInput;
