const fs=require('fs'),path=require('path'),{PNG}=require('pngjs')
const atlas=PNG.sync.read(fs.readFileSync(path.join(__dirname,'plush.png')))
const W=96,H=112,{sin:S,cos:C,round:R,PI,abs:A}=Math
const edge=0x305860,shade=0x679c9d,low=0x87b9b6,mid=0xa1d2ca,light=0xb9e1d9,shine=0xcbede3
const milk=0xfff2df,cream=0xf7e5d2,sand=0xe4cfba,eye=0x07517a,brow=0x5687ac,lip=0x124866,tongue=0x96c0da
// Coordinates for each authored head, then eye centres in the local grid.
const views=[
 [113,21,431,298,41,[[-4,19],[4,19]],0],
 [622,21,928,298,39,[[5,19],[11,19]],9],
 [1130,21,1401,298,35,[[12,19]],15],
 [148,530,437,803,37,[],0],
 [610,530,905,803,39,[],0]]
function head(k){
 const [l,t,r,b,w,eyes,mouth]=views[k],d=new Map(),hw=w>>1
 for(let j=0;j<35;j++)for(let i=-hw;i<=hw;i++){
  const x=R((l+r)/2+i*(r-l)/w),y=R(t+(j+.5)*(b-t)/35)
  if(j>30&&A(i)>hw*(.83-.095*(j-30)))continue
  let colors=[]
  for(let a=-2;a<=2;a++)for(let z=-2;z<=2;z++){
   let p=((y+z)*atlas.width+x+a)*4
   if(atlas.data[p+3]>150)colors.push(atlas.data.readUIntBE(p,3))
  }
  if(colors.length<12)continue
  const rgb=colors.sort((a,b)=>a-b)[colors.length>>1],red=rgb>>16,g=rgb>>8&255,blue=rgb&255
  let c=red>g+5?(g>235?milk:g>217?cream:sand):g<117?edge:g<157?shade:g<190?low:g<211?mid:g<226?light:shine
  if(k<3&&j>=12&&j<=26&&(eyes.some(([ex])=>A(i-ex)<=2&&j<=21)||A(i-mouth)<=3&&j>20)&&blue>g-2)c=j<16?light:mid
  d.set(j*64+i+24,c)
 }
 const list=[]
 for(let [idx,c] of d){
  if([64,-64,1,-1].some(h=>!d.has(idx+h)))c=edge
  list.push([(idx%64)-24,idx>>6,c])
 }
 return list
}
const heads=views.map((_,k)=>head(k))
function make(n,mode,j){
 const tile=new PNG({width:W,height:H}),k=Math.min(n,8-n),sign=n>4?-1:1
 const idle=mode==='idle',run=mode==='run',a=n*PI/4,si=S(a),co=C(a),p=j*PI/6
 const bob=R(idle?.88*S(p):run?-1.3+2.35*C(2*p-PI/3):1.45*S(2*p))
 const sway=R(S(p-.45)*(idle?.85:run?1.85:1.4)*co)
 const hx=48+sway+R(si*(run?4:idle?1:2)),hy=45+bob
 const bx=48+sway,by=85+bob
 function dot(x,y,c){
  x=R(x);y=R(y)
  if(x<0||x>=W||y<0||y>=H)throw Error('out of bounds')
  tile.data.writeUIntBE(c,4*(y*W+x),3);tile.data[4*(y*W+x)+3]=255
 }
 function oval(x,y,rx,ry,fill){
  for(let v=Math.ceil(y-ry);v<=y+ry;v++)for(let u=Math.ceil(x-rx);u<=x+rx;u++){
   const dx=(u-x)/rx,dy=(v-y)/ry
   if(dx*dx+dy*dy<=1)dot(u,v,typeof fill==='number'?fill:fill(dx,dy))
  }
 }
 const plush=(x,y)=>y+.18*x+.28*x*x>.79?shade:y+.24*x*x>.38?low:y+.24*x>-.49?mid:light
 const ivory=(x,y)=>y+.2*x*x>.49?sand:y+.16*x>-.12?cream:milk
 const legs=[1,-1].map(s=>{
  const phase=(j/12+(s>0?.5:0))%1,st=run?1/3:.5,t=(phase-st)/(1-st)
  const stride=idle?0:(run?40/3:8)*(phase<st?1-2*phase/st:-C(PI*t))
  const lift=idle||t<=0?0:S(PI*t)*(run?7:4)
  let z=co*stride-7*s*si
  return {s,z,x:R(48+7*s*co+si*stride),y:R(95+z*.21-lift),stride}
 }).sort((a,b)=>a.z-b.z)
 function foot({s,z,x,y},outline){
  let far=z< -2
  for(let i=0;i<=8;i++){
   let f=i/8,rx=(outline?6.1:5.1)+.55*f
   oval(bx+6*s*co+(x-bx-6*s*co)*f,by+4+(y-by-4)*f,rx,outline?5.7:4.6,outline?edge:far?(u,v)=>v>.48?shade:low:plush)
  }
 }
 // A front-facing shoulder shares the chest fill. Only the exterior
 // silhouette gets ink in the final contour pass.
 function frontArm(s,stride){
  const forward=-stride/(run?40/3:8)
  const breath=idle?S(p+.15):0
  const reach=15.6+.55*breath+.95*forward
  const drop=.9+.65*breath-(run?2.6:1.6)*forward-.8*forward*forward
  const xTip=bx+s*R(reach),yTip=by+R(drop)
  const radius=4.8+.25*forward
  for(let i=0;i<=12;i++){
   const t=i/12,x=bx+s*(9.2+(reach-9.2)*t),y=by-4.4+(drop+4.4)*t-.6*S(PI*t)
   const r=5.1+(radius-5.1)*t
   oval(x,y,r,r+.3,(u,v)=>{
    const outer=s*u
    if(v>.67&&t>.4)return shade
    // Keep the mint base on both swings. Shade only the underside.
    if(v>.32&&t>.45)return low
    if(v<-.48&&outer>-.42)return light
    return mid
   })
  }
  // Small pads turn out of sight on the backswing.
  if(forward>-.4){
   for(const [u,v] of [[-2,-1],[0,-2],[2,-1]])dot(xTip+s*u,yTip+v,0x709da9)
   oval(xTip,yTip+1,1.55,1.2,0x709da9)
  }
 }
 function arm({s,stride,z},near){
  if(k===0)return frontArm(s,stride)
  const wave=idle?1.25*S(p+.2):0
  const x0=bx+9*s*co,y0=by-4
  const x1=R(bx+13.1*s*co+si*(1.7-stride*.67)+s*wave*.6)
  const y1=R(by-.5+wave+(.19*(-stride*co-10*s*si))-A(stride)*.2)
  for(let border of [true,false])for(let i=0;i<=6;i++){
   let f=i/6,r=(border?4.6:3.55)+.38*f
   oval(x0+(x1-x0)*f,y0+(y1-y0)*f,r,r+.28,border?edge:near?plush:low)
  }
  if(k===1&&s===sign){
   for(let [u,v] of [[0,-2],[-2,0],[2,0],[0,1]])oval(x1+u,y1+v,1,1,0x709da9)
  }
 }
 function tail(){
  let x0=bx-7*si,y0=by+5,beat=S(p-.78)
  let span=idle?22:run?26:24
  let tx=bx-span*si+(idle?6:8)*beat*co,ty=by+3-5*co-(idle?1.6:3.6)*S(p-.75)-(run?5:1)
  for(let rim of [true,false])for(let r=0;r<=24;r++){
   let f=r/24,x=x0+(tx-x0)*f,y=y0+(ty-y0)*f+2.4*S(PI*f)
   let radius=4+1.9*S(PI*f*.85)+(rim?1:0)
   oval(x,y,radius,radius*.95,rim?edge:f>.84?ivory:plush)
  }
 }
 if(k<3)tail()
 if(k===4)legs.forEach(v=>arm(v,false))
 else if(k===3)arm(legs.find(v=>v.s===sign),false)
 else if(k>0)arm(legs.find(v=>v.s===sign),false)
 const rx=12.5-2*A(si)
 for(let rim of [true,false]){
  legs.forEach(v=>foot(v,rim))
  oval(bx,by,rx+(rim?1:0),11.8+(rim?1:0),rim?edge:plush)
 }
 if(k>0&&k<=2)oval(bx+6.8*si,by+2.7,6.7-4.1*A(si)**3,6.8,ivory)
 if(k>=3)tail()
 if(k<=3)for(let v of legs)if(k===0||v.s===-sign)arm(v,true)
 if(k===0)oval(bx,by+2.7,6.7,6.8,ivory)
 const tilt=(idle?.67:run?1.25:.94)*S(p+.43)*co+(idle?0:run?1:.48)*si
 const plot=(x,y,c)=>dot(hx+sign*x,hy+y+R(tilt*sign*x/20),c)
 for(let [x,y,c] of heads[k])plot(x,y,c)
 const blink=idle&&j===9,laugh=idle&&(j===4||j===5)
 for(let [x,y] of views[k][5]){
  for(let u=-1;u<=1;u++)for(let v=-1;v<=0;v++)plot(x+u,y-5+v,u===0?brow:0x77a4bc)
  for(let u=-1;u<=1;u++)for(let v=-2;v<=2;v++)if(laugh?v===A(u)-1||v===A(u):blink?v===0:A(v)+A(u)<3)plot(x+u,y+v,eye)
 }
 if(k<3){
  let x=views[k][6],w=k===2?2:k===1?3:3
  if(laugh){
   for(let v=0;v<6;v++)for(let u=-w;u<=w;u++){
    let f=(u/(w+.45))**2+(v/5.25)**2
    if(f<=1)plot(x+u,22+v,v>=3&&f<.78?tongue:lip)
   }
  }else for(let u=-w;u<=w;u++)plot(x+u,23+Math.min(2,w-A(u)),lip)
 }
 // A continuous outer contour at the native pixel scale.
 for(let i=0;i<W*H;i++){
  if(tile.data[i*4+3]&&[1,-1,W,-W].some(d=>!tile.data[(i+d)*4+3]))tile.data.writeUIntBE(edge,i*4,3)
 }
 return tile
}
module.exports={make,W,H}
