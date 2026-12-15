import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
async function bootstrap(){
  const app=await NestFactory.create(AppModule,{rawBody:true});
  app.enableCors();
  await app.listen(Number(process.env.PORT||3000));
  console.log(`Hunar demo backend on ${process.env.PORT||3000} (sandbox only)`);
}
bootstrap();
