-- Poll only known resource types. No cross-frame vector, camera
-- or IdString64 references. An old unit is never queried after a world change.
local resources={
    B='d163fe80886b2a28', R='9d8eeab389e8dff4', C='51f50d6321f52f3d',
    P='4d1c334d294dfa97', D='64cdb52aca152be1'
}
local wrists={
    {'hand_r','r_hand','right_hand','j_hand_r','RightHand','hand_right','wrist_r','r_wrist'},
    {'hand_l','l_hand','left_hand','j_hand_l','LeftHand','hand_left','wrist_l','l_wrist'}
}
local function scene(sr,main)
    local S={main=main,track=tracker(),bombs={},remotes={},nextScan=0}
    local U,W=sr.Unit,sr.World
    local aliases,counter={},0
    local camUnit,search,index,retry=nil,nil,1,0
    local function position(u,node)
        if not node or node<1 then return end
        local v=U.world_position(u,node)
        if not v then return end
        local x,y,z=sr.Vector3.to_elements(v)
        if x and y and z then return {x=x,y=y,z=z} end
    end
    local function bone(u,name)
        if U.has_node(u,name)==true then return position(u,U.node(u,name)) end
    end
    local function units(k)
        local hash=sr.IdString64.from_hex(resources[k])
        if not hash then error('resource '..k) end
        local list=W.units_by_resource(main,hash)
        if type(list)~='table' then error('lookup '..k) end
        return list
    end
    local function each(list,fn)
        for _,u in ipairs(list) do
            if U.alive(u)==true then
                local p=position(u,1)
                if p then fn(u,p) end
            end
        end
    end
    local function localHands(me)
        local first,second,avatar=math.huge,math.huge,nil
        each(units('P'),function(u,p)
            local d=gap(p,me)
            if d<first then second,first,avatar=first,d,u elseif d<second then second=d end
        end)
        local out={}
        if not avatar or first>1.6 or second-first<0.45 then return out end
        for _,names in ipairs(wrists) do
            for _,name in ipairs(names) do
                local p=bone(avatar,name)
                if p then out[#out+1]=p;break end
            end
        end
        return out
    end
    -- Once every bomb is paired, a steady idle scene needs only membership
    -- checks. Do not keep engine lists, positions or node indices for reuse.
    local previousB,previousR=0,0
    local function unchanged(list,k,count)
        if #list~=count then return false end
        for _,u in ipairs(list) do
            local tag=aliases[u]
            if not tag or tag:sub(1,1)~=k then return false end
        end
        return true
    end
    local function readModels(held)
        local bodies=units('B')
        if #bodies==0 and previousB==0 then return end
        local controls=#bodies>0 and units('R') or {}
        if not held and S.track.complete and unchanged(bodies,'B',previousB)
            and unchanged(controls,'R',previousR) then return end
        local bombs,remotes,alive={},{},{}
        local function collect(k,list)
            each(list,function(u,p)
                local tag=aliases[u]
                if not tag or tag:sub(1,1)~=k then
                    counter=counter+1
                    tag=k..counter
                end
                alive[u]=tag
                p.kind=k
                if k=='B' then
                    if not S.track.bound[tag] then
                        local dist=gap(p,bone(u,'priming_lock_01'))
                        p.closed=math.abs(dist-0.431)<0.012
                    end
                    bombs[tag]=p
                else remotes[tag]=p end
            end)
        end
        collect('B',bodies)
        if next(bombs) then
            collect('R',controls)
            if held and next(remotes) then
                collect('C',units('C'))
                -- The designator is a competing model, never a pairing candidate.
                if not S.track.known(held) then collect('D',units('D')) end
            end
        end
        aliases=alive
        previousB,previousR=#bodies,#controls
        S.bombs,S.remotes=bombs,remotes
        S.track.scan(bombs,remotes)
    end

    -- Search in batches only while projecting a confirmed target.
    function S.cancelSearch()
        search=nil
    end
    -- Cache its owner only, checking liveness before asking for slot 1.
    function S.camera(now)
        if camUnit and U.alive(camUnit)==true and U.num_cameras(camUnit)>0 then
            return U.camera(camUnit,1)
        end
        camUnit=nil
        if now<retry then return end
        if not search then
            search=W.units(main)
            index=1
            if type(search)~='table' then search=nil;retry=now+2;return end
        end
        local last=math.min(#search,index+349)
        for i=index,last do
            local u=search[i]
            if U.alive(u)==true and (U.num_cameras(u) or 0)>0 then
                camUnit,search=u,nil
                return U.camera(u,1)
            end
        end
        index=last+1
        if index>#search then search=nil;retry=now+2 end
    end
    function S.release(dead)
        S.track.release(dead)
        S.target,S.status,S.held,search,S.waitSince=nil,nil,nil,nil,nil
    end
    function S.tick(now,me,id,aimId)
        if id~=S.held or me.entity~=S.avatar then
            S.release(me.entity~=S.avatar)
            S.avatar,S.held=me.entity,id
            if id then S.nextScan=0 end
        end
        if now<S.nextScan then return end
        local silo=S.status=='silo'
        readModels(not silo and id)
        -- Keep observing new closed pairs even with a primary equipped.
        S.nextScan=now+(next(S.track.seen) and 0.14 or 0.32)
        if not id or silo then return end
        if not next(S.bombs) or not next(S.remotes) then
            S.release(false)
            S.held=id
            return
        end
        local target,status=S.track.select(now,id,localHands(me.position),S.remotes,aimId)
        S.target,S.label,S.status=S.bombs[target],S.track.names[target],status
        if status~='silo' then S.nextScan=now+(status=='c4' and 0.14 or 0.045) end
    end
    return S
end

local live,panel,visible
local silent={c4=true,checking=true,switching=true,silo=true}
local reasons={
    conflict='BOM-30   /   换手冲突',
    ambiguous='BOM-30   /   引爆器重叠',
    unpaired='BOM-30   /   缺少配对',
    ['no-hand']='BOM-30   /   未识别手腕',
    hit='BOM-30   /   等待视角',
    hold='BOM-30   /   等待视角'
}
local nextPoll=0
local function hide()
    if live then live.cancelSearch() end
    if visible and panel then pcall(panel.clear,panel) end
    visible=nil
end
local function stopHUD()
    hide()
    if panel then pcall(panel.destroy,panel) end
    live,panel,nextPoll=nil,nil,0
end
local function frame()
    local d,sr,m3=rawget(_G,'HD2Data'),rawget(_G,'stingray'),rawget(_G,'MDL3')
    local mdl=rawget(_G,'MDL')
    local gui=m3 and m3.gui or mdl and mdl.gui
    nextPoll=clock+0.25
    if not d or not sr or not gui or not d.ready() then live=nil;hide();return end
    local m=d.mission()
    if not m or not m.in_mission then live=nil;hide();return end
    if live and live.epoch~=m.epoch then live=nil;hide() end
    if m3 and m3.ui and m3.ui.open==true then
        if live then live.release(false) end
        hide();nextPoll=clock+0.05;return
    end
    local me,age=d.player()
    if not me or not me.position or not (me.position.x and me.position.y and me.position.z)
        or (age and age>0.3) or me.life~='alive' or me.alive==false then
        if live then live.release(me and (me.life~='alive' or me.alive==false)) end
        hide();nextPoll=clock+0.05;return
    end
    local w=me.weapon
    local slot=w and w.slot
    local belt=slot=='slot_1c' or slot=='slot_20' or slot=='slot_0c'
    local id=belt and w.entity or nil
    local aim
    nextPoll=clock+0.05
    if not id then
        hide()
        if live and live.held then
            live.release(false)
            return
        end
        if live and clock<live.nextScan then return end
    else
        if live and (not live.status or silent[live.status]) and live.held==id and live.avatar==me.entity
            and clock<live.nextScan then return end
        aim=d.aim and d.aim()
        if aim and aim.frozen==true then
            if live then live.release(false) end
            hide();nextPoll=clock+0.05;return
        end
    end
    local main=sr.Application.main_world()
    if not main then live=nil;hide();return end
    if not live or live.main~=main then
        hide()
        live=scene(sr,main)
        live.epoch,live.start=m.epoch,clock+0.8
    end
    if clock<live.start then nextPoll=live.start;return end
    live.tick(clock,me,id,aim and aim.weapon)
    if not id or not live.status or silent[live.status] then
        live.waitSince=nil
        hide()
        return
    end
    -- Even a waiting label must disappear on the first holstered frame.
    nextPoll=0
    local cam
    if live.target then cam=live.camera(clock) else live.cancelSearch() end
    local reason
    if cam then
        live.waitSince=nil
    else
        live.waitSince=live.waitSince or clock
        if clock-live.waitSince<0.40 then
            -- Clear a previous target immediately, but keep camera discovery running.
            if visible and panel then pcall(panel.clear,panel) end
            visible=nil
            return
        end
        reason=reasons[live.status] or 'BOM-30   /   配对待确认'
        if visible==reason then return end
    end
    if not panel then panel=gui.canvas({layer=64}) end
    local screen=panel:screen()
    if live.target and cam then
        visible='target'
        -- The label is unique for this scene. Brief loss of the same target,
        -- camera motion and transitions across the edge must not replay the pulse.
        if live.marked~=live.label then
            live.marked,live.lockAt=live.label,clock
        end
        drawMarker(panel,screen,live.label,gap(live.target,me.position),clock-live.lockAt,
                   project(sr,cam,live.target,screen))
    else
        visible=reason
        drawWait(panel,screen,reason)
    end
end
local function updateHUD()
    if clock<nextPoll then return end
    if not pcall(frame) then
        stopHUD()
        nextPoll=clock+1
    end
end
