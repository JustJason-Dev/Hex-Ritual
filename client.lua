local sessions, mine, opened = {}, nil, false
local lastFx = {}
local smokeHandles = {}
local hintVisible=false
local function hint(show) if hintVisible~=show then hintVisible=show; SendNUIMessage({type="hostHint",show=show}) end end
local function close() opened=false; SetNuiFocus(false,false); SendNUIMessage({type='close'}) end
local function update() if opened then SendNUIMessage({type='state',sessions=sessions,mine=mine,player=GetPlayerServerId(PlayerId()),rituals=Config.Rituals}) end end
RegisterCommand('ritual',function() if opened then close() else opened=true; SetNuiFocus(true,true); update() end end,false)
RegisterCommand('ritualcancel',function() TriggerServerEvent('hexritual:action','leave'); close() end,false)
RegisterCommand('endritual',function() TriggerServerEvent('hexritual:action','end'); close() end,false)
RegisterNUICallback('close',function(_,cb) close(); cb({ok=true}) end)
RegisterNUICallback('action',function(data,cb) TriggerServerEvent('hexritual:action',data.action,data.arg); cb({ok=true}) end)
RegisterNetEvent('hexritual:sync',function(s,m) sessions=s; mine=m; local r=mine and sessions[tostring(mine)]; hint(not not (r and r.active and r.host==GetPlayerServerId(PlayerId()))); if opened and mine and sessions[tostring(mine)] and sessions[tostring(mine)].active then close() else update() end end)
RegisterNetEvent('hexritual:notice',function(msg) BeginTextCommandThefeedPost('STRING'); AddTextComponentSubstringPlayerName(msg); EndTextCommandThefeedPostTicker(false,false) end)
CreateThread(function()
 while true do
  local ped=PlayerPedId(); local r=mine and sessions[tostring(mine)]
  if r and not (r.active and r.host==GetPlayerServerId(PlayerId())) and (IsEntityDead(ped) or IsPedInAnyVehicle(ped,false)) then TriggerServerEvent('hexritual:action','leave') end
  Wait(r and 250 or 1000)
 end
end)
-- Cached native triangle mesh with rounded stroke joins and caps.
local function mesh(lines)
 local tris, nodes = {}, {}
 local half=math.max(.01,Config.SigilLineWidth or .16)/2
 local rad=Config.Radius
 local function tri(ax,ay,bx,by,cx,cy)
  if (bx-ax)*(cy-ay)-(by-ay)*(cx-ax)<0 then bx,by,cx,cy=cx,cy,bx,by end
  tris[#tris+1]={ax,ay,bx,by,cx,cy}
 end
 local function node(x,y,dx,dy)
  local key=string.format('%.5f:%.5f',x,y)
  if not nodes[key] then nodes[key]={x=x,y=y,count=0,dirs={}} end
  nodes[key].count=nodes[key].count+1
  nodes[key].dirs[#nodes[key].dirs+1]=math.atan(dy,dx)
 end
 for _,l in ipairs(lines) do
  local x,y,u,v=l[1]*rad,l[2]*rad,l[3]*rad,l[4]*rad
  local dx,dy=u-x,v-y; local len=math.sqrt(dx*dx+dy*dy)
  if len>.00001 then
   local nx,ny=-dy/len*half,dx/len*half
   tri(x+nx,y+ny,x-nx,y-ny,u-nx,v-ny)
   tri(x+nx,y+ny,u-nx,v-ny,u+nx,v+ny)
   node(x,y,dx,dy); node(u,v,-dx,-dy)
  end
 end
 for _,n in pairs(nodes) do
  if (n.count>1 and Config.SigilRoundedJoins) or (n.count==1 and Config.SigilRoundedCaps) then
   local start,span=0,math.pi*2
   if n.count==2 then
    local a,b=n.dirs[1],n.dirs[2]; local delta=(b-a)%(math.pi*2)
    if delta>math.pi then a=b; delta=math.pi*2-delta end
    start=a+delta+math.pi/2; span=math.pi-delta
   elseif n.count==1 then start=n.dirs[1]+math.pi/2; span=math.pi end
   local steps=math.max(1,math.ceil(span/(math.pi/6)))
   for i=0,steps-1 do
    local a,b=start+i*span/steps,start+(i+1)*span/steps
    tri(n.x,n.y,n.x+half*math.cos(a),n.y+half*math.sin(a),n.x+half*math.cos(b),n.y+half*math.sin(b))
   end
  end
 end
 return tris
end
local function drawMesh(tris,x,y,z,c)
 for _,t in ipairs(tris) do
  DrawPoly(x+t[1],y+t[2],z,x+t[3],y+t[4],z,x+t[5],y+t[6],z,c[1],c[2],c[3],Config.SigilOpacity or 245)
 end
end
-- Precompute distinct normalized sigil geometry once, not every frame.
local shapes={}
local tau=math.pi*2
local function build(style)
 local lines={}
 local function line(x,y,u,v) lines[#lines+1]={x,y,u,v} end
 local function polar(a,r) return math.cos(a)*r,math.sin(a)*r end
 local function ring(r,n,cx,cy,a0,span)
  cx,cy,a0,span=cx or 0,cy or 0,a0 or 0,span or tau
  if n>=16 then n=math.max(n,math.ceil((Config.SigilCurveSegments or 128)*span/tau*r)) end
  for i=0,n-1 do local x,y=polar(a0+span*i/n,r); local u,v=polar(a0+span*(i+1)/n,r); line(x+cx,y+cy,u+cx,v+cy) end
 end
 local function radial(n,a,b,offset)
  for i=0,n-1 do local t=i*tau/n+(offset or 0); local x,y=polar(t,a); local u,v=polar(t,b); line(x,y,u,v) end
 end
 local function star(n,step,r,offset)
  for i=0,n-1 do local x,y=polar(i*tau/n+offset,r); local u,v=polar((i+step)*tau/n+offset,r); line(x,y,u,v) end
 end
 if style=='ward' then ring(1,8); ring(.78,8); radial(8,.78,1); star(4,1,.62,math.pi/4)
 elseif style=='cleanse' then ring(1,36); ring(.68,28); ring(.28,20); radial(12,.78,.94)
 elseif style=='bind' then star(3,1,1,-math.pi/2); star(3,1,1,math.pi/2); star(4,1,.32,0)
 elseif style=='blood' then ring(.86,32,0,0,.8,4.7); ring(.68,28,.38,0,1.65,2.98); radial(12,.92,1)
 elseif style=='flower' then
  ring(1,32)
  for petal=0,3 do
   local a=petal*tau/4; local ca,sa=math.cos(a),math.sin(a)
   local function point(t,side)
    local x=.83*t; local y=side*.48*t*(1-t)*2
    return x*ca-y*sa,x*sa+y*ca
   end
   for _,side in ipairs({-1,1}) do
    local steps=math.max(8,math.floor((Config.SigilCurveSegments or 128)/8))
    for j=0,steps-1 do local x,y=point(j/steps,side); local u,v=point((j+1)/steps,side); line(x,y,u,v) end
   end
  end
 elseif style=='eye' then
  local n=Config.SigilCurveSegments or 128; for i=0,n-1 do local a=i*tau/n; local b=(i+1)*tau/n; line(math.cos(a),.52*math.sin(a),math.cos(b),.52*math.sin(b)) end; ring(.35,24); star(4,1,.18,0)
 elseif style=='arrows' then ring(.25,16); for i=0,7 do local a=i*tau/8; local x,y=polar(a,.35); local u,v=polar(a,1); line(x,y,u,v); for _,d in ipairs({-.24,.24}) do local q,w=polar(a+d,.73); line(q,w,u,v) end end
 elseif style=='moon' then ring(.32,24); for _,side in ipairs({-1,1}) do ring(.36,20,side*.62,0,side==1 and -1.3 or 1.84,2.6); ring(.23,18,side*.48,0,side==1 and -1.5 or 1.64,3.0) end
 elseif style=='chaos' then for i=0,10 do local a=i*tau/11; local b=(i+1)*tau/11; local x,y=polar(a,i%2==0 and 1 or .42); local u,v=polar(b,(i+1)%2==0 and 1 or .42); if i==10 then u,v=1,0 end; line(x,y,u,v) end; star(5,2,.45,.3)
 elseif style=='soul' then for _,r in ipairs({.3,.62,1}) do star(4,1,r,0) end; radial(4,.3,1,math.pi/4)
 elseif style=='sun' then ring(.57,32); ring(.38,24); radial(16,.67,1)
 elseif style=='shadow' then star(3,1,.95,math.pi/2); star(3,1,.52,math.pi/2); for i=0,3 do ring(1,8,0,0,i*tau/4,1.05) end
 end
 return lines
end
for _,v in ipairs(Config.Rituals) do shapes[v.style]=mesh(build(v.style)) end
-- Local, non-networked ambient candle particles; no script fire or explosion natives.
local flameHandles = {}
local function stopFlames(id)
 local entry=flameHandles[id]
 if not entry then return end
 for _,h in pairs(entry.handles) do StopParticleFxLooped(h,false) end
 flameHandles[id]=nil
end
local function visualFlames(r,id,style,rad,z,now)
 local cfg=Config.FlameParticles
 local entry=flameHandles[id]
 if not entry then entry={handles={},retry=0}; flameHandles[id]=entry end
 entry.seen=now
 if now<entry.retry then return end
 entry.retry=now+2000
 if not HasNamedPtfxAssetLoaded(cfg.dict) then RequestNamedPtfxAsset(cfg.dict); return end
 local count=style=='blood' and 4 or style=='sun' and 6 or 1
 local distance=style=='blood' and .7 or style=='sun' and .45 or 0
 for i=1,count do
  local h=entry.handles[i]
  if not h or not DoesParticleFxLoopedExist(h) then
   local a=i*tau/count
   UseParticleFxAssetNextCall(cfg.dict)
   h=StartParticleFxLoopedAtCoord(cfg.name,r.x+math.cos(a)*rad*distance,r.y+math.sin(a)*rad*distance,z,0.0,0.0,0.0,style=='arrows' and cfg.centerScale or (style=='blood' and cfg.bloodMoonScale or cfg.ringScale),false,false,false,false)
   if h and h~=0 then entry.handles[i]=h end
  end
 end
end
local function particle(kind,x,y,z,c)
 if kind=='flame' then return end -- never allow a fire particle through configuration
 local fx=Config.Particles[kind]; if not fx then return end
 if not HasNamedPtfxAssetLoaded(fx.dict) then RequestNamedPtfxAsset(fx.dict); return end
 UseParticleFxAssetNextCall(fx.dict)
 SetParticleFxNonLoopedColour(c[1]/255,c[2]/255,c[3]/255)
 StartParticleFxNonLoopedAtCoord(fx.name,x,y,z,0.0,0.0,0.0,fx.scale,false,false,false)
end
local function dot(x,y,z,c,size)
 DrawMarker(28,x,y,z,0.0,0.0,0.0,0.0,0.0,0.0,size,size,size,c[1],c[2],c[3],220,false,false,2,false,nil,nil,false)
end
-- Looped local smoke, using the working Hex-Smoke invocation method.
local function stopSmoke(id)
 local entry=smokeHandles[id]
 if not entry then return end
 for _,h in pairs(entry.handles) do StopParticleFxLooped(h,false) end
 smokeHandles[id]=nil
end
local function smoke(r,id,v,now,rad,z)
 local cfg=Config.Smoke
 local p=cfg and cfg.profiles[v.style]
 if not p then return end
 local entry=smokeHandles[id]
 if not entry then entry={handles={},retry=0}; smokeHandles[id]=entry end
 entry.seen=now
 if now<entry.retry then return end
 entry.retry=now+1500
 if not HasNamedPtfxAssetLoaded(cfg.dict) then RequestNamedPtfxAsset(cfg.dict); return end
 local count=math.max(1,math.min(12,p.count))
 for i=1,count do
  local h=entry.handles[i]
  if not h or not DoesParticleFxLoopedExist(h) then
   local a=(i-1)*tau/count
   local d=(p.center and i==1) and 0 or rad*p.radius
   UseParticleFxAsset(cfg.dict)
   h=StartParticleFxLoopedAtCoord(cfg.name,r.x+math.cos(a)*d,r.y+math.sin(a)*d,r.z+p.height,0.0,0.0,0.0,p.scale,false,false,false,false)
   if h and h~=0 then
    SetParticleFxLoopedAlpha(h,p.alpha or 1.0)
    entry.handles[i]=h
   end
  end
 end
end
local function effects(r,id,v,now,rad,z)
 local t=now/1000; local c=v.effectColor; local style=v.style
 local pulse=.65+.35*math.sin(t*2)
 smoke(r,id,v,now,rad,z)
 DrawLightWithRange(r.x,r.y,z+1,c[1],c[2],c[3],rad*2,style=='shadow' and .35 or 1.3+pulse)
 if style=='blood' or style=='sun' or style=='arrows' then visualFlames(r,id,style,rad,z,now) end
 local n=style=='flower' and 22 or style=='moon' and 14 or 8
 for i=1,n do
  local a=i*tau/n+t*.65; local d=rad*.85; local h=.5+.3*math.sin(t+i); local col=c; local size=Config.FireflySize
  if style=='ward' then h=1.0; size=size*1.8
  elseif style=='cleanse' then d=rad*.65; h=(t*.45+i/n)%1*2
  elseif style=='bind' then a=i*tau/6; d=rad*(.25+.65*((t*.6+i/n)%1)); h=.35
  elseif style=='blood' then d=rad*.45; h=.2+pulse*.25; size=size*1.6
  elseif style=='flower' then a=a+math.sin(t+i)*.5; d=rad*(.45+.4*math.sin(i*2.1)^2); h=.3+.65*(.5+.5*math.sin(t*1.7+i))
  elseif style=='eye' then d=rad*.45; h=.8+.5*math.sin(t*.7+i); size=size*2
  elseif style=='arrows' then a=i*tau/8; d=rad*((t*.8+i/n)%1); h=.2
  elseif style=='moon' then a=i*tau/n-t*.3; h=1.2+.4*math.sin(t+i); d=rad*.7
  elseif style=='chaos' then a=a+math.sin(t*4+i)*2; d=rad*(.2+.75*math.sin(t*2+i)^2); h=.2+math.sin(t*3+i)^2*1.8; col=({c,v.color,{80,150,255},{255,220,50}})[i%4+1]
  elseif style=='soul' then a=i*tau/n+t*1.8; h=((t*.45+i/n)%1)*2.5; d=rad*(1-h/3)*.7
  elseif style=='sun' then a=i*tau/n; d=rad*(.55+.3*pulse); h=.45; size=size*2
  elseif style=='shadow' then d=rad*.8; h=.15+.2*math.sin(t+i); size=size*.8 end
  dot(r.x+math.cos(a)*d,r.y+math.sin(a)*d,z+h,col,size)
 end
 if now-(lastFx[id] or 0)<Config.FxInterval then return end
 lastFx[id]=now
 local kind,count,dist,height
 if style=='arrows' then kind,count,dist,height='spark',4,.95,.2
 elseif style=='chaos' then kind,count,dist,height='spark',3,.65,.8
 elseif style=='bind' then kind,count,dist,height='spark',2,.35,.4 end
 if kind then for i=1,count do local a=i*tau/count+t*.3; particle(kind,r.x+math.cos(a)*rad*dist,r.y+math.sin(a)*rad*dist,z+height,c) end end
end
CreateThread(function()
 while true do
  local sleep=500; local p=GetEntityCoords(PlayerPedId()); local now=GetGameTimer()
  for id,r in pairs(sessions) do
   if #(p-vector3(r.x,r.y,r.z))<Config.RenderDistance and not r.remote then
    sleep=0; local v=Config.Rituals[r.kind]; local rad=Config.Radius; local z=r.z+.06
    drawMesh(shapes[v.style] or {},r.x,r.y,r.z+(Config.SigilGroundOffset or .025),v.color)
    if r.active then effects(r,id,v,now,rad,z) end
   end
  end
  for id in pairs(lastFx) do if not sessions[id] or not sessions[id].active then lastFx[id]=nil end end
  for id,entry in pairs(smokeHandles) do if entry.seen~=now then stopSmoke(id) end end
  for id,entry in pairs(flameHandles) do if entry.seen~=now then stopFlames(id) end end
  Wait(sleep)
 end
end)
AddEventHandler('onResourceStop',function(name) if name~=GetCurrentResourceName() then return end; for id in pairs(flameHandles) do stopFlames(id) end; for id in pairs(smokeHandles) do stopSmoke(id) end; close(); hint(false) end)
