import asyncio
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--allow-file-access-from-files'])
    pg=await b.new_page(viewport={'width':1280,'height':720});errs=[]
    pg.on('pageerror',lambda e:errs.append(str(e)))
    await pg.goto('file:///home/claude/p3/site/index.html');await pg.wait_for_timeout(2500)
    await pg.click('#start');await pg.wait_for_timeout(800);await pg.click('#skip');await pg.wait_for_timeout(2500)
    await pg.evaluate("()=>{for(let i=0;i<20&&__G.DQ();i++)nextLine();}");await pg.wait_for_timeout(400)
    await pg.evaluate("()=>{__G.P.inv=99;__G.P.x=3900;__G.EN().forEach(e=>e.gone=true);}");await pg.wait_for_timeout(900)
    await pg.evaluate("()=>{const a=__G.mk('capanga',4300,'road');a.state='chase';const b=__G.mk('capanga',5600,'road');b.state='chase';window._a=a;window._b=b;}")
    await pg.wait_for_timeout(500);await pg.screenshot(path='/tmp/h0.jpg',type='jpeg')
    await pg.wait_for_timeout(1500);await pg.evaluate("()=>{_a.kb=-700;}");await pg.wait_for_timeout(250);await pg.screenshot(path='/tmp/h1.jpg',type='jpeg')
    print(await pg.evaluate("[_a.dead,_a.pit,_a.x,_a.hp]"))
    await pg.evaluate("()=>{__G.P.x=5700;_b.x=6050;_b.state='chase';}");await pg.wait_for_timeout(1400);await pg.screenshot(path='/tmp/h2.jpg',type='jpeg')
    print(await pg.evaluate("[_b.hp,_b.max,_b.x]"))
    await pg.evaluate("()=>{__G.P.x=4300;}");await pg.wait_for_timeout(500);await pg.screenshot(path='/tmp/h3.jpg',type='jpeg')
    await pg.evaluate("()=>{__G.enter(0,true);}");await pg.wait_for_timeout(5000)
    await pg.evaluate("()=>{const o=__G.OBS.find(o=>o.k==='hole'&&o.x0>__G.RX(0));__G.P.x=o.x0-200;}");await pg.wait_for_timeout(800);await pg.screenshot(path='/tmp/h4.jpg',type='jpeg')
    await pg.evaluate("()=>{__G.P.x=__G.RX(0)+__G.STEP*3+300}");await pg.wait_for_timeout(800);await pg.screenshot(path='/tmp/h5.jpg',type='jpeg')
    print(errs[:3]);await b.close()
asyncio.run(main())
