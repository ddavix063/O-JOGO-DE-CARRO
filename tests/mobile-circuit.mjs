import { chromium } from "playwright";
import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import path from "node:path";
import { mkdir } from "node:fs/promises";

const root=process.cwd();
const server=createServer(async(req,res)=>{
 try{
  const pathname=decodeURIComponent(new URL(req.url,"http://127.0.0.1").pathname);
  const file=path.resolve(root,pathname==="/"?"index.html":"."+pathname);
  if(!file.startsWith(root+path.sep)&&file!==path.join(root,"index.html")){res.writeHead(403).end();return;}
  const data=await readFile(file);
  res.writeHead(200,{"content-type":path.extname(file)===".html"?"text/html; charset=utf-8":path.extname(file)===".js"?"text/javascript; charset=utf-8":"application/octet-stream","cache-control":"no-store"});res.end(data);
 }catch{res.writeHead(404).end("not found");}
});
await new Promise(resolve=>server.listen(4173,"127.0.0.1",resolve));
let browser;
const failures=[],pageErrors=[],consoleErrors=[];
try{
 browser=await chromium.launch({headless:true,args:["--no-sandbox","--disable-dev-shm-usage","--use-gl=angle","--use-angle=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--enable-unsafe-swiftshader"]});
 const page=await browser.newPage({viewport:{width:390,height:844},deviceScaleFactor:2,isMobile:true,hasTouch:true});
 await page.addInitScript(()=>{Object.defineProperty(navigator,"hardwareConcurrency",{get:()=>4});Object.defineProperty(navigator,"deviceMemory",{get:()=>4});});
 page.on("pageerror",e=>pageErrors.push(e.stack||e.message));
 page.on("requestfailed",r=>failures.push(r.url()+" "+(r.failure()?.errorText||"failed")));
 page.on("console",m=>{if(m.type()==="error")consoleErrors.push(m.text());});
 await page.goto("http://127.0.0.1:4173/",{waitUntil:"domcontentloaded",timeout:30000});
 await page.waitForFunction(()=>window.__UNDERGROUND_TEST__?.getState().worldReady===true,null,{timeout:30000});
 const ready=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState());
 if(ready.trackSamples!==420||ready.ai!==5||ready.roadWidth<15)throw new Error("Track or opponent setup invalid: "+JSON.stringify(ready));
 if(ready.carModelsLoaded!==6)throw new Error("The six bundled CC0 car models did not all load: "+JSON.stringify({loaded:ready.carModelsLoaded,errors:ready.carModelLoadErrors}));
 if(ready.position!==1)throw new Error("Starting grid position should be first before the AI cars cross the line: "+ready.position);
 if(!ready.mobileControls)throw new Error("Touch controls are not visible on mobile viewport");
 if(ready.canvasWidth<390||ready.canvasHeight<800)throw new Error("3D canvas did not fill the mobile viewport: "+JSON.stringify({w:ready.canvasWidth,h:ready.canvasHeight}));
 await mkdir("artifacts",{recursive:true});
 await page.screenshot({path:"artifacts/underground-mobile-menu.png"});
 await page.locator("#startBtn").click();
 await page.waitForFunction(()=>window.__UNDERGROUND_TEST__.getState().mode==="race",null,{timeout:7000});
 await page.screenshot({path:"artifacts/underground-mobile-racing.png"});
 const before=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().player);
 await page.locator('[data-control="gas"]').dispatchEvent("pointerdown",{pointerId:7,pointerType:"touch",isPrimary:true,clientX:340,clientY:770,button:0,buttons:1});
 await page.locator('[data-control="nitro"]').dispatchEvent("pointerdown",{pointerId:9,pointerType:"touch",isPrimary:true,clientX:285,clientY:770,button:0,buttons:1});
 await page.waitForTimeout(900);
 await page.locator('[data-control="nitro"]').dispatchEvent("pointerup",{pointerId:9,pointerType:"touch",isPrimary:true,clientX:285,clientY:770,button:0,buttons:0});
 await page.locator('[data-control="gas"]').dispatchEvent("pointerup",{pointerId:7,pointerType:"touch",isPrimary:true,clientX:340,clientY:770,button:0,buttons:0});
 const after=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState());
 if(after.player.speed<5)throw new Error("Mobile gas control did not accelerate the car: "+JSON.stringify({before,after}));
 if(after.nitro>=100)throw new Error("Mobile nitro button did not consume the boost meter: "+JSON.stringify(after));
 const cameraBefore=after.cameraMode;await page.locator("#cameraBtn").click();const cameraAfter=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().cameraMode);if(cameraAfter===cameraBefore)throw new Error("Mobile camera toggle did not change camera mode");
 await page.locator('[data-control="left"]').dispatchEvent("pointerdown",{pointerId:8,pointerType:"touch",isPrimary:true,clientX:50,clientY:770,button:0,buttons:1});
 await page.waitForTimeout(500);
 await page.locator('[data-control="left"]').dispatchEvent("pointerup",{pointerId:8,pointerType:"touch",isPrimary:true,clientX:50,clientY:770,button:0,buttons:0});
 const steered=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState());
 if(Math.abs(steered.player.yaw-before.yaw)<.05)throw new Error("Touch steering did not turn the vehicle");
 await page.locator("#pauseBtn").click();
 if((await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().mode))!=="paused")throw new Error("Pause button did not pause the race");
 await page.locator("#resumeBtn").click();
 if((await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().mode))!=="race")throw new Error("Resume button did not resume the race");
 for(let lap=1;lap<=3;lap++){await page.evaluate(()=>window.__UNDERGROUND_TEST__.setProgress(.999));await page.waitForFunction(expected=>window.__UNDERGROUND_TEST__.getState().player.lap>=expected||window.__UNDERGROUND_TEST__.getState().mode==="finished",lap,{timeout:5000});}
 const finished=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState());
 if(finished.mode!=="finished"||!(await page.locator("#finishMenu").isVisible()))throw new Error("Three-lap finish flow did not complete");
 await page.screenshot({path:"artifacts/underground-mobile-finish.png"});
 if(pageErrors.length)throw new Error("Browser page errors: "+pageErrors.join(" | "));
 const critical=failures.filter(x=>x.includes("cdn.jsdelivr.net")||x.includes("/assets/cars/"));
 if(critical.length)throw new Error("Failed game engine requests: "+critical.join(" | "));
 if(consoleErrors.some(x=>/uncaught|syntaxerror|failed to resolve module/i.test(x)))throw new Error("Critical console errors: "+consoleErrors.join(" | "));
 const desktop=await browser.newPage({viewport:{width:1280,height:720}});
 desktop.on("pageerror",e=>pageErrors.push("desktop: "+e.message));
 await desktop.goto("http://127.0.0.1:4173/",{waitUntil:"domcontentloaded"});
 await desktop.waitForFunction(()=>window.__UNDERGROUND_TEST__?.getState().worldReady===true,null,{timeout:30000});
 const desktopState=await desktop.evaluate(()=>window.__UNDERGROUND_TEST__.getState());
 if(desktopState.canvasWidth<1280||desktopState.canvasHeight<700)throw new Error("Desktop fallback layout failed");
 console.log(JSON.stringify({result:"PASS",mobile:{trackSamples:ready.trackSamples,ai:ready.ai,roadWidth:ready.roadWidth,mobileControls:ready.mobileControls,acceleration:after.player.speed,nitroRemaining:after.nitro,cameraMode:cameraAfter,steeringDelta:steered.player.yaw-before.yaw,finish:finished.mode},desktop:{canvasWidth:desktopState.canvasWidth,canvasHeight:desktopState.canvasHeight},pageErrors,consoleErrors},null,2));
}finally{if(browser)await browser.close();await new Promise(resolve=>server.close(resolve));}
