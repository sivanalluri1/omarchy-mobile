#!/usr/bin/env python3
"""Offline DTB identity/range checks. No device access or flashing."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess


def get(path, node, prop, kind='x'):
    value=subprocess.check_output(['fdtget','-t',kind,str(path),node,prop],text=True).strip()
    return value.split() if kind=='s' else [int(v,16) for v in value.split()]


def ranges(path):
    if get(path,'/reserved-memory','#address-cells') != [2] or get(path,'/reserved-memory','#size-cells') != [2]:
        raise ValueError('Unreviewed reserved-memory cell encoding')
    nodes=subprocess.check_output(['fdtget','-l',str(path),'/reserved-memory'],text=True).split()
    result=[]
    for node in nodes:
        full='/reserved-memory/'+node
        props=subprocess.check_output(['fdtget','-p',str(path),full],text=True).split()
        if 'reg' not in props:continue
        values=get(path,full,'reg')
        if len(values)%4:raise ValueError('Malformed reserved-memory reg: '+node)
        for i in range(0,len(values),4):
            a,b,c,d=values[i:i+4];start=(a<<32)|b;size=(c<<32)|d
            if not size:raise ValueError('Zero reserved range: '+node)
            result.append({'node':node,'start':start,'size':size,'end':start+size})
    return sorted(result,key=lambda r:(r['start'],r['node']))


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('board',type=Path);p.add_argument('merged',type=Path)
    p.add_argument('--schema-log',type=Path,required=True)
    args=p.parse_args()
    for file in [args.board,args.merged,args.schema_log]:
        if not file.is_file():p.error('Expected local regular file: '+str(file))
    result={'hardware_admitted':False,'schema_validation_passed':False,'errors':[]}
    try:
        for file in [args.board,args.merged]:
            if get(file,'/','compatible','s')!=['samsung,gta4xlve','qcom,sm7125']:
                raise ValueError('Wrong board identity')
            if get(file,'/','qcom,board-id')!=[0x22,0] or get(file,'/','qcom,msm-id')!=[0x1bb,0]:
                raise ValueError('Wrong Qualcomm boot selection IDs')
        before,after=ranges(args.board),ranges(args.merged)
        if before!=after:raise ValueError('Overlay changed reserved-memory ranges')
        for a,b in zip(after,after[1:]):
            if a['end']>b['start']:raise ValueError('Overlapping reserved ranges: '+a['node']+' / '+b['node'])
        target=[r for r in after if r['node']=='ramoops@b4600000']
        if len(target)!=1 or target[0]['start']!=0xb4600000 or target[0]['size']!=0x100000:
            raise ValueError('Unexpected ramoops reservation')
        props=subprocess.check_output(['fdtget','-p',str(args.merged),'/reserved-memory/ramoops@b4600000'],text=True).split()
        if 'no-map' not in props:raise ValueError('Missing ramoops no-map')
        result.update(identity_passed=True,range_merge_checks_passed=True,reserved_ranges=after)
    except (ValueError,subprocess.CalledProcessError,AssertionError) as e:
        result['errors'].append(str(e))
    text=args.schema_log.read_text()
    result['schema_diagnostic_count']=sum('.dtb: ' in line for line in text.splitlines())
    result['schema_validation_passed']=not text.strip()
    if not result['schema_validation_passed']:result['errors'].append('DT schema diagnostics remain; tool exit zero is not a pass')
    result['artifact_sha256']={file.name:hashlib.sha256(file.read_bytes()).hexdigest() for file in [args.board,args.merged]}
    print(json.dumps(result,indent=2))
    return 1 if result['errors'] else 0


if __name__=='__main__':raise SystemExit(main())
