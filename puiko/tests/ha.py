from check import *
import http.server, threading, functools,json
errors=[]
server=http.server.ThreadingHTTPServer(('127.0.0.1',0),functools.partial(http.server.SimpleHTTPRequestHandler,directory='../web'))
threading.Thread(target=server.serve_forever,daemon=True).start()
url='http://127.0.0.1:'+str(server.server_port)
state={}
def ws(params):
 e=params['edition']
 st=state.setdefault(e,{'rev':0,'data':{}})
 if 'changes' in params:
  if st['rev']!=params['revision']:return {'error':True}
  st['rev']+=1
  st['data'].update(params['changes'])
 return st if params['revision']!=st['rev'] else {'rev':st['rev']}
def screen(edition):
 q=b.new_page(viewport={'width':480,'height':560})
 q.on('pageerror',lambda e: errors.append(str(e)))
 q.expose_function('ws',ws)
 q.route('**/local/puiko/**',lambda r:r.fulfill(path='../web/'+r.request.url.split('?')[0].split('/')[-1],content_type='text/html'))
 q.goto(url+'/')
 q.add_script_tag(url=url+'/puiko-famille.js')
 q.evaluate("""edition=>{window.card=document.createElement('puiko-famille');document.body.replaceChildren(card);card.setConfig({edition});card.hass={callWS:async p=>{let r=await ws(p);if(r.error)throw {code:'conflict'};return r}}}""",edition)
 wait(q);return q
def wait(q):
 q.wait_for_timeout(950)
 q.frames[-1].wait_for_function("typeof familyP==='function'",timeout=3500)
for edition in ['plus','classic']:
 x=screen(edition)
 x.frames[-1].evaluate("candidate=8;beginName(true);finishName()")
 x.wait_for_timeout(450)
 y=screen(edition)
 assert y.frames[-1].evaluate("data.name==='Polo'")
 x.frames[-1].evaluate("newP()")
 wait(x)
 x.frames[-1].evaluate("candidate=5;beginName(true);finishName()")
 x.wait_for_timeout(450)
 y.evaluate("card.sync()")
 wait(y)
 print(y.frames[-1].evaluate("[data.name,members().map(x=>x.d.name)]"))
 assert y.frames[-1].evaluate("data.name==='Polo'&&members().length===2")
 assert not x.evaluate('Object.keys(localStorage).some(k=>k.includes(".pet."))')
 x.close();y.close()
assert not errors,errors
print('OK · sync')
server.shutdown()
b.close()
