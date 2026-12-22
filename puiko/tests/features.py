from check import *
import json
err=[]
p.on("pageerror",lambda e:err.append(str(e)))
tags=['v14.0.0','v16.1.0','v18.0.0','v99.0.0-beta']
def mock(r):
 r.fulfill(json=[dict(tag_name=t,draft=i==1,prerelease=i==2) for i,t in enumerate(tags)],headers={'Access-Control-Allow-Origin':'*'})
p.route('https://api.github.com/**',mock)
for n in ('Classique','Plus'):
 openpage(n)
 ev("candidate=5;beginName(true);finishName()")
 ev("check13()")
 assert not ev("has13()")
 tags.append("v14.1.0")
 ev("checked13=Date.now()-3650000;attempt=0;checkWhenVisible()")
 p.wait_for_function('has13()',timeout=3500)
 ev('showNews()')
 assert ev("latest13==='14.1.0'&&!updateChip.hidden")
 shot('notice'+n)
 ev("updateChip.click()")
 p.get_by_text('Plus tard',exact=True).click(timeout=1500)
 assert ev("updateChip.hidden")
 ev("familyP();parentsP()")
 p.get_by_text('Activer le contrôle',exact=True).click(timeout=1500)
 for f in p.locator('.pinDialog input').all():f.fill('4321')
 p.locator('.pinDialog button').last.click(timeout=1500)
 p.wait_for_function('lockedP()',timeout=5000)
 ev("panel.close();page('settings',5);profileChoice()")
 assert ev("page10==='settings'&&document.querySelector('.pinDialog').open")
 p.locator('.pinDialog input').fill('4321')
 p.locator('.pinDialog button').last.click(timeout=1500)
 p.wait_for_function("page10==='reset'",timeout=5000)
 ev("page('');sessionStorage.clear();localStorage.removeItem('piko-check')")
 tags.pop()
 if n=='Plus':
  ev("composeP('ABCDE','Amigo',true)")
  assert ev("panel.querySelector('textarea').hidden")
  ev("panel.close();data.gen=2;start=0;playPlus(1);showNews()")
  assert ev("updateChip.hidden")
  shot('goal')
  ev('endGame()')
 for i in [1,2,3,0]:
  ev(f"changeLang13({i});familyP()")
  shot('lang'+n+str(i))
assert not err,err
print('OK alerts, PIN and languages')
b.close()
