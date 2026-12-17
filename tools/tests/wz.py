import asyncio
from playwright.async_api import async_playwright
async def main():
  async with async_playwright() as p:
    b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--allow-file-access-from-files'])
    pg=await b.new_page(viewport={'width':1280,'height':720});errs=[];pg.on('pageerror',lambda e:errs.append(str(e)))
    await pg.add_init_script("""window._pad={id:'Lic Pro Controller',mapping:'',connected:true,axes:[1.28571,-0.02,0.1,-0.06,0.007],buttons:Array.from({length:16},()=>({pressed:false,value:0}))};navigator.getGamepads=()=>[window._pad];window._btn=async(i)=>{_pad.buttons[i]={pressed:true,value:1};await new Promise(r=>setTimeout(r,120));_pad.buttons[i]={pressed:false,value:0};await new Promise(r=>setTimeout(r,120));};""")
    await pg.goto('file:///home/claude/p3/site/index.html');await pg.wait_for_timeout(3000)
    await pg.evaluate("openGPT()");await pg.click('#gptw');await pg.wait_for_timeout(200)
    for i in [1,0,2,3,4,5,7,8,9,2,1]:
      await pg.evaluate(f"_btn({i})");await pg.wait_for_timeout(100)
    print('MAP',await pg.evaluate("localStorage.getItem('mk_gps')"))
    await pg.evaluate("_btn(9)");await pg.wait_for_timeout(300);print('gpt closed',await pg.evaluate("document.querySelector('#gpt').hidden"))
    await pg.evaluate("_btn(2)");await pg.wait_for_timeout(1500);await pg.evaluate("_btn(2)");await pg.wait_for_timeout(2500)
    for i in range(25):
      if not await pg.evaluate("!!__G.DQ()"):break
      await pg.evaluate("_btn(0)");await pg.wait_for_timeout(150)
    await pg.wait_for_timeout(300);await pg.evaluate("_btn(0)");await pg.wait_for_timeout(30);print('atk with idx0',await pg.evaluate("!!__G.P.atk"))
    print(errs[:3]);await b.close()
asyncio.run(main())
