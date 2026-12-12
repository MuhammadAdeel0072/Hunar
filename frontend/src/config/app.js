/**
 * Hunar — application-wide configuration
 *
 * Branding, locale and market defaults live here so they can be changed in one place.
 * Currency and default country can be overridden per deployment through Vite env vars.
 */

export const APP_NAME = 'Hunar';
export const APP_TAGLINE = 'Skilled professionals, fair prices.';
export const APP_DESCRIPTION =
  'Hunar is a service marketplace that connects you with verified local professionals who compete for your job in real time.';

/** ISO 3166-1 alpha-2 country used to pre-select phone codes and map defaults. */
export const DEFAULT_COUNTRY = import.meta.env.VITE_DEFAULT_COUNTRY || 'PK';

/** Display currency. Change via VITE_CURRENCY_CODE / VITE_CURRENCY_SYMBOL. */
export const CURRENCY = {
  code: import.meta.env.VITE_CURRENCY_CODE || 'PKR',
  symbol: import.meta.env.VITE_CURRENCY_SYMBOL || 'Rs',
};

/** Locale used for number and date formatting. */
export const LOCALE = import.meta.env.VITE_LOCALE || 'en-GB';

/** Default map centre when the user's location is unavailable (Lahore, Pakistan). */
export const DEFAULT_MAP_CENTER = [31.5204, 74.3587];

/** Example city shown in form placeholders. */
export const EXAMPLE_CITY = 'Lahore';
