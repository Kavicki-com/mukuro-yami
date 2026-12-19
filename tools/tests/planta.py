import asyncio,sys,json
from playwright.async_api import async_playwright
REG=int(sys.argv[1])
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome')
    pg=await b.new_page(viewport={'width':1920,'height':1080});errs=[];pg.on('pageerror',lambda e:errs.append(str(e)[:200]))
    await pg.goto('http://localhost:8765/game/index.html');await pg.wait_for_timeout(5000)
    ids=await pg.evaluate(f"__G.MVROOMS.filter(r=>r.reg==={REG}).map(r=>r.id)")
    await pg.evaluate(f"__G.startAtRoom('{ids[0]}')");await pg.wait_for_timeout(2500)
    for i in range(30):
      if not await pg.evaluate("!!__G.DQ()"):break
      await pg.keyboard.press('Enter');await pg.wait_for_timeout(120)
    await pg.add_style_tag(content="#hud,.tip,#card,#tip,#toast,#touch,#bub,.bubble{display:none!important}")
    for rid in ids:
      W=await pg.evaluate(f"(()=>{{__G.mvEnter('{rid}');return __G.mvRoom('{rid}').W}})()")
      SEG=2100;n=max(1,-(-W//SEG));
      for k in range(n):
        await pg.evaluate(f"""(()=>{{const G=__G.G;G.bp=1;const r=__G.mvRoom('{rid}');__G.EN().forEach(e=>e.hide=1);
          const w=Math.min({SEG},r.W),x0=r.ox+Math.min({k}*{SEG},r.W-w),vh=r.top-r.E+320,z=Math.min(1536/(w+200),864/vh);
          __G.P.x=x0+150;__G.P.y=r.E;__G.HO.x=x0+60;G.bpCam={{x:x0+w/2,y:__G.GY-(r.E+r.top)/2-20,z}};}})()""")
        await pg.wait_for_timeout(1500)
        await pg.screenshot(path=f'/home/claude/t/bp_{rid}_{k+1}.jpg',type='jpeg',quality=82)
    print(ids,'errs',errs[:3]);await b.close()
asyncio.run(main())
