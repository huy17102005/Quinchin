// Bake the 8-way pixel rig. Node.js + pngjs. No external artwork or network access.
const fs=require('fs'), path=require('path'),{PNG}=require('pngjs')
const src=name=>PNG.sync.read(fs.readFileSync(path.join(__dirname,name+'.png')))
const body=[0,1,2,3,4].map(i=>src('Body'+i))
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
// Interpolated, tapered limb along a quadratic centerline, shaded in screen space.
const cocoa=[0x421e1a,0x57261e,0x683220,0x743d29,0x884a31,0x9b5836,0xb56b48]
const fur=[0x5b2a1b,0x844227,0x99522d,0xb06735,0xc47b3e,0xe0954d,0xf3b465]
const blue=[0x105475,0x097eab,0x049acb,0x11b7e5,0x48d7f2,0x96effd,0xe1ffff]
function drawMap(map){
  for(const [p,v] of map){
    const rim=[1,-1,W,-W].some(z=>!map.has(p+z))
    pixel(p%W,Math.floor(p/W),v.colors[rim?0:Math.max(1,Math.min(6,R(v.tone)))])
  }
}
// Padded forearm and its darker velvet tip follow a curved elbow path.
function limb(x,y,X,Y,bend,far){
 const arm=new Map()
 for(let j=0;j<=32;j++){
   let t=j/32, px=x+t*(X-x)+4*t*(1-t)*bend, py=y+t*(Y-y)
   let radius=5.1+1.45*sin(PI*t)-.95*t
   for(let i=Math.ceil(px-radius);i<=px+radius;i++)for(let l=Math.ceil(py-radius);l<=py+radius;l++){
     let a=(i-px)/radius,b=(l-py)/radius,d=a*a+b*b
     if(d>1)continue
     let p=l*W+i
     if(!arm.has(p)||arm.get(p).d>d)arm.set(p,{d,colors:t>.84?cocoa:fur,
       tone:4.75-1.7*a-1.6*b-2.25*d-1.35*t-(far?1:0)+(Math.sin(i*7+l*13)>.75?.48:0)})
   }
 }
 drawMap(arm)
}
// Round the lower tummy over the roots of both paws. Head and shoulders
// remain at the exact original pixel positions, as does the ground pivot.
function stampBelly(img,left,top,flip){
 let dstY=0
 for(let y=0;y<img.height;y++){
   const rows=(y===62||y===70||y===76)?2:1
   for(let j=0;j<rows;j++,dstY++)for(let x=0;x<img.width;x++){
     const i=(x+img.width*y)*4
     if(img.data[i+3])pixel(left+(flip?img.width-1-x:x),top+dstY,img.data.readUInt32BE(i)>>>8)
   }
 }
}
// Compact two-lobed paws. The proximal pad is hidden behind the belly.
// No separate shin. Lower contour and shading alone indicate the toes.
function paw(x,ground,dx,far,roll,base){
 const m=new Map(),r=8+R(abs(dx)),center=R(x+.8*dx)
 for(let i=-r;i<=r;i++){
   const a=i/r,edge=abs(a)
   const split=Math.abs(i-R(dx*1.8))
   const notch=split===0?2:split===1?1:0
   const curve=edge>.96?3:edge>.84?2:edge>.73?1:0
   const low=ground-R(roll*a)-Math.max(curve,notch)
   const top=base-10+R(5*edge**3)
   for(let j=top;j<=low;j++){
     const d=low-j
     const tone=4.85-1.45*a-2.0*a*a-(far?1:0)
       -(d===1?1.1:0)-(j<=base?1.55:0)-(split===0&&d<2?1:0)
     m.set(j*W+center+i,{colors:cocoa,tone})
   }
 }
 drawMap(m)
}
// The blue cloth is fixed to the toy's left nostril. Width changes with view.
// A delayed, gravity-biased sway keeps the attachment fixed when the body rises.
function drop(x,y,width,height,lag){
 const m=new Map()
 for(let j=0;j<height;j++){
   const v=j/(height-1),u=(j+.5)/height
   const w=width*(.19+.93*sin(Math.PI*.64*u))*Math.sqrt(Math.min(1,(1-u)*3.15))
   const mid=x+lag*v**1.45-.55*Math.sin(PI*v)
   for(let i=Math.ceil(mid-w);i<=mid+w;i++){
     let a=(i-mid)/w
     let tone=3.68-a*1.25-1.45*a*a-2.45*(v-.38)**2
     if(a<-.23&&a>-.71&&v>.26&&v<.53)tone+=(v<.4?2:1)
     if(v>.76)tone-=.9
     m.set((j+y)*W+i,{colors:blue,tone})
   }
 }
 drawMap(m)
}
function make(n,kind,f){
 frame=new PNG({width:W,height:H})
 const t=f/12,phase=t*2*PI,run=kind==='run',active=kind!=='idle'
 const k=Math.min(n,8-n),mirror=n>4,theta=n*PI/4,si=sin(theta),co=cos(theta)
 const stance=run?1/3:.5,half=run?12:8
 const shift=active?sin(phase-.34)*(run?2.2:1.8):0
 const bounce=active?(run?-1+2.25*cos(2*phase-PI*stance):1.4*cos(2*phase-PI*stance)):0
 const bx=R(cx+shift*co+(run?1.5*si:0)),by=R(floor-94+bounce-.27*shift*si)
 const parts=[-1,1].map(side=>{
   const q=(t+(side>0?.5:0))%1
   const air=(q-stance)/(1-stance)
   const reach=active?(q<stance?half*(1-2*q/stance):-half*cos(PI*air)):0
   const rise=active&&q>stance?sin(PI*air)*(run?4.2:2.8):0
   const z=-side*si,far=z<-.1
   const hand=()=>{
     let swing=active?cos(2*PI*(q-.02)):0
     const x=bx+side*co*(27-9*abs(si))-si*3,y=by+40+z*2
     const X=bx+side*co*(29+(far?15:-11)*abs(si))+si*(3.8-swing*(run?13:9))
     const Y=y+15-3*swing*co-(run?4:2.4)*swing*swing
     limb(x,y,X,Y,side*co*1.6-1.25*si,far)
   }
   const leg=()=>{
     const fx=cx+side*12*co+reach*si
     const base=by+87
     const surface=floor+R(z*1.15+reach*co*.20-rise)
     const bottom=Math.min(base+9,Math.max(base+2,surface))
     paw(fx,bottom,si+side*co*.14,far,si*(rise*.25-reach*.075),base)
   }
   return {leg,hand,z,far}
 }).sort((a,b)=>a.z-b.z)
 for(const p of parts)if(active||k!==2||!p.far)p.leg()
 for(const p of parts)if(p.far||k===4)p.hand()
 const torso=body[k]
 stampBelly(torso,bx-Math.floor(torso.width/2),by,mirror)
 for(const p of parts)if(!p.far&&k!==4)p.hand()
 if(k<3){
   const dx=[8,26,33,0,0,0,-29,-11][n]
   const wiggle=active?-(run?2.4:1.6)*sin(phase-.8)*co-(run?2:1)*si:0
   const stretch=active?R((run?1.5:1)*sin(phase*2-.35)):0
   drop(bx+dx,by+(k===2?19:18),[7.3,6.1,4,0,0,0,6.2,7.3][n],21+stretch,wiggle+si*1.5)
 }
 return frame
}
for(let [mode,[cols]] of Object.entries(modes)){
  let sheet=new PNG({width:W*cols,height:H*8})
  dirs.forEach((name,n)=>{
    for(let i=0;i<cols;i++)PNG.bitblt(make(n,mode,i),sheet,0,0,W,H,W*i,H*n)
  })
  fs.writeFileSync(path.join(__dirname,'../Capy/'+mode+'.png'),PNG.sync.write(sheet))
}
module.exports={make,dirs,modes,W,H}
