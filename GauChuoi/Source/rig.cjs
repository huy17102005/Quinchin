const fs=require('fs'),path=require('path'),{PNG}=require('pngjs')
const src=PNG.sync.read(fs.readFileSync(path.join(__dirname,'plush.png')))
const W=96,H=128,R=Math.round,S=Math.sin,C=Math.cos
// Five left-facing originals. Normalize to the same 95-pixel crown-to-tip height.
const centers=[215,612,1004,1383,1768], tops=[30,34,33,34,33], tips=[214,544,930,1316,1768]
const eyes=[[[144,313],[294,313]],[[468,310],[588,322]],[[890,315]],[],[]]
const toX=(k,x)=>R((x-centers[k])/7)
const toY=(k,y)=>R((y-tops[k])/((708-tops[k])/92)-.5)
function sample(k,x,y) {
 const cx=centers[k]+7*x, cy=R(tops[k]+(y+.5)*(708-tops[k])/92)
 let r=0,g=0,b=0,t=0
 for(let v=-3;v<=3;v++)for(let u=-3;u<=3;u++){
  const p=4*((cy+v)*src.width+cx+u),a=src.data
  if(a[p+3]<160)continue
  r+=a[p];g+=a[p+1];b+=a[p+2];t++
 }
 if(t<24)return 0
 const q=a=>Math.min(255,6*R(a/t/6))
 return q(r)*65536+q(g)*256+q(b)
}
function prepare(k){
 const raster=Array.from({length:92},(_,y)=>Array.from({length:55},(_,i)=>sample(k,i-27,y)))
 const layers=[]
 for(let y=0;y<92;y++)for(let x=-27;x<=27;x++){
  let rgb=raster[y][x+27]
  if(!rgb)continue
  const at=(u,v)=>raster[v]?.[u+27]
  if(!at(x-1,y)||!at(x+1,y)||!at(x,y-1)||!at(x,y+1))rgb=0x753e28
  // Sparse fleece flecks locked to material coordinates.
  let m=Math.imul((x+58)*967+y*234679,0x56843ad7)>>>0
  if(rgb!==0x753e28 && (rgb>>16)>180 && (m%17<2 || m%31===0)){
   const delta=m%31===0?10:-6
   rgb=[16,8,0].reduce((v,b)=>v*256+Math.min(255,((rgb>>b)&255)+delta),0)
  }
  layers.push([x,y,rgb])
 }
 return layers
}
const bases=centers.map((_,k)=>prepare(k))
function make(n,mode,j){
 const k=Math.min(n,8-n), flip=n>0&&n<4?-1:1
 const phase=j*Math.PI/6,theta=n*Math.PI/4
 const idle=mode==='idle',run=mode==='run'
 const bob=R((idle?2.1:run?2.8:2.45)*S(phase))
 const drift=R((idle?1.3:2)*C(phase)*C(theta))
 const lean=S(theta)*(idle?0:run?7:3.5)+(idle?1.7:2.5)*S(phase-.7)*C(theta)
 const bend=(idle?1.6:2.3)*C(phase-.35)
 const tile=new PNG({width:W,height:H})
 function shift(y){
  const pivot=y<30?y+7:y<=45?37:y-8
  return drift+R(lean*(1-pivot/65)+bend*Math.max(0,1-y/32)**2)
 }
 function ink(x,y,rgb){
  const u=48+flip*x+shift(y),v=14+bob+y
  tile.data.writeUInt32BE(rgb*256+255,4*(v*W+u))
 }
 for(const [x,y,rgb] of bases[k])ink(x,y,rgb)
 // A single soft brown end cap. Keep it attached as the banana tilts.
 const tip=toX(k,tips[k])
 ;['011111110','012333210','001222100','000111000'].forEach((line,i)=>{
  for(let a=0;a<line.length;a++)if(+line[a])ink(tip+a-4,91+i,[0,0x703d26,0xaa6034,0xd18b52][line[a]])
 })
 // Articulate the little forepaws just below the chin.
 if(k<=2){
  const paws=[[[ -10,54],[10,54]],[[-20,54],[-2,55]],[[-15,55]]][k]
  for(const [a,b] of paws){
   let drop=R((idle?0.7:1.45)*S(phase-.9+(a<-5?0:1.5)))
   const paw=['0011111100','0123333210','1234443321','1233333321','0123333210','0012222100','0001111000']
   for(let py=0;py<=6+drop;py++){
    const row=R(6*py/(6+drop)),line=paw[row]
    for(let col=0;col<line.length;col++){
     const c=+line[col]
     if(c)ink(a+col-5,b+py-2,[0,0x9c532e,0xd58b50,0xf1af6d,0xffcd8a][c])
    }
   }
  }
 }
 for(const [ex,ey] of eyes[k]){
  const x=toX(k,ex),y=toY(k,ey)
  const leftEdge=k===1&&ex<500
  for(let i=-2;i<=2;i++)for(let a=-2;a<=2;a++){
   let X=x+i,Y=y+a
   let offset=4*((14+bob+Y)*W+48+flip*X+shift(Y))
   if(tile.data[offset+3] && tile.data.readUIntBE(offset,3)!==0x753e28)ink(X,Y,0xefad71)
  }
  for(let i=-2;i<=2;i++)for(let a=0;a<3;a++){
   if(Math.abs(i)+Math.abs(a-1)>2||leftEdge&&i>0)continue
   ink(x+i,y+3+a,a===0?0xff9992:0xf6827f)
  }
  if(idle&&j===8){
   for(let i=-1;i<=1;i++)ink(x+i,y,0x321c18)
  }else{
   for(let i=-1;i<=1;i++)for(let a=-1;a<=1;a++)ink(x+i,y+a,i===-flip&&a===-1?0xffedca:0x321c18)
  }
 }
 return tile
}
module.exports={make,W,H}
