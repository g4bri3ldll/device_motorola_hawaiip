#!/usr/bin/env python3
import re, glob, os
import xml.etree.ElementTree as ET
D=os.environ.get('D','/home/gabryel/device/motorola/hawaiip')
svc_if={}; cur=None
for f in sorted(glob.glob(D+'/rootdir/etc/init/**/*.rc',recursive=True)):
    for line in open(f,errors='replace').read().replace('\r','').splitlines():
        s=line.strip()
        if s.startswith('service '): cur=s.split()[1]
        elif s.startswith(('on ','import ')): cur=None
        elif cur and s.startswith('interface '):
            svc_if.setdefault(cur,[]).append(s.split(None,1)[1])
chk={}
for line in open(D+'/configs/services_check.txt'):
    p=line.split()
    if len(p)>=3: chk[p[1]]=p[0]
files=[D+'/vintf/manifest.xml']+sorted(glob.glob(D+'/vintf/manifest/*.xml'))
out=[]; cnt={}
for f in files:
    try: root=ET.parse(f).getroot()
    except Exception as e:
        out.append('ERRO-XML  '+os.path.basename(f)+' '+str(e)); continue
    for hal in root.iter('hal'):
        name=hal.findtext('name'); fmt=hal.get('format'); tr=hal.findtext('transport') or '-'
        pat=re.compile(re.escape(name)+(r'\.I[A-Z]' if fmt=='aidl' else r'@'))
        svcs=[]
        for s,ifs in svc_if.items():
            for i in ifs:
                t=i.split(); iface=t[1] if t[0]=='aidl' and len(t)>1 else t[0]
                if pat.match(iface): svcs.append(s); break
        if svcs:
            st='OK' if all(chk.get(s)=='OK' for s in svcs) else 'BINARIO-AUSENTE'
        else:
            st='PASSTHROUGH' if tr=='passthrough' else 'SEM-INIT'
        cnt[st]=cnt.get(st,0)+1
        out.append('%-16s %-4s %s (%s) <- %s  [%s]'%(st,fmt,name,tr,','.join(svcs) or '-',os.path.basename(f)))
print('\n'.join(sorted(out)))
print('---',cnt)
