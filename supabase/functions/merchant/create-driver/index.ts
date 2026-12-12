import { adminClient,corsHeaders,json,requireMerchant } from '../../_shared/utils.ts';
Deno.serve(async(req)=>{
  if(req.method==='OPTIONS')return new Response('ok',{headers:corsHeaders});
  const guard=await requireMerchant(req);if(guard.error)return guard.error;
  const body=await req.json().catch(()=>({}));
  const name=String(body.name??'').trim();
  let phone=String(body.phone??'').replace(/\D/g,'');
  if(phone.startsWith('01'))phone='2'+phone;
  const password=body.password;
  const vehicle=String(body.vehicle_type??'');
  const model=String(body.vehicle_model??'').trim().slice(0,100),plate=String(body.plate_number??'').trim().slice(0,40),chassis=String(body.chassis_number??'').trim().slice(0,80);
  if(!['motorcycle','bicycle','foot'].includes(vehicle)||(vehicle==='motorcycle'&&(!model||!plate||!chassis)))return json({ok:false,error:'حدد نوع وسيلة التوصيل وكل بيانات الموتوسيكل'},400);
  if(name.length<3 || name.length>100 || !/^201[0125][0-9]{8}$/.test(phone) || typeof password!=='string' || password.length<12 || password.length>128){
    return json({ok:false,error:'اكتب الاسم ورقم مصري صحيح وكلمة مرور ١٢ حرف على الأقل'},400);
  }
  const admin=adminClient();
  // A new auth identity only. Never change an existing customer's role.
  const {data,error}=await admin.auth.admin.createUser({phone:'+'+phone,password,phone_confirm:true,user_metadata:{name,phone:'0'+phone.slice(2)}});
  if(error || !data.user)return json({ok:false,error:'مقدرناش نعمل الحساب. ممكن الرقم مستخدم بالفعل'},409);
  const id=data.user.id;
  const {error:profileError}=await admin.from('profiles').upsert({id,phone:'0'+phone.slice(2),name,role:'driver'});
  if(profileError){
    await admin.auth.admin.deleteUser(id);
    return json({ok:false,error:'إنشاء بيانات الكابتن فشل. الحساب لم يتم تفعيله'},400);
  }
  const {error:vehicleError}=await admin.from('driver_vehicles').insert({driver_id:id,vehicle_type:vehicle,model,plate_number:plate,chassis_number:chassis});
  if(vehicleError){await admin.auth.admin.deleteUser(id);return json({ok:false,error:'حفظ بيانات المركبة فشل، الحساب لم يتم تفعيله'},400);}
  return json({ok:true,id,phone:'+'+phone});
});
