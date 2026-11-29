// Original code, not ported from d3-dsv: upstream benchmark workloads.
import {csvParseRows, csvParse, csvFormatRows, csvFormat, autoType} from '../../../../third_party/d3-dsv/src/index.js';
const rows = Array.from({length: 1000}, (_, i) => [`${i}`, `name${i}`, '2026-01-01', 'true']);
const plain = rows.map(r => r.join(',')).join('\n');
const quoted = rows.map(r => `"${r[0]}","say ""hello""", "${r[2]}"`).join('\n');
const records = rows.map(r => ({id:r[0], name:r[1], date:r[2], active:r[3]}));
const cases = {
  'parseRows.plain1000': () => csvParseRows(plain).length,
  'parseRows.quoted1000': () => csvParseRows(quoted).length,
  'parse.records1000': () => csvParse('id,name,date,active\n'+plain).length,
  'formatRows.1000': () => csvFormatRows(rows).length,
  'format.records1000': () => csvFormat(records).length,
  'autoType.1000': () => {let n=0; for(const r of records) n+=Object.keys(autoType({...r})).length; return n;}
};
let sink=0;
for(const [name, fn] of Object.entries(cases)) {
  const start=performance.now(); let count=0;
  while(performance.now()-start<200) {sink+=fn(); count++;}
  const ops=Math.max(1,Math.floor(count/4)), samples=[];
  for(let b=0;b<7;b++){const t=performance.now();for(let i=0;i<ops;i++)sink+=fn();samples.push((performance.now()-t)*1e6/ops);}
  samples.sort((a,b)=>a-b);
  console.log('BENCH '+JSON.stringify({target:'node',case:name,ns:samples[3],ops}));
}
if(sink===-1) console.log(sink);
