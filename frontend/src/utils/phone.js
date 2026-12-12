/**
 * International phone-number helpers (libphonenumber-js).
 *
 * Numbers are stored in E.164 format (e.g. +923001234567). Validation uses the
 * per-country numbering plan, so any valid number from any country is accepted
 * while malformed input is rejected.
 */

import {
  getCountries,
  getCountryCallingCode,
  parsePhoneNumberFromString,
} from 'libphonenumber-js/max';
import { DEFAULT_COUNTRY } from '../config/app.js';

const regionNames =
  typeof Intl !== 'undefined' && Intl.DisplayNames
    ? new Intl.DisplayNames(['en'], { type: 'region' })
    : null;

const flagFor = (iso) =>
  iso.toUpperCase().replace(/./g, (c) => String.fromCodePoint(127397 + c.charCodeAt(0)));

/** Sorted list of { iso, name, dialCode, flag } with the default country first. */
export const COUNTRY_OPTIONS = (() => {
  const list = getCountries().map((iso) => ({
    iso,
    name: regionNames?.of(iso) || iso,
    dialCode: `+${getCountryCallingCode(iso)}`,
    flag: flagFor(iso),
  }));
  list.sort((a, b) => a.name.localeCompare(b.name));
  const idx = list.findIndex((c) => c.iso === DEFAULT_COUNTRY);
  if (idx > 0) list.unshift(list.splice(idx, 1)[0]);
  return list;
})();

/**
 * Split a stored phone value into { country, national } for editing.
 * Legacy numbers without a "+" prefix are kept as-is under the default country.
 */
export const splitPhone = (value) => {
  if (!value) return { country: DEFAULT_COUNTRY, national: '' };
  const parsed = parsePhoneNumberFromString(value);
  if (parsed?.country) return { country: parsed.country, national: parsed.nationalNumber };
  return { country: DEFAULT_COUNTRY, national: String(value).replace(/^\+/, '') };
};

/** Build E.164 from a country + national number. Returns '' when national is empty. */
export const toE164 = (country, national) => {
  const digits = String(national || '').replace(/[^\d]/g, '');
  if (!digits) return '';
  const parsed = parsePhoneNumberFromString(digits, country);
  return parsed ? parsed.number : `+${getCountryCallingCode(country)}${digits}`;
};

/** True when the number is valid for its country's numbering plan. */
export const isValidPhone = (value) => {
  if (!value) return false;
  const parsed = parsePhoneNumberFromString(value);
  return Boolean(parsed && parsed.isValid());
};

/** Example placeholder for the selected country, e.g. "300 1234567" for PK. */
export const PHONE_PLACEHOLDERS = { PK: '300 1234567', US: '201 555 0123', GB: '7400 123456', AE: '50 123 4567', SA: '50 123 4567' };

/** Human-readable international format for display. */
export const formatPhone = (value) => {
  if (!value) return '';
  const parsed = parsePhoneNumberFromString(value);
  return parsed ? parsed.formatInternational() : value;
};
