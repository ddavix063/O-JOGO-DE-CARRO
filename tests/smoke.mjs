import { chromium } from "playwright";
import { createServer } from "node:http";
import { readFile } from "node:fs/promises";
import path from "node:path";
import { mkdir } from "node:fs/promises";

const root = process.cwd();
const mime = {".html":"text/html; charset=utf-8",".js":"text/javascript; charset=utf-8",".mjs":"text/javascript; charset=utf-8",".css":"text/css; charset=utf-8",".glb":"model/gltf-binary",".png":"image/png",".jpg":"image/jpeg",".json":"application/json"};
const server = createServer(async (req,res) => {
  try {
    const pathname = decodeURIComponent(new URL(req.url,"http://127.0.0.1").pathname);
    const file = path.resolve(root, pathname === "/" ? "index.html" : "."+pathname);
    if (!file.startsWith(root + path.sep) && file !== path.join(root,"index.html")) { res.writeHead(403).end(); return; }
    const data = await readFile(file);
    res.writeHead(200,{"content-type":mime[path.extname(file)] || "application/octet-stream","cache-control":"no-store"});
    res.end(data);
  } catch { res.writeHead(404).end("not found"); }
});
await new Promise(resolve => server.listen(4173,"127.0.0.1",resolve));
let browser;
const pageErrors = [], failedRequests = [], consoleErrors = [];
try {
  browser = await chromium.launch({headless:true,args:["--no-sandbox","--disable-dev-shm-usage","--use-gl=angle","--use-angle=swiftshader","--enable-webgl","--ignore-gpu-blocklist","--enable-unsafe-swiftshader"]});
  const page = await browser.newPage({viewport:{width:960,height:600}});
  await page.addInitScript(()=>{Object.defineProperty(navigator,"hardwareConcurrency",{get:()=>2});Object.defineProperty(navigator,"deviceMemory",{get:()=>2});});
  page.on("pageerror",e=>pageErrors.push(e.stack||e.message));
  page.on("requestfailed",r=>failedRequests.push(r.url()+" "+(r.failure()?.errorText||"failed")));
  page.on("console",m=>{if(m.type()==="error")consoleErrors.push(m.text())});
  try {
    await page.goto("http://127.0.0.1:4173/",{waitUntil:"commit",timeout:30000});
    await page.waitForFunction(()=>window.__UNDERGROUND_TEST__?.getState().worldReady===true || document.querySelector("#loadStatus")?.textContent.includes("ERRO AO CARREGAR"),null,{timeout:45000});
  } catch (error) {
    const diagnostic = await page.evaluate(()=>{const ids=["toast","night","map","speed","topstat","gear","racePanel","raceProgress","raceTimer","start","pause","jobPanel","jobDestination","jobDistance","jobTimer","garageModel","garageEngine","garagePower","garageMax","garageBrakes","garageCash","cash","garage","loadStatus","play"];return {status:document.querySelector("#loadStatus")?.textContent,buttonDisabled:document.querySelector("#play")?.disabled,ready:!!window.__UNDERGROUND_TEST__?.getState().worldReady,missingIds:ids.filter(id=>!document.getElementById(id)),domReady:document.readyState}}).catch(()=>({pageUnavailable:true}));
    throw new Error("Game boot diagnostic: "+JSON.stringify({diagnostic,pageErrors,failedRequests,consoleErrors:consoleErrors.slice(-8),cause:error.message}));
  }
  const worldReady = await page.evaluate(()=>window.__UNDERGROUND_TEST__?.getState().worldReady===true);
  if (!worldReady) {
    throw new Error("World asset loading failed: "+JSON.stringify({status:await page.locator("#loadStatus").textContent(),pageErrors,failedRequests,consoleErrors:consoleErrors.slice(-8)}));
  }
  const ready=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState());
  if(!ready.traffic||ready.traffic.length<4||ready.traffic.some(t=>Math.abs((t.axis===0?t.z:t.x)-t.lane)>.05))throw new Error("Traffic vehicles are not aligned to their road lanes: "+JSON.stringify(ready.traffic));
  if(!ready.traffic.some(t=>t.dir>0)||!ready.traffic.some(t=>t.dir<0))throw new Error("Traffic must include vehicles travelling in both directions: "+JSON.stringify(ready.traffic));
  if(ready.cityModels<20)throw new Error("Expected imported small-town assets; got "+ready.cityModels);
  if(ready.cityKitModels<14)throw new Error("Expected expanded Brazilian city vegetation and street props: "+ready.cityKitModels);
  if(ready.cityKitBuildings<8)throw new Error("Expected the expanded Brazilian town buildings: "+ready.cityKitBuildings);
  if(ready.cityOuterBuildings<10)throw new Error("The outer town district did not load its low-power building set: "+ready.cityOuterBuildings);
  if(ready.traffic.length<7)throw new Error("Expanded city traffic population is too low: "+ready.traffic.length);
  if(new Set(ready.traffic.map(t=>t.roadLine)).size<4)throw new Error("Traffic is not distributed across the expanded road grid: "+JSON.stringify(ready.traffic));
  if(ready.pedestrians<3||ready.pedestrianAnimations!==ready.pedestrians)throw new Error("Animated pedestrian population failed to load: "+JSON.stringify({count:ready.pedestrians,animations:ready.pedestrianAnimations}));
  if(ready.npcs<3||ready.npcAnimations!==ready.npcs)throw new Error("Named story NPCs failed to load with idle animations: "+JSON.stringify({npcs:ready.npcs,animations:ready.npcAnimations,names:ready.npcNames}));
  if(ready.carCatalogue?.length!==20||ready.loadedCarModels!==20||ready.carButtons?.length!==19)throw new Error("Expanded 20-car dealership did not load completely: "+JSON.stringify({catalogue:ready.carCatalogue?.length,loaded:ready.loadedCarModels,buttons:ready.carButtons?.length}));
  if(ready.trafficModels<4)throw new Error("Expected imported traffic cars; got "+ready.trafficModels);
  if(ready.activeCarVisual!=="street")throw new Error("Player car GLB did not load: "+ready.activeCarVisual);
  if(!ready.engineKeys.includes("v6")||!ready.engineKeys.includes("v8")||!ready.engineKeys.includes("turbo4")||!ready.engineKeys.includes("v10")||ready.engineButtons.length!==5)throw new Error("Engine swap catalogue/buttons mismatch: "+JSON.stringify({keys:ready.engineKeys,buttons:ready.engineButtons}));
  if(ready.deliveryStops<10)throw new Error("Expanded city delivery destinations are missing: "+ready.deliveryStops);
  await mkdir("artifacts",{recursive:true});
  await page.screenshot({path:"artifacts/underground-city-ready.png",fullPage:false});
  await page.locator("#play").click();
  const overlayDisplay=await page.locator("#start").evaluate(e=>getComputedStyle(e).display);
  const entryState=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState());
  if(entryState.cameraDistance>28||Math.abs(entryState.cameraPosition.x+42)>0.2||Math.abs(entryState.cameraPosition.z+75)>0.2)throw new Error("Entry camera did not snap behind the player car: "+JSON.stringify({cameraDistance:entryState.cameraDistance,cameraPosition:entryState.cameraPosition,carPosition:entryState.carPosition}));
  if(overlayDisplay!=="none")throw new Error("The Enter City button did not close the start screen");
  const pedestrianStart=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().pedestrianPositions);
  await page.waitForTimeout(1400);
  await page.evaluate(()=>window.__UNDERGROUND_TEST__.prepareTrafficTurnTest());
  await page.waitForTimeout(900);
  const trafficAfterTurns=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().traffic);
  if(!trafficAfterTurns.some(t=>t.turns>0))throw new Error("Traffic did not turn at city intersections: "+JSON.stringify(trafficAfterTurns));
  const pedestrianEnd=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().pedestrianPositions);
  if(!pedestrianStart.some((p,i)=>Math.hypot(p.x-pedestrianEnd[i].x,p.z-pedestrianEnd[i].z)>.05))throw new Error("Pedestrians did not walk along their sidewalk routes: "+JSON.stringify({pedestrianStart,pedestrianEnd}));
  await page.screenshot({path:"artifacts/underground-driving-view.png",fullPage:false});
  await page.bringToFront();
  const beforeMove=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().carPosition);
  await page.keyboard.down("w");
  const keyHeld=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().keys.w);
  if(!keyHeld)throw new Error("W keydown was not received by the game");
  await page.waitForTimeout(1500);
  await page.keyboard.up("w");
  const moved=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().carPosition);
  if(moved.z<=beforeMove.z+0.1)throw new Error("Player car did not move forward after pressing W: "+JSON.stringify({beforeMove,moved}));
  await page.keyboard.down("a");
  await page.waitForFunction(()=>window.__UNDERGROUND_TEST__.getState().keys.a===true,null,{timeout:2000});
  await page.waitForTimeout(1500);
  await page.keyboard.up("a");
  const steering=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState());
  if(Math.abs(steering.heading)<0.08)throw new Error("Steering did not rotate the car: "+JSON.stringify(steering));
  await page.evaluate(()=>window.__UNDERGROUND_TEST__.teleport(-42,-42));
  const offroad=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().onRoad);
  if(offroad)throw new Error("Off-road surface detection failed");
  await page.evaluate(()=>window.__UNDERGROUND_TEST__.teleport(-42,-60));
  const asphalt=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().onRoad);
  if(!asphalt)throw new Error("Road surface detection failed");
  await page.evaluate(()=>window.__UNDERGROUND_TEST__.teleport(-210,-210));
  const circuitRoad=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().onRoad);
  if(!circuitRoad)throw new Error("Race circuit asphalt was not recognized as road surface");
  await page.evaluate(()=>window.__UNDERGROUND_TEST__.teleport(-42,-60));
  await page.locator("#raceStart").click();
  if(!(await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().raceActive)))throw new Error("Race did not start");
  const route=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getRaceRoute());
  for(let index=0;index<route.length;index++){const point=route[index];await page.evaluate(({x,z})=>window.__UNDERGROUND_TEST__.teleport(x,z),point);await page.waitForFunction(expected=>{const state=window.__UNDERGROUND_TEST__.getState();return state.raceCheckpoint>expected||!state.raceActive;},index,{timeout:15000});}
  await page.waitForFunction(()=>window.__UNDERGROUND_TEST__.getState().raceActive===false,null,{timeout:15000});
  const afterRace=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().cash);
  if(afterRace<5000)throw new Error("Race reward was not paid");
  await page.locator("#deliveryStart").click();
  if(!(await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().deliveryActive)))throw new Error("Delivery job did not start");
  await page.evaluate(()=>window.__UNDERGROUND_TEST__.teleport(-65,-65));
  await page.waitForFunction(()=>window.__UNDERGROUND_TEST__.getState().deliveryActive===false,null,{timeout:15000});
  await page.locator("#garageOpen").click();
  await page.locator('[data-car="sport"]').click();
  const selected=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().activeCarVisual);
  if(selected!=="sport")throw new Error("Garage did not switch to the purchased GLB car: "+selected);
  await page.locator("#garageClose").click();
  await page.evaluate(()=>window.__UNDERGROUND_TEST__.teleport(-18,30));
  await page.waitForFunction(()=>window.__UNDERGROUND_TEST__.getState().nearbyNpc==="Zélia Brandão",null,{timeout:5000});
  await page.keyboard.press("e");
  await page.waitForFunction(()=>window.__UNDERGROUND_TEST__.getState().npcDialogOpen===true,null,{timeout:3000});
  const npcName=await page.locator("#npcName").textContent();
  if(npcName!=="Zélia Brandão")throw new Error("Wrong NPC dialogue opened: "+npcName);
  await page.locator("#npcAction").click();
  if(!(await page.locator("#garage").isVisible()))throw new Error("Zélia's workshop action did not open the garage");
  await page.locator("#garageClose").click();
  await page.evaluate(()=>window.__UNDERGROUND_TEST__.teleport(-42,-60));
  await page.locator("#night").click();
  await page.locator("#raceStart").click();
  const illegalStart=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState());
  if(!illegalStart.illegalRace||illegalStart.wantedLevel!==1||illegalStart.policeActive!==2)throw new Error("Night race did not activate the police pursuit: "+JSON.stringify(illegalStart));
  const policeBefore=illegalStart.policePositions;
  await page.waitForTimeout(1200);
  const policeAfter=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState().policePositions);
  if(!policeBefore.some((p,i)=>Math.hypot(p.x-policeAfter[i].x,p.z-policeAfter[i].z)>.2))throw new Error("Police vehicles did not pursue the player");
  const illegalRoute=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getRaceRoute());
  for(let index=0;index<illegalRoute.length;index++){const point=illegalRoute[index];await page.evaluate(({x,z})=>window.__UNDERGROUND_TEST__.teleport(x,z),point);await page.waitForFunction(expected=>{const state=window.__UNDERGROUND_TEST__.getState();return state.raceCheckpoint>expected||!state.raceActive;},index,{timeout:15000});}
  await page.waitForFunction(()=>window.__UNDERGROUND_TEST__.getState().raceActive===false,null,{timeout:15000});
  const afterIllegal=await page.evaluate(()=>window.__UNDERGROUND_TEST__.getState());
  if(afterIllegal.illegalRace||afterIllegal.policeActive!==0||afterIllegal.wantedLevel!==0||afterIllegal.cash<illegalStart.cash+6000)throw new Error("Night race escape/reward cleanup failed: "+JSON.stringify({before:illegalStart.cash,after:afterIllegal}));
  await page.locator("#night").click();
  await page.screenshot({path:"artifacts/underground-garage-car.png",fullPage:false});
  if(pageErrors.length)throw new Error("Browser page errors: "+pageErrors.join(" | "));
  const criticalFailures=failedRequests.filter(x=>x.includes("/assets/")||x.includes("cdn.jsdelivr.net"));
  if(criticalFailures.length)throw new Error("Critical requests failed: "+criticalFailures.join(" | "));
  console.log(JSON.stringify({result:"PASS",ready,carMovedTo:moved,raceReward:afterRace,selectedCar:selected,consoleErrors},null,2));
} finally {
  if(browser)await browser.close();
  await new Promise(resolve=>server.close(resolve));
}
