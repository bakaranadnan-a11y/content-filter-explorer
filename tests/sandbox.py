"""Simulate one stock router in a temporary directory. No SSH or nft calls to the host."""
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile

repo = Path(__file__).resolve().parents[1]
stock = b'<html><body>test firmware</body></html>\n'
stock_hash = hashlib.sha256(stock).hexdigest()
original_chain = """table inet filter {
 chain parental_control { # handle 5
  type filter hook forward priority mangle - 10; policy accept;
  ip daddr @GL_DPI_BLOCK counter name "block" drop # handle 6
  ct label "netify-allow" counter packets 0 bytes 0 accept # handle 7
  ct label "netify-block" counter name "block" drop # handle 8
 }
}
"""
active_chain = original_chain.replace('  ip daddr', '''  ip daddr @GL_DPI_BLOCK update @fce023_ip { ip saddr . ip daddr timeout 5m counter } comment "fce023-ip" # handle 23
  ip daddr''').replace('  ct label "netify-block"', '''  ct label "netify-block" update @fce023_dpi { ip saddr . ip daddr timeout 5m counter } comment "fce023-dpi" # handle 24
  ct label "netify-block"''')

def write(name, data, executable=False):
    path = root / name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(data)
    if executable:
        path.chmod(0o755)
    return path

def run(*command, success=True):
    result = subprocess.run(command, cwd=root/'pkg', env=env, text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=15)
    if (result.returncode == 0) != success:
        raise AssertionError((command, result.returncode, result.stdout))
    return result.stdout

def action(mode, success=True):
    for name in ('source','target'):
        shutil.rmtree(root/'pkg'/name,ignore_errors=True)
    return run('sh', 'router.sh', mode, success=success)

with tempfile.TemporaryDirectory(prefix='fce-test-') as tmp:
    root = Path(tmp).resolve()
    # Always rewrite the package copy, including all absolute router paths.
    env = dict(os.environ, BOX=str(root), PATH=str(root/'bin')+':'+os.environ['PATH'])
    for directory in ['www/js', 'usr/lib/oui-httpd/rpc', 'etc/init.d', 'root']:
        (root/directory).mkdir(parents=True)
    for file in (repo/'router').iterdir():
        if file.name == 'manifest':
            continue
        code = re.sub(r'(?<![a-zA-Z0-9_])/(www|tmp|etc|usr|root)(?=/|\s|$|["\x27])',
                      lambda m: str(root)+m[0], file.read_text(), flags=re.M)
        code = code.replace('4e87911beee74359c73bcd1c65b2dc5ed14db458c6213f7535118f94ff9211a6', stock_hash)
        for tag in ['e02cd6292acd27e230ad1ed38347c73bef6462285aa4538755e535c91594ecff',
                    '1ee24aff1241655ca5a96fb4c17cbbf3795e20e133952ce2a57a309c198c7b92']:
            code = code.replace(tag, stock_hash)
        if file.name == 'service':
            code = '''#!/bin/sh
set -eu
cd "$BOX"
case "$1" in
  start) mkdir -p -m 700 tmp/fce023; touch running
    [ ! -f fail-start ] || exit 17
    (cd tmp/fce023; sh "$BOX/usr/lib/fce023/tick.sh")
    echo "$(date +%s) 0 0 0" >tmp/fce023/state;;
  running|status) test -f running;;
  stop) rm -f running;;
  enabled) test -f enabled;;
  disable) rm -f enabled;;
  enable) touch enabled;;
  *) exit 99;;
esac
'''
        write('pkg/'+file.name, code)
    home = write('www/gl_home.html', stock.decode())
    write('www/views/gl-sdk4-ui-contentprotection.common.js.gz', stock.decode())
    write('usr/lib/lua/oui/rpc.lua', stock.decode())
    board = write('tmp/sysinfo/board_name','glinet,gl-be14000')
    write('etc/openwrt_release',"DISTRIB_REVISION='r32295+935-c25265953b'\n")
    fw = write('etc/version.type','beta7')
    write('etc/netifyd/nfa-block.d/10-app-content-protection.conf',"app=='sample';\n")
    write('etc/netifyd/netify-categories.json','{}')
    write('etc/netifyd/netify-apps.conf','app:1:netify.sample\ndom:1:ads.example.test\n')
    write('tmp/run/dnsmasq/gl_dpi.conf','nftset=/ads.example.test/4#inet#filter#GL_DPI_BLOCK\n')
    chain = write('rules',original_chain)
    write('active',active_chain)
    write('original',original_chain)
    write('bin/nft','''#!/bin/sh
set -eu
case "$*" in
  "-a list chain inet filter parental_control") cat "$BOX/rules";;
  "list sets inet") for name in fce023_ip fce023_dpi; do
      if [ -f "$BOX/$name" ]; then cat "$BOX/$name"; fi
    done;;
  "-a list table inet filter") cat "$BOX/rules"; if [ -f "$BOX/other-reference" ]; then cat "$BOX/other-reference"; fi;;
  "list set inet filter fce023_ip") cat "$BOX/fce023_ip";;
  "list set inet filter fce023_dpi") cat "$BOX/fce023_dpi";;
  "list set inet filter GL_DPI_BLOCK") echo 'set GL_DPI_BLOCK { elements = { 203.0.113.23 } }';;
  "-n list set inet filter fce023_ip") echo 'set fce023_ip { elements = { 192.0.2.1 . 203.0.113.23 counter packets 17 bytes 800 expires 299s } }';;
  "-n list set inet filter fce023_dpi") echo 'set fce023_dpi { }';;
  "-c -f plan") grep -q 'handle 6 ip daddr' plan; grep -q 'handle 8 ct label' plan
    for name in fce023_ip fce023_dpi; do
      if [ -f "$BOX/$name" ]; then ! grep -q "^create set inet filter $name " plan || exit 89
      elif grep -q 'fce023-' plan; then grep -q "^create set inet filter $name " plan || exit 89; fi
    done
    if grep -Eq 'drop|accept|flush' plan; then exit 87; fi;;
  "-c -f undo") if grep -q '^delete rule ' undo; then
      grep -q 'handle 23$' undo; grep -q 'handle 24$' undo
      test "$(wc -l <undo)" -eq 4
    else
      test -s undo; ! grep -Ev '^delete set inet filter fce023_(ip|dpi)$' undo
    fi;;
  "-f plan") cp "$BOX/active" "$BOX/rules";;
  "-f undo") cp "$BOX/original" "$BOX/rules"; rm -f "$BOX/fce023_ip" "$BOX/fce023_dpi";;
  *) echo "Unexpected nft $*" >&2; exit 98;;
esac
''',True)
    for name, body in {'id':'echo 0','flock':'exit 0','sleep':'exit 0','uci':'echo 1',
                       'ubus':'echo dnsmasq.dns','ls':"echo 'drwx------ 2 0 0 test'",
                       'ssh':'touch "$BOX/ssh-called"; exit 91'}.items():
        write('bin/'+name,'#!/bin/sh\n'+body+'\n',True)
    write('mock.lua','''package.loaded.cjson={decode=function() return {} end}
package.loaded.ubus={connect=function() return {subscribe=function() end} end}
package.loaded.uloop={init=function() end,timer=function()return {set=function()end,cancel=function()end} end}
''')
    env['LUA_INIT']='@'+str(root/'mock.lua')
    # No production path is allowed through the sandbox boundary.
    for path in (root/'pkg').iterdir():
        if path.name not in ['perf.sh','fce.js']:
            assert not re.search(r'(?<![\w/])/(www|tmp|usr|etc|root)(/|\s|$)',path.read_text().replace(str(root),'BOX')),path
    for args in [('install',),('install','-V'),('install','bad host'),('bad','test')]:
        run('sh',str(repo/'flint4.sh'),*args,success=False)
    assert not (root/'ssh-called').exists()
    # Check that the host builds the expected tarball without contacting any router.
    write('bin/ssh', '''#!/bin/sh
set -eu
[ "$1" = -T ] && [ "$2" = root@192.0.2.1 ]
case "$3" in *'sh router.sh check') ;; *) exit 99;; esac
tar -tf - >"$BOX/payload"
''', True)
    run('sh',str(repo/'flint4.sh'),'check','192.0.2.1')
    assert set((root/'payload').read_text().splitlines()) == {
        'manifest', 'core.lua', 'dns.lua', 'fce', 'fce.js', 'live', 'observe.sh',
        'perf.sh', 'router.sh', 'service', 'tick.sh', 'watch.sh', 'upgrade.sh', 'sources.sha', 'rc3.original'}

    board.write_text('other')
    action('install',False)
    board.write_text('glinet,gl-be14000')
    fw.write_text('beta8')
    action('install',False)
    fw.write_text('beta7')
    home.write_text('different')
    action('install',False)
    home.write_bytes(stock)
    conflict=write('usr/lib/oui-httpd/rpc/fce','previous code')
    action('install',False)
    assert conflict.read_text()=='previous code'
    conflict.unlink()
    chain.write_text(original_chain.replace('ct label "netify-allow"','ct label "changed"'))
    action('install',False)
    chain.write_text(original_chain)
    assert 'Preflight passed' in action('check')
    assert home.read_bytes()==stock and not conflict.exists()
    # Inject a write failure after staging, verify automatic cleanup.
    cp=write('bin/cp','#!/bin/sh\nif [ "$1" = live ]; then exit 17; fi\nexec /bin/cp "$@"\n',True)
    action('install',False)
    cp.unlink()
    assert home.read_bytes()==stock and not (root/'usr/lib/fce023').exists()
    assert 'Installed.' in action('install')
    assert home.read_text().count('fce-023.js')==1 and not (root/'running').exists()
    action('install',False)
    action('enable',False)
    action('start')
    assert chain.read_text()==active_chain and not (root/'enabled').exists()
    chain.write_text(original_chain)
    run('sh','-c','cd "$BOX/tmp/fce023" && sh "$BOX/usr/lib/fce023/tick.sh"')
    assert chain.read_text()==active_chain
    # A GL.iNet firewall rebuild can leave either or both observer sets behind.
    def orphan(name,extra=''):
        return write(name, 'table inet filter {\n set '+name+' {\n'
                     '  type ipv4_addr . ipv4_addr\n  size 500\n  flags dynamic,timeout\n  timeout 5m\n'+extra+' }\n}\n')
    tick=['sh','-c','cd "$BOX/tmp/fce023" && sh "$BOX/usr/lib/fce023/tick.sh"']
    ipset=orphan('fce023_ip')
    chain.write_text(original_chain)
    run(*tick)
    assert chain.read_text()==active_chain
    chain.write_text(original_chain)
    dpiset=orphan('fce023_dpi','  elements = { 192.0.2.1 . 203.0.113.23 counter packets 17 bytes 800 expires 299s,\n  192.0.2.2 . 203.0.113.23 counter packets 4 bytes 200 expires 298s }\n')
    run(*tick)
    assert chain.read_text()==active_chain
    chain.write_text(original_chain)
    valid_set=ipset.read_text()
    ipset.write_text(valid_set.replace('size 500','size 100'))
    run(*tick,success=False)
    assert chain.read_text()==original_chain
    ipset.write_text(valid_set)
    reference=write('other-reference','ip daddr @fce023_ip drop\n')
    run(*tick,success=False)
    assert chain.read_text()==original_chain
    reference.unlink()
    # Stop can clean up sets left after a chain rebuild.
    action('stop')
    assert not ipset.exists() and not dpiset.exists()
    action('start')
    assert chain.read_text()==active_chain
    action('enable')
    assert (root/'enabled').exists()
    action('disable')
    assert (root/'running').exists() and not (root/'enabled').exists()
    run('lua',str(repo/'tests/core.lua'))
    chain.write_text(active_chain.replace('fce023-ip','unrelated'))
    tick=['sh','-c','cd "$BOX/tmp/fce023" && sh "$BOX/usr/lib/fce023/tick.sh"']
    run(*tick,success=False)
    assert 'unrelated' in chain.read_text()
    action('stop',False)
    assert 'unrelated' in chain.read_text()
    chain.write_text(active_chain)
    action('stop')
    assert chain.read_text()==original_chain and not (root/'tmp/fce023').exists()
    action('start')
    js=root/'www/js/fce-023.js'
    original_js=js.read_text()
    js.write_text('changed')
    action('remove',False)
    assert js.read_text()=='changed'
    js.write_text(original_js)
    action('remove')
    assert chain.read_text()==original_chain and home.read_bytes()==stock
    assert not any((root/path).exists() for path in ['enabled','running','tmp/fce023',
      'www/js/fce-023.js','usr/lib/fce023','etc/init.d/fce023','usr/lib/oui-httpd/rpc/fce',
      'usr/lib/oui-httpd/rpc/fcelive023'])
    print('Sandbox passed: preflight, conflicts, failed copy, install, live data, controls, drift, removal')

    # Pin simulated inputs to their own hashes. Production pins stay untouched.
    def digest(path):
        return hashlib.sha256(path.read_bytes()).hexdigest()

    def install_fixture(ver):
        lib = root / ('usr/lib/fce'+ver)
        if ver == '022':
            write('root/flint4-fce-0.1.0/original',stock.decode())
        else:
            write('usr/lib/fce023/original',stock.decode())
        home.write_text(stock.decode().replace('</body>',f'<script src="/js/fce-{ver}.js"></script></body>'))
        targets={'service':'etc/init.d/fce'+ver, 'fce':'usr/lib/oui-httpd/rpc/fce',
                 'fce.js':'www/js/fce-'+ver+'.js','live':'usr/lib/oui-httpd/rpc/fcelive'+ver}
        parts=['core.lua','dns.lua','observe.sh','tick.sh','watch.sh']
        targets.update({p:'usr/lib/fce'+ver+'/'+p for p in parts})
        files={}
        for name,dest in targets.items():
            value=(root/'pkg'/name).read_text()
            if name in ('fce','fce.js'): value=value.replace('0.2.4','0.2.3-rc.2')
            if ver=='023' and name=='observe.sh':
                value += '\n# Previous observer fixture\n'
            if ver=='022':
                value='legacy '+name
                if name=='service':
                    value="""#!/bin/sh
cd "$BOX"
case "$1" in
  start) touch old-running; sed s/fce023/fce020/g active >rules;;
  running) test -f old-running;;
  stop) rm -f old-running;;
  enabled) test -f old-enabled;;
  disable) rm -f old-enabled;;
  enable) touch old-enabled;;
esac
"""
            files[name]=write(dest,value,name=='service')
        write('pkg/sources.sha',''.join(f'{ver} {n} {digest(p)}\n' for n,p in files.items()))
        order=['service','live']+(['fce'] if ver=='023' else [])+['fce.js']+parts
        paths=[home]+[files[n] for n in order]
        active=lib/'active.sha'
        active.write_text(''.join(f'{digest(p)}  {p}\n' for p in paths))
        return {p:p.read_bytes() for p in [home,active,*files.values()]}

    def unchanged(snapshot):
        for path, data in snapshot.items():
            assert path.read_bytes()==data, path

    action('rollback',False)
    rc2=install_fixture('023')
    assert 'No changes' in action('upgrade-check')
    unchanged(rc2)
    action('upgrade')
    action('upgrade',False)
    action('remove',False)
    save=Path((root/'usr/lib/fce023/previous').read_text().strip())
    before=(save/'fce').read_bytes()
    (save/'fce').write_text('damaged')
    action('rollback',False)
    assert 'v0.2.4' in js.read_text()
    (save/'fce').write_bytes(before)
    action('rollback')
    unchanged(rc2)
    # Force failure after the first atomic replacement.
    mv=write('bin/mv','''#!/bin/sh
if [ "$2" = "$BOX/usr/lib/oui-httpd/rpc/fce" ]; then exit 18; fi
exec /bin/mv "$@"
''',True)
    assert 'Previous version restored' in action('upgrade',False)
    mv.unlink()
    unchanged(rc2)
    for path in rc2:
        if path!=home:
            path.unlink()
    shutil.rmtree(root/'usr/lib/fce023')
    legacy=install_fixture('022')
    action('upgrade')
    assert not (root/'running').exists()
    action('rollback')
    unchanged(legacy)
    write('old-running','')
    write('old-enabled','')
    write('tmp/fce022/minutes','15')
    old_rules=active_chain.replace('fce023','fce020')
    chain.write_text(old_rules.replace('fce020-ip','changed'))
    action('upgrade',False)
    chain.write_text(old_rules)
    conflict.write_text('changed')
    action('upgrade',False)
    conflict.write_bytes(legacy[conflict])
    assert 'No changes' in action('upgrade-check')
    unchanged(legacy)
    broken=write('fail-start','')
    result=action('upgrade',False)
    assert 'Previous version restored' in result,result
    broken.unlink()
    unchanged(legacy)
    assert chain.read_text()==old_rules and (root/'old-enabled').exists() and (root/'old-running').exists()
    action('upgrade')
    # Simulate an existing RC3 UI 2 installation while monitoring is running.
    installed=root/'usr/lib/fce023/active.sha'
    pointer=(root/'usr/lib/fce023/previous').read_bytes()
    observer=root/'usr/lib/fce023/observe.sh'
    current={p:p.read_bytes() for p in (js,conflict,observer,installed)}
    for path in (js,conflict,observer):
        old=digest(path)
        path.write_bytes(path.read_bytes()+b'\n# Previous RC3 fixture\n')
        installed.write_text(installed.read_text().replace(old,digest(path)))
    pins=root/'pkg/sources.sha'
    pins.write_text(pins.read_text()+f'rc3 fce {digest(conflict)}\nrc3 ui2 {digest(js)}\nrc3 observer_hotfix {digest(observer)}\n')
    # Reproduce the actual earlier hotfix: its observer checksum uses one space.
    installed.write_text(installed.read_text().replace(digest(observer)+'  ',digest(observer)+' '))
    before={p:p.read_bytes() for p in (js,conflict,observer,installed)}
    installed.write_bytes(before[installed]+before[installed].splitlines(keepends=True)[0])
    action('final-check',False)
    installed.write_bytes(before[installed])
    assert 'update check passed' in action('final-check')
    unchanged(before)
    mv=write('bin/mv','''#!/bin/sh
if [ "$2" = "$BOX/usr/lib/fce023/active.sha" ]; then exit 19; fi
exec /bin/mv "$@"
''',True)
    assert 'Previous files restored' in action('final-update',False)
    mv.unlink(); unchanged(before)
    action('final-update'); unchanged(current)
    assert (root/'usr/lib/fce023/previous').read_bytes()==pointer
    assert 'already installed' in action('final-check')
    action('final-revert'); unchanged(before)
    action('final-update'); unchanged(current)
    # Return to the test's earlier migration path after testing final revert.
    (root/'usr/lib/fce023/final.previous').unlink()
    assert (root/'running').exists() and (root/'enabled').exists()
    assert chain.read_text()==active_chain and (root/'tmp/fce023/minutes').read_text().strip()=='15'
    print('Final update, automatic rollback on failed write, explicit revert and live state passed')
    # The optional Netify UI update accepts a verified release and rolls back
    # both the JavaScript and active index if the second replacement fails.
    update_code=(repo/'tools/netify-apply.sh').read_text().replace('cd router', ':')
    update_code=re.sub(r'(?<![a-zA-Z0-9_])/(www|tmp|etc|usr|root)(?=/|\s|$|["\x27])',
                       lambda m: str(root)+m[0], update_code, flags=re.M)
    update_code=update_code.replace('4e87911beee74359c73bcd1c65b2dc5ed14db458c6213f7535118f94ff9211a6',stock_hash)
    # Test fixture for the previous release, without storing another UI copy.
    previous_ui=js.read_bytes()+b'\n/* release fixture */\n'
    previous_hash=hashlib.sha256(previous_ui).hexdigest()
    update_code=update_code.replace('4a4be985542c8b9d0e1a9669e73549d2920148e857edb97bc8c00757ebef699f',previous_hash)
    previous_rpc=conflict.read_bytes().replace(b'0.2.4',b'0.2.3')
    previous_rpc_hash=hashlib.sha256(previous_rpc).hexdigest()
    update_code=update_code.replace('5732ab764e9fcbde958fb2da2ee3d7a2f553c23bf45a22bc8ee16a1a39193cd3',previous_rpc_hash)
    write('pkg/netify-apply.sh',update_code)
    write('pkg/manifest',''.join(f'{digest(root/"pkg"/name)}  {name}\n' for name in
          [line.split()[1] for line in (repo/'router/manifest').read_text().splitlines()]))
    new_ui_hash=digest(js)
    new_rpc_hash=digest(conflict)
    js.write_bytes(previous_ui)
    conflict.write_bytes(previous_rpc)
    installed.write_text(installed.read_text().replace(new_ui_hash,previous_hash).replace(new_rpc_hash,previous_rpc_hash))
    previous_ui_state={p:p.read_bytes() for p in (js,conflict,installed)}
    assert 'check passed' in run('sh','netify-apply.sh','check')
    unchanged(previous_ui_state)
    # Fail once, so the rollback itself can still replace the index.
    mv=write('bin/mv','''#!/bin/sh
if [ "$2" = "$BOX/usr/lib/fce023/active.sha" ] && [ ! -f "$BOX/mv-failed" ]; then
  touch "$BOX/mv-failed"; exit 19
fi
exec /bin/mv "$@"
''',True)
    assert 'Previous interface restored' in run('sh','netify-apply.sh','install',success=False)
    unchanged(previous_ui_state)
    mv.unlink()
    # A changed release file must not be overwritten.
    js.write_bytes(previous_ui+b'/* changed */')
    run('sh','netify-apply.sh','install',success=False)
    js.write_bytes(previous_ui)
    assert '0.2.4 installed' in run('sh','netify-apply.sh','install')
    unchanged(current)
    assert 'already installed' in run('sh','netify-apply.sh','install')
    # Also update a known first 0.2.4 UI while keeping its current RPC.
    first_ui=js.read_bytes()+b'\n/* first 0.2.4 fixture */\n'
    first_hash=hashlib.sha256(first_ui).hexdigest()
    update_path=root/'pkg/netify-apply.sh'
    update_path.write_text(update_path.read_text().replace('b1e16652e282c663dd0f7b622c147060c97bb7ff540d3050b395213ce926e422',first_hash))
    js.write_bytes(first_ui)
    installed.write_text(installed.read_text().replace(new_ui_hash,first_hash))
    assert 'check passed' in run('sh','netify-apply.sh','check')
    assert '0.2.4 installed' in run('sh','netify-apply.sh','install')
    unchanged(current)
    assert (root/'running').exists() and (root/'enabled').exists()
    assert chain.read_text()==active_chain and (root/'tmp/fce023/minutes').read_text().strip()=='15'
    print('Netify UI update passed: read-only check, changed source, failed write rollback and repeated install')
    action('rollback')
    unchanged(legacy)
    assert chain.read_text()==old_rules and (root/'old-enabled').exists() and (root/'old-running').exists()
    assert not (root/'enabled').exists() and not (root/'running').exists()
    print('Migration passed: RC2 and 0.2.2, stopped/running, integrity, failed replacement/start, rollback')
