import asyncio
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--allow-file-access-from-files'])
    pg=await b.new_page(viewport={'width':1280,'height':720})
    await pg.goto('file:///home/claude/p3/site/index.html');await pg.wait_for_timeout(2500)
    await pg.click('#start');await pg.wait_for_timeout(800);await pg.click('#skip');await pg.wait_for_timeout(2500)
    await pg.evaluate("()=>{for(let i=0;i<20&&__G.DQ();i++)nextLine();}");await pg.wait_for_timeout(400)
    await pg.evaluate("()=>{__G.G.dj=true;__G.P.inv=99;__G.P.x=600;__G.EN().forEach(e=>e.gone=true);window._mx=0;setInterval(()=>{_mx=Math.max(_mx,__G.P.y)},5)}");await pg.wait_for_timeout(500)
    for t in [200,300,380,450]:
      await pg.evaluate("_mx=0");await pg.keyboard.down('Space');await pg.wait_for_timeout(t);await pg.keyboard.up('Space');await pg.wait_for_timeout(20);await pg.keyboard.down('Space');await pg.wait_for_timeout(400);await pg.keyboard.up('Space');await pg.wait_for_timeout(1500)
      print(t,await pg.evaluate("_mx"))
    await pg.evaluate("_mx=0");await pg.keyboard.down('Space');await pg.wait_for_timeout(450);await pg.keyboard.up('Space');await pg.wait_for_timeout(1500);print('single',await pg.evaluate("_mx"))
    await b.close()
asyncio.run(main())
