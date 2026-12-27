local buf,marks='',{}
os.getenv=function() return 'test' end
io.open=function()
    return {write=function(_,s) buf=buf..s;return true end,flush=function() end,
            close=function() end,seek=function() return 0 end}
end
local function point(x,y,z) return {x=x,y=y,z=z} end
local player={entity=665,life='alive',position=point(0,0,0),weapon={slot='primary',entity=668}}
local game,epoch,stale=true,1,0
HD2Data={ready=function() return true end, mission=function() return {epoch=epoch,in_mission=game} end,
         player=function() return player,stale end,aim=function() return {weapon=player.weapon.entity} end}
local canvas={}
for _,k in ipairs({'rect','circle','line','triangle','finish','destroy'}) do
    canvas[k]=function(_,...) event(k,...) end
end
function canvas:begin() marks={};event('begin') end
function canvas:clear() marks={};event('clear') end
function canvas:text(s,...) marks[s]=true;event('text',s,...) end
function canvas:screen() return {w=1920,h=1080,scale=2} end
MDL3={gui={canvas=function() return canvas end}}
local bombs={point(-11,30,0),point(22,30,0)}
local remotes={point(-11,30.38,0),point(22,30.38,0)}
local others={}
local avatar=point(0,0,0)
local palm=point(0.4,0,1.3)
local lookup={d163fe80886b2a28=bombs,['9d8eeab389e8dff4']=remotes,
             ['64cdb52aca152be1']={},
             ['51f50d6321f52f3d']=others,['4d1c334d294dfa97']={avatar}}
local closed=true
local U={alive=function() return true end, num_cameras=function() return 1 end,
         camera=function() return 1 end,has_node=function(_,n) return n=='hand_r' or n=='priming_lock_01' end,
         node=function(_,n) return n=='hand_r' and 2 or 3 end}
function U.world_position(u,n)
    if n==1 then return u end
    if n==2 then return palm end
    return point(u.x,u.y,u.z+(closed and .431 or .517))
end
local V=setmetatable({to_elements=function(v) return v.x,v.y,v.z end},{__call=function(_,...) return point(...) end})
local camera={world_position=function() return point(0,0,0) end,world_rotation=function() return 1 end,
              world_to_screen=function(_,p) return point(1920+p.x*40,1200-(p.x+11)*20/3,1) end}
local main={}
stingray={Vector3=V,Unit=U,Camera=camera,Quaternion={forward=function() return point(0,1,0) end,
    right=function() return point(1,0,0) end,up=function() return point(0,0,1) end},
    Application={main_world=function() return main end},IdString64={from_hex=function(h) return h end},
    World={units_by_resource=function(_,h) return lookup[h] end,units=function() return {1} end}}
local M=assert(loadstring(payload))()
local function step(n) for i=1,n do M.on_update({},1/60) end end
local function take(name) event('capture',name) end
M.on_enable({})
step(110)
assert(not next(marks))
closed=false
local a,b=remotes[1],remotes[2]
a.x,a.y,a.z=0.39,0,1.28
b.x,b.y,b.z=0,0,1
-- END FIXTURE
player.weapon={slot='slot_1c',entity=821}
step(22)
assert(marks.A,buf)
step(10)
take('A')
player.weapon={slot='primary',entity=668}
step(1)
assert(not next(marks))
a.x,a.z=0,1
player.weapon={slot='slot_20',entity=825}
step(30)
assert(not marks.A and not marks.B and marks['BOM-30   /   配对待确认'])
take('wait')
b.x,b.z=0.39,1.28
step(24)
assert(marks.B and not marks.A)
take('B')
bombs[2].x=90
step(12)
take('edge')
bombs[2].x,bombs[2].y=0,-5
step(12)
take('behind')
bombs[2]=nil
step(10)
assert(not marks.B)
player.weapon={slot='primary',entity=668}
step(1);take('clear')
player.weapon={slot='slot_1c',entity=821}
a.x,a.z=.4,1.3
b.x,b.z=0,1
step(15)
assert(marks.A)
stale=2;step(1);assert(not next(marks))
stale=0;step(14);assert(marks.A)
player.life='dead';step(1);assert(not next(marks))
player.life='alive';player.weapon.entity=888
a.x,a.z=0,1
others[1]=point(.4,0,1.3)
step(20)
assert(not next(marks))
game=false;step(2);game=true;epoch=2;others[1]=nil;a.x,a.z=.4,1.3
step(120)
assert(not marks.A and not marks.B)
M.on_disable()
assert(buf=='',buf)
