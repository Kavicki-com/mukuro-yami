import asyncio,json
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome')
    pg=await b.new_page(viewport={'width':960,'height':540});errs=[];pg.on('pageerror',lambda e:errs.append(str(e)[:200]))
    await pg.goto('http://localhost:8765/game/index.html');await pg.wait_for_timeout(4000)
    ps=await pg.evaluate("__G.mvPassages().map(p=>[p.a,p.b])")
    bad=[]
    for a,bb in ps:
      for x,y in ((a,bb),(bb,a)):
        await pg.evaluate(f"__G.mvEnter('{y}','{x}')");await pg.wait_for_timeout(700)
        st=await pg.evaluate(f"(()=>{{const r=__G.MV.room;return {{room:r&&r.id,hp:__G.P.hp,dead:!!__G.P.dead,gy:Math.round(__G.P.y||0)}}}})()")
        if st['room']!=y or st['dead']: bad.append((x,y,st))
    print('passagens',len(ps),'ruins',len(bad),bad[:8]);print('errs',errs[:3]);await b.close()
asyncio.run(main())
