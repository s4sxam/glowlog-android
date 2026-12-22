// Run directly after Pigeon. Avoid a generated string representation that
// interpolates path or key bytes in diagnostic output.
import {readFileSync,writeFileSync} from 'node:fs';
for(const file of ['lib/data/core_api.g.dart','android/app/src/main/kotlin/dev/quietlight/glowlog/CoreApi.g.kt']) {
  const before=readFileSync(file,'utf8');
  const after=before.replace(/return (["'])CoreLease\(version[^\n]+/,file.endsWith('.kt')?'return "CoreLease(redacted)"':"return 'CoreLease(redacted)';");
  if(!after.includes('CoreLease(redacted)')) throw new Error('Review generated representation');
  if(after!==before) writeFileSync(file,after);
}
