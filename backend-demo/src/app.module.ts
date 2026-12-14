import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AuthGuard } from './auth.guard';
import { FirebaseService } from './firebase.service';
import { SafepayService } from './safepay.service';
import { WalletService } from './wallet.service';
@Module({controllers:[AppController],providers:[FirebaseService,SafepayService,WalletService,AuthGuard]})
export class AppModule{}
