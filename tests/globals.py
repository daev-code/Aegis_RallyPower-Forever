"""Lists called functions that are neither the addon's own nor in client_names.txt, to check by hand."""
import re,glob,os
here=os.path.dirname(os.path.abspath(__file__)); root=os.path.dirname(here)+'/Aegis_RallyPower'
src={}
for p in glob.glob(root+'/**/*.lua',recursive=True)+glob.glob(root+'/**/*.xml',recursive=True):
    t=open(p,encoding='utf-8',errors='replace').read()
    t=re.sub(r'--\[\[.*?\]\]','',t,flags=re.S); t=re.sub(r'--[^\n]*','',t)
    src[p]=t
al='\n'.join(src.values())
defd=set(re.findall(r'function\s+([A-Za-z_]\w*)\s*\(',al))|set(re.findall(r'(?:local\s+)?([A-Za-z_]\w*)\s*=\s*function',al))|set(re.findall(r'local\s+([A-Za-z_]\w*)',al))
for m in re.findall(r'local\s+([\w\s,]+?)=',al): defd|={x.strip() for x in m.split(',')}
known=set(open(here+'/client_names.txt',encoding='utf-8').read().split())
calls={}
for p,t in src.items():
    for m in re.finditer(r'(?<![\w.:"\'])([A-Za-z_]\w*)\s*\(',re.sub(r'"[^"\n]*"','""',t) if p.endswith('.lua') else t):
        calls.setdefault(m.group(1),set()).add(os.path.basename(p))
lua=set('if and or not elseif while until return function pairs ipairs type tonumber tostring pcall select unpack error next setmetatable getmetatable rawget rawset assert abs floor ceil mod max min format strfind strsub gsub strlower strupper tinsert tremove sort wipe in for local date time print hooksecurefunc issecretvalue'.split())
for n in sorted(calls):
    if n in defd or n in known or n in lua: continue
    print(n,sorted(calls[n]))
