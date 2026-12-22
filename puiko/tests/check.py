from playwright.sync_api import sync_playwright
from pathlib import Path
w=sync_playwright().start()
b=w.chromium.launch(executable_path=__import__('os').getenv('CHROMIUM','/tmp/chromium'),args=['--no-sandbox','--disable-webgl'])
p=b.new_page(viewport={'width':480,'height':480})
p.on('pageerror',lambda e: print(e.message,e.stack[:420]))
def openpage(name):
 p.goto((Path('../web/Puiko-'+name+'.html').absolute()).as_uri())
 p.wait_for_timeout(480)
def shot(name):
 p.wait_for_timeout(250)
 p.screenshot(path='/tmp/'+name+'.png')
ev=p.evaluate
if __name__=='__main__':
 openpage('Classique')
 ev("candidate=4;draw()")
 shot('ad')
 ev("beginName(true);finishName()")
 shot('pet')
