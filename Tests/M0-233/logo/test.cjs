// Usage: GODOT=/absolute/path/to/Godot node test.cjs [--render]
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const assert = require('node:assert/strict');
const {spawnSync} = require('node:child_process');
const engine = process.env.GODOT || 'godot';
const root = path.resolve(__dirname,'../../..');
const temp = fs.mkdtempSync(path.join(os.tmpdir(),'quinchin-logo-'));
const game = path.join(temp, 'Game');
let src=root;
for(const part of ['Game','features','M0-233','logo']){
  assert(fs.readdirSync(src).includes(part), 'Path case: '+part);
  src=path.join(src,part);
}
const target=path.join(game,'features/M0-233/logo');
fs.mkdirSync(target,{recursive:true});
for(const f of ['Logo.png','Logo.tscn']){
  assert(fs.readdirSync(src).includes(f),'Name case: '+f);
  fs.copyFileSync(path.join(src,f),path.join(target,f));
}
assert(fs.readFileSync(path.join(src,'Logo.tscn'),'utf8').includes('path="res://features/M0-233/logo/Logo.png"'));
const testDir=path.join(temp,'Tests/M0-233/logo');
fs.mkdirSync(testDir,{recursive:true});
fs.copyFileSync(path.join(__dirname,'draw.cjs'),path.join(testDir,'draw.cjs'));
require(path.join(testDir,'draw.cjs'));
const same=(a,b)=>assert(fs.readFileSync(a).equals(fs.readFileSync(b)), 'Stale output: '+a);
same(path.join(src,'Logo.png'),path.join(target,'Logo.png'));
for(const f of ['Palette.csv','Cloth.png','Wood.png','Light-1x.png','Dark-1x.png','Light-2x.png','Dark-2x.png']){
  same(path.join(__dirname,f),path.join(testDir,f));
  if(/^(Light|Dark)/.test(f))fs.copyFileSync(path.join(testDir,f),path.join(game,f));
}
fs.copyFileSync(path.join(__dirname,'check.gd'),path.join(game,'check.gd'));
console.log('PASS case and generated files',game);
let config='config_version=5\n[application]\nconfig/name="LogoCheck"\n[display]\nwindow/size/viewport_width=1280\nwindow/size/viewport_height=720\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n';
if(process.platform==='darwin'&&fs.existsSync('/etc/ssl/cert.pem'))
  config+='[network]\ntls/certificate_bundle_override="/etc/ssl/cert.pem"\n';
fs.writeFileSync(path.join(game,'project.godot'),config);
function run(args){
  const r=spawnSync(engine,args,{cwd:game,env:{...process.env,HOME:temp},encoding:'utf8',timeout:90000});
  if(r.error)throw r.error;
  if(r.stderr)console.error(r.stderr);
  console.log(r.stdout.split('\n').filter(l=>l.startsWith('PASS')||l.includes('Godot Engine')).join('\n'));
  assert.equal(r.status,0,'Godot failed: '+(r.signal||r.status));
  return r.stdout+r.stderr;
}
assert(/^4\.8\./.test(run(['--version'])));
const base=['--path',game,'--audio-driver','Dummy'];
const log=run([...base,'--headless','--import']);
// On sandboxed macOS the editor can lack access to the system keychain.
const errors=log.split('\n').filter(l=>l.includes('ERROR:'));
if(errors.length)assert(process.platform==='darwin' && errors.length===1 &&
  errors[0].includes('ret != noErr') && log.includes('get_system_ca_certificates'),log);
assert(fs.existsSync(path.join(target,'Logo.png.import')));
const render=process.argv.includes('--render');
const result=run([...base,...(render?['--rendering-method','gl_compatibility']:['--headless']),'--script','res://check.gd']);
assert(result.includes('PASS logo ') && !result.includes('ERROR:'));
