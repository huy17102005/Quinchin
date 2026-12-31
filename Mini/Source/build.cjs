const fs=require("fs"),path=require("path"),{PNG}=require("pngjs")
const dirs=["s","se","e","ne","n","nw","w","sw"]
const modes={idle:[1,1],walk:[12,12],run:[12,20]}
for (const name of ["CapyC2","CapyMocKhoa"]) {
 const {make,W,H}=require("./"+name+"/rig.cjs")
 const target=path.join(__dirname,"../Kit/MiniCapy",name)
 fs.mkdirSync(target,{recursive:true})
 for(let [mode,[cols]] of Object.entries(modes)){
   const sheet=new PNG({width:W*cols,height:8*H})
   for(let n=0;n<8;n++)for(let i=0;i<cols;i++){
     const frame=make(n,mode,i)
     PNG.bitblt(frame,sheet,0,0,W,H,i*W,n*H)
   }
   fs.writeFileSync(path.join(target,mode+".png"),PNG.sync.write(sheet))
 }
const refs=[],regions=[],anims=[]
for(let [mode,[cols,fps]] of Object.entries(modes)){
 let idx=refs.length+1
 refs.push(`[ext_resource type="Texture2D" path="res://MiniCapy/${name}/${mode}.png" id="${idx}"]`)
 dirs.forEach((d,n)=>{
 let frames=[]
 for(let f=0;f<cols;f++){
 const id='F_'+mode+'_'+d+'_'+String(f).padStart(2,'0')
 regions.push(`[sub_resource type="AtlasTexture" id="${id}"]
atlas = ExtResource("${idx}")
region = Rect2(${W*f}, ${H*n}, ${W}, ${H})
filter_clip = true`)
 frames.push(`{"duration": 1.0, "texture": SubResource("${id}")}`)
 }
 anims.push(`{
"frames": [${frames.join(',\n')}],
"loop": true,
"name": &"${mode}_${d}",
"speed": ${fps}.0
}`)
 })
}
fs.writeFileSync(path.join(target,"frames.tres"),`[gd_resource type="SpriteFrames" load_steps=${refs.length+regions.length+1} format=3]

${refs.join('\n')}

${regions.join('\n\n')}

[resource]
animations = [${anims.join(',\n')}]
`)
}
