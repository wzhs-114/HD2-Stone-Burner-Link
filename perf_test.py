"""Count HUD calls in Lua 5.1 with simulated engine data."""
from lupa.lua51 import LuaRuntime
from build import ROOT
from verify import readback

# Five consecutive equipment intervals, rounded at 82 fps.
TRACE = [(False, 154), (True, 617), (False, 40), (True, 96), (False, 1)]
FIXTURE = (ROOT / 'hud_test.lua').read_text(encoding='utf8').split('-- END FIXTURE')[0]
COUNTERS = """
local calls={}
local function hook(t,key)
    local original=t[key]
    t[key]=function(...)
        calls[key]=(calls[key] or 0)+1
        return original(...)
    end
end
hook(U,'camera')
hook(U,'num_cameras')
hook(U,'world_position')
hook(U,'has_node')
hook(stingray.World,'units')
hook(stingray.World,'units_by_resource')
hook(stingray.Application,'main_world')
hook(HD2Data,'aim')
hook(canvas,'begin')
hook(canvas,'screen')
hook(canvas,'clear')
local function run(held,n)
    player.weapon=held and {slot='slot_1c',entity=821} or {slot='primary',entity=738}
    calls={}
    for i=1,n do M.on_update({},1/82) end
    if held then assert(marks.A) else assert(not next(marks)) end
    return calls
end
"""


def execute(payload, tail):
    lua = LuaRuntime()
    lua.globals().payload = payload
    lua.globals().event = lambda *args: None
    return lua.execute(FIXTURE + COUNTERS + tail)


def switches(payload):
    run = execute(payload, 'return run')
    totals = {}
    for held, frames in TRACE:
        calls = dict(run(held, frames))
        if held:
            assert calls['camera'] > 0
            assert calls['screen'] == calls['begin']
            continue
        for key, value in calls.items():
            totals[key] = totals.get(key, 0) + value
    print('195 primary frames', totals)
    assert set(totals) <= {'clear', 'units_by_resource', 'main_world'}
    assert totals['clear'] == 2 and 0 < totals['units_by_resource'] <= 16
    for _ in range(100):
        run(True, 32)
        assert dict(run(False, 1)) == {'clear': 1}
        run(False, 19)


def hidden(payload):
    execute(payload, """
    local function quiet(n)
        calls={}
        step(n)
        assert(not next(marks))
        assert(not calls.camera and not calls.num_cameras and not calls.units and not calls.begin)
    end
    local function suspended()
        quiet(60)
        assert(not calls.main_world and not calls.units_by_resource)
        assert(calls.clear==1)
    end
    -- A hidden panel must not even begin the camera-owner search.
    a.x,a.z=0,1
    player.weapon={slot='slot_20',entity=825}
    step(60)
    assert(marks['BOM-30   /   配对待确认'] and calls.begin==1 and not calls.units and not calls.camera)
    others[1]=point(.4,0,1.3)
    quiet(60)
    others[1]=nil
    a.x,a.z=.4,1.3
    run(true,32)
    MDL3.ui={open=true}
    suspended()
    MDL3.ui.open=false
    run(true,32)
    HD2Data.aim=function() return {frozen=true} end
    suspended()
    HD2Data.aim=function() return {weapon=player.weapon.entity} end
    run(true,32)
    stale=2
    suspended()
    stale=0
    run(true,32)
    player.life='dead'
    suspended()
    player.life='alive'
    run(true,32)
    game=false
    suspended()
    -- Empty scene and newly spawned closed pair, no need to hold a remote.
    game,epoch=true,2
    bombs[1],bombs[2]=nil,nil
    run(false,200)
    assert(not calls.world_position and not calls.has_node and not calls.units)
    bombs[1]=point(-11,30,0)
    a.x,a.y,a.z=-11,30.38,0
    closed=true
    run(false,80)
    assert(calls.has_node and not calls.camera)
    run(false,80)
    assert(not calls.has_node and not calls.world_position)
    closed=false
    a.x,a.y,a.z=.4,0,1.3
    run(true,32)
    M.on_disable()
    quiet(60)
    assert(not next(calls) and buf=='')
    """)
    print('PASS 100 switches / waiting / C4 / menu / frozen / stale / death / ship / discovery / disable')


if __name__ == '__main__':
    hand = readback()[1]['hand']
    switches(hand)
    hidden(hand)
