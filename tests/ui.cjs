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
  class Observer {disconnect(){}constructor(callback){this.observe=callback}}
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
  await click('Pause');
  const [lang,device,history]=byTag('select');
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
  lang.value=de?'en':'de';lang.onchange();await tick();
  assert(byTag('button').some(b=>b.textContent===(de?'Ambiguous':'Mehrdeutig')));
  const menu=byTag('select')[0];menu.value='auto';menu.onchange();await tick();
  await click(de?'Schließen':'Close');
  assert.equal(byTag('tbody').length,0);
  console.log(language,'simulated UI passed');
}
test('en-GB').then(()=>test('de-DE')).catch(err=>{console.error(err);process.exitCode=1});
