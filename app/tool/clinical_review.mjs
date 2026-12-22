// Generate a review packet from bundled strings and the current trigger rules.
// This is a change detector, not a substitute for the D8 professional review.
import {createHash} from 'node:crypto';
import {readFileSync, writeFileSync, mkdirSync, existsSync, readdirSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {join} from 'node:path';

const repo = fileURLToPath(new URL('../../', import.meta.url));
const read = name => readFileSync(join(repo, name), 'utf8')
  .replace(/^\uFEFF/, '').replaceAll('\r\n','\n');
const sha = s => createHash('sha256').update(s).digest('hex');
const locale = 'en';
const marker = 'NEEDS_CLINICAL_REVIEW';
const clinical = /irritat|patch test|emergency|pregnan|breastfeed|retinoid|strong steps|gentle routine|clinician|dialer|pharmacist|safety|dermatologist|your doctor/i;
const families = /^(saf_|safety|template_|today_pause|today_gentle|today_none_steps|rep_|prod_|ses_skip_irritated|rate_irritated)/;
const banned = /\b(flawless|perfect skin|glass skin|glow-up|fairer|whiter|brighter skin|lighten|detox|cure|heal|fix your skin|prove|proven|diagnose|ugly|worse skin|bad skin day)\b/i;
const entries = [];
const errors = [];
const sources = [];
for (const dir of ['app/lib','glowlog_components/lib']) {
  for (const f of readdirSync(join(repo,dir)).sort()) {
    if (!f.endsWith('.dart') || f.startsWith('gallery') || f==='expanded_english.dart') continue;
    const path = dir+'/'+f;
    sources.push([path,read(path)]);
  }
}
const rules = [
  'app/lib/model.dart','app/lib/today.dart','app/lib/common.dart',
  'app/lib/progress.dart','app/lib/insights.dart','app/lib/habits.dart',
  'app/lib/habits_editor.dart','app/lib/habits_session.dart','app/lib/reminders.dart',
  'glowlog_components/lib/feedback.dart',
];
const ruleHashes = Object.fromEntries(rules.map(file => [file,sha(read(file))]));
const rulesHash = sha(JSON.stringify(ruleHashes));
function context(key) {
  if (/^template_|^hb_|^onb_|^pref_pregnant|safetyDoctor/.test(key)) return 'Onboarding and routine editing. User chooses a template, active tag or profile option.';
  if (/^rep_/.test(key)) return 'Weekly report. Compare adjacent seven-day windows. Apply five-sample coverage and the inclusive 0.5 rating threshold.';
  if (/^(prod_|saf_patch|notice_patch|reminder_product)/.test(key)) return 'Product journal. Only a committed start opens the optional patch reminder. Delivery requires a separate request.';
  if (/^(today_|rate_|ses_)/.test(key)) return 'Check-in or session. A current irritation entry opens options. Only saved adjacent flags trigger a suggestion.';
  if (/pause|gentle|saf_end|saf_last|safetyEnd|safetyExtend/.test(key)) return 'Pause options. Explicit confirmation only. Seven local days by default. Excuse open tagged steps only.';
  if (/Disclaimer/.test(key)) return 'Welcome, Safety Net, weekly report and About. Display the complete disclaimer.';
  return 'Safety Net and settings. Emergency flags outrank urgent flags. The dialer opens empty only on request.';
}
function add(id, key, text, files) {
  entries.push({id, text, sourceSha256:sha(text), placements:files, context:context(key)});
}
for (const [scope, path] of [
  ['app','app/lib/l10n/app_en.arb'],
  ['components','glowlog_components/lib/l10n/components_en.arb'],
]) {
  const arb = JSON.parse(read(path));
  if (arb['@@locale'] !== locale) errors.push('Unexpected review locale in '+path);
  for (const key of Object.keys(arb).filter(k => !k.startsWith('@')).sort()) {
    const text = arb[key];
    const id = scope+'.'+key;
    if (typeof text !== 'string' || !text.trim()) { errors.push('Empty message '+id); continue; }
    if (banned.test(text.normalize('NFKC').replace(/\s+/gu,' '))) errors.push('Check wording for '+id);
    const marked = arb['@'+key]?.description?.includes(marker);
    // The internal-only build notice describes pending reviews. Include it
    // as context without treating that release-status disclosure as advice.
    if (!marked && (families.test(key) || clinical.test(text)) && id !== 'app.journal_test') {
      errors.push('Missing '+marker+' on '+id);
    }
    if (!marked && !families.test(key) && !clinical.test(text)) continue;
    const ref = new RegExp('\\.'+key+'\\b');
    add(id,key,text,sources.filter(([,source])=>ref.test(source)).map(([file])=>file));
  }
}
const notices = 'app/android/app/src/main/res/values/reminders.xml';
for (const [,key,text] of read(notices).matchAll(/<string name="(notice_patch|reminder_product)">([^<]+)<\/string>/g)) {
  add('android.'+key,key,text,[notices]);
}
for (const required of ['app.saf_emergency','app.saf_urgent','components.safetyDisclaimer',
  'components.safetyDialer','app.saf_patch_title','android.notice_patch']) {
  if (!entries.some(e => e.id===required)) errors.push('Missing required entry '+required);
}
const packet = {locale, ruleVersion:1, rulesHash, ruleHashes, entries};
const packetHash = sha(JSON.stringify(packet));
const output = join(repo,'docs/release');
const reviewPath = join(output,'D8_APPROVAL.json');
// Restricted reviewer details should stay in a private system. Only a record
// reference, professional role, market, locale and verdict belong here.
const record = existsSync(reviewPath) ? JSON.parse(read('docs/release/D8_APPROVAL.json')) : null;
const approved = record?.decision==='approved' && record.packetSha256===packetHash &&
  record.locale===locale && ['dermatologist','pharmacist'].includes(record.role) &&
  /^\d{4}-\d{2}-\d{2}$/.test(record.date) && typeof record.market==='string' &&
  record.market.trim()!=='' && typeof record.reviewReference==='string' && record.reviewReference.trim()!=='';
const status = approved && errors.length===0 ? 'approved-record-present' : 'pending';
if (process.argv.includes('--write')) {
  mkdirSync(output,{recursive:true});
  writeFileSync(join(output,'CLINICAL_REVIEW.json'), JSON.stringify({
    status, packetSha256:packetHash, ...packet,
  },null,2)+'\n');
}
console.log('Clinical inventory', locale, entries.length, 'messages.', status, packetHash);
if (errors.length) { console.error(errors.join('\n')); process.exitCode=1; }
if (process.argv.includes('--distribution') && status !== 'approved-record-present') {
  console.error('Distribution blocked. The market-specific D8 review for this packet is missing or stale.');
  process.exitCode=1;
}
