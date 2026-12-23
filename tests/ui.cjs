// Minimal DOM for logic tests. Does not emulate layout, browser permissions or networking.
const assert=require('node:assert/strict');
const fs=require('node:fs');
const vm=require('node:vm');
const source=file=>fs.readFileSync(file,'utf8');
class Element {
  constructor(tag){
    this.tag=tag;this.children=[];this.textContent='';this.value='';
    this.classList={toggle(){},remove(){}};
  }
  append(...items){this.children.push(...items)}
  remove(){}
  after(node){this.nextElementSibling=node}
  replaceChildren(...items){this.children=items}
  child(tag){const e=new Element(tag);this.append(e);return e}
  attachShadow(){return this.child('shadow')}
  createTHead(){return this.child('thead')}
  createTBody(){return this.child('tbody')}
  insertRow(){return this.child('tr')}
  insertCell(){return this.child('td')}
  setAttribute(name,value){this[name]=value}
  addEventListener(name,fn){this['on'+name]=fn}
  showModal(){this.open=true}
  close(){this.open=false;this.onclose?.()}
  click(){return this.onclick?.()}
  all(){return [this,...this.children.flatMap(e=>e.all())]}
}
async function test(language){
  const anchor=new Element('li');
  let update;
  class Observer {disconnect(){}constructor(callback){this.observe=update=callback}}
  let csv;
  const window={};
  const ctx=vm.createContext({window,document:{createElement:t=>new Element(t),
    addEventListener(){},removeEventListener(){},querySelector:()=>anchor,querySelectorAll:()=>[]},
    navigator:{language},MutationObserver:Observer,setTimeout(){},clearTimeout(){},
    Blob,URL:{createObjectURL(blob){csv=blob;return 'blob:test'}}});
  for(const path of ['demo/sample.js','router/fce.js'])vm.runInContext(source(path),ctx);
  const de=language==='de-DE';
  const all=()=>anchor.nextElementSibling.all();
  const byTag=t=>all().filter(e=>e.tag===t);
  const tick=()=>new Promise(resolve=>setImmediate(resolve));
  async function click(label){
    const target=byTag('button').find(e=>e.textContent===label);
    assert(target && !target.disabled,label);await target.click();await tick();
  }
  await click(de?'Inhaltsfilter-Explorer öffnen':'Open Content Filter Explorer');
  assert.equal(byTag('tbody')[0].children.length,3);
  await click(de?'Live-Protokoll':'Live log');
  await click(de?'Mehrdeutig':'Ambiguous');
  assert(byTag('dialog')[1].open);
  assert(all().some(e=>e.textContent==='east.example.test'));
  byTag('dialog')[1].close();
  const links=byTag('a').filter(e=>e.href?.startsWith('https://www.google.com/search?'));
  assert(links.some(e=>new URL(e.href).searchParams.get('q')==='sample-stats Netify'));
  assert(links.some(e=>new URL(e.href).searchParams.get('q')==='Netify DPI'));
  for(const link of links){
    const url=new URL(link.href);
    assert.equal(url.origin,'https://www.google.com');
    assert.equal(link.target,'_blank');
    assert.equal(link.rel,'noopener noreferrer');
    assert.equal(link.referrerPolicy,'no-referrer');
    assert(!/192\.0\.2|203\.0\.113|Tablet|Laptop|example\.test/.test(url.search));
  }
  await click(de?'Mehrdeutig':'Ambiguous');
  assert(byTag('dialog')[1].all().some(e=>e.tag==='a' && new URL(e.href).searchParams.get('q')==='sample-ads Netify'));
  byTag('dialog')[1].close();
  await click('Pause');
  const [device,history]=byTag('select');
  device.value='192.0.2.12';device.onchange();
  assert.equal(byTag('tbody')[0].children.length,2);
  const input=byTag('input')[0];input.value='west.example.test';input.oninput();
  assert.equal(byTag('tbody')[0].children.length,1);
  await click('CSV');
  assert.match(await csv.text(),/Laptop/);
  assert.doesNotMatch(await csv.text(),/Tablet/);
  await click(de?'Fortsetzen':'Resume');
  history.value='30';await history.onchange();await tick();
  assert.equal((await window.$rpcRequest('call',['sid','fcelive023','get_live',{}])).minutes,30);
  const originalRequest=window.$rpcRequest;
  const extraApp='new service & /?';
  window.$rpcRequest=async(op,args)=>{
    const answer=await originalRequest(op,args);
    return args[2]==='get_snapshot'?{...answer,
      apps:[...answer.apps,[extraApp,'App',1]],
      domains:[...answer.domains,['metrics.example.test',extraApp,'App']]}:answer;
  };
  await click(de?'Schließen':'Close');
  await click(de?'Inhaltsfilter-Explorer öffnen':'Open Content Filter Explorer');
  await click(de?'Live-Protokoll':'Live log');
  const futureLink=byTag('a').find(e=>e.href && new URL(e.href).searchParams.get('q')===extraApp+' Netify');
  assert(futureLink,'Future app must be linked without a hardcoded description list');
  assert.equal(new URL(futureLink.href).searchParams.size,1);
  assert(byTag('a').some(e=>e.href && new URL(e.href).searchParams.get('q')==='sample-stats Netify'));
  window.$rpcRequest=originalRequest;
  const request=window.$rpcRequest;
  let reads=0;
  window.$rpcRequest=(op,args)=>{if(args[2]==='get_snapshot')reads++;return request(op,args)};
  const english='BLOCKED TOTAL 146,555 BLOCKED TODAY 83,750';
  const german='GESPERRT GESAMT 10,027 HEUTE GEBLOCKT 10,027';
  assert.equal(byTag('select').length,3); // Device, history, page size.
  for(const [label,isGerman] of [[de?english:german,!de],['TOTAL BLOQUEADO',false],[german,true],[english,false],[de?german:english,de]]){
    anchor.textContent=label;update();await tick();
    assert(byTag('button').some(b=>b.textContent===(isGerman?'Mehrdeutig':'Ambiguous')));
  }
  assert(all().some(e=>e.textContent==='v0.2.4' && e.title.includes('RPC 0.2.4')));
  assert.equal(reads,0);
  await click(de?'Schließen':'Close');
  assert.equal(byTag('tbody').length,0);
  const open=de?'Inhaltsfilter-Explorer öffnen':'Open Content Filter Explorer';
  const base=await request('call',['sid','fce','get_snapshot',{}]);
  for(const [response,expected] of [
    [{...base,version:'0.1.0'},'RPC 0.1.0'],
    [{...base,version:'0.2.2'},'RPC 0.2.2'],
    [{...base,version:'9.9.9'},'RPC 9.9.9'],
    [{...base,version:'0.1.0',apps:[['bad']]},de?'Ungültige':'Invalid snapshot'],
    [{denied:true,version:'0.1.0'},de?'Administrator':'administrator'],
    [{failed:true},de?'Filterregeln nicht lesen':'could not read']
  ]){
    window.$rpcRequest=async(op,args)=>args[2]==='get_snapshot'?response:request(op,args);
    await click(open);
    assert(all().some(e=>String(e.textContent).includes(expected)||String(e.title).includes(expected)),expected);
    assert.equal(byTag('tbody').length,expected.startsWith('RPC ')?1:0);
    await click(de?'Schließen':'Close');
  }
  console.log(language,'simulated UI, legacy, malformed, unknown and denied snapshots passed');
}
test('en-GB').then(()=>test('de-DE')).catch(err=>{console.error(err);process.exitCode=1});
