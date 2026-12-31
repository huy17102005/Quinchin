// Node 22.15+ • integer soft-toy and wood letter studies. No installed fonts.
const {writeFileSync} = require('node:fs');
const {join} = require('node:path');
const {deflateSync, crc32} = require('node:zlib');
const W=320, H=96, size=W*H;
const pixels=()=>new Uint32Array(size);
const ink=0x392238, bark=0x653340, cocoa=0x924337, light=0xfff7d5;
const schemes={
  honey:[0xfffbd8,0xffeb96,0xffc54e,0xef8539,0xc25030],
  mint:[0xf4ffda,0xb7f0be,0x63caa6,0x359891,0x245c6d],
  peach:[0xfff4cd,0xffcd93,0xff9577,0xe56361,0xa13b51],
  ivory:[0xfffee9,0xfff4c6,0xffdf99,0xeda565,0xc66844],
  green:[0xf5ffae,0xc9eb69,0x8cc34e,0x489755,0x235957]
};
const put=(m,x,y,c=1)=>{ if(x>=0&&x<W&&y>=0&&y<H)m[y*W+x]=c; };
function rect(m,x,y,w,h,c=1){
  for(let v=y;v<y+h;v++)for(let u=x;u<x+w;u++)put(m,u,v,c);
}
function oval(m,x,y,a,b,c=1){
  for(let v=-b;v<=b;v++)for(let u=-a;u<=a;u++)
    if((u/(a+.28))**2+(v/(b+.28))**2<=1)put(m,x+u,y+v,c);
}
// Closed paths in glyph-local coordinates. Four numbers denote a quadratic segment.
function path(m,x,y,points,c=1,flip=1){
  let p=[];
  for(let a of points){
    if(a.length===2)p.push(a);
    else {
      let [u,v]=p.at(-1),[i,j,k,l]=a;
      for(let s=1;s<=24;s++){
        let t=s/24,r=1-t;
        p.push([u*r*r+2*i*t*r+k*t*t,v*r*r+2*j*t*r+l*t*t]);
      }
    }
  }
  for(let row=0;row<H;row++){
    let h=row+.5-y,xs=[];
    for(let i=0;i<p.length;i++){
      const [a,b]=p[i],[d,e]=p[(i+1)%p.length];
      if((b>h)!=(e>h))xs.push(x+flip*(a+(h-b)*(d-a)/(e-b)));
    }
    xs.sort((a,b)=>a-b);
    for(let i=0;i<xs.length;i+=2)
      for(let j=Math.ceil(xs[i]-.5);j<xs[i+1]-.5;j++)put(m,j,row,c);
  }
}
function stamp(dst,src,color,r=0,ox=0,oy=0){
  for(let j=0;j<size;j++)if(src[j]){
    let x=j%W+ox,y=Math.floor(j/W)+oy;
    for(let b=-r;b<=r;b++)for(let a=-r;a<=r;a++)
      if(a*a+b*b<=r*r+r*.55)put(dst,x+a,y+b,color||src[j]);
  }
}
function outline(dst,m,r=3,depth=4){
  for(let i=depth;i>=0;i--)stamp(dst,m,ink,r,0,i);
  if(depth>1)stamp(dst,m,bark,r-1,0,depth);
  stamp(dst,m,cocoa,r-1);
}
function paint(dst,m,pal,style){
  let [glint,high,mid,low,shade]=pal;
  for(let p=0;p<size;p++)if(m[p]){
    let x=p%W,y=Math.floor(p/W);
    let c=mid;
    if(style==='wood'){
      c= y<52?high:y<67?mid:low;
      if((y+Math.floor(1.4*Math.sin(x*.18)))%12===3 && (x+2*y)%23<13)c=y<59?mid:shade;
    }
    if(!m[p+3*W]||!m[p+2])c=low;
    else if(!m[p-3*W]||!m[p-2])c=high;
    if(!m[p+W]||!m[p+1])c=shade;
    else if(!m[p-W]||!m[p-1])c=glint;
    if(style==='cloth'&&m[p+2]&&m[p-2]&&m[p-2*W]&&m[p+2*W]){
      let seam=(!m[p-3*W]||!m[p+3*W])&&x%6<3;
      seam ||= (!m[p-3]||!m[p+3])&&y%6<3;
      if(seam)c=glint;
    }
    dst[p]=c;
  }
}
// Small custom two-pixel alphabet. Marks are separated from the letter body.
const small={
 V:['##....##','##....##','##....##','##....##','.##..##.','.##..##.','..####..','...##...'],
 ù:['.......','.......','##...##','##...##','##...##','##...##','##..###','.###.##'],
 n:['.......','.......','##.###.','###..##','##...##','##...##','##...##','##...##'],
 g:['.......','.......','.###.##','##..###','##...##','##...##','##..###','.###.##','.....##','.#####.'],
 đ:['.....##.','...#####','.....##.','.######.','##...##.','##...##.','##..###.','.###.##.'],
 ấ:['.......','.......','.#####.','.....##','.######','##...##','##..###','.###.##'],
 t:['.##..','.##..','#####','.##..','.##..','.##..','.##..','..###']
};
function subtitle(dst,wood){
  let m=pixels(),x=99,y=11;
  function bitmap(lines,u,v){
    lines.forEach((line,j)=>[...line].forEach((ch,i)=>{if(ch==='#')rect(m,u+i*2,v+j*2,2,2);}));
  }
  for(let ch of 'Vùng đất'){
    if(ch===' '){x+=6;continue;}
    bitmap(small[ch],x,y);
    if(ch==='ù')bitmap(['##.','.##'],x+2,y-2);
    if(ch==='ấ'){
      bitmap(['..#..','.###.','##.##'],x+1,y-4);
      bitmap(['.##','##.'],x+11,y-6);
    }
    x+=small[ch][0].length*2+3;
  }
  stamp(dst,m,0xeeb674,0,0,1);
  stamp(dst,m,0x512939);
}
function number(n){const b=Buffer.alloc(4);b.writeUInt32BE(n);return b;}
function chunk(type,b){
  const body=Buffer.concat([Buffer.from(type),b]);
  return Buffer.concat([number(b.length),body,number(crc32(body))]);
}
function png(file,m,k=1,bg=0){
  const w=W*k,h=H*k,buf=Buffer.alloc((w*4+1)*h);
  for(let y=0;y<h;y++)for(let x=0;x<w;x++){
    let c=m[Math.floor(y/k)*W+Math.floor(x/k)]||bg;
    if(c)buf.writeUInt32BE(c*256+255,(w*4+1)*y+x*4+1);
  }
  writeFileSync(join(__dirname,file),Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),
    chunk('IHDR',Buffer.concat([number(w),number(h),Buffer.from([8,6,0,0,0])])),
    chunk('IDAT',deflateSync(buf,{level:9})),chunk('IEND',Buffer.alloc(0))]));
}
function letter(ch,x,y,wood){
  const m=pixels(),poly=(a,c=1)=>path(m,x,y,a,c),box=(a,b,w,h)=>rect(m,x+a,y+b,w,h);
  if(ch==='Q'){
    oval(m,x+23,y+22,23,23);
    oval(m,x+23,y+22,10,12,0);
    if(wood){
      poly([[11,42],[14,31,29,37],[48,49,80,47],[128,43,159,46],[198,51,225,45],[207,55,163,53],[120,51,87,55],[54,59,28,48],[15,40,14,49],[10,49]]);
    }else{
      poly([[22,32],[26,26,32,30],[48,42],[52,48,45,51],[41,53,37,49],[22,38],[20,35,22,32]]);
    }
  }else if(ch==='n'||ch==='h'){
    poly([[0,5],[1,-2,9,0],[12,1,12,5],[18,-1,24,0],[34,1,34,14],
      [34,29],[33,36,26,34],[22,34,22,29],[22,16],[22,9,17,10],[12,11,12,17],
      [12,29],[12,35,6,35],[0,35,0,29]]);
    if(ch==='h'){box(0,-8,12,22);oval(m,x+6,y-8,5,5);}
    if(wood){box(-3,ch==='h'?-14:1,15,5);box(-3,29,18,5);box(20,29,17,5);box(0,ch==='h'?-13:2,10,ch==='h'?46:30);}
  }else if(ch==='u'){
    poly([[0,6],[0,0,6,0],[12,0,12,6],[12,20],[12,26,17,25],[22,24,22,17],
      [22,6],[22,0,28,0],[34,0,34,6],[34,29],[34,35,28,35],[23,35,22,31],
      [15,37,8,34],[0,32,0,22]]);
    if(wood){box(-3,1,15,5);box(19,1,15,5);box(22,29,15,5);}
  }else if(ch==='i'){
    box(0,6,12,23);oval(m,x+6,y+6,6,5);oval(m,x+6,y+29,6,5);
    oval(m,x+6,y-8,6,5);
    if(wood){box(-3,1,15,5);box(-3,29,18,5);}
  }else if(ch==='c'){
    poly([[31,9],[32,14,26,15],[22,15,20,11],[13,7,12,18],[12,28,21,24],
      [27,17,31,23],[34,28,26,33],[19,37,10,34],[-1,30,0,17],[0,3,13,0],[27,-3,31,9]]);
    if(wood)box(25,0,6,13);
  }
  return m;
}
function sprig(dst,x,y,dir){
  let m=pixels();
  path(m,x,y,[[0,0],[-2,-12,-16,-13],[-16,-3,0,0]],1,dir);
  path(m,x,y,[[0,0],[1,-14,14,-16],[16,-4,0,0]],1,dir);
  rect(m,x-1,y-3,3,8);
  outline(dst,m,2,1);
  paint(dst,m,schemes.green,'leaf');
  for(let i=1;i<11;i++){
    put(dst,x-dir*i,y-Math.round(i*.65),0x417846);
    put(dst,x+dir*i,y-Math.round(i*.94),0x417846);
  }
}
function plaque(dst,wood){
  const m=pixels(),p=wood?schemes.honey:schemes.ivory;
  rect(m,94,4,132,29);oval(m,94,18,14,14);oval(m,225,18,14,14);
  outline(dst,m,2,2);
  for(let i=0;i<size;i++)if(m[i]){
    let x=i%W,y=Math.floor(i/W);
    let c=p[1];
    if(!m[i-W]||!m[i-1])c=p[0];
    if(!m[i+W]||!m[i+1])c=p[3];
    if(!m[i+2*W])c=p[3];
    if(wood&&y%7===0&&x%29<15)c=p[2];
    if(!wood&&((y===6&&x<185)||(y===29&&(x<144||x>167)))&&x%6<3)c=p[3];
    dst[i]=c;
  }
  for(let x of [87,233]){
    let stud=pixels();oval(stud,x,18,wood?3:7,wood?3:7);
    outline(dst,stud,2,1);paint(dst,stud,wood?schemes.ivory:schemes.peach,'stud');
    if(wood)rect(dst,x-1,17,2,2,bark);
    else for(let i=-2;i<=2;i++){put(dst,x+i,18+i,bark);put(dst,x+i,18-i,bark);}
  }
  subtitle(dst,wood);
}
function toyPatch(dst,q){
  // Gingham patch sewn across the curved shoulder of Q.
  for(let i=0;i<size;i++)if(q[i]){
    let x=i%W,y=Math.floor(i/W);
    let d=x+y;
    if(d>82||y>54||x>46)continue;
    let a=(x%8<4)+(y%8<4);
    dst[i]=[0xfff5cf,0xffbc8e,0xec7867][a];
    if(!q[i-W]||!q[i-1])dst[i]=0xfff7d5;
    if((d===82||y===54||x===46))dst[i]=bark;
    if((d>=79||y>=52||x>=44)&&x%5===0)dst[i]=light;
  }
}
function build(wood){
  let dst=pixels();
  sprig(dst,68,30,-1);sprig(dst,252,31,1);
  const board=pixels();
  plaque(board,wood);
  stamp(dst,board,0,0,0,2);
  const layout=wood?
    [[11,31],[64,45],[107,45],[130,45],[171,45],[208,45],[251,45],[274,45]]:
    [[22,32],[74,46],[113,46],[131,46],[170,45],[206,47],[245,46],[263,46]];
  let masks=[...'Quinchin'].map((ch,i)=>letter(ch,...layout[i],wood));
  const colors=['mint','peach','ivory','mint','peach','ivory','mint','peach'];
  masks.forEach((m,i)=>{
    outline(dst,m,3,4);
    paint(dst,m,wood?schemes.honey:schemes[colors[i]],wood?'wood':'cloth');
  });
  if(!wood)toyPatch(dst,masks[0]);
  return dst;
}
const cloth=build(false),wood=build(true);
png('Cloth.png',cloth);
png('Wood.png',wood);
// Small sewn-on patches, two linen thread glints and a contrasting keyline.
function finish(src){
  const m=src.slice();
  const n=letter('n',263,46,false);
  for(let y=62;y<81;y++)for(let x=282;x<298;x++){
    let j=x+y*W;
    if(!n[j]||x+y<355)continue;
    let v=(x%8<4)+(y%8<4);
    m[j]=[0xfff6c7,0xffce79,0xf89951][v];
    if(!n[j+1]||!n[j+W])m[j]=0xbb5345;
    else if(x+y===355)m[j]=bark;
    else if(x+y<=358&&x%4===1)m[j]=light;
  }
  // A tiny gold stitch across the diagonal of the Q.
  for(let i=0;i<5;i++){
    put(m,56+i,75-i,0x258382);
    put(m,56+i,74-i,0xffe696);
  }
  for(let [x,y] of [[11,39],[305,34],[309,76],[15,74]]){
    const star=pixels(),a=(y<45?4:2);
    for(let i=-a;i<=a;i++){
      let v=Math.floor(a*.8*(1-Math.sqrt(Math.abs(i)/a)));
      rect(star,x-v,y+i,2*v+1,1);
    }
    stamp(m,star,ink,1,0,1);stamp(m,star,ink,1);
    stamp(m,star,0xffbe4e);put(m,x,y,light);put(m,x,y-1,light);
  }
  let out=pixels();
  stamp(out,m,0xffe7aa,1);
  stamp(out,m);
  return out;
}
const logo=finish(cloth);
png('../../../Game/features/M0-233/logo/Logo.png',logo);
for(let k of [1,2])for(let [label,bg] of [['Light',0xfff2d8],['Dark',0x193347]])
  png(label+'-'+k+'x.png',logo,k,bg);
// Exact palette for the final logo, in descending order of pixel coverage.
const counts=new Map();
for(let c of logo)if(c)counts.set(c,(counts.get(c)||0)+1);
const hex=c=>'#'+c.toString(16).padStart(6,'0').toUpperCase();
const groups={...schemes, outline:[ink,bark,cocoa,light]};
const palette=['hex,pixels,group',...[...counts].sort((a,b)=>b[1]-a[1]).map(([c,n])=>{
  const group=Object.keys(groups).find(g=>groups[g].includes(c))||'details';
  return [hex(c),n,group].join(',');
})];
writeFileSync(join(__dirname,'Palette.csv'),palette.join('\n')+'\n');
