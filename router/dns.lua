-- FCE 0.2.3-rc.2 / passive IPv4 hints
local mode=arg[1]
local path="/tmp/fce023/"
local entries,allowed={},{}
local size,limited,events=0,0,0
local function readrules()
  local rules,n={},0
  local f=io.open("/tmp/run/dnsmasq/gl_dpi.conf","r")
  if f then
    for line in f:lines() do
      local key=line:match("^nftset=/([%w%._%-]+)/4#inet#filter#GL_DPI_BLOCK%s*$")
      if key and #key<=253 then rules[key:lower()]=true;n=n+1 end
    end
    f:close()
  end
  allowed=rules
  return n
end
local function matches(name)
  while name do
    if allowed[name] then return true end
    name=name:match("^[^.]+%.(.+)$")
  end
end
local function event(m,kind,now)
  if kind~="dns_result" or type(m)~="table" or m.type~="A" then return end
  local ttl=tonumber(m.ttl)
  local ip,name=m.address,m.name
  if not ttl or ttl<1 or type(name)~="string" or #name>254 or type(ip)~="string" or
    not ip:match("^%d+%.%d+%.%d+%.%d+$") then return end
  events=events+1
  local untiltime=now+math.min(300,math.floor(ttl))
  local v=entries[ip]
  if not v then
    if size>=4096 then limited=math.max(limited,untiltime);return end
    v={other=0,names={},count=0};entries[ip]=v;size=size+1
  end
  name=name:lower():gsub("%.$","")
  if not name:match("^[%w%._%-]+$") or not matches(name) then
    v.other=math.max(v.other,untiltime)
  else
    local item=v.names[name]
    if item or v.count<4 then
      v.names[name]={first=item and item.last>now and item.first or now,last=untiltime}
      if not item then v.count=v.count+1 end
    else v.other=math.max(v.other,untiltime) end
  end
end
local function snapshot(now)
  local lines={}
  for ip,v in pairs(entries) do
    for name,e in pairs(v.names) do
      if e.last<=now or not matches(name) then
        v.names[name]=nil;v.count=v.count-1
      else
        lines[#lines+1]=table.concat({ip,e.first,e.last,v.other,name}," ")
      end
    end
    if v.count==0 and v.other<=now then entries[ip]=nil;size=size-1 end
  end
  return table.concat({now,events,#lines,limited>now and 1 or 0}," ").."\n"..table.concat(lines,"\n").."\n"
end
if mode=="test" then
  allowed["example.com"]=true
  local m={name="example.com",type="A",address="192.0.2.4",ttl=300}
  event(m,"dns_result",1000)
  assert(snapshot(1001):find("192.0.2.4 1000 1300 0 example.com",1,true))
  m.name="other.test";m.ttl=10;event(m,"dns_result",1003)
  assert(snapshot(1004):find(" 1013 ",1,true) and not snapshot(1004):find("other",1,true))
  m.name="cdn.example.com";m.ttl=600;event(m,"dns_result",1015)
  assert(snapshot(1016):find(" cdn.example.com",1,true) and snapshot(1016):find(" example.com",1,true))
  assert(not snapshot(1301):find(" example.com",1,true))
  assert(not snapshot(1315):find("192.0.2.",1,true))
  print("DNS self-test passed")
  return
end
local loop=require("uloop")
local bus=require("ubus")
if type(loop)~="table" then loop=uloop end
if type(bus)~="table" then bus=ubus end
loop.init()
local conn=assert(bus.connect())
local n=readrules()
if mode=="check" then assert(n>0,"No matching GL DPI domain rules") end
local sub={notify=function(m,kind) event(m,kind,os.time()) end,
  remove=function() os.exit(1) end}
conn:subscribe("dnsmasq.dns",sub)
if mode=="check" then
  local testtimer=loop.timer(function() end)
  testtimer:set(2000);testtimer:cancel()
  print("DNS subscription test, rule count",n);return end
assert(mode=="run")
local tick,last= nil,os.time()
local function flush()
  local now=os.time()
  if now<last or now-last>=60 then
    readrules()
    if now<last then entries={};size=0 end
    last=now
  end
  local f=assert(io.open(path.."new","w"))
  assert(f:write(snapshot(now)));assert(f:close())
  assert(os.rename(path.."new",path.."state"))
  tick:set(2000)
end
tick=loop.timer(flush)
flush()
loop.run()
