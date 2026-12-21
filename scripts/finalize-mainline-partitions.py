#!/usr/bin/env python3
"""Local partition candidates under the exact observed unsigned development policy.
No tablet access; no signed-policy fallback or modification of top-level vbmeta.
"""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys

HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('payload',HERE/'package-mainline-payload.py')
payload=importlib.util.module_from_spec(spec);spec.loader.exec_module(payload)
require=payload.require
regular=payload.regular
sha=payload.digest


def policy(text):
    def value(label):
        match=re.search(r'^'+re.escape(label)+r':\s*(.+)$',text,re.M)
        require(match is not None,'Missing policy field: '+label)
        return match[1].strip()
    result={'algorithm':value('Algorithm'),'rollback_index':int(value('Rollback Index')),
            'rollback_index_location':int(value('Rollback Index Location')),'flags':int(value('Flags'))}
    require(result['algorithm']=='NONE','Signed partition requires its trusted signing path; no unsigned fallback')
    # Preserve the observed bitfield exactly; no caller override exists.
    require(result['flags'] in [0,3],'Unreviewed existing footer flags')
    return result


def table(data):
    require(len(data)>=64,'Truncated DTBO table')
    magic,total,header,entry,count,offset,page,version=struct.unpack_from('>8I',data)
    require(magic==0xd7b7ab1e and header==32 and entry==32 and count==1 and
            offset==32 and page==4096 and version==0 and 64<=total<=len(data),'Unreviewed DTBO table format')
    size,start,identifier,revision,*custom=struct.unpack_from('>8I',data,offset)
    require(identifier==revision==0 and custom==[0,0,0,0] and 64<=start and
            start+size<=total,'Unreviewed DTBO selection/entry')
    return data[start:start+size]


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--readbacks',type=Path,required=True)
    parser.add_argument('--payload-dir',type=Path,required=True)
    parser.add_argument('--overlay',type=Path,required=True)
    parser.add_argument('--avb-source',type=Path,required=True)
    parser.add_argument('--libufdt-source',type=Path,required=True)
    parser.add_argument('--output-dir',type=Path,required=True)
    args=parser.parse_args()
    pins=json.loads((HERE.parent/'configs/mainline/aosp-partition-tools.json').read_text())
    tools={}
    for name,root in [('avb',args.avb_source),('libufdt',args.libufdt_source)]:
        path=root/pins[name]['relative_path']
        require(sha(regular(path,2*1024**2))==pins[name]['sha256'],'Tool checksum mismatch')
        tools[name]=path
    env=dict(os.environ,PYTHONDONTWRITEBYTECODE='1')
    def avb(action,path,*extra):
        return subprocess.check_output([sys.executable,str(tools['avb']),action,'--image',str(path),*extra],
                                       env=env,stderr=subprocess.STDOUT,text=True)
    inv=json.loads(regular(args.readbacks/'inventory.json',1024**2))
    require(inv['complete'] and inv['properties']['ro.boot.em.model']=='SM-P613' and
            inv['properties']['ro.boot.flash.locked']=='0' and
            inv['properties']['ro.boot.verifiedbootstate']=='orange','Actual development policy not established')
    readbacks={r['name']:r for r in inv['partition_readbacks']}
    originals={};policies={};verification={}
    for name in ['boot','dtbo','vbmeta']:
        record=readbacks[name];path=args.readbacks/(name+'.img')
        data=regular(path,128*1024**2)
        require(record['device_before_host_device_after_match'] and len(data)==record['bytes'] and
                sha(data)==record['sha256'],'Fresh readback verification failed')
        originals[name]=data
        if name!='vbmeta':
            original_info=avb('info_image',path)
            require(re.search(r'^      Hash Algorithm:\s*sha256$',original_info,re.M) is not None and
                    re.search(r'^      Partition Name:\s*'+name+r'$',original_info,re.M) is not None and
                    re.search(r'^      Flags:\s*0$',original_info,re.M) is not None,
                    'Unreviewed source hash descriptor policy')
            policies[name]=policy(original_info)
            verification[name]=avb('verify_image',path)
    # Original table is understood; the new table retains selection, not Android overlay bytes.
    table(originals['dtbo'])
    report=json.loads(regular(args.payload_dir/'report.json',1024**2))
    require(report['result']=='UNSIGNED_PAYLOAD_ONLY_NOT_FOR_FLASHING' and
            report['template_provenance']['kind']=='fresh-private-readback' and
            report['inputs']['template']==sha(originals['boot']) and not report['authentication_metadata_copied'],
            'Unsigned payload lacks actual-template provenance')
    binary=regular(args.payload_dir/'boot.unsigned-payload',payload.MAX_PAYLOAD)
    require(sha(binary)==report['payload_sha256'],'Payload report is stale')
    require(payload.header_fields(binary)==payload.header_fields(originals['boot']),'Nominal header changed')
    overlay=regular(args.overlay,1024**2)
    manifest=json.loads((HERE.parent/'docs/build-records/gate2/offline-milestones.json').read_text())
    reviewed=[a['sha256'] for a in manifest['artifacts'] if a['path'].endswith('/gta4xlve-overlay-explicit.dtbo')]
    require(sha(overlay) in reviewed,'Overlay hash is not reviewed')
    output=args.output_dir.absolute()
    require(not output.exists() and output.parent.is_dir() and
            not any(p.is_symlink() for p in [output,*output.parents]),'Require a new nonsymlink output directory')
    output.mkdir(mode=0o700)
    try:
        (output/'boot.img').write_bytes(binary)
        subprocess.run([sys.executable,str(tools['libufdt']),'create',str(output/'dtbo.img'),
                        '--page_size=4096','--version=0',str(args.overlay)],env=env,check=True,capture_output=True)
        require(table((output/'dtbo.img').read_bytes())==overlay,'DTBO table entry failed roundtrip')
        outputs={}
        for name in ['boot','dtbo']:
            path=output/(name+'.img');prior=policies[name]
            subprocess.run([sys.executable,str(tools['avb']),'add_hash_footer','--image',str(path),
                            '--partition_name',name,'--partition_size',str(len(originals[name])),
                            '--algorithm',prior['algorithm'],'--hash_algorithm','sha256',
                            '--flags',str(prior['flags']),'--rollback_index',str(prior['rollback_index']),
                            '--rollback_index_location',str(prior['rollback_index_location'])],
                           env=env,check=True,capture_output=True)
            info=avb('info_image',path)
            require(policy(info)==prior,'Existing partition footer policy changed')
            verified=avb('verify_image',path)
            (output/(name+'-avb-info.txt')).write_text(info)
            (output/(name+'-integrity-verification.txt')).write_text(verified)
            data=regular(path,len(originals[name]));require(len(data)==len(originals[name]),'Partition size changed')
            outputs[name]={'bytes':len(data),'sha256':sha(data),'footer_policy':prior,'hash_integrity_verified':True}
        parsed=payload.inspector.inspect((output/'boot.img').read_bytes(),len(originals['boot']),outputs['boot']['sha256'])
        require(parsed['component_sizes']['kernel']==len((args.payload_dir/'kernel').read_bytes()),'BOOT component size changed')
        require(table((output/'dtbo.img').read_bytes())==overlay,'Final DTBO entry changed')
        require(sha(regular(args.readbacks/'vbmeta.img',128*1024**2))==sha(originals['vbmeta']),'Top-level vbmeta input changed')
        final={'result':'POLICY_MATCHED_PARTITION_CANDIDATES_NOT_HARDWARE_ADMITTED','flash_ready':False,
               'hardware_admitted':False,'authentication_verified':False,'footer_integrity_verified':True,
               'top_level_vbmeta_modified':False,'existing_footer_policy_changed':False,
               'trusted_signed_chain_verified':False,'source_template_sha256':sha(originals['boot']),
               'top_level_vbmeta_sha256':sha(originals['vbmeta']),'tools':pins,'outputs':outputs,
               'candidate_physical_placement_verified':False,
               'requirements':['Attended Samsung boot/USB/power qualification and restoration review',
                               'No vbmeta, verification flag, lock state or rollback change is authorized by this artifact',
                               'Unsigned checksums are integrity checks, not cryptographic authentication']}
        (output/'report.json').write_text(json.dumps(final,indent=2)+'\n')
        (output/'NOT_HARDWARE_ADMITTED.txt').write_text('Local structural/integrity candidates only; no device writes performed.\n')
        print('BOOT and DTBO candidates structurally validated; existing footer policies preserved; no tablet writes.')
    except Exception:
        shutil.rmtree(output)
        raise


if __name__=='__main__':
    try:main()
    except (OSError,ValueError,KeyError,struct.error,subprocess.CalledProcessError) as error:
        sys.exit(str(error))
