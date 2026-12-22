"""Isolated test with the real storage handler and stubbed HA transport."""
import sys, types, runpy, asyncio
from pathlib import Path
from types import SimpleNamespace as NS
memory={}
class FakeStore:
 def __init__(self,hass,version,key,private=False):
  assert private
  self.key=key
 async def async_load(self):return memory.get(self.key)
 async def async_save(self,item):memory[self.key]=item
class Client:
 def __init__(self,user):self.user=NS(is_admin=False,id=user)
 def send_result(self,i,r):self.answer=r
 def send_error(self,i,code,msg):self.answer=code
for mod in ['homeassistant','homeassistant.components','homeassistant.helpers','homeassistant.helpers.storage']:
 sys.modules[mod]=types.ModuleType(mod)
sys.modules['homeassistant.helpers.storage'].Store=FakeStore
sys.modules['homeassistant.components'].websocket_api=NS(websocket_command=lambda spec:lambda fn:fn,async_response=lambda fn:fn,async_register_command=lambda h,fn:setattr(h,'fn',fn))
path=Path(__file__).resolve().parents[1]/'home-assistant/custom_components/puiko/__init__.py'
script=runpy.run_path(str(path))
async def run():
 h=NS()
 await script['async_setup'](h,script['CONFIG_SCHEMA']({'puiko':{'users':['a']}}))
 async def call(rev,changes=None,user='a'):
  c=Client(user);await h.fn(h,c,dict(id=1,edition='plus',revision=rev,changes=changes));return c.answer
 assert await call(-1,user='b')=='unauthorized'
 assert (await call(0,{'puiko.pet.a':'[10]'}))['rev']==1
 assert (await call(0,{'puiko.pet.b':'[10]'}))['rev']==2
 assert await call(0,{'puiko.pet.a':'[11]'})=='conflict'
 assert await call(2,{'puiko.net.a':'{"url":"http://bad.invalid"}'})=='invalid'
 assert await call(2,{'__proto__':'{}'})=='invalid'
 assert (await call(-1))['data']['puiko.pet.a']=='[10]'
 print('OK · authorization, storage and conflicts')
asyncio.run(run())
