import asyncio
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--allow-file-access-from-files'])
    pg=await b.new_page(viewport={'width':1280,'height':720});errs=[];pg.on('pageerror',lambda e:errs.append(str(e)))
    await pg.add_init_script("""window._pad={id:'0000-0000-Lic Pro Controller',mapping:'',connected:true,axes:[1.28571,-0.02,0.1,-0.06,0.007],buttons:Array.from({length:16},()=>({pressed:false,value:0}))};navigator.getGamepads=()=>[window._pad];window._btn=async(i)=>{_pad.buttons[i]={pressed:true,value:1};await new Promise(r=>setTimeout(r,90));_pad.buttons[i]={pressed:false,value:0};await new Promise(r=>setTimeout(r,90));};window._hat=async(v)=>{_pad.axes[0]=v;await new Promise(r=>setTimeout(r,90));_pad.axes[0]=1.28571;await new Promise(r=>setTimeout(r,90));}""")
    await pg.goto('file:///home/claude/p3/site/index.html');await pg.wait_for_timeout(3500)
    await pg.screenshot(path='/tmp/m0.jpg',type='jpeg')
    print('foc',await pg.evaluate("GPC.foc&&GPC.foc.textContent"))
    await pg.evaluate("_hat(0.14286)");await pg.wait_for_timeout(300);print('foc after down',await pg.evaluate("GPC.foc&&GPC.foc.textContent"))
    await pg.evaluate("_hat(-1)");await pg.wait_for_timeout(300);print('foc after up',await pg.evaluate("GPC.foc&&GPC.foc.textContent"))
    await pg.evaluate("_btn(2)");await pg.wait_for_timeout(1500);await pg.evaluate("_btn(2)");await pg.wait_for_timeout(2500)
    for i in range(25):
      if not await pg.evaluate("!!__G.DQ()"):break
      await pg.evaluate("_btn(0)");await pg.wait_for_timeout(150)
    print('state',await pg.evaluate("__G.G.state"))
    await pg.evaluate("_btn(9)");await pg.wait_for_timeout(400);print('pause open',await pg.evaluate("!document.querySelector('#pausep').hidden"),await pg.evaluate("GPC.foc&&GPC.foc.textContent"))
    await pg.evaluate("_hat(0.14286)");await pg.wait_for_timeout(250);await pg.screenshot(path='/tmp/m1.jpg',type='jpeg');print(await pg.evaluate("GPC.foc&&GPC.foc.textContent"))
    await pg.evaluate("_btn(1)");await pg.wait_for_timeout(400);print('pause after B',await pg.evaluate("!document.querySelector('#pausep').hidden"))
    print(errs[:3]);await b.close()
asyncio.run(main())
