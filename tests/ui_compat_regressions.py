"""Staged OverTonight UI compatibility tests; no Roblox runtime is simulated."""
import os
import pathlib
import re
import shutil
import subprocess
import tempfile

root = pathlib.Path(__file__).resolve().parents[1]
source = (root / 'ui/compat.lua').read_text()
ui = (root / 'ui/overtonight_v2.lua').read_text()
luau = os.environ.get('LUAU') or shutil.which('luau')
if not luau:
    raise SystemExit('Set LUAU to a Luau interpreter executable')

assert '---------------------------------------------------------------- demo menu' not in ui
assert 'math.min(math.max(#items * 20, 20), 200)' in ui
assert 'generation == searchGeneration' in ui
assert 'GlowOn = false' in ui
assert 'not Lib._binding and not UIS:GetFocusedTextBox()' in ui
original = (root / 'gamesense_combined.lua').read_text().split('local Combat = Window:CreateTab', 1)[1]
migrated = (root / 'gamesense_overtonight_test.lua').read_text().split('local Combat = Window:CreateTab', 1)[1]
old_flags = set(re.findall(r'Flag\s*=\s*["\']([^"\']+)["\']', original))
new_flags = set(re.findall(r'Flag\s*=\s*["\']([^"\']+)["\']', migrated))
assert old_flags <= new_flags, sorted(old_flags - new_flags)
assert 'Library.UI.Faded = not native._menuOpen' in (root / 'gamesense_overtonight_test.lua').read_text()
assert 'self.NewUI:Destroy()' in migrated

prelude = '''
local function typeof(v) return type(v)=='table' and v.kind or type(v) end
local Color3={fromHSV=function(h,s,v) return {kind='Color3',h=h,s=s,v=v} end}
local Enum={KeyCode={J={Name='J'},K={Name='K'}},UserInputType={}}
local native={_set={}}; local legacy={Flags={}}; local controls={}
local group={}
local function widget(name,opts)
 local w={Value=opts.Value, Alpha=1}; function w:Set(v,silent,alpha) self.Value=v; if alpha then self.Alpha=alpha end; if not silent and opts.Callback then opts.Callback(v,alpha) end end; controls[name]=w; return w
end
function group:Toggle(n,o) return widget(n,o) end
function group:Slider(n,o) return widget(n,o) end
function group:Dropdown(n,items,o) local w=widget(n,o); w.items=items; return w end
function group:Textbox(n,o) local w=widget(n,o); function w:Set(v) self.Value=v end; return w end
function group:ColorPicker(n,default,o) o.Value=default; return widget(n,o) end
function group:Keybind(n,default,o) native._set[o.Flag]=function(v) o.Callback(v) end end
function group:Label() end
function group:Button(n,cb) controls[n]=cb end
'''
post = '''
local bridge=factory(native,legacy); local section=bridge.section(group); local values={}
local t=section:Toggle({Name='Toggle',Flag='toggle',Default=true,Callback=function(v) table.insert(values,v) end})
assert(t:Get()==true and #values==1 and values[1]); t:Set(true); assert(#values==1); t:Set(false); assert(not t:Get() and #values==2 and t.ConfigType=='toggle')
local n=section:Slider({Name='Slider',Flag='slider',Default=2,Decimal=.1,Callback=function(v) values.slider=v end}); n:Set(3.5); assert(n:Get()==3.5 and values.slider==3.5)
local d=section:Dropdown({Name='Config',Flag='config',Content={},Default='Select config',Callback=function(v) values.config=v end}); d:SetValues({'one','two'}); d:Set('one'); assert(d:Get()=='one' and values.config=='one'); d:RemoveValue('one'); assert(d:Get()=='Select'); d:Set('missing'); assert(d:Get()=='Select')
local m=section:MultiBox({Name='Items',Flag='items',Content={},Default={},Dynamic=true,Callback=function(v) values.items=v end}); m:Set({'not loaded'}); m:AddValue('not loaded'); assert(m:Get()[1]=='not loaded' and values.items[1]=='not loaded')
local list=section:List({Flag='player'}); list:AddValue('P'); list:Set('P'); assert(list:Get()=='P'); list:RemoveValue('P'); assert(list:Get()=='Select')
local text=section:TextBox({Name='Text',Flag='text',Default='x',Callback=function(v) values.text=v end}); text:Set('hello'); assert(text:Get()=='hello' and values.text=='hello')
local label=section:Label({Message='Color'}); local c=label:ColorPicker({Flag='col',Default=Color3.fromHSV(0,1,1),Callback=function(v) values.color=v end}); c:Set({.1,.2,.3,.4}); assert(c:Get().Transparency==.4 and values.color.h==.1)
local key=label:Keybind({Flag='key',Default=Enum.KeyCode.J,Callback=function(v) values.key=v end}); key:Set('K'); assert(key:Get()=='K' and values.key==Enum.KeyCode.K)
print('PASS staged UI adapter control semantics')
'''
with tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False) as f:
    f.write(prelude + '\nlocal factory = (function()\n' + source + '\nend)()\n' + post)
    path = f.name
try:
    subprocess.run([luau, path], check=True)
finally:
    os.unlink(path)
print('PASS staged UI source checks')
