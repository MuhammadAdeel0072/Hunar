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
