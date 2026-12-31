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
const palette=[0x482013,0x652910,0x823918,0x99461c,0xad5522,0xc46929,0xd97e36,0xe7994d,0xffbe66]
function torso(k){
 const cells=new Map(),mid=[226,648,1063,1491,1947][k]
 for(let y=1;y<=71;y++)for(let x=-37;x<=37;x++){
  const ax=x*[5.55,5.5,5.55,5.6,5.65][k]+mid,ay=151+6*y
  let c=color(ax,ay)
  const u=x-[0,-1,-2,-1,0][k]
  const a=u/[28.7,28.25,27.5,28.5,29][k]
  let noise=.5*S(x*57+y*13)+.5*C(x*37-y*19)
  if(k>=3){
   const dx=k===3?(x+10):x
   const d=Math.hypot(dx/(k===3?13:14),(y-21)/14)
   if((d<1.19||A(dx)<6&&y>=5&&y<13)&&c>=0){
    let t=.27+.32*a+.30*a*a+.006*(y-16)+.13*noise-.18*Math.max(0,(13-y)/7)
    let col=mix(0xdb7c34,0x773012,Math.max(.04,Math.min(.96,t))); c=mix(col,c,Math.max(0,Math.min(1,(d-1.025)*6)))
   }
  }
  if(y>=36){
   const b=(y-53)/19
   const bound=Math.pow(A(a),2.65)+Math.pow(A(b),2.65)
   const width=Math.min(1,Math.pow(Math.max(0,1-Math.pow(A(b),2.65)),1/2.65))
   let limit=y<53?Math.max(.82,width):width
   let face=(k===0&&A(x)<15&&y<42)||(k===1&&x>0&&y<42)||(k===2&&x>=18&&y<40)
   if(!face){
    if(A(a)>limit)continue
    let cover=[A(x)>14,x<0||x>18,x>0,x>17,A(x)>21][k]
    let t=.25+.16*a+.28*b+.29*bound+.15*a*a+.057*noise
    if(k<=2)t+=.37*Math.max(0,1-A(y-40)/10)
    let custom=mix(0xd7762c,0x702713,Math.min(.99,Math.max(.07,t)))
    let amount=0
    if(cover)amount=Math.min(1,(60-y)/4)
    if(y>63)amount=Math.max(amount,(y-63)/4)
    if(c<0||A(a)>.86)amount=1
    c=mix(c,custom,Math.min(1,Math.max(0,amount)))
   }
  }
  if(c>=0)cells.set(100*y+x+50,c)
 }
 let ret=[]
 for(let [p,c] of cells){
  let x=p%100-50,y=Math.floor(p/100)
  if([1,-1,100,-100].some(d=>!cells.has(p+d)))c=palette[0]
  ret.push([x,y,c])
 }
 return ret
}
const bodies=[0,1,2,3,4].map(torso)
function dab(map,x,y,rx,ry,offset=0){
 for(let i=Math.ceil(x-rx);i<=x+rx;i++)for(let j=Math.ceil(y-ry);j<=y+ry;j++){
  let a=(i-x)/rx,b=(j-y)/ry,d=a*a+b*b
  if(d>1)continue
  let val=5.35-1.12*a-1.45*b-2.1*d+.32*S((i-x)*11+(j-y)*23)+offset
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
 const side=k===2, px=x-[0,0,20,10,0][k]*sig,py=y+(side?9:10)
 let width=[0,0,2.1,8.85,10.65][k],height=10.3
 const lean=(side?-sig*7.2:k===3?-sig*2:0)+sway*(side?.62:1.35)
 let hoop=new Map()
 for(let i=0;i<=150;i++){
  let t=i*2*PI/150,h=(1-C(t))*.5
  const ax=px+width*S(t)+lean*h,ay=py+2+2*height*h
  for(let u=Math.floor(ax-2);u<=ax+2;u++)for(let v=Math.floor(ay-2);v<=ay+2;v++){
   let d=(u-ax)**2+(v-ay)**2
   if(d>4.7)continue
   let p=v*W+u
   if(!hoop.has(p)||d<hoop.get(p).d)hoop.set(p,{d,t})
  }
 }
 for(let [p,{d,t}] of hoop){
  let bright=C(2*t+1.48)
  let col=d>2.2?0x341311:bright>.83&&d<.46?0xffddb4:bright>.49&&d<1.35?0xb67554:bright>.12?0x83442b:0x5a281b
  put(p%W,Math.floor(p/W),col)
 }
 for(let i=-3;i<=3;i++)for(let j=-2;j<=5;j++){
  if(A(i)===3&&(j===-2||j===5))continue
  put(px+i,py+j,A(i)===3||j===-2||j===5?0x451d10:j===-1?0xc47035:j>=3?0x662912:i<0?0x9b471e:0x82381b)
 }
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
   let m=new Map(),x=48+side*12.8*co+forward*si+si*1.5,y=Math.min(by+80,Math.max(by+74.5,98+z+co*forward*.23-rise))
   dab(m,x,y-7.1,9.0+Math.abs(si),7.25,far?-1.25:-.25)
   draw(m)
  },arm(){
   let swing=idle?0:C(2*PI*(q-.035))
   let x=bx+side*co*(22-7*A(si))+si*(far?12:2)
   let y=by+45+2*z
   let X=x+side*co*(2+(idle&&side<0?3:0))+si*(7-swing*(run?12:8))
   let Y=y+8-co*(idle?(side<0?4:-1):4.8*swing)-(run?4:2.3)*swing*swing
   let m=new Map()
   line(m,x,y,X,Y,7.4,6.9,far?-1.4:-.1)
   draw(m)
  }}
 }).sort((a,b)=>a.z-b.z)
 for(let p of parts)p.paw()
 
 for(let p of parts)if(p.far||k===4)p.arm()
 for(let [u,v,c] of bodies[k]){
  let x=u
  put(bx+sig*x,by+v,c)
 }
 if(k>=2)loop(bx,by,k,sig,sway)
 for(let p of parts)if(!p.far&&k!==4)p.arm()
 return img
}
module.exports={make,W,H}
