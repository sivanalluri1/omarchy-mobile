#!/usr/bin/env python3
"""Read-only, serial-pinned recovery inventory/readbacks. Private outputs only."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import subprocess


def add_same_named(layout,parts):
    """Add partitions that by-name cannot reach because another one has the same name.

    parts: (kernel name, partition label, partition number, bytes) from sysfs.
    They are keyed '<label>-<kernel name>'; every other key stays the by-name one.
    """
    linked={v['target'] for v in layout.values()}
    for base,label,number,size in parts:
        target='/dev/block/'+base
        if target in linked:continue
        if not re.fullmatch('[a-zA-Z0-9_-]+',label) or not re.fullmatch('sd[a-z][0-9]+',base):
            raise ValueError('Unexpected partition name')
        key=label+'-'+base
        if key in layout:raise ValueError('Ambiguous partition key '+key)
        layout[key]={'target':target,'partition_number':number,'bytes':size}
    return layout


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--serial',required=True)
    p.add_argument('--output',type=Path,required=True)
    p.add_argument('--all-nondata',action='store_true',help='Also read all physical partitions except userdata/super; never entire parent disks')
    args=p.parse_args()
    out=args.output.absolute()
    if out.exists() or not out.parent.is_dir() or any(x.is_symlink() for x in [out,*out.parents]):
        p.error('Require a new private directory under an existing nonsymlink parent')
    adb=['adb','-s',args.serial]
    def shell(command):
        return subprocess.check_output(adb+['shell',command],timeout=120).decode().strip()
    if subprocess.check_output(adb+['get-state'],timeout=10).strip()!=b'recovery':
        p.error('Device must be in existing recovery, not Android/sideload')
    if not shell('id').startswith('uid=0('):p.error('Root recovery access required')
    if shell('getprop ro.product.device')!='gta4xlveu':p.error('Unexpected device')
    out.mkdir(mode=0o700)
    props=['ro.product.model','ro.product.device','ro.product.vendor.model','ro.boot.em.model',
           'ro.build.display.id','ro.boot.bootloader','ro.boot.flash.locked',
           'ro.boot.vbmeta.device_state','ro.boot.verifiedbootstate','ro.boot.avb_version',
           'ro.boot.veritymode','ro.boot.hardware.revision']
    record={'mode':'READ_ONLY_RECOVERY','device_serial':args.serial,
            'properties':{name:shell('getprop '+name) for name in props},
            'kernel':shell('uname -a'),'partition_readbacks':[],'block_layout':{}}
    (out/'cmdline.txt').write_text(shell('cat /proc/cmdline')+'\n')
    (out/'mounts.txt').write_text(shell('cat /proc/mounts')+'\n')
    names=shell('ls /dev/block/by-name').split()
    for name in names:
        if not re.fullmatch('[a-zA-Z0-9_-]+',name):raise ValueError('Unexpected partition name')
        target=shell('readlink -f /dev/block/by-name/'+name)
        if not target.startswith('/dev/block/'):raise ValueError('Unexpected block target')
        base=target.rsplit('/',1)[1]
        part=shell('if [ -f /sys/class/block/'+base+'/partition ]; then cat /sys/class/block/'+base+'/partition; fi')
        size=int(shell('blockdev --getsize64 /dev/block/by-name/'+name))
        record['block_layout'][name]={'target':target,'partition_number':part or None,'bytes':size}
    listing=shell('for d in /sys/class/block/sd*; do [ -f $d/partition ] || continue; '
                  'echo "${d##*/} $(cat $d/partition) $(cat $d/size) $(sed -n s/^PARTNAME=//p $d/uevent)"; done')
    parts=[]
    for line in listing.splitlines():
        base,number,sectors,label=line.split()
        parts.append((base,label,number,int(sectors)*512))
    add_same_named(record['block_layout'],parts)
    missing={'/dev/block/'+x[0] for x in parts}-{v['target'] for v in record['block_layout'].values()}
    if missing or not parts:raise ValueError('Partitions not covered: '+str(sorted(missing)))
    (out/'inventory.json').write_text(json.dumps(record,indent=2)+'\n')
    selected=['boot','dtbo','recovery','vbmeta','vbmeta_system']
    if args.all_nondata:
        selected=sorted(n for n,v in record['block_layout'].items()
                        if v['partition_number'] is not None and n not in ['userdata','super']
                        and not n.startswith(('userdata-','super-')))
        if sum(record['block_layout'][n]['bytes'] for n in selected)>8*1024**3:
            raise ValueError('Nondata backup exceeds reviewed 8 GiB budget')
    record['selected_partitions']=selected
    for name in selected:
        size=record['block_layout'][name]['bytes']
        if size<=0 or size>(1024**3 if args.all_nondata else 128*1024*1024):raise ValueError('Unexpected critical partition size')
        device=record['block_layout'][name]['target']
        before=shell('sha256sum '+device).split()[0]
        if not re.fullmatch('[a-f0-9]{64}',before):raise ValueError('Invalid device digest')
        path=out/(name+'.img');hasher=hashlib.sha256();count=0
        with path.open('xb') as stream:
            process=subprocess.Popen(adb+['exec-out','cat',device],stdout=subprocess.PIPE,stderr=subprocess.PIPE)
            while True:
                data=process.stdout.read(1024*1024)
                if not data:break
                count+=len(data)
                if count>size:process.kill();raise ValueError('Readback exceeds partition size')
                stream.write(data);hasher.update(data)
            error=process.stderr.read();status=process.wait(timeout=30)
        after=shell('sha256sum '+device).split()[0]
        if status or count!=size or before!=after or before!=hasher.hexdigest():
            raise RuntimeError('Readback verification failed for '+name+': '+error.decode(errors='replace'))
        record['partition_readbacks'].append({'name':name,'bytes':count,'sha256':before,
                                              'device_before_host_device_after_match':True})
        (out/'inventory.json').write_text(json.dumps(record,indent=2)+'\n')
        print(name+': readback and three-way checksum verified',flush=True)
    record['complete']=True
    (out/'inventory.json').write_text(json.dumps(record,indent=2)+'\n')
    print('Private recovery set complete. No partition writes or mounts performed.')


if __name__=='__main__':main()
