// Customer phone+password login with a server-side lockout. Returns a session; no password is logged.
import {adminClient,corsHeaders,json,toWhatsApp} from '../_shared/utils.ts';
import {createClient} from 'npm:@supabase/supabase-js@2';
const BAD={ok:false,error:'الرقم أو كلمة المرور غير صحيحة'};
Deno.serve(async(req)=>{
 if(req.method==='OPTIONS')return new Response('ok',{headers:corsHeaders});
 if(req.method!=='POST')return json({ok:false,error:'method_not_allowed'},405);
 const raw=await req.text();
 if(raw.length>1024)return json({ok:false,error:'request_too_large'},413);
 let b;try{b=JSON.parse(raw);}catch(_){return json({ok:false,error:'invalid_json'},400);}
 if(!b||typeof b!=='object'||Array.isArray(b))return json({ok:false,error:'invalid_json'},400);
 const phone=String(b.phone??'').replace(/\D/g,''),password=typeof b.password==='string'?b.password:'';
 if(!/^01[0125][0-9]{8}$/.test(phone)||password.length<1||password.length>128)return json(BAD,400);
 const admin=adminClient();
 const {data:profile}=await admin.from('profiles').select('id,role').eq('phone',phone).maybeSingle();
 if(!profile||profile.role!=='customer')return json(BAD,401);
 const {data:lock}=await admin.rpc('customer_login_lock_seconds',{p_user:profile.id});
 if(typeof lock==='number'&&lock>0)return json({ok:false,error:'محاولات كتير غلط. جرّب بعد '+Math.ceil(lock/60)+' دقيقة أو استرجع كلمة المرور',locked_seconds:lock},429);
 const anon=createClient(Deno.env.get('SUPABASE_URL')!,Deno.env.get('SUPABASE_ANON_KEY')!,{auth:{persistSession:false,autoRefreshToken:false}});
 const {data,error}=await anon.auth.signInWithPassword({phone:'+'+toWhatsApp(phone),password});
 if(error||!data.session||data.user?.id!==profile.id){
  await admin.rpc('record_customer_login_failure',{p_user:profile.id});
  return json(BAD,401);
 }
 await admin.rpc('clear_customer_login_failures',{p_user:profile.id});
 return json({ok:true,access_token:data.session.access_token,refresh_token:data.session.refresh_token,expires_in:data.session.expires_in});
});
