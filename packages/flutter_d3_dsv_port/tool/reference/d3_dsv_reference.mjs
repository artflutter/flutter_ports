// Original code, not ported from d3-dsv: pinned Node.js reference vectors.
import {execFileSync} from 'node:child_process';
import {writeFileSync} from 'node:fs';
import {dsvFormat, autoType} from '../../../../third_party/d3-dsv/src/index.js';
if(process.version !== 'v24.22.1' || process.platform !== 'darwin' || process.arch !== 'arm64') throw new Error('Use Node v24.22.1 darwin-arm64');
const dart = v => typeof v === 'string' ? JSON.stringify(v).replaceAll('$','\\$') : Array.isArray(v) ? `[${v.map(dart).join(',')}]` : v === null ? 'null' : typeof v === 'object' ? `{${Object.entries(v).map(([k,x])=>`${dart(k)}:${dart(x)}`).join(',')}}` : String(v);
let out = `// Original code, not ported from d3-dsv: generated Node.js reference vectors.\n// Node v24.22.1 darwin-arm64; d3-dsv 3.0.1.\nconst referenceEngine = 'v24.22.1 darwin-arm64';\nconst parseVectors = <(String, String, List<List<String>>)>[\n`;
for(const delimiter of [',','\t',';','|']) {
 const codec=dsvFormat(delimiter);
 const cells=['','a',' ','"','""','a"b','a\nb','a\rb','a\r\nb','😀','\uFEFFa','é',delimiter,'__proto__'];
 const inputs=['','\n','\r','\r\n','\n\n','"','""','"""','""""','"a"x','"a\n','a'+delimiter,delimiter];
 for(let i=0;i<cells.length;i++) for(let j=0;j<cells.length;j++) inputs.push(codec.formatRows([[cells[i],cells[j]],['',cells[(i+j)%cells.length]]]));
 for(const text of inputs) out+=`(${dart(delimiter)},${dart(text)},${dart(codec.parseRows(text))}),\n`;
}
out+='];\nconst autoVectors = <(String, String, String)>[\n';
for(const input of ['', ' ', 'true', 'false', ' true ', 'TRUE','NaN','-NaN','nan','Infinity','-Infinity','+Infinity','0','-0','-0.0','4.2','04.2','1e4','1e309','0xFF','0o17','0b101','+0x1','0x-1','  text  ','2018-01','2018-01-01','2018T00:00Z','2018T00:00+08:00','+010001-01-01T00:00:00Z','-010001-01-01T00:00:00Z','2018-13-01','2018-02-31','2018-01-01T24:00Z','2018-01-01T24:01Z','2018-01-01T00:00:60Z','2018-01-01T00:00:00.123Z','2018-01-01T00:00:00.1Z']) {
 const value=autoType({value:input}).value;
 const kind=value===null?'null':value instanceof Date?'date':typeof value;
 const text=value instanceof Date?(Number.isNaN(+value)?'Invalid Date':dsvFormat(',').formatValue(value)):String(value);
 out+=`(${dart(input)},${dart(kind)},${dart(text)}),\n`;
}
out+='];\n';
writeFileSync(new URL('../../test/port/d3_dsv_reference.dart',import.meta.url),out);

execFileSync('dart', ['fix', '--apply', '--code=prefer_single_quotes,avoid_escaping_inner_quotes', new URL('../../test/port/d3_dsv_reference.dart',import.meta.url).pathname]);
execFileSync('dart', ['format', new URL('../../test/port/d3_dsv_reference.dart',import.meta.url).pathname]);
