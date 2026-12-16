import { createHmac } from 'crypto';
import { verifyWebhook, commissionPaisa, reserve, deduct, creditOnce, webhookBindingOk, assertSandboxEnv, corsOrigins } from '../src/logic';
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

test('webhook tracker binding',()=>{
  const f={method:'safepay',status:'pending_verification',amountPaisa:50000,currency:'PKR',providerReference:'trk_1'};
  expect(webhookBindingOk(f,'trk_1',50000)).toBe(true);
  expect(webhookBindingOk(f,'trk_other',50000)).toBe(false);
  expect(webhookBindingOk(f,'trk_1',1)).toBe(false);
  expect(webhookBindingOk({...f,status:'approved'},'trk_1',50000)).toBe(false);
  expect(webhookBindingOk(null,'trk_1',50000)).toBe(false);
});
test('production guard + CORS allowlist',()=>{
  expect(()=>assertSandboxEnv({SAFEPAY_ENV:'production'})).toThrow('sandbox-only');
  expect(()=>assertSandboxEnv({NODE_ENV:'production'})).toThrow('sandbox-only');
  expect(()=>assertSandboxEnv({SAFEPAY_CHECKOUT_BASE:'https://api.getsafepay.com/checkout'})).toThrow('sandbox');
  expect(()=>assertSandboxEnv({SAFEPAY_ENV:'sandbox'})).not.toThrow();
  expect(corsOrigins({})).toEqual(['http://localhost:3000','http://127.0.0.1:3000']);
  expect(corsOrigins({CORS_ORIGINS:'https://a.example, https://b.example'})).toEqual(['https://a.example','https://b.example']);
});
