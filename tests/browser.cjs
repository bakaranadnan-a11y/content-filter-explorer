// Optional local smoke test. Playwright and a Chromium browser are required.
const {chromium} = require('playwright');
const assert = require('node:assert/strict');
const {pathToFileURL} = require('node:url');
const path = require('node:path');
(async()=>{
 const browser=await chromium.launch({executablePath:process.env.CHROME_BIN || undefined});
 try {
  for (const locale of ['en-GB','de-DE']) {
   const de=locale==='de-DE';
   const page=await browser.newPage({locale,viewport:{width:1140,height:940}});
   const capture=async name=>{
     if(!de && process.env.FCE_SHOTS)await page.locator('dialog[open]').first().screenshot({path:path.join(process.env.FCE_SHOTS,name+'.png')});
   };
   const errors=[];
   page.on('pageerror',err=>errors.push(String(err)));
   page.on('request',req=>{if(/^https?:/.test(req.url()))errors.push(req.url())});
   page.setDefaultTimeout(4000);
   await page.addInitScript(()=>{
    const attach=Element.prototype.attachShadow;
    Element.prototype.attachShadow=function(){return attach.call(this,{mode:'open'})};
   });
   await page.goto(pathToFileURL(path.resolve(__dirname,'../demo/index.html')).href);
   const button=name=>page.getByRole('button',{name,exact:true});
   await button(de?'Inhaltsfilter-Explorer öffnen':'Open Content Filter Explorer').click();
   await page.getByText('east.example.test',{exact:true}).waitFor();
   await capture('01-Domains');
   await page.getByRole('button',{name:/^Apps ·/}).click();
   await capture('02-Apps');
   await button(de?'Live-Protokoll':'Live log').click();
   await button(de?'Mehrdeutig':'Ambiguous').waitFor();
   await capture('03-Live');
   await button(de?'Mehrdeutig':'Ambiguous').click();
   await page.getByText('west.example.test',{exact:true}).waitFor();
   await capture('04-Shared-IP');
   await page.keyboard.press('Escape');
   const searchLink=page.getByRole('link',{name:(de?'Bei Google suchen (öffnet neuen Tab)':'Search Google (opens a new tab)')+' · sample-stats Netify',exact:true});
   assert.equal(await searchLink.getAttribute('target'),'_blank');
   assert.equal(await searchLink.getAttribute('rel'),'noopener noreferrer');
   assert.equal(await searchLink.getAttribute('referrerpolicy'),'no-referrer');
   const searchURL=await searchLink.getAttribute('href');
   assert.equal(new URL(searchURL).searchParams.get('q'),'sample-stats Netify');
   assert(!/192\.0\.2|203\.0\.113|Tablet|Laptop|example\.test/.test(searchURL));
   // Intercept the external navigation. The test never contacts Google.
   const searches=[];
   await page.context().route('https://www.google.com/**',async route=>{
     searches.push(route.request().url());
     await route.fulfill({contentType:'text/html',body:'<title>Search navigation test</title>'});
   });
   await searchLink.focus();
   const [popup]=await Promise.all([page.waitForEvent('popup'),page.keyboard.press('Enter')]);
   await popup.waitForLoadState();
   assert.equal(popup.url(),searchURL);
   assert.deepEqual(searches,[searchURL]);
   await popup.close();
   await button(de?'Mehrdeutig':'Ambiguous').click();
   const candidates=page.getByRole('dialog',{name:de?'Mögliche Domains':'Possible domains',exact:true});
   await candidates.waitFor();
   assert.equal(await candidates.getByRole('link').count(),2);
   await page.keyboard.press('Escape');
   await button('Pause').click();
   await page.locator('.options select').first().selectOption('192.0.2.12');
   assert.equal(await page.locator('tbody tr').count(),2);
   await page.getByRole('searchbox').fill('east.example.test');
   assert.equal(await page.locator('tbody tr').count(),1);
   const [download]=await Promise.all([page.waitForEvent('download'),button('CSV').click()]);
   const csv=require('node:fs').readFileSync(await download.path(),'utf8');
   assert(csv.includes('Laptop')&&!csv.includes('Tablet'));
   await button(de?'Fortsetzen':'Resume').click();
   await page.locator('.options select').last().selectOption('30');
   await page.getByText(de?/Verlauf für alle/:/History changed/).waitFor();
   assert.equal(await page.getByLabel('Language / Sprache').count(),0);
   const counters=page.locator('.blocked-count-container');
   const enLabel='BLOCKED TOTAL 146,555 BLOCKED TODAY 83,750';
   const deLabel='GESPERRT GESAMT 10,027 HEUTE GEBLOCKT 10,027';
   for(const [label,isGerman] of [[de?enLabel:deLabel,!de],['TOTAL BLOQUEADO',false],[deLabel,true],[enLabel,false],[de?deLabel:enLabel,de]]){
     await counters.evaluate((e,t)=>e.textContent=t,label);
     await button(isGerman?'Mehrdeutig':'Ambiguous').waitFor();
   }
   assert.equal(await page.locator('.badge').textContent(),'v0.2.4');
   assert.match(await page.locator('.badge').getAttribute('title'),/RPC 0.2.4/);
   await button(de?'Schließen':'Close').click();
   await page.locator('dialog[open]').waitFor({state:'detached'});
   assert.deepEqual(errors,[]);
   await page.close();
   console.log(locale,'demo, shared IP, filters, CSV, pause and retention passed');
  }
 } finally {await browser.close()}
})().catch(err=>{console.error(err);process.exitCode=1});
