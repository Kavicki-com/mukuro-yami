import asyncio
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--allow-file-access-from-files'])
    pg=await b.new_page(viewport={'width':1280,'height':720});errs=[]
    pg.on('pageerror',lambda e:errs.append(str(e)))
    await pg.add_init_script("""window._pad={id:'Pro Controller',mapping:'standard',connected:true,axes:[0,0,0,0],buttons:Array.from({length:18},()=>({pressed:false,value:0}))};navigator.getGamepads=()=>[window._pad];window._btn=(i,v)=>{_pad.buttons[i]={pressed:v,value:v?1:0}};""")
    await pg.goto('file:///home/claude/p3/site/index.html');await pg.wait_for_timeout(3000)
    await pg.evaluate("_btn(0,true)");await pg.wait_for_timeout(100);await pg.evaluate("_btn(0,false)");await pg.wait_for_timeout(1500)
    await pg.evaluate("_btn(0,true)");await pg.wait_for_timeout(100);await pg.evaluate("_btn(0,false)");await pg.wait_for_timeout(2500)
    print('state',await pg.evaluate("__G.G.state"),'dq',await pg.evaluate("!!__G.DQ()"))
    for i in range(25):
      if not await pg.evaluate("!!__G.DQ()"):break
      await pg.evaluate("_btn(2,true)");await pg.wait_for_timeout(60);await pg.evaluate("_btn(2,false)");await pg.wait_for_timeout(120)
    x0=await pg.evaluate("__G.P.x");await pg.evaluate("_pad.axes[0]=1");await pg.wait_for_timeout(800);await pg.evaluate("_pad.axes[0]=0")
    print('moved',x0,await pg.evaluate("__G.P.x"))
    await pg.evaluate("_btn(2,true)");await pg.wait_for_timeout(50);print('atk',await pg.evaluate("!!__G.P.atk"));await pg.evaluate("_btn(2,false)")
    await pg.wait_for_timeout(500);await pg.evaluate("_btn(8,true)");await pg.wait_for_timeout(80);await pg.evaluate("_btn(8,false)");await pg.wait_for_timeout(200);print('map',await pg.evaluate("__G.G.mapOpen"))
    await pg.evaluate("_btn(1,true)");await pg.wait_for_timeout(80);await pg.evaluate("_btn(1,false)");await pg.wait_for_timeout(200);print('map after A',await pg.evaluate("__G.G.mapOpen"))
    print(errs[:3]);await b.close()
asyncio.run(main())
