-- HD2-Addon: mods/wzhs/sb_probe_hand
-- @loader mdl3
-- SPDX-License-Identifier: LicenseRef-MITNC-1.0
local mod={name='BOM-30 配对高亮', version='0.3.0-rc.3', options={}}
local active,clock=false,0
-- INCLUDE HUD
function mod.on_disable()
    active=false
    stopHUD()
end
function mod.on_enable()
    mod.on_disable()
    active,clock=true,0
end
function mod.on_update(_,dt)
    if not active then return end
    clock=clock+((type(dt)=='number' and dt>0 and dt<60) and dt or 1/60)
    updateHUD()
end
return mod
