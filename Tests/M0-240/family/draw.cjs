// Quinchin. Rasterize each articulated pose on a fixed 64px grid.
const path=require('path'),fs=require('fs'),z=require('zlib'),assert=require('assert')
const dir=path.resolve(__dirname,'../../../Game/features/M0-240/family')
const round=Math.round, W=640,H=64*4*13,data=new Uint32Array(W*H)
const pal=s=>s.split(' ')
const K='392438',white='fffbe8',pink='f28372'
const ivory=pal('ad8082 d8b4a6 ffe8c9 fff6df fffff7')
const gold=pal('bf592f e99532 ffd45b ffe78c ffface')
const red=pal('963553 ce434e f56866 ff9380 ffb598')
const teal=pal('245060 368674 75bf79 b5e481 eaf5b7')
const brown=pal('572633 873931 ae532b ca723c e99a58')
const sand=pal('76373a 9d5140 cc8051 eba468 ffc785')
const blue=pal('44608d 5497b1 80cfd6 a7e8df d8fff0')
const orange=pal('973049 d44722 fc731e ff9c32 ffcc59')
const olive=pal('4d3934 725730 979039 b8b453 e1d67a')
const iron=pal('3b3443 594958 91899d c3c2cd f7f0ec')
function draw(id,d,f) {
 let back=d===2, side=d%2,flip=d===3?-1:1,walk=f>=2,blink=f===1,
     theta=(f-2)*Math.PI/4,step=walk?round(3*Math.sin(theta)):0,
     rise=walk?round(Math.abs(Math.sin(theta))*2):0, lift=0
 const px=(x,y,c)=>{
    let xx=32+flip*round(x),yy=58+round(y)-lift
    assert(xx>=1&&xx<63&&yy>=1&&yy<63,[id,d,f,x,y])
    data[(id*4+d)*64*W+yy*W+64*f+xx]=parseInt(c+'ff',16)>>>0
 }
 function rect(x,y,w,h,c){for(let i=0;i<h;i++)for(let j=0;j<w;j++)px(x+j,y+i,c)}
 function line(x,y,X,Y,c=K,r=1){
   let n=Math.max(Math.abs(X-x),Math.abs(Y-y),1)
   for(let i=0;i<=n;i++)rect(x+(X-x)*i/n,y+(Y-y)*i/n,r,r,c)
 }
 function dot(x,y,w,h,c){
   for(let j=-h;j<=h;j++)for(let i=-w;i<=w;i++)if((i/(w+.35))**2+(j/(h+.35))**2<=1)px(x+i,y+j,c)
 }
 // Light from above left, hand-placed color ramps and a soft reflected rim.
 function puff(x,y,w,h,p,skew=0,cap=-h,tilt=0){
   function inside(i,j){return j>=cap&&j<=h&&((i-tilt*j)/((w+.35)*(1+skew*j/h)))**2+(j/(h+.35))**2<=1}
   for(let j=cap;j<=h;j++)for(let i=-w-h;i<=w+h;i++){
     if(!inside(i,j))continue
     let u=(i-tilt*j)/(w*(1+skew*j/h)),v=j/h
     let m=.5*u*flip+v+.38*(u*u+v*v)
     let edge=!inside(i+1,j)||!inside(i-1,j)||!inside(i,j+1)||!inside(i,j-1)
     let a=m>1.17?0:m>.77?1:m>-.25?2:m>-.54?3:4
     px(x+i,y+j,edge?K:p[a])
   }
 }
 const pair=fn=>{for(let s of [-1,1])fn(s)}
 const front=fn=>{if(!back)for(let s of (side?[1]:[-1,1]))fn(s)}
 function eye(x,y,c=K){if(blink)line(x-1,y,x+1,y,c);else {dot(x,y,1,2,c);px(x,y-1,white)}}
 function smile(x,y,r=2){line(x-r,y,x-r+1,y+1);line(x-r+1,y+1,x+r-1,y+1);line(x+r-1,y+1,x+r,y)}
 function cheek(x,y,c=pink){dot(x,y,2,1,c);rect(x-1,y,1,1,'ffcab0')}
 function feet(x,y,p,w=3,h=2,long=false){
   pair(s=>{
     let u=s*(side?Math.floor(x*.65)+step:x),v=y-(side?Math.max(0,-s*step):Math.max(0,s*step))
     if(long){let hip=id===3?s*3:s*x;line(hip,-12-rise,u,v,K,3);line(hip+1,-12-rise,u+1,v,id===3?olive[2]:brown[2])}
     puff(u,v,w,h,p)
   })
   lift=rise
 }
 const paw=(x,y,p)=>puff(x,y,3,4,p)
 function ear(x,y,p){puff(x,y,5,5,p);if(!back)dot(x,y+1,3,3,p[0])}
 const nose=(x,y)=>{dot(x,y,2,1,K);px(x-1,y-1,'946369')}
 const fwd=side?1:0
 switch(id){
 case 0: { // Lê
   feet(6,-2,brown,4,2,true)
   if(!side)pair(s=>puff(15*s,-10+s*step,2,5,brown,0,-5,-s*.38))
   puff(0,-23,side?13:15,19,gold,.36)
   if(side)puff(-6,-12+step,2,5,brown)
   line(0,-41,2,-46,K,3);line(1,-41,3,-46,brown[3])
   puff(-3,-45,4,3,teal,0,-3,0.9)
   line(-5,-46,-1,-44,teal[1])
   if(!back){
     let x=side?9:0
     for(let [i,j] of [[-2,-35],[2,-33],[-1,-31]])dot(x+i,j,1,1,gold[1])
     front(s=>{let a=side?7:s*6
       cheek(side?5:s*9,-17)
       if(blink)line(a-2,-20,a+2,-20)
       else{line(a-2,-20,a-1,-22);line(a-1,-22,a+1,-22);line(a+1,-22,a+2,-20);px(a-3*s,-22,K)}
     })
     smile(side?11:0,-17,side?1:3)
   }
   break
 }
 case 1:{ // Dưa Hấu
   feet(7,-3,ivory,4,3,true)
   puff(0,-29,side?10:23,21,teal,0,-3)
   if(!back&&!side){
     dot(0,-28,1,1,red[2])
     for(let j=0;j<=16;j++){
       let r=round(20*Math.sqrt(1-(j/16)**2))
       for(let i=-r;i<=r;i++)px(i,j-30,j<2?red[3]:j>11?red[1]:red[2])
     }
     for(let i of [-1,1]){eye(i*5,-25);cheek(i*8,-23);dot(i*12,-21,1,1,K);rect(i*5,-19,1,2,K)}
     smile(-1,-23,1);smile(1,-23,1)
   }else{
     for(let i of (side?[-4,0,4]:[-15,-8,0,8,15]))line(i,-30,i*.6,-12-Math.abs(i)*.36,teal[1],2)
     if(side){line(8,-29,7,-21,red[2],2);line(7,-21,5,-16,red[3])}
   }
   break
 }
 case 2:{ // Gấu Chuối
   lift=walk?round(1.5*Math.sin(theta)):0
   puff(-1,-23,side?12:11,22,gold,-.07,-22,-.15)
   puff(2,-45,3,3,sand)
   line(-4,-3,-3,-2,brown[0],2)
   if(!back){
     let x=side?6:0
     for(let s of [-1,1])puff(x+s*6,-34,3,3,sand)
     puff(x,-28,9,9,sand)
     dot(x+fwd*3,-26,4,3,ivory[2])
     for(let s of [-1,1]){
       let a=x+fwd*3+s*(side?3:5)
       if(!side||s===-1) {line(a-1,-29,a+1,-29);if(!blink)px(a+1,-30,K);dot(a,-27,1,1,pink)}
       puff(x+s*5,-19,2,2,sand)
     }
     nose(x+fwd*3,-27);line(x+fwd*3,-26,x+fwd*3,-24)
   }
   line(-7,-13,-3,-12,gold[1]);line(0,-10,5,-14,gold[1]);break
 }
 case 3:{ // Cóc
   feet(9,-2,olive,4,2,true)
   pair(s=>{let a=s*(side?7:16),b=-19+s*step*2
     line(s*4,-22,a,b,K,4);line(s*4,-21,a,b+1,olive[2],2)
     puff(a+1,b,3,3,olive);for(let j=-1;j<=1;j++)dot(a+1+j*2,b-3+Math.abs(j),1,1,olive[1])
   })
   puff(0,-18,7,12,olive)
   puff(0,-30,9,10,olive)
   front(s=>{let a=side?6:s*6;puff(a,-35,5,6,ivory);if(blink)line(a-2,-35,a+2,-35);else{line(a-2,-37,a+1,-34);line(a+2,-37,a-1,-34);line(a,-36,a,-33)}})
   if(!back){smile(side?6:0,-27);puff(side?6:0,-19,2,3,iron)}
   break
 }
 case 4:{ // Hổ Phú Quốc
   feet(6,-3,ivory,4,3)
   if(side||back){line(-6,-8,-13,-12,K,4);dot(-12,-12,2,2,ivory[2]);line(-13,-12,-15,-17,ivory[2],2)}
   puff(0,-13,9,10,ivory)
   rect(-7,-16,15,7,sand[1]);rect(-7,-13,15,3,brown[0])
   if(!back){rect(fwd*5-3,-14,7,5,white);rect(fwd*5-1,-13,3,3,brown[1])}
   pair(s=>paw(s*(side?6:9),-14+s*step,ivory))
   pair(s=>ear(s*9,-35,ivory))
   puff(0,-27,13,11,ivory)
   pair(s=>{line(11*s,-29,8*s,-28,iron[1]);line(12*s,-26,9*s,-25,iron[1])})
   if(!back){
     let x=fwd*8
     front(s=>{let a=side?5:s*6;eye(a,-28);line(a-2*s,-30,a+s,-32,brown[0])})
     dot(x,-24,5,4,white);dot(x,-26,2,1,pink);line(x,-25,x,-23);smile(x,-23,1)
   }else line(0,-34,0,-30,iron[1],2)
   puff(0,-37,9,4,teal);rect(-6,-39,13,2,gold[2])
   pair(s=>puff(s*10,-40,3,5,gold,0,-5,-s*.55));break
 }
 case 5:case 8:{
   const small=id===8,r=small?11:15,y=small?-20:-26
   feet(small?4:6,-2,ivory,3,2)
   if(small&&walk)lift+=rise
   puff(0,small?-9:-12,small?8:11,small?8:11,ivory)
   if(back||side)puff(side?-9:0,-7,3,3,ivory)
   pair(s=>paw(s*(side?6:r-3),y/2+step*s,ivory))
   pair(s=>puff(s*(side?4:r-6),y-r+2,small?3:4,small?7:9,ivory,0,small?-7:-9,small?-s*.27:-s*.12))
   puff(0,y,side?r-2:r,r-3,ivory)
   if(!back){
     let x=side?r-6:0
     front(s=>{let a=side?x-2:s*(small?4:5);eye(a,y-3);if(small)cheek(a+s*2,y)})
     rect(x-1,y-1,3,1,K)
     for(let i=0;i<(small?5:7);i++)line(x-4+round(i*.6),y+1+i,x+4-round(i*.6),y+1+i,K)
     rect(x-3,y+2,7,1,white)
     if(small)rect(x-1,y+4,3,1,pink)
   }break
 }
 case 6:{ // Pochita
   feet(8,-4,orange,4,4)
   if(side||back){
     line(-11,-13,-20,-17,brown[0],3);line(-11,-13,-19,-17,orange[2],2)
     line(-20,-17,-22,-12,K,2);puff(-22,-12,2,2,iron)
   }
   line(-7,-24,-7,-34,K,4);line(5,-34,5,-24,K,4);line(-7,-35,6,-35,K,4)
   line(-6,-34,6,-34,brown[2],2)
   puff(0,-15,side?17:14,13,orange)
   if(!back){
     let x=side?13:0
     front(s=>{let a=side?8:s*9;dot(a,-18,3,3,white);if(!blink)dot(a,-18,2,2,K);else line(a-2,-18,a+2,-18);px(a-1,-19,white)})
     if(side){
       line(12,-23,15,-31,K,3);line(15,-31,22,-30,K,3);line(22,-30,24,-23,K,3)
       line(24,-23,17,-18,K,3);line(18,-19,14,-23,iron[2],3)
       for(let j=0;j<6;j++)line(15+j,-29,15+j,-22,iron[2],2)
       for(let [a,b] of [[13,-30],[16,-33],[21,-32],[25,-29],[26,-24],[23,-20]])rect(a,b,2,2,iron[0])
     }else{puff(0,-24,2,9,iron);line(0,-31,0,-19,iron[0])}
     smile(x,-12,3);rect(x-2,-11,5,2,K);rect(x-1,-10,3,1,pink);px(x-2,-11,white)
   }else{line(-2,-13,2,-13,brown[1]);puff(0,-12,2,2,orange)}
   break
 }
 case 7:{ // Dudu
   feet(6,-3,blue,5,3)
   if(back||side){puff(-10,-10,6,10,blue,0,-10,-.33);dot(-12,-6,4,4,ivory[2])}
   puff(0,-13,11,11,blue)
   if(!back)dot(fwd*6,-12,6,6,ivory[3])
   pair(s=>paw((side?5:11)*s,-15+s*step,blue))
   pair(s=>{puff(10*s,-34,5,6,blue);if(!back)dot(10*s,-34,3,3,ivory[2])})
   puff(0,-26,15,12,blue)
   if(!back){
     let x=side?10:0
     front(s=>{let a=side?7:s*4;eye(a,-29,'21557c');dot(side?4:s*9,-24,4,4,ivory[3]);line(a,-32,a+s,-33,'458ea7')})
     dot(x,-25,3,2,'21557c');dot(x,-24,2,1,blue[2]);smile(x,-22,1)
   }break
 }
 case 9:{ // Chupachup has a single tucked tail. No feet.
   lift=walk?round(2*Math.sin(theta)):0
   if(!back)puff(side?-14:0,-4,5,3,brown)
   pair(s=>ear((side?9:12)*s,-34,brown))
   puff(0,-20,side?16:19,17,brown,.15)
   if(back){puff(0,-6,5,4,brown);break}
   front(s=>{let a=side?8:s*5;eye(a,-27);dot(side?5:s*9,-23,2,2,'f17921');dot(side?5:s*9,-23,1,1,'ffb83c')})
   let x=side?13:0
   nose(x,-26);smile(x,-24)
   let bx=side?12:0
   for(let n=3;n>=1;n--)for(let i=0;i<8;i++){
      let t=Math.PI*i/4
      dot(round(bx+Math.sin(t)*(side?1:3)),round(-14+Math.cos(t)*3),n,n,[0,gold[3],white,red[1]][n])
   }
   dot(bx,-14,side?1:3,3,gold[3])
   if(!side)for(let j of [-16,-13]){line(-2,j,0,j,red[1]);px(-2,j+1,red[1]);px(-1,j+2,red[1]);line(2,j,3,j+1,red[1])}
   break
 }
 case 10:case 11:case 12:{
   let big=id===11,c2=id===12,r=big?14:c2?10:9,y=big?-19:-12,p=big?sand:c2?pal('874331 b76837 e69854 ffbf71 ffe7a1'):brown
   feet(big?8:6,-2,p,3,2)
   if(!big){
      let a=side?-9:0
      line(a,y-r,a,y-r-6,K,3);line(a+1,y-r,a+1,y-r-6,p[3])
      for(let i=0;i<24;i++){let t=i*Math.PI/12;px(a+1+3*Math.sin(t),y-r-8+3*Math.cos(t),i<10?iron[1]:iron[3])}
   }
   pair(s=>puff((r-3)*s,y-r+1,big?3:2,big?3:2,brown))
   puff(0,y,r,big?17:10,p,.08)
   pair(s=>puff(s*(side?4:r-1),y+4+s*step*(c2?1:.5),big?3:2,big?5:3,p))
   if(!back){
     let x=side?r-2:0
     front(s=>{let a=side?r-5:s*(r-4)
       if(!big&&!c2||blink)line(a-1,y-5,a+1,y-5)
       else if(c2)eye(a,y-5)
       else{line(a-1,y-7,a,y-8);line(a,y-8,a+1,y-7)}
     })
     puff(x,y-2,big?8:5,big?6:4,[K,brown[0],brown[1],brown[2],brown[2]])
     nose(x+2*fwd,y-4);line(x+2*fwd,y-4,x+2*fwd,y)
     if(big){
       let a=x+3
       puff(a,y,4,6,pal('21538b 148cb9 32c9ee 7beafe d8fffc'),.32)
       rect(a-1,y-2,1,3,white)
     }else if(c2&&!side){
       rect(-4,-8,9,4,'294842')
       for(let [a,b] of [[-2,-8],[-1,-8],[-3,-7],[-3,-6],[-2,-5],[-1,-5],[1,-8],[2,-8],[3,-7],[2,-6],[1,-5],[2,-5],[3,-5]])px(a,b,white)
     }
   }else if(big)puff(0,-6,3,3,p)
   break
 }
 }
}
for(let id=0;id<13;id++)for(let d=0;d<4;d++)for(let f=0;f<10;f++)draw(id,d,f)
save('family')

function save(name){
 const chunk=(tag,p)=>{const v=Buffer.alloc(p.length+12);v.writeUInt32BE(p.length);v.write(tag,4);p.copy(v,8);let a=~0;for(const b of v.subarray(4,-4)){a^=b;for(let j=0;j<8;j++)a=a&1?(a>>>1)^0xedb88320:a>>>1}v.writeUInt32BE((~a)>>>0,v.length-4);return v};
 let hdr=Buffer.alloc(13);hdr.writeUInt32BE(W);hdr.writeUInt32BE(H,4);hdr[8]=8;hdr[9]=6;
 let bytes=Buffer.alloc((W*4+1)*H);data.forEach((c,i)=>bytes.writeUInt32BE(c,i*4+Math.floor(i/W)+1));
 fs.writeFileSync(path.join(dir,name+'.png'),Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',hdr),chunk('IDAT',z.deflateSync(bytes)),chunk('IEND',Buffer.alloc(0))]))

}

