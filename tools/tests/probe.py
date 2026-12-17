import asyncio
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--allow-file-access-from-files'])
    pg=await b.new_page(viewport={'width':1280,'height':720})
    await pg.goto('file:///home/claude/p3/site/index.html');await pg.wait_for_timeout(2500)
    await pg.click('#start');await pg.wait_for_timeout(800);await pg.click('#skip');await pg.wait_for_timeout(2500)
    await pg.evaluate("()=>{for(let i=0;i<20&&__G.DQ();i++)nextLine();}");await pg.wait_for_timeout(400)
    await pg.evaluate("()=>{__G.EN().forEach(e=>e.gone=true);__G.P.inv=99;__G.P.x=1200;__G.P.y=700;__G.P.vy=0}");await pg.wait_for_timeout(1000)
    await pg.screenshot(path='/tmp/p0.jpg',type='jpeg');print(await pg.evaluate("()=>document.elementsFromPoint(600,200).map(e=>e.tagName+'#'+e.id+'.'+e.className).join(' | ')"))
    await pg.evaluate("()=>{window.skyMirror=()=>{}}")
    await pg.wait_for_timeout(300);await pg.screenshot(path='/tmp/p1.jpg',type='jpeg')
    await b.close()
asyncio.run(main())
