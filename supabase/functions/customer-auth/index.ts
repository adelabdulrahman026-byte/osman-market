// Password setup/reset after a purpose-bound WhatsApp code. No passwords logged.
import {adminClient,corsHeaders,json,sha256,toWhatsApp} from '../_shared/utils.ts';
Deno.serve(async(req)=>{
 if(req.method==='OPTIONS')return new Response('ok',{headers:corsHeaders});
 if(req.method!=='POST')return json({ok:false,error:'method_not_allowed'},405);
 const raw=await req.text();
 if(raw.length>4096)return json({ok:false,error:'request_too_large'},413);
 let b;try{b=JSON.parse(raw);}catch(_){return json({ok:false,error:'invalid_json'},400);}
 if(!b||typeof b!=='object'||Array.isArray(b))return json({ok:false,error:'invalid_json'},400);
 const phone=String(b.phone??'').replace(/\D/g,''),purpose=String(b.purpose??'');
 if(!/^01[0125][0-9]{8}$/.test(phone)||!['signup','reset'].includes(purpose))return json({ok:false,error:'اكتب رقم موبايل مصري صحيح'},400);
 const admin=adminClient();
 if(b.action==='request'){
  const random=new Uint32Array(1);
  const bound=Math.floor(0x100000000/900000)*900000;
  do{crypto.getRandomValues(random);}while(random[0]>=bound);
  const code=String(100000+(random[0]%900000));
  const {error}=await admin.rpc('issue_customer_auth_code',{p_phone:phone,p_purpose:purpose,p_hash:await sha256(`customer-auth:${purpose}:${phone}:${code}`)});
  if(error)return json({ok:false,error:'استنى شوية قبل طلب كود جديد'},429);
  const token=Deno.env.get('WHATSAPP_PILOT_TOKEN');let sent=false;
  if(token)try{
   const base=Deno.env.get('WHATSAPP_PILOT_BASE_URL')??'https://api.whatsapppilot.com';
   const route=Deno.env.get('WHATSAPP_PILOT_SEND_PATH')??'/v1/messages/send';
   const r=await fetch(base+route,{signal:AbortSignal.timeout(10000),method:'POST',headers:{'Content-Type':'application/json',Authorization:`Bearer ${token}`},body:JSON.stringify({to:toWhatsApp(phone),type:'text',message:`كود ${purpose==='signup'?'إنشاء حساب':'استرجاع حساب'} عثمان ماركت: ${code}. صالح ٣ دقايق. متشاركهوش مع حد.`})});sent=r.ok;
  }catch(_){/* No provider payloads or secrets in logs. */}
  if(!sent)return json({ok:false,error:'إرسال واتساب مش متاح حاليًا. حاول لاحقًا'},502);
  return json({ok:true,expires_in:180});
 }
 if(b.action!=='confirm'||!/^\d{6}$/.test(String(b.code??''))||typeof b.password!=='string'||b.password.length<6||b.password.length>128)return json({ok:false,error:'كود من ٦ أرقام وكلمة مرور ٦ أحرف أو أرقام على الأقل مطلوبين'},400);
 const name=String(b.name??'').trim();if(purpose==='signup'&&(name.length<3||name.length>100))return json({ok:false,error:'اكتب اسمك الكامل'},400);
 const {data:valid,error:codeError}=await admin.rpc('consume_customer_auth_code',{p_phone:phone,p_purpose:purpose,p_hash:await sha256(`customer-auth:${purpose}:${phone}:${b.code}`)});
 if(codeError||valid!==true)return json({ok:false,error:'الكود غير صحيح أو انتهى. اطلب كود جديد'},400);
 const {data:profile,error:lookupError}=await admin.from('profiles').select('id,role').eq('phone',phone).maybeSingle();
 if(lookupError)return json({ok:false,error:'تعذر إتمام الطلب. اطلب كود جديد'},400);
 if(purpose==='signup'){
  if(profile)return json({ok:false,error:'الرقم له حساب بالفعل. استخدم تسجيل الدخول أو الاسترجاع'},409);
  const {data:created,error}=await admin.auth.admin.createUser({phone:'+'+toWhatsApp(phone),phone_confirm:true,password:b.password,user_metadata:{name,phone}});
  if(error||!created.user)return json({ok:false,error:'تعذر إنشاء الحساب. جرّب تسجيل الدخول أو الاسترجاع'},409);
  const {error:pError}=await admin.from('profiles').upsert({id:created.user.id,phone,name,role:'customer',whatsapp_verified:true});
  if(pError){await admin.auth.admin.deleteUser(created.user.id);return json({ok:false,error:'تعذر حفظ الحساب'},500);}
 }else{
  if(!profile||profile.role!=='customer')return json({ok:false,error:'تعذر استرجاع حساب عميل لهذا الرقم'},400);
  const {error}=await admin.auth.admin.updateUserById(profile.id,{password:b.password,phone:'+'+toWhatsApp(phone),phone_confirm:true});
  if(error)return json({ok:false,error:'تعذر تغيير كلمة المرور. اطلب كود جديد'},400);
  const {error:rError}=await admin.rpc('revoke_customer_sessions',{p_user:profile.id});
  if(rError)return json({ok:false,error:'اتغيرت كلمة المرور لكن تعذر إنهاء الجلسات القديمة. ادخل بالكلمة الجديدة وحاول الاسترجاع تاني'},500);
  await admin.rpc('clear_customer_login_failures',{p_user:profile.id});
 }
 return json({ok:true});
});
