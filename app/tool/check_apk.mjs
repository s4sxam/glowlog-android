// Inspect the release artifact itself. No trust in the source manifest.
import {readFileSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {inflateRawSync} from 'node:zlib';
import {createHash} from 'node:crypto';
import assert from 'node:assert/strict';
import {resolve} from 'node:path';

const apk = resolve(process.argv[2] ?? 'build/app/outputs/flutter-apk/app-release.apk');
const bytes = readFileSync(apk);
const run = (command, args) => execFileSync(command, args, {encoding: 'utf8', windowsHide: true});
const permissions = run('aapt', ['dump','permissions',apk]);
const allowed = new Set([
  'android.permission.INTERNET', 'android.permission.REQUEST_INSTALL_PACKAGES',
  'android.permission.POST_NOTIFICATIONS', 'android.permission.CAMERA',
  'android.permission.SCHEDULE_EXACT_ALARM', 'android.permission.RECEIVE_BOOT_COMPLETED',
  'android.permission.USE_BIOMETRIC', 'android.permission.USE_FINGERPRINT',
  'android.permission.HIDE_OVERLAY_WINDOWS', 'android.permission.WAKE_LOCK',
  'android.permission.FOREGROUND_SERVICE',
  'dev.quietlight.glowlog.preview.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION',
]);
const found = [...permissions.matchAll(/uses-permission[^:]*: name='([^']+)'/g)].map(m=>m[1]).sort();
for (const permission of ['INTERNET', 'REQUEST_INSTALL_PACKAGES'])
  assert(found.includes('android.permission.'+permission), 'Missing updater permission '+permission);
assert(found.includes('android.permission.CAMERA'), 'Missing permission inventory');
for(const name of found) assert(allowed.has(name), 'Unreviewed permission '+name);
const manifest = run('aapt', ['dump','xmltree',apk,'AndroidManifest.xml']);
assert(/android:usesCleartextTraffic[^\n]*0x0\b/.test(manifest), 'HTTPS only');
assert(!/android:debuggable.*0xffffffff/.test(manifest));
assert(/android:allowBackup[^\n]*0x0\b/.test(manifest), 'Backup policy');
assert(!/firebase|com.google.android.gms.analytics|com.android.billingclient/i.test(manifest));
const end = bytes.lastIndexOf(Buffer.from('504b0506','hex'));
assert(end >= 0);
const count = bytes.readUInt16LE(end+10);
let cursor = bytes.readUInt32LE(end+16);
const native = [];
const abis = new Set();
const licenses = [];
for(let i = 0;i<count;i++) {
  assert.equal(bytes.readUInt32LE(cursor),0x02014b50);
  const method=bytes.readUInt16LE(cursor+10);
  const n=bytes.readUInt16LE(cursor+28);
  const len=bytes.readUInt32LE(cursor+20);
  const name=bytes.toString('utf8',cursor+46,cursor+46+n);
  const h=bytes.readUInt32LE(cursor+42);
  const offset=h+30+bytes.readUInt16LE(h+26)+bytes.readUInt16LE(h+28);
  cursor+=46+n+bytes.readUInt16LE(cursor+30)+bytes.readUInt16LE(cursor+32);
  assert(!/\.(p12|keystore|jks|pem)$|sampleLog|\.dart$|\.env$/i.test(name), 'Unexpected asset '+name);
  if(/NOTICES|LICENSE|NOTICE\./i.test(name)) licenses.push(name);
  if(!name.endsWith('.so')) continue;
  const abi=name.split('/')[1];
  abis.add(abi);
  const chunk=bytes.subarray(offset,offset+len);
  assert([0,8].includes(method));
  const elf = method===0 ? chunk : inflateRawSync(chunk);
  assert.equal(elf.readUInt32LE(0),0x464c457f);
  const wide = elf[4]===2;
  const u = pos => wide ? Number(elf.readBigUInt64LE(pos)) : elf.readUInt32LE(pos);
  const ph=u(wide?32:28);
  const size=elf.readUInt16LE(wide?54:42);
  const total=elf.readUInt16LE(wide?56:44);
  const align=[];
  for(let j=0;j<total;j++) {
    const base=ph+j*size;
    if(elf.readUInt32LE(base)!==1) continue;
    const alignment = u(base+(wide?48:28));
    const pos=u(base+(wide?8:4));
    const addr=u(base+(wide?16:8));
    assert(alignment>=16384 && ((addr-pos)%16384===0),'AC-L2 ELF alignment '+name);
    align.push(alignment);
  }
  assert(align.length);
  if(!method) assert(offset%16384===0,'AC-L2 ZIP alignment '+name);
  native.push({name,loadAlignment:Math.min(...align),storage:method?'compressed':'aligned'});
}
assert.deepEqual([...abis].sort(), ['arm64-v8a', 'x86_64'], 'Unexpected internal ABI inventory');
for(const abi of abis) for(const lib of ['libapp.so','libflutter.so','libsqlcipher.so'])
  assert(native.filter(e=>e.name==='lib/'+abi+'/'+lib).length===1,'Missing or duplicate '+abi+'/'+lib);
assert(licenses.some(s=>s.includes('NOTICES')));
run('zipalign',['-c','-P','16','4',apk]);
const info=run('aapt',['dump','badging',apk]).split(/\r?\n/).filter(l=>/^(package|sdkVersion|targetSdkVersion|native-code):/.test(l));
console.log(JSON.stringify({info,bytes:bytes.length,sha256:createHash('sha256').update(bytes).digest('hex'),permissions:found,licenses,native,zipalign:true},null,2));
