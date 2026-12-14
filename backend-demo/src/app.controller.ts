import { Body, Controller, Get, Headers, Param, Post, Req, UseGuards, BadRequestException, UnauthorizedException } from '@nestjs/common';
import { AuthGuard, AdminOnly } from './auth.guard';
import { FirebaseService } from './firebase.service';
import { SafepayService } from './safepay.service';
import { WalletService } from './wallet.service';
import { verifyWebhook } from './logic';
import * as admin from 'firebase-admin';
@Controller() export class AppController{
  constructor(private fb:FirebaseService,private safepay:SafepayService,private wallet:WalletService){}
  @Get('health') health(){return {ok:true,env:process.env.SAFEPAY_ENV||'sandbox',demo:true};}
  @UseGuards(AuthGuard) @Post('v1/wallet/topup/safepay/session')
  async session(@Req() req:any,@Body() body:any){
    const amountPaisa=Number(body.amountPaisa);
    if(!Number.isInteger(amountPaisa)||amountPaisa<100||amountPaisa>10000000) throw new BadRequestException('invalid-amount');
    const orderId=`sfpy_${req.user.uid}_${Date.now()}`;
    await this.fb.db.collection('walletFundingRequests').doc(orderId).set({workerId:req.user.uid,method:'safepay',amountPaisa,currency:'PKR',reference:orderId,status:'pending_verification',createdAt:admin.firestore.FieldValue.serverTimestamp()});
    const s=await this.safepay.createSession(orderId,amountPaisa);
    await this.fb.db.collection('walletFundingRequests').doc(orderId).update({providerReference:s.tracker});
    return {orderId,...s};
  }
  @Post('v1/webhooks/safepay')
  async webhook(@Req() req:any,@Headers('x-sfpy-signature') sig:string){
    const raw:Buffer=req.rawBody||Buffer.from(JSON.stringify(req.body||{}));
    if(!verifyWebhook(raw,sig,process.env.SAFEPAY_WEBHOOK_SECRET||'')) throw new UnauthorizedException('bad-signature');
    const event=JSON.parse(raw.toString());
    const type=event.type||event.event||'';
    const d=event.data||event;
    const tracker=d.tracker||d.token||d.payment?.tracker;
    const orderId=d.metadata?.order_id||d.order_id||d.orderId;
    const amountPaisa=Number(d.amount||d.payment?.amount);
    if(type.includes('payment.succeeded')||type==='payment.succeeded'){
      if(!tracker||!orderId||!amountPaisa) throw new BadRequestException('missing-fields');
      const st=await this.safepay.status(tracker);
      if(!st.ended) return {ok:true,pending:true};
      return this.wallet.creditSafepay(orderId,tracker,amountPaisa);
    }
    return {ok:true,ignored:type};
  }
  @UseGuards(AuthGuard) @AdminOnly() @Post('v1/admin/bank-transfers/:id/approve')
  approve(@Req() req:any,@Param('id') id:string){return this.wallet.bankDecision(id,true,'',req.user.uid);}
  @UseGuards(AuthGuard) @AdminOnly() @Post('v1/admin/bank-transfers/:id/reject')
  reject(@Req() req:any,@Param('id') id:string,@Body() b:any){return this.wallet.bankDecision(id,false,b.reason||'',req.user.uid);}
  @UseGuards(AuthGuard) @Post('v1/bookings/:id/commission/reserve')
  reserve(@Req() req:any,@Param('id') id:string){return this.wallet.commission(id,req.user.uid,'reserve');}
  @UseGuards(AuthGuard) @Post('v1/bookings/:id/commission/deduct')
  deduct(@Req() req:any,@Param('id') id:string){return this.wallet.commission(id,req.user.uid,'deduct');}
}
