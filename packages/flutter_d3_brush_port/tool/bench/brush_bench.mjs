// Original code, not ported from d3-brush: equivalent upstream math kernels.
// This measures extracted brush.js resize math, not SVG/DOM layout overhead.
const points = new Float64Array(4800);
for(let i=0;i<points.length;i++) points[i]=(i*37%101);
// Seeded Park-Miller points in [0, 100), the same doubles as suite.dart.
const randomPoints = new Float64Array(4800);
for(let i=0,seed=42;i<randomPoints.length;i++){seed=seed*16807%2147483647;randomPoints[i]=seed/2147483647*100;}
let selection=[[20,20],[80,80]];
const mask=new Uint8Array(2400);
let sink=0;
const cases={
  'resize.pointer':[1024,()=>{let sum=0;for(let i=0;i<1024;i++){const x=30+i%100;selection=[[20,20],[Math.max(0,Math.min(100,x)),Math.max(0,Math.min(100,x))]];sum+=selection[1][0];}return sum;}],
  'hitTest':[1024,()=>{let sum=0;for(let i=0;i<1024;i++){const x=i%120;const a=selection[0][0],c=selection[1][0];sum+=x<0||x>100?0:Math.abs(x-c)<=3?11:Math.abs(x-a)<=3?8:x>=a&&x<=c?2:1;}return sum;}],
  'filter.2400':[2400,()=>{let count=0;const [[a,b],[c,d]]=selection;for(let i=0,j=0;i<points.length;i+=2,j++){const selected=points[i]>=a&&points[i]<=c&&points[i+1]>=b&&points[i+1]<=d;mask[j]=selected?1:0;if(selected)count++;}return count;}],
  'filter.2400.random':[2400,()=>{let count=0;const [[a,b],[c,d]]=selection;for(let i=0,j=0;i<randomPoints.length;i+=2,j++){const selected=randomPoints[i]>=a&&randomPoints[i]<=c&&randomPoints[i+1]>=b&&randomPoints[i+1]<=d;mask[j]=selected?1:0;if(selected)count++;}return count;}]
};
for(const [name,[ops,run]] of Object.entries(cases)) {
  const warm=performance.now();let calls=0;
  while(performance.now()-warm<150){sink+=run();calls++;}
  const batches=Math.max(1,Math.round(calls/150*16)),samples=[];
  for(let round=0;round<9;round++){const start=performance.now();for(let i=0;i<batches;i++)sink+=run();samples.push((performance.now()-start)*1e6/(batches*ops));}
  samples.sort((a,b)=>a-b);
  console.log(JSON.stringify({case:name,ns:samples[4],min:samples[0],max:samples[8],sink:Number.isFinite(sink)?1:0}));
}
