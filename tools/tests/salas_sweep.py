import asyncio,sys,json,subprocess
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome')
    pg=await b.new_page(viewport={'width':1280,'height':720});errs=[];pg.on('pageerror',lambda e:errs.append(str(e)[:200]))
    await pg.goto('http://localhost:8765/game/index.html');await pg.wait_for_timeout(4000)
    a=await pg.evaluate("(()=>{const a=__G.mvAudit();return {pass:a.passagens,viol:__G.MVROOMS.reduce((s,r)=>s+__G.mvLayout(r).viol,0),n:__G.MVROOMS.length,W:__G.MVROOMS.reduce((s,r)=>s+r.W,0),reg:[...Array(11).keys()].map(g=>__G.MVROOMS.filter(r=>r.reg===g).reduce((s,r)=>s+r.W,0))}})()")
    print('AUDIT',json.dumps(a))
    ids=await pg.evaluate("__G.MVROOMS.map(r=>r.id)")
    bad=[]
    for i in ids:
      n0=len(errs)
      await pg.evaluate(f"__G.mvEnter('{i}')");await pg.wait_for_timeout(250)
      st=await pg.evaluate("({x:__G.P.x,y:__G.P.y||0,hp:__G.P.hp,dead:!!__G.P.dead})")
      if len(errs)>n0 or st['dead']: bad.append((i,st,errs[n0:]))
    print('rooms',len(ids),'bad',len(bad),bad[:5]);print('errs',errs[:3])
    await b.close()
asyncio.run(main())
