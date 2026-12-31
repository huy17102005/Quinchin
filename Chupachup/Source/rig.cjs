// Chupachup: orthographic views of a thin, rounded plush.
// Horizontal sections have independent width and depth. Project the front
// and back fabric onto the camera-facing half of each section.
const fs=require('fs'), path=require('path'), {PNG}=require('pngjs')
const tex=PNG.sync.read(fs.readFileSync(path.join(__dirname,'plush.png')))
const W=96,H=112,{sin,cos,PI,round:R,abs,sqrt}=Math,ink=0x4c1d10
function get(x,y){
 const i=4*(R(x)+R(y)*tex.width)
 return tex.data[i+3]>150 ? tex.data.readUInt32BE(i)>>>8 : -1
}
function light(c,k){
 return [16,8,0].reduce((r,b)=>r+(Math.min(255,Math.max(0,R((c>>b&255)*k)))<<b),0)
}
const widths=[3,10,15,19,23,26,29,31,33,35,37,39,40.6,41.6,42,42,41.4,40.4,38.4,35.6,32.1,28.2,23,15.4,3]
function radius(y){
 let f=y/3,i=Math.floor(f)
 return widths[i]+((widths[i+1]||widths[i])-widths[i])*(f-i)
}
function sample(x,y,k,co,si,swing,blink){
 const a=x*co
 // Lobes at the bottom and ears have their own depth and spring.
 let color=-1
 for(let s of [-1,1]){
  const earW=Math.hypot(9.2*co,4.5*si)
  const h=(x-s*21.7*co+si*4.5)/earW, v=(y-4.7-s*swing)/9.25
  if(h*h+v*v<=1){
   let t=get(455+s*212+64*h,137+61*v)
   color=t<0?0x742910:t
  }
  const fx=(x-s*5.5*co+swing*.6)/Math.hypot(5.55*co,3.8*si)
  const fy=(y-71.7-s*swing*.4)/3.7
  if(fx*fx+fy*fy<1&&!(k===2&&y>74.5))color=light(0x893617,1-.18*fy-.16*fx)
 }
 if(y<0||y>72)return color
 const rx=radius(y),rz=14.3*sqrt(Math.max(0,1-((y-36)/36.65)**2))
 const w=Math.hypot(rx*co,rz*si)
 if(abs(x)>w)return color
 const t=x/w, z=sqrt(1-t*t)
 const u=(rx*co*t-rz*si*z)/w, v=(rz*si*t+rx*co*z)/w
 let front=v>0,dx=rx*u, ax=(front?455:1319)+dx*9.8,ay=108+y*9.8
 let c=get(ax,ay)
 
 if(k===2||k===1||k===3){
  // Hide the photographed silhouette along the left and right fabric fold.
  const edge=abs(u)
  const regional=get(1320+170*t,Math.min(770,146+8.7*y))
  if(edge>.82 || c<0){
    const shade=regional<0?0x9b401b:regional
    const m=c<0?1:Math.min(1,(edge-.82)/.10)
    c=[16,8,0].reduce((res,s)=>res+(R((c>>s&255)*(1-m)+(shade>>s&255)*m)<<s),0)
  }
 }
 if(front&&abs(dx)<10.7&&y>35&&y<55){
  c=[16,8,0].reduce((res,s)=>res+(R([get(ax-2,ay-2),get(ax+2,ay-2),get(ax-2,ay+2),get(ax+2,ay+2)].reduce((r,c)=>r+(c>>s&255),0)/4)<<s),0)
 }
 if(c<0)c=0x833312
 if(front&&blink&&abs(abs(dx)-9.3)<2.9&&abs(y-21.5)<2.75){
  c=abs(y-22.1+.18*(abs(dx)-9.3)**2)<.78?0x291611:get(ax,280)
 }
 // Shade both flanks at a grazing angle. Keep the screen-left key light.
 if(k!==0 && k!==4) c=light(c,1-.28*t*t-.11*t)
 return c
}
function make(n,mode,j){
 const k=Math.min(n,8-n),theta=n*PI/4-(n===2?.198:n===6?-.198:0),co=cos(theta),si=sin(theta)
 const idle=mode==='idle', fast=mode==='run',t=j*PI/6
 const sway=sin(t-.45),bounce=cos(t)
 const roll=(idle?.015:fast?.079:.048)*sway*co+si*(idle?.012:fast?.135:.07)
 const cx=48+R(co*sway*(idle?.65:1.25)),cy=55-R((idle?1.55:fast?3.95:2.85)*bounce)-(fast?1:0)
 const scale=1+(idle?.005:fast?.028:.017)*sin(t+.6)
 const pixels=new Int32Array(W*H).fill(-1),pic=new PNG({width:W,height:H})
 for(let jx=1;jx<H-1;jx++)for(let i=1;i<W-1;i++){
  let x=(cos(roll)*(i-cx)+sin(roll)*(jx-cy))*scale
  let y=36+(-sin(roll)*(i-cx)+cos(roll)*(jx-cy))/scale
  let c=sample(x,y,k,co,si,sin(t-1.15)*(idle?.4:fast?1.55:.98),idle&&j===9)
  if(c>=0)pixels[jx*W+i]=c
 }
 for(let p=0;p<W*H;p++){
  if(pixels[p]<0)continue
  let b=[-W,W,-1,1].some(d=>pixels[p+d]<0)
  pic.data.writeUInt32BE((b?ink:pixels[p])*256+255,p*4)
 }
 return pic
}
module.exports={make,W,H}
