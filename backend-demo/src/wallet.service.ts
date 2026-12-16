import { Injectable, BadRequestException, ConflictException, NotFoundException } from '@nestjs/common';
import { FirebaseService } from './firebase.service';
import { creditOnce, ledgerId, reserve, deduct, commissionPaisa, webhookBindingOk } from './logic';
import * as admin from 'firebase-admin';
@Injectable() export class WalletService{
  constructor(private fb:FirebaseService){}
  async creditSafepay(orderId:string,tracker:string,amountPaisa:number){
    const db=this.fb.db; const funding=db.collection('walletFundingRequests').doc(orderId);
    return db.runTransaction(async tx=>{
      const snap=await tx.get(funding); if(!snap.exists) throw new NotFoundException('funding-not-found');
      const f=snap.data()!;
      if(!creditOnce(f.status)) return {credited:false,duplicate:true};
      // Tracker binding: webhook tracker must equal the tracker
      // stored when this funding session was created.
      if(!webhookBindingOk(f,tracker,amountPaisa)) throw new BadRequestException('webhook-binding-mismatch');
      const ledgerRef=db.collection('walletTransactions').doc(ledgerId(orderId));
      if((await tx.get(ledgerRef)).exists) return {credited:false,duplicate:true};
      const wallet=db.collection('wallets').doc(f.workerId);
      const w=await tx.get(wallet); const avail=w.data()?.availablePaisa||0; const res=w.data()?.reservedPaisa||0;
      tx.set(wallet,{workerId:f.workerId,availablePaisa:avail+amountPaisa,reservedPaisa:res,updatedAt:admin.firestore.FieldValue.serverTimestamp()},{merge:true});
      tx.set(ledgerRef,{workerId:f.workerId,type:'safepay_topup',amountPaisa,currency:'PKR',status:'completed',reference:tracker,fundingRequestId:orderId,actorId:'backend',createdAt:admin.firestore.FieldValue.serverTimestamp()});
      tx.update(funding,{status:'approved',providerReference:tracker,reviewedAt:admin.firestore.FieldValue.serverTimestamp()});
      return {credited:true,duplicate:false};
    });
  }
  async bankDecision(id:string,approve:boolean,reason:string,reviewer:string){
    const db=this.fb.db; const ref=db.collection('walletFundingRequests').doc(id);
    return db.runTransaction(async tx=>{
      const s=await tx.get(ref); if(!s.exists) throw new NotFoundException('not-found');
      const f=s.data()!; if(f.method!=='bank_transfer'||f.status!=='pending') throw new ConflictException('not-pending');
      if(!approve&&!reason) throw new BadRequestException('reason-required');
      if(approve){const wref=db.collection('wallets').doc(f.workerId);const w=await tx.get(wref);
        tx.set(wref,{workerId:f.workerId,availablePaisa:(w.data()?.availablePaisa||0)+f.amountPaisa,reservedPaisa:w.data()?.reservedPaisa||0,updatedAt:admin.firestore.FieldValue.serverTimestamp()},{merge:true});
        tx.set(db.collection('walletTransactions').doc(`bank_${id}`),{workerId:f.workerId,type:'bank_topup',amountPaisa:f.amountPaisa,currency:'PKR',status:'completed',reference:f.reference,actorId:reviewer,createdAt:admin.firestore.FieldValue.serverTimestamp()});}
      tx.update(ref,{status:approve?'approved':'rejected',reason:reason||'',reviewerId:reviewer,reviewedAt:admin.firestore.FieldValue.serverTimestamp()});
      return {ok:true};
    });
  }
  async commission(bookingId:string,uid:string,action:'reserve'|'deduct'){
    const db=this.fb.db; const bref=db.collection('bookings').doc(bookingId);
    return db.runTransaction(async tx=>{
      const b=await tx.get(bref); if(!b.exists) throw new NotFoundException('booking-not-found');
      const bk=b.data()!; if(bk.workerId!==uid) throw new BadRequestException('not-owner');
      const settings=await tx.get(db.collection('settings').doc('system'));
      const bps=Math.min(5000,Math.max(0,settings.data()?.commissionBps??500));
      const amt=bk.commissionPaisa??commissionPaisa(bk.agreedPricePkr||bk.pricePkr||0,bps);
      const lid=`${bookingId}_${action==='reserve'?'commission_reserve':'commission_deduction'}`;
      const lref=db.collection('walletTransactions').doc(lid);
      if((await tx.get(lref)).exists) return {ok:true,duplicate:true,amountPaisa:amt};
      const wref=db.collection('wallets').doc(uid); const w=await tx.get(wref);
      const bal={availablePaisa:w.data()?.availablePaisa||0,reservedPaisa:w.data()?.reservedPaisa||0};
      const next=action==='reserve'?reserve(bal,amt):deduct(bal,amt);
      tx.set(wref,{workerId:uid,...next,updatedAt:admin.firestore.FieldValue.serverTimestamp()},{merge:true});
      tx.set(lref,{workerId:uid,type:action==='reserve'?'commission_reserve':'commission_deduction',amountPaisa:amt,currency:'PKR',status:'completed',reference:bookingId,actorId:'backend',createdAt:admin.firestore.FieldValue.serverTimestamp()});
      return {ok:true,duplicate:false,amountPaisa:amt};
    });
  }
}
