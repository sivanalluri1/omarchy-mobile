#!/usr/bin/env python3
"""Offline negative fixtures for battery thermistor binding requirements."""
import argparse,json,shutil,subprocess
from pathlib import Path
p=argparse.ArgumentParser(description=__doc__);p.add_argument('dtb',type=Path);p.add_argument('schema',type=Path);p.add_argument('output',type=Path);a=p.parse_args();a.output.mkdir(parents=True,exist_ok=True)
node='/soc@0/geniqup@8c0000/i2c@890000/sm5714-fg@71'
def check(f):
 r=subprocess.run(['dt-validate','-s',str(a.schema),str(f)],capture_output=True,text=True,check=True)
 return r.stdout+r.stderr
assert not check(a.dtb).strip(),'Positive DTB is not schema-clean'
fixtures=[('missing-table',['-d','siliconmitus,battery-temperature-table'],'dependency'),
          ('missing-channel',['-d','io-channels'],'dependency'),
          ('wrong-channel-name',['-t','s','io-channel-names','unqualified-sensor'],'battery-temperature'),
          ('out-of-range-adc',['-t','x','siliconmitus,battery-temperature-table','11170','12c','11171','fa'],'65535')]
results=[]
for name,args,expected in fixtures:
 f=a.output/(name+'.dtb');shutil.copyfile(a.dtb,f)
 options=args[:1] if args[0]=='-d' else args[:2];values=args[1:] if args[0]=='-d' else args[2:]
 subprocess.run(['fdtput',*options,str(f),node,*values],check=True)
 text=check(f);(a.output/(name+'.log')).write_text(text)
 assert expected in text,name+' did not reject expected invalid input'
 results.append({'case':name,'rejected':True})
print(json.dumps({'positive_schema_clean':True,'negative_fixtures':results},indent=2))
