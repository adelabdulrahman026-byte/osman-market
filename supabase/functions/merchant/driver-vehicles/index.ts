import {adminClient,corsHeaders,json,requireMerchant} from '../../_shared/utils.ts';
Deno.serve(async(req)=>{
 if(req.method==='OPTIONS')return new Response('ok',{headers:corsHeaders});
 const guard=await requireMerchant(req);if(guard.error)return guard.error;
 const admin=adminClient();
 const {data:vehicles,error}=await admin.from('driver_vehicles').select('*').limit(200);
 if(error)return json({ok:false,error:error.message},400);
 const ids=(vehicles??[]).map(v=>v.driver_id);
 const {data:profiles,error:profileError}=ids.length?await admin.from('profiles').select('id,name,phone').in('id',ids):{data:[],error:null};
 if(profileError)return json({ok:false,error:"تعذر تحميل بيانات الكباتن"},500);
 const byId=new Map((profiles??[]).map(p=>[p.id,p]));
 return json({ok:true,drivers:(vehicles??[]).map(v=>({...v,name:byId.get(v.driver_id)?.name??'',phone:byId.get(v.driver_id)?.phone??''}))});
});
