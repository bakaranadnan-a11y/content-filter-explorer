local root=assert(os.getenv('BOX'))
local dir=root..'/tmp/fce023/'
local role
package.loaded['oui.rpc']={session=function() if role then return {aclgroup=role} end end}
local snap,live=dofile('fce'),dofile('live')
assert(snap.get_snapshot().denied and live.get_live().state=='denied')
role='root'
assert(snap.get_snapshot().domains[1][1]=='ads.example.test')
assert(not live.set_retention({minutes=7}).ok)
assert(live.set_retention({minutes=15}).ok)
local now=os.time()
local function write(file,data)
  local f=assert(io.open(dir..file,'w'))
  assert(f:write(data)); f:close()
end
local function dns(name)
  return '203.0.113.23 '..(now-5)..' '..(now+30)..' 0 '..name..'\n'
end
local header=now..' 2 2 0\n'
write('state',header..dns('one.example.test'))
local data=live.get_live()
assert(data.minutes==15 and #data.rows==1 and data.rows[1][5]==17)
assert(data.rows[1][6]=='one.example.test')
write('state',header..dns('one.example.test')..dns('two.example.test'))
local row=live.get_live().rows[1]
assert(row[6]=='?' and #row[7]==2)
write('state',(now-100)..' 2 2 0\n'..dns('one.example.test'))
assert(live.get_live().dns=='stale' and live.get_live().rows[1][6]=='')
write('history',(now-400)..' 192.0.2.3 198.51.100.1 2 56\n'..(now-999)..' 192.0.2.4 198.51.100.1 1 43\n')
dofile('core.lua').query(true)
assert(#live.get_live().rows==2)
assert(live.set_retention({minutes=5}).ok and #live.get_live().rows==1)
