const fs=require('fs'),path=require('path'),{PNG}=require('pngjs')
const tex=PNG.sync.read(fs.readFileSync(path.join(__dirname,'plush.png')))
const W=128,H=112,{sin:S,cos:C,round:R,PI}=Math
// The five angles have distinct silhouettes. Keep the body in native pixel space
// and articulate the plush feet independently, including depth and foot planting.
const views=[
 [169,22,773,254,102,39,false],
 [961,22,1497,259,89,39,true],
 [721,306,971,564,40,40,true],
 [193,614,704,849,89,39,false],
 [922,632,1508,849,102,39,false]
]
const border=0x523438,ink=0x341d24
function body(k){
 const [l,t,r,b,w,h,flip]=views[k], pixels=new Map()
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
  const u=l+(flip?w-x-.5:x+.5)*(r-l)/w,v=t+(y+.5)*(b-t)/h
  if((k===2&&v>539&&u<770+(v-539)*1.85)||(k===3&&v>833&&u<327+(v-833)*4)||(k===1&&v>247&&u<1110+(v-247)*5))continue
  let colors=[]
  for(let a=-2;a<=2;a++)for(let d=-2;d<=2;d++){
   let p=(R(v+a)*tex.width+R(u+d))*4
   if(tex.data[p+3]>=155)colors.push(tex.data.readUIntBE(p,3))
  }
  if(colors.length<11)continue
  const c=colors.sort((a,b)=>a-b)[colors.length>>1],red=c>>16,g=c>>8&255,blue=c&255
  let col=red<58?ink:red<111?border:g>red*1.01&&blue<g-13?(g>176?0xa6bb83:g>137?0x91ab72:0x718857):
   g>178&&red-g<64?(g>216?0xffebcf:0xeac9a9):red-g>64?(g>161?0xffb69c:g>148?0xff918c:g>120?0xff8584:0xea706f):border
  if((k===0||k===1)&&v>76&&v<146&&((k===0&&u>388&&u<550)||(k===1&&u>1090&&u<1245)))col=0xff8584
  if(col===0xff8584){
   // Subtle velvet edge light, smooth through the centre.
   const radius=((x-w*.49)/(w*.44))**2+((y-h*.23)/(h*.72))**2
   if(radius>.91)col=0xf77a79
   else if(y<h*.24)col=0xff9088
  }
  pixels.set(y*w+x,col)
 }
 for(let i of pixels.keys())if([1,-1,w,-w].some(d=>!pixels.has(i+d))||i%w===0||i%w===w-1)pixels.set(i,border)
 return {w,h,pixels}
}
const bodies=views.map((_,k)=>body(k))
function make(n,mode,j){
 const img=new PNG({width:W,height:H}),k=Math.min(n,8-n),mirror=n>4?-1:1
 const ang=n*PI/4,si=S(ang),co=C(ang),p=j*PI/6,idle=mode==='idle',run=mode==='run'
 const sway=S(p-.45)*(idle?.85:run?1.85:1.4),bob=idle?.88*S(p):run?-1.3+2.35*C(2*p-PI/3):1.45*S(2*p)
 const dx=idle?R(.95*S(p-.62)):R(sway*co)+R(si*(run?3:1)),cy=88+R(bob)
 function put(x,y,c){img.data.writeUIntBE(c,4*(R(y)*W+R(x)),3);img.data[4*(R(y)*W+R(x))+3]=255}
 function ball(x,y,rx,ry,c){
  x=R(x);y=R(y)
  for(let l=-Math.floor(rx);l<=rx;l++)for(let m=-Math.floor(ry);m<=ry;m++)if((l/rx)**2+(m/ry)**2<=1)put(x+l,y+m,c)
 }
 const legs=[1,-1].map(side=>{
  const q=(j/12+(side>0?.5:0))%1,st=run?1/3:.5,air=(q-st)/(1-st)
  const reach=idle?0:(run?40/3:8)*(q<st?1-2*q/st:-C(PI*air))
  const lift=idle||air<=0?0:S(PI*air)*(run?8:5)
  const depth=reach*co-10*side*si
  return {side,depth,x:64+side*11*co+si*reach,y:96+depth*.22-lift}
 }).sort((a,b)=>a.depth-b.depth)
 legs.forEach(({side,x,y},idx)=>{
  const far=idx===0&&k!==0&&k!==4
  const thigh=64+dx+10*side*co,ax=x+si*2+side*co*1.7
  for(let rim of [true,false]){
   for(let i=0;i<=18;i++){
    let f=i/18
    ball(thigh+(x-thigh)*f,cy-7+(y-cy+6)*f,rim?3.7:2.6,rim?3.7:2.6,rim?border:far?0xd3bec0:i<11?0xe2cace:0xfff3e9)
   }
   ball(ax,y,rim?7.25:6.25,rim?4.8:3.7,rim?border:far?0xc6afb4:0xe0cbcc)
  }
  ball(ax,y-1,5.6,2.45,far?0xe5d5d2:0xfff5eb)
  if(!far)ball(ax-1,y-2,3,1.1,0xfffdf6)
 })
 let {w,h,pixels}=bodies[k]
 const tilt=idle?.85*S(p+.42):(run?2.35:1.45)*S(p+.48)*co+(run?1.3+.7*S(p):.6+.5*S(p))*si
 function place(x,y,c){
  let offset=mirror*(x+.5-w/2)
  put(63.5+dx+offset,cy-h+1+y+R(tilt*offset*2/w),c)
 }
 for(let [i,c] of pixels)place(i%w,Math.floor(i/w),c)
 if(k<=1){
  const blink=idle&&j===9
  const [x,y]=k?[54,19]:[50,17]
  for(let side of [-1,1]){
   let ex=x+10*side,ey=y-4-(k&&side>0?1:0)
   for(let a=-2;a<=2;a++)for(let b=-2;b<=2;b++)if(blink?(b===0&&Math.abs(a)<2):(a+.5)**2+(b+.5)**2<=3.5)place(ex+a,ey+b,ink)
  }
  for(let a=-4;a<=4;a++){
   place(x+a,y+[0,1,1,1,0][Math.abs(a)],ink)
   if(a===0||Math.abs(a)===4)place(x+a,y-1,ink)
  }
 }
 return img
}
module.exports={make,W,H}
