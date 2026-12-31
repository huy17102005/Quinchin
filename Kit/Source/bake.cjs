// Bake the 8-way pixel rig. Node.js + pngjs. No external artwork or network access.
const fs=require('fs'), path=require('path'),{PNG}=require('pngjs')
const src=name=>PNG.sync.read(fs.readFileSync(path.join(__dirname,name+'.png')))
const body=[0,1,2,3,4].map(i=>src('Body'+i)),stem=src('Stem'),leaf=src('Leaf')
const W=96,H=112, cx=48, floor=100
const dirs=['s','se','e','ne','n','nw','w','sw']
const modes={idle:[1,1,0],walk:[12,12,32],run:[12,20,120]}
let frame
const R=Math.round, {sin,cos,abs,PI}=Math
function pixel(x,y,c){
  x=R(x);y=R(y)
  if(x<0||y<0||x>=W||y>=H)throw Error('clipped '+x+','+y)
  const i=(x+y*W)*4
  frame.data[i]=c>>16;frame.data[i+1]=c>>8;frame.data[i+2]=c;frame.data[i+3]=255
}
function stamp(img,left,top,flip=false,flex=0){
  for(let y=0;y<img.height;y++)for(let x=0;x<img.width;x++){
    const j=(x+img.width*y)*4
    if(img.data[j+3])pixel(left+(flip?img.width-1-x:x),top+y+R(flex*(1-x/img.width)**1.4),img.data.readUInt32BE(j)>>>8)
  }
}
// Interpolated, tapered limb along a quadratic centerline, shaded in screen space.
const browns=[0x491d1e,0x612521,0x773025,0x8e3e29,0xa75131,0xbc6940,0xd4844c]
function limb(x,y,X,Y,bend,arm,far){
  const dy=Y-y,dx=X-x
  const raster=new Map()
  for(let j=0;j<=36;j++){
    const t=j/36,xx=x+dx*t+4*t*(1-t)*bend,yy=y+dy*t
    const r=arm?2.1+1.85*Math.sin(t*1.95):2.35
    for(let i=Math.ceil(xx-r);i<=xx+r;i++)for(let k=Math.ceil(yy-r);k<=yy+r;k++){
      let a=(i-xx)/r,b=(k-yy)/r,d=a*a+b*b
      if(d>1)continue
      const key=k*W+i
      if(!raster.has(key)||raster.get(key).d>d)raster.set(key,{a,b,d,t})
    }
  }
  for(let [key,{a,b,d,t}] of raster){
    let edge=[1,-1,W,-W].some(z=>!raster.has(key+z))
    let v=4.45-1.7*a-1.8*b-2.6*d-1.5*t-(far?1:0)-(arm?0:.25)
    pixel(key%W,Math.floor(key/W),browns[edge?0:Math.max(1,Math.min(6,R(v)))])
  }
}
function foot(x,y,out,far,angle){
  const radius=5.7+abs(out),heel=x+out*1.7
  const fill=new Map()
  for(let i=-8;i<=8;i++)for(let j=-6;j<=6;j++){
    const a=i/radius,b=(j-i*angle)/3.12
    if(Math.pow(abs(a),2.6)+Math.pow(abs(b),2.45)<=1)fill.set(j*W+i,{a,b,i,j})
  }
  for(let [k,{a,b,i,j}] of fill){
    let edge=[1,-1,W,-W].some(z=>!fill.has(k+z))
    let idx=R(3.65-a*1.2-b*2-1.25*a*a-(far?1:0))
    if(b>.29)idx=1
    if(b<-.15&&b>-.65&&a>-.65&&a<.3&&!far)idx=6
    pixel(heel+i,y+j,browns[edge?0:Math.max(1,Math.min(6,idx))])
  }
}
function make(n,kind,f){
  frame=new PNG({width:W,height:H})
  const t=f/12,run=kind==='run',active=kind!=='idle'
  const k=Math.min(n,8-n),mirror=n>4,theta=n*PI/4,si=sin(theta),co=cos(theta)
  const stance=run?1/3:.5,half=run?12:8
  const phase=t*2*PI,shift=active?sin(phase)*1.45:0
  const hop=active?(run? -1.5+2.75*cos(2*phase-PI*stance):1.65*cos(2*phase-PI*stance)):0
  const bx=R(cx+shift*co+(run?2*si:0)),by=R(floor-74+hop-.35*shift*si)
  const parts=[-1,1].map(side=>{
    const q=(t+(side>0?.5:0))%1
    const ground=q<stance,air=(q-stance)/(1-stance)
    const reach=active?(ground?half*(1-2*q/stance):-half*cos(PI*air)):0
    const rise=active&&!ground?sin(PI*air)*(run?6:4):0
    const z=-side*si
    let fx=cx+side*7.6*co+reach*si,fy=floor-3+R(z*1.65+reach*co*.36-rise)
    const far=z<-.1
    let hand=()=>{
      let sway=-reach/half
      let x=bx+side*(21.5-6*abs(si))*co,y=by+42+z*1.7
      let X=bx+side*co*(25+(far?9:-6)*abs(si)+(active?abs(sway)*2:0))+si*(sway*(run?11:8)-1)
      let Y=y+12+sway*co*3-(run?4:2)*sway*sway
      limb(x,y,X,Y,side*co*.95-si*.8,true,far)
    }
    let leg=()=>{
      const hip=bx+side*6.8*co
      limb(hip,by+59,fx,fy-1,si*(1+.24*rise),false,far)
      foot(fx,fy,si+.24*side*co,far,si*(rise*.026-(active?reach*.012:0)))
    }
    return {hand,leg,far,z}
  }).sort((a,b)=>a.z-b.z)
  for(const p of parts)if(active||k!==2||!p.far)p.leg()
  for(const p of parts)if(p.far)p.hand()
  const pear=body[k]
  stamp(pear,bx-Math.floor(pear.width/2),by,mirror)
  for(const p of parts)if(!p.far)p.hand()
  // Leaf hinges at the root and follows the step half a beat later.
  const flip=mirror!==(k>=3),root=bx+R(si*1.6)
  const flex=active?(run?3:1.65)*sin(phase*2-1.1):0
  stamp(stem,root-(flip?7:3),by-12,flip)
  stamp(leaf,root+(flip?-1:-22),by-9,flip,flex)
  return frame
}
for(let [mode,[cols]] of Object.entries(modes)){
  let sheet=new PNG({width:W*cols,height:H*8})
  dirs.forEach((name,n)=>{
    for(let i=0;i<cols;i++)PNG.bitblt(make(n,mode,i),sheet,0,0,W,H,W*i,H*n)
  })
  fs.writeFileSync(path.join(__dirname,'../Le/'+mode+'.png'),PNG.sync.write(sheet))
}
module.exports={make,dirs,modes,W,H}
