import { Injectable, BadRequestException } from '@nestjs/common';
@Injectable() export class SafepayService{
  private base=process.env.SAFEPAY_ENV==='production'?'https://api.getsafepay.com':'https://sandbox.api.getsafepay.com';
  async createSession(orderId:string,amountPaisa:number){
    const key=process.env.SAFEPAY_API_KEY, secret=process.env.SAFEPAY_SECRET_KEY;
    if(!key||!secret) throw new BadRequestException('safepay-not-configured');
    if(process.env.SAFEPAY_ENV==='production') throw new BadRequestException('production-disabled-in-demo');
    const r=await fetch(`${this.base}/order/payments/v3/`,{method:'POST',headers:{'Content-Type':'application/json','X-SFPY-MERCHANT-SECRET':secret},
      body:JSON.stringify({merchant_api_key:key,intent:'CYBERSOURCE',mode:'payment',currency:'PKR',amount:amountPaisa,metadata:{order_id:orderId}})});
    const data:any=await r.json().catch(()=>({}));
    const tracker=data?.data?.tracker?.token||data?.data?.token||data?.tracker;
    if(!r.ok||!tracker) throw new BadRequestException(`safepay-session-failed:${r.status}`);
    const checkoutBase=process.env.SAFEPAY_CHECKOUT_BASE||'https://sandbox.api.getsafepay.com/checkout/pay';
    return {tracker,checkoutUrl:`${checkoutBase}?tracker=${encodeURIComponent(tracker)}&env=sandbox&order_id=${encodeURIComponent(orderId)}`};
  }
  async status(tracker:string){
    const secret=process.env.SAFEPAY_SECRET_KEY; if(!secret) return {ended:false};
    const r=await fetch(`${this.base}/reporter/api/v1/payments/${encodeURIComponent(tracker)}`,{headers:{'X-SFPY-MERCHANT-SECRET':secret}});
    const data:any=await r.json().catch(()=>({}));
    const state=JSON.stringify(data);
    return {ended:state.includes('TRACKER_ENDED'),raw:data};
  }
}
