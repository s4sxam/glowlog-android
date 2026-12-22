// Recreate the review inventory from the checked-in English messages and art.
// Run from app/ after node tool/merge.mjs. No user data is read.
import {createHash} from 'node:crypto';
import {readFileSync, readdirSync, mkdirSync, writeFileSync} from 'node:fs';
import {join, relative, sep} from 'node:path';

const output = '../docs/evidence';
mkdirSync(output, {recursive:true});
const hash = input => createHash('sha256').update(input).digest('hex');
const csv = row => row.map(x => '"' + String(x).replaceAll('"','""') + '"').join(',');
const messages = [
  ['package','locale','key','content_sha256','review_marker','review_status','placement_files']
];
for (const [scope,arb,dir] of [
  ['app','lib/l10n/app_en.arb','lib'],
  ['glowlog_components','../glowlog_components/lib/l10n/components_en.arb','../glowlog_components/lib']
]) {
  const entries = JSON.parse(readFileSync(arb, 'utf8').replace(/^\uFEFF/,''));
  const sourceFiles = readdirSync(dir).filter(f => f.endsWith('.dart') && f !== 'expanded_english.dart')
    .map(f => [f,readFileSync(join(dir,f),'utf8')]);
  for (const key of Object.keys(entries).filter(k=>!k.startsWith('@')).sort()) {
    const copy = entries[key];
    if(typeof copy !== 'string' || !copy.trim()) throw Error('Missing English text for '+key);
    const flag = entries['@'+key]?.description?.includes('NEEDS_CLINICAL_REVIEW');
    const files = sourceFiles.filter(([,source])=>source.includes('.'+key)).map(([f])=>f);
    messages.push([scope,'en',key,hash(copy),flag?'NEEDS_CLINICAL_REVIEW':'','pending',files.join(' | ')]);
  }
}
writeFileSync(output+'/english-keys.csv',messages.map(csv).join('\n')+'\n');
const files = ['lib/art.dart','lib/l10n/app_en.arb','../glowlog_components/lib/l10n/components_en.arb'];
for(const file of readdirSync('../glowlog_components/lib').filter(f=>f.endsWith('.dart'))){
  const path = join('../glowlog_components/lib',file);
  if(readFileSync(path,'utf8').includes('CustomPainter')) files.push(path);
}
for (const variant of ['main','debug']) {
  const dir = 'android/app/src/'+variant+'/res';
  for(const file of readdirSync(dir,{recursive:true}).filter(f=>/\.(xml|png)$/.test(f))) files.push(join(dir,file));
}
const rows = files.map(file=>hash(readFileSync(file))+'  '+relative('..',file).split(sep).join('/'));
writeFileSync(output+'/asset-sources.sha256',rows.sort().join('\n')+'\n');
console.log('English keys', messages.length-1, 'review markers',messages.filter(row=>row[4]==='NEEDS_CLINICAL_REVIEW').length,'source hashes',rows.length);
