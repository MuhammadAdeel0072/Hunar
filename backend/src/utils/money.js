/**
 * Currency formatting for user-facing API messages.
 * Configure with CURRENCY_SYMBOL (default "Rs").
 */
export const CURRENCY_SYMBOL = process.env.CURRENCY_SYMBOL || 'Rs';

export const formatMoney = (amount) =>
  `${CURRENCY_SYMBOL} ${Number(amount || 0).toLocaleString('en-US', { maximumFractionDigits: 2 })}`;

export default { formatMoney, CURRENCY_SYMBOL };
