"""Dual-detonator regression. Slot order is recorded, wrist overlap is simulated."""
from perf_test import execute
from verify import readback

SWAP = """
-- The log gives the slot changes. Wrist lag is a controlled variable.
local function hold(remote)
    a.x,a.z=0,1
    b.x,b.z=0,1
    if remote then remote.x,remote.z=.39,1.28 end
end
local bad=0
local function frames(n,forbidden)
    for i=1,n do
        step(1)
        if marks[forbidden] then bad=bad+1 end
    end
end
local function equip(slot,id,remote,lag,n,wrong)
    player.weapon={slot=slot,entity=id}
    frames(lag,wrong)
    hold(remote)
    frames(n-lag,wrong)
    return marks.A and 'A' or marks.B and 'B' or '?'
end
-- Both IDs already proven on an earlier selection.
assert(equip('slot_1c',710,a,0,60,'B')=='A')
assert(equip('slot_20',620,b,0,60,'A')=='B')
assert(equip('slot_1c',710,a,0,60,'B')=='A')
local first=equip('slot_20',620,b,lag,101,'A')
local second=equip('slot_1c',710,a,lag,252,'B')
local third=equip('slot_20',620,b,0,73,'A')
player.weapon={slot='primary',entity=684}
step(90)
local last=equip('slot_1c',620,b,0,180,'A')
-- Remove B without respawning, then repeat with a new avatar.
bombs[2],remotes[2]=nil,nil
step(12)
local solo=equip('slot_1c',710,a,0,60,'B')
player.life='dead'
step(5)
player.life,player.entity='alive',750
local respawn=equip('slot_1c',710,a,0,60,'B')
return first..second..third..last..solo..respawn,bad
"""

if __name__ == '__main__':
    src = readback()[1]['hand']
    results = []
    for lag in (0, 1, 6, 11, 15, 24):
        result = execute(src, f'local lag={lag}\n' + SWAP)
        print('lag frames', lag, 'dual / solo / respawn, wrong frames', result)
        results.append(result)
    assert all(row == ('BABBAA', 0) for row in results)
    execute(src, """
    -- First switch to a previously unseen ID. A is still in hand for 0.5 s.
    player.weapon={slot='slot_1c',entity=710}
    step(60)
    assert(marks.A)
    player.weapon={slot='slot_20',entity=620}
    step(1)
    assert(not next(marks))
    step(30)
    assert(marks['BOM-30   /   换手冲突'])
    b.x,b.z=.39,1.28
    step(40)
    assert(marks['BOM-30   /   引爆器重叠'] and not marks.A and not marks.B)
    a.x,a.z=0,1
    step(20)
    assert(marks.B and not marks.A)
    -- An actual tie must suppress the marker even after lock.
    a.x,a.z=.39,1.28
    step(6)
    assert(not marks.B and not marks.A)
    table.remove(bombs,1)
    table.remove(remotes,1)
    step(20)
    assert(marks.B)
    -- Unmatched evidence never transfers a known remote to a different ID.
    player.weapon={slot='slot_1c',entity=710}
    step(60)
    assert(not marks.B and not marks.A)
    """)
    print('PASS first swap / two near wrists / removal without respawn / foreign ID rejected')
