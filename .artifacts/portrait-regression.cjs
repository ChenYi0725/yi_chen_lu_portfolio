const {chromium}=require('C:/Users/eason/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
const {PNG}=require('C:/Users/eason/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/pngjs');
const assert=require('assert/strict');
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 try {
  const page=await browser.newPage({viewport:{width:1280,height:900}});
  const errors=[]; page.on('pageerror',e=>errors.push(e.message));
  await page.route('**/docs.google.com/**',r=>r.fulfill({contentType:'text/csv',body:'title,description,cover,images\r\nWork,Description,https://example.test/cover.svg,"https://example.test/portrait.svg,https://example.test/landscape.svg"'}));
  await page.route('https://example.test/**',r=>r.fulfill({contentType:'image/svg+xml',body:r.request().url().includes('portrait')
    ? '<svg xmlns="http://www.w3.org/2000/svg" width="800" height="2400"><rect width="800" height="2400" fill="black"/><rect y="1600" width="800" height="800" fill="#00ff00"/></svg>'
    : '<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="800"><rect width="1600" height="800" fill="#0000ff"/></svg>'}));
  await page.goto('http://127.0.0.1:9181/dance');
  const cover=page.locator('img[src$="/cover.svg"]');
  await cover.waitFor({timeout:90000}); await cover.click();
  const main=page.locator('img[src$="/portrait.svg"][fetchpriority="high"]');
  await main.waitFor({timeout:15000});
  await page.waitForFunction(()=>document.querySelector('img[src$="/portrait.svg"][fetchpriority="high"]')?.naturalWidth>0);
  await page.mouse.move(1100,700); await page.mouse.wheel(0,350); await page.waitForTimeout(500);
  const png=PNG.sync.read(await main.screenshot());
  const pixel=(Math.floor(png.height*.85)*png.width+Math.floor(png.width/2))*4;
  console.log('PIXEL',png.width,png.height,[...png.data.subarray(pixel,pixel+4)],await main.evaluate(i=>({fit:getComputedStyle(i).objectFit,rect:i.getBoundingClientRect().toJSON(),root:i.parentElement.getBoundingClientRect().toJSON()})));
  require('fs').writeFileSync('.artifacts/portrait-crop.png',PNG.sync.write(png));
  assert(png.data[pixel+1]>240 && png.data[pixel]<15,'the lower subject of the portrait must remain visible');
  await main.evaluate(i=>document.addEventListener('contextmenu',e=>setTimeout(()=>window.menu={tag:e.target.tagName,prevented:e.defaultPrevented},0)));
  await main.click({button:'right'}); await page.waitForTimeout(50);
  assert.deepEqual(await page.evaluate(()=>window.menu),{tag:'IMG',prevented:false}); await page.keyboard.press('Escape');
  const next=page.locator('img[src$="/landscape.svg"]').first(); await next.click();
  const landscape=page.locator('img[src$="/landscape.svg"][fetchpriority="high"]');
  await landscape.waitFor();
  await page.screenshot({path:'.artifacts/portrait-fixed.png'});
  assert.deepEqual(errors,[]);
  console.log('PASS: portrait lower subject visible, thumbnail switch, original image, native right-click, no page errors');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
