const headers={'Access-Control-Allow-Origin':'*','Access-Control-Allow-Methods':'POST, OPTIONS','Access-Control-Allow-Headers':'Content-Type','Cache-Control':'no-store'}
const reply=(body,status=200)=>Response.json(body,{status,headers})
const fail=()=>reply({error:'refused'},403)
const hash=async s=>Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256',new TextEncoder().encode(s))),n=>n.toString(16).padStart(2,'0')).join('')
const letters='ABCDEFGHJKLMNPQRSTUVWXYZ23456789'
const code5=()=>Array.from(crypto.getRandomValues(new Uint8Array(5)),x=>letters[x%32]).join('')
const icons=['👋','❤️','😂','🎮','🎂','🎁','🌻','🤗','🏆','🍎','⚽','💩']
export default {
 async fetch(req,env){
 if(req.method==='OPTIONS')return new Response(null,{headers})
 if(req.method!=='POST'||!req.headers.get('content-type')?.startsWith('application/json')||Number(req.headers.get('content-length'))>4096)return fail()
 const sql=(q,...args)=>args.length?env.DB.prepare(q).bind(...args):env.DB.prepare(q)
 const rows=async(...p)=>(await sql(...p).all()).results
 try{
 const raw=await req.text()
 if(raw.length>2048)return fail()
 const {action,code,pet,secret,peer,icon,text,visit,last}=JSON.parse(raw)
 if(!/^[a-f0-9-]{64,72}$/.test(secret)||typeof secret!=='string')return fail()
 const digest=await hash(secret),at=Date.now(),minute=Math.floor(at/60000)
 async function allowed(k,n){
 const row=await sql('INSERT INTO limits VALUES(?,1,?) ON CONFLICT(bucket) DO UPDATE SET count=count+1 RETURNING count',k+':'+minute,at+120000).first()
 return row.count<=n
 }
 if(action==='register'){

 const {name,a,n}=pet
 if(typeof name!=='string'||!/^([\p{L}\p{M}0-9 ’'-]){1,16}$/u.test(name)||!Number.isInteger(a)||a<0||a>11||!Number.isInteger(n)||n<0||n>1e7)return fail()
 const existing=await sql('SELECT code FROM pets WHERE digest=?',digest).first()
 if(existing)return reply({code:existing.code})
 const ip=req.headers.get('CF-Connecting-IP')||'local'
 const bucket='new:'+await hash(minute+':'+ip)
 if(!await allowed(bucket,6)||!await allowed('signup',12))return reply({error:'slow_down'},429)
 await sql('DELETE FROM limits WHERE expires<?',at).run()
 for(let i=0;i<8;i++){
 const id=code5()
 if((await sql('INSERT OR IGNORE INTO pets VALUES(?,?,?,?,?)',id,digest,name,a,n).run()).meta.changes)return reply({code:id})
 }
 return fail()
 }
 if(typeof code!=='string'||!await sql('SELECT 1 FROM pets WHERE code=? AND digest=?',code,digest).first())return fail()
 if(action==='sync'){
 const friends=await rows("SELECT p.code,p.name FROM edges e JOIN pets p ON p.code=e.dst WHERE e.src=? AND status='ok'",code)
 const requests=await rows("SELECT src AS code FROM edges WHERE dst=? AND status='pending' LIMIT 50",code)
 const mail=await rows("SELECT m.id,m.sender,m.icon,m.text,m.visit,m.at,p.name,p.a,p.n FROM mail m JOIN pets p ON p.code=m.sender JOIN edges e ON e.src=m.dst AND e.dst=m.sender WHERE m.dst=? AND e.status='ok' ORDER BY m.id LIMIT 50",code)
 return reply({friends,requests,mail})
 }
 if(action==='ack'&&Number.isSafeInteger(last)){
 await sql('DELETE FROM mail WHERE dst=? AND id<=?',code,last).run();return reply({})
 }
 if(typeof peer!=='string'||!/^[A-Z2-9]{5}$/.test(peer)||peer===code||!await allowed(code,20))return fail()
 if(action==='invite'){
 if(!await allowed(code+'-invite',4))return fail()
 await sql("INSERT OR IGNORE INTO edges SELECT ?,?,'pending' WHERE EXISTS(SELECT 1 FROM pets WHERE code=?) AND NOT EXISTS(SELECT 1 FROM edges WHERE src=? AND dst=?)",code,peer,peer,peer,code).run()
 return reply({})
 }
 if(action==='accept'){
 await env.DB.batch([
 sql("UPDATE edges SET status='ok' WHERE src=? AND dst=? AND status='pending'",peer,code),
 sql("INSERT OR IGNORE INTO edges SELECT ?,?,'ok' WHERE EXISTS(SELECT 1 FROM edges WHERE src=? AND dst=? AND status='ok')",code,peer,peer,code)])
 return reply({})
 }
 if(action==='block'){
 await env.DB.batch([sql("INSERT OR REPLACE INTO edges VALUES(?,?,'blocked')",code,peer),sql("DELETE FROM edges WHERE src=? AND dst=? AND status!='blocked'",peer,code),sql('DELETE FROM mail WHERE (dst=? AND sender=?) OR (dst=? AND sender=?)',code,peer,peer,code)])
 return reply({})
 }
 if(action==='send'&&icons.includes(icon)&&typeof text==='string'&&Array.from(text).length<=100){
 const res=await sql("INSERT INTO mail(sender,dst,icon,text,visit,at) SELECT ?,?,?,?,?,? WHERE EXISTS(SELECT 1 FROM edges WHERE src=? AND dst=? AND status='ok') AND (SELECT COUNT(*) FROM mail WHERE dst=?)<100",code,peer,icon,text,visit?1:0,at,code,peer,peer).run()
 return res.meta.changes?reply({}):fail()
 }
 return fail()
 }catch{return fail()}
 },
 async scheduled(_,env){
 await env.DB.batch([env.DB.prepare('DELETE FROM limits WHERE expires<?').bind(Date.now()),env.DB.prepare('DELETE FROM mail WHERE at<?').bind(Date.now()-30*86400000)])
 }
}
