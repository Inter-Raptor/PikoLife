import worker from './worker.mjs'
import {DatabaseSync} from 'node:sqlite'
import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'
const db=new DatabaseSync(':memory:')
db.exec(readFileSync(new URL('schema.sql',import.meta.url),'utf8'))
const env={INVITE:crypto.randomUUID(),DB:{
 prepare(q){
 const st=db.prepare(q)
 let args=[]
 return {bind(...a){args=a;return this},first:()=>st.get(...args),all:()=>({results:st.all(...args)}),run:()=>({meta:st.run(...args)})}
 },
 batch:xs=>xs.map(x=>x.run())
}}
async function api(user,action,params={},expected=200){
 const req=new Request('https://localhost',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({...user,action,...params})})
 const res=await worker.fetch(req,env);assert.equal(res.status,expected,action)
 return res.json()
}
const a={secret:crypto.randomUUID()+crypto.randomUUID()},b={secret:crypto.randomUUID()+crypto.randomUUID()}
for(const u of [a,b]){
 const pet={name:u===a?'Coco':'Nougat',a:4,n:12}

 u.code=(await api(u,'register',{pet})).code
 assert.equal((await api(u,'register',{pet})).code,u.code)
 assert.equal(u.code.length,5)
}
const m={icon:'❤️',peer:b.code,text:'a'.repeat(100),visit:true}
await api(a,'sync',{code:b.code},403)
await api(a,'send',m,403)
await api(a,'invite',{peer:b.code})
assert.equal((await api(b,'sync')).requests[0].code,a.code)
await api(b,'accept',{peer:a.code})
await api(a,'send',{...m,text:m.text+'a'},403)
await api(a,'send',m)
let letter=(await api(b,'sync')).mail[0]
assert.equal(letter.text,m.text)
assert.equal(letter.visit,1)
await api(b,'ack',{last:letter.id})
assert.equal((await api(b,'sync')).mail.length,0)
await api(b,'block',{peer:a.code})
await api(a,'send',m,403)
await worker.scheduled(null,env)
console.log('OK · serveur et SQLite')

for(let i=0;i<5;i++)await api({secret:crypto.randomUUID()+crypto.randomUUID()},'register',{pet:{name:'Coco',a:1,n:1}},i===4?429:200)
console.log('OK limites')
