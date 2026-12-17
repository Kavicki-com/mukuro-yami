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
    await pg.evaluate("__G.P.x=1350");await pg.wait_for_timeout(1200)
    await pg.keyboard.press('j');await pg.wait_for_timeout(120);await pg.screenshot(path='/tmp/nv0.jpg',type='jpeg')
    await pg.wait_for_timeout(900)
    await pg.evaluate("()=>{__G.G.dj=true;__G.P.inv=99;__G.P.x=1180;}");await pg.wait_for_timeout(300)
    await pg.keyboard.press('Space');await pg.wait_for_timeout(330);await pg.keyboard.press('Space');await pg.wait_for_timeout(250)
    await pg.screenshot(path='/tmp/nv1.jpg',type='jpeg');await pg.wait_for_timeout(1200)
    print('y',await pg.evaluate("__G.P.y"))
    await pg.evaluate("()=>{__G.P.x=1200;__G.P.y=700;__G.P.vy=0}");await pg.wait_for_timeout(600)
    await pg.screenshot(path='/tmp/nv2.jpg',type='jpeg')
    await pg.keyboard.press('e');await pg.wait_for_timeout(900);await pg.screenshot(path='/tmp/nv3.jpg',type='jpeg')
    await pg.keyboard.press('m');await pg.wait_for_timeout(400);await pg.screenshot(path='/tmp/nv4.jpg',type='jpeg')
    await pg.keyboard.press('z');await pg.wait_for_timeout(900);await pg.screenshot(path='/tmp/nv5.jpg',type='jpeg')
    await pg.keyboard.press('m');await pg.wait_for_timeout(300);await pg.screenshot(path='/tmp/nv6.jpg',type='jpeg')
    print(errs[:3]);await b.close()
asyncio.run(main())
