// Offline fixture only. Never copied to the router.
(() => {
  const snapshot = {
    version: '0.2.3-rc.2',
    apps: [['sample-ads','App',2],['sample-stats','App',1]],
    domains: [['east.example.test','sample-ads','App'],
              ['west.example.test','sample-ads','App'],
              ['metrics.example.test','sample-stats','App']],
    ips: [['198.51.100.8'],['203.0.113.17']],
    notes: []
  };
  let minutes = 5;
  window.$rpcRequest = async (op,[sid,module,method,args]) => {
    if (op !== 'call' || sid !== 'sid') throw Error('Unsupported request');
    if (module === 'fce' && method === 'get_snapshot') return {...snapshot};
    if (module !== 'fcelive023') throw Error('Unknown module');
    if (method === 'set_retention') {
      minutes = args.minutes;
      return {ok:true};
    }
    if (method !== 'get_live') throw Error('Unknown method');
    const t = Math.floor(Date.now()/1000);
    return { state:'on', dns:'on', events:24, minutes, rows:[
      [t-2,'Laptop · 192.0.2.12','198.51.100.8','IP-Liste',41,'?',
       ['east.example.test','west.example.test'],false],
      [t-6,'Tablet · 192.0.2.15','203.0.113.17','IP-Liste',9,'metrics.example.test'],
      [t-30,'Laptop · 192.0.2.12','203.0.113.90','Netify',2,'']
    ]};
  };
})();
