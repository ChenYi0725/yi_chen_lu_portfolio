const {chromium}=require('C:/Users/eason/.cache/codex-runtimes/codex-primary-runtime/dependencies/node/node_modules/playwright');
(async()=>{
 const browser=await chromium.launch({channel:'chrome',headless:true});
 try {
  const page=await browser.newPage({viewport:{width:1280,height:900}});
  page.on('console',m=>console.log('CONSOLE',m.type(),m.text()));
  page.on('pageerror',e=>console.log('ERROR',e.stack));
  await page.route('**/docs.google.com/**',r=>r.fulfill({contentType:'text/csv',body:'title,description,cover,images\r\nWork,Description,https://example.test/cover.svg,"https://example.test/one.svg,https://example.test/two.svg"'}));
  await page.route('https://example.test/**',r=>r.fulfill({contentType:'image/svg+xml',body:'<svg xmlns="http://www.w3.org/2000/svg" width="800" height="500"><rect width="800" height="500" fill="orange"/></svg>'}));
  await page.goto('http://127.0.0.1:9180/theatre');
  const imgs=page.locator('img[data-portfolio-image]');
  await imgs.first().waitFor({timeout:90000});
  await imgs.first().click();
  await page.waitForTimeout(2000);
  await page.mouse.move(1100,700); await page.mouse.wheel(0,300);
  await page.waitForTimeout(2000);
  console.log('IMAGES',JSON.stringify(await imgs.evaluateAll(xs=>xs.map(i=>({src:i.src,loaded:i.naturalWidth>0,rect:i.getBoundingClientRect().toJSON()})))));
  await page.screenshot({path:'.artifacts/debug-fixture.png'});
  await page.waitForTimeout(6000);
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
