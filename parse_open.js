// Robust re-parse of open-weight outputs: answer after the last </think>, strip fences,
// fix LaTeX backslashes and trailing commas. usage: node parse_open.js <prefix>
const fs=require('fs');
function parse(raw){
  let t=raw.includes('</think>')?raw.slice(raw.lastIndexOf('</think>')+8):raw;
  t=t.replace(/```(json)?/g,'');
  const s=t.lastIndexOf('{\n')>=0&&t.indexOf('"main_claim"')<0?-1:t.lastIndexOf('{', t.indexOf('"main_claim"'));
  if(s<0) return null;
  let body=t.slice(s), depth=0, end=-1, inStr=false;
  for(let i=0;i<body.length;i++){const c=body[i]; if(c==='"'&&body[i-1]!=='\\')inStr=!inStr; if(inStr)continue; if(c==='{')depth++; if(c==='}'&&--depth===0){end=i;break;}}
  if(end<0) return null;
  body=body.slice(0,end+1).replace(/\\(?!["\\\/bfnrtu])/g,'\\\\').replace(/,\s*([}\]])/g,'$1');
  try{return JSON.parse(body);}catch(e){return null;}
}
for(const f of fs.readdirSync('results_open').filter(f=>f.startsWith(process.argv[2])).sort()){
  const j=JSON.parse(fs.readFileSync('results_open/'+f,'utf8')); const r=parse(j.raw)||j.parsed; j.parsed=r;
  fs.writeFileSync('results_open/'+f, JSON.stringify(j,null,1));
  if(!r){console.log(`## ${j.paper}: NO ANSWER (finish=${j.finish_reason}, ${j.output_tokens} tok) tail: ${j.raw.slice(-200).replace(/\s+/g,' ')}`);continue;}
  console.log(`## ${j.paper}: ${r.verdict} (${r.confidence}) [${j.output_tokens} tok]`); if(r.fatal_flaw) console.log(`   @ ${r.fatal_flaw.location}\n   ${r.fatal_flaw.description}`);
}
