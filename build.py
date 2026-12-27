"""Build one additive patch with only the MDL3 HUD entry point."""
import json
import os
import struct
import sys
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parent
SDK = os.environ.get('HD2_SDK')
if not SDK or not (Path(SDK) / 'gui_assets.py').is_file():
    raise SystemExit('Set HD2_SDK to the MDL3 "For Modder" directory containing gui_assets.py.')
sys.path.insert(0, SDK)
import gui_assets as sdk

VERSION = '0.3.0-rc.5'
GUID = '12853f0c-2e06-423e-819f-21c3d188f007'
PATCH = sdk.ARCHIVE
ZIP = ROOT / 'dist' / f'BOM-30-Pair-Highlight-{VERSION}.zip'
manifest = {
    'Version': 1, 'Guid': GUID, 'Name': f'BOM-30 石焚器配对高亮 {VERSION}',
    'Description': '拿出引爆器时，标记对应石焚器的位置和距离。配对为实测推断，待确认时不指向目标。需要 MDL3 3.6 和 HD2 Data Hub。',
    'Options': []
}

def source():
    content = (ROOT / 'hand.lua').read_bytes()
    assert content.count(b'-- INCLUDE HUD') == 1
    return content.replace(b'-- INCLUDE HUD', b'\n'.join(
        (ROOT / f'{part}.lua').read_bytes() for part in ('pair', 'display', 'scene')))


def build():
    name, row = sdk.lua_row(ROOT / 'hand.lua')
    body = source()
    assert name == 'mods/wzhs/sb_probe_hand'
    assert VERSION.encode() in body
    row = (*row[:2], struct.pack('<II', len(body), 2) + body, b'')
    main, gpu = sdk.make_archive([row])
    files = {'manifest.json': json.dumps(manifest, ensure_ascii=False, indent=2).encode(),
             'LICENSE': (ROOT/'LICENSE').read_bytes(), PATCH: main,
             PATCH+'.stream': b'', PATCH+'.gpu_resources': gpu}
    ZIP.parent.mkdir(exist_ok=True)
    tmp = ZIP.with_suffix('.zip.tmp')
    with ZipFile(tmp, 'w') as z:
        for name, body in files.items():
            z.writestr(ZipInfo(name), body, compress_type=ZIP_DEFLATED)
    with ZipFile(tmp) as z:
        assert z.testzip() is None
        assert all(z.read(name) == body for name, body in files.items())
    tmp.replace(ZIP)
    print(ZIP, ZIP.stat().st_size)


if __name__ == '__main__':
    build()
