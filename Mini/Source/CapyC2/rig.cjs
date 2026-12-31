const {PNG}=require("pngjs"),fs=require("fs")
const art=PNG.sync.read(fs.readFileSync(require('path').join(__dirname,'turn.png')))
const {round:R,abs:A,cos:C,sin:S,PI,sqrt}=Math,W=96,H=112
let img
const color=(x,y)=>{let p=4*(R(y)*art.width+R(x));return art.data[p+3]>=150?art.data.readUInt32BE(p)>>>8:-1}
function put(x,y,c){
 if(c<0)return
 x=R(x);y=R(y);if(x<0||x>=W||y<0||y>=H)throw Error(x+' '+y)
 img.data.writeUInt32BE(c*256+255,4*(y*W+x))
}
function mix(a,b,k){return [16,8,0].reduce((v,s)=>v+(R((a>>s&255)*(1-k)+(b>>s&255)*k)<<s),0)}
const mids=[253,666,1085,1506,1935], signs=[1,1,-1,-1,1]
const brown=0x522819
function torso(k){
 let cells=new Map(),x0=mids[k],sig=signs[k]
 for(let y=0;y<=73;y++)for(let u=-36;u<=36;u++){
  let Y=205+5*y,X=x0+5*u
  let c=color(X,Y),q=u/29

  if(y<7&&y<1+R(7*q*q))continue
  if(y>=35&&y<=36&&k===2&&u>26)continue; if(y>=34&&y<=36&&k===3&&u>25)continue; if(y>=37){
   let norm=(y-51)/21,rad=[28.5,28.4,27.8,29.3,29.4][k]
   let tx=[0,-1,1,1,0][k]
   let a=(u-tx)/rad
   const rho=Math.pow(A(a),2.8)+Math.pow(A(norm),2.8)
   let edge=Math.pow(A(a),2.75)+Math.pow(A(norm),2.75)
   let keep=(k===0&&A(u)<=15&&y<43)||(k===1&&u>0&&y<43)||(k===2&&u<-3&&y<42)||(k===3&&u<-9&&y<42)
   if(!keep){
    if(edge>=1||y>71)continue
    let hi=mix(0xffc880,0xe29b54,.4)
    let val=.27+.22*a+.32*norm+.40*rho+.14*a*a+.035*S(u*128+y*32)+.025*C(u*63-y*3)
    if(k<3)val+=.27*Math.max(0,1-A(y-39)/10)
    if(k>=3)val+=.04
    let base=mix(hi,0x8c4122,Math.min(.99,Math.max(0,val)))
    let blend=Math.min(1,(y-36)/11)
    if(k===0&&A(u)>14||k===1&&(u<-4||u>17)||k===2&&u<-10||k===3&&u<-13||k===4&&A(u)>21)blend=1
    if(k===0&&A(u)<=9&&y>=47&&y<=62||k===1&&u>=3&&u<=19&&y>=47&&y<=62){
     let xmid=k===0?0:11
     let weight=Math.max(0,Math.min(1,(10.1-Math.hypot(u-xmid,(y-55)*1.1))/2))
     if((c&255)>((c>>16&255)*.64)||((c>>8)&255)>((c>>16)&255)*.95||(c>>16)<110)weight=1
     blend=1-weight
    }
    if(c<0)c=base
    else c=mix(c,base,blend)
   }
  }
  if(c<0)continue
  cells.set(y*100+u+45,c)
 }
 let ret=[]
 for(let [p,c] of cells){
  let x=(p%100)-45,y=Math.floor(p/100)
  if([1,-1,100,-100].some(d=>!cells.has(p+d)))c=brown
  ret.push([x*sig,y,c])
 }
 return ret
}
const bodies=[0,1,2,3,4].map(torso)
const palette=[0x552617,0x874222,0xa5582c,0xbf723a,0xda8e4b,0xeba65f,0xf4b978,0xffcf8c,0xffdfa3]
function dab(map,x,y,rx,ry,offset=0){
 for(let i=Math.ceil(x-rx);i<=x+rx;i++)for(let j=Math.ceil(y-ry);j<=y+ry;j++){
  let a=(i-x)/rx,b=(j-y)/ry,d=a*a+b*b
  if(d>1)continue
  let val=5.4-1.12*a-1.45*b-2.1*d+.16*S(i*11+j*23)+offset
  let p=j*W+i
  map.set(p,Math.max(map.get(p)||0,val))
 }
}
function line(m,x,y,X,Y,r,t,offset=0){
 for(let i=0;i<=30;i++){
  let f=i/30,h=r+(t-r)*f
  dab(m,x+(X-x)*f,y+(Y-y)*f,h,h,offset+(.5-f)*.45)
 }
}
function draw(map){
 for(let [p,v] of map)put(p%W,Math.floor(p/W),palette[[1,-1,W,-W].some(d=>!map.has(p+d))?0:Math.max(1,Math.min(8,R(v)))])
}
function loop(x,y,k,sig,sway){
 let z=[0,-9,-14,-9,0][k]*sig,base=x+z
 let rx=[1.2,4,5.4,4.5,1.5][k],h=[10,11,13,14,14][k]
 let m=new Map(),last
 for(let j=0;j<=64;j++){
  let a=j*PI/32, t=(1-C(a))/2
  let v=[4,5,7,7,7][k],b=base+t*(sway+.42*z)+S(a)*rx, c=y+v-h*t
  if(last)line(m,last[0],last[1],b,c,2.45,2.45,j<32?-.8:.3)
  last=[b,c]
 }
 draw(m)
}
function make(n,mode,j){
 img=new PNG({width:W,height:H})
 let k=Math.min(n,8-n),sig=n>4?-1:1, angle=PI*n/4,si=S(angle),co=C(angle)
 let run=mode==='run',idle=mode==='idle',f=j/12,t=f*PI*2
 let weight=idle?0:S(t-.3)*(run?2.1:1.55)
 let lift=idle?0:run?1.4-2.2*C(2*t-PI*.32):-1.35*S(2*t)
 let bx=48+R(weight*co+si*(run?1:0)),by=21-R(lift+.27*weight*si)
 let sway=idle?0:-S(t-.82)*co*(run?3.1:2)-si*((run?2:1)+1.1*C(2*t-.4))
 let parts=[-1,1].map(side=>{
  const z=-side*si,far=z<-.1,q=(f+(side>0?.5:0))%1,stance=run?.33:.5
  let air=(q-stance)/(1-stance),forward=idle?0:(run?10:7)*(q<stance?1-2*q/stance:-C(PI*air))
  let rise=idle||q<=stance?0:S(PI*air)*(run?5:3.7)
  return {z,far,paw(){
   let m=new Map(),x=48+side*12*co+forward*si+si*1.5,y=Math.min(by+80,Math.max(by+74.5,98+z+co*forward*.23-rise))
   dab(m,x,y-7.1,9.1+Math.abs(si),7.25,far?-1.25:-.25)
   draw(m)
  },arm(){
   let swing=idle?0:C(2*PI*(q-.035))
   let x=bx+side*co*(22-5*A(si))+si*(far?12:-1)
   let y=by+45+2*z
   let X=x+side*co*(2+(idle&&side<0?3:0))+si*(7-swing*(run?12:8))
   let Y=y+8-co*(idle?(side<0?4:-1):4.8*swing)-(run?4:2.3)*swing*swing
   let m=new Map()
   line(m,x,y,X,Y,7.1,6.2,far?-1.3:-.3)
   draw(m)
  }}
 }).sort((a,b)=>a.z-b.z)
 for(let p of parts)p.paw()
 if(k<3)loop(bx,by,k,sig,sway)
 for(let p of parts)if(p.far||k===4)p.arm()
 for(let [u,v,c] of bodies[k]){
  let x=u
  if(n===7&&v>=47&&v<=62&&u>=3&&u<=20)x=23-u
  put(bx+sig*x,by+v,c)
 }
 if(k>=3)loop(bx,by,k,sig,sway)
 for(let p of parts)if(!p.far&&k!==4)p.arm()
 return img
}
module.exports={make,W,H}
