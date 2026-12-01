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
with tempfile.TemporaryDirectory() as directory:
    output = pathlib.Path(directory) / 'experimental.lua'
    subprocess.run(['python3', str(root / 'scripts/build_overtonight_test.py')], check=True, env={**os.environ, 'OVX_EXPERIMENTAL_OUTPUT': str(output)})
    generated = output.read_text()
migrated = generated.split('local Combat = Window:CreateTab', 1)[1]
old_flags = set(re.findall(r'Flag\s*=\s*["\']([^"\']+)["\']', original))
new_flags = set(re.findall(r'Flag\s*=\s*["\']([^"\']+)["\']', migrated))
assert old_flags <= new_flags, sorted(old_flags - new_flags)
assert 'Library.UI.Faded = not native._menuOpen' in generated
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
function group:Toggle(n,o) local w=widget(n,o); function w:AddKeybind(default,opts) local b={default=default,options=opts,owner=self}; function b:SetMode(v) self.mode=v; if opts.OnMode then opts.OnMode(v) end end; controls[n .. ' key']=b; native._set[opts.Flag]=function(v) opts.Callback(v) end; return b end; return w end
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
local rapid=section:Toggle({Name='Rapid fire',Flag='gun_rapid'}); local hk=section:Dropdown({Name='Rapid fire key',Flag='feature_key_gun_rapid',Content={'None','J','K'},Default='None',Callback=function(v) values.hotkey=v end}); assert(hk:Get()=='None' and values.hotkey=='None' and not controls['Rapid fire key'].options.KeyboardOnly and controls['Rapid fire key'].default=='' and controls['Rapid fire key'].owner==controls['Rapid fire'])
controls['Rapid fire key'].options.Callback('J'); assert(hk:Get()=='J' and values.hotkey=='J'); hk:Set('K'); assert(hk:Get()=='K' and values.hotkey=='K'); hk:Set('not-a-key'); assert(hk:Get()=='K'); hk:Set('None'); assert(hk:Get()=='None' and values.hotkey=='None')
local mode=section:Dropdown({Name='Rapid fire key mode',Flag='feature_key_mode_gun_rapid',Content={'Toggle','Hold'},Default='Toggle',Callback=function(v) values.mode=v end}); assert(mode:Get()=='Toggle' and not controls['Rapid fire key mode']); mode:Set('Hold'); assert(values.mode=='Hold'); controls['Rapid fire key'].options.OnMode('Always'); assert(mode:Get()=='Always on' and values.mode=='Always on'); hk:Set('MB4'); assert(hk:Get()=='MB4' and values.hotkey=='MB4')
local groups={}; local fakeWindow={Tab=function(_,name) return {Group=function(_,title) table.insert(groups,{name,title}); return group end} end}
local w=bridge.window(fakeWindow); local combat=w:CreateTab({Name='Combat'}); local players=w:CreateTab({Name='Players'}); local visual=w:CreateTab({Name='Visuals'}); local misc=w:CreateTab({Name='Misc'}); local settings=w:CreateTab({Name='Settings'}); w:CreateTab({Name='Configs'})
misc:Section({Name='Movement'}); assert(groups[#groups][1]=='Player Exploits'); players:Section({Name='Inventory viewer'}); assert(groups[#groups][1]=='ESP'); players:Section({Name='Inventory sorting'}); assert(groups[#groups][1]=='Misc'); visual:Section({Name='World'}); assert(groups[#groups][1]=='Misc')
local combatGroup=combat:Section({Name='Aim'}); combatGroup:Toggle({Name='Aim',Flag='aim_enabled'}); local movement=misc:Section({Name='Movement'}); movement:Toggle({Name='Speed',Flag='move_speed'}); movement:Toggle({Name='Bunnyhop',Flag='bunnyhop'}); local esp=visual:Section({Name='Player ESP'}); esp:Toggle({Name='ESP',Flag='esp'}); local pickup=misc:Section({Name='Item actions'}); pickup:Toggle({Name='Pickup',Flag='pickup_aura'})
local routed=settings:Section({Name='Feature hotkeys'}); local count=#groups; routed:Dropdown({Name='Speed key',Flag='feature_key_move_speed',Default='None'}); routed:Dropdown({Name='Bunnyhop key',Flag='feature_key_bunnyhop',Default='None'}); routed:Dropdown({Name='Aim key',Flag='feature_key_aim_enabled',Default='None'}); routed:Dropdown({Name='ESP key',Flag='feature_key_esp',Default='None'}); routed:Dropdown({Name='Pickup key',Flag='feature_key_pickup_aura',Default='None'}); assert(#groups==count and controls['Speed key'].owner==controls.Speed and controls['Bunnyhop key'].owner==controls.Bunnyhop and controls['Aim key'].owner==controls.Aim and controls['ESP key'].owner==controls.ESP and controls['Pickup key'].owner==controls.Pickup)
local missing=routed:Dropdown({Name='Missing key',Flag='feature_key_missing',Default='None'}); assert(#groups==count+1 and groups[#groups][2]=='Feature hotkeys' and missing:Get()=='None')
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
local mode; Lib._keybind({},'', 'c',function(v) table.insert(changed,{'c',v}) end,{hidden=true,onMode=function(v) mode=v end}); keys[3].MouseButton2Click:fire(); keys[4].MouseButton1Click:fire(); assert(mode=='Always'); keys[3].MouseButton1Click:fire(); UIS.InputBegan:fire({UserInputType={Name='MouseButton4'},KeyCode={Name='Unknown'}}); assert(changed[3][2]=='MB4' and keys[3].Text:find('MB4')); keys[3].MouseButton1Click:fire(); UIS.InputBegan:fire({UserInputType={Name='MouseButton5'},KeyCode={Name='Unknown'}}); assert(changed[4][2]=='MB5' and keys[3].Text:find('MB5')); keys[3].MouseButton1Click:fire(); UIS.InputBegan:fire({UserInputType={Name='XButton1'},KeyCode={Name='Unknown'}}); assert(changed[5][2]=='MB4' and keys[3].Text:find('MB4'))
print('PASS native key capture, mouse input, mode selection and cancellation')
'''
with tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False) as f:
    f.write(prelude_keybind + '\n' + keybind_source + '\n' + post_keybind)
    path = f.name
try:
    subprocess.run([luau, path], check=True)
finally:
    os.unlink(path)

# Exercise the actual toggle row construction without a Roblox GUI. In
# particular, the full-row button must no longer overlap the inline key.
toggle_source = ui[ui.index('\tfunction G:Toggle(text, o)'):ui.index('\n\tfunction G:Slider(text, o)', ui.index('\tfunction G:Toggle(text, o)'))]
toggle_prelude = '''
local function signal() local s={}; function s:Connect(fn) self.fn=fn end; function s:fire() if self.fn then self.fn() end end; return s end
local made={}; local function new(cls,props)
 local obj=props or {}; obj.ClassName=cls; obj.AbsoluteSize={X=0}; obj.MouseButton1Click=signal(); obj.MouseEnter=signal(); obj.MouseLeave=signal(); obj.changed=signal()
 function obj:GetPropertyChangedSignal() return self.changed end; table.insert(made,obj); return obj
end
local function row() return {} end; local function reg() end; local function af() end; local function skin() end; local function corner() end; local function bind(f) f() end
local function label(p) return new('TextLabel',p) end; local function tip() end; local function tw(o,_,p) for k,v in pairs(p) do o[k]=v end end
local UDim2={new=function(a,b,c,d) return {a=a,b=b,c=c,d=d} end,fromOffset=function(a,b) return {a=a,b=b} end,fromScale=function(a,b) return {a=a,b=b} end}; local Vector2={new=function() return {} end}; local UDim={new=function() return {} end}
local Enum={AutomaticSize={X='X'},TextTruncate={AtEnd='AtEnd'},TextXAlignment={Left='Left'},FillDirection={Horizontal='H'},HorizontalAlignment={Right='R'},VerticalAlignment={Center='C'},ApplyStrokeMode={Border='Border'}}
local ColorSequence={new=function() return {} end}; local WHITE={}; local function T() return {Accent='accent',Accent2='accent2',Accent3='accent3',Line2='line'} end
local Lib={Flags={},_set={},Sound=function() end}; local attached; function Lib._keybind(parent,default,flag,callback,ctx) attached={parent=parent,flag=flag,ctx=ctx}; return attached end
local G={}
'''
toggle_post = '''
local toggle=G:Toggle('Rapid fire',{Flag='rapid'}); local btn, lbl, ext
for _,o in ipairs(made) do if o.ClassName=='TextButton' then btn=o elseif o.ClassName=='TextLabel' then lbl=o elseif o.AutomaticSize=='X' then ext=o end end
local bind=toggle:AddKeybind('',{Flag='feature_key_rapid',Hidden=true,OnMode=function() end}); assert(bind.parent==ext and bind.flag=='feature_key_rapid')
ext.AbsoluteSize.X=84; ext.changed:fire(); assert(btn.Size.b==-90 and lbl.Size.b==-107); assert(not toggle.Value); btn.MouseButton1Click:fire(); assert(toggle.Value)
print('PASS inline key shares toggle row and reserves its own click area')
'''
with tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False) as f:
    f.write(toggle_prelude + '\n' + toggle_source + '\n' + toggle_post)
    path = f.name
try:
    subprocess.run([luau, path], check=True)
finally:
    os.unlink(path)

source = (root / "gamesense_combined.lua").read_text()
assert 'Name = "FeatureGear"' in source
assert 'npc_esp = {"npc_", "esp_body_npc_", "esp_body_chams_npc", "esp_body_chams_glowNpc"}' in source
assert 'Register every remaining toggle deterministically' not in source
for flag in ('aim_visibility', 'aim_npcs', 'aim_use_fov'):
    actions = source[source.index('    local actions = {'):source.index('    function binds.release(key)')]
    assert '"' + flag + '"' not in actions
print('PASS master-only bindings and explicit gear grouping')

assert 'math.max(220, Options.Size)' not in source
assert 'Name = "QuickSearch"' in source and 'master:OVXSetGroupOpen(true)' in source
assert 'Name = "ESPPreview"' in source and 'Content = {"Player", "NPC", "Custom"}' in source
assert 'rbxassetid://131488895603017' in source and 'Name = "WatermarkLogo"' in source
assert 'Name = "Test health bar animation"' not in source
assert 'Version = "test build"' not in source
assert 'section:Toggle({Name = "Corpse ESP", Flag = "corpse_esp"' in source
print('PASS compact sections, preview, branding and navigation source checks')

assert 'UIListLayout_3.AbsoluteContentSize.Y + 33' in source
assert 'SectionScrolling.AbsoluteCanvasSize.Y + 4' not in source
assert 'Name = "FeatureTooltip"' in source and 'cursorGui.DisplayOrder' in source
assert 'local hitFeedback = Settings:Section' in source
assert 'PlayerTab:Section({Name = "Movement", Side = "Right"' in source
for asset in ('98048636112372', '110282446055291', '138293215990537', '107700628806994', '77904687373861', '113550523940690'):
    assert 'rbxassetid://' + asset in source
print('PASS requested icons, section fitting, columns and tooltip source checks')

search_start = source.index('        function Library:OVXSearchControls(query)')
search_source = source[search_start:source.index('        -- Feature search navigates', search_start)]
search_test = '''
local function row(parent,name) return {Parent=parent,Name=name or 'PreviewToggle'} end
local p={}; local tab={Name='Combat'}; local info={name='Targeting',tab=tab}
local function ctl(name,flag,r) return {OVXFlag=flag,OVXRow=r,GetName=function() return name end} end
local a=ctl('Manipulation distance','manipulation_distance',row(p))
local b=ctl('Manipulation','aim_manipulation',row(p))
local desc=ctl('Manipulation requires silent aim',nil,row(p,'\\0')); desc.OVXIsLabel=true
local label=ctl('Manipulation color','manipulation_color',row(p,'\\0')); label.OVXIsLabel=true
local ignored=ctl('Manipulation','hidden',row({}))
local Library={OVXSections={[p]=info},OVXControls={a,b,desc,label,ignored}}
''' + search_source + '''
local matches=Library:OVXSearchControls(' manipulation ')
assert(#matches==3 and matches[1].name=='Manipulation' and matches[2].name=='Manipulation distance' and matches[3].name=='Manipulation color')
assert(#Library:OVXSearchControls('targeting')==3 and #Library:OVXSearchControls('')==0)
print('PASS ranked search excludes tooltip descriptions and missing sections')
'''
with tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False) as f:
    f.write(search_test)
    path = f.name
try:
    subprocess.run([luau, path], check=True)
finally:
    os.unlink(path)
assert '| SEARCHING... |' in source and 'Name = "SearchList"' in source
assert 'searchOpen = false' in source and 'generation ~= request' in source

installer_start = source.index('        function Library.OVXInstallSearch()')
installer_end = source.index('        local SideBarMain =', installer_start)
installer_source = source[installer_start:installer_end]
installer_prelude = '''
local function sig() return {} end
local handlers, objects, queued = {}, {}, {}
local function vec(x,y) return {X=x,Y=y} end
local Vector2={new=vec}
local UDim2={fromOffset=function(x,y) return {X={Offset=x},Y={Offset=y}} end,new=function(a,b,c,d) return {X={Scale=a,Offset=b},Y={Scale=c,Offset=d}} end}
local Color3={fromRGB=function(...) return {...} end}
local Enum={Font={Code=1,GothamBold=2},TextXAlignment={Left=1},TextTruncate={AtEnd=1},KeyCode={Escape='esc'},UserInputType={MouseButton1='m1'}}
local task={delay=function(_,fn) table.insert(queued,fn) end,defer=function(fn) fn() end}
local Workspace={CurrentCamera={ViewportSize=vec(1200,800)}}; local MainUI={}; local brandHeader={}; local RunService={RenderStepped=sig()}
local UserInputService={InputBegan=sig(),GetMouseLocation=function() return vec(800,200) end,GetFocusedTextBox=function() return nil end}
local Library={UI={Faded=false,TweenSpeed=.2},Flags={}}
function Library:CreateObject(_,p)
 p.AbsolutePosition=vec(800,100); p.AbsoluteSize=vec(172,22); p.MouseEnter=sig(); p.MouseLeave=sig(); p.MouseButton1Click=sig(); p.Focused=sig(); p.textChanged=sig()
 function p:GetPropertyChangedSignal() return self.textChanged end; function p:ReleaseFocus() end
 if p.Name then objects[p.Name]=objects[p.Name] or {}; table.insert(objects[p.Name],p) end
 return p
end
function Library:Connection(signal,fn) handlers[signal]=fn end
local outer={AbsolutePosition=vec(10,10),CanvasPosition=vec(0,0)}
local section={Parent=outer,AbsolutePosition=vec(10,100)}
local inner={AbsolutePosition=vec(10,100),CanvasPosition=vec(0,0)}
local row={Name='masked',Parent=inner,AbsolutePosition=vec(10,180)}
local target={OVXRow=row,OVXFlag='aim_manipulation',OVXOwner='aim_enabled',GetName=function() return 'Manipulation' end}
local tab={Name='Combat',Activate=function(self) self.active=true end}; local info={name='Targeting',tab=tab,frame=section}
Library.OVXControls={target}; Library.OVXSections={[inner]=info}
local master={OVXGroup={open=false},OVXSetGroupOpen=function(self,v) self.OVXGroup.open=v end}; Library.Flags.aim_enabled=master
'''
installer_post = '''
Library.OVXInstallSearch()
local search=objects.QuickSearch[1]; local panel=objects.SearchResults[1]; local status=objects.SearchStatus[1]
handlers[search.Focused](); assert(panel.Visible and status.Text=='| TYPE TO SEARCH |')
search.Text='wrong'; handlers[search.textChanged](); assert(status.Text=='| SEARCHING... |')
search.Text='manip'; handlers[search.textChanged](); assert(#queued==2)
queued[1](); assert(status.Text=='| SEARCHING... |'); queued[2](); assert(status.Text=='| RESULTS  ·  1 |')
local button=objects.SearchResult[1]; handlers[button.MouseButton1Click](); assert(tab.active and master.OVXGroup.open and not panel.Visible and search.Text=='')
handlers[search.textChanged](); assert(not panel.Visible)
handlers[search.Focused](); assert(panel.Visible); handlers[UserInputService.InputBegan]({KeyCode='esc'}); assert(not panel.Visible)
print('PASS search loading cancellation selection and dismissal')
'''
with tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False) as f:
    f.write(installer_prelude + search_source + installer_source + installer_post)
    path = f.name
try:
    subprocess.run([luau, path], check=True)
finally:
    os.unlink(path)

bind_start = source.index('    function Library:BindImage(image, asset)')
bind_source = source[bind_start:source.index('    function Library:AddTheme(', bind_start)]
bind_test = '''
local pending={}; local task={delay=function(_,fn) table.insert(pending,fn) end}; local warnings=0; local warn=function() warnings+=1 end
local destroyed=0; local decal={Texture='rbxassetid://456',IsA=function(_,n) return n=='Decal' end}
local root={IsA=function() return false end,GetDescendants=function() return {decal} end,Destroy=function() destroyed+=1 end}
local calls=0; local game={GetObjects=function(_,id) calls+=1; assert(id=='rbxassetid://123'); return {root} end}
local Library={}
''' + bind_source + '''
local a={Parent=true,IsLoaded=false}; local b={Parent=true,IsLoaded=false}
Library:BindImage(a,'rbxassetid://123'); Library:BindImage(b,'rbxassetid://123'); assert(a.Image=='rbxassetid://123' and #pending==1)
pending[1](); assert(a.Image=='rbxassetid://456' and b.Image=='rbxassetid://456' and destroyed==1 and calls==1 and warnings==0)
local c={Parent=true,IsLoaded=true}; Library:BindImage(c,'rbxassetid://789'); pending[2](); assert(calls==1 and c.Image=='rbxassetid://789')
print('PASS image ID fallback, shared resolution and cleanup')
'''
with tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False) as f:
    f.write(bind_test)
    path = f.name
try:
    subprocess.run([luau, path], check=True)
finally:
    os.unlink(path)

cursor_start = source.index('-- Keep the cursor above the menu in its own ScreenGui')
cursor_source = source[cursor_start:source.index('local Combat = Window:CreateTab', cursor_start)]
cursor_test = '''
local gui,image; local Instance={new=function(typ) local o={ClassName=typ,Rotation=0,IsLoaded=false}; function o:Destroy() self.destroyed=true end; if typ=='ScreenGui' then gui=o else image=o end; return o end}
local UDim2={fromOffset=function(x,y) return {x,y} end}; local Vector2={new=function(x,y) return {x,y} end}
local Enum={ZIndexBehavior={Sibling='sibling'}}; local gethui=function() return {} end
local env={}; local function getgenv() return env end
local Library={UI={Faded=false,MainUI={Visible=true}}}; local callback
function Library:Connection(_,fn) callback=fn end
function Library:BindImage(obj,id) obj.Image=id end
local RunService={RenderStepped={}}; local UserInputService={MouseIconEnabled=false,GetMouseLocation=function() return {X=100,Y=200} end}
''' + cursor_source + '''
callback(.1); assert(gui.Enabled and UserInputService.MouseIconEnabled and image.Position[1]==100 and image.Image=='rbxassetid://131488895603017')
image.IsLoaded=true; callback(.1); assert(not UserInputService.MouseIconEnabled and image.Rotation==18)
Library.OVXCustomCursor=false; callback(.1); assert(not gui.Enabled and UserInputService.MouseIconEnabled)
Library.OVXCustomCursor=true; callback(.1); assert(gui.Enabled and not UserInputService.MouseIconEnabled)
Library.UI.Faded=true; env.__OvertonightIntro={alive=true,choosing=true}; callback(.1); assert(gui.Enabled and gui.DisplayOrder>10000 and not UserInputService.MouseIconEnabled)
env.__OvertonightIntro=nil; callback(.1); assert(not gui.Enabled and not UserInputService.MouseIconEnabled)
Library.UI.Faded=false; UserInputService.MouseIconEnabled=true; callback(.1); assert(not UserInputService.MouseIconEnabled)
Library.OVXRestoreCursor(); assert(gui.destroyed and UserInputService.MouseIconEnabled)
print('PASS cursor GUI loaded fallback and restoration')
'''
with tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False) as f:
    f.write(cursor_test)
    path = f.name
try:
    subprocess.run([luau, path], check=True)
finally:
    os.unlink(path)

move_start = source.index('                function Tab:MoveSides(State)')
move_source = source[move_start:source.index('                function Tab:Activate()', move_start)]
move_test = '''
local function dim(a,b,c,d) return {a,b,c,d} end
local UDim2={new=dim}; local TweenInfo={new=function() return {} end}
local Enum={EasingStyle={Exponential=1},EasingDirection={Out=1}}
local threads={}; local task={spawn=function(f) local t=coroutine.create(f); table.insert(threads,t); assert(coroutine.resume(t)) end,wait=function() coroutine.yield() end}
local Tab={Position='Bottom'}; local Left={AbsoluteSize={Y=500}}; local Right={AbsoluteSize={Y=500}}
local SubSectionHolder={AbsoluteSize={Y=30}}; local SectionsHolder2={AbsoluteSize={Y=500}}
local updates={}; local Library={UI={TweenSpeed=.15},TweenObject=function(_,obj,_,goal) obj.Position=goal.Position; table.insert(updates,{obj,goal.Position}) end}
''' + move_source + '''
Tab:MoveSides(false); assert(coroutine.status(threads[1])=='suspended')
Tab:MoveSides(true); assert(#updates==3 and Left.Position[4]==0 and Right.Position[4]==0)
assert(coroutine.resume(threads[1])); assert(#updates==3 and Left.Position[4]==0 and Right.Position[4]==0)
print('PASS stale tab-hide transition cannot blank a reactivated tab')
'''
with tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False) as f:
    f.write(move_test)
    path = f.name
try:
    subprocess.run([luau, path], check=True)
finally:
    os.unlink(path)
assert 'Initialization stopped in ' in source and 'OVXStartupError' in source
assert 'OVXLogoHolder' in source and 'Size = UDim2.fromScale(2.1, 2.1)' in source
assert 'Name = "TabIconBacking"' not in source and 'Size = UDim2.fromOffset(62, 62)' in source

# Core grouping and section pages must be ready even when executor config APIs
# or optional search/watermark initialization fail later in startup.
assert source.index('-- Group only controls with an explicit feature prefix') < source.index('local config = Configs:Section')
assert source.index('-- Two-page sections reuse the original rows and flags.') < source.index('local config = Configs:Section')
assert 'local ok, err = pcall(Library.OVXInstallSearch)' in source
assert 'or control.OVXName' in source
for kind in ('MultiBox', 'Dropdown', 'TextBox', 'Button'):
    assert kind + '.OVXName = Options.Name' in source
print('PASS core organization precedes optional startup and searchable control names')

# Supplied square assets use the same centered dimensions and stable ordering.
assert 'LayoutOrder = Tab.Index' in source
assert 'AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5)' in source
for asset in ('98048636112372','113550523940690','110282446055291','138293215990537','107700628806994','77904687373861'):
    assert 'rbxassetid://' + asset in source
print('PASS supplied sidebar icons share centered square layout')

# All feature text boxes carry visible field names and useful empty-state prompts.
textbox_source = source[source.index('    function Library:TextBox(Options)'):source.index('    function Library:List(', source.index('    function Library:TextBox(Options)'))]
section_textbox = source[source.index('            function Sections:TextBox(Options)'):source.index('            function Sections:List(Options)')]
assert 'Name = "TextBoxLabel", Text = Options.Name' in textbox_source
assert 'PlaceholderText = Options.Labelled and' in textbox_source
assert 'Labelled = true, Placeholder = Options.Placeholder' in section_textbox
for hint in ('Enter Roblox animation ID', 'Enter Roblox image ID', 'Enter Roblox sound ID', 'e.g. Medkit, Scope', 'Enter a config name'):
    assert hint in source
assert 'Name = "BottomTabHolder"' in source and 'Parent = Options.Name == "Settings" and BottomHolder or Holder' in source
assert 'Name = "Holder", CanvasSize' in source and 'ScrollingDirection = Enum.ScrollingDirection.Y' in source
assert 'name = "Combat peeks", side = "Right", tab = Combat' in source
for name in re.findall(r'Name\s*=\s*"([^"\n]+)"', source):
    assert not re.search(r'\([^)]*(?:experimental|spring)[^)]*\)', name, re.I), name
print('PASS input labels, sidebar placement, combat peeks and cleaned feature names')
