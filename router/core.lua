-- FCE 0.2.3-rc.2: read-only, no arguments passed to shell
local function readcmd(cmd)
  local p=assert(io.popen(cmd.." 2>/dev/null","r"))
  local raw=p:read("*a")
  p:close()
  return raw
end
local function seconds(s)
  local total=0
  for n,u in s:gmatch("(%d+)([a-z]+)") do
    total=total+tonumber(n)*assert(({m=60,s=1,ms=.001})[u])
  end
  return total
end
local dir="/tmp/fce023/"
local function minutes()
  local f=io.open(dir.."minutes","r")
  if not f then return 5 end
  local n=tonumber(f:read("*l"));f:close()
  if n==15 or n==30 or n==60 then return n end
  return 5
end
local function query(write)
  local chain=readcmd("nft -a list chain inet filter parental_control")
  if not chain:find("chain parental_control",1,true) then return {state="missing"} end
  if not chain:find("fce023_",1,true) then return {state="off"} end
  if not (chain:find("@fce023_ip",1,true) and chain:find("@fce023_dpi",1,true) and chain:find('ip daddr @GL_DPI_BLOCK counter name "block" drop',1,true) and chain:find('ct label "netify-block" counter name "block" drop',1,true)) then return {state="missing"} end
  local rows,hosts,targets={}, {}, {}
  local now=os.time()
  local leases=io.open("/tmp/dhcp.leases","r")
  if leases then
    for line in leases:lines() do
      local expiry,ip,name=line:match("^(%d+)%s+%S+%s+([%d%.]+)%s+([%w%._%-]+)")
      if name and (tonumber(expiry)==0 or tonumber(expiry)>now) then hosts[ip]=name end
    end
    leases:close()
  end
  local function collect(set,reason)
    local s=readcmd("nft -n list set inet filter "..set)
    assert(s:find("set "..set,1,true))
    local body=s:match("elements%s*=%s*{([^}]*)}")
    if not body then assert(not s:find("elements"));return end
    for item in body:gmatch("[^,]+") do
      local src,dst=item:match("([%d%.]+)%s+%.%s+([%d%.]+)")
      local left=item:match("expires%s+([%dms]+)")
      local hits=item:match("counter%s+packets%s+(%d+)")
      assert(src and dst and left and hits and #rows<1000)
      local t=now-math.max(0,math.floor(300-seconds(left)+0.5))
      targets[dst]=true
      rows[#rows+1]={t,hosts[src] and (hosts[src].." · "..src) or src,dst,reason,tonumber(hits),""}
    end
  end
  collect("fce023_ip","IP-Liste")
  collect("fce023_dpi","Netify")
  local period=minutes()
  local file=dir.."history"
  if period>5 then
    local ids={}
    local function key(a,b,c) return a.." "..b.." "..c end
    for _,r in ipairs(rows) do ids[key(r[2]:match("%S+$"),r[3],r[4])]=true end
    local old=io.open(file,"r")
    if old then
      for line in old:lines() do
        local t,src,dst,k,count=line:match("^(%d+) ([%d%.]+) ([%d%.]+) ([12]) (%d+)$")
        t=tonumber(t)
        if t and t<=now and now-t<period*60 and #rows<1000 then
          local label=k=="1" and "IP-Liste" or "Netify"
          local id=key(src,dst,label)
          if not ids[id] then
            ids[id]=true
            rows[#rows+1]={t,src,dst,label,tonumber(count),""}
          end
        end
      end
      old:close()
    end
    if write then
      table.sort(rows,function(a,b)return a[1]>b[1] end)
      local tmp=assert(io.open(file..".new","w"))
      for _,r in ipairs(rows) do
        assert(tmp:write(table.concat({r[1],r[2]:match("%S+$"),r[3],r[4]=="IP-Liste" and 1 or 2,r[5]}," "),"\n"))
      end
      assert(tmp:close());assert(os.rename(file..".new",file))
    end
  elseif write then os.remove(file) end
  if write then return end
  local dns,events,limited="off",0,false
  local f=io.open(dir.."state","r")
  if f then
    local stamp,count,total,full=(f:read("*l") or ""):match("^(%d+) (%d+) (%d+) (%d+)$")
    if stamp and tonumber(stamp)<=now and now-tonumber(stamp)<=8 then
      dns="on";events=tonumber(count);limited=full=="1"
      local names={}
      for line in f:lines() do
        local ip,first,last,other,name=line:match("^([%d%.]+) (%d+) (%d+) (%d+) ([%w%._%-]+)$")
        if ip and targets[ip] and tonumber(last)>now then
          local v=names[ip] or {extra=limited}
          v.extra=v.extra or tonumber(other)>now
          v[#v+1]={first=tonumber(first),name=name};names[ip]=v
        end
      end
      for _,r in ipairs(rows) do
        local v=names[r[3]]
        if v then
          local candidates={}
          for _,a in ipairs(v) do if a.first<=r[1] then candidates[#candidates+1]=a.name end end
          table.sort(candidates)
          if #candidates>0 then
            if #v==1 and not v.extra then r[6]=candidates[1]
            else r[6]="?";r[7]=candidates;r[8]=v.extra or #v>#candidates end
          end
        end
      end
    else dns="stale" end
    f:close()
  end
  return {state="on",rows=rows,dns=dns,events=events,limited=limited,minutes=period}
end
return {query=query,minutes=minutes}
