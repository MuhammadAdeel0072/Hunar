import { CanActivate, ExecutionContext, Injectable, UnauthorizedException, ForbiddenException, SetMetadata } from '@nestjs/common';
import { Reflector } from '@nestjs/core';
import { FirebaseService } from './firebase.service';
export const AdminOnly=()=>SetMetadata('adminOnly',true);
@Injectable() export class AuthGuard implements CanActivate{
  constructor(private fb:FirebaseService, private reflector:Reflector){}
  async canActivate(ctx:ExecutionContext){
    const req=ctx.switchToHttp().getRequest();
    const h=req.headers.authorization||'';
    if(!h.startsWith('Bearer ')) throw new UnauthorizedException('missing-token');
    try{ req.user=await this.fb.verify(h.slice(7)); }catch{ throw new UnauthorizedException('invalid-token'); }
    if(req.user.email_verified!==true) throw new ForbiddenException('email-not-verified');
    const adminOnly=this.reflector.get<boolean>('adminOnly',ctx.getHandler());
    const mods=req.user.adminModules||[];
    if(adminOnly && !(req.user.adminRole==='superAdmin'||mods.includes('payments')))
      throw new ForbiddenException('admin-required');
    return true;
  }
}
