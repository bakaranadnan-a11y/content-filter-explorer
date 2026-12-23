/* Flint4 Content Filter Explorer 0.2.4 */
(() => {
  'use strict';
  const anchorSelector='.contentprotection-wrapper .blocked-count-container';
  function resolveLanguage(anchor){
    // Vue may render after the script loads. Only inspect the panel's own counters.
    const labels=(anchor?.textContent||'').replace(/\s+/g,' ').toLowerCase();
    if(/gesperrt *gesamt|heute *geblockt/.test(labels))return 'de';
    if(/blocked *total|blocked *today/.test(labels))return 'en';
    let vm=anchor?.closest?.('.contentprotection-wrapper')?.__vue__;
    for(let i=0;vm && i<10;i++,vm=vm.$parent){
      const panel=vm.$i18n?.locale;
      if(typeof panel==='string' && panel)return panel.split(/[-_]/)[0].toLowerCase()==='de'?'de':'en';
    }
    if(labels.trim())return 'en'; // Unsupported panel language.
    return String(navigator.language).split(/[-_]/)[0].toLowerCase()==='de'?'de':'en';
  }
  function build(initialTab,reopen,snapshot){
  const german=resolveLanguage(document.querySelector(anchorSelector))==='de';
  const locale=german?'de-DE':'en-GB';
  const L=(de,en)=>german?de:en;
  const labelIP=L('IP-Liste','IP list');
  const make=(tag,label)=>{const e=document.createElement(tag);if(label!=null)e.textContent=label;return e};
  const bar=make('li'), shadow=make('div');
  bar.append(shadow);
  const root=shadow.attachShadow({mode:'closed'});
  const css=make('style',`
    :host{display:block;width:100%;margin:12px 0;color:var(--text-title,#18243a);font:14px/1.5 system-ui}
    *{box-sizing:border-box} button,input,select{font:inherit;color:inherit;border:1px solid var(--border,#8894a8);border-radius:7px;background:transparent;padding:7px 12px}
    button{cursor:pointer} button:hover:not(:disabled),button.active,.open{background:#45e6d3;color:#08312f;border-color:#45e6d3}
    .open,button.active{font-weight:600}.open:hover:not(:disabled){background:#79f4e3}
    button,select{cursor:pointer}select,option{background:var(--background-card,#fff);color:inherit}
    .badge{font-size:12px;font-weight:600;padding:3px 8px;border-radius:20px;background:#28c7b526;color:inherit}
    .brand,.pair,.pages{display:flex;align-items:center;gap:8px}.pair{justify-content:space-between}
    .brand span,.pair span{min-width:0;overflow-wrap:anywhere}
    .logo{width:22px;height:22px;flex:none;display:grid;place-items:center;border-radius:5px;font:600 12px system-ui;background:#2dbdac24}
    canvas{display:block;width:22px;height:22px}.copy{padding:5px;border-color:transparent;display:flex;align-items:center;gap:4px;flex:none}
    .copy svg{width:16px;height:16px}.copy.ok{background:#45e6d3;color:#08312f}
    .notice{font-size:13px;margin:6px 0}.notice:empty{display:none}
    table{table-layout:fixed}table.domains th:nth-child(1){width:55%}table.domains th:nth-child(2){width:28%}
    tbody tr:hover{background:#36d4be0d}h2{display:flex;gap:9px;align-items:center;flex-wrap:wrap}
    table.live{min-width:810px}.live .brand{margin-top:4px;color:var(--text-subtitle,inherit)}.live .logo,.live canvas{width:18px;height:18px}table.live th:nth-child(1){width:12%}table.live th:nth-child(2){width:21%}
    table.live th:nth-child(3){width:20%}table.live th:nth-child(4),table.live th:nth-child(5){width:11%}
    .live td,.live th{font-size:13px;font-variant-numeric:tabular-nums}
    .live td:nth-child(5){font-weight:650}.live td:last-child{font-size:12px}
    .led{display:inline-block;width:8px;height:8px;background:#28c7b5;border-radius:50%;margin-right:6px}
    [hidden]{display:none!important}.summary{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:8px;margin:9px 0}
    .summary div{border:1px solid var(--divider,#8885);padding:7px 12px;border-radius:9px;background:#28c7b50c;font-size:12px}
    .summary b{display:block;font-size:19px;line-height:1.35;font-variant-numeric:tabular-nums}
    .rule{padding:4px 7px;border-radius:6px;white-space:nowrap;font-size:12px;font-weight:600}
    .ip{background:#45e6d32b;border:1px solid #21bfae88}.dpi{background:#ad94ff30;border:1px solid #a48aff99}
    .maybe{padding:4px 7px;border-color:#db993f99;background:#db993f15;font-size:12px}
    .options{justify-content:space-between;margin:6px 0}.options select{max-width:48vw;padding:4px 8px}
    .details{width:min(480px,91vw)}.details li{margin:8px 0;overflow-wrap:anywhere}
    .details p{line-height:1.5}.details ul{padding-left:20px}
    .live td{padding:6px 8px}.summary+article{max-height:37vh}
    @media(max-width:600px){.summary div{padding:5px;font-size:11px}.summary b{font-size:16px}.options select{max-width:56vw}}
    .explain{display:block;font-size:12px;margin:5px 0}
    @media(max-width:600px){table.domains th:nth-child(1){width:46%}table.domains th:nth-child(2){width:32%}.brand{gap:4px;flex-wrap:wrap}.pair{gap:2px}.pages{gap:4px}section input{flex-basis:100%}h2 .badge{font-size:10px}.copy{padding:3px}}
    button:disabled{opacity:.45;cursor:default} button:focus-visible,input:focus-visible,select:focus-visible{outline:2px solid #1eb9aa}
    dialog{margin:auto;width:min(940px,94vw);max-width:94vw;max-height:90vh;padding:20px;border:0;border-radius:14px;background:var(--background-card,#fff);color:var(--text-title,#18243a);box-shadow:0 12px 60px #0004}
    dialog::backdrop{background:#0b1021a8} h2{margin:0;font-size:19px} section,header,footer{display:flex;align-items:center;gap:8px;flex-wrap:wrap}
    header,footer{justify-content:space-between} section{margin:12px 0} p{font-size:13px;margin:9px 0;opacity:.85}
    input{flex:1;min-width:140px;width:100%} article{overflow:auto;max-height:44vh;margin-bottom:12px}
    table{width:100%;border-collapse:collapse;font:inherit;text-align:left} td,th{padding:8px;border-bottom:1px solid var(--divider,#8885);overflow-wrap:anywhere}
    th{position:sticky;top:0;background:var(--background-card,#fff)}th button{border:0;padding:0;font-weight:600}
    @media(max-width:600px){dialog{padding:12px}button,input,select{padding:6px;font-size:13px}td,th{padding:5px;font-size:12px}article{max-height:33vh}}
  `);
  const button=(s,fn)=>{const b=make('button',s);b.type='button';b.onclick=fn;return b};
  const d=make('dialog'),head=make('header'),tabs=make('section'),tools=make('section'),info=make('p'),area=make('article'),foot=make('footer'),q=make('input');
  d.setAttribute('aria-label',L('Inhaltsfilter-Explorer','Content Filter Explorer'));
  const title=make('h2',L('Inhaltsfilter-Explorer','Content Filter Explorer')),badge=make('span','v0.2.4');
  badge.className='badge';title.append(badge);
  badge.title='FCE v0.2.4';
  function rebuild(){
    const wasOpen=d.open;
    const cached=wasOpen?data:null;
    observer.disconnect();
    document.removeEventListener('visibilitychange',visibility);
    resetLive();
    if(wasOpen)d.close();
    bar.remove();
    build(key,wasOpen,cached);
  }
  head.append(title,button(L('Schließen','Close'),()=>d.close()));
  q.type='search';q.placeholder=L('Domain, App oder IP suchen','Search domains, apps or IPs');q.setAttribute('aria-label',q.placeholder);
  const columns={domains:['Domain','App',L('Regel','Rule')],apps:['App',L('Regel','Rule'),'Domains'],ips:[L('IP-Adresse oder Bereich','IP address or range')],live:[L('Zuletzt ≈','Last seen ≈'),L('Quelle','Source'),L('Ziel-IP','Destination IP'),L('Regel','Rule'),L('Pakete','Packets'),L('DNS- / App-Hinweis','DNS / app hint')]};
  const titles={domains:'Domains',apps:'Apps',ips:L('IP-Einträge','IP entries'),live:L('Live-Protokoll','Live log')};
  let data,key=initialTab,col=0,dir=1,page=0,rows=[],pending=false;
  let pageSize=25;
  const fmt=new Intl.NumberFormat(locale).format;
  const sizes=make('select'),sizeLabel=make('label',L('Pro Seite ','Per page '));
  for(const n of [25,50,100]){const opt=make('option',n);opt.value=String(n);sizes.append(opt)}
  sizes.onchange=()=>{pageSize=Number(sizes.value);page=0;render()};
  sizeLabel.append(sizes);
  const status=make('div');status.className='notice';status.setAttribute('role','status');
  const appIcons=new Map();
  // Only draw pixels from the panel's own images. No icon URL is fetched here.
  function indexIcons(){
    appIcons.clear();
    const list=document.querySelectorAll('.contentprotection-wrapper .app-item:not(.category-item) img.app-icon');
    const loaded=new Map(Array.from(list,img=>[img.src,img]));
    const names=new Map();
    const norm=s=>String(s||'').toLowerCase().replace(/[^a-z0-9]/g,'');
    for(const img of list){
      const label=img.closest('.app-item')?.querySelector('.app-name')?.textContent;
      if(label)names.set(norm(label),img);
    }
    for(const [name] of data.apps){
      const img=names.get(norm(name));if(img)appIcons.set(name,img);
    }
    const card=document.querySelector('.contentprotection-wrapper');
    let vm=card?.__vue__;
    for(let i=0;vm && i<10;i++,vm=vm.$parent){
      const entries=vm.safeGuardConfig?.app_list;
      if(Array.isArray(entries))for(const item of entries){
        if(loaded.has(item.icon))appIcons.set(item.name,loaded.get(item.icon));
      }
    }
  }
  function brand(name){
    const box=make('div'),logo=make('span',name.slice(0,1).toUpperCase());
    box.className='brand';logo.className='logo';logo.setAttribute('aria-hidden','true');
    const img=appIcons.get(name);
    if(img?.complete && img.naturalWidth){
      try{
        const c=make('canvas');c.width=c.height=44;
        const scale=44/Math.max(img.naturalWidth,img.naturalHeight);
        const w=img.naturalWidth*scale,h=img.naturalHeight*scale;
        c.getContext('2d').drawImage(img,(44-w)/2,(44-h)/2,w,h);
        logo.replaceChildren(c);
      }catch{}
    }
    box.append(logo,make('span',name));return box;
  }
  function copyable(value){
    const box=make('div'),text=make('span',value);
    box.className='pair';
    const b=button('',async()=>{
      let ok=false;
      try{await navigator.clipboard.writeText(value);ok=true}catch{
        const tmp=make('textarea');tmp.value=value;tmp.readOnly=true;
        tmp.style.cssText='position:fixed;top:0;left:0;opacity:0';
        d.append(tmp);
        try{tmp.focus();tmp.select();tmp.setSelectionRange(0,value.length);ok=document.execCommand('copy')}catch{}
        finally{tmp.remove();b.focus({preventScroll:true})}
      }
      status.textContent=ok?L('Kopiert · ','Copied · ')+value:L('Bitte manuell kopieren · ','Please copy manually · ')+value;
      b.classList.toggle('ok',ok);
      clearTimeout(status.timer);
      status.timer=setTimeout(()=>{status.textContent=''},2600);
      setTimeout(()=>b.classList.remove('ok'),1400);
    });
    b.className='copy';b.title=L('Kopieren','Copy');b.setAttribute('aria-label',b.title+' '+value);
    b.innerHTML='<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8"><rect x="8" y="8" width="13" height="13" rx="2"/><path d="M5 16H4a1 1 0 0 1-1-1V5a2 2 0 0 1 2-2h10a1 1 0 0 1 1 1v1"/></svg>';
    box.append(text,b);return box;
  }
  const cmp=new Intl.Collator(locale,{numeric:true,sensitivity:'base'});
  const options=make('section'),devices=make('select'),period=make('select'),summary=make('div'),details=make('dialog');
  options.className='options';summary.className='summary';details.className='details';
  details.setAttribute('aria-label',L('Mögliche Domains','Possible domains'));
  const labelFor=(label,select)=>{const l=make('label',label+' ');l.append(select);return l};
  function option(label,value){const el=make('option',label);el.value=value;return el}
  for(const n of [5,15,30,60])period.append(option(n+L(' Min.',' min'),String(n)));
  options.append(labelFor(L('Gerät','Device'),devices),labelFor(L('Verlauf','History'),period));
  options.hidden=summary.hidden=true;
  const source=r=>r[1].split(' · ').pop();
  let selected='',deviceSignature='',saving=false;
  devices.onchange=()=>{selected=devices.value;page=0;render()};
  period.onchange=async()=>{
    if(saving)return;
    saving=true;period.disabled=true;
    try{
      const answer=await window.$rpcRequest('call',['sid','fcelive023','set_retention',{minutes:Number(period.value)}],{timeout:8000});
      if(!answer?.ok)throw Error();
      status.textContent=L('Verlauf für alle Admin-Sitzungen geändert. Nach einem Neustart gelten wieder 5 Minuten.','History changed for all admin sessions. A restart resets it to 5 minutes.');
    }catch{status.textContent=L('Verlauf konnte nicht geändert werden.','Could not update history.')}
    finally{saving=false;period.disabled=false;if(!waiting)fetchLive()}
  };
  function updateDevices(){
    const labels=new Map();
    for(const row of data.live)if(!labels.has(source(row))||row[1].includes(' · '))labels.set(source(row),row[1]);
    if(selected&&!labels.has(selected))labels.set(selected,selected);
    const sorted=[...labels].sort((a,b)=>cmp.compare(a[1],b[1]));
    const sig=JSON.stringify(sorted);
    if(sig!==deviceSignature){
      devices.replaceChildren(option(L('Alle Geräte','All devices'),''),...sorted.map(([ip,label])=>option(label,ip)));
      devices.value=selected;deviceSignature=sig;
    }
  }
  function showCandidates(row){
    details.setAttribute('aria-label',L('Mögliche Domains','Possible domains'));
    const header=make('header'),ul=make('ul');
    header.append(make('h2',L('Mögliche Domains','Possible domains')),button(L('Schließen','Close'),()=>details.close()));
    for(const name of row.candidates){
      const li=make('li'),app=hint(name).split(' · ')[1];
      li.append(copyable(name));if(app)li.append(brand(app));ul.append(li);
    }
    details.replaceChildren(header,make('p',L('Ziel ','Destination ')+row[2]+L(' · DNS-Hinweise aus dem gesamten Netzwerk zum Zeitpunkt der letzten Aktualisierung.',' · Network-wide DNS hints at the last refresh.')),ul,
      make('p',row.extra?L('Weitere Namen sind möglich. Aufgelistet sind nur passende Filterdomains.','Other names are possible. Only domains matching the filter are listed.'):L('Die IP wird von mehreren Domains genutzt. Welche das Gerät angefragt hat, bleibt offen.','Several domains share this IP. The domain requested by this device is unknown.')));
    details.showModal();
  }
  function showNetify(row){
    const heading=L('Was bedeutet Netify?','What does Netify mean?');
    const header=make('header'),list=make('ul');
    header.append(make('h2',heading),button(L('Schließen','Close'),()=>details.close()));
    for(const [label,value] of [
      [L('Zuletzt ≈','Last seen ≈'),new Date(row[0]*1000).toLocaleTimeString(locale,{hour12:false})],
      [L('Quelle','Source'),row[1]],
      [L('Ziel-IP','Destination IP'),row[2]],
      [L('Pakete','Packets'),fmt(row[4])]
    ]){
      const item=make('li');item.append(make('strong',label+' · '),make('span',value));list.append(item);
    }
    details.setAttribute('aria-label',heading);
    details.replaceChildren(header,
      make('p',L('Netify ist die Erkennungssoftware, die der Router für Anwendungen und Verkehrskategorien nutzt. Sie untersucht Merkmale des Netzwerkverkehrs. Das nennt sich Deep Packet Inspection (DPI).','Netify is the software the router uses to identify applications and traffic categories. It examines characteristics of network traffic, a process called Deep Packet Inspection (DPI).')),
      make('p',L('Dieser Treffer stammt aus der Firewallregel für die Verbindungsmarkierung „netify-block“. Der Router hat Pakete einer so markierten Verbindung verworfen. Die Markierung wird anhand der eingerichteten Sperrregeln gesetzt.','This hit comes from the firewall rule for the “netify-block” connection label. The router dropped packets belonging to a connection with this label. The label is applied according to the configured blocking rules.')),
      list,
      make('p',L('FCE erhält hier keine genaue App oder Filterkategorie von Netify. Aus diesem Treffer allein lässt sich deshalb auch keine schädliche Webseite ableiten. Die Paketanzahl zählt verworfene Pakete in dieser Gruppe.','FCE does not receive the exact application or filter category from Netify here. This hit alone does not establish that a website is malicious. The packet count counts dropped packets in this group.')),
      make('p',L('Eine Verbindung kann Pakete in beide Richtungen haben. Quelle und Ziel dieser Zeile zeigen die Paketrichtung und verraten nicht, wer die Verbindung begonnen hat.','A connection can carry packets in both directions. The source and destination in this row show the packet direction and do not establish who started the connection.')),
      make('p',row[5]==='–'?L('Für diesen Treffer ist derzeit kein DNS-Hinweis verfügbar.','No DNS hint is currently available for this hit.'):L('Der DNS- / App-Hinweis in der Tabelle stammt aus netzweiten DNS-Daten. Er ist keine von Netify bestätigte Zuordnung für diese Verbindung.','The DNS / app hint in the table comes from network-wide DNS data. It is not a mapping confirmed by Netify for this connection.')));
    details.showModal();
  }
  function totals(){
    const names=new Set();
    for(const row of rows)if(row[5]!=='–'&&row[5]!==L('Mehrdeutig','Ambiguous'))names.add(row[5].split(' · ')[0]);
    const metric=(title,n)=>{const card=make('div',title);card.append(make('b',fmt(n)));return card};
    summary.replaceChildren(metric(L('Pakete','Packets'),rows.reduce((n,r)=>n+r[4],0)),metric(L('Quell-IPs','Source IPs'),new Set(rows.map(source)).size),metric(L('Domainhinweise','Domain hints'),names.size));
  }
  let timer=0,epoch=0,context='',waiting=false;
  const liveInfo=make('p');
  liveInfo.setAttribute('role','status');
  const pause=button('Pause',()=>{waiting=!waiting;pause.textContent=waiting?L('Fortsetzen','Resume'):'Pause';if(waiting){cancel();liveInfo.textContent=L('Ansicht pausiert. Die Erfassung auf dem Router läuft unabhängig weiter.','View paused. Collection on the router continues.')}else fetchLive()});
  pause.hidden=true;
  function cancel(){epoch++;clearTimeout(timer)}
  function resetLive(){cancel();waiting=false;pause.textContent='Pause';liveInfo.textContent='';pause.hidden=true;options.hidden=summary.hidden=true;if(details.open)details.close()}
  function hint(name){
    if(!name)return '–';
    if(name==='?')return L('Mehrdeutig','Ambiguous');
    const parts=name.split('.');
    while(parts.length>1){
      const apps=domainMap.get(parts.join('.'));
      if(apps)return name+(apps.size===1?' · '+[...apps][0]:L(' · mehrere Apps',' · multiple apps'));
      parts.shift();
    }
    return name;
  }
  const domainMap=new Map();
  async function fetchLive(){
    cancel();
    if(!data||key!=='live'||waiting||!d.open||document.hidden)return;
    const id=epoch;
    try{
      const answer=await window.$rpcRequest('call',['sid','fcelive023','get_live',{}],{timeout:8000});
      if(id!==epoch)return;
      const active=answer.state==='on';
      const list=Array.isArray(answer.rows)?answer.rows:[];
      data.live=active?list.map(r=>Object.assign([r[0],r[1],r[2],r[3]==='IP-Liste'?labelIP:r[3],Number(r[4]),hint(r[5])],{candidates:Array.isArray(r[6])?r[6]:[],extra:!!r[7]})):[];
      updateDevices();
      if(!saving){period.value=String(answer.minutes||5);period.disabled=!active}
      if(active){
        liveInfo.replaceChildren();
        const led=make('span');led.className='led';
        liveInfo.append(led,make('span',L('Aktiv · ','Active · ')+fmt(list.length)+L(' Gruppen · Aktualisierung alle 5 s',' groups · Refreshing every 5 s')));
        const label=answer.dns==='on'?L('DNS aktiv · ','DNS active · ')+fmt(answer.events)+L(' IPv4-Antworten seit Start',' IPv4 answers since start'):answer.dns==='stale'?L('DNS-Dienst antwortet nicht','DNS service unresponsive'):L('DNS aus','DNS off');
        liveInfo.append(make('span',' · '+label));
        if(answer.limited)liveInfo.append(make('strong',L(' · DNS-Speicher voll, Zuordnung eingeschränkt.',' · DNS cache full. Some hints may be missing.')));
        if(['IP-Liste','Netify'].some(t=>list.filter(r=>r[3]===t).length>=500))liveInfo.append(make('strong',L(' · Kapazität erreicht, weitere Ziele können fehlen.',' · Capacity reached. Some destinations may be missing.')));
      }else liveInfo.textContent=({off:L('Erfassung aus. Siehe Installationsanleitung.','Monitoring off. See the installation guide.'),missing:L('Filterregeln fehlen oder wurden neu geladen. Status prüfen.','Filter missing or reloaded. Check status.'),denied:L('Admin-Anmeldung erforderlich.','Admin login required.'),format:L('Zählerformat konnte nicht gelesen werden. Bitte prüfen.','Unable to read counters. Check status.')})[answer.state]||L('Status unbekannt','Unknown status');
      const top=area.scrollTop,left=area.scrollLeft;
      render();area.scrollTop=top;area.scrollLeft=left;
    }catch{
      if(id===epoch){liveInfo.textContent=L('Keine Verbindung zum Live-Protokoll. Neuer Versuch in 5 s.','Live log unavailable. Retrying in 5 s.');data.live=[];render()}
    }finally{
      if(id===epoch)timer=setTimeout(fetchLive,5000);
    }
  }
  d.addEventListener('close',()=>{resetLive();data=null;rows=[];for(const node of [area,summary,devices,details])node.replaceChildren();selected='';q.value='';status.textContent=''});
  function visibility(){if(document.hidden)cancel();else if(key==='live'&&d.open)fetchLive()}
  document.addEventListener('visibilitychange',visibility);
  const csv=button('CSV',()=>{
    const quote=s=>{s=String(s);if(/^[\s]*[=+@-]/.test(s))s="'"+s;return '"'+s.replace(/"/g,'""')+'"'};
    const content=[columns[key],...(key==='live'?rows.map(([t,...rest])=>[new Date(t*1000).toISOString(),...rest]):rows)].map(r=>r.map(quote).join(';')).join('\r\n');
    const a=make('a');a.href=URL.createObjectURL(new Blob(['\ufeff',content],{type:'text/csv;charset=utf-8'}));
    a.download='Flint4-'+key+'.csv';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),2000);
  });
  function render(){
    if(!data)return;
    const term=q.value.toLowerCase().trim();
    rows=data[key].filter(r=>(key!=='live'||!selected||source(r)===selected)&&(r.some(x=>String(x).toLowerCase().includes(term))||r.candidates?.some(x=>x.includes(term)))).sort((a,b)=>dir*cmp.compare(a[col],b[col]));
    if(key==='live')totals();
    page=Math.max(0,Math.min(page,Math.ceil(rows.length/pageSize)-1));csv.disabled=!rows.length;
    const table=make('table'),h=table.createTHead().insertRow(),body=table.createTBody();
    table.className=key;
    columns[key].forEach((label,i)=>{
      const th=make('th');th.append(button(label+(i===col?(dir===1?' ↑':' ↓'):''),()=>{dir=i===col?-dir:1;col=i;page=0;render()}));h.append(th);
    });
    const start=page*pageSize;
    rows.slice(start,start+pageSize).forEach(r=>{const tr=body.insertRow();r.forEach((x,i)=>{
      const cell=tr.insertCell();
      if((i===0 && (key==='domains'||key==='ips'))||(i===2 && key==='live'))cell.append(copyable(x));
      else if((key==='apps' && i===0)||(key==='domains' && i===1))cell.append(brand(x));
      else if(key==='live' && i===3){
        const pill=x==='Netify'?button(x,()=>showNetify(r)):make('span',x);
        pill.className='rule '+(x==='Netify'?'dpi':'ip');
        if(x==='Netify'){
          pill.title=L('Netify und diesen Treffer erklären','Explain Netify and this hit');
          pill.setAttribute('aria-label',pill.title);pill.setAttribute('aria-haspopup','dialog');
        }
        cell.append(pill);
      }
      else if(key==='live' && i===5 && x===L('Mehrdeutig','Ambiguous')){
        const b=button(L('Mehrdeutig','Ambiguous'),()=>showCandidates(r));b.className='maybe';b.title=L('Mögliche Domains anzeigen','Show possible domains');cell.append(b);
      }
      else if(key==='live' && i===5){
        const [name,app]=x.split(' · ');
        cell.append(make('span',name));
        if(app)cell.append(app===L('mehrere Apps','multiple apps')?make('small',L(' · mehrere Apps',' · multiple apps')):brand(app));
        if(x!=='–')cell.title=L('DNS-Hinweis aus dem Netzwerk. Keine Bestätigung für dieses Gerät.','Network-wide DNS hint. Unconfirmed for this device.');
      }
      else if(key==='live' && i===0)cell.textContent=new Date(x*1000).toLocaleTimeString(locale,{hour12:false});
      else cell.textContent=typeof x==='number'?fmt(x):x;
    })});
    area.replaceChildren(rows.length?table:make('p',L('Keine passenden Einträge.','No matching entries.')));area.scrollTop=0;
    const prev=button(L('Zurück','Previous'),()=>{page--;render()}),next=button(L('Weiter','Next'),()=>{page++;render()});
    prev.disabled=!page;next.disabled=start+pageSize>=rows.length;
    const pages=make('div');pages.className='pages';
    pages.append(prev,make('span',rows.length?fmt(start+1)+'–'+fmt(Math.min(start+pageSize,rows.length))+L(' von ',' of ')+fmt(rows.length):L('0 Treffer','0 matches')),next);
    foot.replaceChildren(sizeLabel,pages);
  }
  function select(k){
    resetLive();status.textContent='';key=k;page=col=0;dir=key==='live'?-1:1;q.value='';
    pause.hidden=options.hidden=summary.hidden=key!=='live';selected='';deviceSignature='';devices.value='';
    info.textContent=key==='live'?L('Letzter Treffer je Quelle, Ziel und Regel. Der Verlauf behält die letzte Paketgruppe im RAM. DNS-Hinweise gelten netzweit und können früher verfallen.','Last hit by source, destination and rule. Only the latest group is kept in RAM. DNS hints apply across the network and may expire earlier.'):context;
    if(key==='live'){period.disabled=true;liveInfo.textContent=L('Status wird geladen …','Loading status …');data.live=[];fetchLive()}
    tabs.replaceChildren(...Object.keys(columns).map(t=>{
      const b=button(t==='live'?titles[t]:titles[t]+' · '+fmt(data[t].length),()=>select(t));b.classList.toggle('active',key===t);return b;
    }));render();
  }
  const refresh=button(L('Aktualisieren','Refresh'),()=>{if(key==='live' && data){waiting=false;pause.textContent='Pause';fetchLive()}else load()});
  async function load(cached){
    if(pending)return;
    resetLive();pending=true;data=null;refresh.disabled=csv.disabled=q.disabled=true;
    for(const node of [area,tabs,foot,summary,devices,details])node.replaceChildren();
    info.textContent=L('Filterregeln werden gelesen …','Reading filter rules …');
    try{
      const r=cached||await window.$rpcRequest('call',['sid','fce','get_snapshot',{}],{timeout:15000});
      if(!d.open)return;
      if(r?.denied){info.textContent=L('Bitte erneut als Administrator anmelden.','Please sign in again as administrator.');return}
      if(r?.failed){info.textContent=L('Router konnte die Filterregeln nicht lesen. Bitte aktualisieren.','Router could not read filter rules. Please refresh.');return}
      const rpcVersion=typeof r?.version==='string' && /^[a-z0-9._+-]{1,48}$/i.test(r.version)
        ?r.version:L('unbekannt','unknown');
      // Validate the stable snapshot shape below. A UI asset can briefly see
      // the previous, schema-compatible RPC response after a panel change.
      for(const k of ['domains','apps','ips','notes'])if(!Array.isArray(r[k])){
        if(!r[k]||typeof r[k]!=='object'||Object.keys(r[k]).length)throw Error();r[k]=[];
      }
      const string=x=>typeof x==='string';
      const valid=(list,...checks)=>list.every(row=>Array.isArray(row)&&row.length===checks.length&&checks.every((check,i)=>check(row[i])));
      if(!valid(r.apps,string,string,n=>Number.isSafeInteger(n)&&n>=0)||
         !valid(r.domains,string,string,string)||!valid(r.ips,string)||!r.notes.every(string)){
        info.textContent=L('Ungültige Filterdaten für Version ','Invalid snapshot for version ')+r.version;
        return;
      }
      badge.title='FCE v0.2.4 · RPC '+rpcVersion+' · Live fcelive023';
      data=r;data.live=[];indexIcons();domainMap.clear();
      for(const [domain,app] of r.domains){
        const name=domain.toLowerCase();
        if(!domainMap.has(name))domainMap.set(name,new Set());
        domainMap.get(name).add(app);
      }
      const notes=r.notes.map(n=>n.includes('ohne statische App-Liste')?L('Für manche Filterkategorien gibt es keine feste App-Liste.','Some categories have no fixed app list.'):n==='IP-Liste nicht vollständig lesbar'?L(n,'Partial IP list'):L(n,'Unmapped filter rule'));
      context=[L('Die Liste zeigt, welche Domains den Filterregeln zugeordnet sind. Einzelne Zugriffe werden hier nicht angezeigt. Die IP-Einträge kommen aus der Firewall.','Domains associated with filter rules. IP entries come from the firewall. These lists do not show browsing history.'),...new Set(notes)].join(' ');
      q.disabled=false;select(key);
    }catch{info.textContent=L('Daten nicht verfügbar. Admin-Anmeldung und Explorer-Installation prüfen.','Data unavailable. Check your admin login and installation.')}
    finally{pending=false;refresh.disabled=false}
  }
  q.oninput=()=>{page=0;render()};
  tools.append(q,pause,refresh,csv);d.append(head,info,tabs,tools,options,liveInfo,status,summary,area,foot,details);
  const open=button(L('Inhaltsfilter-Explorer öffnen','Open Content Filter Explorer'),()=>{d.showModal();load()});
  open.className='open';root.append(css,open,d);
  function mount(){
    const anchor=document.querySelector(anchorSelector);
    if(!anchor){if(d.open)d.close();bar.remove();resetLive();appIcons.clear();domainMap.clear();data=null;return}
    if((resolveLanguage(anchor)==='de')!==german){rebuild();return}
    if(anchor.nextElementSibling!==bar)anchor.after(bar);
  }
  const observer=new MutationObserver(mount);
  observer.observe(document.body,{childList:true,subtree:true,characterData:true});mount();
  if(reopen){d.showModal();load(snapshot);snapshot=null}
  }
  build('domains',false);
})();
