/**
 * Phone-number validation & normalisation (international).
 *
 * Uses libphonenumber-js metadata, so valid numbers from any country are
 * accepted and stored in E.164 format (e.g. +923001234567, +14155550123).
 * Numbers sent without a "+" country code are interpreted for DEFAULT_PHONE_COUNTRY
 * (Pakistan unless overridden by the env var of the same name).
 */

import { parsePhoneNumberFromString } from 'libphonenumber-js/max';

export const DEFAULT_PHONE_COUNTRY = process.env.DEFAULT_PHONE_COUNTRY || 'PK';

/**
 * normalizePhone(raw)
 * @returns {{ ok: true, value: string } | { ok: false, message: string }}
 *   value is '' when raw is empty (phone is optional at the model level).
 */
export const normalizePhone = (raw) => {
  if (raw === undefined || raw === null) return { ok: true, value: '' };
  const input = String(raw).trim();
  if (!input) return { ok: true, value: '' };

  if (input.length > 25 || !/^[+\d\s().-]+$/.test(input)) {
    return { ok: false, message: 'Phone number contains invalid characters' };
  }

  const parsed = input.startsWith('+')
    ? parsePhoneNumberFromString(input)
    : parsePhoneNumberFromString(input, DEFAULT_PHONE_COUNTRY);

  if (!parsed || !parsed.isValid()) {
    return {
      ok: false,
      message: 'Please enter a valid phone number including the country code (e.g. +92 300 1234567)',
    };
  }

  return { ok: true, value: parsed.number };
};

export default { normalizePhone, DEFAULT_PHONE_COUNTRY };
