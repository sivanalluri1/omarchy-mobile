"""Real component roundtrip inside a synthetic template; no admitted BOOT images."""
import copy
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import struct
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('payload', ROOT/'scripts/package-mainline-payload.py')
payload = importlib.util.module_from_spec(spec)
spec.loader.exec_module(payload)


@unittest.skipUnless(os.environ.get('P613_PACKAGING_INPUTS'), 'Explicit offline component directory required')
class Packaging(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.work = tempfile.TemporaryDirectory(prefix='p613-payload-fixtures-')
        cls.root = Path(cls.work.name).resolve()
        inputs = Path(os.environ['P613_PACKAGING_INPUTS'])
        cls.tools = Path(os.environ['P613_AOSP_TOOLS'])
        cls.plan = {'kind':'gate2_unsigned_payload_plan', 'root':'ram-only-systemd',
                    'template_provenance':{'kind':'synthetic-test-fixture'},
                    'cmdline':['console=ttyAMA0','p613.mode=diagnostic','panic=-1']}
        for name, relative in [('kernel','kernel-export/Image.gz'),
                               ('ramdisk',os.environ.get('P613_RAM_ROOT_SUBDIR','ram-root-v3')+'/ram-systemd-diagnostic.cpio.gz'),
                               ('dtb','device-tree-schema-review/board.dtb'),
                               ('dt_validation','device-tree-schema-review/validation.json')]:
            data=(inputs/relative).read_bytes(); p=cls.root/name;p.write_bytes(data)
            cls.plan[name]={'path':str(p),'sha256':hashlib.sha256(data).hexdigest()}
        data=bytearray(payload.PARTITION);data[:8]=b'ANDROID!'
        for offset,value in [(8,1),(16,1),(36,4096),(40,2),(1644,1660),(1648,40),
                             (12,0x80080000),(20,0xa0000000),(32,0x80000100)]:
            struct.pack_into('<I',data,offset,value)
        struct.pack_into('<Q',data,1652,0xa2000000)
        data[48:64]=b'OFFLINE-FIXTURE\0'
        data[12288:12292]=b'\xd0\x0d\xfe\xed';struct.pack_into('>I',data,12292,40)
        data[16384:16388]=b'AVB0'
        struct.pack_into('>4sIIQQQ28s',data,len(data)-64,b'AVBf',1,0,16384,16384,256,bytes(28))
        path=cls.root/'template';path.write_bytes(data)
        cls.template=bytes(data)
        cls.plan['template']={'path':str(path),'sha256':hashlib.sha256(data).hexdigest()}
        cls.plan['reviewed_header']=payload.header_fields(data)
        cls.last_report=None

    @classmethod
    def tearDownClass(cls):
        if cls.last_report and os.environ.get('P613_PACKAGING_REPORT'):
            Path(os.environ['P613_PACKAGING_REPORT']).write_text(json.dumps(cls.last_report,indent=2)+'\n')
        cls.work.cleanup()

    def setUp(self):
        self.plan=copy.deepcopy(self.__class__.plan)
        self.output=self.root/self._testMethodName

    def run_build(self):
        path=self.root/(self._testMethodName+'.json');path.write_text(json.dumps(self.plan))
        return payload.build(path,self.tools,self.output)

    def replace_template(self,data):
        path=self.root/(self._testMethodName+'.template');path.write_bytes(data)
        self.plan['template']={'path':str(path),'sha256':hashlib.sha256(data).hexdigest()}

    def test_real_components_aosp_roundtrip(self):
        report=self.run_build()
        self.assertFalse(report['flash_ready']);self.assertFalse(report['authentication_metadata_copied'])
        self.assertFalse(report['authentication_verified']);self.assertFalse(report['finalization_implemented'])
        self.assertEqual(report['template_provenance']['kind'],'synthetic-test-fixture')
        self.assertLess(report['payload_bytes'],payload.MAX_PAYLOAD)
        self.assertNotEqual((self.output/'boot.unsigned-payload').stat().st_size,payload.PARTITION)
        type(self).last_report=report

    def test_wrong_component_hash(self):
        self.plan['kernel']['sha256']='0'*64
        with self.assertRaisesRegex(ValueError,'kernel SHA256'):self.run_build()

    def test_truncated_template(self):
        self.replace_template(self.template[:4096])
        with self.assertRaisesRegex(ValueError,'complete BOOT'):self.run_build()

    def test_unexpected_section(self):
        data=bytearray(self.template);struct.pack_into('<I',data,24,4096);self.replace_template(data)
        with self.assertRaisesRegex(ValueError,'Second stage'):self.run_build()

    def test_stale_authentication_bounds(self):
        data=bytearray(self.template);struct.pack_into('>Q',data,len(data)-64+20,len(data)-128);self.replace_template(data)
        with self.assertRaisesRegex(ValueError,'metadata outside'):self.run_build()

    def test_header_review_mismatch(self):
        self.plan['reviewed_header']['tags_addr']+=4096
        with self.assertRaisesRegex(ValueError,'explicit review'):self.run_build()

    def test_internal_root_rejected(self):
        self.plan['cmdline'].append('root=/dev/sda')
        with self.assertRaisesRegex(ValueError,'Unreviewed cmdline'):self.run_build()

    def test_boot_policy_override_rejected(self):
        self.plan['cmdline'].append('androidboot.verifiedbootstate=orange')
        with self.assertRaisesRegex(ValueError,'Unreviewed cmdline'):self.run_build()

    def test_dtb_evidence_stale(self):
        item=self.plan['dt_validation']; data=json.loads(Path(item['path']).read_text())
        data['artifact_sha256']={'wrong.dtb':'0'*64};p=self.root/'stale-validation';p.write_text(json.dumps(data))
        self.plan['dt_validation']={'path':str(p),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
        with self.assertRaisesRegex(ValueError,'DT validation is stale'):self.run_build()

    def test_vm_archive_rejected(self):
        p=Path(os.environ['P613_PACKAGING_INPUTS'])/(os.environ.get('P613_RAM_ROOT_SUBDIR','ram-root-v3')+'/ram-systemd-vm-fixture.cpio.gz')
        self.plan['ramdisk']={'path':str(p),'sha256':hashlib.sha256(p.read_bytes()).hexdigest()}
        with self.assertRaisesRegex(ValueError,'VM fixture'):self.run_build()

    def test_existing_output_refused(self):
        self.output.mkdir()
        with self.assertRaisesRegex(ValueError,'new local directory'):self.run_build()

    def test_symlink_input_refused(self):
        link=self.root/'linked-kernel';link.symlink_to(self.plan['kernel']['path'])
        self.plan['kernel']['path']=str(link)
        with self.assertRaisesRegex(ValueError,'Symlink input'):self.run_build()

    def test_nonregular_input_refused(self):
        self.plan['kernel']['path']='/dev/null'
        with self.assertRaisesRegex(ValueError,'regular file'):self.run_build()

    def test_unknown_load_semantics_refused(self):
        self.plan['load_address_mode']='ignore-overlaps'
        with self.assertRaisesRegex(ValueError,'Unreviewed load-address'):self.run_build()

    def test_synthetic_relocation_evidence_refused(self):
        self.plan['load_address_mode']='observed-relocated-header-fields'
        with self.assertRaisesRegex(ValueError,'real readback'):self.run_build()

    def test_load_range_overlap(self):
        data=bytearray(self.template)
        struct.pack_into('<I',data,20,0x80081000)
        self.replace_template(data)
        self.plan['reviewed_header']=payload.header_fields(data)
        with self.assertRaisesRegex(ValueError,'Overlapping component'):self.run_build()

    def test_changed_aosp_tool_refused(self):
        tools=self.root/'changed-tools'
        for name in ['mkbootimg.py','unpack_bootimg.py','gki/generate_gki_certificate.py']:
            target=tools/name;target.parent.mkdir(parents=True,exist_ok=True)
            target.write_bytes((self.tools/name).read_bytes())
        with (tools/'mkbootimg.py').open('ab') as f:f.write(b'\n# changed\n')
        path=self.root/'changed-tool-plan.json';path.write_text(json.dumps(self.plan))
        with self.assertRaisesRegex(ValueError,'AOSP tool checksum'):
            payload.build(path,tools,self.output)

    def test_oversized_payload_cleans_output(self):
        limit=payload.MAX_PAYLOAD;payload.MAX_PAYLOAD=4096
        try:
            with self.assertRaisesRegex(ValueError,'size budget'):self.run_build()
            self.assertFalse(self.output.exists())
        finally:payload.MAX_PAYLOAD=limit


if __name__=='__main__':unittest.main()
