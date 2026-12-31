const fs=require("fs"),path=require("path")
const {modes,dirs,W,H}=require("./bake.cjs")
const refs=[],regions=[],anims=[]
for(let [mode,[cols,fps]] of Object.entries(modes)){
 let idx=refs.length+1
 refs.push(`[ext_resource type="Texture2D" path="res://Capy/${mode}.png" id="${idx}"]`)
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
fs.writeFileSync(path.join(__dirname,"../Capy/frames.tres"),`[gd_resource type="SpriteFrames" load_steps=${refs.length+regions.length+1} format=3]

${refs.join('\n')}

${regions.join('\n\n')}

[resource]
animations = [${anims.join(',\n')}]
`)
