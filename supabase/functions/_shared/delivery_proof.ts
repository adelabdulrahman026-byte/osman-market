// Private driver proof, never a public URL or customer-visible selfie.
export async function validateProof(admin: any, driverId: string, orderId: string, kind: string, path: unknown): Promise<string | null> {
  if (typeof path !== 'string') return null;
  const folder = `${driverId}/${orderId}/${kind}`;
  if (!path.startsWith(`${folder}/`)) return null;
  const filename = path.slice(folder.length + 1);
  if (!/^[0-9]+\.(jpg|png|webp)$/.test(filename)) return null;
  const {data,error}=await admin.storage.from('delivery-proofs').list(folder,{search:filename,limit:5});
  if(error || !data?.some((item:any)=>item.name===filename)) return null;
  return path;
}
