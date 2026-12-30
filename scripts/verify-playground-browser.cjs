// Real Chromium acceptance, isolated test-only dependency under _build.
const {chromium} = require('../_build/browser-tests/node_modules/playwright');
const assert = require('node:assert/strict');
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(__dirname,'../_build/playground-site');
(async () => {
  let server;
  let url = process.env.PLAYGROUND_URL;
  if (!url) {
    server = http.createServer((req,res) => {
      let name = path.resolve(root,'.'+new URL(req.url,'http://localhost').pathname);
      if (name !== root && !name.startsWith(root+path.sep)) {res.writeHead(403).end();return;}
      if(name === root) name=path.join(root,'index.html');
      const type={'.html':'text/html','.js':'application/javascript','.mjs':'application/javascript','.css':'text/css','.json':'application/json'}[path.extname(name)];
      try{res.setHeader('Content-Type',type||'text/plain');res.end(fs.readFileSync(name));}catch{res.writeHead(404).end();}
    });
    await new Promise(resolve => server.listen(0,'127.0.0.1',resolve));
    url=`http://127.0.0.1:${server.address().port}/`;
  }
  const browser = await chromium.launch();
  try {
    const context=await browser.newContext({viewport:{width:1440,height:1100},permissions:['clipboard-read','clipboard-write']});
    const page=await context.newPage();
    const errors=[]; page.on('pageerror', e=>errors.push(String(e)));
    const external=[]; page.on('request', req=>{if(new URL(req.url()).origin!==new URL(url).origin && !req.url().startsWith('blob:')) external.push(req.url());});
    await page.goto(url,{waitUntil:'networkidle'});
    await page.getByRole('status').filter({hasText:'Rss'}).waitFor();
    for(const [label,title,format] of [['Atom','Notes from the Moon','Atom'],['JSON Feed','A quieter kind of feed','JsonFeed'],['RSS + Podcast','The MoonBit Dispatch','Rss']]) {
      await page.getByRole('button',{name:label,exact:true}).click();
      await page.locator('#summary h3').filter({hasText:title}).waitFor();
      assert.match(await page.locator('#status').innerText(),new RegExp(format));
      const json=await page.locator('#json').innerText(); assert.equal(JSON.parse(json).title,title);
    }
    await page.getByRole('button',{name:'Copy JSON',exact:true}).click();
    await page.getByRole('button',{name:'Copied',exact:true}).waitFor();
    assert.equal(JSON.parse(await page.evaluate(()=>navigator.clipboard.readText())).title,'The MoonBit Dispatch');
    const downloadEvent=page.waitForEvent('download');
    await page.getByRole('button',{name:'Download .json'}).click();
    const download=await downloadEvent;
    assert.equal(JSON.parse(fs.readFileSync(await download.path(),'utf8')).title,'The MoonBit Dispatch');
    await page.getByRole('button',{name:'Invalid XML',exact:true}).click();
    await page.locator('#error').filter({hasText:'line 8, column'}).waitFor();
    await page.locator('#source').fill('{"version":"https://jsonfeed.org/version/1.1","title":"Safe <img src=x onerror=alert(1)>","items":[{"id":"a","content_html":"<script>globalThis.pwned=true</script>"}]}');
    await page.getByRole('button',{name:'Parse feed'}).click();
    await page.locator('#summary h3').filter({hasText:'Safe <img'}).waitFor();
    assert.equal(await page.locator('#summary img').count(),0);
    assert.equal(await page.evaluate(()=>globalThis.pwned),undefined);
    await page.locator('#file').setInputFiles({name:'bad.xml',mimeType:'application/xml',buffer:Buffer.from([255])});
    await page.locator('#error').filter({hasText:'not valid UTF-8'}).waitFor();
    await page.getByRole('button',{name:'RSS + Podcast',exact:true}).click();
    await page.locator('#summary h3').filter({hasText:'The MoonBit Dispatch'}).waitFor();
    await page.screenshot({path:path.resolve(__dirname,'../_build/playground-desktop.png'),fullPage:true});
    await page.setViewportSize({width:390,height:844});
    assert.equal(await page.evaluate(()=>document.documentElement.scrollWidth>innerWidth),false,'mobile horizontal overflow');
    await page.screenshot({path:path.resolve(__dirname,'../_build/playground-mobile.png'),fullPage:true});
    assert.deepEqual(errors,[],'browser runtime errors');assert.deepEqual(external,[],'unexpected external feed/assets requests');
    console.log(`Real Chromium UI PASS: ${url} · three formats, file/invalid UTF8, errors, copy/download, inert HTML, mobile`);
  } finally {await browser.close(); if(server) await new Promise(resolve=>server.close(resolve));}
})().catch(error=>{console.error(error);process.exit(1);});
