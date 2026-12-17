import asyncio
from playwright.async_api import async_playwright
async def adv(pg):
    for i in range(80):
        if await pg.evaluate('document.querySelector("#dlg").hidden'): return
        await pg.keyboard.press('Enter'); await pg.wait_for_timeout(70)
async def shot(pg,n):await pg.screenshot(path=n,type='jpeg',quality=72)
async def main():
    async with async_playwright() as p:
        b=await p.chromium.launch(executable_path='/usr/bin/google-chrome',args=['--allow-file-access-from-files','--autoplay-policy=no-user-gesture-required'])
        pg=await b.new_page(viewport={'width':1280,'height':720});errs=[]
        pg.on('pageerror',lambda e:errs.append(str(e)));pg.on('console',lambda m:errs.append('C:'+m.text) if m.type=='error' else None)
        await pg.route('**/fonts.googleapis.com/**',lambda r:r.abort())
        await pg.goto('file:///home/claude/p3/site/index.html');await pg.wait_for_function('!document.querySelector("#start").disabled',timeout=20000)
        await pg.click('#start');await pg.wait_for_timeout(700);await pg.click('#skip');await pg.wait_for_timeout(1400);await adv(pg)
        await pg.keyboard.down('d');await pg.wait_for_timeout(500);await shot(pg,'u1.jpg');await pg.keyboard.up('d')
        await pg.evaluate('__G.P.x=1300;__G.P.inv=99');await pg.wait_for_timeout(700)
        await pg.keyboard.press('j');await pg.wait_for_timeout(110);await shot(pg,'u2.jpg')
        await pg.wait_for_timeout(220);await pg.keyboard.press('j');await pg.wait_for_timeout(110);await shot(pg,'u3.jpg')
        await pg.wait_for_timeout(220);await pg.keyboard.press('j');await pg.wait_for_timeout(230);await shot(pg,'u4.jpg')
        await pg.wait_for_timeout(600)
        print(await pg.evaluate('({sp:__G.G.sp,en:__G.EN().map(e=>e.state+":"+Math.round(e.hp)).slice(0,3)})'))
        await pg.evaluate('__G.G.sp=3;__G.P.atk=null;__G.P.hurt=0');await pg.keyboard.press('l');await pg.wait_for_timeout(1500);await shot(pg,'u5.jpg')
        await pg.wait_for_timeout(1500)
        await pg.evaluate('__G.P.x=2900');await pg.wait_for_timeout(900);await shot(pg,'u6.jpg')
        await pg.keyboard.down('k');await pg.wait_for_timeout(80);await pg.keyboard.up('k');await shot(pg,'u6b.jpg')
        await pg.evaluate('__G.P.x=4980');await pg.wait_for_timeout(700);await pg.evaluate('__G.P.x=5560');await pg.keyboard.down('d');await pg.wait_for_timeout(500);await pg.keyboard.up('d')
        seen=set()
        for it in range(120):
            st=await pg.evaluate('__G.G.cutS+"|"+(__G.G.seatFr||"")+"|"+__G.G.ch4')
            key=st.split('|')[0]
            if key not in seen:
                seen.add(key);await pg.wait_for_timeout(300);await shot(pg,'t_'+key+'.jpg');print('stage',st)
            if st.endswith('true'):break
            if not await pg.evaluate('document.querySelector("#dlg").hidden'):
                await pg.wait_for_timeout(250);await adv(pg)
            await pg.wait_for_timeout(300)
        await pg.wait_for_timeout(1200)
        await pg.evaluate("die('mukuro')");await pg.wait_for_timeout(5000)
        print('after respawn',await pg.evaluate('({x:__G.P.x,ch4:__G.G.ch4,cutS:__G.G.cutS,en:__G.EN().filter(e=>e.group=="ch4").length})'))
        await pg.evaluate('__G.P.x=5600');await pg.wait_for_timeout(600)
        print('prompt',await pg.evaluate('[__G.P.x|0,document.querySelector("#prompt").textContent,__G.G.entered,__G.P.riseT,__G.P.sit,__G.P.restT]'))
        await pg.keyboard.press('e');await pg.wait_for_timeout(1200)
        seen=set()
        for it in range(120):
            st=await pg.evaluate('__G.G.cutS+"|"+(__G.G.seatFr||"")+"|"+__G.G.ch4')
            key=st.split('|')[0]
            if key not in seen:seen.add(key);print('stage2',st)
            if st.endswith('true'):break
            if not await pg.evaluate('document.querySelector("#dlg").hidden'):
                await pg.wait_for_timeout(250);await adv(pg)
            await pg.wait_for_timeout(300)
        await pg.wait_for_timeout(1200);await shot(pg,'u9.jpg')
        print(await pg.evaluate('({ch:__G.G.ch,x:__G.P.x,en:__G.EN().filter(e=>e.group=="ch4").map(e=>e.tn)})'))
        for i in range(14):
            await pg.evaluate('__G.P.inv=9;__G.EN().filter(e=>e.group=="ch4"&&!e.dead).forEach(e=>{e.x=__G.P.x+150*__G.P.f;e.hp=1;e.state="recover";e.t=2})');await pg.keyboard.press('j');await pg.wait_for_timeout(380)
        await pg.wait_for_timeout(2400);await adv(pg);await pg.wait_for_timeout(400)
        print(await pg.evaluate('({done:__G.G.ch4done,end:!document.querySelector("#end").hidden})'))
        await pg.click('#cont');await pg.wait_for_timeout(1500)
        print('after exit x',await pg.evaluate('__G.P.x'))
        await pg.evaluate('()=>{for(let i=0;i<10&&__G.DQ();i++)nextLine();}');await pg.wait_for_timeout(300);await pg.keyboard.down('d');await pg.wait_for_timeout(5000);await pg.keyboard.up('d');await pg.wait_for_timeout(2500)
        print('region',await pg.evaluate('[__G.G.region,__G.P.x|0]'))
        await shot(pg,'u10.jpg')
        fps=await pg.evaluate('new Promise(r=>{let n=0,t0=performance.now();function f(){n++;if(performance.now()-t0<2000)requestAnimationFrame(f);else r(n/2)}requestAnimationFrame(f)})')
        print('fps',fps,'ERRS',errs[:8]);await b.close()
asyncio.run(main())
