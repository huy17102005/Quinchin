const fs=require("fs"),path=require("path"),{PNG}=require("pngjs")
const tex=PNG.sync.read(fs.readFileSync(path.join(__dirname,'heads.png')))
const W=96,H=112,{cos:C,sin:S,round:R,abs:A,PI}=Math
const EDGE=0x372813
const olive=[EDGE,0x493819,0x59471e,0x6a5521,0x7c6628,0x917932,0xa68c3e,0xc29e49,0xe7c468]
const cream=[0xbaa07e,0xd8c19b,0xf6e4c5,0xffefda]
const faces=[216,649,1085,1526,1958].map((mid,k)=>{
 const a=[]
 for(let j=0;j<29;j++)for(let i=-16;i<=16;i++){
  let p=4*(R(mid+10.65*i)+tex.width*R(199+11.52*j))
  if(tex.data[p+3]<128)continue
  let ink=tex.data.readUInt32BE(p)>>>8
  for(let [u,v,r] of [[[-9,6,2],[9,6,2]],[[-6,6,2],[11,6,1]],[[7,6,2]],[],[]][k]){
    const dx=i-u,dy=j-v
    if(A(dx)<=r&&A(dy)<=r)ink=A(dx)===A(dy)?0x241a13:0xeddcbf
  }
  a.push([i,j,ink])
 }
 const occupied=new Set(a.map(([i,j])=>100*j+i+40))
 return a.map(([i,j,c])=>[i,j,[1,-1,100,-100].some(d=>!occupied.has(j*100+i+40+d))?EDGE:c])
})
let img
function put(x,y,c){
 x=R(x);y=R(y)
 if(x<0||x>=W||y<0||y>=H)throw Error('out of bounds')
 img.data.writeUInt32BE(c*256+255,4*(y*W+x))
}
function blob(m,x,y,rx,ry,bias=0){
 for(let i=Math.ceil(x-rx);i<=x+rx;i++)for(let j=Math.ceil(y-ry);j<=y+ry;j++){
  let a=(i-x)/rx,b=(j-y)/ry,d=a*a+b*b
  if(d>1)continue
  let p=j*W+i,v=5-1.62*a-1.25*b-2.25*d+bias+.28*S(14*a+19*b)
  m.set(p,Math.max(m.get(p)??-10,v))
 }
}
function tube(m,x,y,u,v,X,Y,r,s,bias){
 for(let i=0;i<=36;i++){
  const f=i/36,t=1-f,rad=t*r+f*s
  blob(m,t*t*x+2*f*t*u+f*f*X,t*t*y+2*f*t*v+f*f*Y,rad,rad,bias-.65*f)
 }
}
function fill(m,sole=null){
 for(let [p,v] of m){
  let i=p%W,j=Math.floor(p/W)
  let border=[1,-1,W,-W].some(d=>!m.has(p+d))
  let c=olive[Math.min(8,Math.max(1,R(v)))]
  if(sole&&sole(i,j))c=cream[Math.max(0,Math.min(3,R(v*.58)))]
  put(i,j,border?EDGE:c)
 }
}
function chain(x,y,sway){
 const metal=[0x3b2d21,0x918476,0xe4ded2,0xfff9da]
 const m=new Map()
 blob(m,x,y,2.2,2.7,.7);fill(m)
 for(let j=1;j<=8;j++){
  let i=x+sway*j/8
  put(i-1,y+j,metal[0]);put(i+1,y+j,metal[0]);put(i,y+j,metal[j%2?2:1])
  if(j%3===0)put(i+1,y+j,metal[2])
 }
 for(let j=-3;j<=3;j++)for(let i=-3;i<=3;i++){
  let d=i*i+j*j
  if(d>=3&&d<=11)put(x+sway+i,y+11+j,metal[d>=8?0:i+j<0?3:1])
 }
}
function make(n,mode,j){
 img=new PNG({width:W,height:H})
 const k=Math.min(n,8-n),sign=n>4?-1:1,si=S(n*PI/4),co=C(n*PI/4)
 const idle=mode==='idle',run=mode==='run',t=j/12,p=t*2*PI
 const shift=S(p-.45)*(idle?.85:run?1.85:1.4)
 const bob=idle?.88*S(p):run?-1.3+2.35*C(2*p-PI/3):1.45*S(2*p)
 const bx=48+R(shift*co),by=R(bob)
 const hx=bx+R(si*(run?5:idle?1:2.5)),hy=14+by
 const parts=[-1,1].map(side=>{
  const z=-side*si,far=z<-.1,q=(t+(side>0?.5:0))%1,st=run?1/3:.5
  const air=(q-st)/(1-st),reach=idle?0:(run?13.33:8)*(q<st?1-2*q/st:-C(PI*air))
  const rise=idle||air<=0?0:S(PI*air)*(run?10:5.5)
  const swing=idle?.09*S(p+side*.6):C(2*PI*(q-.05))
  return {z,far,leg(){
    let x=bx+side*4*co,y=62+by
    let X=48+side*7.65*co+reach*si,Y=92+z*1.45+reach*co*.23-rise
    let m=new Map(),shade=far?-1.3:0
    let knee=si*(1.6+rise*.96+(run?3:0))+co*side*1.1
    tube(m,x,y,(x+X)*.5+knee,(y+Y)*.5-1.3,X,Y,3.45,3.95,shade)
    const toe=X+si*3+co*side*.8,foot=Y+1.5
    blob(m,toe,foot,8+A(si)*1.1,5.35,shade)
    for(let l=-1;l<=1;l++)blob(m,toe+4.35*l+si*1.1,foot+1-.7*A(l),3.5,4.5,shade+.23)
    fill(m,(i,j)=>j>=foot+.68+1.05*C((i-toe)*1.28)-.75*si*(i-toe)/6-(co>0&&reach>4?1:0))
  },arm(){
    let x=bx+side*7.4*co+si*(run?3:0),y=44+by+z*.9
    let dx=si*(1.3-(run?19:13)*swing)+side*co*(6+1.4*C(p+.6))
    let X=x+dx,Y=y+Math.sqrt(Math.max(70,26*26-dx*dx))-(idle?0:(run?7:3)*swing*co)-2.5*A(swing)
    let m=new Map(),shade=far?-1.35:.1
    tube(m,x,y,(x+X)*.5-si*(run?8:3.2)+side*co*1.3,(y+Y)*.5+2,X,Y,3.28,3.45,shade)
    blob(m,X,Y,4.85,4.75,shade)
    for(let a of [-1,1])blob(m,X+a*2.15+dx*.065,Y+2-a*dx*.064,2.9,3.45,shade-.18)
    fill(m)
  }}
 }).sort((a,b)=>a.z-b.z)
 for(let a of parts)a.leg()
 for(let a of parts)if(a.far||k===4)a.arm()
 const body=new Map()
 for(let i=0;i<=14;i++){
  let f=i/14,r=6.6+2.65*S(f*1.84),x=bx+si*(run?3.1:.7)*(1-f)
  blob(body,x,42+by+f*16.3,r,r, i<7?-.75:.05)
 }
 fill(body)
 for(let a of parts)if(!a.far&&k!==4)a.arm()
 for(let [x,y,c] of faces[k])put(hx+sign*x,hy+y,c)
 if(k>=2)chain(hx-sign*[0,0,14,6,0][k],hy+(k===4?13:15),R((idle?1.3:run?3.3:2)*S(p-.7)*co-si*(run?4:idle?1:2)))
 return img
}
module.exports={make,W,H}
