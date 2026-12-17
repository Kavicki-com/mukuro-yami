import asyncio
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--allow-file-access-from-files'])
    for vw,vh,n in [(1440,720,'a'),(390,800,'b')]:
      pg=await b.new_page(viewport={'width':vw,'height':vh});errs=[];pg.on('pageerror',lambda e:errs.append(str(e)))
      await pg.goto('file:///home/claude/p3/site/index.html');await pg.wait_for_timeout(3000)
      await pg.click('#chsb');await pg.wait_for_timeout(300);await pg.hover('#start')
      await pg.screenshot(path=f'/tmp/t{n}.jpg',type='jpeg');print(errs[:2])
    await b.close()
asyncio.run(main())
