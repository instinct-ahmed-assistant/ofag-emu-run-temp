import sys,re,subprocess,xml.etree.ElementTree as ET
# usage: tap.py key value  (key: text|content-desc) -> taps center of first node whose attribute contains value
key,val=sys.argv[1],sys.argv[2]
subprocess.run(['adb','shell','uiautomator','dump','/sdcard/u.xml'],capture_output=True)
x=subprocess.run(['adb','exec-out','cat','/sdcard/u.xml'],capture_output=True).stdout.decode('utf8','ignore')
open('out/last-dump.xml','w').write(x)
for n in ET.fromstring(x).iter('node'):
    if val in (n.get(key,'') if key!='class' else n.get('class','')):
        a=list(map(int,re.findall(r'\d+',n.get('bounds'))));cx,cy=(a[0]+a[2])//2,(a[1]+a[3])//2
        print('TAP',key,val,a,flush=True);subprocess.run(['adb','shell','input','tap',str(cx),str(cy)]);sys.exit(0)
print('NOTFOUND',key,val);sys.exit(1)
