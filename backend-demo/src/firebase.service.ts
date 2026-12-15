import { Injectable } from '@nestjs/common';
import * as admin from 'firebase-admin';
@Injectable() export class FirebaseService {
  readonly app: admin.app.App;
  constructor(){
    const credPath=process.env.GOOGLE_APPLICATION_CREDENTIALS;
    this.app=admin.apps.length?admin.app():admin.initializeApp({
      credential: credPath?admin.credential.cert(require(credPath)):admin.credential.applicationDefault(),
      projectId: process.env.FIREBASE_PROJECT_ID||'hunar-near-me-2026'});
  }
  get db(){return this.app.firestore();}
  async verify(token:string){return this.app.auth().verifyIdToken(token);}
}
