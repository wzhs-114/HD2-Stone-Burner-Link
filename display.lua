-- MDL3 reference coordinates, y down. No extra scene or camera reads.
local gold,black,ink,white={255,218,49,255},{11,15,19,255},{10,14,18,226},{250,250,246,255}
local function caption(c,s,x,y,size,color)
    c:text(s,x,y,{size=size,color=color,align='center',valign='middle'})
end

local function drawWait(c,screen,reason)
    local cx,cy=screen.w/2,196
    c:begin()
    c:rect(cx-112,cy-15,224,30,ink)
    c:rect(cx-112,cy-15,3,30,gold)
    caption(c,reason,cx,cy,16,white)
    c:finish()
end

-- A 45-degree stroke as wide as it is long is a filled diamond.
-- Two solid strokes avoid a seam along the middle of the letter.
local function diamond(c,x,y,r,color)
    local d=r*0.5
    c:line(x-d,y-d,x+d,y+d,r*1.41421356237,color)
end

local function chevron(c,x,y,dx,dy,r)
    local extent=r/(math.abs(dx)+math.abs(dy))
    local tx,ty=x+(extent+12)*dx,y+(extent+12)*dy
    local ax,ay=tx-10*dx-10*dy,ty-10*dy+10*dx
    local bx,by=tx-10*dx+10*dy,ty-10*dy-10*dx
    -- Extend the two strokes through the tip so the outer corner closes.
    c:line(ax,ay,tx+2.5*(dx+dy),ty+2.5*(dy-dx),7,black)
    c:line(bx,by,tx+2.5*(dx-dy),ty+2.5*(dy+dx),7,black)
    c:line(ax,ay,tx+1.2*(dx+dy),ty+1.2*(dy-dx),3.5,gold)
    c:line(bx,by,tx+1.2*(dx-dy),ty+1.2*(dy+dx),3.5,gold)
end

local function drawMarker(c,screen,letter,meters,elapsed,x,y,arrow)
    local t=math.max(0,1-elapsed/0.15)
    local scale=1+0.15*t*t
    local r=19*scale
    local digits=tostring(math.floor(meters+0.5))
    -- Reserve the same width for all values with the same digit count.
    local half=16+5*#digits
    local tx,ty=x,y+34
    if arrow then
        local dx,dy=arrow[1],arrow[2]
        if math.abs(dx)>math.abs(dy) then
            tx,ty=x+(dx>0 and -1 or 1)*(half+24),y
        elseif dy>0 then ty=y-34 end
    end
    tx=math.max(half+4,math.min(screen.w-half-4,tx))
    if ty>screen.h-15 then ty=y-34 end

    c:begin()
    diamond(c,x,y,r,black)
    diamond(c,x,y,r-2.8,gold)
    -- MDL3 centres a text box. The visible glyphs have different side bearings.
    -- Offsets measured in 1080p canvas units, scaled with the lock pulse.
    local dx=letter=='A' and 2 or (letter=='B' and 1 or 0)
    local dy=dx>0 and 1 or 0
    caption(c,letter,x+dx*scale,y+dy*scale,(#letter==1 and 18 or 13)*scale,black)
    if arrow then chevron(c,x,y,arrow[1],arrow[2],r) end
    c:rect(tx-half,ty-11,half*2,22,ink)
    caption(c,digits..' m',tx,ty,15,white)
    c:finish()
end

local function project(sr,cam,p,s)
    local function vec(v) return sr.Vector3.to_elements(v) end
    local x,y,z=vec(sr.Camera.world_position(cam))
    local rot=sr.Camera.world_rotation(cam)
    local dx,dy,dz=p.x-x,p.y-y,p.z+0.85-z
    local function axis(q)
        local a,b,d=vec(q)
        return dx*a+dy*b+dz*d
    end
    local depth=axis(sr.Quaternion.forward(rot))
    if depth>0.1 then
        local u,v=vec(sr.Camera.world_to_screen(cam,sr.Vector3(p.x,p.y,p.z+0.85)))
        if type(u)=='number' and type(v)=='number' then
            u,v=u/(s.scale or 1),s.h-v/(s.scale or 1)
            if u>=78 and u<=s.w-78 and v>=104 and v<=s.h-64 then return u,v end
        end
    end
    local side,up=axis(sr.Quaternion.right(rot)),axis(sr.Quaternion.up(rot))
    local down=depth<=0.1 and math.max(math.abs(depth),0.1) or -up
    local mag=math.sqrt(side^2+down^2)
    if mag<0.001 then return s.w/2,s.h-80,{0,1} end
    local k=math.min((s.w/2-80)/math.max(math.abs(side),0.001),
                     (s.h/2-108)/math.max(math.abs(down),0.001))
    -- Leave the top-centre compass clear for an upward cue.
    if down<0 then
        local clearance=math.max(0,math.min(1,(460-math.abs(k*side))/140))
        k=math.min(k,(s.h/2-108-102*clearance)/-down)
    end
    return s.w/2+k*side,s.h/2+k*down,{side/mag,down/mag}
end
