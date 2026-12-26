"""Test the final HUD through the packaged Lua, including animated and edge frames."""
from perf_test import execute
from verify import readback

CHECKS = """
local strokes,tag,caption={},nil,nil
local begin=canvas.begin
function canvas:begin()
    strokes,tag,caption={},nil,nil
    begin(self)
end
function canvas:line(x1,y1,x2,y2,w)
    strokes[#strokes+1]={x1,y1,x2,y2,w}
end
function canvas:rect(x,y,w,h)
    tag={x=x+w/2,y=y+h/2,w=w}
    assert(x>=0 and y>=0 and x+w<=1920 and y+h<=1080)
end
local text=canvas.text
function canvas:text(s,x,y,opts)
    assert(s~='BOM-30')
    if s=='A' or s=='B' then caption={x=x,y=y,id=s} end
    text(self,s,x,y,opts)
end
local function radius()
    assert(strokes[1] and caption and tag)
    local edge=strokes[1]
    local r=edge[3]-edge[1]
    local cx,cy=(edge[1]+edge[3])/2,(edge[2]+edge[4])/2
    -- Measured from the rc.3 game frames, not from the preview font.
    local dx,dy=2,1
    if caption.id=='B' then dx,dy=1,1 end
    assert(math.abs(caption.x-cx-dx*r/19)<.01, 'horizontal glyph centre')
    assert(math.abs(caption.y-cy-dy*r/19)<.01, 'vertical glyph centre')
    return r
end
local function pulse(id)
    for n=1,60 do
        step(1)
        if marks[id] then break end
    end
    assert(marks[id] and math.abs(radius()-19*1.15)<0.01)
    for n=1,12 do
        local old=radius()
        step(1)
        assert(radius()<=old+0.001 and radius()>=18.999)
        if n>=9 then assert(math.abs(radius()-19)<0.01) end
    end
end
player.weapon={slot='slot_1c',entity=710}
pulse('A')
a.x,a.z=0,1
b.x,b.z=.39,1.28
player.weapon={slot='slot_20',entity=620}
pulse('B')
local normal=camera.world_to_screen
-- Force the projection outside the screen, then rotate the direction.
camera.world_to_screen=function() return point(-1,0,1) end
local last
for deg=0,360,2 do
    local angle=math.rad(deg)
    local dx,dy=math.cos(angle),math.sin(angle)
    bombs[2].x,bombs[2].y,bombs[2].z=100*dx,5,-100*dy-.85
    step(4)
    assert(marks.B and #strokes==6 and math.abs(radius()-19)<.01)
    local x,y=(strokes[1][1]+strokes[1][3])/2,(strokes[1][2]+strokes[1][4])/2
    assert((tag.x-x)*dx+(tag.y-y)*dy<0)
    assert(math.abs(tag.x-x)>=tag.w/2+19 or math.abs(tag.y-y)>=30)
    local arm=strokes[5]
    local tipx,tipy=arm[3]-x,arm[4]-y
    assert(tipx*dx+tipy*dy>24 and math.abs(tipx*dy-tipy*dx)<2)
    if last then assert(math.abs(last.x-x)<105 and math.abs(last.y-y)<105) end
    last={x=x,y=y}
end
camera.world_to_screen=normal
local width=0
for _,d in ipairs({5,38,120,1000}) do
    bombs[2].x,bombs[2].y,bombs[2].z=0,d,0
    step(4)
    assert(#strokes==2 and math.abs(radius()-19)<.01)
    assert(marks[d..' m'] and tag.w>width and tag.y>caption.y)
    width=tag.w
end
M.on_disable()
"""

if __name__ == '__main__':
    execute(readback()[1]['hand'], CHECKS)
    print('PASS A/B centre / 150 ms lock / 181 edge directions / no repeat / 1–4 digit ranges')
