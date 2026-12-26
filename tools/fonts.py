"""把中文字型縮成遊戲用得到的字。用法：python3 tools/fonts.py NotoSansCJK-Medium.ttc LXGWWenKaiTC-Medium.ttf"""
import sys,glob,subprocess,os
root=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
used=set(''.join(open(f,encoding='utf8').read() for e in('scripts/*.gd','data/*.json','maps/*.tscn','web/*.html') for f in glob.glob(f'{root}/{e}')))
big5=set()
for a in range(0xA1,0xC7):
    for b in list(range(0x40,0x7F))+list(range(0xA1,0xFF)):
        try: big5.add(bytes([a,b]).decode('big5'))
        except Exception: pass
asc={chr(c) for c in range(32,127)}|{chr(c) for c in range(0x3041,0x30FF)}
def cut(src,out,chars,*x):
    t='/tmp/chars.txt';open(t,'w',encoding='utf8').write(''.join(sorted(c for c in chars if c>=' ')))
    subprocess.run([sys.executable,'-m','fontTools.subset',src,f'--text-file={t}',f'--output-file={root}/fonts/{out}','--layout-features=kern,vert,palt','--no-hinting','--desubroutinize',*x],check=True);print(out,os.path.getsize(f'{root}/fonts/{out}')//1024,'KB')
cut(sys.argv[1],'sans.otf',used|big5|asc|set('▲▼★♥♪'),'--font-number=3')
cut(sys.argv[2],'kai.ttf',used|asc)
