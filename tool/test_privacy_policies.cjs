// Isolated SQL policy fixture, not a live Supabase integration test.
const {PGlite} = require('@electric-sql/pglite');
const fs = require('fs'), path = require('path'), assert = require('assert');
(async () => {
  const db = new PGlite();
  await db.exec(`
    create role anon; create role authenticated; create schema auth;
    create function auth.uid() returns uuid language sql as $$select nullif(current_setting('test.uid',true),'')::uuid$$;
    grant usage on schema auth to authenticated;
    create table profiles(id uuid primary key, name text, role text, points int not null default 0);
    create table orders(id uuid primary key, user_id uuid references profiles(id));
    insert into profiles values
      ('00000000-0000-4000-8000-000000000001','Customer','customer',0),
      ('00000000-0000-4000-8000-000000000002','Captain','driver',0),
      ('00000000-0000-4000-8000-000000000003','Merchant','merchant',0);
    alter table profiles enable row level security;
    create policy own_read on profiles for select to authenticated using(id=auth.uid());
    create policy own_update on profiles for update to authenticated using(id=auth.uid()) with check(id=auth.uid());
    grant all on profiles to anon,authenticated;
  `);
  const migration = (file) => fs.readFileSync(path.join(__dirname, '../supabase/migrations/', file), 'utf8');
  await db.exec(migration('20261123_profile_hardening.sql'));
  await db.exec(migration('20261123_driver_vehicles.sql'));
  await db.exec(`insert into driver_vehicles values('00000000-0000-4000-8000-000000000002','motorcycle','Model','Plate','Private-chassis');set test.uid='00000000-0000-4000-8000-000000000001';set role authenticated;`);
  await db.exec("update profiles set name='New name' where id=auth.uid()");
  let r = await db.query('select name from profiles');
  assert.equal(r.rows.length,1);assert.equal(r.rows[0].name,'New name');
  for(const statement of ["update profiles set role='merchant' where id=auth.uid()",'update profiles set points=1000 where id=auth.uid()',"insert into profiles values('00000000-0000-4000-8000-000000000004','Injected','merchant',0)",'delete from profiles where id=auth.uid()']){
    let denied=false;try{await db.exec(statement);}catch(_){denied=true;}assert(denied);
  }
  console.log('PASS customer can edit own name, not authority, points, insert or delete');
  for(const uid of ['00000000-0000-4000-8000-000000000001','00000000-0000-4000-8000-000000000002']){
    await db.exec(`set test.uid='${uid}'`);r=await db.query('select * from driver_vehicles');assert.equal(r.rows.length,0);
  }
  await db.exec("set test.uid='00000000-0000-4000-8000-000000000003'");
  r=await db.query('select chassis_number from driver_vehicles');assert.equal(r.rows.length,1);assert.equal(r.rows[0].chassis_number,'Private-chassis');
  let denied=false;try{await db.exec("update driver_vehicles set chassis_number='changed'");}catch(_){denied=true;}assert(denied);
  console.log('PASS vehicle roster visible only to merchant, writes denied to clients');
  await db.exec('reset role');
  r=await db.query("select column_name from information_schema.columns where table_schema='public' and table_name='orders'");
  assert(!r.rows.some(x=>x.column_name.includes('chassis')));
  console.log('PASS order table never receives chassis field');
  await db.close();
})().catch(e=>{console.error(e);process.exit(1)});
