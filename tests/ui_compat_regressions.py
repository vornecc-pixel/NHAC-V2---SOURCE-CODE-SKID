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
assert 'GlowOn = false' in ui and 'Animated = true' in ui
assert 'local n = Lib.InputName(i)' in ui
assert 'if not open or Lib._binding or UIS:GetFocusedTextBox() then return end' in ui
assert 'self._fxAccum < 1 / 30' in ui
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
function group:Keybind(n,default,o) local w={default=default,options=o}; function w:SetMode(v) self.mode=v; if o.OnMode then o.OnMode(v) end end; controls[n]=w; native._set[o.Flag]=function(v) o.Callback(v) end; return w end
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
local hk=section:Dropdown({Name='Rapid fire key',Flag='feature_key_gun_rapid',Content={'None','J','K'},Default='None',Callback=function(v) values.hotkey=v end}); assert(hk:Get()=='None' and values.hotkey=='None' and not controls['Rapid fire key'].options.KeyboardOnly and controls['Rapid fire key'].default=='')
controls['Rapid fire key'].options.Callback('J'); assert(hk:Get()=='J' and values.hotkey=='J'); hk:Set('K'); assert(hk:Get()=='K' and values.hotkey=='K'); hk:Set('not-a-key'); assert(hk:Get()=='K'); hk:Set('None'); assert(hk:Get()=='None' and values.hotkey=='None')
local mode=section:Dropdown({Name='Rapid fire key mode',Flag='feature_key_mode_gun_rapid',Content={'Toggle','Hold'},Default='Toggle',Callback=function(v) values.mode=v end}); assert(mode:Get()=='Toggle' and not controls['Rapid fire key mode']); mode:Set('Hold'); assert(values.mode=='Hold'); controls['Rapid fire key'].options.OnMode('Always'); assert(mode:Get()=='Always on' and values.mode=='Always on'); hk:Set('MB4'); assert(hk:Get()=='MB4' and values.hotkey=='MB4')
local groups={}; local fakeWindow={Tab=function(_,name) return {Group=function(_,title) table.insert(groups,{name,title}); return group end} end}
local w=bridge.window(fakeWindow); local combat=w:CreateTab({Name='Combat'}); local players=w:CreateTab({Name='Players'}); local visual=w:CreateTab({Name='Visuals'}); local misc=w:CreateTab({Name='Misc'}); local settings=w:CreateTab({Name='Settings'}); w:CreateTab({Name='Configs'})
misc:Section({Name='Movement'}); assert(groups[#groups][1]=='Player Exploits'); players:Section({Name='Inventory viewer'}); assert(groups[#groups][1]=='ESP'); players:Section({Name='Inventory sorting'}); assert(groups[#groups][1]=='Misc'); visual:Section({Name='World'}); assert(groups[#groups][1]=='Misc')
local routed=settings:Section({Name='Feature hotkeys'}); routed:Dropdown({Name='Fly key',Flag='feature_key_fly',Default='None'}); assert(groups[#groups][1]=='Player Exploits'); routed:Dropdown({Name='Aim key',Flag='feature_key_aim_enabled',Default='None'}); assert(groups[#groups][1]=='Combat'); routed:Dropdown({Name='ESP key',Flag='feature_key_esp',Default='None'}); assert(groups[#groups][1]=='ESP'); routed:Dropdown({Name='Pickup key',Flag='feature_key_pickup_aura',Default='None'}); assert(groups[#groups][1]=='Misc')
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

keybind_source = ui[ui.index('-- Side-button events depend'): ui.index('local function pushRecent', ui.index('function Lib._keybind('))]
prelude_keybind = '''
local function signal()
 local s={listeners={}}; function s:Connect(fn) local conn={connected=true}; function conn:Disconnect() self.connected=false end; table.insert(self.listeners,{conn,fn}); return conn end
 function s:fire(v) for _,e in ipairs(self.listeners) do if e[1].connected then e[2](v) end end end; return s
end
local keys={}; local Lib={_keys={},Flags={},_set={},Modes={'Toggle','Hold','Always'}}
local UIS={InputBegan=signal()}; local task={defer=function(fn) fn() end}; local Enum={AutomaticSize={X='X'},KeyCode={Escape={Name='Escape'},Unknown={Name='Unknown'}},UserInputType={Keyboard={Name='Keyboard'},MouseButton1={Name='MouseButton1'},MouseButton2={Name='MouseButton2'},MouseButton3={Name='MouseButton3'}}}
local UDim2={fromOffset=function() return {} end,new=function() return {} end}; local function T() return {Accent='accent',Dim='dim'} end
local function new(_,props) local obj=props; obj.MouseButton1Click=signal(); obj.MouseButton2Click=signal(); table.insert(keys,obj); return obj end
function Lib:_popup(_,_,build) build({},function() end) end
local function style() end; local function tip() end
'''
post_keybind = '''
local changed={}; Lib._keybind({},'', 'a',function(v) table.insert(changed,{'a',v}) end,{hidden=true,keyboardOnly=true})
Lib._keybind({},'', 'b',function(v) table.insert(changed,{'b',v}) end,{hidden=true,keyboardOnly=true})
keys[1].MouseButton1Click:fire(); assert(Lib._binding and keys[1].Text=='[...]')
UIS.InputBegan:fire({UserInputType=Enum.UserInputType.MouseButton1}); assert(#changed==0 and Lib._binding)
UIS.InputBegan:fire({UserInputType=Enum.UserInputType.Keyboard,KeyCode=Enum.KeyCode.Unknown}); assert(#changed==0)
keys[2].MouseButton1Click:fire(); assert(keys[1].Text=='[none]' and keys[2].Text=='[...]')
UIS.InputBegan:fire({UserInputType=Enum.UserInputType.Keyboard,KeyCode={Name='F5'}}); assert(#changed==1 and changed[1][1]=='b' and changed[1][2]=='F5' and not Lib._binding and keys[2].Text=='[F5]')
keys[2].MouseButton1Click:fire(); UIS.InputBegan:fire({UserInputType=Enum.UserInputType.Keyboard,KeyCode=Enum.KeyCode.Escape}); assert(changed[2][2]=='' and keys[2].Text=='[none]')
keys[1].MouseButton1Click:fire(); Lib._capture.cancel(); UIS.InputBegan:fire({UserInputType=Enum.UserInputType.Keyboard,KeyCode={Name='J'}}); assert(#changed==2 and not Lib._binding)
local mode; Lib._keybind({},'', 'c',function(v) table.insert(changed,{'c',v}) end,{hidden=true,onMode=function(v) mode=v end}); keys[3].MouseButton2Click:fire(); keys[4].MouseButton1Click:fire(); assert(mode=='Always'); keys[3].MouseButton1Click:fire(); UIS.InputBegan:fire({UserInputType={Name='MouseButton4'},KeyCode={Name='Unknown'}}); assert(changed[3][2]=='MB4' and keys[3].Text:find('MB4'))
print('PASS native key capture, mouse input, mode selection and cancellation')
'''
with tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False) as f:
    f.write(prelude_keybind + '\n' + keybind_source + '\n' + post_keybind)
    path = f.name
try:
    subprocess.run([luau, path], check=True)
finally:
    os.unlink(path)
