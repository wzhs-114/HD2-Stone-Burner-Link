-- Pairing logic uses plain snapshots, never engine handles.
local function gap(a,b)
    if not a or not b then return math.huge end
    return math.sqrt((a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2)
end

local function tracker()
    local state={pairs={},seen={},names={},letters=0,bound={}}
    local chosen,streak,locked,held,lastProof,lastTime
    local bindings,owners={},{}
    local equippedAt
    local function clear()
        chosen,streak,locked,held,lastProof,lastTime=nil,0,nil,nil,nil,nil
    end
    function state.release(dead)
        clear()
        if dead then bindings,owners={},{} end
    end
    function state.known(id)
        return bindings[id]~=nil
    end
    function state.scan(bombs,remotes)
        local used={}
        state.bound=used
        for r,b in pairs(state.pairs) do
            if bombs[b] and remotes[r] then used[b]=true
            else
                state.pairs[r]=nil
                local owner=owners[r]
                if owner then bindings[owner],owners[r]=nil,nil end
                if locked==r or chosen==r then clear() end
            end
        end
        local ordered={}
        for b in pairs(bombs) do
            if not used[b] then ordered[#ordered+1]=b end
        end
        if #ordered==0 then
            state.complete=true
            if next(state.seen) then state.seen={} end
            return
        end
        local choices,count={},{}
        table.sort(ordered,function(a,b) return tonumber(a:sub(2))<tonumber(b:sub(2)) end)
        for _,b in ipairs(ordered) do
            local p=bombs[b]
            if not state.names[b] then
                state.letters=state.letters+1
                state.names[b]=state.letters<=26 and string.char(64+state.letters) or tostring(state.letters)
            end
            -- Two separate closed snapshots and mutual uniqueness. Never
            -- associate a loose remote with an already open bomb.
            if p.closed then
                for r,q in pairs(remotes) do
                    if not state.pairs[r] and q.kind=='R' then
                        local d=gap(p,q)
                        if d>=0.33 and d<=0.43 then
                            choices[r]=choices[r] and 'ambiguous' or b
                            count[b]=(count[b] or 0)+1
                        end
                    end
                end
            end
        end
        local pending={}
        for r,b in pairs(choices) do
            if count[b]==1 then
                if state.seen[r]==b then
                    state.pairs[r]=b
                    used[b]=true
                else pending[r]=b end
            end
        end
        state.seen=pending
        state.complete=true
        for _,b in ipairs(ordered) do
            if not used[b] then state.complete=false;break end
        end
    end
    function state.select(now,id,hands,remotes,aimId)
        if not id then clear();return nil,'off' end
        if held~=id or (lastTime and now-lastTime>0.23) then
            clear()
            held,equippedAt=id,now
        end
        lastTime=now
        local best,first,second=nil,math.huge,math.huge
        local mixed=false
        for r,p in pairs(remotes) do
            if p.kind=='D' then mixed=true end
            local d=math.huge
            for _,h in ipairs(hands) do d=math.min(d,gap(h,p)) end
            if d<first then second,first,best=first,d,r
            elseif d<second then second=d end
        end
        local unique=first<=0.235 and second-first>=0.085
        -- The belt changes first. During a launch the active weapon may be
        -- missing for over a second while the outgoing model passes a wrist.
        if aimId~=id then
            chosen,streak,locked=nil,0,nil
            return nil,'switching'
        end
        if unique and remotes[best].kind=='D' then
            if best~=chosen then chosen,streak=best,0 end
            streak,locked=streak+1,nil
            -- Suppress only this draw. Never assign a silo to the BOM owner map.
            if streak>=3 and now-equippedAt>=0.70 then return nil,'silo' end
            return nil,'checking'
        end
        if unique and remotes[best].kind=='C' then clear();return nil,'c4' end
        if first<=0.235 and not unique then
            chosen,streak,locked=nil,0,nil
            return nil,mixed and 'checking' or 'ambiguous'
        end
        if unique and state.pairs[best] then
            -- Equipment IDs can change before the old model leaves the hand.
            -- Reject only the conflicting sample. Never overwrite either owner.
            if (bindings[id] and bindings[id]~=best) or (owners[best] and owners[best]~=id) then
                chosen,streak,locked=nil,0,nil
                return nil,mixed and 'checking' or 'conflict'
            end
            if best~=chosen then chosen,streak,locked=best,0,nil end
            streak=streak+1
            local known=bindings[id]==best
            local settled=known or second==math.huge or now-equippedAt>=0.26
            if settled and streak>=(known and 2 or 3) then
                locked,lastProof=best,now
                bindings[id],owners[best]=best,id
                return state.pairs[best],'hit'
            end
        else
            streak,chosen=0,nil
            if unique then locked=nil;return nil,mixed and 'checking' or 'unpaired' end
        end
        -- Only bridge a few missing wrist frames for the SAME equipped entity.
        if locked and remotes[locked] and now-lastProof<=0.18 and (not unique or best==locked) then
            return state.pairs[locked],'hold'
        end
        locked=nil
        if mixed then return nil,'checking' end
        return nil,#hands==0 and 'no-hand' or 'wait'
    end
    return state
end
