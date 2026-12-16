import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import { assertSandboxEnv, corsOrigins } from './logic';
async function bootstrap(){
  assertSandboxEnv(process.env); // refuse production outright
  const app=await NestFactory.create(AppModule,{rawBody:true});
  app.enableCors({origin:corsOrigins(process.env),methods:['GET','POST'],allowedHeaders:['Content-Type','Authorization','x-sfpy-signature']});
  await app.listen(Number(process.env.PORT||3000));
  console.log(`Hunar demo backend on ${process.env.PORT||3000} (sandbox only)`);
}
bootstrap();
