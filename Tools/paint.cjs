// Quinchin M0. Draw the meadow from integer pixel primitives. No downloaded sprites.
const fs=require('fs'),z=require('zlib'),path=require('path');
const dir=path.join(__dirname,'../Game/art');
let seed=43177,W,H,data;
const rand=()=>((seed=Math.imul(1664525,seed)+1013904223>>>0)/4294967296);
const R=n=>Math.floor(rand()*n),pick=a=>a[R(a.length)], round=Math.round;
const begin=(w,h)=>{W=w;H=h;data=new Uint32Array(w*h)};
const colors={};
function ink(c){return colors[c]??=(parseInt(c+'ff',16)>>>0)}
function px(x,y,c){x=round(x);y=round(y);if(x>=0&&y>=0&&x<W&&y<H)data[x+y*W]=ink(c)}
function rect(x,y,w,h,c){let l=Math.max(0,round(x)),u=Math.min(W,round(x+w));if(l>=u)return;
 for(let i=Math.max(0,round(y));i<Math.min(H,round(y+h));i++)data.fill(ink(c),i*W+l,i*W+u)}
function oval(x,y,w,h,c){for(let i=-h;i<=h;i++){let a=round(w*Math.sqrt(1-i*i/(h+.2)**2));rect(x-a,y+i,a*2+1,1,c)}}
function line(x,y,a,b,c,t=1){let n=Math.max(Math.abs(x-a),Math.abs(y-b),1);for(let i=0;i<=n;i++)rect(x+(a-x)*i/n,y+(b-y)*i/n,t,t,c)}
function box(x,y,w,h,c,b,r=1){rect(x,y,w,h,b);rect(x+r,y+r,w-2*r,h-2*r,c)}
function save(name){
 const chunk=(tag,p)=>{const v=Buffer.alloc(p.length+12);v.writeUInt32BE(p.length);v.write(tag,4);p.copy(v,8);let a=~0;for(const b of v.subarray(4,-4)){a^=b;for(let j=0;j<8;j++)a=a&1?(a>>>1)^0xedb88320:a>>>1}v.writeUInt32BE((~a)>>>0,v.length-4);return v};
 let hdr=Buffer.alloc(13);hdr.writeUInt32BE(W);hdr.writeUInt32BE(H,4);hdr[8]=8;hdr[9]=6;
 let bytes=Buffer.alloc((W*4+1)*H);data.forEach((c,i)=>bytes.writeUInt32BE(c,i*4+Math.floor(i/W)+1));
 fs.writeFileSync(path.join(dir,name+'.png'),Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',hdr),chunk('IDAT',z.deflateSync(bytes)),chunk('IEND',Buffer.alloc(0))]))
}
const bark='533537',grain='965036',gold='e99d50',pale='ffda88',edge='34343c';
function wood(x,y,w,h){
 box(x,y,w,h,grain,bark);rect(x+1,y+1,w-2,1,gold);rect(x+1,y+2,w-2,Math.max(1,h-4),'be713d');
 if(w>6)rect(x+2+R(w/4),y+2+R(Math.max(1,h-4)),R(w/2)+1,1,grain)
}
function flowers(x,y,n=5){for(let i=0;i<n;i++){
 let a=x+R(17)-8,b=y+R(8)-4;
 line(a,b,a+(R(3)-1),b+4,'518446');rect(a-2,b+2,2,1,'c2d956')
 let c=pick(['fff1ad','ffbd4a','ffe8bc','ff99a5','fff4da']);rect(a-1,b,3,1,c);rect(a,b-1,1,3,c);px(a,b,'e7833c')
}}
const treepal=[
 ['264347','27584c','347454','4c9651','73b355','acd853','d9e976'],
 ['254449','265249','306b54','3d8756','59a75a','8ac851','c7dc66'],
 ['714356','914861','bc5a70','e77885','ff9d9d','ffc5aa','fff0bf'],
 ['274444','276049','387849','67994a','93b74c','cbd955','f3e580']];
function cluster(x,y,r,L,pal){
 oval(x,y,r,Math.floor(r*.72),pal[L]);for(let j=0;j<r*2;j++){
 let t=rand()*Math.PI*2,b=rand()*.95;let xx=x+round(Math.cos(t)*r*b),yy=y+round(Math.sin(t)*r*.74*b)
 oval(xx,yy,1+R(4),1+R(2),pal[yy<y+1?L+1:L])}
 for(let j=0;j<r*2;j++){let a=x+R(r*1.5)-r*.75,b=y-R(r*.6);let c=pal[L+1+R(2)]
 rect(a,b,2+R(3),1,c);rect(a+1,b-1,2,1,c)}
}
function bush(x,y,n=14,p=treepal[0]){oval(x,y,n+3,6,'608449');cluster(x,y-4,n,1,p);cluster(x-2,y-6,n-3,3,p)}
for(let t=0;t<4;t++){
 begin(96,112);let p=treepal[t]
 for(let s of [-1,1]){line(44,95,43+s*15,99,bark,4);line(44,86,42+s*24,55,bark,6);line(46,83,44+s*24,54,grain,3)}
 for(let j=0;j<48;j++){let v=round((j/48)**5*6);let x=41+round(Math.sin(j/9)*2)-v
 rect(x,54+j,14+2*v,1,bark);rect(x+2,54+j,9+v,1,grain);rect(x+3,54+j,2,1,'cf8242');px(x+7,54+j,bark)}
 for(let [x,y,r] of [[31,55,22],[65,53,23],[47,61,24],[50,31,27],[24,42,21],[72,40,18]]){
 cluster(x,y,r,0,p)}
 for(let [x,y,r,l] of [[26,52,15,2],[52,55,18,2],[69,48,14,2],[22,40,15,3],[43,37,19,3],[67,33,16,3],[43,22,17,4],[32,31,10,4],[57,43,9,4]])cluster(x,y,r,l,p)
 if(t===3)for(let i=0;i<14;i++){let x=21+R(53),y=32+R(30);oval(x,y,2,3,'b44732');oval(x,y-1,2,2,'f16d3d');px(x-1,y-2,'fff4ad')}
 save('tree'+t)
}
function rock(x,y,r){oval(x,y,r+2,r/2|0,'63814b');oval(x,y-r/2,r,r*.7|0,'49535b');oval(x-1,y-r/2-1,r-2,r*.65|0,'77827c');oval(x-2,y-r/2-3,r-3,r*.35|0,'abb4a4');rect(x-r+4,y-r+1,4,1,'e6d9aa')}
function pathX(y){return 544+round(66*Math.max(0,Math.min(1,(390-y)/148)))+round(5*Math.cos(y/17))}
function pathY(x){return 308+round(16*Math.cos(x/64))+round(7*Math.cos(x/27))}
function river(x){return 400+round(15*Math.sin((x-70)/72))+round(6*Math.cos(x/28))}
begin(960,576)
for(let y=0;y<H;y++)for(let x=0;x<W;x++){
 let v=Math.sin(x*.06+y*.04)+Math.cos(y*.13-x*.05)+Math.sin(x*.021)+Math.cos(y*.022)
 let c=v>2?'a8c958':v< -1.6?'87b853':'96c252'
 if(y<103||x<55||x>907||y>530)c='649c50'
 let d=Math.min(y>229?Math.abs(x-pathX(y))-24:200,Math.abs(y-pathY(x))-20)
 if(d<rand()*5)c=d>0?'cebd69':d> -4?'e7bd72':'efcc88'
 px(x,y,c)
}
for(let i=0;i<22500;i++){
 let x=R(W),y=R(H),road=(y>228&&Math.abs(x-pathX(y))<24)||Math.abs(y-pathY(x))<20;
 if(road){rect(x,y,1+R(4),1,pick(['e5b773','fbe29e','e6c17b']));continue}
 let c=pick(['7eb14e','accf59','c0d95e','87bd4b']);rect(x,y,2+R(4),1,c)
 if(i%5===0){line(x,y,x-1,y-2,'75a848');line(x+1,y,x+2,y-3,'6ba24a');px(x+3,y-3,'b7d854')}
}
for(let i=0;i<340;i++){let x=R(W),y=R(H);if(Math.abs(y-pathY(x))>28&&Math.abs(x-pathX(y))>34)flowers(x,y)}
for(let x=0;x<W;x++){
 let y=river(x), offset=R(3)
 rect(x,y-5,1,81,'7ea04d');rect(x,y-3+offset,1,76,'cb9149');rect(x,y+5,1,66,'8adacc');rect(x,y+10,1,55,'4bbfb9');rect(x,y+17+offset,1,42,'36aaa9');rect(x,y+28+offset,1,23,'319ba6')
 if(x%7===0)rect(x,y,1,5,'956042')
}
for(let i=0;i<950;i++){let x=R(W),h=R(66);rect(x,river(x)+5+h,2+R(8),1,pick(['80d9c8','42b3b0','67cbc0']))}
for(let i=0;i<38;i++){let x=R(W),y=river(x)+pick([14,58]);oval(x,y,5,2,'327f72');oval(x,y-1,5,2,'80b758');rect(x,y-1,3,1,'438959');if(i%4===0)flowers(x,y-3,2)}
const solids=[],trees=[]
function solid(x,y,w,h){solids.push([x,y,w,h])}
function tree(x,y,t=R(2)){trees.push([x,y,t]);solid(x-9,y-11,18,15);oval(x+4,y-2,33,10,'6c9847');oval(x+1,y-3,21,8,'557e43')}
for(let i=0;i<3;i++)for(let x=4;x<W;x+=44+R(19))tree(x,48+i*36+R(24),R(2))
for(let x of [19,55,910,947])for(let y=145;y<600;y+=48)tree(x+R(14),y+R(21))
for(let x=0;x<960;x+=46)tree(x,555+R(45))
for(let [x,y,t] of [[153,221,3],[211,220,0],[296,207,2],[383,214,1],[475,227,3],[733,203,0],[805,236,2],[866,235,3],[176,381,0],[317,383,3],[685,361,2],[791,379,0],[849,375,1],[361,530,0],[607,531,1],[729,524,3]])tree(x,y,t)
for(let i=0;i<40;i++){let x=R(720)+90,y=R(65)+132;bush(x,y)}
for(let x of [136,223,348,404,575,623,739,838]){let y=river(x)-13;rock(x,y,9);rock(x-10,y+3,5);solid(x-13,y-8,23,11);bush(x+14,y,9)}
function fence(x,y,n){
 for(let i=0;i<n;i++){wood(x+i*21,y-11,22,4);wood(x+i*21,y-5,22,4)}
 for(let i=0;i<=n;i++){let a=x+i*21;wood(a-3,y-15,7,17);rect(a-2,y-15,5,3,pale);px(a,y-9,bark)}
 solid(x-3,y-7,n*21+7,10)
}
fence(91,268,6);fence(260,269,4);fence(382,269,6);fence(713,267,7);
fence(162,355,5);fence(572,365,5);fence(729,353,5)
for(let i=0;i<8;i++){let x=280+i*30; flowers(x,272,7)}
// field rows
for(let j=0;j<3;j++)for(let i=0;i<7;i++){
 let x=330+17*i,y=331+16*j;box(x,y,16,15,'ab6642','cf9550');rect(x+1,y+2,14,2,'874435');rect(x+2,y+9,10,1,'d78950')
 if(i+j>3){oval(x+7,y+6,6,3,'774431');oval(x+6,y+4,5,3,'3c7840');oval(x+10,y+2,4,4,'5e9c3e');oval(x+7,y+1,3,3,'b7d04e');if(j===2)oval(x+6,y+6,4,3,'fa913e')}
}
for(let x of [514,574]){rect(x-3,381,5,100,bark)}
for(let i=0;i<14;i++){let y=381+7*i;wood(515+R(2),y,60,8);px(521,y+3,bark);px(569,y+3,bark)}
for(let x of [516,573]){for(let y=373;y<460;y+=21){wood(x-2,y,4,23);wood(x-4,y-2,8,15);box(x-4,y-4,8,5,pale,bark)}solid(x-4,385,7,88)}
function roof(x,y,w,h){
 for(let i=0;i<h;i++){
 let a=Math.floor(i*.46),d=i%9;
 rect(x-a-3,y+i,w+a*2+6,1,bark);rect(x-a,y+i,w+a*2,1,['f79b52','e67841','db5734','d75834','ce4c32','c14432','b63d30','912d2e','792c30'][d])
 for(let j=x-a+((i/9|0)%2)*6;j<x+w+a-3;j+=13){px(j,y+i,'a5362d');px(j+1,y+i,d===1?'ffd471':'ef7640')}
 }
 wood(x-Math.floor(h*.46)-4,y+h,w+Math.floor(h*.46)*2+8,7)
 wood(x-4,y-3,w+8,5)
}
function windowPane(x,y,w,h){
 box(x-4,y-4,w+8,h+8,grain,bark,2);box(x-2,y-2,w+4,h+4,'ffaf4e',bark,2);rect(x,y,w,5,'d96a33')
 rect(x,y+h-7,w,7,'ffdb6a');rect(x+3,y+2,2,h-3,'fff3ae');rect(x+w/2-1,y,2,h,bark);rect(x,y+h/2,w,2,bark)
 wood(x-6,y+h+2,w+12,5);rect(x-5,y+h+7,w+10,2,bark)
}
function cottage(){
 oval(625,241,121,20,'789744');oval(625,241,94,14,'557944')
 box(530,154,181,94,'ffd18a',bark,3);rect(533,182,175,15,'dc9358')
 for(let i=0;i<5;i++)rect(533,195+8*i,175,1,'eaa36a')
 for(let j=0;j<3;j++)for(let i=0;i<16;i++){let x=533+i*11,y=227+j*6;box(x,y,12,7,pick(['9a8171','b99576','957866']),'664950');rect(x+1,y+1,10,1,'d8b383')}
 for(let x of [531,579,643,702])wood(x,186,8,52)
 for(let x of [552,669])windowPane(x,199,20,21)
 box(656,101,22,57,'ae563b',bark,2)
 for(let j=0;j<7;j++)for(let i=0;i<2;i++)box(658+i*9,104+j*6,10,7,pick(['bf6547','d58253']),'85403a')
 box(652,99,30,8,'bd8b69',bark,2);rect(654,100,26,2,'ffe097')
 roof(543,123,151,60)
 // Projecting gable
 box(576,184,70,62,'efb574',bark,3)
 for(let j=0;j<44;j++){let r=round(.86*j);rect(611-r,142+j,2*r+1,1,'e6ac69')}
 wood(608,144,7,46)
 for(let s of [-1,1]){
  line(608,135,608+48*s,184,bark,7)
  line(609,134,609+48*s,183,'b9452c',5)
  line(610,134,610+48*s,183,'ffad4e',2)
  line(609,145,609+38*s,184,'833b30',3)
 }
 windowPane(604,163,14,13);wood(575,187,72,7)
 for(let x of [578,635])wood(x,192,8,52)
 box(591,195,39,52,'603536',bark,3);oval(610,207,17,15,bark)
 for(let x=594;x<627;x+=6)wood(x,201,6,43)
 windowPane(603,202,14,10);box(618,226,5,5,'ffdd61',bark)
 for(let i=0;i<3;i++)wood(586-i*4,242+i*5,49+i*8,6)
 for(let x of [581,639]){box(x-4,203,9,14,'ffae38',bark,2);rect(x-1,205,3,9,'fffc96');rect(x-5,201,11,3,bark)}
 for(let x of [533,555,665,692]){bush(x,248,14);flowers(x,240,9)}
 for(let i=0;i<18;i++){let x=690+R(19);cluster(x,181+R(35),6,2,treepal[0]);if(i%3===0)flowers(x,188+R(26),3)}
 solid(529,166,180,79)
}
cottage()
function well(x,y){
 oval(x,y,32,9,'69914b')
 for(let j=0;j<3;j++){oval(x,y-4-5*j,23,8,'48505a');oval(x,y-6-5*j,22,8,'ada792');for(let i=0;i<5;i++)rect(x-18+9*i,y-5*j,1,4,'696471')}
 oval(x,y-18,17,6,'3d4651');oval(x,y-16,15,4,'57acaa')
 for(let s of [-1,1])wood(x+s*19-2,y-44,5,34)
 wood(x-24,y-34,49,4);line(x,y-33,x,y-17,bark)
 roof(x-17,y-59,34,16);solid(x-22,y-18,44,24)
}
well(427,230)
function sign(x,y){wood(x-2,y-22,6,24);wood(x-16,y-27,33,15);rect(x-9,y-21,17,2,pale);line(x+4,y-24,x+8,y-20,pale,2);line(x+4,y-17,x+8,y-21,pale,2);solid(x-10,y-9,20,12)}
sign(503,349)
for(let x of [106,276,724,819]){let y=pathY(x)-25;wood(x-2,y-36,5,38);wood(x-4,y-40,23,5);box(x+8,y-35,10,15,'ffba3c',bark,2);rect(x+11,y-32,4,9,'fffab1');solid(x-3,y-5,8,9);flowers(x,y)}
for(let [x,y] of [[149,265],[249,361],[386,235],[536,269],[702,270],[781,260],[597,367],[732,352],[164,360]]){
 bush(x,y,12);flowers(x,y-7,7);flowers(x+13,y,4);flowers(x-14,y,4)
}
for(let j=0;j<18;j++)for(let x of [460,578]){let a=x+R(30),b=river(a)-R(13)-3;line(a,b,a+R(7)-3,b-8,'487846');px(a,b-7,'c6df6d')}
save('farm')
fs.writeFileSync(path.join(dir,'farm.json'),JSON.stringify({solids,trees,river:Array.from({length:960},(_,n)=>river(n))}))
begin(31,29)
for(let i=0;i<3;i++)wood(5+i*2,11+5*i,20-4*i,6)
oval(15,10,12,7,bark);oval(15,9,10,6,'ffb548');oval(15,8,8,5,'fff2a4');oval(10,5,5,4,'62944c');oval(18,5,6,3,'95ba40');save('emblem')
