// English ARB is assembled from feature-owned fragments before gen-l10n.
import {isDeepStrictEqual} from 'node:util';
import {readdirSync,readFileSync,writeFileSync,mkdirSync} from 'node:fs';
const messages = {'@@locale': 'en'};
for(const file of readdirSync('copy').filter(f=>f.endsWith('.json')).sort()){
  for(const [key,value] of Object.entries(JSON.parse(readFileSync('copy/'+file,'utf8').replace(/^\uFEFF/,'')))){
    if(key in messages)throw new Error('Duplicate message '+key);
    messages[key]=value;
  }
}
for(const [key,text] of Object.entries(messages)){
  if(key.startsWith('@'))continue;
  if(typeof text !== 'string' || !text.length)throw new Error('Empty '+key);
  if(/irritat|patch test|emergency|pregnan|breastfeed|retinoid|strong steps|gentle routine|clinician|dialer|pharmacist/i.test(text)||/^(saf_|safety_|template_|rep_)/.test(key)){
    const meta=messages['@'+key]??={};
    if(!meta.description?.includes('NEEDS_CLINICAL_REVIEW')) meta.description='NEEDS_CLINICAL_REVIEW '+(meta.description??key);
  }
}
const output = 'lib/l10n/app_en.arb';
if (process.argv.includes('--check')) {
  const bundled = JSON.parse(readFileSync(output,'utf8'));
  if (!isDeepStrictEqual(bundled, messages)) {
    const changed = [...new Set([...Object.keys(bundled), ...Object.keys(messages)])]
      .filter(key => !isDeepStrictEqual(bundled[key], messages[key]));
    console.error('Catalog and source fragments differ for', changed.join(', '));
    process.exitCode = 1;
  } else {
    console.log('English catalog matches the feature fragments.');
  }
} else {
  mkdirSync('lib/l10n',{recursive:true});
  writeFileSync(output,JSON.stringify(messages,null,2)+'\n');
}
