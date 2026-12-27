"""Test mixed BOM-30 and MS-11 handovers with simulated engine data."""
from perf_test import execute
from verify import readback


MIX = """
local D=point(.34,0,1.30)
lookup['64cdb52aca152be1']={D}
bombs[2],remotes[2]=nil,nil
player.weapon={slot='slot_1c',category=5,entity=1110}
local aim=1110
HD2Data.aim=function() return {weapon=aim} end
a.x,a.z=0,1
step(45)
local wait=next(marks)
a.x,a.z=.24,1.3
step(15)
local wrong=marks.A
player.weapon={slot='slot_20',category=6,entity=1113}
step(9)
aim=1113
D.x,D.z=0,1
a.x,a.z=.34,1.3
step(60)
local last=next(marks)
M.on_disable()
return wait,wrong,last,buf
"""

TWO_EACH = """
local d,e=point(.33,0,1.3),point(-1,0,2)
lookup['64cdb52aca152be1']={d,e}
local sequence={}
local function equip(item,id,n)
    player.weapon={slot='slot_1c',entity=id}
    for _,u in ipairs({a,b,d,e}) do u.x,u.z=0,1 end
    item.x,item.z=.33,1.3
    for i=1,n do
        step(1)
        local texts={}
        for text in pairs(marks) do texts[#texts+1]=text end
        table.sort(texts)
        sequence[#sequence+1]=table.concat(texts,',')
    end
end
equip(d,1110,60)
equip(a,1113,60)
equip(e,1200,60)
equip(b,1201,60)
for i=1,5 do
    equip(d,1110,7)
    equip(b,1201,8)
    equip(e,1200,9)
    equip(a,1113,10)
end
player.weapon={slot='primary',entity=990}
step(2)
assert(not next(marks))
M.on_disable()
return table.concat(sequence,'|'),buf
"""

def integration(src):
    waiting,wrong,last,log = execute(src,MIX)
    assert (waiting,wrong,last,log)==(None,None,'A','')
    frames,log = execute(src,TWO_EACH)
    frames=frames.split('|')
    assert not log and len(frames)==410
    offset=0
    for size,label in [(60,None),(60,'A'),(60,None),(60,'B')]+[(7,None),(8,'B'),(9,None),(10,'A')]*5:
        section=frames[offset:offset+size]
        if label:
            assert any(section) and all(not row or label in row.split(',') for row in section)
        else:
            assert not any(section), (offset,section)
        offset+=size
    execute(src, """
        local D=point(.331,0,1.3)
        lookup['64cdb52aca152be1']={D}
        local dreads=0
        local list=stingray.World.units_by_resource
        stingray.World.units_by_resource=function(w,k)
            if k=='64cdb52aca152be1' then dreads=dreads+1 end
            return list(w,k)
        end
        local aim=990
        HD2Data.aim=function() return {weapon=aim} end
        local function silent(n)
            for i=1,n do step(1);assert(not next(marks)) end
        end
        silent(60)
        assert(dreads==0)
        player.weapon={slot='slot_1c',entity=1166}
        -- Before the active ID catches up only the outgoing BOM is near.
        D.x,a.x,a.z=1,.31,1.3
        silent(25)
        aim,D.x,a.x=1166,.331,.347
        -- 53 mm to the outgoing detonator, 69 mm to the designator.
        silent(22)
        a.x=0
        silent(60)
        local n=dreads
        calls={}
        silent(180)
        assert(dreads==n and n>0 and not calls.world_position and not calls.camera and not calls.begin)
        -- A launch can leave the new active weapon absent for 1.4 seconds.
        player.weapon={slot='slot_1c',entity=1170}
        aim=nil
        a.x,D.x=.32,1
        silent(86)
        aim=1170
        step(23);assert(marks.A)
        n=dreads
        step(90);assert(marks.A and n==dreads)
        -- New draw, same slot, old model near a wrist: drop the old marker immediately.
        player.weapon.entity=1513
        silent(12)
        aim,D.x,a.x=1513,.33,0
        silent(75)
        -- Keep observing newly delivered pairs, even while suppressing a silo.
        closed=true
        bombs[3]=point(40,4,0)
        remotes[3]=point(40,4.38,0)
        silent(75)
        closed=false
        remotes[3].x,remotes[3].y,remotes[3].z=.33,0,1.3
        player.weapon={slot='slot_20',entity=1600}
        aim,D.x=1600,1
        step(35);assert(marks.C and not marks.A)
        -- New avatar: a reused entity must not inherit the old binding.
        player.life='dead'
        silent(10)
        player.life,player.entity='alive',800
        D.x,remotes[3].x=.33,0
        silent(60)
        M.on_disable()
        assert(buf=='')
    """)
    print('PASS designator first / 2+2 fast swaps / delayed aim / no extra idle or steady D reads / new landing / respawn')


if __name__ == '__main__':
    integration(readback()[1]['hand'])
