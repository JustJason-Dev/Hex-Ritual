local sessions, membership, cooldown = {}, {}, {}
local serial = 0
local function notify(s,msg) TriggerClientEvent('hexritual:notice',s,msg) end
local function coords(s) local p=GetPlayerPed(s); if p==0 then return end; return GetEntityCoords(p) end
local function near(s,r,d) local p=coords(s); return p and GetPlayerRoutingBucket(s)==r.bucket and #(p-vector3(r.x,r.y,r.z))<=d end
local function publish()
 for _,id in ipairs(GetPlayers()) do
  local s=tonumber(id); local visible={}
  for k,r in pairs(sessions) do if near(s,r,Config.RenderDistance+10) or r.host==s then local copy={}; for key,value in pairs(r) do copy[key]=value end; copy.remote=not near(s,r,Config.RenderDistance+10); copy.members={}; for member in pairs(r.members) do copy.members[tostring(member)]=true end; visible[tostring(k)]=copy end end
  TriggerClientEvent('hexritual:sync',s,visible,membership[s])
 end
end
local function finish(id,msg)
 local r=sessions[id]; if not r then return end
 for s in pairs(r.members) do membership[s]=nil; cooldown[s]=os.time()+Config.Cooldown; notify(s,msg) end
 sessions[id]=nil; publish()
end
local function leave(s)
 local id=membership[s]; local r=sessions[id]; if not r then return end
 if r.host==s then if not r.active then finish(id,'Ritual cancelled.') else notify(s,'Use /endritual to end your ritual.') end; return end
 r.members[s]=nil; membership[s]=nil
 publish()
end
RegisterNetEvent('hexritual:action',function(action,arg)
 local s=source; local id=membership[s]; local r=sessions[id]
 if action=='end' then if r and r.host==s then finish(id,'Ritual ended.') else notify(s,'Only the ritual leader can end the ritual.') end; return end
 if action=='leave' then leave(s); return end
 if action=='create' then
  if id or (cooldown[s] or 0)>os.time() then return notify(s,'Already participating or on cooldown.') end
  local k=tonumber(arg); if not k or not Config.Rituals[k] then return end
  local p=coords(s); if not p then return end
  for _,other in pairs(sessions) do if near(s,other,Config.Radius*2+2) then return notify(s,'Another ritual is too close.') end end
  serial=serial+1; sessions[serial]={id=serial,host=s,kind=k,x=p.x,y=p.y,z=p.z-0.95,bucket=GetPlayerRoutingBucket(s),members={[s]=true},expires=os.time()+Config.LobbyTimeout,active=false}; membership[s]=serial
 elseif action=='join' then
  if id or (cooldown[s] or 0)>os.time() then return end
  local target=sessions[tonumber(arg) or -1]; if not target or target.active or not near(s,target,Config.JoinDistance) then return notify(s,'Ritual unavailable.') end
  local n=0; for _ in pairs(target.members) do n=n+1 end; if n>=Config.MaxPlayers then return notify(s,'Ritual is full.') end
  target.members[s]=true; membership[s]=target.id
 elseif action=='start' then
  if not r or r.host~=s or r.active then return end
  local n=0; for member in pairs(r.members) do if not near(member,r,Config.Radius+2) then return notify(s,'Everyone must gather around the circle.') end; n=n+1 end
  if n<Config.Rituals[r.kind].min then return notify(s,'More participants needed.') end
  r.active=true; r.expires=nil
 else return end
 publish()
end)
AddEventHandler('playerDropped',function() local s=source; local id=membership[s]; local r=sessions[id]; if r and r.host==s then finish(id,'Ritual ended: leader disconnected.') else leave(s) end; cooldown[s]=nil end)
CreateThread(function() while true do Wait(1000); local now=os.time(); local ending={}; local leaving={}
 for id,r in pairs(sessions) do
  if r.active and (GetPlayerRoutingBucket(r.host)~=r.bucket or (coords(r.host) and not near(r.host,r,Config.LeaderMaxDistance))) then ending[id]='Ritual ended: leader left the ritual area.'
  elseif not r.active and now>=r.expires then ending[id]='Ritual expired.'
  else for s in pairs(r.members) do if not (r.active and s==r.host) and not near(s,r,r.active and Config.Radius+3 or Config.JoinDistance+3) then leaving[#leaving+1]=s end end end
 end
 for id,msg in pairs(ending) do finish(id,msg) end; for _,s in ipairs(leaving) do leave(s) end
 if next(sessions) then publish() end
end end)
