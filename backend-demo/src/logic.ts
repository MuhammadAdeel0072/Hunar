import { createHmac, timingSafeEqual } from 'crypto';
export function verifyWebhook(raw: Buffer, signature: string|undefined, secret: string): boolean {
  if (!signature || !secret) return false;
  const expected = createHmac('sha512', secret).update(raw).digest('hex');
  const a = Buffer.from(expected); const b = Buffer.from(signature.trim().toLowerCase());
  return a.length === b.length && timingSafeEqual(a, b);
}
export const commissionPaisa = (agreedPkr:number, bps:number) =>
  agreedPkr<=0||bps<=0?0:Math.floor((agreedPkr*100*bps+5000)/10000);
export type Balances={availablePaisa:number;reservedPaisa:number};
export function reserve(b:Balances,amt:number):Balances{
  if(amt<0||b.availablePaisa<amt) throw new Error('insufficient-balance');
  return {availablePaisa:b.availablePaisa-amt,reservedPaisa:b.reservedPaisa+amt};}
export function deduct(b:Balances,amt:number):Balances{
  if(amt<0||b.reservedPaisa<amt) throw new Error('insufficient-reserved');
  return {availablePaisa:b.availablePaisa,reservedPaisa:b.reservedPaisa-amt};}
export function creditOnce(status:string){ return status==='pending_verification'||status==='pending'; }
export const ledgerId=(ref:string)=>`safepay_${ref.replace(/[^a-zA-Z0-9_-]/g,'_')}`;

/** Webhook -> funding binding: a signed webhook may credit ONLY
 * the funding request whose stored provider tracker matches the
 * webhook tracker, for the exact amount, still pending. A valid
 * signature for some other payment must never credit this one. */
export function webhookBindingOk(
  funding: {method?: string; status?: string; amountPaisa?: number;
            currency?: string; providerReference?: string} | null | undefined,
  tracker: string, amountPaisa: number): boolean {
  return !!funding
    && funding.method === 'safepay'
    && creditOnce(funding.status || '')
    && !!tracker
    && funding.providerReference === tracker
    && Number.isInteger(amountPaisa)
    && funding.amountPaisa === amountPaisa
    && funding.currency === 'PKR';
}
/** This demo must never run against production Safepay/Firebase
 * settings: refuse to start instead of silently switching. */
export function assertSandboxEnv(env: Record<string, string|undefined>): void {
  if (env.SAFEPAY_ENV === 'production' || env.NODE_ENV === 'production') {
    throw new Error('backend-demo is sandbox-only: production env refused');
  }
  const checkout = env.SAFEPAY_CHECKOUT_BASE || '';
  if (checkout && !checkout.startsWith('https://sandbox.')) {
    throw new Error('SAFEPAY_CHECKOUT_BASE must be a sandbox URL');
  }
}
/** CORS allowlist: explicit origins from CORS_ORIGINS, else local
 * dev origins only. Never reflect arbitrary origins. */
export function corsOrigins(env: Record<string, string|undefined>): string[] {
  const raw = (env.CORS_ORIGINS || '').split(',').map((o) => o.trim()).filter(Boolean);
  return raw.length ? raw : ['http://localhost:3000', 'http://127.0.0.1:3000'];
}
