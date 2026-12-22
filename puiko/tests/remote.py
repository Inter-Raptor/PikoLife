from check import *
import subprocess
errors=[]
servercode=Path('../serveur/test.mjs').read_text().split('async function api')[0]+"""
import {createServer} from 'node:http'
const srv=createServer(async(req,res)=>{
 let body=''
 for await(const c of req)body+=c
 const response=await worker.fetch(new Request('http://127.0.0.1',{method:req.method,headers:req.headers,body:req.method==='POST'?body:undefined}),env)
 res.writeHead(response.status,Object.fromEntries(response.headers))
 res.end(await response.text())
}).listen(0,'127.0.0.1',()=>console.log(srv.address().port,env.INVITE))
"""
srv=subprocess.Popen(['node','--input-type=module','-e',servercode],cwd='../serveur',stdout=subprocess.PIPE,text=True)
try:
 port,invite=srv.stdout.readline().strip().split()
 src=Path('../web/Puiko-Plus.html').read_text()
 Path('local.html').write_text(src.replace('https://round-block-46c7.vivien-jardot.workers.dev','http://127.0.0.1:'+port))
 def register(q,i):
  q.on('pageerror',lambda e:errors.append(str(e)))
  q.goto(Path('local.html').absolute().as_uri())
  q.evaluate(f"candidate={i};beginName(true);finishName();networkP()")
  assert q.locator('#family input').count()==0
  q.locator('#family .hot').click(timeout=3000)
  q.wait_for_function('!!netP().code',timeout=4000)
  return q.evaluate('netP().code')
 a=register(p,9)
 q=b.new_page()
 bcode=register(q,5)
 p.evaluate("peer=>requestP('invite',{peer})",bcode)
 q.evaluate("peer=>requestP('accept',{peer})",a)
 p.reload()
 assert p.evaluate('netP().code')==a
 p.evaluate('syncP()')
 assert p.evaluate('netP().friends[0].code')==bcode
 p.evaluate("peer=>requestP('send',{peer,icon:'🎮',visit:true,text:'On joue ?'})",bcode)
 q.evaluate('syncP()')
 assert q.evaluate("inboxP()[0].visit.a===9&&inboxP()[0].text==='On joue ?'")
 q.evaluate('openMailP(inboxP()[0])')
 q.get_by_text('Recevoir la visite').click(timeout=2500)
 assert q.evaluate("visitor.remote&&visitor.d.name==='Onyx'")
 assert not errors,errors
 print('OK · visite et courrier entre deux navigateurs')
finally:
 srv.terminate()
 Path('local.html').unlink(missing_ok=True)
 b.close()
