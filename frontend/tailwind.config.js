/** @type {import('tailwindcss').Config} */

/**
 * Hunar design tokens
 *
 * The codebase historically used `green-*` and `primary-*` as the "primary action"
 * colour. Both now map to the Hunar brand scale (a deep, calm emerald) so every
 * existing screen picks up the brand consistently.
 */
const brand = {
  50: '#effaf6',
  100: '#d8f2e8',
  150: '#c4ebdc',
  200: '#b0e3cf',
  300: '#7fcfb3',
  400: '#48b393',
  500: '#249678',
  600: '#167a62',
  700: '#126451',
  800: '#114f42',
  900: '#0f4137',
  950: '#062520',
};

const neutral = {
  50: '#f7f8fa',
  100: '#f1f3f6',
  150: '#eaedf1',
  200: '#e3e7ec',
  250: '#d9dee5',
  300: '#cfd5de',
  400: '#98a2b3',
  500: '#667085',
  600: '#475467',
  700: '#344054',
  800: '#1d2939',
  900: '#101828',
  950: '#0b111c',
};

export default {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  theme: {
    extend: {
      colors: {
        brand,
        primary: { DEFAULT: brand[600], ...brand },
        green: brand,
        gray: neutral,
        surface: '#ffffff',
        bg: neutral[50],
        border: neutral[200],
        muted: neutral[500],
        danger: '#d92d20',
        warning: '#dc6803',
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', '-apple-system', 'Segoe UI', 'sans-serif'],
      },
      fontWeight: {
        // Inter is loaded up to 700; heavier weights were being faux-bolded.
        extrabold: '700',
        black: '700',
      },
      boxShadow: {
        sm: '0 1px 2px 0 rgb(16 24 40 / 0.05)',
        DEFAULT: '0 1px 3px 0 rgb(16 24 40 / 0.08), 0 1px 2px -1px rgb(16 24 40 / 0.05)',
        md: '0 4px 8px -2px rgb(16 24 40 / 0.08), 0 2px 4px -2px rgb(16 24 40 / 0.04)',
        lg: '0 12px 16px -4px rgb(16 24 40 / 0.08), 0 4px 6px -2px rgb(16 24 40 / 0.03)',
        xl: '0 20px 24px -4px rgb(16 24 40 / 0.08), 0 8px 8px -4px rgb(16 24 40 / 0.03)',
        '2xl': '0 24px 48px -12px rgb(16 24 40 / 0.18)',
        card: '0 1px 2px 0 rgb(16 24 40 / 0.05)',
        'card-hover': '0 4px 8px -2px rgb(16 24 40 / 0.08), 0 2px 4px -2px rgb(16 24 40 / 0.04)',
        modal: '0 24px 48px -12px rgb(16 24 40 / 0.18)',
      },
      borderRadius: {
        DEFAULT: '0.5rem',
        md: '0.5rem',
        lg: '0.625rem',
        xl: '0.75rem',
        '2xl': '1rem',
        '3xl': '1.25rem',
      },
      keyframes: {
        'fade-in': { from: { opacity: 0 }, to: { opacity: 1 } },
        'slide-in-left': { from: { transform: 'translateX(-100%)' }, to: { transform: 'translateX(0)' } },
        'scale-in': { from: { opacity: 0, transform: 'scale(0.97)' }, to: { opacity: 1, transform: 'scale(1)' } },
      },
      animation: {
        'fade-in': 'fade-in 150ms ease-out',
        'slide-in-left': 'slide-in-left 200ms ease-out',
        'scale-in': 'scale-in 150ms ease-out',
      },
    },
  },
  plugins: [require('@tailwindcss/forms')],
};
