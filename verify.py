"""Check the manifest, resource table and Lua entry point in the built archive."""
from zipfile import ZipFile
import json
import struct
from lupa.lua51 import LuaRuntime
from build import ZIP, ROOT, PATCH, sdk, source, VERSION


def readback():
    with ZipFile(ZIP) as z:
        assert z.testzip() is None
        assert json.loads(z.read('manifest.json'))['Guid']=='12853f0c-2e06-423e-819f-21c3d188f007'
        assert z.read('LICENSE')==(ROOT/'LICENSE').read_bytes()
        assert not z.read(PATCH+'.stream') and not z.read(PATCH+'.gpu_resources')
        data=z.read(PATCH)
    assert struct.unpack_from('<III',data)==(0xf0000011,1,1)
    out={}
    for off in (104,):
        row=struct.unpack_from('<7Q6I',data,off)
        key,kind,start=row[:3]
        assert kind==sdk.resource_hash("lua") and start%16==0
        assert struct.unpack_from('<II',data,start)==(row[7]-8,2)
        lua=data[start+8:start+row[7]]
        name=lua.splitlines()[0].decode().split()[-1]
        assert key==sdk.resource_hash(name) and name.startswith('mods/wzhs/sb_probe_')
        side=name.rsplit('_',1)[1]
        assert lua==source() and b'-- INCLUDE HUD' not in lua
        out[side]=lua.decode()
    assert set(out)=={'hand'}
    base='content/fac_helldivers/equipment/carryable/bomb_sting/bomb_sting'
    for unit in (base,base+'_detonator','content/fac_helldivers/equipment/backpacks/c4_charge_backpack/c4_charge_detonator',
                 'content/fac_helldivers/equipment/permanent_gear/target_designator/target_designator'):
        assert f'{sdk.resource_hash(unit):016x}' in out['hand']
    return data,out


if __name__ == '__main__':
    _, src = readback()
    for marker in ('io.open', 'sb_probe_world', 'sb_probe_hand.log', 'entity_spawned', '.marks(', 'PICK ', 'HUD_ERROR'):
        assert marker not in src['hand'], marker
    assert LuaRuntime().execute(src['hand']).version == VERSION
    print('PASS ZIP / resource IDs / Lua 5.1 loader')
