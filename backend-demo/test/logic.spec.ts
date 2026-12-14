import { createHmac } from 'crypto';
import { verifyWebhook, commissionPaisa, reserve, deduct, creditOnce } from '../src/logic';
test('webhook HMAC verify',()=>{
  const raw=Buffer.from('{"type":"payment.succeeded"}');
  const sig=createHmac('sha512','secret').update(raw).digest('hex');
  expect(verifyWebhook(raw,sig,'secret')).toBe(true);
  expect(verifyWebhook(raw,'bad','secret')).toBe(false);
});
test('commission + balances',()=>{
  expect(commissionPaisa(1000,500)).toBe(5000);
  expect(reserve({availablePaisa:6000,reservedPaisa:0},5000)).toEqual({availablePaisa:1000,reservedPaisa:5000});
  expect(()=>reserve({availablePaisa:1,reservedPaisa:0},5000)).toThrow('insufficient-balance');
  expect(deduct({availablePaisa:1000,reservedPaisa:5000},5000).reservedPaisa).toBe(0);
});
test('idempotency gate',()=>{expect(creditOnce('pending_verification')).toBe(true);expect(creditOnce('approved')).toBe(false);});
