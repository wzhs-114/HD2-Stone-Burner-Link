"""Run the final patch, simulate native calls, and render actual HUD commands."""
import math
from lupa.lua51 import LuaRuntime
from verify import readback
from build import ROOT


def render(frames):
    from PIL import Image, ImageDraw, ImageFont
    dest=ROOT/'dist'/'hud-check.png'
    # Rasterize the actual command stream at 4x; the in-game font is supplied by MDL3.
    S=4
    preview=Image.new('RGB',(1080,490),'#11161d')
    title=ImageFont.truetype('C:/Windows/Fonts/msyh.ttc',17)
    labels={'A':'A   /   Target • 屏内目标','B':'B   /   Switched • 换手后','edge':'Right • 右侧屏外','behind':'Behind • 正后方',
            'wait':'Unconfirmed • 等待确认','clear':'Holstered • 收起后隐藏'}
    positions={'A':0,'B':1,'edge':2,'behind':3,'wait':4,'clear':5}
    for name,commands in frames:
        i=positions[name]
        bg=['#122449','#39465a','#b89269','#26334b','#192a46','#192a46'][i]
        im=Image.new('RGB',(344*S,185*S),bg)
        d=ImageDraw.Draw(im,'RGBA')
        x,y=next(((args[1],args[2]) for cmd,args in commands if cmd=='text'),(0,0))
        if name=='edge': x-=21
        if name in ('A','B'): y+=10
        def pt(u,v): return ((u-x+172)*S,(v-y+92)*S)
        def color(c): return tuple(c[j] for j in range(1,5))
        for cmd,args in commands:
            if cmd=='rect':
                u,v,w,h,c=args
                d.rectangle((pt(u,v),pt(u+w,v+h)),fill=color(c))
            elif cmd=='line':
                u,v,a,b,w,c=args
                k=w/(2*math.hypot(a-u,b-v))
                dx,dy=(b-v)*k,(u-a)*k
                d.polygon([pt(u+dx,v+dy),pt(u-dx,v-dy),pt(a-dx,b-dy),pt(a+dx,b+dy)],fill=color(c))
            elif cmd=='text':
                s,u,v,opts=args
                f=ImageFont.truetype('C:/Windows/Fonts/msyhbd.ttc',round(opts.size*S))
                # Simulate the in-game bearings. The fallback font uses a different text box.
                if s in ('A','B'):
                    u-=(2.25 if s=='A' else 1.25)*opts.size/18
                    v-=1.1*opts.size/18
                d.text(pt(u,v),s,font=f,anchor='mm',fill=color(opts.color))
            else:
                raise AssertionError(cmd)
        X,Y=(i%3)*356+12,(i//3)*239+44
        preview.paste(im.resize((344,185),Image.Resampling.LANCZOS),(X,Y))
        ImageDraw.Draw(preview).text((X+3,Y-31),labels[name],font=title,fill='#dce2eb')
    preview.save(dest)


def run():
    L=LuaRuntime()
    frames=[]
    pending=[]
    def event(cmd,*args):
        if cmd=='begin' or cmd=='clear':
            pending.clear()
        elif cmd=='capture':
            frames.append((args[0],pending.copy()))
        elif cmd!='finish':
            pending.append((cmd,args))
    L.globals().event=event
    L.globals().payload=readback()[1]['hand']
    L.execute((ROOT/'hud_test.lua').read_text(encoding='utf8'))
    assert [len(cmds)>0 for _,cmds in frames]==[True,True,True,True,True,False]
    render(frames)
    print('PASS packaged HUD / switching / ambiguity / 4K / edge / C4 / lifecycle')


if __name__=='__main__':
    run()
