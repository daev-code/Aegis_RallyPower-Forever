"""Loads the real addon into the simulated client and runs the test_*.lua files. The ones that also load
PallyPowerNextForever need its repo next to this one; without it they are skipped and it says so.
Usage: python -I tests/test_rallypower.py [test_name.lua]"""
import sys,re,os,glob,subprocess
import xml.etree.ElementTree as ET
import lupa.lua51 as lupa
here=os.path.dirname(os.path.abspath(__file__)); repo=os.path.dirname(here); svdir=here+'/saved'
FOLDER={'Aegis_RallyPower':repo+'/Aegis_RallyPower','PallyPowerNextForever':os.path.dirname(repo)+'/PallyPowerNextForever'}
if len(sys.argv)<2:
    both=os.path.isdir(FOLDER['PallyPowerNextForever']); jobs={}; bad=0
    for t in sorted(glob.glob(here+'/test_*.lua')):
        if 'PallyPowerNextForever' in open(t,encoding='utf-8').read() and not both: print('SKIPPED',os.path.basename(t),'(PallyPowerNextForever is not next to this repo)')
        else: jobs[t]=subprocess.Popen([sys.executable,'-I',__file__,t],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True)
    for t,j in jobs.items():
        out=j.communicate()[0].strip().splitlines(); bad+=j.returncode!=0
        print(os.path.basename(t),'ok:' if not j.returncode else 'FAILED:',*(out[-1:] if not j.returncode else out[-8:]),sep='\n  ' if j.returncode else ' ')
    sys.exit(bad>0)
test=sys.argv[1]; test=test if os.path.exists(test) else here+'/'+test
rd=lambda p:open(p,encoding='utf-8-sig').read()
L=lupa.LuaRuntime(unpack_returned_tuples=True); g=L.globals()
load=L.eval('function(s,n) local f,e=loadstring(s,"@"..n) if not f then error(e) end return f end')
load(rd(here+'/mock.lua'),'mock')()
# a paladin's spellbook, alphabetical with Greater Blessings before the normal ones, plus an unlearned spell
spells=[l.split('|') for l in rd(svdir+'/spellbook.txt').splitlines()]; spells.sort(key=lambda x:(not x[0].startswith('Greater'),x[0]))
add=L.eval('function(n,r,f) table.insert(book,{n,r,future=f}) end')
add('Blessing of Kings','',True); add('Greater Blessing of Kings','',True)
for n,r in spells: add(n,r,False)
tag=lambda e:e.tag.split('}')[-1]
ARGS={'OnClick':'self,button,down','PreClick':'self,button,down','PostClick':'self,button,down','OnMouseUp':'self,button','OnMouseDown':'self,button','OnEvent':'self,event,...','OnUpdate':'self,elapsed','OnMouseWheel':'self,delta','OnValueChanged':'self,value'}
def dim(e):
    d=next((x for x in e.iter() if tag(x)=='AbsDimension'),None)
    return (float((d if d is not None else e).get('x') or 0),float((d if d is not None else e).get('y') or 0))
def fill(f,e,base):
    if e.get('inherits') and tag(e) not in('Texture','FontString'): g.applyTemplates(f,e.get('inherits'))
    if e.get('text') and tag(e)=='FontString': f.SetText(f,g[e.get('text')] or e.get('text'))
    if e.get('id'): f.SetID(f,int(e.get('id')))
    nm=lambda n:n.replace('$parent',(f['__parent']['__name'] or '') if f['__parent'] else '')
    for k in e:
        T=tag(k)
        if T=='Size': f.SetSize(f,*dim(k))
        elif T=='Anchors':
            for a in k:
                off=next((x for x in a if tag(x)=='Offset'),a); x,y=dim(off)
                rel=a.get('relativeTo'); rel=nm(rel) if rel else f['__parent']
                f.SetPoint(f,a.get('point'),rel,a.get('relativePoint') or a.get('point'),x,y)
        elif T=='Layers':
            for layer in k:
                for r in layer: make(r,f,base)
        elif T=='Frames':
            for c in k: make(c,f,base)
        elif T=='Scripts':
            for sc in k:
                fn=load('return function(%s) %s\nend'%(ARGS.get(tag(sc),'self,...'),sc.text or ''),tag(sc)+' '+str(f['__name']))()
                f['__s'][tag(sc)]=fn
        elif T in('NormalTexture','HighlightTexture','PushedTexture','DisabledTexture','FontString','NormalFont','HighlightFont','HitRectInsets','ResizeBounds','ThumbTexture','BarTexture','DisabledFont','TextInsets','Attributes','NormalText','HighlightText','DisabledText','ButtonText','PushedTextOffset','TitleRegion','TexCoords','Color','Shadow','Gradient','MaxResize','MinResize','Backdrop','FontHeight','KeyValues'): pass
        else: raise Exception('xml '+T)
    if tag(e)=='Texture' and e.get('file'): f.SetTexture(f,e.get('file'))
def make(e,parent,base):
    n=e.get('name')
    if e.get('virtual')=='true':
        g.xmlTemplates[n]=lambda f,e=e:fill(f,e,base); return
    if e.get('parent'): parent=g[e.get('parent')]
    if n: n=n.replace('$parent',(parent['__name'] or '') if parent else '')
    f=g.mk(tag(e),n,parent)
    fill(f,e,base)
    if e.get('hidden')=='true': f['__shown']=False
    if tag(e) not in('Texture','FontString'): g.run(f,'OnLoad')
    if e.get('hidden')=='true': f['__shown']=False
def xml(p):
    for e in ET.fromstring(rd(p)):
        if tag(e)=='Script':
            q=os.path.join(os.path.dirname(p),e.get('file')); load(rd(q),e.get('file'))()
        else: make(e,None,p)
def addon(name):
    for line in rd(f'{FOLDER[name]}/{name}.toc').splitlines():
        line=line.strip().replace('\\','/')
        if not line or line.startswith('#'): continue
        p=f'{FOLDER[name]}/{line}'
        xml(p) if line.endswith('.xml') else load(rd(p),line)()
    sv=f'{svdir}/{name}.lua'
    if os.path.exists(sv): load(rd(sv),'sv')()
    for b in ET.fromstring(rd(f'{FOLDER[name]}/Bindings.xml')):
        m=re.match(r'CLICK (\w+):',b.get('name'))
        if m: assert g[m.group(1)] is not None,b.get('name')
        if m: assert g['BINDING_NAME_'+b.get('name')],b.get('name')
    g.fire('ADDON_LOADED',name)
g.addon=addon
load(rd(test),os.path.basename(test))()
