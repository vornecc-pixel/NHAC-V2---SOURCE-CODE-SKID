"""Focused Luau regression tests. Run with LUAU=/path/to/luau python3 tests/delta_regressions.py.
These mocks exercise client-side control flow, not Roblox or server behavior.
"""
import os
import pathlib
import shutil
import subprocess
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
SOURCE = (ROOT / os.environ.get('DELTA_SOURCE', 'gamesense_combined.lua')).read_text()
LUAU = os.environ.get('LUAU') or shutil.which('luau')
if not LUAU:
    raise SystemExit('Set LUAU to a Luau interpreter executable')


def fragment(start, end):
    return SOURCE[SOURCE.index(start):SOURCE.index(end, SOURCE.index(start))]


def run(name, pre, body, post):
    with tempfile.NamedTemporaryFile('w', suffix='.luau', delete=False) as f:
        f.write(pre + '\n' + body + '\n' + post)
        path = f.name
    try:
        subprocess.run([LUAU, path], check=True)
        print('PASS', name)
    finally:
        os.unlink(path)


run('connection retry', '''
local clock = 0
local os = {clock = function() return clock end}
local warns, attempts = 0, 0
local function warn(_) warns += 1 end
local Library = {Connections = {}, Errors = {}}
local signal = {}
function signal:Connect(fn) self.fn = fn; return {Disconnect=function() self.disconnected=true end} end
''', fragment('    function Library:Connection(', '    function Library:TweenObject'), '''
Library:Connection(signal, function(a, b, c)
    attempts += 1
    assert(a == 1 and b == nil and c == 3)
    if attempts == 1 then error('temporary') end
end, 'test')
signal.fn(1,nil,3); assert(warns == 1 and attempts == 1 and not signal.disconnected)
signal.fn(1,nil,3); assert(attempts == 1)
clock = 1; signal.fn(1,nil,3); assert(attempts == 2 and warns == 1)
''')

run('config ordering and failures', '''
local events, captured = {}, nil
local HttpService = {}
function HttpService:JSONEncode(config) captured=config; return 'encoded' end
function HttpService:JSONDecode(_) return {z_toggle=true, a_toggle=true, setting=42, textbox='hello', bad='bad', config_name='wrong', tpkill=true, fly=true, bunnyhop=true, long_jump=true, move_gravity=true, move_jump_height=true} end
local function control(name, toggle, throws)
    return {ConfigType=toggle and 'toggle' or nil, Get=function() return name end,
        Set=function(_, value) table.insert(events, name .. ':' .. tostring(value)); if throws then error('test error') end end}
end
local Library = {Flags={z_toggle=control('z',true), a_toggle=control('a',true), setting=control('setting'), textbox=control('textbox'), bad=control('bad',false,true), config_name=control('name'), tpkill=control('teleport',true)}}
local warnings=0; local function warn(_) warnings+=1 end
local function typeof(x) return type(x) end
''', fragment('    function Library:GetConfig()', '    function Library:SectionDragging'), '''
assert(Library:GetConfig()=='encoded' and captured.config_name==nil and captured.tpkill==nil)
Library:LoadConfig('encoded')
assert(#events==5 and events[1]=='bad:bad' and events[2]=='setting:42' and events[3]=='textbox:hello')
assert(events[4]=='a:true' and events[5]=='z:true' and warnings==1)
events={}; Library.OVXRestrictedFlags={a_toggle=true,setting=true}; Library:LoadConfig('encoded')
assert(#events==3 and events[1]=='bad:bad' and events[2]=='textbox:hello' and events[3]=='z:true')
''')

run('Backtrack Force Hit wallbang result hook stays scoped to Bullet raycasts', '''
local environment = {}; local function getgenv() return environment end
local hooked, calls, method, caller, trace = nil, 0, 'Raycast', false, 'Bullet module'
local function hookmetamethod(_,_,fn) hooked=fn; return function(...) calls+=1; return 'original' end end
local function newcclosure(fn) return fn end
local function checkcaller() return caller end
local function getnamecallmethod() return method end
local debug={traceback=function() return trace end}
local vmt={}; vmt.__index=function(v,k) if k=='Magnitude' then return math.abs(v.x) end end
vmt.__sub=function(a,b) return setmetatable({x=a.x-b.x},vmt) end
local Vector3={new=function(x) return setmetatable({x=x},vmt) end}
local function typeof(v) if type(v)=='table' and getmetatable(v)==vmt then return 'Vector3' end return type(v) end
local game, Workspace={}, {}
local targeting={silent=true,wallbang={enabled=false}}
local callback; local targetingSection={Toggle=function(_,o) callback=o.Callback end,Label=function() end}
local Library={Flags={aim_wallbang={Set=function() error('unexpected hook failure') end}}}
local function warn(x) error(x) end
''', fragment('do\n    local function installWallbangHook()', '-- Opt-in CreateBullet hook'), '''
callback(true); local manager=targeting.wallbang.manager
local target={Parent=true,Position=Vector3.new(10),Material='metal'}; manager.target=target
local result=hooked(Workspace,Vector3.new(2),Vector3.new(1)); assert(result.Instance==target and result.Distance==8)
trace='Other script'; assert(hooked(Workspace,Vector3.new(2))=='original')
trace='Bullet'; caller=true; assert(hooked(Workspace,Vector3.new(2))=='original')
caller=false; assert(hooked({},Vector3.new(2))=='original')
callback(false); assert(hooked(Workspace,Vector3.new(2))=='original' and manager.target==nil and calls==4)
''')

run('bullet tracer origin', 'local env = {}\nlocal function getgenv() return env end\nlocal function newcclosure(fn) return fn end\nlocal fired = nil\nlocal function old(self, ...) fired = {...}; for _,v in ipairs(fired) do if type(v)=="table" and v.Name=="AimPart" then fired.frame=v.CFrame end end; return "ok", 2 end\nlocal wrapped\nlocal function hookfunction(fn, replacement) wrapped = replacement; return fn end\nlocal ReplicatedStorage = {FindFirstChild=function(_, name)\n if name == "Modules" then return {FindFirstChild=function() return {FindFirstChild=function() return {} end} end} end\n if name == "AmmoTypes" then return {FindFirstChild=function(_, n) return n == "BulletType" end} end\nend}\nlocal function require(_) return {CreateBullet=old} end\nlocal CFrame = {new=function(origin,target) return {origin=origin,target=target} end}\nlocal function typeof(v) return type(v) == "table" and v.Name and "Instance" or type(v) end\nlocal toggles = {}; local sliders = {}\nlocal targetingSection = {}\nfunction targetingSection:Toggle(o) toggles[o.Flag] = o end\nfunction targetingSection:Slider(o) sliders[o.Flag] = o end\nlocal targeting = {silent=false, trigger=false, hitChance=100}\nlocal Library = {Flags={}}\nfor _, n in ipairs({"silent_aim", "triggerbot"}) do Library.Flags[n] = {Set=function(_, v) toggles[n].Callback(v) end} end\nlocal function mouse1press() end\nlocal function mouse1release() end\nlocal function warn(msg) error(msg) end\n', fragment('-- Opt-in CreateBullet hook', '-- Pin.Reta instant-hit timestamp adjustment'), '\nlocal manager = assert(installBulletHook())\nlocal captured\nmanager.onBullet=function(p,t,o) captured={p,t,o} end\nlocal part={Name="AimPart",Position="origin",CFrame={original=true,LookVector="look"},IsA=function() return true end}\nlocal oldFrame=part.CFrame\nassert(wrapped({},"BulletType",part)=="ok" and captured[1]==part and captured[2]==nil)\nmanager.enabled=true; manager.target={Parent=true,Position="enemy"}; manager.hitChance=100\nassert(wrapped({},"BulletType",part)=="ok" and captured[2]==manager.target and part.CFrame==oldFrame)\nmanager.origin="manipulated"; local old = part.CFrame\nassert(wrapped({},"BulletType",part)=="ok" and part.CFrame==old and fired.frame.origin=="manipulated" and captured[3]=="manipulated")\nmanager.origin=nil; manager.onBullet=nil; manager.enabled=false\nassert(wrapped({},"BulletType",part)=="ok" and installBulletHook()==manager)\nprint("current bullet tracer and silent hook mock passed")\n')

run('Backtrack Instant Bullet correlates and bounds projectile timestamps', '''
local legacy={enabled=true,instant=true,target={},origin={},onFire=function() end,projectileTickEnabled=true,firedProjectiles={[1]={timestamp=1}},projectileCount=1}
local env={__gamesense_delta_instant_hit_v2=legacy}; local function getgenv() return env end; local function newcclosure(fn) return fn end
local hooked, method, caller, now, forwarded=nil,"InvokeServer",true,0,{}
local function getnamecallmethod() return method end
local function setnamecallmethod(value) method=value end
local function checkcaller() return caller end
local function hookmetamethod(_,_,replacement)
 hooked=replacement
 return function(object,...)
  local args=table.pack(...); table.insert(forwarded,{object=object,method=method,args=args}); return "sent",args.n
 end
end
local remotes={}; local fire={Name="FireProjectile",Parent=remotes}; local inflict={Name="ProjectileInflict",Parent=remotes}; local unrelated={Name="ProjectileInflict",Parent={}}
local ReplicatedStorage={FindFirstChild=function(_,name) if name=="Remotes" then return remotes end end}
local function typeof(value) if type(value)=="table" and value.Name then return "Instance" end return type(value) end
local os={clock=function() return now end}; local Workspace={}; local game={}
local callbacks={}; local targetingSection={Toggle=function(_,options) callbacks[options.Flag]=options.Callback end,Label=function() return {} end}
local Library={Flags={instant_bullet={Set=function(_,v) callbacks.instant_bullet(v) end},instant_hit={Set=function(_,v) callbacks.instant_hit(v) end}}}
local manipulation={enabled=false}; local function warn(message) error(message) end
''', fragment('-- Pin.Reta instant-hit timestamp adjustment and Backtrack', 'targetingSection:Toggle({Name = "Manipulation"'), '''
callbacks.instant_bullet(true); local manager=instantHitHook
assert(not legacy.enabled and not legacy.instant and not legacy.projectileTickEnabled and legacy.projectileCount==0 and next(legacy.firedProjectiles)==nil)
assert(manager.enabled and manager.projectileTickEnabled and manager.projectileTickOffset==5)
method="InvokeServer"; local direction={}; hooked(fire,direction,41,12.5)
assert(manager.firedProjectiles[41].timestamp==12.5 and manager.projectileCount==1)
method="FireServer"; hooked(inflict,"part","position",41,-99)
assert(forwarded[#forwarded].args[4]==17.5 and forwarded[#forwarded].args.n==4)
hooked(inflict,"part","position",99,-99); assert(forwarded[#forwarded].args[4]==-99)
method="InvokeServer"; hooked(fire,direction,42,"bad"); hooked(fire,direction,math.huge,14)
assert(manager.firedProjectiles[42]==nil and manager.firedProjectiles[math.huge]==nil)
method="FireServer"; hooked(unrelated,"part","position",41,-98); assert(forwarded[#forwarded].args[4]==-98)
now=11; hooked(inflict,"part","position",41,-97); assert(forwarded[#forwarded].args[4]==-97 and manager.projectileCount==0)
method="InvokeServer"; now=12
for id=1,140 do hooked(fire,direction,id,id) end
assert(manager.projectileCount==128 and manager.firedProjectiles[1]==nil and manager.firedProjectiles[140].timestamp==140)
callbacks.instant_bullet(false); assert(not manager.projectileTickEnabled and not manager.enabled and manager.projectileCount==0)
callbacks.instant_hit(true); callbacks.instant_bullet(true); callbacks.instant_hit(false)
assert(manager.enabled and manager.projectileTickEnabled); callbacks.instant_bullet(false); assert(not manager.enabled)
print("Backtrack FireProjectile/ProjectileInflict correlation, expiry, capacity and shared-hook lifecycle passed")
''')

run('target HUD', 'local m={}; m.__index=function(v,k) if k=="Magnitude" then return math.abs(v.x) end end; m.__sub=function(a,b) return setmetatable({x=a.x-b.x},m) end\nlocal camera={CFrame={Position=setmetatable({x=0},m)}}; local Workspace={CurrentCamera=camera}\nlocal function box() return {} end\nlocal targetInfo,targetTitle,targetDetails,targetWeapon,targetHealth,targetAvatar,targetBar=box(),box(),box(),box(),box(),box(),box()\nlocal targetAvatarId=0\nlocal target=nil\nlocal targeting={indicator=true,infoX=20,infoY=40}\nlocal humanoid={Health=75,MaxHealth=100}\nlocal char={Name="Alice"}; function char:FindFirstChildOfClass(c) if c=="Humanoid" then return humanoid end end\nlocal part={Parent=char,Position=setmetatable({x=30},m)}\nlocal Players={GetPlayerFromCharacter=function() return nil end}\nlocal ReplicatedStorage={FindFirstChild=function() end}\nlocal UDim2={fromOffset=function(x,y) return {x,y} end,new=function(...) return {...} end}\nlocal Library={Theme={Default={Accent="green"}},Connection=function(_,signal,fn) signal.fn=fn end}\nlocal function findAimTarget(_,infoOnly) assert(infoOnly); return target end\nlocal function visibleTarget() return true end\nlocal RunService={RenderStepped={}}\n', fragment('Library:Connection(RunService.RenderStepped, function()\n    local camera = Workspace.CurrentCamera\n    if not camera or not targeting.indicator then\n        targetInfo.Visible', '\n-- Timed teleport-above-target'), '\nRunService.RenderStepped.fn(); assert(targetInfo.Visible and targetTitle.Text=="Target info" and targetDetails.Text=="No target in view")\ntarget=part; RunService.RenderStepped.fn(); assert(targetTitle.Text=="Alice" and targetHealth.Text=="75 / 100 HP")\ntargeting.indicator=false; RunService.RenderStepped.fn(); assert(not targetInfo.Visible); print("target HUD waiting, fallback and hide mock passed")')

run('tracer cleanup and manipulated origin', 'local records={}\nlocal Instance={new=function(c) local v={class=c}; function v:Destroy() self.destroyed=true end; table.insert(records,v); return v end}\nlocal Vector3={new=function(x,y,z) return {x=x,y=y,z=z} end}\nlocal U={}; U.__add=function(a,b) return setmetatable({v=a.v+b.v},U) end; U.__mul=function(a,b) return setmetatable({v=a.v*b},U) end\nlocal CFrame={new=function(v) return {position=v} end}\nlocal Color3={new=function() return "white" end,fromRGB=function() return "green" end}\nlocal ColorSequence={new=function(a,b) return {a,b} end}\nlocal Enum={TextureMode={Wrap="wrap"},EasingStyle={Linear="linear"}}\nlocal TweenInfo={new=function() return {} end}\nlocal TweenService={Create=function(_,o,_,props) return {Play=function() o.widthGoal=props end} end}\nlocal Workspace={}; local Debris={AddItem=function() end}; local task={delay=function() end}\n', fragment('local tracer = {enabled = false', "-- Tomboy's packet path renders"), '\ntracer.enabled=true; tracer.style="Beam"; local origin={v=4}; local aim={Position={v=1},CFrame={LookVector=setmetatable({v=1},U)}}; local target={Position={v=10}}\nemitTracer(aim,target,origin); assert(records[2].CFrame.position==origin and records[4].CFrame.position==target.Position); assert(records[6].class=="Beam" and records[6].Texture=="rbxassetid://446111271"); clearTracers(); assert(records[1].destroyed); print("pin tracer manipulated origin and cleanup mock passed")')

run('target weapon icons replicate bounded slots and clear', '''
local function obj(name,children,attrs,kind,value)
 local o={Name=name,children=children or {},attrs=attrs or {},kind=kind,Value=value,Image=value}
 function o:FindFirstChild(n) return self.children[n] end
 function o:GetChildren() local result={}; for _,v in ipairs(self.children) do table.insert(result,v) end; return result end
 function o:GetAttribute(n) return self.attrs[n] end
 function o:IsA(n) return self.kind==n end
 return o
end
local function ref(name,image) return obj(name,{ItemProperties=obj('props',{ItemIcon=obj('icon',{},nil,'ImageLabel',image)})}) end
local items=obj('items',{Rifle=ref('Rifle','rifle-icon'),Scope=ref('Scope','scope-icon'),Vest=ref('Vest','vest-icon')})
local attachments=obj('Attachments',{obj('Scope',{}, {Slot='Sight'}),obj('missing',{}, {Slot='Muzzle'})})
local rifle=obj('Rifle',{Attachments=attachments},{Slot='Primary'})
local vest=obj('Vest',{Attachments=attachments},{Slot='ClothingChestRig'})
local inventory=obj('Inventory',{vest,rifle,rifle,rifle,rifle})
local character=obj('Alice',{Inventory=inventory}); local data=obj('data',{})
local strip={enabled=true,slots={},last=-math.huge}
local ReplicatedStorage={FindFirstChild=function(_,n) if n=='ItemsList' then return items end end}
local UDim2={new=function(...) return {...} end}
for i=1,3 do local a={}; for j=1,4 do a[j]={} end; strip.slots[i]={frame={},icon={},attachments=a} end
''', fragment('    function strip.icon(items, name)', '    for i = 1, 3 do') + fragment('    function strip.clear()', '    targetingSection:Toggle({Name = "Target weapon icons"'), '''
local result=strip.collect(character,data,items); assert(#result==3 and result[1].image=='rifle-icon' and result[1].attachments[2]=='scope-icon')
strip.update(character,data,1); assert(strip.slots[1].frame.Visible and strip.slots[1].attachments[2].Visible and not strip.slots[1].attachments[3].Visible)
inventory.children={}; strip.update(character,data,1.2); assert(strip.slots[1].frame.Visible)
strip.update(character,data,1.6); assert(not strip.slots[1].frame.Visible)
inventory.children={rifle}; strip.update(character,data,2.2); assert(strip.slots[1].frame.Visible)
strip.update(nil,nil,2.3); assert(not strip.slots[1].frame.Visible)
local empty=obj('Bob',{}); local replicated=obj('data',{Inventory=obj('Inventory',{rifle})}); strip.update(empty,replicated,2.31); assert(strip.slots[1].frame.Visible and strip.slots[1].icon.Image=='rifle-icon')
strip.enabled=false; strip.update(empty,replicated,2.32); assert(not strip.slots[1].frame.Visible)
''')

run('inventory viewer', 'local t=100\nlocal os={clock=function() return t end}\nlocal mt={}; mt.__index=function(v,k) if k=="Magnitude" then return math.sqrt(v.X*v.X+v.Y*v.Y) end end\nmt.__sub=function(a,b) return setmetatable({X=a.X-b.X,Y=a.Y-b.Y},mt) end\nmt.__div=function(a,b) return setmetatable({X=a.X/b,Y=a.Y/b},mt) end\nlocal Vector2={new=function(x,y) return setmetatable({X=x,Y=y},mt) end}\nlocal UDim2={fromOffset=function(x,y) return {x=x,y=y} end}\nlocal function obj(name, children, cls, attrs)\n local o={Name=name,children=children or {},cls=cls or "Folder",attrs=attrs or {}}\n function o:FindFirstChild(n) return self.children[n] end\n function o:GetChildren() local list={}; for _,v in pairs(self.children) do table.insert(list,v) end; return list end\n function o:FindFirstChildOfClass(n) for _,v in pairs(self.children) do if v.cls==n then return v end end end\n function o:GetAttribute(n) return self.attrs[n] end\n function o:IsA(n) return self.cls==n end\n return o\nend\nlocal ammo=obj("Ammo",nil,"Folder",{Amount=5}); local inv=obj("Inventory",{Ammo=ammo})\nlocal head=obj("Head",nil,"BasePart"); head.Position={X=2}\nlocal char=obj("Alice",{Head=head}); head.Parent=char\nlocal player={Name="Alice",Character=char}\nlocal Client={Name="me"}; local Players={}\nfunction Players:GetPlayers() return {Client,player} end\nfunction Players:GetPlayerFromCharacter(c) return c==char and player or nil end\nfunction Players:FindFirstChild(n) return n=="Alice" and player or nil end\nlocal data=obj("Alice",{Inventory=inv}); local dataPlayers=obj("Players",{Alice=data})\nlocal ReplicatedStorage=obj("ReplicatedStorage",{Players=dataPlayers})\nlocal camera={ViewportSize=Vector2.new(100,100)}; function camera:WorldToViewportPoint(p) return {X=50+p.X,Y=50,Z=20},true end\nlocal Workspace={CurrentCamera=camera,FindFirstChild=function() return nil end}\nlocal state={inventory=true,inventoryDelay=0.1,inventoryX=0,inventoryY=0,inventoryTarget="Auto target",inventoryFull=false,inventoryValue=false}\nstate.inventoryScaleObject={}; state.inventoryScale=1; state.inventorySpacing=1; state.inventoryColumns=6; state.inventoryRows=4\nstate.inventoryFilters={attachments=false,children=function(folder) return folder:GetChildren() end,category=function() return "Hotbar" end,includes=function() return true end,groupRows=function(rows) return rows end,stackRows=function(rows) return rows end,displayName=function(name) return name end}\nlocal inventoryLayout={}; local UDim={new=function(x,y) return {x,y} end}\nlocal targeting={}; local playerList={Get=function() return nil end}\nlocal inventoryPanel,inventoryHeader,inventoryText={},{},{}\nlocal inventoryScroll={CanvasPosition=Vector2.new(0,0)}; local inventoryHint={}\nlocal rendered={}; local function renderInventoryRows(items,msg) rendered.items,rendered.msg=items,msg end\nlocal RunService={Heartbeat={}}; local Library={Connection=function(_,signal,fn) signal.fn=fn end}\n', fragment('local function nearestInventoryCharacter', '\n-- Search only data'), '\nRunService.Heartbeat.fn(); assert(inventoryPanel.Visible and inventoryHeader.Text=="Inventory | Alice" and rendered.items[1].text=="Ammo x5")\ninv.children={}; for i=1,250 do table.insert(inv.children,obj("Item"..i)) end; t+=1; RunService.Heartbeat.fn(); assert(#rendered.items==250)\nstate.inventoryTarget="Selected player"; t+=1; RunService.Heartbeat.fn(); assert(rendered.msg=="Select a player in the Players list.")\nstate.inventory=false; RunService.Heartbeat.fn(); assert(not inventoryPanel.Visible)\nprint("inventory auto, selection and visibility mock passed")')

run("skin rollback", 'local skinState={painted={},library={},method="Reference"}\nlocal part={Color="old",Material="oldMaterial",Reflectance=0.2,TextureID="original"}\nfunction part:IsA(c) return c=="BasePart" or c=="MeshPart" end\nlocal model={Parent=true}; part.Parent=model\nfunction model:GetDescendants() return {part} end\nlocal reference={}\n', fragment("local function snapshotSkinModel", "local function cleanupSkins()") + fragment("local function applySelectedSkin", 'hitFeedback:Dropdown({Name = "Skin update method"'), 'skinState.original=function(self, ref, target, skin)\n assert(ref==reference and target==model)\n if skin=="bad" then part.TextureID=""; part.Color="white"\n elseif skin=="error" then part.TextureID=""; error("failed")\n else part.TextureID="skin texture"; part.Color="new" end\nend\nlocal ok=applySelectedSkin(model,reference,"bad"); assert(not ok and part.TextureID=="original" and part.Color=="old")\nok=applySelectedSkin(model,reference,"error"); assert(not ok and part.TextureID=="original")\nok=applySelectedSkin(model,reference,"good"); assert(ok and part.TextureID=="skin texture")\nok=applySelectedSkin(model,reference,nil); assert(ok and part.TextureID=="original" and part.Color=="old" and not skinState.painted[model]); print("skin application rollback and reference mock passed")\n')

run('attribute hooks remain independent and MuzzleEffect override is V2-scoped', '''
local oldSprint={}; local legacy={installed=true,enabled=true,blockADS=true,noSprint=true,sprinting=oldSprint}
local env={__gamesense_delta_attribute_hook_v2=legacy}; local wrapped, method, caller=nil,'GetAttribute',false
local function getgenv() return env end
local function hookmetamethod(_,_,fn) wrapped=fn; return function() return 'original' end end
local function newcclosure(fn) return fn end
local function getnamecallmethod() return method end
local function checkcaller() return caller end
local game={}; local definitions={}; local weaponMods={}
function weaponMods:Toggle(options) definitions[options.Flag]=options.Callback end
local Library={Flags={},Connection=function() end}
local RunService={Heartbeat={}}; local ReplicatedStorage={}; local Client={Name='me'}
''', fragment('local noSpreadHook', '-- The Pin.Reta recoil/no-bob controls operate on spring shove/update tables.'), '''
local manager=assert(installNoSpreadHook()); local sprint, other={},{}
assert(not legacy.enabled and not legacy.blockADS and not legacy.noSprint and legacy.sprinting==nil and not legacy.suppressMuzzleAttribute)
assert(manager~=legacy and manager.suppressMuzzleAttribute==false)
assert(env.__gamesense_delta_attribute_hook_v3==manager)
manager.enabled=true; assert(wrapped(other,'AccuracyDeviation')==0)
manager.blockADS=true; assert(wrapped(other,'BlockADS')==false)
manager.noSprint=true; manager.sprinting=sprint
assert(wrapped(sprint,'Value')==false and wrapped(other,'Value')=='original')
assert(wrapped(other,'MuzzleEffect')=='original')
manager.suppressMuzzleAttribute=true; assert(wrapped(other,'MuzzleEffect')==false)
manager.enabled=false; assert(wrapped(other,'AccuracyDeviation')=='original' and wrapped(other,'BlockADS')==false)
assert(wrapped(other,'MuzzleEffect')==false)
manager.blockADS=false; manager.noSprint=false; manager.suppressMuzzleAttribute=false
assert(wrapped(other,'BlockADS')=='original' and wrapped(other,'MuzzleEffect')=='original')
manager.enabled=true; caller=true; manager.suppressMuzzleAttribute=true
assert(wrapped(other,'AccuracyDeviation')=='original' and wrapped(other,'MuzzleEffect')=='original')
manager.enabled=false; caller=false; manager.suppressMuzzleAttribute=false
assert(type(definitions.gun_muzzle_attribute)=='function')
definitions.gun_muzzle_attribute(true); assert(noSpreadHook==manager and manager.suppressMuzzleAttribute)
assert(wrapped(other,'MuzzleEffect')==false)
definitions.gun_muzzle_attribute(false); assert(not manager.suppressMuzzleAttribute and wrapped(other,'MuzzleEffect')=='original')
''')

run('idempotent toggle set', '''
local calls=0
local Toggle={State=false}
function Toggle:ToggleGUI(value) self.State=value; calls+=1 end
''', fragment('            Toggle.ConfigType = "toggle"', '            function Toggle:SetName('), '''
Toggle:Set(false); assert(calls==0)
Toggle:Set(true); Toggle:Set(true); assert(Toggle.State and calls==1)
Toggle:Set(false); assert(not Toggle.State and calls==2)
''')

run('restricted toggle rejects UI and hotkey activation but permits disabling', '''
local calls=0; local Toggle={State=false, OVXVersionRestricted=true}; local ToggleMain={}
local Library={UI={TweenSpeed=0},Objects={},Flags={}}
function Library:TweenObject() end
local TweenInfo={new=function() return {} end}; local Enum={EasingStyle={Exponential=1},EasingDirection={Out=1}}
local Options={Flag='feature',Callback=function() calls+=1 end}
''', fragment('            function Toggle:ToggleGUI(Bool)', '            function Toggle:GetName()'), '''
Toggle:ToggleGUI(true); Toggle:ToggleGUI(); assert(not Toggle.State and calls==0)
Toggle.OVXVersionRestricted=false; Toggle:ToggleGUI(true); assert(Toggle.State and calls==1)
Toggle.OVXVersionRestricted=true; Toggle:ToggleGUI(false); assert(not Toggle.State and calls==2)
''')

run("potato restore and NPC exclusion", 'local flags={}; local world={}; function world:Toggle(o) flags[o.Flag]=o.Callback end\nlocal worldState={potato=false}; local applyCalls=0; local function applyWorldSettings() applyCalls+=1 end\nlocal task={spawn=function(fn) fn() end,wait=function() end}\nlocal Enum={Material={SmoothPlastic="smooth"}}\nlocal terrain={WaterWaveSize=2,WaterWaveSpeed=3,WaterReflectance=4,WaterTransparency=0.5}\nlocal part={Name="rock",Parent=true,Material="rock",Reflectance=0.5,CastShadow=true}\nfunction part:IsA(class) return class=="BasePart" end\nfunction part:IsDescendantOf(_) return false end; function part:FindFirstAncestor(_) return nil end\nlocal decal={Name="decal",Parent=true,Transparency=0.3}\nfunction decal:IsA(class) return class=="Decal" end\nfunction decal:IsDescendantOf(_) return false end; function decal:FindFirstAncestor(_) return nil end\nlocal effect={Parent=true,Enabled=true}; function effect:IsA(c) return c=="PostEffect" end\nlocal Lighting={GetChildren=function() return {effect} end}\nlocal Workspace={Terrain=terrain,DescendantAdded={},GetDescendants=function() return {part,decal} end}\nlocal Players={GetPlayers=function() return {} end}\nlocal Library={}; function Library:Connection(signal,cb) signal.fn=cb end\n\nlocal npc={Name="body",Parent=true,Material="npc",Reflectance=0.1,CastShadow=true}\nfunction npc:IsA(c) return c=="BasePart" end\nfunction npc:IsDescendantOf(_) return false end\nfunction npc:FindFirstAncestor(name) if name=="AiZones" then return true end end\nfunction Workspace:GetDescendants() return {part,decal,npc} end\n', fragment("-- Pin.Reta potato mode", "local foliageTick = 0"), 'flags.world_potato(true); assert(worldState.potato and part.Material=="smooth" and decal.Transparency==1 and effect.Enabled==false and terrain.WaterWaveSize==0)\nflags.world_potato(false); assert(not worldState.potato and part.Material=="rock" and decal.Transparency==0.3 and effect.Enabled==true and terrain.WaterWaveSize==2)\nprint("potato map mock restoration passed")\n\nassert(npc.Material=="npc" and npc.CastShadow==true)\n')

run('startup screen lifecycle', '''
local env, scheduled, objects={}, {}, {}
local os={clock=function() return 0 end}
local oldDestroyed=false
env.__OvertonightIntro={destroy=function() oldDestroyed=true end}
local function getgenv() return env end
local function warn(msg) error(msg) end
local Instance={new=function(kind) local o={kind=kind,MouseButton1Click={},MouseEnter={},MouseLeave={}}; for _,signal in ipairs({o.MouseButton1Click,o.MouseEnter,o.MouseLeave}) do function signal:Connect(fn) self.fn=fn end end; function o:Destroy() self.destroyed=true end; table.insert(objects,o); return o end}
local UDim2={fromScale=function(...) return {...} end,fromOffset=function(...) return {...} end,new=function(...) return {...} end}
local Vector2={new=function(...) return {...} end}
local Color3={new=function(...) return {...} end,fromRGB=function(...) return {...} end}
local Enum={Font={GothamBold=1,GothamBlack=4,SourceSans=2,Code=3},EasingStyle={Linear=1,Sine=2},EasingDirection={InOut=1},ApplyStrokeMode={Border=1}}
local ColorSequence={new=function(...) return {...} end}
local TweenInfo={new=function(...) return {...} end}
local tweenCount=0; local TweenService={Create=function(_,_,_,_) tweenCount+=1; return {Play=function() end,Cancel=function() end} end}
local Lighting={}; local function gethui() return {} end
local task={delay=function(t,fn) table.insert(scheduled,{t=t,fn=fn}) end,wait=function() end}
''', fragment('do\n    local env = getgenv()\n    local previous = env.__OvertonightIntro', '--\ndo -- Folders'), '''
assert(oldDestroyed and env.__OvertonightIntro and env.__OvertonightIntro.alive)
local selected
local intro=env.__OvertonightIntro; intro.stage('Building',0.5); intro.finish(function(v) selected=v end)
assert(intro.choosing and intro.alive and not selected)
local logo, fallback; for _,object in ipairs(objects) do if object.Name=='IntroLogo' then logo=object elseif object.Name=='IntroLogoFallback' then fallback=object end end
assert(logo and fallback and fallback.Visible); local binds=0; intro.bindLogo({BindImage=function() binds+=1 end}); assert(binds==2)
logo.IsLoaded=true; intro.refreshLogo(); assert(not fallback.Visible); logo.IsLoaded=false; intro.refreshLogo(); assert(fallback.Visible)
local before=tweenCount
for _,entry in ipairs(scheduled) do if entry.t==60 then entry.fn() end end
assert(intro.alive)
local buttons={}; for _,object in ipairs(objects) do if object.kind=='TextButton' then table.insert(buttons,object) end end
assert(#buttons==3 and buttons[2].Name=='VersionV2'); buttons[2].MouseEnter.fn(); buttons[2].MouseLeave.fn(); assert(tweenCount>=before+4); buttons[2].MouseButton1Click.fn(); assert(selected=='V2')
assert(not intro.alive and env.__OvertonightIntro==nil and objects[1].destroyed)
for _,object in ipairs(objects) do if object.kind=='BlurEffect' then assert(object.destroyed) end end
''')

run('source event notifications', '''
local clock=5; local os={clock=function() return clock end}
local notifications, controls, notices, sounds={},{},{},{}
local env={}; local function getgenv() return env end
local Library={UI={ScreenGUI={Parent=true}}}; env.Library=Library
function Library:Notify(o) table.insert(notifications,o.Message); table.insert(notices,o) end
local Instance={new=function() local s={}; function s:Play() table.insert(sounds,self) end; return s end}
local game={GetService=function() return {} end}; local Debris={AddItem=function() end}; local hitSounds={gamesense='test-sound'}
function Library:Connection(signal,fn) signal.fn=fn end
local section={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Button=function(_,o) controls[o.Name]=o.Callback; return {} end}
local Misc={Section=function() return section end}
local function obj(name,children,attrs)
 local o={Name=name,children=children or {},attrs=attrs or {},Parent=true}
 function o:FindFirstChild(n) return self.children[n] end
 function o:GetAttribute(n) return self.attrs[n] end
 return o
end
local reports=obj('Reports',nil,{['1']=2}); local stats=obj('Statistics',nil,{K_PVP=10,D_PVP=2,TimePlayed=7200})
local me=obj('me',{Status=obj('Status',{UAC=obj('UAC',{Reports=reports})})})
local alice=obj('Alice',{Status=obj('Status',{Journey=obj('Journey',{Statistics=stats})})})
local data=obj('Players',{me=me,Alice=alice}); local ReplicatedStorage=obj('ReplicatedStorage',{Players=data})
local Client={Name='me'}; local Players={PlayerAdded={},PlayerRemoving={}}
local effects=obj('Effects'); local containers=obj('Containers'); local Workspace=obj('Workspace',{NoCollision=obj('NoCollision',{Effects=effects}),Containers=containers}); Workspace.DescendantAdded={}
local RunService={Heartbeat={}}; local task={delay=function(_,fn) fn() end}
''', fragment('do\n    local activeLibrary = Library\n    local options = {join', '-- Backtrack inventory ordering;'), '''
local player={Name='Alice',Parent=true}
Players.PlayerAdded.fn(player); assert(#notifications==0)
controls.notify_join(true); controls.notify_join_kd(true); controls.notify_join_hours(true)
Players.PlayerAdded.fn(player); assert(notifications[1]=='Alice joined (K/D 5.00 / 2.00h)' and not notices[1].Flashing and #sounds==0)
controls.notify_leave(true); controls.notify_leave_flash(true); controls.notify_leave_sound(true); controls.notify_leave_duration(6.5); controls.notify_leave_duration_custom(true); controls.notify_leave_volume(40); controls.notify_leave_volume_custom(true); Players.PlayerRemoving.fn(player); assert(notifications[2]=='Alice left' and notices[2].Flashing and notices[2].Delay==6.5 and #sounds==1 and sounds[1].SoundId=='test-sound' and sounds[1].Volume==0.4)
controls.notify_reports_duration(8); controls.notify_reports_duration_custom(true); controls.notify_reports(true); RunService.Heartbeat.fn(); reports.attrs['1']=3; clock+=2; RunService.Heartbeat.fn(); assert(notifications[3]=='Replicated report count increased: 3' and notices[3].Delay==8)
controls.notify_flare(true); Workspace.DescendantAdded.fn({Parent=effects,Name='FlareGun'}); assert(notifications[4]=='An EDF flare was fired')
controls.notify_drops(true); Workspace.DescendantAdded.fn({Parent=containers,Name='SupplyDropMilitary'}); assert(notifications[5]=='Military supply drop detected')
Workspace.DescendantAdded.fn({Parent={},Name='SupplyDropMilitary'}); assert(#notifications==5)
controls.notify_duration(4); controls.notify_join_duration(7); controls.notify_join_duration_custom(true); Players.PlayerAdded.fn(player); assert(notices[6].Delay==7)
controls.notify_join_duration_custom(false); Players.PlayerAdded.fn(player); assert(notices[7].Delay==4)
for _,key in ipairs({'join','leave','reports','flare','drops'}) do assert(controls['notify_'..key..'_duration_custom'] and controls['notify_'..key..'_duration'] and controls['notify_'..key..'_volume_custom'] and controls['notify_'..key..'_volume']) end
Library.OVXVersion='V1'; controls['Test notification'](); controls['Test flashing notification'](); assert(#notices==7)
Library.OVXVersion='V2'; controls['Test notification'](); assert(#notices==8 and not notices[8].Flashing and notices[8].Delay==4)
controls['Test flashing notification'](); assert(#notices==9 and notices[9].Flashing and notices[9].Delay==4)
env.Library={}; controls['Test notification'](); controls['Test flashing notification'](); assert(#notices==9)
''')

run('freecam focus and ghost lifecycle', '''
local clock=10; local os={clock=function() return clock end}
local task={spawn=function(fn) fn() end}
local Vector3={new=function(...) return {...} end}
local Enum={Material={ForceField='forcefield'}}; local state={color='green'}
local Workspace={Terrain={}}
local created={}; local Instance={new=function(kind) local o={kind=kind}; function o:Destroy() self.destroyed=true; self.Parent=nil end; table.insert(created,o); return o end}
local function object(kind)
 local o={kind=kind,Parent=true}; function o:IsA(c) return self.kind==c end
 function o:Destroy() self.destroyed=true; self.Parent=nil end
 return o
end
local part=object('BasePart'); local script=object('LocalScript')
local ghost={Parent=nil}; function ghost:GetDescendants() return {part,script} end
function ghost:PivotTo(p) self.pivot=p end; function ghost:Destroy() self.destroyed=true; self.Parent=nil end
local char={Archivable=false}; function char:Clone() return ghost end; function char:GetPivot() return 'pivot' end
local originalFocus={}; local Client={ReplicationFocus=originalFocus,Character=char, requests=0}
function Client:RequestStreamAroundAsync(pos) self.requests+=1; self.lastPosition=pos end
local freecam={enabled=true,showGhost=true,stream=true,frame={Position='cameraPos'}}
''', fragment('function freecam.clearGhost()', 'local function stopFreecam()'), '''
freecam.ensureGhost(); assert(char.Archivable==false and ghost.Parent==Workspace.Terrain and part.Anchored and not part.CanCollide and script.destroyed)
freecam.ensureFocus(); assert(Client.ReplicationFocus==freecam.focus and Client.requests==1 and Client.lastPosition=='cameraPos')
local focus=freecam.focus; freecam.clearFocus(); assert(Client.ReplicationFocus==originalFocus and focus.destroyed)
freecam.ensureFocus(); local external={}; Client.ReplicationFocus=external; freecam.ensureFocus(); assert(Client.ReplicationFocus==external and not freecam.stream)
freecam.clearGhost(); assert(ghost.destroyed and freecam.ghost==nil)
''')

for prefix in ('Dropdown', 'MultiBox'):
    run(prefix + ' popup layout with deferred absolute size', '''
local UDim2={new=function(a,b,c,d) return {X={Scale=a,Offset=b},Y={Scale=c,Offset=d}} end,fromOffset=function(x,y) return {X={Offset=x},Y={Offset=y}} end}
local Vector2={new=function(x,y) return {X=x,Y=y} end}
local Workspace={CurrentCamera={ViewportSize={X=800,Y=600}}}
local Options={Content={'a','b','c','d','e','f','g','h','i','j','k'},Parent={}}
local CONTROL={Open=false}; local ANCHOR={AbsoluteSize={X=180,Y=20},AbsolutePosition={X=100,Y=580}}
local POPUP={AbsoluteSize={X=0,Y=0},Visible=false}
local Library={Objects={[POPUP]={POPUP,{BackgroundTransparency=0},true}},Popups={CONTROL}}
local popupRecord=Library.Objects[POPUP]
Library.Objects[POPUP]=nil -- a missing record must not abort opening
function Library:GetObjectsTable() return {} end
function Library:Fade(_,_,popup) popup.Visible=true end
function Library:ScrollingCheck(parent,anchor) assert(anchor==ANCHOR); return true end
'''.replace('CONTROL', prefix).replace('ANCHOR',prefix+'Outline_5').replace('POPUP',prefix+'MainOutline'),
    fragment('            function '+prefix+':Toggle(Fast)', '            Library:Connection('+prefix+'Outline_5:GetPropertyChangedSignal'), '''
CONTROL:Toggle(); assert(CONTROL.Open and POPUP.Visible and Library.Objects[POPUP][2]==popupRecord[2])
assert(POPUP.Size.Y.Offset==202 and POPUP.Size.X.Offset==180)
assert(POPUP.Position.Y.Offset==398 and POPUP.Position.X.Offset==284)
CONTROL:Toggle(); assert(not CONTROL.Open and not POPUP.Visible)
'''.replace('CONTROL',prefix).replace('POPUP',prefix+'MainOutline'))

run('welcome follows explicit version selection', '''
local env, notices = {}, {}
local intro={alive=true, finished=0}
function intro.finish(callback) intro.finished+=1; intro.choose=callback end
env.__OvertonightIntro=intro
local function getgenv() return env end
local Library={UI={ScreenGUI={Parent=true}}}; env.Library=Library
function Library:Notify(o) table.insert(notices,o.Message) end
function Library:OVXSelectVersion(v) self.selected=v end
local task={spawn=function(f) f() end}
''', fragment('task.spawn(function()\n    local intro, activeLibrary = getgenv().__OvertonightIntro, Library\n    local sent = false', '\n\nif Library then Library.OVXStage'), '''
assert(intro.ready and intro.finished==0 and #notices==0)
intro.ready(); intro.ready(); assert(intro.finished==1 and #notices==0)
intro.choose('V2'); assert(Library.selected=='V2' and #notices==1 and notices[1]:find('V2'))
''')

run('independent ESP style controls', '''
local Color3={new=function(r,g,b) return {r=r,g=g,b=b} end,fromRGB=function(r,g,b) return {r=r/255,g=g/255,b=b/255} end}
local state={color='global'}; local controls={}; local visual={}
function visual:Toggle(o) controls[o.Flag]=o.Callback end
function visual:Button(o) controls[o.Name]=o.Callback end
function visual:Slider(o) controls[o.Flag]=o.Callback end
function visual:Dropdown(o) controls[o.Flag]=o.Callback end
function visual:Label(o) return {ColorPicker=function(_,p) controls[p.Flag]=p.Callback end} end
''', fragment('-- Pin.Reta exposes independent opacity', '\n-- Player material chams'), '''
assert(state.espColor('name')=='global' and state.espStyles.distance.opacity==1)
controls.esp_opacity_name(25); assert(state.espStyles.name.opacity==0.25 and state.espStyles.distance.opacity==1)
local custom={r=0.2}; controls.esp_component_name(custom); controls.esp_separate_colors(true)
assert(state.espColor('name')==custom and state.espColor('distance')~=custom)
controls.esp_chams_outline_transparency(80); assert(state.espChamsOutlineAlpha==0.8)
controls.esp_text_outline_name(false); assert(not state.espStyles.name.outline and state.espStyles.distance.outline)
local accent={r=0.6}; controls.esp_outline_visible_color_name(accent); assert(state.espStyles.name.visibleOutlineColor==accent)
controls.esp_separate_colors(false); assert(state.espColor('name')=='global')
controls.esp_font_name('UI'); controls.esp_font_distance('Plex'); assert(state.espStyles.name.font==0 and state.espStyles.distance.font==2); controls.esp_font_name('Global'); assert(state.espStyles.name.font==nil)
controls.esp_flag_outline_flagKd(false); controls.esp_flag_outline_color_flagKd('red'); controls.esp_flag_font('Monospace'); assert(not state.espStyles.flagKd.outline and state.espStyles.flagKd.outlineColor=='red' and state.espStyles.flagVisible.font==3); controls.esp_flag_font('Global'); assert(state.espStyles.flagVisible.font==nil)
''')

run('ESP health glow reuse and cleanup', '''
local state={espGlowSize=12}; local created={}
local function drawing(kind, properties)
 properties.kind=kind; function properties:Remove() self.removed=true end
 table.insert(created,properties); return properties
end
local shapes={healthBar={From='bottom',To='top',Color='health'}, lines={}}
local player={}; local playerShapes={[player]=shapes}
''', fragment('function state.updateHealthGlow(', '\nlocal function removePlayer(player)') + '\n' + fragment('local function removeShapes(player)', '\nlocal worldOverlay = {}'), '''
state.updateHealthGlow(shapes,true,0.5)
assert(#created==18 and #shapes.healthGlow==6)
assert(created[1].Visible and created[1].From=='bottom' and created[1].To=='top' and created[1].Thickness==2)
assert(created[2].Position=='top' and created[3].Position=='bottom')
state.updateHealthGlow(shapes,true,0.2); assert(#created==18)
state.updateHealthGlow(shapes,false,0); for _,o in ipairs(created) do assert(not o.Visible) end
removeShapes(player); for _,o in ipairs(created) do assert(o.removed) end
assert(playerShapes[player]==nil)
''')

run('ESP segmented health gradient and V3 layer count', '''
local function value(x) return {x=x,Lerp=function(self,other,t) return value(self.x+(other.x-self.x)*t) end} end
local Color3={fromRGB=function(r,g,b) return value(g/255) end}
local Library={OVXVersion='V2'}
local state={espHealthThickness=2,espSeparateColors=false,espHealthGradientLayers=4}; local created={}
local function drawing(kind,props) table.insert(created,props); return props end
local shapes={healthBar={From=value(0),To=value(50)}}
''', fragment('function state.healthGradientLayerCount()', '\nlocal function removePlayer(player)') + '\n' + fragment('    function state.healthBarPalette(isNpc)', '    function health.ratio('), '''
assert(state.healthGradientLayerCount()==10)
state.updateHealthGradient(shapes,true,0.5); assert(#created==10)
for i=1,5 do assert(created[i].Visible and math.abs(created[i].To.x-i*10)<0.0001) end
for i=6,10 do assert(not created[i].Visible) end
assert(created[1].Color.x < created[5].Color.x)
state.updateHealthGradient(shapes,true,0.5); assert(#created==10)
Library.OVXVersion='V3'
state.updateHealthGradient(shapes,true,0.5); assert(#created==10 and state.healthGradientLayerCount()==4)
assert(created[1].Visible and created[2].Visible)
for i=3,10 do assert(not created[i].Visible) end
state.espHealthGradientLayers=20
state.updateHealthGradient(shapes,true,0.5); assert(#created==20)
for i=1,10 do assert(created[i].Visible) end
for i=11,20 do assert(not created[i].Visible) end
state.espHealthGradientLayers=0
state.updateHealthGradient(shapes,true,1); assert(state.healthGradientLayerCount()==1)
assert(created[1].Visible); for i=2,20 do assert(not created[i].Visible) end
state.updateHealthGradient(shapes,false,0); for _,line in ipairs(created) do assert(not line.Visible) end
''')

run('ESP preview mirrors health gradient layers and NPC outline/glow', '''
local function value(x) return {x=x,Lerp=function(self,other,t) return value(self.x+(other.x-self.x)*t) end} end
local Color3={fromRGB=function(r,g,b) return value(g/255) end}
local UDim2={fromOffset=function(x,y) return {X=x,Y=y} end}
local Library={OVXVersion='V3'}
local npcStyle={bottom=value(0.2),top=value(0.8),middle=value(0.9),background='npc background',outline='npc outline',glow='npc glow',thickness=4,backgroundEnabled=true,outlineEnabled=true,glowEnabled=true}
local state={espHealthThickness=2,espSeparateColors=false,espHealthGradient=true,espHealthGradientLayers=4,espHealthGlow=false,espGlowSize=6,
    espStyles={healthBottom={color=value(0)},healthTop={color=value(1)}},
    healthOptions={background=true,backgroundColor='shared background',outline=false,outlineColor='shared outline',glowColorEnabled=false,glowColor='shared glow',color=function(low,high,t,middle)
        local center=middle or value(0.5)
        if t<=0.5 then return low:Lerp(center,t*2) end
        return center:Lerp(high,(t-0.5)*2)
    end},
    botEsp={healthBarPresentation=function() return false,'Left' end,healthPresentation=function() return false,'Left' end,
        healthBarStyleFor=function(isNpc) return isNpc and npcStyle or nil end}}
local objects, renderHealth={}, nil
local function register(id,name,fn) if id=='health' then renderHealth=fn end end
local function text() end
local function makeContext()
    local ctx={entity={EntityType='Player',Humanoid={Health=100,MaxHealth=100},Model={}},
        bounds={x=10,y=20,w=20,h=100},memory=nil,now=0}
    function ctx.object(key,class)
        if not objects[key] then objects[key]={Class=class,Visible=false} end
        return objects[key]
    end
    return ctx
end
local settings={espHealthBar=true,health=false,distance=false,weapon=false}
''', fragment('function state.healthGradientLayerCount()', '\nlocal function removePlayer(player)') + '\n' + fragment('    function state.healthBarPalette(isNpc)', '    function health.ratio(') + '\n' + fragment('    register("health", "Health", function(ctx, settings)', '    register("weapon", "Weapon", function(ctx, settings)'), '''
local ctx=makeContext(); renderHealth(ctx,settings)
assert(not objects.bar.Visible and objects.background.BackgroundColor3=='shared background' and objects.bar.Size.X==2)
for i=1,4 do assert(objects['bar_segment_'..i].Visible) end
for i=5,20 do assert(not objects['bar_segment_'..i].Visible) end
assert(objects.bar_segment_1.BackgroundColor3.x < objects.bar_segment_4.BackgroundColor3.x)
state.healthOptions.background=false; objects.background.Visible=true; renderHealth(ctx,settings); assert(not objects.background.Visible)
state.healthOptions.background=true; renderHealth(ctx,settings); assert(objects.background.Visible and objects.background.BackgroundColor3=='shared background')
ctx.entity.EntityType='NPC'
for _,object in pairs(objects) do object.Visible=false end
renderHealth(ctx,settings)
assert(not objects.bar.Visible and objects.background.BackgroundColor3=='npc background' and objects.bar.Size.X==4)
assert(objects.bar_segment_1.Size.X==4 and objects.bar_segment_1.BackgroundColor3.x < objects.bar_segment_4.BackgroundColor3.x)
assert(math.abs(objects.bar_segment_2.BackgroundColor3.x-0.725)<0.001)
assert(objects.outline.Visible and objects.outline.BackgroundColor3=='npc outline' and objects.outline.ZIndex==202)
assert(objects.glow.Visible and objects.glow.BackgroundColor3=='npc glow' and objects.glow.ZIndex==201)
npcStyle.backgroundEnabled=false; objects.background.Visible=true; renderHealth(ctx,settings); assert(not objects.background.Visible and objects.outline.Visible and objects.glow.Visible)
npcStyle.backgroundEnabled=true; npcStyle.outlineEnabled=false; npcStyle.glowEnabled=false
for _,object in pairs(objects) do object.Visible=false end; renderHealth(ctx,settings); assert(not objects.outline.Visible and not objects.glow.Visible)
npcStyle.outlineEnabled=true; npcStyle.glowEnabled=true
ctx.entity.EntityType='Player'; Library.OVXVersion='V2'; state.espHealthGradientLayers=1
for _,object in pairs(objects) do object.Visible=false end
renderHealth(ctx,settings)
assert(not objects.bar.Visible and objects.background.BackgroundColor3=='shared background' and objects.bar.Size.X==2)
assert(not objects.outline.Visible and not objects.glow.Visible)
for i=1,10 do assert(objects['bar_segment_'..i].Visible) end
for i=11,20 do assert(not objects['bar_segment_'..i].Visible) end
''')

run('player material chams reversible lifecycle', '''
local state={espColor=function() return 'chams' end}
local Enum={Material={Neon='neon',ForceField='force',Glass='glass',SmoothPlastic='plastic'}}
local controls={}; local visual={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function(_,o) controls[o.Flag]=o.Callback end}
local heartbeat={}; local removing={}; local Library={}
function Library:Connection(signal,fn) signal.fn=fn end
local RunService={Heartbeat=heartbeat}; local Players={PlayerRemoving=removing,GetPlayers=function() return {} end}; local Client={}
local function makePart(name,material,color,transparency,tool)
 local p={Name=name,Material=material,Color=color,Transparency=transparency,tool=tool,Parent=true}
 function p:IsA(s) return s=='BasePart' end
 function p:FindFirstAncestorOfClass(s) return self.tool and s=='Tool' end
 return p
end
local body=makePart('Torso','cloth','old',0,false)
local hidden=makePart('Invisible','cloth','hidden',1,false)
local root=makePart('HumanoidRootPart','cloth','root',0,false)
local tool=makePart('Gun','cloth','gun',0,true)
local character={Parent=true}; function character:GetDescendants() return {body,hidden,root,tool} end
local player={Character=character}
''', fragment('-- Player material chams, independent', '\n-- Backtrack world categories'), '''
controls.esp_material_chams(true); local r=state.playerMaterial; r.apply(player,character)
assert(body.Material=='neon' and body.Color=='chams' and hidden.Color=='hidden' and root.Color=='root' and tool.Color=='gun')
body.Color='external'; r.apply(player,character); assert(body.Color=='chams')
controls.esp_material_type('Glass'); r.apply(player,character); assert(body.Material=='glass')
controls.esp_material_chams(false); assert(body.Material=='cloth' and body.Color=='external' and r.players[player]==nil)
controls.esp_material_chams(true); r.apply(player,character); body.Color='other-feature'; r.clear(); assert(body.Color=='other-feature' and body.Material=='cloth')
r.apply(player,character); body.tool=true; r.apply(player,character); assert(body.Material=='cloth' and body.Color=='other-feature')
body.tool=false; r.apply(player,character); removing.fn(player); assert(body.Material=='cloth' and body.Color=='other-feature')
''')

run('Tomboy crosshair stays static and optional local name is safe', '''
local state={crosshairGeometry='Tomboy',crosshairSpeed=6,crosshairLocalName=true}; local Client={Name='Alice'}; local display={Dropdown=function() end}
''', fragment('function state.crosshairAngularSpeed()', 'function state.crosshairCenter(camera)'), '''
assert(state.crosshairAngularSpeed()==0 and state.crosshairLocalNameText()=='Alice')
state.crosshairGeometry='Gamesense'; assert(state.crosshairAngularSpeed()==6)
state.crosshairLocalName=false; assert(state.crosshairLocalNameText()=='')
''')

run('Pin.Reta crosshair geometry', '''
local state={}
''', fragment('function state.pinCrosshairDistances(', '\ndisplay:Label({Message = "Crosshair color"}'), '''
local inner,outer=state.pinCrosshairDistances(25,5,0,false,false); assert(inner==5 and outer==25)
inner,outer=state.pinCrosshairDistances(25,5,0,true,false); assert(inner==4 and outer==25)
inner,outer=state.pinCrosshairDistances(25,0,0,true,false); assert(inner==inner and inner~=math.huge and inner~=-math.huge)
inner,outer=state.pinCrosshairDistances(25,5,0,false,true); assert(inner==4 and outer==25)
''')

run('Pin.Reta phase and logo fade timing', '''
local state={crosshairPinSpeed=3,crosshairLogoFade=0.5}
''', fragment('function state.pinCrosshairAdvance(dt)', '\ndisplay:Label({Message = "Crosshair color"}'), '''
local angle,alpha=state.pinCrosshairAdvance(0.5); assert(angle==1.5 and alpha==1 and not state.crosshairPinReverse)
angle,alpha=state.pinCrosshairAdvance(0.2); assert(math.abs(angle-2.1)<0.0001 and alpha==1 and state.crosshairPinReverse)
angle,alpha=state.pinCrosshairAdvance(0.7); assert(alpha<0.0001 and state.crosshairPinReverse)
angle,alpha=state.pinCrosshairAdvance(0.3); assert(alpha==0 and not state.crosshairPinReverse)
state.crosshairPinAngle=89; angle=state.pinCrosshairAdvance(1); assert(angle==0)
local before=state.crosshairPinAngle; state.pinCrosshairAdvance(-1); assert(state.crosshairPinAngle==before)
''')

run('Pin and Tomboy rapid delay plus Force Auto settings are guarded and restored', '''
local seen={}; local settings={FireRate=0.4,FireMode='Semi',AimInSpeed=0.2,AimOutSpeed=0.3,FireModes={'Semi'}}
local owner={updateClient=function(values) seen.fireRate=values.FireRate; seen.fireMode=values.FireMode; return 'ok' end}
local wrappedFrameworks={}; local savedGunFields=setmetatable({}, {__mode='k'})
local function getgc() return {owner} end
local warnings={}; local function warn(message) table.insert(warnings,message) end
local definitions={}; local weaponMods={}
function weaponMods:Toggle(options) definitions[options.Flag]=options.Callback end
function weaponMods:Slider(options) definitions[options.Flag]=options end
local Combat={Section=function() return weaponMods end}
local state={createAmmoRecoil=function() end}; local Library={Flags={}}
''', fragment('local gunSettings = {rapid = false', '-- Pin.Reta/Tomboy advance camera viewmodel Equip tracks;'), '''
assert(#wrappedFrameworks==0)
local delay=definitions.gun_delay
assert(delay.Min==0.01 and delay.Max==1.0 and delay.Decimal==0.01 and delay.Default==0.05)
delay.Callback(0.05); definitions.gun_rapid(true); definitions.gun_force_auto(true)
assert(#wrappedFrameworks==1)
owner.updateClient(settings); assert(seen.fireRate==0.05 and seen.fireMode=='Auto')
delay.Callback(0.12); owner.updateClient(settings); assert(seen.fireRate==0.12 and seen.fireMode=='Auto')
definitions.gun_force_auto(false)
assert(settings.FireRate==0.4 and settings.FireMode=='Semi')
owner.updateClient(settings); assert(seen.fireRate==0.12 and seen.fireMode=='Semi')
definitions.gun_rapid(false)
assert(settings.FireRate==0.4 and settings.FireMode=='Semi')
owner.updateClient(settings); assert(seen.fireRate==0.4 and seen.fireMode=='Semi')
local missing={FireRate=0.25}; definitions.gun_force_auto(true); owner.updateClient(missing); assert(missing.FireMode==nil)
definitions.gun_force_auto(false); assert(missing.FireRate==0.25 and missing.FireMode==nil)
''')

run('targeted Backtrack weapon spring overrides', '''
local now=10; local os={clock=function() return now end}; local state={}; local gunSettings={obstruction=false}; local function warn() end
local zero={}; local originalPosition={}; local Vector3={zero=zero}
local function typeof(v) return (v==zero or v==originalPosition) and 'Vector3' or type(v) end
local sway={Force=3,Speed=4,Position=originalPosition}; local wall={Force=8,Speed=9}; local lean={Force=50,Speed=4}
local springs={sway=sway,wallTouchTilt=wall,leanAlpha=lean}; local owner={springs=springs}
local objects={owner}; local function getgc() return objects end
local controls={}; local weaponMods={Toggle=function(_,o) controls[o.Flag]=o.Callback end}
local Library={Connection=function() end}; local RunService={Heartbeat={}}
''', fragment('-- Backtrack identifies the weapon framework', '\nlocal overlay = {}'), '''
local r=state.weaponSpring
controls.gun_spring_no_sway(true); controls.gun_spring_instant_lean(true); gunSettings.obstruction=true; r.update()
assert(sway.Force==0 and sway.Speed==0 and sway.Position==zero and wall.Force==0 and lean.Force==25 and lean.Speed==50)
wall.Force=11; r.update(); assert(wall.Force==0)
controls.gun_spring_no_sway(false); assert(sway.Force==3 and sway.Speed==4 and sway.Position==originalPosition and wall.Force==0)
gunSettings.obstruction=false; controls.gun_spring_instant_lean(false); assert(wall.Force==11 and wall.Speed==9 and lean.Force==50 and lean.Speed==4)
controls.gun_spring_no_sway(true); now=now+4; r.update(); assert(sway.Force==0)
objects={}; now=now+4; r.update(); assert(sway.Force==3 and sway.Position==originalPosition and next(r.saved)==nil)
''')

run('Backtrack box projection and distance formatting', '''
local state={espBoxSizing='Static',espStaticWidth=3.6,espStaticHeight=5}
local mt={}; mt.__index=mt
function mt.__add(a,b) return setmetatable({X=a.X+b.X,Y=a.Y+b.Y,Z=a.Z+b.Z},mt) end
function mt.__sub(a,b) return setmetatable({X=a.X-b.X,Y=a.Y-b.Y,Z=a.Z-b.Z},mt) end
function mt.__mul(a,b) return setmetatable({X=a.X*b,Y=a.Y*b,Z=a.Z*b},mt) end
local Vector3={new=function(x,y,z) return setmetatable({X=x,Y=y,Z=z},mt) end}
local Vector2={new=function(x,y) return {X=x,Y=y} end}
local root={Position=Vector3.new(100,100,10)}
local camera={WorldToViewportPoint=function(_,p) return p,true end}
local part={Size=Vector3.new(2,2,2),CFrame={PointToWorldSpace=function(_,v) return root.Position+v end},IsA=function() return true end}
local char={FindFirstChild=function(_,name) return name=='Head' and part or nil end}
''', fragment('function state.espBoundingBox(', '\n-- Pin.Reta exposes independent opacity').split('-- Backtrack text casing, optional')[0] + '\n' + fragment('function state.formatEspDistance(', '\n-- Pin.Reta exposes independent opacity'), '''
local pos,size=state.espBoundingBox(camera,char,root); assert(math.abs(size.Y-6)<0.001 and math.abs(size.X-4.32)<0.001)
state.espBoxSizing='Dynamic'; state.espDynamicPadding=1; pos,size=state.espBoundingBox(camera,char,root)
assert(pos.X==99 and pos.Y==99 and size.X==2 and size.Y==4)
local function limb(x,y)
 local center=Vector3.new(x,y,10)
 return {Size=Vector3.new(2,2,2),CFrame={PointToWorldSpace=function(_,v) return center+v end},IsA=function(_,kind) return kind=='BasePart' end}
end
local parts={Head=limb(100,104),Torso=limb(100,101),['Left Arm']=limb(96,101),['Right Arm']=limb(104,101),['Left Leg']=limb(98,97),['Right Leg']=limb(102,97)}
local rig={FindFirstChild=function(_,n) return parts[n] end}
for _,kind in ipairs({'player','NPC'}) do
 pos,size=state.espBoundingBox(camera,rig,root); assert(pos.X==95 and pos.Y==96 and size.X==10 and size.Y==9,kind)
end
parts['Right Arm']=nil; pos,size=state.espBoundingBox(camera,rig,root); assert(pos.X==95 and size.X==8)
parts.UpperTorso=limb(100,100); parts.LeftFoot=limb(99,96)
pos,size=state.espBoundingBox(camera,rig,root); assert(pos.X==98 and pos.Y==95 and size.X==3 and size.Y==10)
local invisible={WorldToViewportPoint=function(_,p) return p,false end}; assert(state.espBoundingBox(invisible,rig,root)==nil)
state.espBoxSizing='Legacy'; assert(state.espBoundingBox(camera,rig,root)==nil)
assert(state.formatEspDistance(300)=='99m'); state.espDistanceUnit='Studs'; state.espDistanceSuffix=false; assert(state.formatEspDistance(300)=='300')
''')

run('world ESP categories and corpse formatting', '''
local Color3={new=function(...) return {...} end,fromRGB=function(...) return {...} end}; local Vector2={new=function(x,y) return {X=x,Y=y} end}
local controls={}; local section={Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Toggle=function(_,o) controls[o.Flag]=o.Callback end,TextBox=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}
local Visuals={Section=function() return section end}; local state={fontSize=14,espFont=0,formatEspDistance=function(d) return tostring(d)..'st' end}; state.organizeSection=function(_,s) return s end
local worldOverlay={}; local Client={Name='Me'}
local function drawing(_,props) return props end
local vec={}; vec.__index=vec; function vec.__sub(a,b) return {Magnitude=math.abs(a.x-b.x)} end
local function point(x) return setmetatable({x=x},vec) end
local model={Name='Me',Parent=true}; function model:IsA(t) return t=='Model' end; function model:GetPivot() return {Position=point(20)} end
local camera={CFrame={Position=point(0)},WorldToViewportPoint=function() return {X=100,Y=200,Z=1},true end}; local seen={}
''', fragment('-- Backtrack world categories', '\nlocal display = Misc:Section'), '''
controls.world_corpse_self_opacity(40); controls.world_font_corpse('Plex'); controls.world_custom_size_corpse(true); controls.world_size_corpse(22); controls.world_distance_corpse(true); controls.world_corpse_self(true); state.worldEsp.mark(model,'corpse',camera,seen)
local text=worldOverlay[model]; assert(seen[model] and text.Visible and text.Text=="Me's corpse [20st]" and text.Color==state.worldEsp.selfColor and text.Font==2 and text.Size==22 and text.Transparency==0.4)
controls.world_font_corpse('Global'); controls.world_custom_size_corpse(false); state.worldEsp.mark(model,'corpse',camera,seen); assert(text.Font==0 and text.Size==14)
controls.world_name_corpse(false); state.worldEsp.mark(model,'corpse',camera,seen); assert(text.Text=='20st')
controls.world_distance_corpse(false); state.worldEsp.mark(model,'corpse',camera,seen); assert(not text.Visible)
for _,kind in ipairs({'corpse','item','vehicle','exit','heli'}) do controls['world_font_'..kind]('System'); controls['world_custom_size_'..kind](true); controls['world_size_'..kind](25); local font,size=state.worldEsp.textStyle(state.worldEsp.styles[kind],0,14); assert(font==1 and size==25) end
controls.world_name_corpse(true); controls.world_esp_range(10); state.worldEsp.mark(model,'corpse',camera,seen); assert(not text.Visible)
''')

run('ESP flags tolerate missing data and report observations', '''
local state={espStyles={flagKd={},flagVisible={},flagDesync={},flagTransparent={}}}
local function text() return setmetatable({}, {__newindex=function(t,k,v) if k=='Visible' then assert(type(v)=='boolean') end; rawset(t,k,v) end}) end
local objects={flagKd=text(),flagVisible=text(),flagDesync=text(),flagTransparent=text()}
local shapes={isVisible=true}; local verified={kind='vector'}
local function typeof(v) return v==verified and 'Vector3' or type(v) end
local root={Position=setmetatable({}, {__sub=function() return {Magnitude=8} end})}
local head={Transparency=1,IsA=function(_,t) return t=='BasePart' end}
local character={FindFirstChild=function() return head end}
local status=nil
local function update(status)
''', fragment('                    local visibleOutline = state.espVisibleOutline and shapes.isVisible', '                    for key, obj in pairs(objects) do'), '''
end
update(nil); assert(objects.flagKd.Visible==false and objects.flagDesync.Visible==false)
for _,style in pairs(state.espStyles) do style.enabled=true end
local stats={GetAttribute=function(_,key) if key=='Kills' then return 10 elseif key=='Deaths' then return 2 end end}
local uac={GetAttribute=function() return verified end}; local journey={FindFirstChild=function() return stats end}
local data={FindFirstChild=function(_,name) return name=='Journey' and journey or name=='UAC' and uac end}
update(data); assert(objects.flagKd.Text=='5.00 K/D' and objects.flagKd.Visible)
assert(objects.flagVisible.Visible and objects.flagDesync.Text=='Position Δ 8.0' and objects.flagTransparent.Text=='Head transparent')
''')

run('dynamic item picker preserves config during population', '''
local Options={Dynamic=true}; local MultiBox={AllItems={},Value={}}
''', fragment('            function MultiBox:Set(Values)', '            function MultiBox:SetVisible(Bool)'), '''
MultiBox:Set({'rifle','bandage'}); local saved=MultiBox:Get(); assert(#saved==2 and table.find(saved,'rifle'))
local item={active=false}; function item:Activate() self.active=true end; function item:Deactivate() self.active=false end
MultiBox.AllItems.rifle=item; MultiBox.Value={'rifle'}; MultiBox.Pending.rifle=nil
saved=MultiBox:Get(); assert(#saved==2 and table.find(saved,'bandage'))
MultiBox:Set({}); assert(not item.active and #MultiBox:Get()==1) -- fake item does not update Value
assert(not next(MultiBox.Pending))
''')

run('ESP box gradients reuse hide and cleanup', '''
local function color(x) return {x=x,Lerp=function(self,other,t) return color(self.x+(other.x-self.x)*t) end} end
local state={espBoxGradientTop=color(0),espBoxGradientBottom=color(1),espFillGradientTop=color(0),espFillGradientBottom=color(1),espBoxAlpha=0.7,espFillAlpha=0.4}
local Vector2={new=function(x,y) return {X=x,Y=y} end}; local made={}
local function drawing(kind,props) props.kind=kind; function props:Remove() self.removed=true end; table.insert(made,props); return props end
local player={}; local shapes={lines={}}; local playerShapes={[player]=shapes}
''', fragment('function state.espGradientColors(kind, isNpc)', '\nlocal function removePlayer(player)') + '\n' + fragment('local function removeShapes(player)', '\nlocal worldOverlay = {}'), '''
state.updateEspBoxGradient(shapes,true,true,{X=10,Y=20},{X=24,Y=48}); assert(#made==38 and #shapes.boxGradient==26 and #shapes.fillGradient==12)
assert(shapes.boxGradient[1].Visible and shapes.boxGradient[1].From.X==10 and shapes.boxGradient[2].From.X==34)
assert(shapes.fillGradient[1].Color.x < shapes.fillGradient[12].Color.x and shapes.fillGradient[1].Transparency==0.4)
state.boxGradientOpacity={enabled=true,top=0,bottom=1}; state.fillGradientOpacity={enabled=true,top=1,bottom=0}
state.updateEspBoxGradient(shapes,true,true,{X=10,Y=20},{X=24,Y=48}); assert(#made==38)
assert(shapes.boxGradient[25].Transparency==0 and shapes.boxGradient[26].Transparency==0.7 and shapes.boxGradient[1].Transparency<shapes.boxGradient[23].Transparency)
assert(shapes.fillGradient[1].Transparency>shapes.fillGradient[12].Transparency and shapes.fillGradient[12].Transparency>0)
state.boxGradientOpacity.enabled=false; assert(state.espGradientOpacity('box',0)==0.7)
state.updateEspBoxGradient(shapes,false,false,nil,nil); for _,o in ipairs(made) do assert(not o.Visible) end
removeShapes(player); for _,o in ipairs(made) do assert(o.removed) end
''')

run('NPC box and fill gradient endpoints stay isolated from players', '''
local function color(x) return {x=x,Lerp=function(self,other,t) return color(self.x+(other.x-self.x)*t) end} end
local state={espBoxGradientTop=color(0),espBoxGradientBottom=color(1),espFillGradientTop=color(10),espFillGradientBottom=color(11),espBoxAlpha=0.8,espFillAlpha=0.4}
state.boxGradientOpacity={enabled=true,top=1,bottom=0.5}; state.fillGradientOpacity={enabled=false,top=0,bottom=0}
local npcColors={box={color(2),color(3)},fill={color(4),color(5)}}
local stateBot={gradientColorsFor=function(kind,top,bottom) local o=npcColors[kind]; return o and o[1] or top,o and o[2] or bottom end,gradientOpacityFor=function(kind,t) return kind=='box' and (0.25+0.5*t) or (0.5-0.25*t) end}
state.botEsp=stateBot
local Vector2={new=function(x,y) return {X=x,Y=y} end}; local made={}
local function drawing(kind,props) props.kind=kind; function props:Remove() self.removed=true end; table.insert(made,props); return props end
''', fragment('function state.espGradientColors(kind, isNpc)', '\nfunction state.updateEspBoxGlow'), '''
local npc={}; state.updateEspBoxGradient(npc,true,true,{X=10,Y=20},{X=24,Y=48},true)
assert(npc.boxGradient[25].Color.x==2 and npc.boxGradient[26].Color.x==3)
assert(npc.fillGradient[1].Color.x>4 and npc.fillGradient[1].Color.x<5 and npc.fillGradient[12].Color.x<5)
assert(math.abs(npc.boxGradient[25].Transparency-0.2)<0.001 and math.abs(npc.boxGradient[26].Transparency-0.3)<0.001)
assert(npc.boxGradient[1].Transparency<npc.boxGradient[23].Transparency and npc.fillGradient[1].Transparency>npc.fillGradient[12].Transparency)
local player={}; state.updateEspBoxGradient(player,true,true,{X=10,Y=20},{X=24,Y=48},false)
assert(player.boxGradient[25].Color.x==0 and player.boxGradient[26].Color.x==1 and player.fillGradient[1].Color.x>10 and player.fillGradient[12].Color.x<11)
assert(math.abs(player.boxGradient[25].Transparency-0.8)<0.001 and math.abs(player.boxGradient[26].Transparency-0.4)<0.001)
state.updateEspBoxGradient(npc,false,false,nil,nil,true)
assert(not npc.boxGradient[1].Visible and not npc.fillGradient[1].Visible)
''')

run('ESP box glow cleanup', '''
local state={espBoxGlowSize=5,espBoxGlowOpacity=0.5,espBoxGlowColor='glow'}; local made={}
local Vector2={new=function(x,y) return {X=x,Y=y} end}
local function drawing(_,props) function props:Remove() self.removed=true end; table.insert(made,props); return props end
local player={}; local shapes={lines={}}; local playerShapes={[player]=shapes}
''', fragment('function state.updateEspBoxGlow(', '\nlocal function removePlayer(player)') + '\n' + fragment('local function removeShapes(player)', '\nlocal worldOverlay = {}'), '''
state.updateEspBoxGlow(shapes,true,{X=10,Y=20},{X=30,Y=40}); assert(#made==5 and made[1].Position.X==9 and made[5].Size.X==40)
assert(made[1].Transparency>made[5].Transparency); state.updateEspBoxGlow(shapes,false,nil,nil)
for _,o in ipairs(made) do assert(not o.Visible) end
removeShapes(player); for _,o in ipairs(made) do assert(o.removed) end
''')

run('inventory appearance opt-in and restore', '''
local function color(r,g,b) return string.format('%d,%d,%d',r,g,b) end
local Color3={fromRGB=color}; local state={}; local accent={}; local inner={}
function inner:FindFirstChild() return accent end
local inventoryHeader={Parent=inner}; local inventoryPanel={}; local created={}
local Instance={new=function() local x={}; table.insert(created,x); return x end}
local Library={Theme={Default={Accent='theme'}}}; local controls={}
local inventorySection={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}
''', fragment('-- Optional Pin.Reta appearance controls', '\nstate.inventoryScaleObject = Instance.new'), '''
controls.inventory_color_background('custom'); assert(inner.BackgroundColor3==color(27,27,27))
controls.inventory_custom_colors(true); assert(inner.BackgroundColor3=='custom' and accent.BackgroundColor3=='theme')
controls.inventory_color_accent('pink'); controls.inventory_glow(4); assert(accent.BackgroundColor3=='pink' and created[1].Thickness==4 and created[1].Transparency==0.55)
controls.inventory_custom_colors(false); controls.inventory_glow(0); assert(inner.BackgroundColor3==color(27,27,27) and accent.BackgroundColor3=='theme' and created[1].Transparency==1)
controls.inventory_drag(false); assert(state.inventoryDrag==false)
''')

run('NPC ESP tracking lifecycle', '''
local state={npcs=true}; local drawingSupported=true; local added,removed={},{}
local function addPlayer(p) table.insert(added,p) end
local function removePlayer(p) table.insert(removed,p) end
local bot={Name='Guard',IsA=function(_,t) return t=='Model' end,FindFirstChildOfClass=function(_,t) return t=='Humanoid' and {} end}
local nohum={IsA=function() return true end,FindFirstChildOfClass=function() return nil end}
local children={bot,nohum}; local zone={GetChildren=function() return children end}; local zones={GetChildren=function() return {zone} end}
local Workspace={FindFirstChild=function() return zones end}
local Library={Connection=function() end}; local RunService={Heartbeat={}}
''', fragment('-- Track source AiZones humanoid models', '\nlocal playersSection = PlayerTab:Section'), '''
local r=state.botEsp; r.update(); assert(#added==1 and r.entries[bot].isNpc and r.entries[bot].Character==bot)
r.update(); assert(#added==1 and #removed==0); children={}; r.update(); assert(#removed==1 and r.entries[bot]==nil)
children={bot}; r.update(); state.npcs=false; r.update(); assert(#added==2 and #removed==2 and next(r.entries)==nil)
''')

run('independent NPC ESP controls', '''
local Color3={new=function(...) return {...} end,fromRGB=function(...) return {...} end}; local state={botEsp={}}; local controls={}
local visual={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}
''', fragment('do\n    local bot = state.botEsp\n    bot.settings =', '\n-- A local, illustrative preview:'), '''
assert(state.botEsp.settings.names and not state.botEsp.settings.espBox)
controls.npc_separate(true); controls.npc_style_espBox(true); assert(state.botEsp.separate and state.botEsp.settings.espBox)
controls.npc_style_names(false); assert(not state.botEsp.settings.names)
local c={}; controls.npc_style_color(c); assert(state.botEsp.color==c)
assert(not state.botEsp.rangeEnabled and state.botEsp.range==1000); controls.npc_range_enabled(true); controls.npc_range(750); assert(state.botEsp.rangeEnabled and state.botEsp.range==750)
local bot=state.botEsp; assert(not bot.useComponentColors and bot.colorFor('name','base')=='base')
controls.npc_component_name('npcName'); controls.npc_component_box('npcBox'); controls.npc_component_enabled(true)
assert(bot.colorFor('name','base')=='npcName' and bot.colorFor('box','base')=='npcBox' and bot.colorFor('unknown','base')=='base')
controls.npc_separate(false); assert(bot.colorFor('name','base')=='base'); controls.npc_separate(true); controls.npc_component_enabled(false); assert(bot.colorFor('name','base')=='base')
assert(bot.opacityFor('name',0.7)==0.7); controls.npc_opacity_name(0); controls.npc_opacity_boxFill(20); controls.npc_opacity_enabled(true); assert(bot.opacityFor('name',0.7)==0 and bot.opacityFor('boxFill',0.5)==0.2 and bot.opacityFor('unknown',0.6)==0.6)
controls.npc_separate(false); assert(bot.opacityFor('name',0.7)==0.7); controls.npc_separate(true); controls.npc_opacity_enabled(false); assert(bot.opacityFor('name',0.7)==0.7)
assert(bot.fontFor('name',2)==2); controls.npc_font_name('UI'); controls.npc_font_enabled(true); assert(bot.fontFor('name',2)==0 and bot.fontFor('weapon',2)==2); controls.npc_font_name('Plex'); assert(bot.fontFor('name',0)==2); controls.npc_separate(false); assert(bot.fontFor('name',3)==3); controls.npc_separate(true); controls.npc_font_name('Shared'); assert(bot.fontFor('name',3)==3)
state.espHealthDamagedOnly=true; state.healthOptions={position='Center'}
local damaged,pos=bot.healthPresentation(true); assert(damaged and pos=='Center')
controls.npc_health_options_enabled(true); controls.npc_health_options_damaged(false); controls.npc_health_options_position('Left')
damaged,pos=bot.healthPresentation(true); assert(not damaged and pos=='Left'); damaged,pos=bot.healthPresentation(false); assert(damaged and pos=='Center')
controls.npc_health_options_damaged(true); controls.npc_health_options_position('Center'); damaged,pos=bot.healthPresentation(true); assert(damaged and pos=='Center')
controls.npc_separate(false); state.espHealthDamagedOnly=false; state.healthOptions.position='Left'; damaged,pos=bot.healthPresentation(true); assert(not damaged and pos=='Left')
controls.npc_separate(true)
local boxTop,fillBottom={},{}; controls.npc_gradient_box_top_color(boxTop); controls.npc_gradient_fill_bottom_color(fillBottom)
assert(not bot.useGradientColors); controls.npc_gradient_colors_enabled(true)
local top,bottom=bot.gradientColorsFor('box','shared-top','shared-bottom'); assert(top==boxTop and bottom==bot.gradientColors.box.bottom)
top,bottom=bot.gradientColorsFor('fill','shared-top','shared-bottom'); assert(top==bot.gradientColors.fill.top and bottom==fillBottom)
controls.npc_gradient_opacity_box_top(25); controls.npc_gradient_opacity_box_bottom(75); controls.npc_gradient_opacity_fill_bottom(0); controls.npc_gradient_opacity_enabled(true)
assert(math.abs(bot.gradientOpacityFor('box',0)-0.25)<0.001 and math.abs(bot.gradientOpacityFor('box',1)-0.75)<0.001 and math.abs(bot.gradientOpacityFor('fill',1)-0)<0.001)
controls.npc_separate(false); top,bottom=bot.gradientColorsFor('box','shared-top','shared-bottom'); assert(top=='shared-top' and bottom=='shared-bottom' and bot.gradientOpacityFor('box',0)==1)

''')

run('NPC health-bar animation override inherits player settings', '''
local state={botEsp={separate=true}}; local bot=state.botEsp; local controls={}
local visual={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {} end}
local health={animate=true,duration=0.2,curve=false,easing='Circular',direction='InOut'}
local Enum={EasingStyle={Quad='quad',Circular='circular'},EasingDirection={Out='out',InOut='inout'}}; local eased
local TweenService={GetValue=function(_,p,style,direction) eased={style,direction}; return p*p end}
''', fragment('-- Backtrack also configures player/bot health-bar animation separately.', '\n\nend\n-- Share the replicated') + fragment('    function health.ratio(shapes, character, target, now, override)', '    function health.testAnimation'), '''
assert(not bot.healthBarOverride and not bot.healthBarOptions.animate and bot.healthBarOptions.duration==0.2)
assert(bot.healthBarPresentation(true)==nil and bot.healthBarPresentation(false)==nil)
local character={}; local shared={}
assert(health.ratio(shared,character,1,0,bot.healthBarPresentation(true))==1)
assert(health.ratio(shared,character,0,1,bot.healthBarPresentation(true))==1)
assert(math.abs(health.ratio(shared,character,0,1.1,bot.healthBarPresentation(true))-0.5)<0.001)
controls.npc_health_bar_options_enabled(true); controls.npc_health_bar_animate(false)
local disabled=bot.healthBarPresentation(true); assert(disabled==bot.healthBarOptions and not disabled.animate)
local noAnimation={}; assert(health.ratio(noAnimation,character,1,2,disabled)==1 and health.ratio(noAnimation,character,0,2.1,disabled)==0)
controls.npc_health_bar_animate(true); controls.npc_health_bar_animation_time(0.4); controls.npc_health_bar_curve(true)
controls.npc_health_bar_curve_style('Quad'); controls.npc_health_bar_curve_direction('Out')
local npc=bot.healthBarPresentation(true); assert(npc.animate and npc.duration==0.4 and npc.curve and npc.easing=='Quad' and npc.direction=='Out')
local npcShapes={}; assert(health.ratio(npcShapes,character,1,3,npc)==1 and health.ratio(npcShapes,character,0,3,npc)==1)
assert(math.abs(health.ratio(npcShapes,character,0,3.2,npc)-0.75)<0.001 and eased[1]=='quad' and eased[2]=='out')
local playerShapes={}; assert(health.ratio(playerShapes,character,1,4,bot.healthBarPresentation(false))==1)
assert(health.ratio(playerShapes,character,0,4,bot.healthBarPresentation(false))==1)
assert(math.abs(health.ratio(playerShapes,character,0,4.1,bot.healthBarPresentation(false))-0.5)<0.001)
bot.separate=false; assert(bot.healthBarPresentation(true)==nil)
''')

run('NPC health-bar appearance override requires separate NPC settings', '''
local Color3={new=function(...) return {...} end,fromRGB=function(...) return {...} end}
local state={botEsp={separate=true}}; local controls={}; local bot=state.botEsp
local visual={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,
    Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}
''', fragment('    -- Backtrack exposes health-bar colors and thickness separately per ESP category.', '    -- Backtrack also configures player/bot health-bar animation separately.'), '''
local style=bot.healthBarStyle
assert(not bot.healthBarStyleOverride and bot.healthBarStyleFor(true)==nil and bot.healthBarStyleFor(false)==nil)
local bottom,top,middle,background,outline,glow={},{},{},{},{},{}
assert(style.backgroundEnabled and not style.outlineEnabled and not style.glowEnabled)
controls.npc_health_bar_style_enabled(true)
controls.npc_health_bar_background_enabled(false); controls.npc_health_bar_outline_enabled(true); controls.npc_health_bar_glow_enabled(true)
controls.npc_health_bar_bottom_color(bottom); controls.npc_health_bar_top_color(top); controls.npc_health_bar_middle_color(middle)
controls.npc_health_bar_background_color(background); controls.npc_health_bar_outline_color(outline); controls.npc_health_bar_glow_color(glow)
controls.npc_health_bar_thickness(7)
assert(bot.healthBarStyleFor(true)==style and style.bottom==bottom and style.top==top and style.middle==middle)
assert(style.background==background and style.outline==outline and style.glow==glow and style.thickness==7)
assert(not style.backgroundEnabled and style.outlineEnabled and style.glowEnabled)
assert(bot.healthBarStyleFor(false)==nil)
bot.separate=false; assert(bot.healthBarStyleFor(true)==nil)
bot.separate=true; controls.npc_health_bar_style_enabled(false); assert(bot.healthBarStyleFor(true)==nil)
''')

run('NPC health-bar palette, gradient, outline and glow stay isolated', '''
local function color(x) return {x=x,Lerp=function(self,other,t) return color(self.x+(other.x-self.x)*t) end} end
local Color3={fromRGB=function(r,g,b) return color(g/255) end}
local Library={OVXVersion='V3'}
local style={bottom=color(2),top=color(10),middle=color(8),background='npc background',outline='npc outline',glow='npc glow',thickness=4,backgroundEnabled=false,outlineEnabled=true,glowEnabled=true}
local state={espSeparateColors=false,espHealthThickness=2,espHealthGradientLayers=4,espGlowSize=6,
    espStyles={healthBottom={color=color(0)},healthTop={color=color(1)}},
    botEsp={healthBarStyleFor=function(isNpc) return isNpc and style or nil end}}
local health={middleEnabled=true,middleColor=color(0.5),outline=true,outlineColor='shared outline',glowColorEnabled=false}
function health.color(low,high,t,middle)
    local center=middle or health.middleColor
    if not health.middleEnabled then return low:Lerp(high,t) end
    if t<=0.5 then return low:Lerp(center,t*2) end
    return center:Lerp(high,(t-0.5)*2)
end
state.healthOptions=health
local made={}
local function drawing(kind,props) props.kind=kind; table.insert(made,props); return props end
''', fragment('function state.updateHealthGlow(shapes, enabled, ratio, isNpc)', '\n-- Reusable health-bar segments') + '\n' + fragment('function state.healthGradientLayerCount()', '\nfunction state.espGradientColors(') + '\n' + fragment('    function state.healthBarPalette(isNpc)', '    function health.ratio(') + '\n' + fragment('    function health.updateOutline(shapes, visible, style)', '    visual:Toggle({Name = "Animate health bar"'), '''
local npcLow,npcHigh,npcMiddle,npcStyle=state.healthBarPalette(true)
assert(npcLow==style.bottom and npcHigh==style.top and npcMiddle==style.middle and npcStyle==style)
local playerLow,playerHigh,playerMiddle,playerStyle=state.healthBarPalette(false)
assert(playerStyle==nil and playerLow.x==0 and playerHigh.x==1 and playerMiddle.x==0.5)
local npc={healthBar={From=color(0),To=color(100),Color='npc bar'},healthBack={From='top',To='bottom'}}
state.updateHealthGradient(npc,true,1,true); assert(#npc.healthSegments==4 and npc.healthSegments[1].Thickness==4)
assert(npc.healthSegments[1].Color.x<npc.healthSegments[4].Color.x and math.abs(npc.healthSegments[2].Color.x-6.5)<0.001)
health.updateOutline(npc,true,npcStyle); assert(npc.healthOutline.Visible and npc.healthOutline.Color=='npc outline' and npc.healthOutline.Thickness==8)
npcStyle.outlineEnabled=false; health.updateOutline(npc,true,npcStyle); assert(not npc.healthOutline.Visible); npcStyle.outlineEnabled=true
state.updateHealthGlow(npc,true,1,true); assert(npc.healthGlow[1][1].Color=='npc glow' and npc.healthGlow[1][2].Color=='npc glow')
local player={healthBar={From=color(0),To=color(100),Color='player bar'},healthBack={From='top',To='bottom'}}
state.updateHealthGradient(player,true,1,false); assert(#player.healthSegments==4 and player.healthSegments[1].Thickness==2)
assert(player.healthSegments[1].Color.x==0.125 and player.healthSegments[4].Color.x==0.875)
health.updateOutline(player,true,nil); assert(player.healthOutline.Color=='shared outline' and player.healthOutline.Thickness==6)
state.updateHealthGlow(player,true,1,false); assert(player.healthGlow[1][1].Color=='player bar')
''')

run('ESP weapon icon visibility and source lookup', '''
local state={espWeaponIcon=false,espWeaponIconSize=22,espWeaponIconOpacity=0.75,espWeaponIconColor='white'}
local Vector2={new=function(x,y) return {X=x,Y=y} end}; local UDim2={fromOffset=function(x,y) return {X=x,Y=y} end}
local Enum={ResamplerMode={Default='default',Pixelated='pixel'}}
local made=0; local Instance={new=function() made+=1; return {} end}
local Library={UI={ScreenGUI={}}}; local icon={Image='rbxassetid://123',IsA=function(_,kind) return kind=='ImageLabel' end}
local props={FindFirstChild=function(_,key) return key=='ItemIcon' and icon end}
local item={FindFirstChild=function(_,key) return key=='ItemProperties' and props end}
local list={FindFirstChild=function(_,key) return key=='Rifle' and item end}
local ReplicatedStorage={FindFirstChild=function(_,key) return key=='ItemsList' and list end}
local shapes={}
''', fragment('function state.espWeaponIconAsset(weaponName)', '-- A local, illustrative preview:') + fragment('    function state.updateWeaponIcon(', '\nend\nvisual:Toggle({Name = "Text outline"'), '''
state.updateWeaponIcon(shapes,'Rifle',true,100,200); assert(made==0)
state.espWeaponIcon=true; state.updateWeaponIcon(shapes,'Rifle',true,100,200)
assert(made==1 and shapes.weaponIcon.Visible and shapes.weaponIcon.Image=='rbxassetid://123' and shapes.weaponIcon.ImageTransparency==0.25)
state.espWeaponIconPixelated=true; state.updateWeaponIcon(shapes,'Rifle',true,101,201); assert(made==1 and shapes.weaponIcon.ResampleMode=='pixel')
state.updateWeaponIcon(shapes,'Missing',true,0,0); assert(not shapes.weaponIcon.Visible)
''')

run('remaining slope override restores external values and respawns', """
local state={}; local Workspace={}; local hum={MaxSlopeAngle=45}; local character={FindFirstChildOfClass=function() return hum end}; local Client={Character=character}
local controls={}; local movement={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end}
local Library={Connection=function() end}; local RunService={Heartbeat={}}
""", fragment('-- Backtrack movement properties:', '\nmovement:Toggle({Name = "No fall damage"'), """
local r=state.extraMovement; controls.move_slope(true); assert(hum.MaxSlopeAngle==89)
hum.MaxSlopeAngle=12; r.update(); local old=hum; hum={MaxSlopeAngle=40}; r.update(); assert(old.MaxSlopeAngle==12 and hum.MaxSlopeAngle==89)
controls.move_slope(false); assert(hum.MaxSlopeAngle==40); r.clear(); assert(next(r.saved)==nil)
""")

run('water physics state restoration', '''
local state={}; local Enum={HumanoidStateType={Swimming='swim'}}
local function make(value) return {value=value,GetStateEnabled=function(self) return self.value end,SetStateEnabled=function(self,_,v) self.value=v end} end
local h=make(true); local Client={Character={FindFirstChildOfClass=function() return h end}}
local cb; local movement={Toggle=function(_,o) cb=o.Callback end}; local Library={Connection=function() end}; local RunService={Heartbeat={}}
''', fragment('do\n    local water = {enabled = false', '\n-- Backtrack blocks the local Health/Drowning remote'), '''
cb(true); assert(not h.value); local old=h; h=make(false); state.waterPhysics.update(); assert(old.value and not h.value)
cb(false); assert(not h.value); h=make(true); cb(true); h.value=true; cb(false); assert(h.value)
''')

run('scoped drowning hook', '''
local env={}; local function getgenv() return env end
local method='FireServer'; local caller=false; local installed; local calls=0
local function hookmetamethod(_,_,f) installed=f; return function(...) calls+=1; return 'forwarded' end end
local function newcclosure(f) return f end; local function getnamecallmethod() return method end; local function checkcaller() return caller end
local game={}; local state={}; local controls={}; local movement={Toggle=function(_,o) controls[o.Flag]=o.Callback end}
local callback; local Library={Flags={},Connection=function(_,_,f) callback=f end}; local RunService={Heartbeat={}}
local remote={IsA=function(_,s) return s=='RemoteEvent' end}; local health={FindFirstChild=function(_,n) return n=='Drowning' and remote end}
local Client={Character={FindFirstChild=function(_,n) return n=='Health' and health end}}
''', fragment('-- Backtrack blocks the local Health/Drowning remote', "\n-- Backtrack repeats Consume FireServer calls;"), '''
controls.no_drown(true); callback(); assert(state.drownHook.remote==remote); assert(installed(remote,250)==nil and calls==0)
assert(installed({},1)=='forwarded' and calls==1); caller=true; assert(installed(remote,1)=='forwarded' and calls==2)
caller=false; controls.no_drown(false); assert(installed(remote,1)=='forwarded' and calls==3)
''')

run('player ESP renders strict Roblox-like players and isolates failures', '''
local vec2={new=function(x,y) return {X=x,Y=y} end}; local Vector2=vec2
local vector={}; vector.__index=function(t,k) if k=='Magnitude' then return 10 end end
vector.__sub=function(a,b) return setmetatable({},vector) end
vector.__add=function(a,b) return setmetatable({},vector) end
local v=setmetatable({},vector); local Vector3={new=function() return v end}
local Color3={new=function() return 'color' end,fromRGB=function() return 'color' end}
local drawCount=0; local function drawing(_,p) drawCount+=1; p.TextBounds={X=10}; return p end
local function text() return {TextBounds={X=10}} end
local function objects() return {name=text(),secondaryName=text(),flagKd=text(),flagVisible=text(),flagDesync=text(),flagTransparent=text(),distance=text(),weapon=text(),health=text()} end
local good, bad = {}, {}
local root={Position=v}; local head={Position=v,Transparency=0,IsA=function() return true end}
local hum={Health=75,MaxHealth=100}; local char={FindFirstChild=function(_,n) if n=='HumanoidRootPart' then return root elseif n=='Head' then return head end end,FindFirstChildOfClass=function(_,n) if n=='Humanoid' then return hum end end}
setmetatable(good,{__index=function(_,k) if k=='Character' then return char elseif k=='Name' then return 'Good' elseif k=='DisplayName' then return 'Good' end; error('invalid member: '..k) end})
setmetatable(bad,{__index=function() error('broken player') end})
local realType=type; local function type(x) if x==good or x==bad then return 'userdata' end; return realType(x) end
local a,b=objects(),objects(); local overlay={[bad]=b,[good]=a}; local playerShapes={}; local skeletonLinks={{'Head','Head'}}
local style={opacity=1,outline=true,outlineColor='black',visibleOutlineColor='black'}
local styles={name=style,secondaryName=style,distance=style,weapon=style,health=style,flagKd={enabled=false,opacity=1,outline=true},flagVisible={enabled=false,opacity=1,outline=true},flagDesync={enabled=false,opacity=1,outline=true},flagTransparent={enabled=false,opacity=1,outline=true},boxOutline=style,skeleton=style}
local state={visualTimers={lastUpdate=0},refresh=0,esp=true,npcs=false,botEsp={},names=true,distance=true,health=true,weapon=true,outline=true,espStyles=styles,espFont=0,fontSize=14,maxDistance=1000,espBox=true,espHealthBar=true,espHealthThickness=2,espBoxAlpha=1,espFillAlpha=0.5,espColor=function() return 'color' end,formatEspDistance=function() return '10' end,updateWeaponIcon=function() end,updateEspBoxGradient=function() end,updateEspBoxGlow=function() end,updateHealthGlow=function() end,updateHealthGradient=function() end}
state.botEsp.healthPresentation=function(isNpc) return isNpc and state.botEsp.onlyDamaged or false, isNpc and state.botEsp.position or 'Left' end
state.healthOptions={background=true,backgroundColor='shared health background',outline=false,ratio=function(_,_,ratio) return ratio end}
function state.healthOptions.updateOutline(shapes,visible,style)
    local enabled=state.healthOptions.outline
    if style and style.outlineEnabled~=nil then enabled=style.outlineEnabled end
    shapes.testOutlineVisible=visible and enabled
end
state.updateHealthGlow=function(shapes,enabled) shapes.testHealthGlowVisible=enabled end
state.espWeaponName=function() return nil end
state.skeletonLinksFor=function() return skeletonLinks end
local camera={CFrame={Position=v},WorldToViewportPoint=function(_,p) return {X=100,Y=(p==v and 100 or 110),Z=10},true end}; local Workspace={CurrentCamera=camera}
-- Distinguish projected top and bottom to produce a valid box.
local i=0; function camera:WorldToViewportPoint(p) i+=1; return {X=100,Y=(i%3==2 and 80 or i%3==0 and 120 or 100),Z=10},true end
local ReplicatedStorage={FindFirstChild=function() return nil end}; local renderCallback; local Library={Errors={},Connection=function(_,_,f) renderCallback=f; f() end}; local RunService={RenderStepped={}}
local drawingSupported=true; local function playerHighKd() return false end; local function visibleTarget() return true end; local function typeof() return 'nil' end
local function warn(msg) print(msg) end
''', fragment('    function state.healthBarPalette(isNpc)', '    function health.ratio(') + '\n' + fragment('function state.renderSkeleton(', '-- Pin.Reta\'s health glow') + '\n' + fragment('Library:Connection(RunService.RenderStepped, function()\n    local camera = Workspace.CurrentCamera\n    if not camera or not drawingSupported then\n        if state.boxChams then for _, shapes in pairs(playerShapes) do pcall(state.boxChams.clear, shapes) end end\n        return\n    end\n    local now = os.clock()\n    if now - state.visualTimers.lastUpdate', '\nLibrary:Connection(RunService.RenderStepped, function()\n    local camera = Workspace.CurrentCamera\n    if not camera or not drawingSupported then\n        if state.worldEsp then state.worldEsp.hideIcons() end\n        for _, object in pairs(worldOverlay) do pcall(function() object.Visible = false end) end\n        return\n    end\n    if state.worldEsp and state.worldEsp.enabled == false then'), '''
assert(a.name.Visible and a.name.Text=='Good'); assert(a.distance.Visible and a.health.Text=='75')
assert(playerShapes[good].box.Visible and playerShapes[good].healthBar.Visible); assert(next(Library.Errors)~=nil)
local before=drawCount; assert(#playerShapes[good].lines==0); state.esp=false; local disabledOnly={}; overlay[disabledOnly]=objects(); renderCallback(); assert(playerShapes[disabledOnly]==nil); overlay[disabledOnly]=nil; assert(not a.name.Visible and not playerShapes[good].box.Visible and playerShapes[good].suspended and drawCount==before)
renderCallback(); assert(drawCount==before); state.esp=true; renderCallback(); assert(a.name.Visible and playerShapes[good].box.Visible and not playerShapes[good].suspended)
state.espSkeleton=true; renderCallback(); assert(#playerShapes[good].lines==1 and playerShapes[good].lines[1].Visible and drawCount==before+1)
state.espSkeleton=false; renderCallback(); assert(not playerShapes[good].lines[1].Visible and drawCount==before+1)
local npc={isNpc=true,Character=char,Name='Bot',DisplayName='Bot'}; local npcObjects=objects(); overlay[npc]=npcObjects; state.npcs=true
state.botEsp.rangeEnabled=true; state.botEsp.range=5; state.infiniteRange=true; renderCallback(); assert(a.name.Visible and not npcObjects.name.Visible)
state.botEsp.range=10; renderCallback(); assert(npcObjects.name.Visible and a.name.Visible)
state.botEsp.onlyDamaged=true; state.botEsp.position='Center'; hum.Health=100; renderCallback(); assert(not npcObjects.health.Visible and a.health.Visible and npcObjects.health.Center and not a.health.Center); hum.Health=75; renderCallback(); assert(npcObjects.health.Visible); state.botEsp.onlyDamaged=false; state.botEsp.position='Left'
state.botEsp.rangeEnabled=false; state.infiniteRange=false; state.maxDistance=5; renderCallback(); assert(not npcObjects.name.Visible and not a.name.Visible)
state.infiniteRange=true; renderCallback(); assert(npcObjects.name.Visible and a.name.Visible)
state.botEsp.separate=true; state.botEsp.settings=state; state.botEsp.color='baseNpc'; state.botEsp.opacityFor=function(_,fallback) return fallback end; state.botEsp.fontFor=function(_,fallback) return fallback end; state.botEsp.colorFor=function(key,fallback) return ({name='npcName',box='npcBox',skeleton='npcSkeleton'})[key] or fallback end
local npcHealthColor={Lerp=function() return 'npc health bar' end}
state.botEsp.healthBarStyleOverride=true
state.botEsp.healthBarStyle={bottom=npcHealthColor,top=npcHealthColor,middle=npcHealthColor,background='npc health background',outline='npc health outline',glow='npc health glow',thickness=4,backgroundEnabled=false,outlineEnabled=true,glowEnabled=true}
state.botEsp.healthBarStyleFor=function(isNpc) return isNpc and state.botEsp.separate and state.botEsp.healthBarStyleOverride and state.botEsp.healthBarStyle or nil end
state.espHealthGlow=false
state.espSkeleton=true; renderCallback(); assert(npcObjects.name.Color=='npcName' and playerShapes[npc].box.Color=='npcBox' and playerShapes[npc].lines[1].Color=='npcSkeleton' and a.name.Color=='color')
assert(not playerShapes[npc].healthBack.Visible and playerShapes[npc].healthBack.Color=='npc health background' and playerShapes[npc].testOutlineVisible and playerShapes[npc].testHealthGlowVisible)
assert(playerShapes[good].healthBack.Visible and playerShapes[good].healthBack.Color=='shared health background' and not playerShapes[good].testOutlineVisible and not playerShapes[good].testHealthGlowVisible)
state.botEsp.healthBarStyleOverride=false; state.healthOptions.background=false; state.healthOptions.outline=true; state.espHealthGlow=true; renderCallback()
assert(not playerShapes[npc].healthBack.Visible and playerShapes[npc].testOutlineVisible and playerShapes[npc].testHealthGlowVisible)
state.botEsp.healthBarStyleOverride=true; state.healthOptions.background=true; state.healthOptions.outline=false; state.espHealthGlow=false; renderCallback()
assert(not playerShapes[npc].healthBack.Visible and playerShapes[npc].testOutlineVisible and playerShapes[npc].testHealthGlowVisible)
state.botEsp.opacityFor=function(key,fallback) return ({name=0,box=0.3,boxFill=0.2,skeleton=0.4})[key] or fallback end; renderCallback(); assert(npcObjects.name.Transparency==0 and playerShapes[npc].box.Transparency==0.3 and playerShapes[npc].boxFill.Transparency==0.2 and playerShapes[npc].lines[1].Transparency==0.4 and a.name.Transparency==1)
state.botEsp.opacityFor=function(_,fallback) return fallback end; renderCallback(); assert(npcObjects.name.Transparency==1 and playerShapes[npc].box.Transparency==1)
state.botEsp.fontFor=function(key,fallback) return key=='name' and 2 or fallback end; renderCallback(); assert(npcObjects.name.Font==2 and a.name.Font==0); state.botEsp.fontFor=function(_,fallback) return fallback end; renderCallback(); assert(npcObjects.name.Font==0)
state.botEsp.colorFor=function(_,fallback) return fallback end; renderCallback(); assert(npcObjects.name.Color=='baseNpc' and playerShapes[npc].box.Color=='baseNpc')
overlay[npc]=nil; playerShapes[npc]=nil
local cleaned=0; state.boxChams={clear=function() cleaned+=1 end}; Workspace.CurrentCamera=nil; renderCallback(); assert(cleaned==2)
''')

run('target line fallback and visibility', '''
local callbacks={}; local Library={Connection=function(_,_,f) table.insert(callbacks,f) end}; local RunService={RenderStepped={}}
local vec={}; vec.__div=function(a,b) return {X=a.X/b,Y=a.Y/b} end
local Vector2={new=function(x,y) return {X=x,Y=y} end}
local camera={ViewportSize=setmetatable({X=800,Y=600},vec),WorldToViewportPoint=function() return {X=500,Y=320,Z=1},true end}
local Workspace={CurrentCamera=camera}; local targeting={line=true}; local targetLine={}; local part={Parent={},Position={}}
local fallback=true; local function findAimTarget(_,info) if info and fallback then return part end end
''', fragment('-- Keep the line independent from aim/trigger updates.', '\n-- error cannot permanently stop the panel from refreshing.'), '''
callbacks[1](); assert(targetLine.Visible and targetLine.From.X==400 and targetLine.To.X==500)
fallback=false; callbacks[1](); assert(not targetLine.Visible)
fallback=true; targeting.line=false; callbacks[1](); assert(not targetLine.Visible)
''')

run('drawing defaults opacity explicitly', '''
local Drawing={new=function() return {} end}
''', fragment('local function drawing(kind, properties)', '\n-- Shared by players'), '''
local o=drawing('Line',{Visible=true}); assert(o.Transparency==1 and o.Visible)
local p=drawing('Square',{Transparency=0.3}); assert(p.Transparency==0.3)
''')

run('Pin.Reta third person follows head and restores camera', '''
local Enum={CameraMode={Classic='classic'},CameraType={Custom='custom',Scriptable='script'},MouseBehavior={LockCenter='locked',Default='default'}}
local vec={}; vec.__index=function(t,k) if k=='Magnitude' then return math.sqrt(t.X*t.X+t.Y*t.Y+t.Z*t.Z) end end
vec.__add=function(a,b) return setmetatable({X=a.X+b.X,Y=a.Y+b.Y,Z=a.Z+b.Z},vec) end
local Vector3={new=function(x,y,z) return setmetatable({X=x,Y=y,Z=z},vec) end}; local CFrame={new=function(a,b) return {Position=a,lookAt=b} end}
local root={Position=Vector3.new(1,2,3)}; local head={Parent=true,IsA=function(_,v) return v=='BasePart' end,IsDescendantOf=function() return true end}; local humanoid={Health=100,Parent=true,IsDescendantOf=function() return true end}
local character={FindFirstChild=function(_,k) return k=='Head' and head or k=='HumanoidRootPart' and root end,FindFirstChildOfClass=function() return humanoid end}
local Client={Character=character,CameraMode='first',CameraMinZoomDistance=0.5,CameraMaxZoomDistance=20}
local camera={CameraType='script',CameraSubject=humanoid,CFrame={LookVector=Vector3.new(0,0.5,-1)}}; local Workspace={CurrentCamera=camera}
local UserInputService={MouseBehavior='default',GetFocusedTextBox=function() return nil end}; local state={}; local manipulation={}; local tpKill={}; local underground={}
local Library={UI={Faded=false,Viewing=false},Flags={},Connection=function() end}
local movement={Toggle=function(_,o) Library.Flags[o.Flag]={Set=function(_,v) o.Callback(v) end} end,Slider=function(_,o) o.Callback(o.Default) end}
local RunService={RenderStepped={}}
''', fragment('-- Pin.Reta uses the normal Roblox zoom camera', '\n-- Local camera only;'), '''
Library.Flags.third_person:Set(true); thirdPerson.update()
assert(camera.CameraSubject==head and camera.CameraType=='custom' and Client.CameraMinZoomDistance==10 and UserInputService.MouseBehavior=='default')
Library.UI.Faded=true; thirdPerson.update(); assert(UserInputService.MouseBehavior=='locked' and root.CFrame.lookAt.Z==2)
Library.UI.Faded=false; thirdPerson.update(); assert(UserInputService.MouseBehavior=='default')
local other={Parent=true}; state.spectating=true; camera.CameraSubject=other; thirdPerson.update(); assert(camera.CameraSubject==other and camera.CameraType=='custom')
state.spectating=false; camera.CameraSubject=humanoid; thirdPerson.update(); assert(camera.CameraSubject==head)
local otherCamera={CameraType='script',CameraSubject=humanoid,CFrame=camera.CFrame}; Workspace.CurrentCamera=otherCamera; thirdPerson.update(); assert(camera.CameraSubject==humanoid and otherCamera.CameraSubject==head)
local newHum={Health=100,Parent=true,IsDescendantOf=function() return true end}; local newHead={Parent=true,IsA=head.IsA}; local newChar={FindFirstChild=function(_,k) return k=='Head' and newHead or k=='HumanoidRootPart' and root end,FindFirstChildOfClass=function() return newHum end}; Client.Character=newChar; thirdPerson.update(); assert(otherCamera.CameraSubject==newHead)
Library.Flags.third_person:Set(false); assert(otherCamera.CameraSubject==newHum and otherCamera.CameraType=='script' and Client.CameraMode=='first' and Client.CameraMinZoomDistance==0.5 and Client.CameraMaxZoomDistance==20)
''')

run('third person defers restoration during freecam', '''
local Enum={CameraMode={Classic='classic'},CameraType={Custom='custom',Scriptable='script'},MouseBehavior={LockCenter='locked'}}
local head={Parent=true,IsA=function() return true end,IsDescendantOf=function() return true end}; local humanoid={Health=100,Parent=true}; local char={FindFirstChild=function(_,n) return n=='Head' and head or nil end,FindFirstChildOfClass=function() return humanoid end}
local Client={Character=char,CameraMode='first',CameraMinZoomDistance=0.5,CameraMaxZoomDistance=20}
local camera={CameraType='custom',CameraSubject=humanoid}; local Workspace={CurrentCamera=camera}; local state={}; local UserInputService={MouseBehavior='default',GetFocusedTextBox=function() end}
local manipulation={}; local tpKill={}; local underground={}; local Vector3={new=function() return {} end}
local Library={UI={Faded=false},Flags={},Connection=function() end}; local movement={Toggle=function(_,o) Library.Flags[o.Flag]={Set=function(_,v) o.Callback(v) end} end,Slider=function(_,o) o.Callback(o.Default) end}; local RunService={RenderStepped={}}
''', fragment('-- Pin.Reta uses the normal Roblox zoom camera', '\n-- Local camera only;'), '''
Library.Flags.third_person:Set(true); thirdPerson.update(); state.freecamOn=true; camera.CameraType='script'
Library.Flags.third_person:Set(false); assert(camera.CameraSubject==head and camera.CameraType=='script' and thirdPerson.cameraSaved~=nil)
state.freecamOn=false; camera.CameraType='custom'; thirdPerson.releaseCamera(); assert(camera.CameraSubject==humanoid and thirdPerson.cameraSaved==nil)
''')

run('Backtrack pickup aura range rate and corpse exclusions', '''
local vec={}; vec.__sub=function(a,b) return {Magnitude=math.abs(a.x-b.x)} end
local function point(x) return setmetatable({x=x},vec) end
local root={Position=point(0)}; local hum={Health=100}; local Client={Character={FindFirstChild=function() return root end,FindFirstChildOfClass=function() return hum end}}
local function item(pos,corpse) return {PrimaryPart={Position=point(pos)},IsA=function(_,k) return k=='Model' end,FindFirstChildOfClass=function() return corpse and {} or nil end} end
local near,far,corpse=item(4),item(20),item(2,true); local items={GetChildren=function() return {near,far,corpse} end}; local calls={}
local take={IsA=function(_,k) return k=='RemoteEvent' end,FireServer=function(_,a,b) table.insert(calls,{a,b}) end}
local Workspace={FindFirstChild=function(_,k) return k=='DroppedItems' and items end}; local remotes={FindFirstChild=function() return take end}; local ReplicatedStorage={FindFirstChild=function() return remotes end}
local state={}; local controls={}; local movement={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end}; local Library={Connection=function() end}; local RunService={Heartbeat={}}
''', fragment('-- Backtrack\'s DroppedItems/Remotes.Take pickup path', '\n-- Backtrack trader helpers'), '''
local p=state.pickupAura; p.scan(1); assert(#calls==0); controls.pickup_aura(true); p.scan(1); assert(#calls==1 and calls[1][1]==near and calls[1][2]==near.PrimaryPart.Position)
p.scan(1.5); assert(#calls==1); p.scan(2); assert(#calls==2); controls.pickup_aura(false); p.scan(4); assert(#calls==2)
''')

run('skin and hit hooks preserve projectile dispatch in both orders', '''
local env={__gamesense_delta_hitlog_hook_v1={installed=true,enabled=true,onProjectile=function() end},__gamesense_delta_skin_hook_v3={installed=true,enabled=true,change=function() end}}
local function getgenv() return env end; local game={}; local method=''; local isCaller=false
local function getnamecallmethod() return method end; local function setnamecallmethod(v) method=v end; local function checkcaller() return isCaller end
local function newcclosure(f) return f end; local function typeof(v) return type(v)=='table' and v.instance and 'Instance' or type(v) end
local tasks={}; local task={defer=function(f) table.insert(tasks,f); method='DeferSideEffect' end}
local calls={}; local base=function(object,...) table.insert(calls,{object=object,method=method,args=table.pack(...)}); return 'result', nil, 42 end
local chain=base; local function hookmetamethod(_,_,f) local old=chain; chain=f; return old end
local remotes={}; local projectile={instance=true,ClassName='RemoteEvent',Name='ProjectileInflict',Parent=remotes}; local skin={instance=true,ClassName='RemoteFunction',Name='ChangeSkin',Parent=remotes}
local unrelated={instance=true,ClassName='RemoteEvent',Name='ProjectileInflict',Parent={}}
local hitLogHookKey='__gamesense_delta_hitlog_hook_v2'
''', fragment('local function installSkinHook()', '\nlocal function skinFolder') + '\n' + fragment('local function installHitLogHook()', '\nlocal function updateHitHook'), '''
for order=1,2 do
    chain=base; calls={}; tasks={}; env.__gamesense_delta_hitlog_hook_v2=nil; env.__gamesense_delta_skin_hook_v4=nil
    local a,b
    if order==1 then a=assert(installSkinHook()); b=assert(installHitLogHook()) else b=assert(installHitLogHook()); a=assert(installSkinHook()) end
    assert(not env.__gamesense_delta_hitlog_hook_v1.enabled and not env.__gamesense_delta_skin_hook_v3.enabled)
    a.enabled=true; a.remote=skin; b.enabled=true; b.remotes=remotes; local observed=0
    b.onProjectile=function(part) observed+=1; assert(part=='part'); method='IsA'; error('observer error') end
    a.change=function() method='SetAttribute'; return false end
    method='FireServer'; local x,y,z=chain(projectile,'part',nil,'nonce',nil); assert(x=='result' and y==nil and z==42)
    assert(#calls==1 and calls[1].method=='FireServer' and calls[1].args.n==4 and calls[1].args[1]=='part' and calls[1].args[3]=='nonce' and observed==0)
    assert(#tasks==1); tasks[1](); assert(observed==1)
    method='InvokeServer'; chain(skin,'item','skin'); assert(calls[2].method=='InvokeServer' and calls[2].args[2]=='skin')
    a.change=function() method='SetAttribute'; return true end
    method='InvokeServer'; assert(chain(skin,'item','skin')==true and #calls==2)
    method='FireServer'; chain(unrelated,'part'); assert(#calls==3 and #tasks==1 and calls[3].method=='FireServer')
    isCaller=true; method='FireServer'; chain(projectile,'part'); assert(#calls==4 and #tasks==1); isCaller=false
    b.enabled=false; method='FireServer'; chain(projectile,'part'); assert(#calls==5 and #tasks==1)
end
''')

run('skin painting is confined to camera viewmodels', '''
local calls={}; local worldModel={Parent=true,IsA=function() return true end}; local viewModel={Parent=true,IsA=function() return true end}
local weapon={Name='Rifle'}; local active={Value=weapon,IsA=function() return true end,GetAttribute=function(_,n) return n=='SpoofedSkin' and 'Blue' end}
local itemInv={GetChildren=function() return {active} end}; local holding={Value=active}; local data={FindFirstChild=function(_,n) return n=='Holding' and holding end}
local character={FindFirstChild=function() table.insert(calls,'character searched'); return worldModel end}
local vm={Name='ViewModel',GetAttribute=function() return nil end,FindFirstChild=function(_,n) return n=='Rifle' and viewModel end}
local camera={GetChildren=function() return {vm} end}; local Workspace={CurrentCamera=camera}; local Client={Character=character,Name='Self'}
local skinState={enabled=true,lastPaint=0,painted={},library={},original=function() end,generation=1}; local skinHook={}; local state={}; local skinRetryAfter={}
local ReplicatedStorage={FindFirstChild=function() return {FindFirstChild=function() return nil end} end}; local function getSkinInventory() return itemInv,nil,data end
local function findSkinDefinition() return true end; local function applySelectedSkin(model,reference,wanted) table.insert(calls,model); assert(reference==active and wanted=='Blue'); return true end
local function discardSkinSnapshot() end; local function wrapSkinLibrary() end; local vmStyle={gun=false}; local lastSkinError
local os={clock=function() return 1 end}; local Library={Connection=function(_,_,f) f() end,Notify=function() end}; local RunService={Heartbeat={}}
''', fragment('Library:Connection(RunService.Heartbeat, function()\n    if not skinState.enabled then return end', '\n-- Backtrack uses distinct MainGui sound IDs'), '''
assert(#calls==1 and calls[1]==viewModel)
''')

run('feedback observer scheduler failure still forwards remote', '''
local env={}; local function getgenv() return env end; local game={}; local method='FireServer'; local wrapped
local function hookmetamethod(_,_,f) wrapped=f; return function(_,...) assert(method=='FireServer'); return ... end end
local function newcclosure(f) return f end; local function getnamecallmethod() return method end; local function setnamecallmethod(v) method=v end; local function checkcaller() return false end
local function typeof(x) return type(x)=='table' and 'Instance' or type(x) end; local task={defer=function() method='unrelated'; error('scheduler unavailable') end}; local remotes={}; local remote={Name='ProjectileInflict',Parent=remotes}
local hitLogHookKey='test'
''', fragment('local function installHitLogHook()', '\nlocal function updateHitHook'), '''
local manager=assert(installHitLogHook()); manager.enabled=true; manager.remotes=remotes; manager.onProjectile=function() error('must not run') end
local a,b=wrapped(remote,'part',42); assert(a=='part' and b==42 and method=='FireServer')
''')

run('Backtrack extra lighting lifecycle and replacement', '''
local state={}; local Color3={new=function(r,g,b) return {r,g,b} end}
local atm={Density=0.4,Offset=0.2,Color='origColor',Decay='origDecay',Glare=1,Haze=2}; local bloom={Intensity=2,Size=20,Threshold=0.2}
local Lighting={Brightness=5,FindFirstChildOfClass=function(_,c) if c=='Atmosphere' then return atm elseif c=='BloomEffect' then return bloom end end}
local callbacks={}; local world={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) callbacks[o.Flag]=o.Callback end} end}
local Library={Connection=function() end}; local RunService={Heartbeat={}}
''', fragment('-- Backtrack lighting options, scoped', '\nworld:Toggle({Name = "No fog"'), '''
local x=state.extraLighting; callbacks.lighting_extra_brightness(true); callbacks.lighting_extra_fog(true); callbacks.lighting_extra_bloom(true)
assert(Lighting.Brightness==2 and atm.Density==0 and atm.Offset==0 and bloom.Intensity==0.5)
callbacks.lighting_extra_density(0.8); assert(atm.Density==0.8); atm.Density=0.6; x.update(); assert(atm.Density==0.8)
local old=atm; atm={Density=0.1,Offset=0.1}; x.update(); assert(old.Density==0.6 and old.Offset==0.2 and atm.Density==0.8)
bloom.Intensity=7; callbacks.lighting_extra_bloom(false); assert(bloom.Intensity==7 and bloom.Size==20)
x.clear(); assert(Lighting.Brightness==5 and atm.Density==0.1 and atm.Offset==0.1 and next(x.saved)==nil)
''')

run('Backtrack facing indicator filters sorts and updates', '''
local vec={}; vec.__index=function(a,k) if k=='Magnitude' then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) elseif k=='Unit' then local m=a.Magnitude; return setmetatable({X=a.X/m,Y=a.Y/m,Z=a.Z/m},vec) elseif k=='Dot' then return function(x,y) return x.X*y.X+x.Y*y.Y+x.Z*y.Z end end end
vec.__sub=function(a,b) return setmetatable({X=a.X-b.X,Y=a.Y-b.Y,Z=a.Z-b.Z},vec) end
local Vector3={new=function(x,y,z) return setmetatable({X=x,Y=y,Z=z},vec) end}; local Color3={new=function() return 'white' end,fromRGB=function() return 'pink' end}; local UDim2={fromOffset=function(x,y) return {x,y} end}
local function part(pos,look) return {Position=pos,CFrame={LookVector=look},IsA=function() return true end} end
local origin=Vector3.new(0,0,0); local localHead=part(origin); local Client={Character={FindFirstChild=function() return localHead end}}
local function player(name,x,look)
 local head=part(Vector3.new(x,0,0)); local root=part(head.Position,look); local hum={Health=100}
 return {Name=name,Character={FindFirstChild=function(_,n) return n=='Head' and head or n=='HumanoidRootPart' and root end,FindFirstChildOfClass=function() return hum end}}
end
local facing=player('Facing',30,Vector3.new(-1,0,0)); local away=player('Away',40,Vector3.new(1,0,0)); local Players={GetPlayers=function() return {Client,facing,away} end}
local panel,header,text={},{},{}; local function createHudPanel() return panel,header,text end
local controls={}; local section={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function() end} end}
local Visuals={Section=function() return section end}; local state={}; local Library={Connection=function() end}; local RunService={Heartbeat={}}
''', fragment('-- Backtrack\'s look indicator uses a horizontal dot product', '\nlocal inventoryPanel, inventoryHeader'), '''
local l=state.lookIndicator; controls.look_indicator(true); assert(panel.Visible and text.Text:find('Facing') and not text.Text:find('Away'))
assert(l.measure(origin,origin,Vector3.new(1,0,0))==nil); assert(l.measure(origin,Vector3.new(3,0,0),Vector3.new(0,1,0))==nil)
assert(l.measure(origin,Vector3.new(3000,0,0),Vector3.new(-1,0,0))==nil)
controls.look_indicator(false); assert(not panel.Visible)
''')

run('terrain color overrides restore safely', '''
local state={}; local Enum={Material={Grass='Grass',Ground='Ground',LeafyGrass='LeafyGrass',Rock='Rock',Sand='Sand'}}
local values={Grass='original',Ground='ground',LeafyGrass='leaf',Rock='rock',Sand='sand'}
local terrain={GetMaterialColor=function(_,k) return values[k] end,SetMaterialColor=function(_,k,v) values[k]=v end}; local Workspace={Terrain=terrain}
local Color3={new=function() return 'white' end}; local controls={}; local world={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}
''', fragment('-- Backtrack terrain material palette', '\nworld:Toggle({Name = "Hide terrain grass"'), '''
local p=state.terrainPalette; controls.terrain_color_Grass('green'); assert(values.Grass=='original')
controls.terrain_override_Grass(true); assert(values.Grass=='green'); controls.terrain_color_Grass('blue'); assert(values.Grass=='blue')
values.Grass='external'; controls.terrain_override_Grass(false); assert(values.Grass=='external')
controls.terrain_override_Grass(true); assert(values.Grass=='blue'); p.clear(); assert(values.Grass=='external' and next(p.saved)==nil)
''')

run('Pin.Reta and Tomboy leaf surfaces hide and restore only owned transparency', '''
local surface={}
local function part(name,transparency,hasSurface,class)
 local o={Name=name,Transparency=transparency,Parent=true,hasSurface=hasSurface,class=class or 'BasePart'}
 function o:IsA(kind) return self.class==kind end
 function o:FindFirstChildOfClass(kind) if kind=='SurfaceAppearance' and self.hasSurface then return surface end end
 return o
end
local leaf=part('leaf',0.25,true); local ordinary=part('branch',0.4,false); local decal=part('decal',0.3,true,'Decal')
local foliage={items={leaf,ordinary,decal}}; function foliage:GetDescendants() return self.items end
local zones={FindFirstChild=function(_,name) if name=='Foliage' then return foliage end end}
local Workspace={FindFirstChild=function(_,name) if name=='SpawnerZones' then return zones end end}
local worldState={leafSurfaces=false}; local control
local world={Toggle=function(_,o) if o.Flag=='world_leaf_surfaces' then control=o.Callback end end}
''', fragment('-- Pin.Reta and Tomboy target SurfaceAppearance-backed parts in Foliage.', 'local world = Misc:Section({Name = "World"') + '\n' + fragment('world:Toggle({Name = "Hide leaf surfaces"', 'world:Toggle({Name = "Hide trees"'), '''
assert(control and not worldState.leafSurfaces)
control(true); assert(worldState.leafSurfaces and leaf.Transparency==1 and ordinary.Transparency==0.4 and decal.Transparency==0.3)
leaf.Transparency=0.55; control(false); assert(not worldState.leafSurfaces and leaf.Transparency==0.55)
control(true); leaf.Transparency=0.7; refreshLeafSurfaces(); assert(leaf.Transparency==1)
local newLeaf=part('new leaf',0.6,true); table.insert(foliage.items,newLeaf); refreshLeafSurfaces(); assert(newLeaf.Transparency==1)
table.remove(foliage.items,1); refreshLeafSurfaces(); assert(leaf.Transparency==0.7 and not leafSurfaceOriginal[leaf])
control(false); assert(newLeaf.Transparency==0.6 and ordinary.Transparency==0.4)
''')

run('foliage and tree categories restore independently', '''
local state={}; local worldState={foliage=true,trees=true}; local foliageOriginal={}; local foliageTick=0
local Color3={fromRGB=function() return 'tree' end}; local tree={Color='tree',Parent=true,LocalTransparencyModifier=0.2,IsA=function(_,s) return s=='MeshPart' end}; local leaf={Color='leaf',Parent=true,LocalTransparencyModifier=0.4,IsA=tree.IsA}
local group={GetDescendants=function() return {tree,leaf} end}; local zones={FindFirstChild=function() return group end}; local Workspace={FindFirstChild=function() return zones end}
local now=3; local os={clock=function() return now end}; local callback; local RunService={Heartbeat={}}; local Library={Connection=function(_,_,fn) callback=fn end}; local function applyWorldSettings() end
''', fragment('Library:Connection(RunService.Heartbeat, function()\n    applyWorldSettings()', '\nlocal function restoreWorldSettings()'), '''
callback(); assert(tree.LocalTransparencyModifier==1 and leaf.LocalTransparencyModifier==1)
worldState.foliage=false; now=6; callback(); assert(tree.LocalTransparencyModifier==1 and leaf.LocalTransparencyModifier==0.4)
worldState.foliage=true; worldState.trees=false; now=9; callback(); assert(tree.LocalTransparencyModifier==0.2 and leaf.LocalTransparencyModifier==1)
''')

run('crosshair target placement is visual only and falls back', '''
local vec={}; vec.__div=function(a,b) return {X=a.X/b,Y=a.Y/b} end
local Vector2={new=function(x,y) return {X=x,Y=y} end}; local state={crosshairPosition='Target'}; local targeting={}; local calls=0
local part={Parent=true,Position='position'}; local function findAimTarget(_,info) assert(info); calls+=1; return part end
local UserInputService={GetMouseLocation=function() return {X=4,Y=5} end}
local visible=true; local camera={ViewportSize=setmetatable({X=800,Y=600},vec),WorldToViewportPoint=function() return {X=10,Y=20,Z=1},visible end}
''', fragment('-- Backtrack target positioning is visual only', '\n-- Source formulas with a zero-gap guard.'), '''
local p=state.crosshairCenter(camera); assert(p.X==10 and p.Y==20 and calls==1 and targeting.currentTarget==nil)
targeting.currentTarget=part; p=state.crosshairCenter(camera); assert(calls==1 and p.X==10)
visible=false; p=state.crosshairCenter(camera); assert(p.X==400 and p.Y==300)
state.crosshairPosition='Mouse'; p=state.crosshairCenter(camera); assert(p.X==4)
''')

run('viewmodel highlight lifecycle and replacement', '''
local state={}; local Color3={fromRGB=function() return 'color' end}; local Enum={HighlightDepthMode={Occluded='occluded'}}
local instances={}; local Instance={new=function() local o={Destroy=function(self) self.destroyed=true end}; table.insert(instances,o); return o end}
local vm={}; local camera={FindFirstChild=function() return vm end}; local Workspace={CurrentCamera=camera}
local callbacks={}; local deltaVisuals={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) callbacks[o.Flag]=o.Callback end} end}
local Library={UI={ScreenGUI={}},Connection=function() end}; local RunService={Heartbeat={}}
''', fragment('-- Backtrack viewmodel highlight, independent', '\ndeltaVisuals:Toggle({Name = "Arm chams"'), '''
local g=state.viewmodelHighlight; callbacks.vm_highlight(true); assert(#instances==1 and g.object.Adornee==vm and g.object.FillTransparency==0.5)
callbacks.vm_highlight_fill_alpha(25); g.update(); assert(g.object.FillTransparency==0.25)
callbacks.vm_highlight_multiplier_fill(4); callbacks.vm_highlight_multiplier_outline(-2)
assert(g.object.FillTransparency==0.25 and g.object.OutlineTransparency==0.5)
callbacks.vm_highlight_multiplier_enabled(true); assert(g.object.FillTransparency==1 and g.object.OutlineTransparency==0)
callbacks.vm_highlight_multiplier_fill(2); assert(g.object.FillTransparency==0.5)
callbacks.vm_highlight_multiplier_enabled(false); assert(g.object.FillTransparency==0.25 and g.object.OutlineTransparency==0.5)
local old=g.object; vm={}; g.update(); assert(old.destroyed and g.object.Adornee==vm and #instances==2)
callbacks.vm_highlight(false); assert(instances[2].destroyed and not g.object)
''')

run('selective UI removals and restoration', '''
local function node(props,children) props=props or {}; children=children or {}; props.Parent=true; props.FindFirstChild=function(_,n) return children[n] end; props.GetChildren=function() local t={} for _,v in pairs(children) do table.insert(t,v) end return t end; props.IsA=function(self,n) return self.ClassName==n end; return props end
local visor=node({Visible=true}); local helmet=node({Visible=false}); local gas=node({Volume=0.8}); local mask=node({Visible=true},{GP5=node({}, {GasMask=gas})})
local flash=node({Visible=true}); local parallax=node({Visible=true}); local effects=node({}, {Visor=visor,HelmetMask=helmet,Mask=mask,Flashbang=node({}, {ImageLabel=flash}),Parallax=node({}, {Parallax=parallax})})
local decor=node({Visible=true}); local frame=node({ClassName='Frame',BackgroundTransparency=0.15},{Decor=decor}); local backpack=node({}, {frame=frame})
local main=node({Enabled=true},{MainFrame=node({}, {BackpackFrame=backpack})}); local server=node({Enabled=true}); local noInset=node({}, {MainFrame=node({}, {ScreenEffects=effects})})
local gui=node({}, {MainGui=main,ServerInfo=server,NoInsetGui=noInset}); local Client={FindFirstChildOfClass=function() return gui end}; local blur=node({Enabled=true}); local Lighting=node({}, {InventoryBlur=blur}); local game={GetService=function() return Lighting end}
local callbacks={}; local deltaVisuals={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,MultiBox=function(_,o) callbacks[o.Flag]=o.Callback end}; local state={}; local Library={Connection=function() end}; local RunService={Heartbeat={}}
''', fragment('-- Backtrack\'s local GUI removals, restricted', '\n-- Backtrack whiz volume override'), '''
local r=state.uiRemovals; callbacks.ui_removals({'Visor','Gas Mask','Flashbang','Inventory Blur','Inventory Background','Inventory Decoration'})
callbacks.ui_removals_enabled(true); assert(not visor.Visible and not helmet.Visible and not flash.Visible and gas.Volume==0 and not blur.Enabled and frame.BackgroundTransparency==1 and not decor.Visible)
callbacks.hide_game_elements({'MainGui','ServerInfo'}); callbacks.hide_game_ui(true); assert(not main.Enabled and not server.Enabled)
callbacks.ui_removals({'Parallax'}); assert(visor.Visible and not helmet.Visible and flash.Visible and gas.Volume==0.8 and blur.Enabled and frame.BackgroundTransparency==0.15 and decor.Visible and not parallax.Visible)
parallax.Visible=true; callbacks.ui_removals_enabled(false); assert(parallax.Visible)
r.clear(); assert(main.Enabled and server.Enabled and next(r.saved)==nil)
''')

run('confirmed impact markers are opt-in and bounded', '''
local feedback={logs=false,marker=false,stars=false,impacts=true,impactColor='color',impactMaterial='Neon',impactLifetime=2,impactOpacity=0.75,impactActive={},pending={{position='pos'}}}
feedback.addWorldMarker=function() end
local confirmedSoundIds={hit=true}; local modifiedSounds={}; local game={DescendantAdded={}}; local callback
local Library={Connection=function(_,_,f) callback=f end}; local Workspace={FindFirstChild=function() return nil end}
local created={}; local Instance={new=function() local p={Destroy=function(self) self.destroyed=true end}; table.insert(created,p); return p end}
local Vector3={new=function(x,y,z) return {x,y,z} end}; local Enum={Material={Neon='neon'}}; local Debris={AddItem=function(_,p,t) p.debris=t end}; local delayed={}; local task={delay=function(_,f) table.insert(delayed,f) end}
local function addFeedback() end
''', fragment('Library:Connection(game.DescendantAdded, function(object)\n    if not (feedback.logs or feedback.marker or feedback.stars or feedback.impacts)', '\nLibrary:Connection(RunService.RenderStepped, function()\n    local now = os.clock()'), '''
local sound={SoundId='replacement',IsA=function(_,s) return s=='Sound' end}; modifiedSounds[sound]={id='hit'}; callback(sound)
assert(#created==1 and #feedback.impactActive==1 and created[1].Position=='pos' and created[1].Transparency==0.25 and not created[1].CanQuery and created[1].debris==2)
delayed[1](); assert(#feedback.impactActive==0)
feedback.impacts=false; feedback.pending={{position='second'}}; callback(sound); assert(#created==1 and #feedback.pending==1)
''')

run('Backtrack whiz override restores original and external updates', '''
local sound={Parent=true,Volume=2,IsA=function(_,kind) return kind=='Sound' end}; local list={sound}; local folder={GetChildren=function() return list end}; local sfx={FindFirstChild=function() return folder end}; local ReplicatedStorage={FindFirstChild=function() return sfx end}
local state={}; local controls={}; local deltaVisuals={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end}; local Library={Connection=function() end}; local RunService={Heartbeat={}}
''', fragment('-- Backtrack whiz volume override', '\n-- Reversible world settings.'), '''
local w=state.whiz; controls.whiz_override(true); assert(sound.Volume==0.5)
sound.Volume=1.25; w.update(); assert(sound.Volume==0.5); controls.whiz_volume(0.1); assert(sound.Volume==0.1)
list={}; w.update(); assert(sound.Volume==1.25 and next(w.saved)==nil)
list={sound}; w.update(); sound.Volume=1.75; controls.whiz_override(false); assert(sound.Volume==1.75)
''')

run('local trader reveal and position restoration', '''
local vec={}; vec.__add=function(a,b) return setmetatable({X=a.X+b.X,Y=a.Y+b.Y,Z=a.Z+b.Z},vec) end
local Vector3={new=function(x,y,z) return setmetatable({X=x,Y=y,Z=z},vec) end}; local CFrame={lookAt=function(pos,target) return {pos=pos,target=target} end}
local function base(name) return {Name=name,Parent={Name='Model'},Transparency=1,CanCollide=true,IsA=function(_,k) return k=='BasePart' end} end
local root=base('HumanoidRootPart'); root.CFrame='original'; local torso=base('Torso'); local face={Name='face',Parent={Name='Head'},Transparency=1,IsA=function(_,k) return k=='Decal' end}
local hidden=true; local model={Parent=true,IsA=function(_,k) return k=='Model' end,GetAttribute=function() return hidden end,SetAttribute=function(_,_,v) hidden=v end,GetDescendants=function() return {root,torso,face} end,FindFirstChild=function(_,n) return n=='HumanoidRootPart' and root end}
local Workspace={FindFirstChild=function(_,n) if n=='Boss' then return model end end}; local localRoot={Position=Vector3.new(0,0,0)}; local Client={Character={FindFirstChild=function() return localRoot end}}
local controls={}; local section={Toggle=function(_,o) controls[o.Flag]=o.Callback end,MultiBox=function(_,o) controls[o.Flag]=o.Callback end,Button=function() end,Label=function() end}; local Misc={Section=function() return section end}
local state={}; local Library={Connection=function() end}; local RunService={Heartbeat={}}
''', fragment('-- Backtrack trader helpers', '\n-- Backtrack landmine touch utility'), '''
local t=state.traders; controls.trader_reveal(true); assert(hidden==false and torso.Transparency==0 and root.Transparency==1 and face.Transparency==0)
controls.trader_selected({'Boss'}); assert(t.move()==1 and root.CFrame~='original' and not root.CanCollide and not torso.CanCollide)
t.restore(t.moved); assert(root.CFrame=='original' and root.CanCollide and torso.CanCollide)
torso.Transparency=0.6; controls.trader_reveal(false); assert(hidden==true and torso.Transparency==0.6 and face.Transparency==1)
''')

run('rapid knife only adjusts matching viewmodel tracks and restores', '''
local function track(name,speed) return {Animation={Name=name},Speed=speed,AdjustSpeed=function(self,v) self.Speed=v end} end
local use,stab,equip=track('Use',1),track('Stab',1.5),track('Equip',2); local list={use,stab,equip}
local animator={GetPlayingAnimationTracks=function() return list end}; local humanoid={FindFirstChildOfClass=function() return animator end}
local vm={FindFirstChildOfClass=function() return humanoid end}; local camera={FindFirstChild=function() return vm end}; local Workspace={CurrentCamera=camera}
local state={}; local controls={}; local weaponMods={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end}
local Library={Connection=function() end}; local RunService={Heartbeat={}}
''', fragment('-- Backtrack accelerates the viewmodel', '\n-- Pin.Reta\'s AccuracyDeviation override'), '''
local knife=state.rapidKnife; controls.rapid_knife_rate(5); assert(use.Speed==1)
controls.rapid_knife(true); assert(use.Speed==5 and stab.Speed==5 and equip.Speed==2)
use.Speed=2; knife.update(); assert(use.Speed==5); list={use,equip}; knife.update(); assert(stab.Speed==1.5)
use.Speed=3; controls.rapid_knife(false); assert(use.Speed==3 and next(knife.tracks)==nil)
''')

run('inventory sorter category ordering and verified swaps', '''
local state={}; local now=0; local os={clock=function() return now end}; local task={wait=function(v) now+=v end,spawn=function() end}
local defs={Rifle={type='RangedWeapon',cost=100},Key={type='Key',cost=5},Rubles={type='Material',cost=1}}
local definitions={FindFirstChild=function(_,name) local d=defs[name]; if not d then return nil end; return {FindFirstChild=function(_,n) if n~='ItemProperties' then return nil end; return {GetAttribute=function(_,key) if key=='ItemType' then return d.type elseif key=='Cost' then return d.cost end end,FindFirstChild=function() end} end} end}
local ReplicatedStorage={FindFirstChild=function(_,n) if n=='ItemsList' then return definitions end end}; local Client={Name='me'}
local section={Label=function() end,Button=function() end}; local Misc={Section=function() return section end}; local Library={Notify=function() end}
local folder={Parent=true}; local function item(name,slot,amount) local o={Name=name,Parent=folder,slot=slot,amount=amount}; function o:GetAttribute(n) if n=='Slot' then return self.slot elseif n=='Amount' then return self.amount end; return nil end; return o end
local a,b,c=item('Rifle','Slot1'),item('Key','Slot2'),item('Rubles','Slot3',500); local children={a,b,c}; function folder:GetChildren() return children end
local moves=0; local remote={FireServer=function(_,from,to,src,dst,extra)
 assert(src==folder and dst==folder and extra==nil); moves+=1; local left,right
 for _,x in ipairs(children) do if x.slot==from then left=x elseif x.slot==to then right=x end end
 if left then left.slot=to end; if right then right.slot=from end
end}
''', fragment('-- Backtrack inventory ordering;', '\nlocal inventorySection = Visuals:Section'), '''
local s=state.inventorySorter; local plan=assert(s.plan(folder)); assert(plan[1].name=='Key' and plan[2].name=='Rifle' and plan[3].name=='Rubles')
local ok,err=s.folder(folder,nil,remote,s.generation); assert(ok and moves==1 and a.slot=='Slot2' and b.slot=='Slot1' and c.slot=='Slot3')
local p=assert(s.plan(folder,200)); assert(p[3].destination=='Slot200')
a.slot='Other1'; local bad,msg=s.plan(folder); assert(not bad and msg=='Mixed or duplicate slots')
a.slot='Slot1'; b.slot='Slot2'; c.slot='Slot3'; local badRemote={FireServer=function() moves+=1 end}; local before=moves
local done,reason=s.folder(folder,nil,badRemote,s.generation); assert(not done and reason=='Move not confirmed; stopped' and moves==before+1)
''')

run('landmine utility pairs touches and cancels safely', '''
local state={}; local root={Parent=true}; local humanoid={Health=100}; local Client={Character={FindFirstChild=function() return root end,FindFirstChildOfClass=function() return humanoid end}}
local trigger={IsA=function(_,n) return n=='BasePart' end}; local mine={FindFirstChild=function(_,n) return n=='Trigger' and trigger end}; local folder={GetChildren=function() return {mine,mine} end}; local zones={FindFirstChild=function() return folder end}; local Workspace={FindFirstChild=function() return zones end}
local touches={}; local function firetouchinterest(_,_,state) table.insert(touches,state) end
local notices={}; local Library={Notify=function(_,o) table.insert(notices,o.Message) end}; local controls={}; local section={Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Button=function(_,o) controls[o.Name]=o.Callback end,Label=function() end}; local Misc={Section=function() return section end}
local scheduled; local task={spawn=function(f) scheduled=f end,wait=function() end}
''', fragment('-- Backtrack landmine touch utility.', '\n-- Backtrack vehicle interaction sequence.'), '''
local m=state.landmineUtility; m.run(); assert(m.busy); scheduled(); assert(not m.busy and #touches==2 and touches[1]==0 and touches[2]==1 and #notices==1)
controls.landmine_mode('All'); m.run(); task.wait=function() m.generation+=1 end; scheduled(); assert(#touches==4 and touches[3]==0 and touches[4]==1 and not m.busy and #notices==1)
''')

run('UAZ selection skips occupied and sends scoped requests', '''
local vec={}; vec.__sub=function(a,b) return {Magnitude=math.abs(a.x-b.x)} end; local function pos(x) return setmetatable({x=x},vec) end
local state={}; local root={Position=pos(0)}; local hum={Health=100}; local char={FindFirstChild=function() return root end,FindFirstChildOfClass=function() return hum end}; local Client={Character=char}
local events={}; local remote={IsA=function(_,v) return v=='RemoteEvent' end,FireServer=function(_,v) table.insert(events,v and v.Action or 'exit') end}; local remotes={FindFirstChild=function() return remote end}; local ReplicatedStorage={FindFirstChild=function() return remotes end}
local function vehicle(distance,occupied)
 local seat={Occupant=occupied,IsA=function(_,s) return s=='Seat' end,Sit=function(self,h) self.Occupant=h end}; local exit=remote
 local chassis={FindFirstChild=function() return seat end}; local door={}; local doorFolder={FindFirstChild=function() return door end}; local body={FindFirstChildOfClass=function() return {Position=pos(distance)} end,FindFirstChild=function() return doorFolder end}
 local v={Parent=true,FindFirstChild=function(_,n) return ({Body=body,Chassis=chassis,Remotes={FindFirstChild=function() return exit end}})[n] end,GetDescendants=function() return {seat} end}; return v,seat
end
local occupied=vehicle(1,{}); local near,seat=vehicle(3,nil); local far=vehicle(20,nil); local vehicles={GetChildren=function() return {occupied,far,near} end}; local Workspace={FindFirstChild=function() return vehicles end}
local controls={}; local section={Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Button=function(_,o) controls[o.Name]=o.Callback end,Label=function() end}; local Misc={Section=function() return section end}
local notices={}; local Library={Notify=function(_,o) table.insert(notices,o.Message) end}; local task={spawn=function(f) f() end,wait=function() end}
''', fragment('-- Backtrack vehicle interaction sequence.', '\n-- Backtrack\'s Sit on Resolve is an opt-in'), '''
local u=state.uazUtility; assert(u.select(root).model==near); controls.uaz_selection('Farthest'); assert(u.select(root).model==far); controls.uaz_selection('Nearest')
u.run(); assert(#events==5 and events[1]=='Enter' and events[2]=='Enter' and events[3]=='exit' and events[4]=='Exit' and events[5]=='exit' and not u.busy and notices[1]:find('unknown'))
''')

run('hitmarker shapes and world projection', '''
local feedback={marker=true,markerStyle='Cross',markerPosition='Hit location',markerSize=1,markerDuration=1,markerColor='white',markerOutline=true,markerOutlineColor='black',markerOutlineOpacity=0.5,lastMarker=10,markerWorldPosition='world',pending={},active={},logs=false}
''', fragment('function feedback.markerSegments(style, scale)', '\n-- Backtrack displays independent hit-position markers.'), '''
local c,scale=feedback.markerSegments('Cross',1); assert(#c==4 and scale==11 and c[1][1]==-1)
local b=feedback.markerSegments('Box',1); assert(b[1][1]==-1 and b[1][3]==1 and b[2][2]==-1)
local d=feedback.markerSegments('Diamond',2); assert(d[1][1]==0 and d[1][2]==-1)
local arrow=feedback.markerSegments('Arrow',1); local heart=feedback.markerSegments('Heart',1); assert(#arrow==4 and #heart==8 and heart[8][3]==0)
''')

run('hitmarker render projects confirmed location and fades', '''
local vec={}; vec.__add=function(a,b) return setmetatable({X=a.X+b.X,Y=a.Y+b.Y},vec) end; vec.__div=function(a,b) return setmetatable({X=a.X/b,Y=a.Y/b},vec) end
local Vector2={new=function(x,y) return setmetatable({X=x,Y=y},vec) end}
local feedback={marker=true,markerStyle='Cross',markerPosition='Hit location',markerSize=1,markerDuration=1,markerColor='white',markerOutline=true,markerOutlineColor='black',markerOutlineOpacity=0.5,lastMarker=10,markerWorldPosition='world',pending={},active={},logs=false}
feedback.updateWorldMarkers=function() end
local function addFeedback() end; local function removeLog() end
local markerLines,markerOutline={{},{},{},{}},{{},{},{},{}}
local visible=true; local camera={ViewportSize=Vector2.new(800,600),WorldToViewportPoint=function() return {X=500,Y=250,Z=1},visible end}; local Workspace={CurrentCamera=camera}
local now=10.25; local os={clock=function() return now end}; local callback; local RunService={RenderStepped={}}; local Library={Connection=function(_,_,f) callback=f end}
''', fragment('function feedback.markerSegments(style, scale)', '\n-- Backtrack displays independent hit-position markers.') + '\n' + fragment('Library:Connection(RunService.RenderStepped, function()\n    local now = os.clock()\n    for i = #feedback.pending', '\nlocal watchedGuis ='), '''
callback(); assert(markerLines[1].Visible and markerLines[1].Color=='white' and markerLines[1].Transparency==0.75 and markerLines[1].From.X==478); assert(markerOutline[1].Color=='black' and markerOutline[1].Transparency==0.375); feedback.markerOutline=false; callback(); assert(not markerOutline[1].Visible)
visible=false; callback(); assert(not markerLines[1].Visible)
feedback.markerPosition='Screen center'; callback(); assert(markerLines[1].Visible and markerLines[1].From.X==378)
now=11.1; callback(); assert(not markerLines[1].Visible)
''')

run('multi use scoped deferred replay and unload cancellation', '''
local env,hook,queue={},nil,{}
local method,caller='FireServer',false
local now=5; local os={clock=function() return now end}
local game={}; local state={}; local remotes={}; local character={}
local Client={Character=character}; local ReplicatedStorage={FindFirstChild=function(_,name) if name=='Remotes' then return remotes end end}
local function getgenv() return env end
local function typeof(o) return type(o)=='table' and o.instance and 'Instance' or type(o) end
local function newcclosure(f) return f end
local function getnamecallmethod() return method end
local function setnamecallmethod(m) method=m end
local function checkcaller() return caller end
local calls={}; local function original(obj,...) table.insert(calls,table.pack(obj,...)); return 'result',nil,42 end
local function hookmetamethod(_,_,f) hook=f; return original end
local task={defer=function(f) table.insert(queue,f) end}
local callbacks={}; local movement={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() end}
local Library={Flags={}}; local function warn() end
local function remote(name,parent)
 local r={instance=true,Name=name,parent=parent,sent=0}; function r:IsA(c) return c=='RemoteEvent' end
 function r:IsDescendantOf(p) return self.parent==p end
 function r:FireServer(...) assert(select('#',...)==0); self.sent+=1 end
 return r
end
local function drain() local q=queue; queue={}; for _,f in ipairs(q) do f() end end
''', fragment('-- Backtrack repeats Consume FireServer calls;', "-- Backtrack's DroppedItems/Remotes.Take pickup path"), '''
callbacks.multi_use_count(4); callbacks.multi_use(true)
local good=remote('Consume',character); local other=remote('ProjectileInflict',remotes); local unrelated=remote('Consume',{})
local a,b,c=hook(good,1,nil,3); assert(a=='result' and b==nil and c==42 and #calls==1 and calls[1].n==4 and good.sent==0)
drain(); assert(good.sent==3)
now=6; hook(unrelated); drain(); assert(unrelated.sent==0)
hook(other); drain(); assert(other.sent==0)
caller=true; hook(good); caller=false; drain(); assert(good.sent==3)
hook(good); callbacks.multi_use(false); drain(); assert(good.sent==3)
callbacks.multi_use(true); now=7; hook(good); drain(); assert(good.sent==6)
now=7.01; hook(good); drain(); assert(good.sent==6)
''')

run('Backtrack self chams restore and respawn', '''
local state={}; local callbacks={}; local deltaVisuals={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Dropdown=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) callbacks[o.Flag]=o.Callback end} end}
local Color3={fromRGB=function() return 'pink' end}; local Enum={Material={ForceField='force',Neon='neon'}}
local Library={Connection=function() end}; local RunService={Heartbeat={}}; local Client={}; local os={clock=function() return 1 end}
local function mesh(name)
 local m={Name=name,Parent=true,Material='plastic',Color='old',LocalTransparencyModifier=0.2}
 function m:IsA(c) return c=='MeshPart' end
 function m:FindFirstChildOfClass(c) if self.surface and self.surface.Parent==self then return self.surface end end
 return m
end
local body=mesh('Torso'); local hitbox=mesh('FaceHitBox'); local cloth=mesh('vest'); local surf={Parent=body}; body.surface=surf
local clothing={IsA=function(_,c) return c=='Model' end,GetAttribute=function() return 'Shirt' end,GetChildren=function() return {cloth} end}
local character={Parent=true,GetChildren=function() return {body,hitbox,clothing} end}
''', fragment('-- Backtrack local-character chams:', '-- Suppress matching viewmodel muzzle effects'), '''
callbacks.self_chams(true); state.selfChams.update(character)
assert(body.Material=='force' and body.Color=='pink' and body.LocalTransparencyModifier==0.5 and surf.Parent==nil)
assert(hitbox.Material=='plastic' and cloth.Material=='force')
callbacks.self_remove_clothing(true); state.selfChams.update(character); assert(cloth.LocalTransparencyModifier==1)
body.Color='external'; state.selfChams.update(character); assert(body.Color=='pink')
state.selfChams.update(nil); assert(body.Material=='plastic' and body.Color=='external' and body.LocalTransparencyModifier==0.2 and surf.Parent==body and cloth.LocalTransparencyModifier==0.2)
state.selfChams.update(character); callbacks.self_chams(false); assert(body.Material=='plastic' and surf.Parent==body)
''')

run('viewmodel remove clothing uses ItemType and restores', '''
local callbacks={}; local deltaVisuals={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Dropdown=function() end,Label=function() return {ColorPicker=function() end} end}
local Color3={new=function() return 'white' end}; local Enum={Material={SmoothPlastic='smooth'}}
local function part(name,parent)
 local p={Name=name,Parent=parent,Color='old',Material='plastic',Transparency=0,LocalTransparencyModifier=0.2}
 function p:IsA(c) return c=='BasePart' or c=='MeshPart' end
 function p:IsDescendantOf(m) return self.Parent==m end
 function p:FindFirstChildOfClass() return nil end
 p.TextureID='tex'; return p
end
local clothing={IsA=function(_,c) return c=='Model' end,GetAttribute=function(_,a) return a=='ItemType' and 'Shirt' end,FindFirstChild=function() return nil end}
local other={IsA=function(_,c) return c=='Model' end,GetAttribute=function() return 'Other' end,FindFirstChild=function() return nil end}
local sleeve=part('sleeve',clothing); local misc=part('misc',other)
local vm={GetChildren=function() return {clothing,other} end,GetDescendants=function() return {sleeve,misc} end,FindFirstChild=function() return nil end}
local camera={FindFirstChild=function(_,n) if n=='ViewModel' then return vm end end}; local Workspace={CurrentCamera=camera}
local time=1; local os={clock=function() return time end}; local cb; local Library={Connection=function(_,_,f) cb=f end}; local RunService={Heartbeat={}}
''', fragment('local vmStyle = {arms = false', '-- Backtrack viewmodel highlight') + '\n' + fragment('deltaVisuals:Toggle({Name = "Arm chams"', '-- Backtrack local-character chams:'), '''
callbacks.vm_remove_clothing(true); cb(); assert(sleeve.LocalTransparencyModifier==1 and misc.LocalTransparencyModifier==0.2)
callbacks.vm_remove_clothing(false); time=2; cb(); assert(sleeve.LocalTransparencyModifier==0.2 and sleeve.TextureID=='tex')
''')

run('Backtrack crosshair gradient segments reuse and cleanup', '''
local vec={}; vec.__add=function(a,b) return setmetatable({x=a.x+b.x},vec) end; vec.__sub=function(a,b) return setmetatable({x=a.x-b.x},vec) end; vec.__mul=function(a,b) return setmetatable({x=a.x*b},vec) end
local function v(x) return setmetatable({x=x},vec) end
local function color(n) return {value=n,Lerp=function(self,other,t) return self.value+(other.value-self.value)*t end} end
local Color3={new=function() return color(0) end,fromRGB=function() return color(8) end}
local created={}; local function drawing(_,p) p.Remove=function(self) self.removed=true end; table.insert(created,p); return p end
local state={}; local callbacks={}; local display={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Dropdown=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) callbacks[o.Flag]=o.Callback end} end}
''', fragment('-- Backtrack\'s spoke gradients, approximated', 'display:Toggle({Name = "Outline", Flag = "crosshair_outline"'), '''
local g=state.crosshairGradient; callbacks.crosshair_gradient(true); callbacks.crosshair_gradient_inner_opacity(100); callbacks.crosshair_gradient_outer_opacity(0)
g.update(1,v(0),v(80),2,true); assert(#created==8 and created[1].From.x==0 and created[8].To.x==80 and created[1].Color==0.5 and created[8].Color==7.5 and created[1].Transparency==0.9375)
g.update(1,v(8),v(88),3,true); assert(#created==8 and created[1].From.x==8 and created[1].Thickness==3)
callbacks.crosshair_gradient(false); assert(not created[1].Visible); g.update(2,v(0),v(1),1,false); assert(#created==8)
g.clear(); assert(created[1].removed and next(g.segments)==nil)
''')

run('double tap is scoped and preserves bullet return and redirected frame', '''
local legacy={enabled=true,target={},onBullet=function() end}; local env={__gamesense_delta_bullet_hook_v2=legacy}
local function getgenv() return env end; local function newcclosure(f) return f end
local count,wrapped,failFirst=0,nil,false; local frames={}
local function original(self,...) count+=1; local a=table.pack(...); frames[count]=a[2] and a[2].CFrame; if failFirst and count==1 then error('extra failed') end; return 'result',nil,42 end
local function hookfunction(_,f) wrapped=f; return original end
local ReplicatedStorage={FindFirstChild=function(_,name) if name=='Modules' then return {FindFirstChild=function() return {FindFirstChild=function() return {} end} end} elseif name=='AmmoTypes' then return {FindFirstChild=function(_,n) return n=='ammo' end} end end}
local function require() return {CreateBullet=original} end
local function typeof(v) return type(v)=='table' and v.Name and 'Instance' or type(v) end
local CFrame={new=function(origin,target) return {origin=origin,target=target} end}
''', fragment('-- Opt-in CreateBullet hook', '-- Pin.Reta instant-hit timestamp adjustment'), '''
local m=assert(installBulletHook()); assert(not legacy.enabled and legacy.target==nil and legacy.onBullet==nil)
local aim={Name='AimPart',Position='origin',CFrame='original',IsA=function() return true end}
local a,b,c=wrapped({},'ammo',aim); assert(a=='result' and b==nil and c==42 and count==1)
m.doubleTap=true; count=0; failFirst=true; a,b,c=wrapped({},'ammo',aim); assert(count==2 and a=='result' and b==nil and c==42)
count=0; failFirst=false; wrapped({},'not ammo',aim); assert(count==1)
count=0; m.enabled=true; m.target={Parent=true,Position='target'}; m.origin='shifted'; m.hitChance=100
wrapped({},'ammo',aim); assert(count==2 and frames[1].origin=='shifted' and frames[2].target=='target' and aim.CFrame=='original')
m.doubleTap=false; count=0; wrapped({},'ammo',aim); assert(count==1)
''')

run('FOV fill and outline lifecycle', '''
local Color3={new=function() return 'black' end,fromRGB=function() return 'green' end}; local targeting={}; local drawingSupported=true
local created={}; local function drawing(_,p) p.Remove=function(self) self.removed=true end; table.insert(created,p); return p end
local callbacks={}; local targetingSection={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) callbacks[o.Flag]=o.Callback end} end}
''', fragment('-- Backtrack-style optional FOV fill and outline', 'targetingSection:Toggle({Name = "FOV glow"'), '''
local s=targeting.fovStyle; s.update('center',100,true); assert(#created==0)
callbacks.aim_fov_fill(true); callbacks.aim_fov_outline(true); callbacks.aim_fov_fill_opacity(30); s.update('center',100,true)
assert(#created==2 and s.fillObject.Filled and s.fillObject.Transparency==0.3 and s.outlineObject.Thickness==3 and s.outlineObject.Position=='center')
s.update('new',200,true); assert(#created==2 and s.fillObject.Radius==200)
callbacks.aim_fov_fill(false); s.update('new',200,true); assert(not s.fillObject.Visible and s.outlineObject.Visible)
s.hide(); assert(not s.outlineObject.Visible); s.clear(); assert(created[1].removed and created[2].removed and not s.fillObject)
''')

run('camera FOV override and zoom prioritize correctly and restore startup FOV', '''
local controls={}; local camera={FieldOfView=90}; local state={zoom=false,fovEnabled=false,zoomSize=30,fov=70,zoomKey='Z'}
local initialFov=90; local Workspace={CurrentCamera=camera}; local Enum={KeyCode={Z='Z'}}
local display={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {Keybind=function(_,o) controls.zoom_key=o.Callback end} end}
''', fragment('display:Toggle({Name = "Override FOV"', 'local deltaVisuals = Misc:Section') + '\nlocal function step()\n' + fragment('    if state.zoom or state.fovEnabled then camera.FieldOfView = state.zoom and state.zoomSize or state.fov end', '\n    local humanoid = Client.Character') + '\nend\n', '''
controls.fov_enabled(true); controls.camera_fov(110); step(); assert(camera.FieldOfView==110)
controls.zoom(true); controls.zoom_fov(25); step(); assert(camera.FieldOfView==25)
controls.camera_fov(100); step(); assert(camera.FieldOfView==25)
controls.zoom(false); assert(camera.FieldOfView==25); step(); assert(camera.FieldOfView==100)
controls.fov_enabled(false); assert(camera.FieldOfView==initialFov)
camera.FieldOfView=105; step(); assert(camera.FieldOfView==105)
''')

run('snapline gradient and outline reuse and hide', '''
local vec={}; vec.__add=function(a,b) return setmetatable({x=a.x+b.x},vec) end; vec.__sub=function(a,b) return setmetatable({x=a.x-b.x},vec) end; vec.__mul=function(a,b) return setmetatable({x=a.x*b},vec) end
local function v(x) return setmetatable({x=x},vec) end
local function color(n) return {value=n,Lerp=function(self,other,t) return self.value+(other.value-self.value)*t end} end
local Color3={new=function() return color(0) end,fromRGB=function() return color(12) end}
local created={}; local function drawing(_,p) p.Remove=function(self) self.removed=true end; table.insert(created,p); return p end
local targeting={}; local callbacks={}; local targetingSection={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Dropdown=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) callbacks[o.Flag]=o.Callback end} end}
''', fragment('-- Backtrack-inspired snapline styling', 'targetingSection:Slider({Name = "Target panel transparency"'), '''
local s=targeting.lineStyle; local line={}; s.update(line,v(0),v(120)); assert(line.Visible and #created==0)
callbacks.target_line_gradient(true); callbacks.target_line_outline(true); callbacks.target_line_opacity(50); s.update(line,v(0),v(120))
assert(not line.Visible and #created==13 and s.outlineObject.Visible and s.segments[1].From.x==0 and s.segments[12].To.x==120 and s.segments[1].Color==0.5 and s.segments[1].Transparency==0.5)
s.update(line,v(10),v(130)); assert(#created==13 and s.segments[1].From.x==10)
s.hide(); assert(not s.segments[1].Visible and not s.outlineObject.Visible); s.clear(); assert(created[1].removed and created[13].removed)
''')

run('target selection players NPCs vehicles and distance guard', '''
local vec={}; vec.__index=function(t,k) if k=='Magnitude' then return math.sqrt(t.x*t.x+t.y*t.y) end end
vec.__sub=function(a,b) return setmetatable({x=a.x-b.x,y=a.y-b.y},vec) end; vec.__div=function(a,b) return setmetatable({x=a.x/b,y=a.y/b},vec) end
local function v(x,y) return setmetatable({x=x,y=y or 0},vec) end
local Vector2={new=v}; local camera={ViewportSize=v(200,200),CFrame={Position=v(0,0)}}
function camera:WorldToViewportPoint(p) return {X=p.screen,Y=100,Z=1},true end
local function character(x,screen)
 local pos=v(x,0); pos.screen=screen; local part={Position=pos,IsA=function(_,c) return c=='BasePart' end}
 local char={FindFirstChildOfClass=function() return {Health=100} end,FindFirstChild=function(_,n) if n=='Head' then return part end end}; part.Parent=char; return char,part
end
local c1,p1=character(500,101); local c2,p2=character(50,150)
local dead={Health=0}; local normalFind=c1.FindFirstChildOfClass; c1.FindFirstChildOfClass=function(_,n) return dead end
local client={}; local pA={Name='A',Character=c1}; local pB={Name='B',Character=c2}; local Players={GetPlayers=function() return {client,pA,pB} end}; local Client=client
local Workspace={FindFirstChild=function() end}; local UserInputService={GetMouseLocation=function() return v(150,100) end}
local targeting={part='Head',randomPart=false,maxDistance=1000,distanceCheck=true,useFov=true,fov=100,visibility=false,wallbang={},targetPlayers=true,sorting='Screen center'}
local playerList={Get=function() return 'A' end}; local aimParts={}; local manipulation={enabled=false}; local state={}; local function visibleTarget() return true end
''', fragment('local function findAimTarget(camera, infoOnly)', "state.createPacketAuto(targetingSection"), '''
assert(findAimTarget(camera)==p2); targeting.deadCheck=false; assert(findAimTarget(camera)==p1); targeting.deadCheck=true; c1.FindFirstChildOfClass=normalFind
assert(findAimTarget(camera)==p1); targeting.sorting='Mouse'; assert(findAimTarget(camera)==p2)
targeting.sorting='Distance'; assert(findAimTarget(camera)==p2); targeting.prioritize=true; assert(findAimTarget(camera)==p1)
targeting.prioritize=false; targeting.maxDistance=10; assert(findAimTarget(camera)==nil); targeting.distanceCheck=false; assert(findAimTarget(camera)==p2)
targeting.targetPlayers=false; assert(findAimTarget(camera)==nil)
targeting.targetPlayers=true; targeting.sorting='Screen center'; state.targetPolicy={refresh=function() end,rank=function(player) if player==pA then return nil else return 2 end end}
assert(findAimTarget(camera)==p2); state.targetPolicy.rank=function(player) return player==pB and 1 or 2 end; assert(findAimTarget(camera)==p2)
targeting.prioritize=true; assert(findAimTarget(camera)==p1)
state.targetPolicy=nil; targeting.prioritize=false; targeting.sorting='Screen center'; targeting.part='HeadTopHitBox'
c1.FindFirstChild=function(_,name) if name=='HeadTopHitbox' then return p1 end end; c2.FindFirstChild=function() end
assert(findAimTarget(camera)==p1); targeting.multiParts=true; targeting.selectedParts={'HeadTopHitBox'}; assert(findAimTarget(camera)==p1)
targeting.multiParts=false; targeting.randomPart=true; aimParts[1]='HeadTopHitBox'; assert(findAimTarget(camera)==p1)
c1.FindFirstChild=function(_,name) if name=='HeadTopHitBox' then return p1 end end; targeting.randomPart=false; targeting.part='HeadTopHitbox'; assert(findAimTarget(camera)==p1)
local function aiModel(name,x,screen,isVehicle)
 local position=v(x,0); position.screen=screen
 local part={Position=position,IsA=function(_,class) return class=='BasePart' end}
 local model={Name=name}
 function model:FindFirstChildOfClass(class) if not isVehicle and class=='Humanoid' then return {Health=100} end end
 function model:FindFirstChild(child) if isVehicle and child=='CollisionPilot' then return part elseif not isVehicle and child=='Head' then return part end end
 part.Parent=model; return model,part
end
local npcModel,npcPart=aiModel('AiTarget',20,101,false); local heliModel,heliPart=aiModel('MI24V',30,100,true); local btrModel,btrPart=aiModel('BTR80',35,120,true)
local aiZone={GetChildren=function() return {npcModel,heliModel,btrModel} end}; local aiZones={GetChildren=function() return {aiZone} end}
function Workspace:FindFirstChild(name) if name=='AiZones' then return aiZones end end
targeting.targetPlayers=false; targeting.part='Head'; targeting.randomPart=false; targeting.multiParts=false; targeting.selectedParts=nil
targeting.npcs=true; targeting.helicopters=false; assert(findAimTarget(camera)==npcPart)
targeting.npcs=false; assert(findAimTarget(camera)==nil)
targeting.helicopters=true; assert(findAimTarget(camera)==heliPart)
aiZone.GetChildren=function() return {btrModel} end; assert(findAimTarget(camera)==btrPart)
aiZone.GetChildren=function() return {npcModel,heliModel,btrModel} end
targeting.npcs=true; assert(findAimTarget(camera)==heliPart)
''')

run('crosshair target-status bar reflects visibility and usable origin', '''
local vector={}
local function v(x,y) return setmetatable({X=x,Y=y},vector) end
vector.__add=function(a,b) return v(a.X+b.X,a.Y+b.Y) end
vector.__sub=function(a,b) return v(a.X-b.X,a.Y-b.Y) end
vector.__div=function(a,b) return v(a.X/b,a.Y/b) end
local Vector2={new=v}; local Color3={new=function(r,g,b) return {R=r,G=g,B=b} end}
local camera={ViewportSize=v(200,200)}; local statusBg,statusFill={},{}
local targeting={status=true,statusWidth=100,statusHeight=6,statusOffset=32}; local part={}
local visible,usableOrigin=true,false
local function frameVisible() return visible end
''', "local function renderStatus()\n" + fragment('    if statusBg then\n        local showStatus', '    if targeting.textStatus.enabled then') + "\nend", '''
renderStatus(); assert(statusBg.Visible and statusFill.Visible)
assert(statusBg.Position.X==49 and statusBg.Position.Y==157 and statusBg.Size.X==102 and statusBg.Size.Y==8)
assert(statusFill.Position.X==50 and statusFill.Position.Y==158 and statusFill.Size.X==100 and statusFill.Size.Y==6)
assert(statusFill.Color.G==1 and statusFill.Color.R==0 and statusFill.Color.B==0)
visible=false; usableOrigin=true; renderStatus(); assert(statusFill.Color.R==1 and statusFill.Color.G==1 and statusFill.Color.B==0)
usableOrigin=false; renderStatus(); assert(statusFill.Color.R==0 and statusFill.Color.G==0 and statusFill.Color.B==0)
targeting.status=false; renderStatus(); assert(not statusBg.Visible and not statusFill.Visible)
''')

run('Pin.Reta target panel appearance is opt-in and reversible', '''
local function color(r,g,b) return r..','..g..','..b end
local Color3={fromRGB=color}; local created={}
local Instance={new=function(kind) local o={kind=kind}; table.insert(created,o); return o end}
local targetInfo,targetInner,targetAccent,targetTitle={},{},{},{}
local targeting={}; local Library={Theme={Default={Accent='theme'}}}; local controls={}
local section={}; function section:Toggle(o) controls[o.Flag]=o.Callback end
function section:Slider(o) controls[o.Flag]=o.Callback end
function section:Label() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end
local targetingSection=section
''', fragment('-- Pin.Reta exposes target panel background, border, accent and glow colors.', "-- Pin.Reta's target panel includes replicated K/D and played hours."), '''
local style=targeting.hudStyle; style.apply(); assert(targetInfo.BackgroundColor3=='18,18,18' and targetInner.BorderColor3=='55,55,55' and targetAccent.BackgroundColor3=='theme' and created[1].Transparency==1)
controls.target_info_style_custom(true); controls.target_info_style_background('background'); controls.target_info_style_border('border'); controls.target_info_style_accent('accent'); controls.target_info_style_glow('glow'); controls.target_info_style_glow_size(4)
assert(targetInfo.BackgroundColor3=='background' and targetInner.BorderColor3=='border' and targetAccent.BackgroundColor3=='accent' and targetTitle.TextColor3=='accent')
assert(created[1].Color=='glow' and created[1].Thickness==4 and created[1].Transparency==0.55)
Library.Theme.Default.Accent='new-theme'; controls.target_info_style_custom(false); assert(targetInfo.BackgroundColor3=='18,18,18' and targetAccent.BackgroundColor3=='new-theme' and created[1].Transparency==1)
''')

run('target HUD health gradient and themed default', '''
local vec={}; vec.__index=function(_,k) if k=='Magnitude' then return 30 end end; vec.__sub=function() return setmetatable({},vec) end
local camera={CFrame={Position=setmetatable({},vec)}}; local Workspace={CurrentCamera=camera}
local targetInfo,targetTitle,targetDetails,targetWeapon,targetHealth,targetAvatar,targetBar={},{},{},{},{},{},{}
local targetAvatarId=0; local humanoid={Health=25,MaxHealth=100}; local char={Name='Target',FindFirstChildOfClass=function(_,c) if c=='Humanoid' then return humanoid end end}
local part={Parent=char,Position=setmetatable({},vec)}; local Players={GetPlayerFromCharacter=function() return nil end}; local ReplicatedStorage={FindFirstChild=function() return nil end}
local UDim2={fromOffset=function() return {} end,new=function(...) return {...} end}; local Library={Theme={Default={Accent='theme'}},Connection=function(_,_,fn) _G.fn=fn end}
local function findAimTarget() return part end; local function visibleTarget() return true end; local RunService={RenderStepped={}}
local targeting={indicator=true,infoX=0,infoY=0,healthStyle={enabled=false,low={Lerp=function(_,_,f) return f end},high={}}}
'''.replace('_G.fn=fn','callback=fn').replace('local UDim2=', 'local callback; local UDim2='), fragment('Library:Connection(RunService.RenderStepped, function()\n    local camera = Workspace.CurrentCamera\n    if not camera or not targeting.indicator then\n        targetInfo.Visible', '\n-- Timed teleport-above-target'), '''
callback(); assert(targetBar.BackgroundColor3=='theme'); targeting.healthStyle.enabled=true; callback(); assert(targetBar.BackgroundColor3==0.25)
humanoid.Health=200; callback(); assert(targetBar.BackgroundColor3==1)
local resets=0; targeting.hudNames={title=function(_,c) return 'name '..c.Name end}; targeting.healthStyle.number=function(_,h) return h-10 end; targeting.healthStyle.reset=function() resets+=1 end
callback(); assert(targetTitle.Text=='name Target' and targetHealth.Text=='190 / 100 HP')
targeting.indicator=false; callback(); assert(resets==1 and not targetInfo.Visible)
targeting.indicator=true; part=nil; callback(); assert(resets==2 and targetHealth.Text=='-- / -- HP')
''')

run('peek pulse ownership cancellation and timeout', '''
local vec={}; vec.__index=function(t,k) if k=='Magnitude' then return math.abs(t.y) end end; vec.__add=function(a,b) return setmetatable({y=a.y+b.y},vec) end; vec.__sub=function(a,b) return setmetatable({y=a.y-b.y},vec) end
local Vector3={new=function(_,y) return setmetatable({y=y},vec) end}
local cf={}; cf.__index=function(t,k) if k=='Position' then return t.p elseif k=='Rotation' then return 'rotation' end end
cf.__add=function(a,b) return setmetatable({p=a.p+b},cf) end; cf.__mul=function(a,_) return a end
local CFrame={new=function(p) return setmetatable({p=p},cf) end}
local char={}; local root={Parent=char}; local old=setmetatable({p=Vector3.new(0,0,0)},cf)
setmetatable(root,{__index=function(t,k) if k=='Position' then return t.CFrame.Position end end}); root.CFrame=old
local hum={Health=100,StateCalls=0}; function hum:ChangeState(value) self.State=value; self.StateCalls+=1 end
function char:FindFirstChild(n) if n=='HumanoidRootPart' then return root end end; function char:FindFirstChildOfClass() return hum end
local Client={Character=char}; local target={Parent=true,Position=Vector3.new(0,100,0)}; local targeting={currentTarget=target}
local sitOwners={}; local state={resolverRunningState=false,resolveSit={acquire=function(owner,hum) sitOwners[owner]=hum; return true end,release=function(owner) sitOwners[owner]=nil end}}; local Enum={KeyCode={Z='Z',V='V'},HumanoidStateType={Running='Running'}}; local callbacks={}; local movement={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() return {Keybind=function() end} end}
local Library={OVXVersion='V3',Connection=function() end}; local RunService={Heartbeat={}}; local underground={}; local tpKill={}; local manipulation={}; local UserInputService={}
''', fragment('-- Backtrack peek pulses, with hold keys', '-- Pin.Reta uses the normal Roblox zoom camera'), '''
local p=state.peek; callbacks.sky_peek(true); p.update(1,true,false,false); assert(p.active and root.Position.y==30 and sitOwners.peek==hum)
p.update(1.05,true,false,false); assert(root.CFrame==old); p.update(1.2,true,false,false); assert(root.Position.y==30)
p.update(2.1,true,false,false); assert(not p.active and root.CFrame==old and sitOwners.peek==nil); p.update(3,true,false,false); assert(not p.active)
p.update(3,false,false,false); callbacks.target_peek(true); p.update(4,false,true,false); assert(root.Position.y==150 and sitOwners.peek==hum)
p.update(4.1,false,true,true); assert(not p.active and root.CFrame==old and sitOwners.peek==nil)
p.update(5,false,false,false); p.update(6,true,false,false); root.CFrame=CFrame.new(Vector3.new(0,99,0)); p.stop(); assert(root.Position.y==99 and sitOwners.peek==nil)
root.CFrame=old; p.update(6.1,false,false,false); callbacks.peek_alternate_offset(true); state.resolverRunningState=true
p.update(7,true,false,false); assert(root.Position.y==35 and hum.State=='Running' and hum.StateCalls==1)
p.update(7.05,true,false,false); assert(root.CFrame==old)
p.update(7.2,true,false,false); assert(root.Position.y==30 and hum.StateCalls==2)
p.update(7.3,false,false,false); assert(root.CFrame==old and sitOwners.peek==nil)
''')

run('Backtrack tracer curves texture opacity and bounded cleanup', '''
local vec={}; vec.__index=function(t,k) if k=='Magnitude' then return math.abs(t.x) end end; vec.__add=function(a,b) return setmetatable({x=a.x+b.x},vec) end; vec.__sub=function(a,b) return setmetatable({x=a.x-b.x},vec) end; vec.__mul=function(a,b) return setmetatable({x=a.x*b},vec) end
local function v(x) return setmetatable({x=x},vec) end
local records={}; local Instance={new=function(c) local o={class=c}; function o:Destroy() self.destroyed=true end; table.insert(records,o); return o end}
local Vector3={new=function(x) return v(x) end}; local CFrame={new=function(p,look) return {position=p,look=look} end,Angles=function() return 'rotated' end}
local Color3={new=function() return 'white' end,fromRGB=function() return 'green' end}; local ColorSequence={new=function(a,b) return {a,b} end}
local NumberSequence={new=function(x) return x end}; local NumberSequenceKeypoint={new=function(t,x) return {t,x} end}
local Enum={TextureMode={Wrap='wrap'},EasingStyle={Linear='linear'}}; local TweenInfo={new=function() return {} end}; local TweenService={Create=function() return {Play=function() end} end}
local now=0; local os={clock=function() return now end}; local delays={}
local Workspace={}; local Debris={AddItem=function(_,object,duration) object.expiry=duration end}; local task={delay=function(n,fn) table.insert(delays,{n,fn}) end}
''', fragment('local tracer = {enabled = false', "-- Tomboy's packet path renders"), '''
tracer.enabled=true; tracer.style='Backtrack'; tracer.texture='DNA'; tracer.curve1=-3; tracer.curve2=4; tracer.segments=20; tracer.opacity1=0.8; tracer.opacity2=0.4
local aim={Position=v(1),CFrame={LookVector=v(1)}}; local target={Position=v(10)}; emitTracer(aim,target,v(4))
local beam=records[6]; assert(beam.Texture=='rbxassetid://119094363918228' and beam.CurveSize0==-3 and beam.CurveSize1==4 and beam.Segments==20)
assert(math.abs(beam.Transparency[1][2]-0.2)<0.001 and math.abs(beam.Transparency[2][2]-0.6)<0.001 and records[2].CFrame.position.x==4 and records[3].CFrame=='rotated')
tracer.holdFade=true; tracer.lifetime=2; emitTracer(aim,target,v(4)); local folder=records[7]; local held=records[12]
assert(folder.expiry==2.2 and tracer.fading[folder] and math.abs(held.Transparency[1][2]-0.2)<0.001)
tracer.updateFades(1); assert(math.abs(held.Transparency[1][2]-0.2)<0.001)
tracer.updateFades(2.1); assert(math.abs(held.Transparency[1][2]-0.6)<0.001 and math.abs(held.Transparency[2][2]-0.8)<0.001)
tracer.updateFades(2.21); assert(not tracer.fading[folder] and held.Transparency[1][2]==1)
for i=1,100 do emitTracer(aim,target,v(4)) end; assert(#tracer.active==100 and records[1].destroyed and folder.destroyed)
clearTracers(); assert(#tracer.active==0 and next(tracer.fading)==nil); for _,v in ipairs(delays) do v[2]() end; assert(#tracer.active==0)
''')

run('categorized hit sounds and restoration', '''
local modifiedSounds={}; local audioOriginal={}; local state={customHitsound=false,hitsoundName='legacy',hitsoundVolume=0.5}
local hitSounds={['never lose']='default',legacy='legacy-id',['csgo kill']='kill-id',rust='rust-id'}; local hitSoundNames={'never lose','rust','csgo kill'}
local controls={}; local hitFeedback={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Button=function(_,o) controls[o.Name]=o.Callback end}
local made={}; local Instance={new=function() local x={Play=function(self) self.played=true end,Destroy=function(self) self.destroyed=true end}; table.insert(made,x); return x end}; local game={GetService=function() return {} end}; local Debris={AddItem=function(_,o,n) o.debris=n end}; local function warn() end
''', fragment('local function restoreHitSounds(category)', '\nlocal hitFeedback = Settings:Section') + '\n' + fragment('-- Backtrack uses distinct MainGui sound IDs', '-- ProjectileInflict observations'), '''
local function sound(id) return {Parent=true,SoundId=id,Volume=0.8,PlaybackSpeed=1.2,IsA=function(_,s) return s=='Sound' end} end
local head=sound('rbxassetid://4585351098'); state.hitSoundStyles.apply(head); assert(head.SoundId=='rbxassetid://4585351098')
state.customHitsound=true; state.hitSoundStyles.apply(head); assert(head.SoundId=='legacy-id' and modifiedSounds[head].category=='legacy'); restoreHitSounds('legacy'); assert(head.SoundId=='rbxassetid://4585351098' and head.Volume==0.8)
controls.hitsound_head_enabled(true); controls.hitsound_head_name('rust'); controls.hitsound_head_volume(250); controls.hitsound_head_pitch(0.7)
audioOriginal[head]={id=head.SoundId,volume=0.8,speed=1.2}; head.Volume=0.1; state.hitSoundStyles.apply(head); assert(head.SoundId=='rust-id' and head.Volume==2.5 and head.PlaybackSpeed==0.7 and not audioOriginal[head])
head.Volume=0.4; controls.hitsound_head_enabled(false); assert(head.SoundId=='rbxassetid://4585351098' and head.Volume==0.4 and head.PlaybackSpeed==1.2)
local kill=sound('rbxassetid://9120454415'); state.hitSoundStyles.apply(kill); assert(kill.SoundId=='rbxassetid://9120454415'); controls.hitsound_kill_enabled(true); state.hitSoundStyles.apply(kill); assert(kill.SoundId=='kill-id' and modifiedSounds[kill].id=='rbxassetid://9120454415')
controls['Preview Headshot sound'](); assert(made[1].played and made[1].SoundId=='rust-id' and made[1].Volume==2.5 and made[1].PlaybackSpeed==0.7 and made[1].debris==15)
controls['Preview Kill sound'](); assert(made[1].destroyed and made[2].SoundId=='kill-id'); state.hitSoundStyles.clearPreview(); assert(made[2].destroyed)
local unrelated=sound('other'); state.hitSoundStyles.apply(unrelated); assert(unrelated.SoundId=='other'); restoreHitSounds(); assert(kill.SoundId=='rbxassetid://9120454415')
''')

run('Backtrack friend and enemy priority with clan refresh', '''
local state={}; local selected='Alice'; local playerList={Get=function() return selected end}
local Client={Name='Me',UserId=1}; local alice={Name='Alice',UserId=2}; local bob={Name='Bob',UserId=3}; local eve={Name='Eve',UserId=4}
local Players={FindFirstChild=function(_,n) return ({Alice=alice,Bob=bob,Eve=eve})[n] end}
local owner='Bob'; local members={{Name='Me'},{Name='Alice'}}; local clan={GetAttribute=function() return owner end,FindFirstChild=function(_,name) if name=='Me' then return members[1] end end,GetChildren=function() return members end}
local clanFolder={GetChildren=function() return {clan} end}; local ReplicatedStorage={FindFirstChild=function(_,n) if n=='Clans' then return clanFolder end end}
local controls={}; local playersSection={Button=function(_,o) controls[o.Name]=o.Callback end,Label=function() end}; local Library={Notify=function() end}
''', fragment('-- Backtrack\'s per-player priority classifications', 'playersSection:Button({Name = "Spectate selected player"'), '''
local p=state.targetPolicy; p.refresh(10); assert(p.teammates.Alice and p.teammates.Bob and not p.teammates.Me); assert(p.rank(alice)==nil and p.rank(bob)==nil and p.rank(eve)==2)
controls['Mark selected player enemy'](); assert(p.rank(alice)==1)
selected='Eve'; controls['Mark selected player friendly'](); assert(p.rank(eve)==nil)
p.targetFriendlies=true; assert(p.rank(eve)==3 and p.rank(bob)==3); p.prioritizeEnemies=false; assert(p.rank(alice)==2 and p.rank(eve)==2)
controls['Reset selected player priority'](); assert(p.rank(eve)==2); selected='Missing'; assert(not p.assign('Enemy'))
members={}; owner='Me'; p.refresh(11); assert(p.teammates.Alice); p.refresh(12); assert(not p.teammates.Alice)
''')

run('multi hitbox selection scans enabled parts and respects filters', '''
local vec={}; vec.__index=function(t,k) if k=='Magnitude' then return math.sqrt(t.x*t.x+t.y*t.y) end end
vec.__sub=function(a,b) return setmetatable({x=a.x-b.x,y=a.y-b.y},vec) end; vec.__div=function(a,b) return setmetatable({x=a.x/b,y=a.y/b},vec) end
local function v(x,y,screen) return setmetatable({x=x,y=y or 0,screen=screen},vec) end; local Vector2={new=v}
local camera={ViewportSize=v(200,200),CFrame={Position=v(0,0)}}; function camera:WorldToViewportPoint(p) return {X=p.screen,Y=100,Z=1},true end
local function part(x,screen) return {Position=v(x,0,screen),IsA=function(_,c) return c=='BasePart' end} end
local head=part(100,150); local torso=part(40,105); local parts={Head=head,UpperTorso=torso}; local char={FindFirstChildOfClass=function() return {Health=100} end,FindFirstChild=function(_,name) return parts[name] end}
local Client={}; local Players={GetPlayers=function() return {Client,{Name='Other',Character=char}} end}; local Workspace={FindFirstChild=function() end}; local UserInputService={GetMouseLocation=function() return v(100,100) end}
local targeting={part='Head',multiParts=true,selectedParts={'Head','UpperTorso'},maxDistance=1000,useFov=true,fov=100,visibility=false,wallbang={},sorting='Screen center',targetPlayers=true}
local state={}; local playerList={}; local aimParts={'Head','UpperTorso'}; local manipulation={enabled=false}; local function visibleTarget(_,_,p) return p~=torso end
''', fragment('local function findAimTarget(camera, infoOnly)', "state.createPacketAuto(targetingSection"), '''
assert(findAimTarget(camera)==torso); targeting.visibility=true; assert(findAimTarget(camera)==head)
targeting.visibility=false; targeting.selectedParts={'Head'}; assert(findAimTarget(camera)==head)
targeting.selectedParts={}; assert(findAimTarget(camera)==nil); targeting.multiParts=false; assert(findAimTarget(camera)==head)
''')

run('Backtrack auto shoot timing cancellation and click release', '''
local targeting={trigger=false}; local tpRequestFire=false; local released=0; local function releaseTrigger() released+=1 end
local function mouse1press() end; local function mouse1release() end
local controls={}; local targetingSection={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() end}
local Library={Flags={}}; local function warn() end
''', fragment('-- Backtrack auto-shoot uses a delay', 'targetingSection:Toggle({Name = "Triggerbot (visible targets)"'), '''
local a=targeting.autoShoot; controls.auto_shoot(true); controls.auto_shoot_delay(0.1); controls.auto_shoot_interval(0.2)
local target={}; assert(not a.update(1,target,true)); assert(a.update(1.1,target,true)); assert(a.update(1.12,target,true)); assert(not a.update(1.16,target,true))
assert(not a.update(1.29,target,true)); assert(a.update(1.31,target,true)); assert(not a.update(1.32,target,false) and a.target==nil)
local other={}; assert(not a.update(2,other,true)); assert(a.update(2.11,other,true)); controls.auto_shoot(false); assert(released==1 and not a.enabled and not a.untilTime)
controls.auto_shoot(true); targeting.trigger=true; controls.auto_shoot(false); assert(released==1)
''')

run('ESP case formatting', '''
local state={}; local controls={}; local visual={Dropdown=function(_,o) controls[o.Flag]=o.Callback end}
''', fragment('-- Backtrack text casing, optional', 'visual:Dropdown({Name = "Distance unit"'), '''
assert(state.formatEspCase('Alice SMG')=='Alice SMG'); controls.esp_text_case('Uppercase'); assert(state.formatEspCase('Alice SMG')=='ALICE SMG')
controls.esp_text_case('Lowercase'); assert(state.formatEspCase('Alice SMG')=='alice smg')
controls.esp_text_case('Titlecase'); assert(state.formatEspCase("ALICE'S CORPSE") == "Alice's Corpse")
controls.esp_text_case('Original'); assert(state.formatEspCase('aBc')=='aBc')
''')

run('aim assist camera and mouse methods preserve isolation', '''
local targeting={smoothing=8}; local callbacks={}; local targetingSection={Dropdown=function(_,o) callbacks[o.Flag]=o.Callback end}
local moves={}; local fail=false; local function mousemoverel(x,y) if fail then error('mouse error') end; table.insert(moves,{x,y}) end
local UserInputService={GetMouseLocation=function() return {X=100,Y=200} end}; local CFrame={new=function(origin,target) return {origin=origin,target=target} end}
local camera={CFrame={Position='origin',Lerp=function(_,goal,factor) return {goal=goal,factor=factor} end},WorldToViewportPoint=function() return {X=140,Y=160,Z=1},true end}
local Library={Flags={}}; local function warn() end
''', fragment('-- Backtrack aim assist supports Camera and Mouse methods', 'targetingSection:Slider({Name = "Aim speed"'), '''
local part={Position='target'}; assert(targeting.applyAim(camera,part,0.05)); assert(camera.CFrame.factor==0.4 and camera.CFrame.goal.target=='target')
callbacks.aim_method('Mouse'); local frame=camera.CFrame; assert(targeting.applyAim(camera,part,0.05)); assert(moves[1][1]==16 and moves[1][2]==-16 and camera.CFrame==frame)
fail=true; local ok=targeting.applyAim(camera,part,0.05); assert(not ok and camera.CFrame==frame)
camera.WorldToViewportPoint=function() return {X=140,Y=160,Z=-1},false end; fail=false; assert(targeting.applyAim(camera,part,0.05) and #moves==1)
''')

run('world ESP icons replicated and custom asset lifecycle', '''
local Color3={new=function() return 'white' end,fromRGB=function() return 'colored' end}; local Vector2={new=function(x,y) return {X=x,Y=y} end}; local UDim2={fromOffset=function(x,y) return {x,y} end}
local controls={}; local section={Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Toggle=function(_,o) controls[o.Flag]=o.Callback end,TextBox=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}
local Visuals={Section=function() return section end}; local state={fontSize=14,espFont=0,formatEspDistance=function() return 'dist' end}; state.organizeSection=function(_,s) return s end; local worldOverlay={}; local Client={Name='Me'}
local function drawing(_,o) return o end; local images={}; local Instance={new=function() local x={Destroy=function(self) self.destroyed=true end}; table.insert(images,x); return x end}; local Library={UI={ScreenGUI={}}}
local itemIcon={Image='rbxassetid://123',IsA=function(_,c) return c=='ImageLabel' end}; local props={FindFirstChild=function(_,n) if n=='ItemIcon' then return itemIcon end end}; local item={FindFirstChild=function(_,n) if n=='ItemProperties' then return props end end}; local items={FindFirstChild=function(_,n) if n=='Rifle' then return item end end}; local ReplicatedStorage={FindFirstChild=function(_,n) if n=='ItemsList' then return items end end}
local vec={}; vec.__sub=function() return {Magnitude=10} end; local pos=setmetatable({},vec); local obj={Name='Rifle',Parent=true,Position=pos,IsA=function(_,c) return c=='BasePart' end}; local camera={CFrame={Position=pos},WorldToViewportPoint=function() return {X=100,Y=200,Z=1},true end}
''', fragment('-- Backtrack world categories', '\nlocal display = Misc:Section'), '''
controls.world_icon_item(true); controls.world_name_item(false); local seen={}; state.worldEsp.mark(obj,'item',camera,seen); local icon=images[1]
assert(icon.Visible and icon.Image=='rbxassetid://123' and icon.Position[2]==200 and not worldOverlay[obj].Visible)
controls.world_icon_asset_item('rbxassetid://456'); controls.world_icon_size_item(22); controls.world_icon_opacity_item(25); state.worldEsp.mark(obj,'item',camera,seen); assert(#images==1 and icon.Image=='rbxassetid://456' and icon.Size[1]==22 and icon.ImageTransparency==0.75)
controls.world_icon_asset_item('invalid'); state.worldEsp.mark(obj,'item',camera,seen); assert(icon.Image=='rbxassetid://123')
for _,kind in ipairs({'corpse','item','vehicle','exit','heli'}) do controls['world_icon_opacity_'..kind](45); assert(state.worldEsp.styles[kind].iconOpacity==0.45) end
controls.world_corpse_self_icon_color('self-icon'); controls.world_corpse_self_icon_opacity(30); controls.world_icon_corpse(true); controls.world_icon_asset_corpse('789'); obj.Name='Me'; controls.world_corpse_self(true); state.worldEsp.mark(obj,'corpse',camera,seen); assert(icon.ImageColor3=='self-icon' and icon.ImageTransparency==0.7)
controls.world_icon_corpse(false); state.worldEsp.mark(obj,'corpse',camera,seen); assert(not icon.Visible); state.worldEsp.clearIcon(obj); assert(icon.destroyed and not state.worldEsp.icons[obj])
''')

run('viewmodel arm gun transparency and restoration', '''
local controls={}; local deltaVisuals={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function() end,Label=function() return {ColorPicker=function() end} end}
local Color3={new=function() return 'white' end}; local Enum={Material={SmoothPlastic='smooth'}}
local item={IsA=function(_,c) return c=='Model' end,FindFirstChild=function() return nil end}; local armParent={IsA=function() return false end}
local function part(name,parent)
 local p={Name=name,Parent=parent,Color='old',Material='plastic',Transparency=0,LocalTransparencyModifier=0.2,TextureID='texture'}
 function p:IsA(c) return c=='BasePart' or c=='MeshPart' end; function p:IsDescendantOf(o) return self.Parent==o end; function p:FindFirstChildOfClass() return nil end; return p
end
local arm=part('LeftArm',armParent); local gun=part('Barrel',item); local aim=part('AimPart',item)
local vm={GetChildren=function() return {} end,GetDescendants=function() return {arm,gun,aim} end,FindFirstChild=function(_,n) if n=='Item' then return item end end}
local camera={FindFirstChild=function(_,n) if n=='ViewModel' then return vm end end}; local Workspace={CurrentCamera=camera}; local clock=1; local os={clock=function() return clock end}
local cb; local Library={Connection=function(_,_,f) cb=f end}; local RunService={Heartbeat={}}
''', fragment('local vmStyle = {arms = false', '-- Backtrack viewmodel highlight') + '\n' + fragment('deltaVisuals:Toggle({Name = "Arm chams"', '-- Backtrack local-character chams:'), '''
controls.vm_arm_chams(true); controls.vm_gun_chams(true); controls.vm_arm_transparency(50); controls.vm_gun_transparency(25); cb()
assert(math.abs(arm.LocalTransparencyModifier-0.6)<0.0001 and math.abs(gun.LocalTransparencyModifier-0.4)<0.0001 and aim.LocalTransparencyModifier==0.2)
controls.vm_hide_arms(true); clock=2; cb(); assert(arm.LocalTransparencyModifier==1 and math.abs(gun.LocalTransparencyModifier-0.4)<0.0001)
controls.vm_hide_arms(false); controls.vm_arm_chams(false); controls.vm_gun_chams(false); clock=3; cb(); assert(arm.LocalTransparencyModifier==0.2 and gun.LocalTransparencyModifier==0.2 and gun.TextureID=='texture')
''')

run('third person pitch visualization follows attribute and restores', '''
local mt={}; mt.__mul=function(a,b) return setmetatable({v=a.v+b.v},mt) end
local function frame(v) return setmetatable({v=v},mt) end; local CFrame={Angles=function(x) return frame(x) end}
local joint={Parent=true,C0=frame(1),IsA=function(_,n) return n=='Motor6D' end}; local torso={FindFirstChild=function(_,n) if n=='Waist' then return joint end end}; local angle=0.2
local character={FindFirstChild=function(_,n) if n=='UpperTorso' then return torso end end,GetAttribute=function(_,n) if n=='UpAngle' then return angle end end}
local state={}; local controls={}; local deltaVisuals={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() end}; local Library={Connection=function() end}; local RunService={Heartbeat={}}; local Client={Character=character}; local thirdPerson={enabled=true}
''', fragment('-- Backtrack-style third-person pitch visualization', '-- Project Delta viewmodels use textured meshes'), '''
local p=state.pitchVisual; local original=joint.C0; controls.visualize_pitch(true); p.update(character,true); assert(joint.C0.v==1.2)
controls.visual_pitch_custom(true); controls.visual_pitch_value(-0.5); p.update(character,true); assert(joint.C0.v==0.5)
local external=frame(2); joint.C0=external; p.update(character,true); assert(joint.C0.v==1.5); p.update(character,false); assert(joint.C0==external)
p.update(character,true); local newer=frame(3); joint.C0=newer; controls.visualize_pitch(false); assert(joint.C0==newer and p.joint==nil)
''')

run('custom pitch only rewrites tracked tilt calls across hook orders', '''
local env={}; local function getgenv() return env end; local game={}; local method='FireServer'; local caller=false
local function checkcaller() return caller end; local function getnamecallmethod() return method end; local function setnamecallmethod(m) method=m end; local function newcclosure(f) return f end
local function typeof(x) return type(x)=='table' and x.instance and 'Instance' or type(x) end
local calls={}; local base=function(o,...) table.insert(calls,{object=o,method=method,args=table.pack(...)}); return 'ok',nil,42 end
local chain=base; local function hookmetamethod(_,_,f) local old=chain; chain=f; return old end
local remotes={}; local tilt={instance=true,Name='UpdateTilt',Parent=remotes,IsA=function(_,c) return c=='RemoteEvent' end}; local projectile={instance=true,Name='ProjectileInflict',Parent=remotes}; local other={instance=true,Name='UpdateTilt',Parent={}}
local ReplicatedStorage={FindFirstChild=function(_,n) if n=='Remotes' then return {FindFirstChild=function(_,name) if name=='UpdateTilt' then return tilt end end} end end}
local callbacks={}; local combat={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() end}; local state={}
local Library={Flags={},Connection=function() end}; local RunService={Heartbeat={}}; local function warn() end
local hitLogHookKey='__gamesense_delta_hitlog_hook_v2'; local tasks={}; local task={defer=function(f) table.insert(tasks,f) end}
''', fragment('local function installHitLogHook()', '\nlocal function updateHitHook') + '\n' + fragment("-- Backtrack's custom pitch rewrites", "-- Backtrack's custom animation uses"), '''
for order=1,2 do
 chain=base; calls={}; tasks={}; env.__gamesense_delta_hitlog_hook_v2=nil; env.__gamesense_delta_pitch_v1=nil; state.pitchHook=nil
 local observer
 if order==1 then observer=assert(installHitLogHook()); callbacks.custom_pitch(true) else callbacks.custom_pitch(true); observer=assert(installHitLogHook()) end
 observer.enabled=true; observer.remotes=remotes; observer.onProjectile=function() end; callbacks.custom_pitch_value(0.5)
 method='FireServer'; local a,b,c=chain(tilt,9,8,7,6,'tail',nil); assert(a=='ok' and b==nil and c==42)
 local sent=calls[#calls]; assert(sent.method=='FireServer' and sent.args.n==6 and sent.args[1]==0.5 and sent.args[2]==nil and sent.args[3]==0 and sent.args[4]==0 and sent.args[5]=='tail')
 chain(projectile,'part',nil,'token'); sent=calls[#calls]; assert(sent.method=='FireServer' and sent.args.n==3 and sent.args[1]=='part' and sent.args[3]=='token')
 chain(other,9); assert(calls[#calls].args[1]==9); caller=true; chain(tilt,9); assert(calls[#calls].args[1]==9); caller=false
 method='InvokeServer'; chain(tilt,9); assert(calls[#calls].args[1]==9)
 callbacks.custom_pitch(false); method='FireServer'; chain(tilt,9); assert(calls[#calls].args[1]==9 and not state.pitchHook.remote)
end
''')

run('custom animation lifecycle permission errors and respawn', '''
local state={}; local controls={}; local combat={Toggle=function(_,o) controls[o.Flag]=o.Callback end,TextBox=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() end}; local Library={Connection=function() end}; local RunService={Heartbeat={}}
local now=1; local os={clock=function() return now end}; local warns=0; local function warn() warns+=1 end
local created={}; local Instance={new=function(kind) assert(kind=='Animation'); local obj={Destroy=function(self) self.destroyed=true end}; table.insert(created,obj); return obj end}
local loaded={}; local fail=false; local animator={LoadAnimation=function(_,object) if fail then error('not permitted') end; local t={Animation=object,Play=function(self) self.played=true end,Stop=function(self) self.stopped=true end,Destroy=function(self) self.destroyed=true end,AdjustSpeed=function(self,v) self.speed=v end}; table.insert(loaded,t); return t end}
local humanoid={Health=100,FindFirstChildOfClass=function(_,n) if n=='Animator' then return animator end end}; local char={FindFirstChildOfClass=function(_,n) if n=='Humanoid' then return humanoid end end}; local Client={Character=char}
''', fragment("-- Backtrack's custom animation uses", 'local fakeLagGhosts = {}'), '''
local a=state.customAnimation; controls.custom_animation_id('123'); controls.custom_animation_time(2); controls.custom_animation_speed(3); controls.custom_animation(true)
assert(#loaded==1 and loaded[1].Animation.AnimationId=='rbxassetid://123' and loaded[1].Looped and loaded[1].played and loaded[1].TimePosition==2 and loaded[1].speed==3)
controls.custom_animation_time(4); assert(loaded[1].TimePosition==4); controls.custom_animation_id('rbxassetid://456'); assert(loaded[1].stopped and loaded[1].destroyed and created[1].destroyed)
a.update(2); assert(#loaded==2 and loaded[2].Animation.AnimationId=='rbxassetid://456'); humanoid.Health=0; a.update(3); assert(loaded[2].destroyed)
humanoid.Health=100; fail=true; a.update(4); local n=#created; a.update(4.5); assert(#created==n and warns==1); fail=false; a.update(6.1); assert(#loaded==3)
controls.custom_animation(false); assert(loaded[3].destroyed and not a.track); controls.custom_animation_id('invalid'); assert(a.id=='')
''')

run('Tomboy manipulation search buffer cache and bounded scan', '''
local vec={}; vec.__index=function(a,k)
 if k=='Magnitude' then return math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z) end
 if k=='Unit' then local m=math.sqrt(a.X*a.X+a.Y*a.Y+a.Z*a.Z); return setmetatable({X=a.X/m,Y=a.Y/m,Z=a.Z/m},vec) end
 if k=='Dot' then return function(x,y) return x.X*y.X+x.Y*y.Y+x.Z*y.Z end end
end
vec.__add=function(a,b) return setmetatable({X=a.X+b.X,Y=a.Y+b.Y,Z=a.Z+b.Z},vec) end
vec.__sub=function(a,b) return setmetatable({X=a.X-b.X,Y=a.Y-b.Y,Z=a.Z-b.Z},vec) end
vec.__unm=function(a) return setmetatable({X=-a.X,Y=-a.Y,Z=-a.Z},vec) end
vec.__mul=function(a,b) return setmetatable({X=a.X*b,Y=a.Y*b,Z=a.Z*b},vec) end
local function v(x,y,z) return setmetatable({X=x,Y=y,Z=z},vec) end
local camera={CFrame={Position=v(0,0,0),RightVector=v(1,0,0),UpVector=v(0,1,0)}}; local part={Position=v(0,0,100),Parent={}}
local manipulation={distance=5,cursor=1}; local Client={Character={}}; local RaycastParams={new=function() return {} end}; local Enum={RaycastFilterType={Exclude='exclude'}}
local wall={Instance={IsDescendantOf=function() return false end}}; local threshold=3; local rays=0; local direct=false
local Workspace={FindFirstChild=function() return nil end}
function Workspace:Raycast(origin,direction)
 rays+=1
 if direction.Z > 20 then
  if origin.Magnitude<0.001 then if direct then return nil else return wall end end
  if math.abs(origin.X)>=threshold then return nil end
  return wall
 end
 return nil
end
''', fragment('-- Tomboy\'s wider, target-sorted offset search', '\nlocal triggerHeld, tpRequestFire'), '''
local origin=findManipulatedOrigin(camera,part,nil); assert(origin and math.abs(origin.X)>=3 and origin.Magnitude<=5 and manipulation.cursor==1)
rays=0; local reused=findManipulatedOrigin(camera,part,origin); assert(reused==origin and rays==3)
threshold=100; rays=0; manipulation.distance=50; assert(findManipulatedOrigin(camera,part,origin)==nil and rays<=205 and manipulation.cursor==101)
rays=0; assert(findManipulatedOrigin(camera,part,nil)==nil and rays<=201 and manipulation.cursor==201)
manipulation.distance=5; manipulation.cursor=1; manipulation.method='V3'; threshold=4.99
local extended=findManipulatedOrigin(camera,part,nil); assert(extended and extended.Magnitude<=5)
rays=0; assert(findManipulatedOrigin(camera,part,extended)==extended and rays==3)
manipulation.method='V1'; manipulation.cursor=1; local capped=findManipulatedOrigin(camera,part,nil); assert(capped and capped.Magnitude<=5)
direct=true; assert(findManipulatedOrigin(camera,part,nil)==nil and manipulation.cursor==1)
''')

run('Tomboy manipulation aims from chosen origin without moving aimpart', '''
local vec={}; vec.__add=function(a,b) return setmetatable({x=a.x+b.x},vec) end; vec.__sub=function(a,b) return setmetatable({x=a.x-b.x},vec) end
local function v(x) return setmetatable({x=x},vec) end
local env={}; local function getgenv() return env end; local function newcclosure(f) return f end
local wrapped,seen; local function original(_,ammo,aim) seen=aim.CFrame; return 'ok' end; local function hookfunction(_,f) wrapped=f; return original end
local ReplicatedStorage={FindFirstChild=function(_,n) if n=='Modules' then return {FindFirstChild=function() return {FindFirstChild=function() return {} end} end} elseif n=='AmmoTypes' then return {FindFirstChild=function(_,x) return x=='ammo' end} end end}
local function require() return {CreateBullet=original} end; local function typeof(v) return type(v)=='table' and v.Name and 'Instance' or type(v) end
local CFrame={new=function(origin,look) return {origin=origin,look=look} end}
''', fragment('-- Opt-in CreateBullet hook', '-- Pin.Reta instant-hit timestamp adjustment'), '''
local m=assert(installBulletHook()); m.enabled=true; m.hitChance=100; m.target={Parent=true,Position=v(100)}; m.origin=v(10); m.aimOriginMode='Tomboy'
local aim={Name='AimPart',Position=v(2),CFrame='original',IsA=function() return true end}; assert(wrapped({},'ammo',aim)=='ok'); assert(seen.origin.x==2 and seen.look.x==92 and aim.CFrame=='original')
m.aimOriginMode='V3'; wrapped({},'ammo',aim); assert(seen.origin.x==2 and seen.look.x==92 and aim.CFrame=='original')
m.aimOriginMode='Pin.Reta'; wrapped({},'ammo',aim); assert(seen.origin.x==10 and seen.look.x==100 and aim.CFrame=='original')
''')

run('Tomboy-inspired highlight color and pulse effects', '''
local state={espChamsAlpha=0.6,espChamsOutlineAlpha=0.2}; local controls={}; local visual={Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}; local Color3={fromHSV=function(h,s,v) return {h=h,s=s,v=v} end,fromRGB=function(r,g,b) return {r=r,g=g,b=b} end}; local Enum={HighlightDepthMode={AlwaysOnTop="top"}}
''', fragment('-- Tomboy-inspired optional animated/health-reactive Highlight chams', 'visual:Toggle({Name = "Use account name"'), '''
local effects=state.chamsEffects; local h={FillColor='original',FillTransparency=0.6,OutlineTransparency=0.2}
effects.apply(h,50,100,0); assert(h.FillColor=='original' and h.FillTransparency==0.6)
controls.esp_chams_effect('Health'); controls.esp_chams_saturation(40); effects.apply(h,50,100,0); assert(math.abs(h.FillColor.h-1/6)<0.001 and h.FillColor.s==0.4)
controls.esp_chams_effect('Rainbow'); controls.esp_chams_pulse(true); controls.esp_chams_outline_pulse(true); effects.apply(h,20,100,0); assert(h.FillColor.h==0 and h.FillTransparency>0.6 and h.OutlineTransparency>0.2)
controls.esp_chams_effect('Static'); controls.esp_chams_split(true); controls.esp_chams_occluded_color('hidden'); h.FillColor='base'; effects.apply(h,20,100,0,false); assert(h.FillColor=='hidden' and h.DepthMode=='top')
h.FillColor='base'; controls.esp_chams_effect('Team'); effects.apply(h,20,100,0,true,'team'); assert(h.FillColor=='team')
controls.esp_chams_strobe(true); controls.esp_chams_strobe_outline(true); controls.esp_chams_rainbow_outline(true); effects.apply(h,20,100,0.3,true,'team'); assert(h.FillTransparency==1 and h.OutlineTransparency==1 and h.OutlineColor.h>0)
controls.esp_chams_strobe(false); controls.esp_chams_strobe_outline(false); controls.esp_chams_intensity(0); effects.apply(h,20,100,0,true,'team'); assert(h.FillTransparency==0 and h.OutlineTransparency==0)
''')

run('instant equip scans camera models and restores only owned speeds', '''
local callback, toggle
local weaponMods={Toggle=function(_,o) toggle=o.Callback end}
local RunService={RenderStepped={}}
local Library={Connection=function(_,signal,fn) callback=fn end}
local function track(name,speed)
 local t={Animation={Name=name},Speed=speed,Length=2,TimePosition=0}
 function t:AdjustSpeed(v) self.Speed=v end
 return t
end
local first=track('Equip',1); local second=track('Equip',2); local other=track('Fire',1); local own=track('Equip',1)
local function model(name, tracks)
 local animator={GetPlayingAnimationTracks=function() return tracks end}
 local humanoid={FindFirstChildOfClass=function(_,c) if c=='Animator' then return animator end end}
 return {Name=name,IsA=function(_,c) return c=='Model' end,FindFirstChildOfClass=function(_,c) if c=='Humanoid' then return humanoid end end}
end
local localModel=model('Self',{own}); local a=model('Other',{first,other}); local b=model('ViewModel',{second})
local Client={Name='Self',Character=localModel}; local Workspace={CurrentCamera={GetChildren=function() return {localModel,a,b} end}}
''', fragment('-- Pin.Reta/Tomboy advance camera viewmodel Equip tracks', '-- Backtrack accelerates the viewmodel'), '''
toggle(true); callback(); assert(first.Speed==15 and second.Speed==15 and other.Speed==1 and own.Speed==1); assert(first.TimePosition==1.99 and second.TimePosition==1.99)
second.Speed=3; toggle(false); assert(first.Speed==1 and second.Speed==3); callback(); assert(first.Speed==1)
''')

run('Tomboy textual target status lifecycle and state', '''
local callbacks={}; local targeting={showFov=false,useFov=true,fov=150}; local targetingSection={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end}
local Vector2={}; function Vector2.new(x,y) return setmetatable({X=x,Y=y},{__add=function(a,b) return Vector2.new(a.X+b.X,a.Y+b.Y) end,__div=function(a,n) return Vector2.new(a.X/n,a.Y/n) end}) end
local Color3={new=function(r,g,b) return {r=r,g=g,b=b} end}
local drawingSupported=true; local last
local function drawing(kind,opts) last=opts; function last:Remove() self.removed=true end; return last end
''', fragment("-- Tomboy's textual visibility/manipulation indicator", 'targetingSection:Slider({Name = "Status width"'), '''
local camera={ViewportSize=Vector2.new(800,600)}; local part={Parent={}}
callbacks.target_status_text(true); targeting.textStatus.update(camera,part,true,false); assert(last.Text=='visible' and last.Color.g==1 and last.Visible and last.Position.Y==320)
targeting.textStatus.update(camera,part,false,true); assert(last.Text=='manipulated' and last.Color.r==1 and last.Color.g==1)
targeting.showFov=true; targeting.textStatus.update(camera,part,false,false); assert(last.Text=='hidden' and last.Color.r==1 and last.Position.Y==455)
targeting.textStatus.update(nil,part,false,false); assert(not last.Visible); callbacks.target_status_text(false); targeting.textStatus.clear(); assert(last.removed and targeting.textStatus.object==nil)
''')

run('Backtrack position and independent axis rotation spoof controls', '''
local state={}; local controls={}; local combat={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end}
local Library={Flags={}}; local positionHook; local stopped=0
local function installPositionHook() return {installed=true} end
local function stopDesync() stopped+=1 end
local Vector3={new=function(x,y,z) return {x=x,y=y,z=z} end}
local mt={}; mt.__add=function(a,b) return setmetatable({pos=b,rot=a.rot},mt) end; mt.__mul=function(a,b) return setmetatable({pos=a.pos,rot=b},mt) end; mt.__index={VectorToWorldSpace=function(_,v) return v end}
local CFrame={Angles=function(p,y,r) return {p=p,y=y,r=r} end}
''', fragment('-- Backtrack-style independent local-space position and rotation spoofers.', 'combat:Toggle({Name = "Anti-aim", Flag = "aa_enabled"'), '''
local cf=setmetatable({},mt); controls.transform_position(true); controls.transform_x(4); controls.transform_y(-2); controls.transform_z(3)
local result=state.transformSpoof.apply(cf,0.1); assert(result.pos.x==4 and result.pos.y==-2 and result.pos.z==3)
controls.transform_rotation(true); controls.transform_pitch(30); controls.transform_yaw(90); controls.transform_roll(-45)
result=state.transformSpoof.apply(cf,0.1); assert(math.abs(result.rot.p-math.rad(30))<0.0001 and math.abs(result.rot.y-math.rad(90))<0.0001 and math.abs(result.rot.r-math.rad(-45))<0.0001)
controls.transform_spin_pitch(true); controls.transform_spin_yaw(true); controls.transform_spin_roll(true); controls.transform_spin_speed_pitch(2); controls.transform_spin_speed_yaw(3); controls.transform_spin_speed_roll(4)
result=state.transformSpoof.apply(cf,0.1); assert(math.abs(result.rot.p-math.rad(12))<0.0001 and math.abs(result.rot.y-math.rad(18))<0.0001 and math.abs(result.rot.r-math.rad(24))<0.0001)
controls.transform_position(false); assert(stopped==0); controls.transform_rotation(false); assert(stopped==1)
''')

run('Backtrack inventory sections and display options', '''
local state={}; local controls={}; local Color3={fromRGB=function(r,g,b) return {r,g,b} end}; local inventorySection={MultiBox=function(_,o) controls[o.Flag]=o.Callback end,Toggle=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}
local function item(name,slot,container) return {Name=name,GetAttribute=function(_,k) return slot end,FindFirstChild=function(_,k) if k=='Inventory' and container then return {} end end} end
''', fragment('-- Backtrack inventory sections classified', 'inventorySection:Slider({Name = "X position"'), '''
local f=state.inventoryFilters
assert(f.category(item('helmet','ClothingHeadware'))=='Armor'); assert(f.category(item('map','EquipmentMap'))=='Miscellaneous'); assert(f.category(item('bag',nil,true))=='Containers'); assert(f.category(item('rifle',nil))=='Hotbar')
assert(f.includes('Hotbar') and f.includes('Armor') and f.includes('Miscellaneous') and f.includes('Containers'))
controls.inventory_sections({'Armor'}); assert(f.includes('Armor') and not f.includes('Hotbar') and not f.includes('Containers'))
controls.inventory_attachments(true); assert(f.attachments); controls.inventory_sort_display(true)
local list={item('Z'),item('a')}; local ordered=f.children({GetChildren=function() return list end}); assert(ordered[1].Name=='a')
controls.inventory_group_sections(true); local rows=f.groupRows({{text='B',category='Armor'},{text='A',category='Hotbar'}}); assert(#rows==4 and rows[1].text=='Hotbar' and rows[2].text=='A' and rows[3].text=='Armor')
controls.inventory_text_itemColor('red'); controls.inventory_text_attachmentColor('green'); controls.inventory_text_sectionColor('blue'); assert(f.itemColor=='red' and f.attachmentColor=='green' and f.sectionColor=='blue')
controls.inventory_stacks(true); local scope1,scope2={},{}; local function row(scope,amount,stackable) return {scope=scope,category='Hotbar',rawName='Ammo',depth=0,amount=amount,displayName='Ammo',text='Ammo',stackable=stackable} end
local stacked=f.stackRows({row(scope1,5,true),row(scope1,10,true),row(scope2,3,true),row(scope1,1,false)}); assert(#stacked==3 and stacked[1].text=='[2x] Ammo (15x)' and stacked[2].text=='Ammo')
controls.inventory_text_itemColor({R=1,G=1,B=1}); controls.inventory_text_stackColor({R=1,G=0,B=0}); controls.inventory_text_amountColor({R=0,G=1,B=0})
local rich=f.renderText({role='item',depth=1,stackCount=2,totalAmount=15,displayName='<tag>&"'})
assert(rich:find('#FF0000',1,true) and rich:find('#00FF00',1,true) and rich:find('&lt;tag&gt;&amp;&quot;',1,true) and not rich:find('<tag>',1,true))
assert(f.renderText({role='attachment',text='<sight>'})=='&lt;sight&gt;')
controls.inventory_callsigns(true); assert(f.displayName('raw',{GetAttribute=function() return 'Call Sign' end})=='Call Sign'); controls.inventory_callsigns(false); assert(f.displayName('raw',{})=='raw')
local function attachment(name,nested) return {Name=name,Value={Name=name},IsA=function(_,c) return c=='ObjectValue' end,FindFirstChild=function(_,n) if n=='Attachments' then return nested end end} end
local function folder(children) return {GetChildren=function() return children end} end
local rows={}; f.appendAttachments(rows,folder({attachment('Sight',folder({attachment('Lens')}))}),1,'Hotbar',nil); assert(#rows==2 and rows[1].text=='  > Sight' and rows[2].text=='    > Lens')
''')

run('menu blur and tween preference lifecycle', '''
local state={}; local controls={}; local style={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function(_,o) controls[o.Flag]=o.Callback end}
local Library={UI={Faded=false},Connection=function() end}; local RunService={RenderStepped={}}; local Lighting={}
local Enum={EasingStyle={Sine='sine'},EasingDirection={In='in'}}
local created; local Instance={new=function() created={Destroy=function(self) self.destroyed=true end}; return created end}
''', fragment('-- Backtrack-style optional menu-only blur and tween customization.', 'style:Label({Message = "Menu key"})'), '''
controls.menu_blur(true); assert(created and created.Enabled and created.Size==20 and created.Parent==Lighting)
controls.menu_blur_size(8); assert(created.Size==8); Library.UI.Faded=true; state.menuAppearance.update(); assert(not created.Enabled)
Library.UI.Faded=false; state.menuAppearance.update(); assert(created.Enabled)
controls.menu_tween_style('Sine'); controls.menu_tween_direction('In'); assert(Library.UI.TweenStyle=='sine' and Library.UI.TweenDirection=='in')
state.menuAppearance.clear(); assert(created.destroyed and Library.UI.TweenStyle==nil and Library.UI.TweenDirection==nil)
''')

run('menu tween overrides preserve timing and reversals', '''
local Library={UI={},Tweens={}}; function Library:Connection() end
local TweenInfo={new=function(time,style,direction,repeats,reverses,delay) return {Time=time,EasingStyle=style,EasingDirection=direction,RepeatCount=repeats,Reverses=reverses,DelayTime=delay} end}
local used; local TweenService={Create=function(_,object,info,goal) used=info; return {Completed={},Play=function() end} end}
''', fragment('    function Library:TweenObject(Object, Info, Goal, Callback)', '    function Library:NewFlag()'), '''
local original=TweenInfo.new(0.4,'default','out',2,true,0.1); Library:TweenObject({},original,{}); assert(used==original)
Library.UI.TweenStyle='sine'; Library.UI.TweenDirection='in'; Library:TweenObject({},original,{}); assert(used~=original and used.Time==0.4 and used.EasingStyle=='sine' and used.EasingDirection=='in' and used.RepeatCount==2 and used.Reverses and used.DelayTime==0.1)
''')

run('hit particle choices emission bounds and cleanup schedule', '''
local feedback={vfxTextures={'Glow','Shards','Shine','Star'},vfxColor='blue',vfxLifetime=2,starCount=40,vfxActive={}}; local controls={}
local hitFeedback={MultiBox=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end,Slider=function(_,o) controls[o.Flag]=o.Callback end}
local objects={}; local Instance={new=function(kind) local o={kind=kind,Emit=function(self,n) self.count=n end,Destroy=function(self) self.destroyed=true end}; table.insert(objects,o); return o end}
local Vector3={new=function(...) return {...} end}; local Vector2={new=function(...) return {...} end}; local CFrame={new=function(v) return v end}; local Workspace={}
local NumberRange={new=function(...) return {...} end}; local ColorSequence={new=function(v) return v end}; local NumberSequence={new=function(v) return v end}; local NumberSequenceKeypoint={new=function(...) return {...} end}
local Debris={AddItem=function(_,o,t) o.destroyAfter=t end}; local task={delay=function(t,fn) taskFn=fn end}
''', fragment('-- The original Backtrack particle textures', 'hitFeedback:Slider({Name = "Hit star count"'), '''
feedback.emitVfx('pos'); assert(#objects==5 and #feedback.vfxActive==1 and objects[1].destroyAfter==2.25)
assert(objects[2].Texture=='rbxassetid://15153511168' and objects[3].Texture=='rbxassetid://12130244331' and objects[4].Texture=='rbxassetid://10399834408' and objects[5].Texture=='rbxassetid://14960943986')
for i=2,5 do assert(objects[i].count==10 and objects[i].Color=='blue' and objects[i].Parent==objects[1]) end
taskFn(); assert(#feedback.vfxActive==0); feedback.vfxTextures={}; feedback.emitVfx('pos'); assert(#objects==5)
''')

run('gun audio pitch replacement and ownership-aware restoration', '''
local state={customHitsound=false}; local modifiedSounds={}; local controls={}; local game={GetDescendants=function() return {} end}
local Library={Connection=function() end}; local hitFeedback={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Button=function(_,o) controls[o.Name]=o.Callback end}
''', fragment('local gunAudio = {enabled', '\n-- Tomboy offers explicit tests'), '''
local sound={Name='FireSound',SoundId='original',Volume=0.8,PlaybackSpeed=1.2,Parent=true,IsA=function(_,c) return c=='Sound' end}
gunAudio.enabled=true; gunAudio.replacementPitch=0.7; applyAudio(sound); assert(sound.SoundId==gunAudioIds.oof and sound.PlaybackSpeed==0.7)
sound.Volume=0.4; restoreAudio(); assert(sound.SoundId=='original' and sound.PlaybackSpeed==1.2 and sound.Volume==0.4)
gunAudio.enabled=false; gunAudio.gunVolume=50; applyAudio(sound); assert(sound.Volume==0.2 and sound.PlaybackSpeed==1.2); gunAudio.gunVolume=100; applyAudio(sound); assert(sound.Volume==0.4)
''')

run('health presentation animation colors and outline lifecycle', '''
local function color(value) return {value=value,Lerp=function(self,other,t) return color(self.value+(other.value-self.value)*t) end} end
local Color3={new=function() return color(0) end,fromRGB=function(r,g,b) return color((r+g+b)/255) end}; local controls={}; local state={espHealthThickness=2}
local playerShapes={}; local visual={Button=function(_,o) controls[o.Name]=o.Callback end,Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}
local created={}; local function drawing(kind,props) table.insert(created,props); return props end
local Enum={EasingStyle={Circular='circular',Quad='quad'},EasingDirection={InOut='inout',In='in'}}; local received
local TweenService={GetValue=function(_,p,style,direction) received={style,direction}; return p*p end}
''', fragment('-- Backtrack-inspired health-bar presentation', '-- Player material chams'), '''
local health=state.healthOptions; local shapes={healthBack={From='top',To='bottom'}}; local char={}; assert(health.ratio(shapes,char,1,0)==1)
controls.esp_health_animate(true); assert(health.ratio(shapes,char,0,1)==1); assert(math.abs(health.ratio(shapes,char,0,1.1)-0.5)<0.001); assert(health.ratio(shapes,char,0,1.3)==0)
assert(health.ratio(shapes,{},0.7,1.4)==0.7); controls.esp_health_animate(false); assert(health.ratio(shapes,char,0.3,2)==0.3)
controls.esp_health_curve(true); controls.esp_health_curve_style('Quad'); controls.esp_health_curve_direction('In'); controls.esp_health_animate(true)
local curved={}; assert(health.ratio(curved,char,1,3)==1); assert(health.ratio(curved,char,0,3)==1)
assert(math.abs(health.ratio(curved,char,0,3.1)-0.75)<0.001 and received[1]=='quad' and received[2]=='in')
assert(math.abs(health.ratio(curved,char,0.5,3.1)-0.75)<0.001); assert(math.abs(health.ratio(curved,char,0.5,3.2)-0.6875)<0.001)
controls.esp_health_curve(false); controls.esp_health_animate(false)
local low,mid,high=color(0),color(0.8),color(1); controls.esp_health_middle_color(mid); controls.esp_health_middle(true); assert(health.color(low,high,0.5).value==0.8)
controls.esp_health_bar_outline(true); health.updateOutline(shapes,true); assert(#created==1 and created[1].Visible and created[1].From=='top' and created[1].Thickness==6)
controls.esp_health_bar_outline(false); health.updateOutline(shapes,true); assert(not created[1].Visible); controls.esp_health_background(false); assert(not health.background)
controls.esp_health_position('Center'); assert(health.position=='Center'); controls.esp_health_glow_custom(true); assert(health.glowColorEnabled)
local hum={Health=50,MaxHealth=100}; local character={FindFirstChildOfClass=function() return hum end}; local other={}; playerShapes[{Character=character}]=other
health.testAnimation(10); assert(health.ratio(other,character,0.5,10)==0); assert(math.abs(health.ratio(other,character,0.5,10.1)-0.25)<0.001); assert(health.ratio(other,character,0.5,10.3)==0.5); assert(health.ratio(other,character,0.2,10.4)==0.2)

''')

run('transparent-body signal is opt-in and covers the R15 right lower leg', '''
local now=0; local os={clock=function() return now end}; local controls={}; local heartbeat; local notices={}
local head={Name='Head',Transparency=0,LocalTransparencyModifier=1}; function head:IsA(kind) return kind=='BasePart' end
local rightLowerLeg={Name='RightLowerLeg',Transparency=0}; function rightLowerLeg:IsA(kind) return kind=='BasePart' end
local character={GetChildren=function() return {head,rightLowerLeg} end}
local player={Name='Target',UserId=2,Character=character}
local gameplay={GetAttribute=function() return nil end}; local status={FindFirstChild=function(_,name) if name=='GameplayVariables' then return gameplay end end}
local replicatedPlayer={FindFirstChild=function(_,name) if name=='Status' then return status end end}
local playersFolder={FindFirstChild=function(_,name) if name=='Target' then return replicatedPlayer end end}
local reportList={FindFirstChild=function() return nil end}
local ReplicatedStorage={FindFirstChild=function(_,name) if name=='Players' then return playersFolder elseif name=='ReportList' then return reportList end end}
local Client={Name='Local'}; local Players={PlayerRemoving={},GetPlayers=function() return {player} end}
local section={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Label=function() end}
local Settings={Section=function() return section end}
local RunService={Heartbeat={}}
local Library={Notify=function(_,o) table.insert(notices,o) end,Connection=function(_,signal,fn) signal.callback=fn; if signal==RunService.Heartbeat then heartbeat=fn end end}
''', fragment('-- Pin.Reta streaming and detector checks use replicated UAC/status data only.', 'if Library then Library.OVXStage = "ESP" end'), '''
controls.mod_detector(true); now=3; heartbeat(); assert(#notices==0)
controls.mod_detector_invisible_parts(true); now=6; heartbeat(); assert(#notices==0)
rightLowerLeg.Transparency=1; now=9; heartbeat(); assert(#notices==1 and notices[1].Message:find('fully transparent body part') and notices[1].Message:find('unverified'))
controls.mod_detector(false); now=12; heartbeat(); assert(#notices==1)
controls.mod_detector_invisible_parts(false); now=15; heartbeat(); assert(#notices==1)
''')

run('master feature hotkeys toggle hold and safe release', '''
local state={organizeSection=function(_,section) return section end}; local controls={}; local section={Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Toggle=function(_,o) controls[o.Flag]=o.Callback end,Label=function() end}
local panel,header,text={},{},{}; local function createHudPanel() return panel,header,text end; local UDim2={fromOffset=function(x,y) return {x,y} end}
local Settings={Section=function() return section end}; local Enum={UserInputType={Keyboard='keyboard'},KeyCode={A='A',B='B',C='C',Insert='insert'}}
local callbacks={}; local Library={NewUI=true,UI={Faded=true,CloseBind='insert'},Flags={},Connection=function(_,signal,cb) callbacks[signal]=cb end}
local UserInputService={InputBegan='began',InputEnded='ended',WindowFocusReleased='focus',GetFocusedTextBox=function() return nil end}; local RunService={Heartbeat='heartbeat'}
local function flag(initial)
 local o={value=initial,changes=0}; function o:Get() return self.value end; function o:Set(v) self.value=v; self.changes+=1 end; return o
end
Library.Flags.aim_enabled=flag(false); Library.Flags.silent_aim=flag(false); Library.Flags.esp=flag(true); Library.Flags.gun_no_recoil=flag(false); Library.Flags.resolve_sit=flag(false)
''', fragment('-- Backtrack provides configurable binds for individual features.', '-- Install the core organization before optional config'), '''
local h=state.featureHotkeys; assert(#h.entries==68); for _,e in ipairs(h.entries) do assert(e.key=='None' and e.mode=='Toggle') end
controls.feature_key_resolve_sit('D'); h.begin({UserInputType='keyboard',KeyCode='D'},false); assert(Library.Flags.resolve_sit:Get()); callbacks.ended({UserInputType='keyboard',KeyCode='D'}); Library.Flags.resolve_sit:Set(false)
controls.feature_key_aim_enabled('A'); h.begin({UserInputType='keyboard',KeyCode='A'},false); assert(Library.Flags.aim_enabled:Get()); h.begin({UserInputType='keyboard',KeyCode='A'},false); assert(Library.Flags.aim_enabled:Get()); callbacks.ended({UserInputType='keyboard',KeyCode='A'}); h.begin({UserInputType='keyboard',KeyCode='A'},true); assert(not Library.Flags.aim_enabled:Get()); callbacks.ended({UserInputType='keyboard',KeyCode='A'}); Library.UI.Faded=false; h.begin({UserInputType='keyboard',KeyCode='A'},false); assert(Library.Flags.aim_enabled:Get()); callbacks.ended({UserInputType='keyboard',KeyCode='A'}); Library.Flags.aim_enabled:Set(false); Library.UI.Faded=true
controls.feature_key_gun_no_recoil('C'); h.begin({UserInputType='keyboard',KeyCode='C'},false); assert(Library.Flags.gun_no_recoil:Get())
controls.feature_key_silent_aim('A'); h.begin({UserInputType='keyboard',KeyCode='A'},false); assert(Library.Flags.aim_enabled:Get() and not Library.Flags.silent_aim:Get()); callbacks.ended({UserInputType='keyboard',KeyCode='A'}); Library.Flags.aim_enabled:Set(false)
controls.feature_key_mode_aim_enabled('Hold'); h.begin({UserInputType='keyboard',KeyCode='A'},false); h.begin({UserInputType='keyboard',KeyCode='A'},false); assert(Library.Flags.aim_enabled:Get()); callbacks.ended({UserInputType='keyboard',KeyCode='A'}); assert(not Library.Flags.aim_enabled:Get())
controls.feature_key_esp('B'); controls.feature_key_mode_esp('Hold'); h.begin({UserInputType='keyboard',KeyCode='B'},false); callbacks.focus(); assert(Library.Flags.esp:Get())
h.begin({UserInputType='keyboard',KeyCode='A'},false); Library.UI.Faded=false; callbacks.heartbeat(); assert(Library.Flags.aim_enabled:Get()); callbacks.ended({UserInputType='keyboard',KeyCode='A'}); assert(not Library.Flags.aim_enabled:Get())
Library.UI.Faded=true; controls.feature_key_aim_enabled('MB4'); h.begin({UserInputType={Name='MouseButton4'}},false); assert(Library.Flags.aim_enabled:Get()); callbacks.ended({UserInputType={Name='MouseButton4'}}); assert(not Library.Flags.aim_enabled:Get())
controls.feature_key_mode_aim_enabled('Always on'); assert(Library.Flags.aim_enabled:Get()); Library.Flags.aim_enabled:Set(false); h.ensureAlways(h.entries[1]); assert(Library.Flags.aim_enabled:Get()); controls.feature_key_mode_aim_enabled('Toggle'); Library.Flags.aim_enabled:Set(false)
local rejected=Library.Flags.silent_aim; function rejected:Set(v) self.changes+=1; self.value=false end; controls.feature_key_mode_silent_aim('Always on'); local attempts=rejected.changes; h.ensureAlways(h.entries[2]); assert(rejected.changes==attempts and h.entries[2].alwaysFailed); controls.feature_key_mode_silent_aim('Toggle')
controls.feature_hotkeys_hud(true); h.updatePanel(5); assert(panel.Visible and text.Text:find('Camera aim')); controls.feature_hotkeys_active_only(true); h.updatePanel(6); assert(not text.Text:find('Camera aim') and text.Text:find('Player ESP')); controls.feature_hotkeys_hud(false); assert(not panel.Visible)
''')

run('target panel switch interval handles targets, loss, and disabling', '''
local targeting, controls = {}, {}
local targetingSection = {Toggle=function(_,o) controls[o.Flag]=o.Callback end, Slider=function(_,o) controls[o.Flag]=o.Callback end}
''', fragment('-- Backtrack throttles target-indicator target changes;', '-- Pin.Reta exposes target panel background'), '''
local h=targeting.hudSwitch; local a,b={},{}; local a1,a2,b1={Parent=a},{Parent=a},{Parent=b}
assert(h.select(a1,0)==a1); controls.target_info_switch_limit(true); controls.target_info_switch_interval(0.5)
assert(h.select(a1,1)==a1); assert(h.select(a2,1.1)==a2); assert(h.select(b1,1.2)==a2); assert(h.select(b1,1.5)==b1)
assert(h.select(nil,1.6)==nil); assert(h.select(a1,1.7)==a1); a1.Parent=nil; assert(h.select(b1,1.8)==b1)
controls.target_info_switch_limit(false); assert(h.select(a2,1.9)==a2 and h.part==nil)
''')

run('Tomboy-style target names fall back safely for NPCs', '''
local targeting, controls = {}, {}
local targetingSection={Toggle=function(_,o) controls[o.Flag]=o.Callback end}
''', fragment("-- Tomboy's target HUD can show display name", 'do\n    local healthStyle = {enabled = false'), '''
local n=targeting.hudNames; local p={Name='Account',DisplayName='Display'}; local npc={Name='Bot'}
assert(n.title(p,npc)=='Account'); controls.target_info_dual_name(true); assert(n.title(p,npc)=='Display (@Account)')
assert(n.title(nil,npc)=='Bot'); p.DisplayName=''; assert(n.title(p,npc)=='Account'); controls.target_info_dual_name(false); assert(n.title(p,npc)=='Account')
''')

run('target HUD health animation uses configured easing and resets per target', '''
local targeting={}; local controls={}; local Color3={fromRGB=function(...) return {...} end}
local Enum={EasingStyle={Circular='circular',Linear='linear'},EasingDirection={InOut='inout',In='in'}}; local received
local TweenService={GetValue=function(_,v,style,direction) received={style,direction}; return v end}
local targetingSection={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}
''', fragment('do\n    local healthStyle = {enabled = false, high = Color3.fromRGB(124, 255, 139)', 'targetingSection:Toggle({Name = "Target line"'), '''
local h=targeting.healthStyle; local character={}; assert(h.ratio(character,1,0)==1); controls.target_health_animate(true); assert(h.ratio(character,1,1)==1)
controls.target_health_animation_time(0.2); controls.target_health_easing('Linear'); controls.target_health_direction('In'); assert(h.ratio(character,0,1)==1); assert(math.abs(h.ratio(character,0,1.1)-0.5)<0.001 and received[1]=='linear' and received[2]=='in')
assert(h.ratio({},0.7,2)==0.7); controls.target_health_animate(false); assert(h.ratio(character,0.2,2.1)==0.2)
controls.target_health_animate(true); controls.target_health_number_animate(true); assert(h.number(character,100,3)==100); assert(h.number(character,40,3)==100)
assert(math.abs(h.number(character,40,3.1)-70)<0.001); assert(math.abs(h.number(character,80,3.1)-70)<0.001)
assert(math.abs(h.number(character,80,3.2)-75)<0.001); assert(h.number({},30,3.3)==30)
h.reset(); assert(h.number(character,40,3.4)==40); controls.target_health_number_animate(false); assert(h.number(character,90,3.5)==90)

''')

run('item finder limits matching to nested inventories and attachments', '''
local finder={}
local function item(name, children, cls, value)
 local x={Name=name,children=children or {},Value=value,cls=cls or 'Folder'}
 function x:IsA(c) return self.cls==c end; function x:FindFirstChild(n) return self.children[n] end
 function x:GetChildren() local a={}; for _,v in ipairs(self.children) do table.insert(a,v) end; return a end
 return x
end
local attachment=item('Slot',{},'ObjectValue',{Name='Rifle Sight'}); local metadata=item('rare',{}); local bag=item('Backpack',{Inventory=item('Inventory',{item('Ammo'),item('ammo')}),Attachments=item('Attachments',{attachment}),Metadata=metadata})
local inventory=item('Inventory',{bag,item('Rifle')})
''', fragment('function finder.matches(inventory, queries, selected)', '-- Pin.Reta/Tomboy expose finder glow'), '''
local results=finder.matches(inventory,{'rifle'},{}); assert(#results==2 and results[1]=='Rifle' and results[2]=='Rifle Sight')
results=finder.matches(inventory,{}, {ammo=true}); assert(#results==1 and results[1]:lower()=='ammo')
assert(#finder.matches(inventory,{'rare'}, {})==0 and #finder.matches(nil,{'rifle'}, {})==0)
''')

run('skin discovery supports Tomboy SkinPacks casing', '''
local skin={Name='Blue'}; local weapon={FindFirstChild=function(_,n) return n=='Blue' and skin or nil end}
local packs={FindFirstChild=function(_,n) return n=='Rifle' and weapon or nil end}
local ReplicatedStorage={FindFirstChild=function(_,n) return n=='SkinPacks' and packs or nil end}
''', fragment('local function findSkinDefinition(', 'local function applySelectedSkin('), '''
assert(findSkinDefinition('Rifle','Blue')==skin and findSkinDefinition('Rifle','Missing')==nil)
''')

run('skin population scans Tomboy SkinPacks', '''
local skinState={enabled=true,generation=7}; local created={}; local task={wait=function() end}
local skin={Name='Blue'}; local weapon={Name='Rifle',GetChildren=function() return {skin} end}; local packs={GetChildren=function() return {weapon} end}
local ReplicatedStorage={FindFirstChild=function(_,name) if name=='SkinPacks' then return packs end end}; local purchases={Name='Purchases'}
local function getSkinInventory() return nil,purchases end
local function skinFolder(parent,name) local obj={Name=name,Parent=parent}; table.insert(created,obj); return obj end
''', fragment('local function populateSkins(generation)', 'local function wrapSkinLibrary(generation)'), '''
populateSkins(7); assert(#created==3 and created[1].Name=='Skins' and created[2].Name=='Rifle' and created[3].Name=='Blue'); skinState.enabled=false; populateSkins(7); assert(#created==3)
''')

run('source skin contract and unchanged appearance detection', '''
local skinState={painted={},library={},method='Source (nil)'}
local part={Color='old',Material='plastic',Reflectance=0,TextureID='base'}; function part:IsA(c) return c=='BasePart' or c=='MeshPart' end
local model={Parent=true,GetDescendants=function() return {part} end}; part.Parent=model; local reference={}
''', fragment('local function snapshotSkinModel', 'local function cleanupSkins()') + fragment('local function applySelectedSkin', 'hitFeedback:Dropdown({Name = "Skin update method"'), '''
local calls=0; skinState.original=function(_,ref,target,skin) calls+=1; assert(ref==nil and target==model); if skin=='valid' then part.TextureID='changed' end end
local ok,reason=applySelectedSkin(model,reference,'noop'); assert(not ok and reason:find('no detectable') and part.TextureID=='base' and skinState.painted[model]==nil)
ok=applySelectedSkin(model,reference,'valid'); assert(ok and part.TextureID=='changed' and calls==2); applySelectedSkin(model,reference,nil); assert(part.TextureID=='base')
''')

run('Backtrack body adornment chams player npc modes and cleanup', '''
local state={}; local controls={}; local visual={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}
local Color3={new=function(r,g,b) return {R=r,G=g,B=b} end}; local vec={}; vec.__add=function(a,b) return setmetatable({X=a.X+b.X,Y=a.Y+b.Y,Z=a.Z+b.Z},vec) end; local Vector3={new=function(x,y,z) return setmetatable({X=x,Y=y,Z=z},vec) end}
local Enum={AdornShading={XRay='xray',Default='default',XRayShaded='shaded'}}; local made={}; local Instance={new=function() local o={Destroy=function(self) self.destroyed=true end}; table.insert(made,o); return o end}; local Library={UI={ScreenGUI={}}}
local head={Name='Head',Size=Vector3.new(1,2,1),IsA=function(_,c) return c=='BasePart' end}; local root={Name='HumanoidRootPart',Size=Vector3.new(2,2,1),IsA=head.IsA}; local character={GetChildren=function() return {head,root} end}; local shapes={}
''', fragment("-- Backtrack's separate box-adornment chams", '-- Player material chams'), '''
local c=state.boxChams; c.update(shapes,character,true,false); assert(#made==0)
controls.esp_body_chams_player(true); controls.esp_body_chams_glowPlayer(true); controls.esp_body_glow_shading('Shaded'); controls.esp_body_glow_intensity(2); controls.esp_body_glow_color(Color3.new(0.2,0.3,0.4)); c.update(shapes,character,true,false)
assert(#made==2 and made[1].Adornee==head and made[1].Visible and made[2].Shading=='shaded' and math.abs(made[2].Color3.R-0.4)<0.001)
c.update(shapes,character,true,false); assert(#made==2); controls.esp_body_chams_player(false); c.update(shapes,character,true,false); assert(not made[1].Visible and made[2].Visible)
c.update(shapes,character,true,true); assert(made[1].destroyed and made[2].destroyed and shapes.boxChamParts==nil)
controls.esp_body_chams_npc(true); controls.esp_body_chams_glowNpc(true); controls.esp_body_npc_separate(true); controls.esp_body_npc_color(Color3.new(0.1,0.2,0.3)); controls.esp_body_npc_glow_color(Color3.new(0.8,0.5,0.4)); controls.esp_body_npc_glow_intensity(2); controls.esp_body_npc_opacity(80); controls.esp_body_npc_glow_opacity(25); controls.esp_body_npc_glow_shading('Occluded'); c.update(shapes,character,true,true)
assert(#made==4 and made[3].Visible and made[3].Color3.R==0.1 and math.abs(made[3].Transparency-0.2)<0.001)
assert(made[3].Size.X==1.252 and made[4].Size.Y==1.42 and made[4].ZIndex==-1 and made[4].Shading=='default' and made[4].Color3.R==1.6 and made[4].Transparency==0.75)
c.update(shapes,character,false,true); assert(made[3].destroyed and made[4].destroyed)
''')

run('server utilities copy preview and confirmed rejoin', '''
local state={}; local now=10; local os={clock=function() return now end}
local game={PlaceId=123,JobId='abc"def'}; local Client={}; local copied, notices, buttons, calls = nil, {}, {}, 0
local setclipboard=function(v) copied=v end
local Library={Notify=function(_,o) table.insert(notices,o) end}; local style={Button=function(_,o) buttons[o.Name]=o.Callback end}
local TeleportService={TeleportToPlaceInstance=function(_,place,job,player) assert(place==123 and job==game.JobId and player==Client); calls+=1 end}
''', fragment('-- Source-inspired explicit server utilities', 'style:Button({Name = "Unload"'), '''
buttons['Copy JobId'](); assert(copied==game.JobId)
buttons['Copy PlaceId'](); assert(copied=='123')
buttons['Copy join script'](); assert(copied==state.serverUtilities.joinScript() and copied:find('abc\\\\"def',1,true))
state.serverUtilities.notify('message'); assert(not notices[#notices].Flashing)
state.serverUtilities.notify('message', true); assert(notices[#notices].Flashing)
buttons['Rejoin server (confirm twice)'](); assert(calls==0)
now=16; buttons['Rejoin server (confirm twice)'](); assert(calls==0)
now=17; buttons['Rejoin server (confirm twice)'](); assert(calls==1)
game.JobId=''; buttons['Rejoin server (confirm twice)'](); assert(calls==1 and notices[#notices].Flashing)
setclipboard=nil; buttons['Copy JobId'](); assert(notices[#notices].Flashing)
setclipboard=function() error('clipboard failed') end; buttons['Copy PlaceId'](); assert(notices[#notices].Flashing)
game.JobId='abc'; TeleportService.TeleportToPlaceInstance=function() error('teleport failed') end; now=20; buttons['Rejoin server (confirm twice)'](); now=21; buttons['Rejoin server (confirm twice)'](); assert(notices[#notices].Flashing)
''')

run('predicted impacts and tracer coexistence', '''
local state={}; local tracer={enabled=false}; local tracerCalls=0; local function emitTracer() tracerCalls+=1 end
local controls={}; local targetingSection={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end}
local manager={}; local bulletHook; local function installBulletHook() return manager end; local Library={Flags={}}; local function warn() end
local Color3={fromRGB=function() return 'pink' end}; local Vector3={new=function(x,y,z) return {x,y,z} end}; local Enum={Material={ForceField='ff',Neon='neon'}}
local made={}; local Instance={new=function() local o={Destroy=function(self) self.destroyed=true end}; table.insert(made,o); return o end}; local Workspace={}; local Debris={AddItem=function() end}; local delays={}; local task={delay=function(_,f) table.insert(delays,f) end}
''', fragment("-- Backtrack's predicted impact", 'targetingSection:Toggle({Name = "Bullet tracer'), '''
local impact=state.shotImpact; controls.shot_impact(true); assert(manager.onBullet==impact.dispatch)
manager.onBullet({},nil,nil); assert(#made==0)
controls.shot_impact_material('Neon'); controls.shot_impact_opacity(25); controls.shot_impact_lifetime(2)
local target={Parent=true,Position='position'}; manager.onBullet({},target,nil); assert(#made==1 and made[1].Position=='position' and made[1].Material=='neon' and made[1].Transparency==0.75)
tracer.enabled=true; manager.onBullet({},target,nil); assert(tracerCalls==1 and #made==2)
controls.shot_impact(false); assert(manager.onBullet and made[1].destroyed and made[2].destroyed); manager.onBullet({},target,nil); assert(tracerCalls==2 and #made==2)
tracer.enabled=false; impact.sync(); assert(manager.onBullet==nil)
controls.shot_impact(true); for i=1,101 do manager.onBullet({},target,nil) end; assert(#impact.active==100 and made[3].destroyed); controls.shot_impact(false); assert(#impact.active==0)
''')

run('world ESP hides text and icons when camera is unavailable', '''
local objects={a={Visible=true},b={Visible=true}}; local worldOverlay=objects
local count=0; local state={worldEsp={hideIcons=function() count+=1 end}}; local camera=nil; local drawingSupported=true
local function update()
''', fragment('    if not camera or not drawingSupported then\n        if state.worldEsp then state.worldEsp.hideIcons() end\n        for _, object in pairs(worldOverlay)', '    local now = os.clock()\n    if drawingSupported and now - state.visualTimers.lastWorld'), '''
end
update(); assert(count==1 and not objects.a.Visible and not objects.b.Visible)
''')

# Static check: every hotkey action targets a unique registered toggle.
import re
hotkey_block = fragment('local actions = {', '    function binds.release(key)')
actions = re.findall(r'\{\"[^\"]+\", \"([^\"]+)\"\}', hotkey_block)
toggles = set(re.findall(r':Toggle\(\{Name = \"[^\"]+\", Flag = \"([^\"]+)\"', SOURCE))
# Position and rotation flags are generated from the source axis options.
assert len(actions) == 68 and len(set(actions)) == 68
assert set(actions) - toggles == {'transform_position', 'transform_rotation', 'world_esp_item', 'world_esp_vehicle', 'world_esp_heli', 'world_esp_exit'}
print('PASS hotkey actions reference registered toggles')

run('section routing preserves options callbacks and config flags', '''
local state={}; local created={}; local tab={Section=function(_,opts) local section={name=opts.Name}; function section:Toggle(o) self.last=o; return o end; function section:Label(o) self.last=o; return {ColorPicker=function(_,p) return p end} end; created[opts.Name]=section; return section end}
local base={Toggle=function(self,o) self.last=o; return o end,Label=function(self,o) self.last=o; return {} end}
''', fragment('-- Organize controls without changing', '-- Adaptive background refresh only'), '''
local route=state.organizeSection(tab,base,{{name='Chams',patterns={'chams','cham color'}},{name='Health',side='Left',patterns={'health'}}})
local called=false; local options={Flag='esp_chams',Callback=function() called=true end}; assert(route:Toggle(options)==options and created.Chams.last==options); options.Callback(); assert(called)
local x={Flag='esp_health_bar'}; route:Toggle(x); assert(created.Health.last==x)
local other={Flag='esp_names'}; route:Toggle(other); assert(base.last==other)
local label={Message='Cham color'}; local result=route:Label(label):ColorPicker({Flag='chams_color'}); assert(created.Chams.last==label and result.Flag=='chams_color')
local npcroute=state.organizeSection(tab,base,{{name='NPC ESP',patterns={'npc_', 'npc '}}}); local npcopt={Name='NPC glow chams',Flag='esp_body_chams_glowNpc'}; npcroute:Toggle(npcopt); assert(created['NPC ESP'].last==npcopt)
''')

run('adaptive background refresh respects user rates and recovery', '''
local state={}; local controls={}; local Settings={Section=function() return {Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Button=function(_,o) controls[o.Name]=o.Callback end,Label=function() end} end}
local render; local Library={Connection=function(_,_,f) render=f end}; local RunService={RenderStepped={}}
''', fragment('-- Adaptive background refresh only', '-- Pin.Reta-inspired position spoofing.'), '''
local p=state.performance; assert(not p.enabled and p.interval('esp',0.05)==0.05)
controls.performance_adaptive(true); for i=1,100 do render(1/40) end; assert(p.level==1 and p.interval('esp',0.05)==0.1 and p.interval('world',0.2)==0.3 and p.interval('inventory',0.5)==0.75 and p.interval('finder',2)==2)
for i=1,150 do render(0.1) end; assert(p.level==2 and p.interval('esp',0.05)==0.2 and p.interval('finder',1)==3 and p.interval('esp',0.5)==0.5)
for i=1,1800 do render(1/60) end; assert(p.level==0 and p.interval('esp',0.05)==0.05)
controls.performance_adaptive(false); assert(not p.enabled and p.frameTime==nil and p.level==0 and p.interval('inventory',0.1)==0.1)
''')

run('disabled FOV glow skips redundant drawing updates', '''
local writes=0; local values={Visible=false}; local c=setmetatable({}, {__index=values,__newindex=function(_,k,v) writes+=1; values[k]=v end})
local fovGlow={c}; local targeting={showFov=false,useFov=true,fovGlow=true,glowIntensity=1,fov=50,fovColor='white',glowStyle={sample=function(_,v) return v,1 end}}
local vec={}; vec.__div=function() return 'center' end; local camera={ViewportSize=setmetatable({},vec)}
local function update()
''', fragment('        if targeting.showFov and targeting.useFov and targeting.fovGlow then', '\n    end\n    local focused = UserInputService:GetFocusedTextBox()'), '''
end
update(); assert(writes==0); targeting.showFov=true; update(); assert(values.Visible and values.Radius==50.5 and writes==6)
targeting.fovGlow=false; update(); assert(not values.Visible and writes==7); update(); assert(writes==7)
''')

run('disabled crosshair skips geometry and hides once while preserving angle', '''
local writes=0; local values={Visible=true}; local draw=setmetatable({}, {__index=values,__newindex=function(_,k,v) writes+=1; values[k]=v end})
local crosshair={draw}; local outlineLines={}; local hidden=0
local state={crosshair=false,crosshairSpeed=180,crosshairDrawActive=true,visualTimers={crosshairAngle=0},crosshairGradient={hide=function() hidden+=1 end}}
function state.crosshairAngularSpeed() return state.crosshairSpeed end
local drawingSupported=true
local function update(dt)
''', fragment('    if drawingSupported and not state.crosshair then\n        state.visualTimers.crosshairAngle', '    local center = camera.ViewportSize / 2\n    if drawingSupported then\n        state.crosshairDrawActive = true'), '''
end
update(0.5); assert(hidden==1 and writes==1 and not values.Visible and math.abs(state.visualTimers.crosshairAngle-math.pi/2)<0.001)
update(0.5); assert(hidden==1 and writes==1 and math.abs(state.visualTimers.crosshairAngle-math.pi)<0.001)
''')

run('status displays share per-frame visibility without caching shooting checks', '''
local calls=0; local part={Parent={}}; local camera={}; local visible=false
local function visibleTarget(c,character,p) assert(c==camera and character==part.Parent and p==part); calls+=1; return visible end
local function frame()
''', fragment('    local frameVisibility\n    local function frameVisible()', '    if statusBg then\n        local showStatus'), '''
assert(frameVisible()==visible and frameVisible()==visible); return calls
end
assert(frame()==1); visible=true; assert(frame()==2)
''')

run('aspect ratio scales source matrix without compounding and restores', '''
local state={}; local controls={}; local section={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() end}
local frame={}; frame.__index={GetComponents=function(self) return table.unpack(self.values) end}; local CFrame={new=function(...) return setmetatable({values={...}},frame) end}
local original=CFrame.new(1,2,3,1,2,3,4,5,6,7,8,9); local camera={CFrame=original}; local Workspace={CurrentCamera=camera}; local render; local Library={Connection=function(_,_,f) render=f end}; local RunService={RenderStepped={}}
''', fragment("-- Backtrack's experimental camera aspect matrix", '-- Pin.Reta-inspired position spoofing.'), '''
state.createAspect(section); controls.camera_aspect_horizontal(50); controls.camera_aspect_vertical(25); controls.camera_aspect(true); render()
assert(camera.CFrame.values[4]==0.5 and camera.CFrame.values[5]==0.5 and camera.CFrame.values[8]==1.25 and camera.CFrame.values[10]==3.5 and camera.CFrame.values[11]==2)
render(); assert(camera.CFrame.values[4]==0.5 and camera.CFrame.values[8]==1.25)
local replacement=CFrame.new(3,2,1,2,0,0,0,2,0,0,0,2); camera.CFrame=replacement; render(); controls.camera_aspect(false); assert(camera.CFrame==replacement)
controls.camera_aspect(true); render(); local another={CFrame=original}; Workspace.CurrentCamera=another; render(); assert(camera.CFrame==replacement and another.CFrame~=original); controls.camera_aspect(false); assert(another.CFrame==original)
controls.camera_aspect(true); render(); camera.CFrame=replacement; Workspace.CurrentCamera=nil; render(); assert(camera.CFrame==replacement and another.CFrame==original)
''')

run('audio scans yield coalesce and cancel on restore', '''
local state={customHitsound=false}; local modifiedSounds={}; local controls={}; local descendants={}; local task={}
local workers={}; task.spawn=function(f) local co=coroutine.create(f); table.insert(workers,co); assert(coroutine.resume(co)) end; task.wait=function() coroutine.yield() end
local game={GetDescendants=function() return descendants end}; local Library={Connection=function() end}; local hitFeedback={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Button=function() end}; local function warn() end
for i=1,250 do descendants[i]={Name='FireSound',SoundId='original',Volume=1,PlaybackSpeed=1,Parent=true,IsA=function(_,c) return c=='Sound' end} end
''', fragment('local gunAudio = {enabled', '\n-- Tomboy offers explicit tests'), '''
controls.gunsound_enabled(true); assert(#workers==1 and state.audioScan.running and descendants[100].SoundId==gunAudioIds.oof and descendants[101].SoundId=='original')
controls.gunsound_name('Backtrack AWP'); assert(descendants[1].SoundId=='rbxassetid://2753888131'); controls.gunsound_name('oof'); assert(descendants[1].SoundId==gunAudioIds.oof)
controls.gunsound_volume(50); assert(#workers==1); controls.gunsound_custom_pitch(0.5); assert(descendants[1].PlaybackSpeed==0.5)
assert(coroutine.resume(workers[1])); assert(descendants[200].PlaybackSpeed==0.5 and descendants[201].SoundId=='original')
controls.gunsound_enabled(false); controls.gunsound_volume(100); assert(not state.audioScan.running and descendants[1].SoundId=='original')
assert(coroutine.resume(workers[1])); assert(descendants[201].SoundId=='original')
controls.gunsound_enabled(true); assert(#workers==2); restoreAudio(); assert(not state.audioScan.running and descendants[1].SoundId=='original'); assert(coroutine.resume(workers[2])); assert(descendants[201].SoundId=='original')
gunAudio.enabled=false; descendants[1].Name='Hit'; descendants[1].SoundId='rbxassetid://4585351098'; controls.gunsound_volume(50); assert(#workers==3 and descendants[1].Volume==1)
controls.hitmarker_volume(40); assert(state.audioScan.pending); assert(coroutine.resume(workers[3])); assert(coroutine.resume(workers[3])); assert(descendants[1].Volume==0.4)
restoreAudio(); assert(coroutine.resume(workers[3])); assert(descendants[1].Volume==1)
''')

run('explicit fps cap apply and ownership-aware restore', '''
local state={}; local controls={}; local cap=120; local calls=0; local notices={}
local getfpscap=function() return cap end; local setfpscap=function(v) calls+=1; cap=v end
local Settings={Section=function() return {Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Button=function(_,o) controls[o.Name]=o.Callback end,Label=function() end} end}
local Library={Connection=function() end,Notify=function(_,o) table.insert(notices,o.Message) end}; local RunService={RenderStepped={}}
''', fragment('-- Adaptive background refresh only', "-- Backtrack's experimental camera aspect matrix"), '''
assert(calls==0); controls.performance_fps_cap_value(30); assert(calls==0); controls['Apply FPS cap'](); assert(cap==30 and state.performance.originalCap==120)
controls['Restore previous FPS cap'](); assert(cap==120 and calls==2)
controls['Apply FPS cap'](); cap=144; controls['Restore previous FPS cap'](); assert(cap==144 and not state.performance.capOwned)
getfpscap=nil; controls['Apply FPS cap'](); assert(cap==30 and notices[#notices]:find('manually')); controls['Restore previous FPS cap'](); assert(cap==30 and notices[#notices]:find('Cannot verify'))
setfpscap=nil; controls['Apply FPS cap'](); assert(notices[#notices]:find('not supported'))
''')

run('Tomboy ammo recoil override preserves external changes and nil values', '''
local state={}; local controls={}; local weaponMods={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Label=function() end}
local function item(value) local x={value=value,Parent=true}; function x:GetAttribute() return self.value end; function x:SetAttribute(_,v) self.value=v end; return x end
local a,b=item(5),item(nil); local children={a,b}; local folder={GetChildren=function() return children end}; local ReplicatedStorage={FindFirstChild=function() return folder end}
local clock=0; local os={clock=function() return clock end}; local heartbeat; local Library={Connection=function(_,_,f) heartbeat=f end}; local RunService={Heartbeat={}}
''', fragment('-- Tomboy\'s "Instant Mosin (R7)"', '-- Pin.Reta-inspired position spoofing.'), '''
state.createAmmoRecoil(weaponMods); assert(a.value==5 and b.value==nil)
controls.ammo_recoil_override(true); assert(a.value==1 and b.value==1)
a.value=9; clock=2; heartbeat(); assert(a.value==1)
local c=item(8); children={b,c}; clock=4; heartbeat(); assert(a.value==9 and c.value==1)
c.value=4; controls.ammo_recoil_override(false); assert(b.value==nil and c.value==4 and next(state.ammoRecoil.saved)==nil)
''')

run('packet autoshoot scoped source remote and cancellation', '''
local state={}; local controls={}; local section={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() end}
local vec={}; vec.__index=function(v,k) if k=='Magnitude' then return math.abs(v.x) elseif k=='Unit' then return setmetatable({x=1},vec) end end; vec.__sub=function(a,b) return setmetatable({x=a.x-b.x},vec) end
local function vector(x) return setmetatable({x=x},vec) end; local CFrame={new=function(...) return {...} end}
local calls={}; local thread; local task={spawn=function(f) thread=coroutine.create(f); assert(coroutine.resume(thread)) end}; local function tick() return 100 end; local function warn() end
local fire={Name='FireProjectile',IsA=function(_,s) return s=='RemoteFunction' end,InvokeServer=function(_,dir,seed,time) table.insert(calls,{'invoke',dir,seed,time}); return coroutine.yield() end}
local hit={Name='ProjectileInflict',IsA=function(_,s) return s=='RemoteEvent' end,FireServer=function(_,...) table.insert(calls,{'hit',...}) end}; local remotes={FindFirstChild=function(_,n) return n=='FireProjectile' and fire or n=='ProjectileInflict' and hit end}
local module={}; local function require(x) assert(x==module); return {FireRate=0.25} end
local weapon={FindFirstChild=function(_,n) return n=='SettingsModule' and module end}; local inventory={FindFirstChild=function(_,n) return n=='Rifle' and weapon end}
local item={Name='Rifle'}; local equipped={Value=item,IsA=function(_,n) return n=='ObjectValue' end}; local vars={FindFirstChild=function(_,n) return n=='EquippedTool' and equipped end}; local status={FindFirstChild=function(_,n) return n=='GameplayVariables' and vars end}; local data={FindFirstChild=function(_,n) return n=='Inventory' and inventory or n=='Status' and status end}; local players={FindFirstChild=function(_,n) return n=='Me' and data end}
local ReplicatedStorage={FindFirstChild=function(_,n) return n=='Players' and players or n=='Remotes' and remotes end}
local character={FindFirstChildOfClass=function() return {Health=100} end}; local Client={Name='Me',Character=character}; local muzzle={Position=vector(-5),IsA=function(_,kind) return kind=='BasePart' end}; local viewmodel={FindFirstChild=function(_,name) return name=='AimPart' and muzzle end}; local camera={CFrame={Position=vector(0)},FindFirstChild=function(_,name) return name=='ViewModel' and viewmodel end}; local Workspace={CurrentCamera=camera}
local parent={Parent=true}; local part={Parent=parent,Position=vector(100),IsA=function(_,n) return n=='BasePart' end,CFrame={ToObjectSpace=function(_,x) return x end}}
local Library={UI={Faded=true},Connection=function() end}; local UserInputService={GetFocusedTextBox=function() end}; local RunService={Heartbeat={}}
local targeting={}; local manipulation={}; local selected=true; local function selectTarget() return selected and part end; local visibility=true; local function canSee() return visibility end
''', fragment('-- Tomboy packet autoshoot:', '-- Pin.Reta-inspired position spoofing.'), '''
state.createPacketAuto(section,targeting,manipulation,selectTarget,canSee); local p=state.packetAuto; local visual=0; p.onShot=function(target,origin) assert(target==part and origin==muzzle.Position); visual+=1 end; p.update(1); assert(#calls==0)
controls.packet_autoshoot(true); visibility=false; p.update(1); assert(#calls==0)
visibility=true; p.update(2); assert(#calls==1 and calls[1][1]=='invoke' and math.abs(calls[1][4]-99.9)<0.001 and p.busy)
p.update(3); assert(#calls==1); assert(coroutine.resume(thread,true)); assert(#calls==2 and calls[2][1]=='hit' and calls[2][2]==part and calls[2][4]==calls[1][3] and not p.busy and visual==1)
p.update(4); assert(#calls==3); controls.packet_autoshoot(false); assert(coroutine.resume(thread,true)); assert(#calls==3 and not p.busy and visual==1)
controls.packet_autoshoot(true); targeting.trigger=true; p.update(5); assert(#calls==3); targeting.trigger=false; selected=false; p.update(5.2); assert(#calls==3); selected=true; targeting.autoShoot={enabled=true}; p.update(5.4); assert(#calls==3); targeting.autoShoot.enabled=false; p.update(6); assert(#calls==4); assert(coroutine.resume(thread,false)); assert(#calls==4 and not p.busy)
''')

run('world esp master clears objects and icons', '''
local removed=0; local model={}; local iconOnly={}; local worldOverlay={[model]={Remove=function() removed+=1 end}}; local cleared={}; local state; state={worldEsp={enabled=false,icons={[model]=true,[iconOnly]=true},hideIcons=function() end,clearIcon=function(m) cleared[m]=true; state.worldEsp.icons[m]=nil end}}
local Workspace={CurrentCamera={}}; local drawingSupported=true; local Library={Connection=function(_,_,f) f() end}; local RunService={RenderStepped={}}
''', fragment('Library:Connection(RunService.RenderStepped, function()\n    local camera = Workspace.CurrentCamera\n    if not camera or not drawingSupported then\n        if state.worldEsp then state.worldEsp.hideIcons() end', '    local now = os.clock()\n    if drawingSupported and now - state.visualTimers.lastWorld'), '''
end)
assert(removed==1 and next(worldOverlay)==nil and cleared[model] and cleared[iconOnly] and next(state.worldEsp.icons)==nil)
''')

run('Tomboy force streaming is bounded and round robin', '''
local state={}; local callbacks={}; local section={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() end}
local vm={}; vm.__index=function(v,k) if k=='Magnitude' then return math.abs(v.X) end end; vm.__sub=function(a,b) return setmetatable({X=a.X-b.X},vm) end
local function v(x) return setmetatable({X=x,Y=0,Z=0,tag='Vector3'},vm) end; local function typeof(x) return type(x)=='table' and x.tag or type(x) end
local root={Position=v(0),IsA=function(_,name) return name=='BasePart' end}; local Client={Name='Me',Character={FindFirstChild=function() return root end}}
local a={Name='A'}; local b={Name='B'}; local list={Client,a,b}; local Players={GetPlayers=function() return list end}
local positions={A=v(50),B=v(100)}; local data={FindFirstChild=function(_,n) if positions[n] then return {FindFirstChild=function() return {FindFirstChild=function() return {GetAttribute=function() return positions[n] end} end} end} end end}
local ReplicatedStorage={FindFirstChild=function() return data end}; local pending, requests; requests={}; local task={spawn=function(f) pending=coroutine.create(f); assert(coroutine.resume(pending)) end}; function Client:RequestStreamAroundAsync(pos,timeout) table.insert(requests,{pos,timeout}); coroutine.yield() end
local Library={Connection=function() end}; local RunService={Heartbeat={}}; local function warn() end
''', fragment('-- Tomboy force render:', '-- Tomboy packet autoshoot:'), '''
state.createStreamRequests(section); local stream=state.streamRequests; stream.update(1); assert(#requests==0)
callbacks.esp_force_stream(true); stream.update(1); assert(#requests==1 and requests[1][1]==positions.A and stream.busy); stream.update(2); assert(#requests==1)
assert(coroutine.resume(pending)); stream.update(2); assert(#requests==2 and requests[2][1]==positions.B)
callbacks.esp_force_stream(false); assert(coroutine.resume(pending)); stream.update(4); assert(#requests==2)
callbacks.esp_force_stream(true); callbacks.esp_force_stream_range(25); stream.update(5); assert(#requests==2)
callbacks.esp_force_stream_range(12000); a.Character={FindFirstChild=function() return root end}; positions.B=v(0/0); stream.update(6); assert(#requests==2)
positions.B=v(100); stream.update(7); assert(#requests==3); callbacks.esp_force_stream(false); callbacks.esp_force_stream(true); stream.update(8); assert(#requests==3); assert(coroutine.resume(pending)); list={Client}; stream.update(10); assert(next(stream.cooldown)==nil)
''')

run('replicated-position marker validates source data and cleans up', '''
local state={freecamOn=false}; local callbacks={}; local heartbeat
local section={}
function section:Toggle(o) callbacks[o.Flag]=o.Callback end
function section:Slider(o) callbacks[o.Flag]=o.Callback end
function section:Dropdown(o) callbacks[o.Flag]=o.Callback end
function section:Label() return {ColorPicker=function(_,o) callbacks[o.Flag]=o.Callback end} end
local function vector(x,y,z) return {X=x,Y=y,Z=z,kind='Vector3'} end
local function typeof(value) return type(value)=='table' and value.kind or type(value) end
local Vector3={new=vector}
local replicatedPosition=vector(10,20,30)
local uac={GetAttribute=function(_,name) assert(name=='LastVerifiedPos'); return replicatedPosition end}
local status={FindFirstChild=function(_,name) return name=='UAC' and uac or nil end}
local userData={FindFirstChild=function(_,name) return name=='Status' and status or nil end}
local playersData={FindFirstChild=function(_,name) return name=='Me' and userData or nil end}
local ReplicatedStorage={FindFirstChild=function(_,name) return name=='Players' and playersData or nil end}
local root={Size=vector(2,2,1),IsA=function(_,name) return name=='BasePart' end}
local humanoid={Health=100}
local character={FindFirstChild=function(_,name) return name=='HumanoidRootPart' and root or nil end,FindFirstChildOfClass=function(_,name) return name=='Humanoid' and humanoid or nil end}
local Client={Name='Me',Character=character}; local thirdPerson={enabled=false}; local Workspace={}
local objects={}; local Instance={new=function(class) local object={ClassName=class}; function object:Destroy() self.destroyed=true; self.Parent=nil end; table.insert(objects,object); return object end}
local Color3={fromRGB=function(r,g,b) return {R=r/255,G=g/255,B=b/255} end}
local Enum={AdornShading={XRay='xray',Default='flat',XRayShaded='shaded'}}
local now=1; local os={clock=function() return now end}; local Library={Connection=function(_,_,fn) heartbeat=fn end}; local RunService={Heartbeat={}}
''', fragment("-- Backtrack's visualizer follows the local player's replicated", "state.createServerPositionVisualizer(deltaVisuals)"), '''
state.createServerPositionVisualizer(section); local marker=state.serverPositionVisualizer
assert(not marker.enabled and #objects==0 and callbacks.server_position_visualizer)
callbacks.server_position_visualizer(true); heartbeat(); assert(marker.enabled and marker.part.Position==replicatedPosition and marker.adornment.Visible)
local part, adornment=marker.part,marker.adornment
assert(part.Parent==Workspace and part.Anchored and not part.CanCollide and not part.CanTouch and not part.CanQuery and part.Transparency==1)
assert(adornment.Parent==part and adornment.Adornee==part and adornment.AlwaysOnTop and adornment.Size==root.Size and adornment.Color3==marker.color)
local color=Color3.fromRGB(10,20,30); callbacks.server_position_visualizer_color(color); assert(adornment.Color3==color)
callbacks.server_position_visualizer_alpha(50); assert(marker.transparency==0.5 and adornment.Transparency==0.5)
callbacks.server_position_visualizer_material('Flat'); assert(adornment.Shading=='flat')
callbacks.server_position_third_person_only(true); now=1.11; heartbeat(); assert(not adornment.Visible)
thirdPerson.enabled=true; now=1.22; heartbeat(); assert(adornment.Visible)
state.freecamOn=true; now=1.33; heartbeat(); assert(not adornment.Visible); state.freecamOn=false
replicatedPosition=nil; now=1.44; heartbeat(); assert(not adornment.Visible)
replicatedPosition=vector(0/0,0,0); now=1.55; heartbeat(); assert(not adornment.Visible)
replicatedPosition=vector(40,50,60); now=1.66; heartbeat(); assert(adornment.Visible and part.Position==replicatedPosition)
humanoid.Health=0; now=1.77; heartbeat(); assert(not adornment.Visible)
callbacks.server_position_visualizer(false); assert(not marker.enabled and marker.part==nil and marker.adornment==nil and part.destroyed and adornment.destroyed)
''')

run('Tomboy sky presets restore ownership and follow replacements', '''
local state={}; local controls={}; local world={Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Toggle=function(_,o) controls[o.Flag]=o.Callback end}; local Library={Connection=function() end}; local RunService={Heartbeat={}}; local os={clock=function() return 0 end}
local sky; local Lighting={FindFirstChildOfClass=function() return sky end}; local function newSky()
 local o={SkyboxBk='bk',SkyboxDn='dn',SkyboxFt='ft',SkyboxLf='lf',SkyboxRt='rt',SkyboxUp='up',Parent=Lighting}; function o:Destroy() self.destroyed=true; self.Parent=nil; if sky==self then sky=nil end end; return o
end
local Instance={new=function() sky=newSky(); return sky end}; local Workspace={Terrain={FindFirstChildOfClass=function() return nil end}}
''', fragment('-- Tomboy sky presets.', '-- Backtrack lighting options,'), '''
local first=newSky(); sky=first; controls.world_skybox('Nebula'); assert(first.SkyboxBk=='rbxassetid://159454299'); controls.world_skybox('Blue Aurora'); assert(first.SkyboxBk=='rbxassetid://12064107')
first.SkyboxBk='external'; controls.world_skybox('None'); assert(first.SkyboxBk=='external' and first.SkyboxUp=='up')
controls.world_skybox('Nebula'); first.SkyboxBk='new'; state.skybox.update(); assert(first.SkyboxBk=='rbxassetid://159454299'); controls.world_skybox('None'); assert(first.SkyboxBk=='new')
controls.world_skybox('Nebula'); local second=newSky(); sky=second; state.skybox.update(); assert(first.SkyboxBk=='new' and second.SkyboxUp=='rbxassetid://159454288'); controls.world_skybox('None'); assert(second.SkyboxUp=='up')
sky=nil; controls.world_skybox('Twilight'); local created=sky; controls.world_skybox('None'); assert(created.destroyed)
sky=nil; controls.world_skybox('Twilight'); created=sky; created.SkyboxBk='another script'; controls.world_skybox('None'); assert(not created.destroyed and created.SkyboxBk=='another script' and created.SkyboxUp=='up')
''')

run('Tomboy clouds restore original and follow replacements', '''
local state={}; local controls={}; local world={Dropdown=function(_,o) controls[o.Flag]=o.Callback end,Toggle=function(_,o) controls[o.Flag]=o.Callback end}; local Library={Connection=function() end}; local RunService={Heartbeat={}}; local os={clock=function() return 0 end}; local Lighting={}; local Instance={}
local object; local Workspace={Terrain={FindFirstChildOfClass=function() return object end}}
''', fragment('-- Tomboy sky presets.', '-- Backtrack lighting options,'), '''
local a={Parent=true,Enabled=true}; object=a; controls.world_clouds(true); assert(not a.Enabled)
local b={Parent=true,Enabled=false}; object=b; state.clouds.update(); assert(a.Enabled and not b.Enabled); controls.world_clouds(false); assert(not b.Enabled)
controls.world_clouds(true); b.Enabled=true; controls.world_clouds(false); assert(b.Enabled)
controls.world_clouds(true); b.Enabled=true; state.clouds.update(); assert(not b.Enabled); controls.world_clouds(false); assert(b.Enabled)
object=nil; controls.world_clouds(true); assert(state.clouds.current==nil); controls.world_clouds(false)
''')

run('legacy keybind captures and matches side mouse buttons', '''
local Enum={UserInputType={},KeyCode={},EasingStyle={Exponential='exp'},EasingDirection={Out='out'}}
for _,name in ipairs({'Keyboard','MouseButton1','MouseButton2','MouseButton3','MouseButton4','MouseButton5'}) do Enum.UserInputType[name]={Name=name,EnumType=Enum.UserInputType} end
Enum.KeyCode.J={Name='J',EnumType=Enum.KeyCode}
local Keybind={Hiding=false,RegKeybind=nil,Keybind='[-]'}; local KeybindObject={TextBounds={X=20}}
local callbacks={}; local Options={Blacklisted={},Flag='legacy_key',Callback=function(v) table.insert(callbacks,v) end}
local Library={UI={Keys={},TweenSpeed=0},Flags={}}
function Library:TweenObject() end
local UserInputService={GetStringForKeyCode=function(_,key) return key.Name end}
local UDim2={new=function(...) return {...} end}; local TweenInfo={new=function() return {} end}; local Color3={fromRGB=function(...) return {...} end}
local function typeof(value) return type(value)=='table' and value.EnumType and 'EnumItem' or type(value) end
''', fragment('        local UserInputTypeBinds = {"MouseButton1", "MouseButton2", "MouseButton3"}', '            function Keybind:Toggle(Bool)') + fragment('            function Keybind:Get()', '            function Keybind:Active()') + '\n        end', '''
Keybind:Set(Enum.UserInputType.MouseButton4)
assert(Keybind.Keybind=='MB4' and Keybind:Get()=='MouseButton4' and legacyKeybindMatches(Keybind.RegKeybind,{UserInputType={Name='MouseButton4'},KeyCode={Name='Unknown'}}))
Keybind:Set('XButton2')
assert(Keybind.Keybind=='MB5' and Keybind:Get()=='MouseButton5' and legacyKeybindMatches(Keybind.RegKeybind,{UserInputType=Enum.UserInputType.Keyboard,KeyCode={Name='XButton2'}}))
Enum.UserInputType.MouseButton4=nil; Keybind:Set('MB4')
assert(Keybind.Keybind=='MB4' and Keybind:Get()=='MouseButton4' and legacyKeybindMatches(Keybind.RegKeybind,{UserInputType={Name='MouseButton4'}}))
Keybind:Set('MouseButton1'); assert(Keybind.Keybind=='M1' and legacyKeybindMatches(Keybind.RegKeybind,{UserInputType=Enum.UserInputType.MouseButton1}))
Keybind:Set(Enum.KeyCode.J); assert(Keybind.Keybind=='J' and Keybind:Get()=='J' and legacyKeybindMatches(Keybind.RegKeybind,{UserInputType=Enum.UserInputType.Keyboard,KeyCode=Enum.KeyCode.J}))
''')

run('restored inline bindings capture modes and config flags', '''
local state={organizeSection=function(_,s) return s end}; local controls={}; local section={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Label=function() end}
local panel,header,text={},{},{}; local function createHudPanel() return panel,header,text end
local Color3={fromRGB=function(...) return {...} end}; local UDim2={fromOffset=function(x,y) return {x=x,y=y} end,new=function(...) return {...} end}
local Enum={UserInputType={Keyboard='keyboard'},KeyCode={},Font={Code='code'}}; Enum.KeyCode.A={Name='A'}; Enum.KeyCode.Escape={Name='Escape'}; Enum.KeyCode.Insert={Name='Insert'}
local signals={}; local function signal() return {} end
local Library={UI={Faded=false,CloseBind=Enum.KeyCode.Insert,ScreenGUI={}},Flags={}}
function Library:CreateObject(_,props) local o=props; o.MouseButton1Click=signal(); o.MouseButton2Click=signal(); o.AbsolutePosition={X=12,Y=20}; o.AbsoluteSize={Y=12}; return o end
function Library:Connection(sig,fn) signals[sig]=signals[sig] or {}; table.insert(signals[sig],fn) end
local function fire(sig,...) for _,fn in ipairs(signals[sig] or {}) do fn(...) end end
local Settings={Section=function() return section end}; local UserInputService={InputBegan=signal(),InputEnded=signal(),WindowFocusReleased=signal(),GetFocusedTextBox=function() end}; local RunService={Heartbeat=signal()}; local Workspace={CurrentCamera={ViewportSize={X=800,Y=600}}}
local function flag() local f={value=false}; function f:Get() return self.value end; function f:Set(v) self.value=v end; function f:AttachFeatureBinding(e,b) self.entry=e; self.binds=b; function e.refresh() e.refreshed=true end end; return f end
Library.Flags.aim_enabled=flag(); Library.Flags.silent_aim=flag()
''', fragment('-- Backtrack provides configurable binds for individual features.', '-- Install the core organization before optional config'), '''
local h=state.featureHotkeys; assert(#h.entries==2); local entry=h.byFlag.aim_enabled; assert(entry and entry.key=='None')
local key=Library.Flags.feature_key_aim_enabled; local mode=Library.Flags.feature_key_mode_aim_enabled
key:Set('MouseButton4'); assert(key:Get()=='MB4'); key:Set('badkey'); assert(key:Get()=='MB4')
mode:Set('Hold'); assert(mode:Get()=='Hold'); mode:Set('invalid'); assert(mode:Get()=='Hold')
Library.UI.Faded=true; h.begin({UserInputType={Name='MouseButton4'}},false); assert(Library.Flags.aim_enabled:Get()); fire(UserInputService.InputEnded,{UserInputType={Name='MouseButton4'}}); assert(not Library.Flags.aim_enabled:Get())
Library.UI.Faded=false; h.capturing=entry; fire(UserInputService.InputBegan,{UserInputType='keyboard',KeyCode=Enum.KeyCode.A}); assert(key:Get()=='A' and not h.capturing and not Library.Flags.aim_enabled:Get()); fire(UserInputService.InputEnded,{UserInputType='keyboard',KeyCode=Enum.KeyCode.A})
h.capturing=entry; fire(UserInputService.InputBegan,{UserInputType='keyboard',KeyCode=Enum.KeyCode.Escape}); assert(key:Get()=='None')
key:Set('A'); mode:Set('Toggle'); Library.UI.Faded=true
h.begin({UserInputType='keyboard',KeyCode=Enum.KeyCode.A},true); assert(Library.Flags.aim_enabled:Get())
h.begin({UserInputType='keyboard',KeyCode=Enum.KeyCode.A},true); assert(Library.Flags.aim_enabled:Get())
fire(UserInputService.InputEnded,{UserInputType='keyboard',KeyCode=Enum.KeyCode.A}); h.begin({UserInputType='keyboard',KeyCode=Enum.KeyCode.A},true); assert(not Library.Flags.aim_enabled:Get())
fire(UserInputService.WindowFocusReleased); mode:Set('Always on'); assert(Library.Flags.aim_enabled:Get())
''')

run('restored toggle inline key reserves row and opens mode menu', '''
local event=function() return {} end; local calls={}; local buttonRow={Size=nil}; local textRow={}; local parent={}; local Toggle={ColorPickers={{},{}}}; local PreviewToggle=parent; local Button_9=buttonRow; local ToggleName=textRow
local Enum={Font={Code='code'},TextXAlignment={Right='right'},TextTruncate={AtEnd='end'}, EasingStyle={Quad='quad'},EasingDirection={Out='out'}}
local TweenInfo={new=function(...) return {...} end}
local UDim2={new=function(...) return {...} end,fromOffset=function(...) return {...} end}; local Vector2={new=function(...) return {...} end}; local Color3={fromRGB=function(...) return {...} end}
local Library={UI={Faded=false},Popups={}}; function Library:TweenObject(obj,_,p) obj.Rotation=p.Rotation end; function Library:CreateObject(_,props) props.MouseButton1Click=event(); props.MouseButton2Click=event(); if props.Name=="FeatureKey" then self.button=props else self.gear=props end; return props end; function Library:Connection(sig,fn) calls[sig]=fn end
''', fragment('            function Toggle:AttachFeatureOptions(offset, stateBinds, isMaster)', '            function Toggle:ColorPicker(Options)'), '''
local entry={key='None'}; local binds; binds={closePopup=function() end,openPopup=function(e,button) assert(e==entry and button==Library.button); binds.opened=true end}
Toggle:AttachFeatureBinding(entry,binds); assert(buttonRow.Size[2]==-105 and textRow.Size[2]==-105 and Library.button.Position[2]==-44)
calls[Library.button.MouseButton1Click](); assert(binds.capturing==entry and Library.button.Text=='[...]'); binds.capturing=nil; entry.refresh(); assert(Library.button.Text=='[-]')
calls[Library.button.MouseButton2Click](); assert(binds.opened)
local child={OVXRow={},SetVisible=function(self,v) self.visible=v end}; Toggle.OVXGroup={open=false,children={child}}
calls[Library.gear.MouseButton1Click](); assert(Toggle.OVXGroup.open and child.visible and Library.gear.Rotation==90)
Toggle:OVXSetGroupOpen(false); assert(not Toggle.OVXGroup.open and not child.visible and Library.gear.Rotation==0)
''')

run('Tomboy CreateBullet module autoshoot guards and cancellation', '''
local controls={}; local section={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback end,Label=function() end}; local state={}
local function node(children) local n={children=children or {},Parent=true}; function n:FindFirstChild(k) return self.children[k] end; function n:FindFirstChildOfClass(k) return self.children[k] end; function n:IsA(k) return self.class==k end; return n end
local inventory=node(); local ammo=node(); function ammo:GetAttribute(k) return k=='AmmoType' and 'Ammo556' end
local loaded=node({Folder=ammo}); ammo.Parent=loaded; local props=node({LoadedAmmo=loaded}); local magazine=node({ItemProperties=props}); local slot=node({StringValue=magazine}); local attachments=node({Magazine=slot})
local settings=node(); local weapon=node({SettingsModule=settings,Attachments=attachments}); weapon.Parent=inventory; inventory.children.Rifle=weapon
local item={Name='Rifle'}; local equipped=node(); equipped.class='ObjectValue'; equipped.Value=item; local vars=node({EquippedTool=equipped}); local status=node({GameplayVariables=vars}); local data=node({Status=status,Inventory=inventory}); local players=node({Me=data})
local aim=node(); local viewmodel=node({AimPart=aim}); aim.Parent=viewmodel; local camera=node({ViewModel=viewmodel}); local characterWeapon=node(); local humanoid={Health=100}; local character=node({Rifle=characterWeapon,Humanoid=humanoid}); characterWeapon.Parent=character
local bulletModule=node(); local modules=node({FPS=node({Bullet=bulletModule})}); local ReplicatedStorage=node({Players=players,Modules=modules}); local Client={Name='Me',Character=character}; local Workspace={CurrentCamera=camera}
local parent={Parent=true}; local target=node(); target.Parent=parent; target.class='BasePart'; local targeting={}; local visible=true; local function selectTarget() return target end; local function canSee() return visible end
local times=0; local bullet={}; function bullet.CreateBullet(...) times+=1; local args={...}; assert(args[1]==bullet and args[2]==weapon and args[3]==characterWeapon and args[4]==viewmodel and args[5]=='Idle' and args[6]=='Ammo556' and args[7]==0 and args[8]==1 and args[9]==aim) end
local yieldRequire=false; local function require(module) if yieldRequire then yieldRequire=false; coroutine.yield() end; if module==settings then return {FireRate=.25} elseif module==bulletModule then return bullet end; error('bad module') end
local thread; local task={spawn=function(f) thread=coroutine.create(f); local ok,err=coroutine.resume(thread); assert(ok,err) end}; local os={clock=function() return 0 end}; local function warn() end
local Library={UI={Faded=true},Connection=function() end}; local UserInputService={GetFocusedTextBox=function() end}; local RunService={Heartbeat={}}
''', fragment('-- Tomboy\'s CreateBullet autoshoot path', '-- Tomboy packet autoshoot:'), '''
state.createModuleAuto(section,targeting,selectTarget,canSee); local a=state.moduleAuto; a.update(0); assert(times==0)
controls.module_autoshoot(true); visible=false; a.update(1); assert(times==0); visible=true; a.update(2); assert(times==1 and not a.busy)
targeting.trigger=true; a.update(3); assert(times==1); targeting.trigger=false; state.packetAuto={enabled=true}; a.update(4); assert(times==1); state.packetAuto.enabled=false
yieldRequire=true; a.update(5); assert(a.busy); controls.module_autoshoot(false); assert(coroutine.resume(thread)); assert(times==1 and not a.busy)
controls.module_autoshoot(true); ammo.Parent=nil; a.update(6); assert(times==1); ammo.Parent=loaded; a.update(7); assert(times==2)
''')

run('manipulated origin freshness and target checks', "", fragment('local manipulation = {enabled = false', 'local desync = {root = nil'), '''
local a={Parent=true}; local b={Parent=true}; manipulation.enabled=true; manipulation.origin={}; manipulation.lastTarget=a; manipulation.lastScan=10
assert(manipulation.usable(a,10.1)); assert(not manipulation.usable(b,10.1)); assert(not manipulation.usable(a,10.21)); assert(not manipulation.usable(a,9.9))
a.Parent=nil; assert(not manipulation.usable(a,10.1)); a.Parent=true; manipulation.enabled=false; assert(not manipulation.usable(a,10.1))
''')

run('Backtrack FOV gradient options lifecycle and cached sequences', '''
local Color3={new=function() return 'white' end,fromRGB=function(r,g,b) return {r,g,b} end}
local Vector2={new=function(x,y) return {X=x,Y=y} end}; local UDim={new=function(a,b) return {a,b} end}; local UDim2={fromScale=function(a,b) return {a,b} end,fromOffset=function(a,b) return {a,b} end}
local made={}; local Instance={new=function(kind) local v={kind=kind}; function v:Destroy() self.destroyed=true end; table.insert(made,v); return v end}
local cs=0; local ColorSequence={new=function(a,b) cs+=1; return {a,b} end}; local NumberSequence={new=function(v) return v end}; local NumberSequenceKeypoint={new=function(t,v) return {t,v} end}
local os={clock=function() return 2 end}; local Library={UI={ScreenGUI={}}}; local targeting={fovThickness=2}; local drawingSupported=true; local function drawing(_,v) function v:Remove() self.removed=true end; return v end
local callbacks={}; local targetingSection={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) callbacks[o.Flag]=o.Callback end} end}
''', fragment('-- Backtrack-style optional FOV fill and outline', 'targetingSection:Toggle({Name = "FOV glow"'), '''
local s=targeting.fovStyle; s.update({X=10,Y=20},50,true); assert(#made==0)
callbacks.aim_fov_gradient(true); callbacks.aim_fov_fill(true); s.update({X=10,Y=20},50,true)
assert(#made==6 and s.holder.Visible and s.holder.Position[1]==10 and s.holder.Size[1]==100 and s.gradientStroke.Thickness==2 and cs==2)
s.update({X=10,Y=20},50,true); assert(cs==2); callbacks.aim_fov_gradient_lineOpacityLeft(40); s.update({X=10,Y=20},50,true); assert(cs==4 and math.abs(s.lineGradient.Transparency[1][2]-0.6)<0.001)
callbacks.aim_fov_gradient_spin(true); callbacks.aim_fov_gradient_speed(-1); s.update({X=10,Y=20},50,true); assert(s.lineGradient.Rotation==160)
s.hide(); assert(not s.holder.Visible); s.update({X=10,Y=20},50,true); local holder=s.holder; s.clear(); assert(holder.destroyed and not s.holder)
''')

run('Backtrack crosshair UIGradient renderer lifecycle', '''
local vec={}; vec.__index=function(v,k) if k=='Magnitude' then return math.sqrt(v.X*v.X+v.Y*v.Y) end end
vec.__sub=function(a,b) return setmetatable({X=a.X-b.X,Y=a.Y-b.Y},vec) end
local function v(x,y) return setmetatable({X=x,Y=y},vec) end
local Color3={new=function() return 'white' end,fromRGB=function() return 'green' end}; local Vector2={new=function(x,y) return {x,y} end}; local UDim2={fromOffset=function(x,y) return {x,y} end}
local made={}; local Instance={new=function(kind) local o={kind=kind}; function o:Destroy() self.destroyed=true end; table.insert(made,o); return o end}
local count=0; local ColorSequence={new=function(a,b) count+=1; return {a,b} end}; local NumberSequence={new=function(a) return a end}; local NumberSequenceKeypoint={new=function(a,b) return {a,b} end}
local drawing=function() error('UI renderer should not allocate Drawing segments') end; local Library={UI={ScreenGUI={}}}; local state={crosshairOutline=true}; local callbacks={}
local display={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Dropdown=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) callbacks[o.Flag]=o.Callback end} end}
''', fragment('-- Backtrack\'s spoke gradients, approximated', 'display:Toggle({Name = "Outline", Flag = "crosshair_outline"'), '''
local g=state.crosshairGradient; callbacks.crosshair_gradient(true); callbacks.crosshair_gradient_renderer('UIGradient')
g.update(1,v(0,0),v(0,10),2,true); assert(#made==3 and g.gui[1].frame.Visible and g.gui[1].frame.Size[1]==10 and g.gui[1].frame.Rotation==90 and g.gui[1].outline.Enabled and g.gui[1].outline.Transparency==0 and count==1)
g.update(1,v(3,4),v(3,14),4,true); assert(#made==3 and count==1 and g.gui[1].frame.Position[1]==3 and g.gui[1].frame.Size[2]==4)
callbacks.crosshair_gradient_outer_opacity(25); g.update(1,v(0,0),v(10,0),2,true); assert(count==2 and g.gui[1].color.Transparency[2][2]==0.75)
callbacks.crosshair_gradient(false); assert(not g.gui[1].frame.Visible); local frame=g.gui[1].frame; g.clear(); assert(frame.destroyed and next(g.gui)==nil)
''')

run('Backtrack snapline UIGradient and independent opacity lifecycle', '''
local vec={}; vec.__index=function(v,k) if k=='Magnitude' then return math.sqrt(v.X*v.X+v.Y*v.Y) end end
vec.__sub=function(a,b) return setmetatable({X=a.X-b.X,Y=a.Y-b.Y},vec) end
local function v(x,y) return setmetatable({X=x,Y=y},vec) end
local Color3={new=function() return 'white' end,fromRGB=function() return 'red' end}; local Vector2={new=function(x,y) return {x,y} end}; local UDim2={fromOffset=function(x,y) return {x,y} end}
local made={}; local Instance={new=function(kind) local o={kind=kind}; function o:Destroy() self.destroyed=true end; table.insert(made,o); return o end}
local count=0; local ColorSequence={new=function(a,b) count+=1; return {a,b} end}; local NumberSequence={new=function(a) return a end}; local NumberSequenceKeypoint={new=function(a,b) return {a,b} end}
local drawing=function() error('no Drawing segments expected') end; local Library={UI={ScreenGUI={}}}; local targeting={}; local callbacks={}
local targetingSection={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Dropdown=function(_,o) callbacks[o.Flag]=o.Callback end,Slider=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) callbacks[o.Flag]=o.Callback end} end}
''', fragment('-- Backtrack-inspired snapline styling', 'targetingSection:Slider({Name = "Target panel transparency"'), '''
local s=targeting.lineStyle; callbacks.target_line_gradient(true); callbacks.target_line_renderer('UIGradient'); callbacks.target_line_outline(true)
callbacks.target_line_opacity(50); callbacks.target_line_fromOpacity(100); callbacks.target_line_toOpacity(20); callbacks.target_line_outlineOpacity(40)
local line={}; s.update(line,v(0,0),v(0,10)); assert(not line.Visible and #made==3 and s.gui.frame.Size[1]==10 and s.gui.frame.Rotation==90 and s.gui.outline.Enabled and s.gui.outline.Transparency==0.8)
assert(s.gui.fill.Transparency[1][2]==0.5 and s.gui.fill.Transparency[2][2]==0.9 and count==1)
s.update(line,v(1,2),v(11,2)); assert(count==1 and s.gui.frame.Position[1]==1 and s.gui.frame.Rotation==0)
callbacks.target_line_toOpacity(50); s.update(line,v(1,2),v(11,2)); assert(count==2 and s.gui.fill.Transparency[2][2]==0.75)
s.hide(); assert(not s.gui.frame.Visible); local frame=s.gui.frame; s.clear(); assert(frame.destroyed and not s.gui)
''')

run('Backtrack weapon audio presets preserve local replacement lifecycle', '''
local state={customHitsound=false}; local modifiedSounds={}; local function sound(name) return {Name=name,SoundId='original',Volume=.4,PlaybackSpeed=1.2,Parent=true,IsA=function(_,kind) return kind=='Sound' end} end
''', fragment('local gunAudio = {enabled', 'local function refreshAudio(scan)'), '''
local expected={['AWP']='2753888131',Bonk='140110603417819',Bow='135482046225041',Deagle='18302188791',G3SG1='18512294165',['M4A1 Suppressed']='8922741062',['MK23-S']='6117082165',MSR='2546411325',['R8 Revolver']='18302097184',['SCAR 20']='91510933153450',['SPAS-12']='6163224960',Scout='2476571739'}
local shot=sound('FireSound'); gunAudio.enabled=true; gunAudio.replacementVolume=.7; gunAudio.replacementPitch=.8
for name,id in pairs(expected) do
 local key='Backtrack '..name; assert(table.find(gunAudioNames,key) and gunAudioIds[key]=='rbxassetid://'..id)
 gunAudio.name=key; applyAudio(shot); assert(shot.SoundId=='rbxassetid://'..id and shot.Volume==.7 and shot.PlaybackSpeed==.8)
end
local other=sound('Ambience'); applyAudio(other); assert(other.SoundId=='original')
gunAudio.enabled=false; applyAudio(shot); assert(shot.SoundId=='original' and shot.Volume==.4 and shot.PlaybackSpeed==1.2)
''')

run('Backtrack crosshair linear resize phase is bounded and reversible', "local state={crosshairAnimationSpeed=1}\n", fragment('function state.crosshairResizePhase(dt)', "-- Backtrack's spoke gradients"), '''
assert(state.crosshairResizePhase(.25)==.25); assert(state.crosshairResizePhase(.75)==1); assert(state.crosshairResizePhase(.25)==.75); assert(state.crosshairResizePhase(.75)==0)
state.crosshairAnimationSpeed=2; assert(state.crosshairResizePhase(.25)==.5); assert(state.crosshairResizePhase(-1)==.5); assert(state.crosshairResizePhase(1)==.5)
''')

run('Pin.Reta target K/D and playtime use bounded replicated paths', '''
local UDim2={fromOffset=function(x,y) return {x,y} end}; local Color3={fromRGB=function() return 'gray' end}; local targeting={}; local targetInfo={}; local label={}
local function targetLabel() return label end; local callbacks={}; local targetingSection={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() end}
local function node(children,attributes) local obj={children=children or {},attributes=attributes or {}}; function obj:FindFirstChild(name) return self.children[name] end; function obj:GetAttribute(name) return self.attributes[name] end; return obj end
''', fragment('-- Pin.Reta\'s target panel includes replicated K/D', '\ndo\n    local healthStyle'), '''
local stats=targeting.hudStats; local total=node(nil,{TimePlayed=7200,Kills=5,Deaths=2}); local wipe=node(nil,{K_PVP=15,D_PVP=3}); local data=node({Status=node({Journey=node({Statistics=total,WipeStatistics=wipe})})})
callbacks.target_info_kd(true); callbacks.target_info_hours(true); assert(targetInfo.Size[2]==132 and label.Visible)
stats.update(data,10); assert(label.Text=='K/D: 5.00 (15/3)  |  Time: 2h')
wipe.attributes.K_PVP=21; stats.update(data,10.5); assert(stats.kd=='5.00 (15/3)'); stats.update(data,11); assert(stats.kd=='7.00 (21/3)')
stats.update(nil,11.1); assert(label.Text=='K/D: --  |  Time: --'); wipe.attributes.K_PVP=0/0; stats.update(data,12); assert(stats.kd==nil); wipe.attributes.K_PVP=1e100; stats.update(data,13); assert(stats.kd==nil)
callbacks.target_info_kd(false); callbacks.target_info_hours(false); assert(targetInfo.Size[2]==110 and not label.Visible)
''')

run('master option grouping keeps ownership section boundaries and values', '''
local function control(flag, parent)
 local c={OVXFlag=flag,OVXRow={Parent=parent},value=true,changes=0,OVXGear={}}
 function c:SetVisible(v) self.Hiding=not v; self.changes+=1 end
 return c
end
local a,b={},{}; local npc=control('npc_esp',a); local style=control('npc_style_names',a); local color=control('npc_style_color',a)
local otherSection=control('npc_style_distance',b); local unrelated=control('other',a)
local esp=control('esp',a); local espOption=control('esp_boxes',a); local nestedMaster=control('aim_wallbang',a)
local item=control('world_esp_item',b); local itemFont=control('world_font_item',b); local vehicleFont=control('world_font_vehicle',b)
local Library={Flags={npc_esp=npc,esp=esp,aim_wallbang=nestedMaster,world_esp_item=item},OVXControls={npc,style,color,otherSection,unrelated,esp,espOption,nestedMaster,item,itemFont,vehicleFont}}
local state={featureHotkeys={byFlag={npc_esp={},esp={},aim_wallbang={},world_esp_item={}}}}
''', fragment('-- Group only controls with an explicit feature prefix and the same section.', '-- Switch tiers without restarting'), '''
assert(#npc.OVXGroup.children==2 and style.Hiding and color.Hiding and style.value and color.value)
assert(not otherSection.Hiding and not unrelated.Hiding and not nestedMaster.Hiding)
assert(#esp.OVXGroup.children==1 and espOption.Hiding)
assert(#item.OVXGroup.children==1 and itemFont.Hiding and not vehicleFont.Hiding)
assert(nestedMaster.OVXGear.TextTransparency==0.65)
''')

run('section fit follows content instead of viewport and respects manual resize', '''
local Section={ManualSize=false,UpdateSection=function() end}
local SectionOutline={Parent={AbsoluteSize={Y=600}},Size={Y={Offset=480}}}
local UIListLayout_3={AbsoluteContentSize={Y=20}}
local UDim2={new=function(_,x,_,y) return {X={Offset=x},Y={Offset=y}} end}
local TweenInfo={new=function() return {} end}; local Enum={EasingStyle={Quad=1},EasingDirection={Out=1}}
local Library={TweenObject=function(_,obj,_,props) obj.Size=props.Size end}
''', fragment('                    local function fitSection()', '                    Library:Connection(UIListLayout_3:GetPropertyChangedSignal("AbsoluteContentSize"), fitSection)'), '''
fitSection(); assert(SectionOutline.Size.Y.Offset==55)
UIListLayout_3.AbsoluteContentSize.Y=230; fitSection(); assert(SectionOutline.Size.Y.Offset==263)
UIListLayout_3.AbsoluteContentSize.Y=800; fitSection(); assert(SectionOutline.Size.Y.Offset==480)
UIListLayout_3.AbsoluteContentSize.Y=20; fitSection(); assert(SectionOutline.Size.Y.Offset==55)
Section.ManualSize=true; UIListLayout_3.AbsoluteContentSize.Y=200; fitSection(); assert(SectionOutline.Size.Y.Offset==55)
''')

run('Backtrack inspired glow color and opacity sampling', '''
local Color3={fromRGB=function(r,g,b) local c={r=r,g=g,b=b}; function c:Lerp(other,t) return {r=self.r+(other.r-self.r)*t,g=self.g+(other.g-self.g)*t,b=self.b+(other.b-self.b)*t} end; return c end}
local targeting={}; local controls={}; local targetingSection={}
function targetingSection:Toggle(o) controls[o.Flag]=o.Callback end
function targetingSection:Slider(o) controls[o.Flag]=o.Callback end
function targetingSection:Label() return {ColorPicker=function(_,o) controls[o.Flag]=o.Callback end} end
''', fragment('-- Backtrack exposes two glow colors and opacities.', 'targetingSection:Toggle({Name = "FOV glow",'), '''
local g=targeting.glowStyle; local color,alpha=g.sample(1,'fallback'); assert(color=='fallback' and alpha==1)
controls.aim_fov_glow_gradient(true); controls.aim_fov_glow_inner_opacity(100); controls.aim_fov_glow_outer_opacity(20)
color,alpha=g.sample(1,'fallback'); assert(color.r==255 and alpha==1)
color,alpha=g.sample(10,'fallback'); assert(color.r==203 and math.abs(alpha-0.2)<0.001)
controls.aim_fov_glow_gradient(false); color,alpha=g.sample(5,'fallback'); assert(color=='fallback' and alpha==1)
''')

run('section pages preserve masters gear visibility and feature values', '''
local function control(flag,holder,hidden)
 return {OVXFlag=flag,OVXRow={Parent=holder,Visible=true},Hiding=hidden or false,value=true}
end
local targetHolder, espHolder={},{}
local aim=control('aim_enabled',targetHolder); local packet=control('packet_autoshoot',targetHolder)
local teleport=control('tpkill',targetHolder); local status=control('target_status',targetHolder)
local silent=control('silent_aim',targetHolder); local trigger=control('triggerbot',targetHolder); local packetSpeed=control('packet_speed_multiplier',targetHolder)
local statusChild=control('target_status_width',targetHolder,true)
local esp=control('esp',espHolder); local name=control('esp_names',espHolder,true); local box=control('esp_boxes',espHolder,true)
local targetInfo={name='Targeting (hold right mouse)'}; local espInfo={name='Player ESP'}
local Library={UI={Faded=false},Popups={},OVXControls={aim,packet,teleport,status,statusChild,silent,trigger,packetSpeed,esp,name,box},OVXSections={[targetHolder]=targetInfo,[espHolder]=espInfo}}
local signals={}; function Library:CreateObject(_,p) p.MouseButton1Click={}; return p end
function Library:Connection(signal,cb) signals[signal]=cb end
local UDim2={new=function(...) return {...} end}; local Vector2={new=function(...) return {...} end}; local Color3={fromRGB=function(...) return {...} end}; local Enum={Font={Code='code'},TextTruncate={AtEnd='end'}}
''', fragment('-- Two-page sections reuse the original rows and flags.', '-- Switch tiers without restarting'), '''
assert(aim.OVXRow.Visible and not packet.OVXRow.Visible and not teleport.OVXRow.Visible and not status.OVXRow.Visible)
targetInfo.selectPage(2); assert(silent.OVXRow.Visible and not trigger.OVXRow.Visible)
targetInfo.selectPage(3); assert(trigger.OVXRow.Visible and not silent.OVXRow.Visible)
targetInfo.selectPage(4); assert(not aim.OVXRow.Visible and not packet.OVXRow.Visible and teleport.OVXRow.Visible and not status.OVXRow.Visible)
targetInfo.selectPage(5); assert(packet.OVXRow.Visible and packetSpeed.OVXRow.Visible and not teleport.OVXRow.Visible)
targetInfo.selectPage(6); assert(not aim.OVXRow.Visible and not packet.OVXRow.Visible and not teleport.OVXRow.Visible and status.OVXRow.Visible and not statusChild.OVXRow.Visible)
statusChild.Hiding=false; targetInfo.selectPage(6); assert(statusChild.OVXRow.Visible and statusChild.value)
targetInfo.selectPage(1); assert(not statusChild.OVXRow.Visible and Library:OVXPageAllows(aim))
assert(esp.OVXRow.Visible and not name.OVXRow.Visible and not box.OVXRow.Visible)
name.Hiding=false; box.Hiding=false; espInfo.selectPage(2); assert(esp.OVXRow.Visible and not name.OVXRow.Visible and box.OVXRow.Visible and box.value)
espInfo.selectPage(1); assert(name.OVXRow.Visible and not box.OVXRow.Visible and not Library:OVXPageAllows(box))
''')

run('version tiers gate controls and preserve unrelated defaults', '''
local function c(flag, default)
 local o={OVXFlag=flag, OVXRow={Visible=true}, ConfigType='toggle', OVXDefault=default or false, value=true}
 function o:Get() return self.value end
 function o:Set(v) if v and self.OVXVersionRestricted then return end; self.value=v end
 return o
end
local esp, silent, manipulation, packet, unflagged = c('esp'), c('silent_aim'), c('aim_manipulation'), c('packet_autoshoot'), c(nil)
local aimNpc, aimPartControl, aimPartsControl, aimVehicles, aimMultiParts, aimRandomPart = c('aim_npcs'), c('aim_part'), c('aim_parts'), c('aim_vehicles'), c('aim_multi_parts'), c('aim_random_part')
local targetStatus, targetStatusWidth, targetStatusHeight, targetStatusOffset = c('target_status'), c('target_status_width'), c('target_status_height'), c('target_status_offset')
local npcHealth=c('npc_health_options_enabled'); local npcHealthBar=c('npc_health_bar_options_enabled'); local npcHealthBarAnimate=c('npc_health_bar_animate'); local npcHealthBarAnimationTime=c('npc_health_bar_animation_time'); local npcHealthBarCurve=c('npc_health_bar_curve'); local npcHealthBarCurveStyle=c('npc_health_bar_curve_style'); local npcHealthBarCurveDirection=c('npc_health_bar_curve_direction'); local npcHealthBarStyle=c('npc_health_bar_style_enabled'); local npcHealthBarBackground=c('npc_health_bar_background_enabled'); local npcHealthBarOutline=c('npc_health_bar_outline_enabled'); local npcHealthBarGlow=c('npc_health_bar_glow_enabled'); local npcGradientColors=c('npc_gradient_colors_enabled'); local npcGradientOpacity=c('npc_gradient_opacity_enabled'); local hopKey=c('bunnyhop_custom_enabled'); local npcFonts=c('npc_font_enabled'); local npcOpacity=c('npc_opacity_enabled'); local npcComponents=c('npc_component_enabled'); local npcRange=c('npc_range_enabled'); local tracerFade=c('tracer_hold_fade'); local vmMultiplier=c('vm_highlight_multiplier_enabled'); local ugLimit=c('ug_limit_enabled'); local multiMarker=c('hitmarker_world_multi'); local opacityFeature=c('esp_box_gradient_opacity_enabled');
local targetNumber=c('target_health_number_animate'); local targetNames=c('target_info_dual_name'); local healthCurve=c('esp_health_curve'); local pinTiming=c('crosshair_pin_timing'); local weaponIcons=c('target_info_weapon_icons'); local uiSound=c('ui_sound_enabled'); local hudSnap=c('hud_snap'); local hudStyle=c('target_info_style_custom'); local hudDrag=c('hud_drag_enabled',true)
local worldMaster=c('world_esp_master',true); local worldRange=c('world_esp_range'); local corpse=c('corpse_esp'); local worldItem=c('world_esp_item')
local Library={OVXControls={esp,silent,manipulation,packet,unflagged,aimNpc,aimPartControl,aimPartsControl,aimVehicles,aimMultiParts,aimRandomPart,targetStatus,targetStatusWidth,targetStatusHeight,targetStatusOffset,npcHealth,npcHealthBar,npcHealthBarAnimate,npcHealthBarAnimationTime,npcHealthBarCurve,npcHealthBarCurveStyle,npcHealthBarCurveDirection,npcHealthBarStyle,npcHealthBarBackground,npcHealthBarOutline,npcHealthBarGlow,npcGradientColors,npcGradientOpacity,hopKey,npcFonts,npcOpacity,npcComponents,npcRange,tracerFade,vmMultiplier,ugLimit,multiMarker,opacityFeature,pinTiming,weaponIcons,uiSound,hudSnap,hudStyle,hudDrag,healthCurve,targetNumber,targetNames,worldMaster,worldRange,corpse,worldItem}}
local state={featureHotkeys={byFlag={esp={},silent_aim={},aim_manipulation={},packet_autoshoot={}}}}
function Library:OVXPageAllows(control) return not control.OVXVersionHidden end
''', fragment('-- Feature tiers share the integrated payload.', '-- Switch tiers without restarting'), '''
Library:OVXSelectVersion('V1'); assert(not npcHealth.value and not npcHealth.OVXRow.Visible and not npcHealthBar.value and not npcHealthBar.OVXRow.Visible and not npcHealthBarAnimate.value and not npcHealthBarAnimate.OVXRow.Visible and not npcHealthBarAnimationTime.value and not npcHealthBarAnimationTime.OVXRow.Visible and not npcHealthBarCurve.value and not npcHealthBarCurve.OVXRow.Visible and not npcHealthBarCurveStyle.value and not npcHealthBarCurveStyle.OVXRow.Visible and not npcHealthBarCurveDirection.value and not npcHealthBarCurveDirection.OVXRow.Visible and not npcHealthBarStyle.value and not npcHealthBarStyle.OVXRow.Visible and not npcHealthBarBackground.value and not npcHealthBarBackground.OVXRow.Visible and not npcHealthBarOutline.value and not npcHealthBarOutline.OVXRow.Visible and not npcHealthBarGlow.value and not npcHealthBarGlow.OVXRow.Visible and not npcGradientColors.value and not npcGradientColors.OVXRow.Visible and not npcGradientOpacity.value and not npcGradientOpacity.OVXRow.Visible and not hopKey.value and not hopKey.OVXRow.Visible and not npcFonts.value and not npcFonts.OVXRow.Visible and not npcOpacity.value and not npcOpacity.OVXRow.Visible and not npcComponents.value and not npcComponents.OVXRow.Visible and not npcRange.value and not npcRange.OVXRow.Visible and not tracerFade.value and not tracerFade.OVXRow.Visible and not vmMultiplier.value and not vmMultiplier.OVXRow.Visible); assert(not ugLimit.OVXRow.Visible and not ugLimit.value and not multiMarker.OVXRow.Visible and not multiMarker.value and not opacityFeature.value); assert(esp.OVXRow.Visible and silent.OVXRow.Visible and manipulation.OVXRow.Visible and not packet.OVXRow.Visible and unflagged.OVXRow.Visible and worldMaster.OVXRow.Visible and worldRange.OVXRow.Visible and corpse.OVXRow.Visible and not worldItem.OVXRow.Visible and not hudDrag.OVXRow.Visible and hudDrag.value)
assert(aimNpc.OVXRow.Visible and aimPartControl.OVXRow.Visible and not aimPartsControl.OVXRow.Visible and not aimVehicles.OVXRow.Visible and not aimMultiParts.OVXRow.Visible and not aimRandomPart.OVXRow.Visible and not targetStatus.OVXRow.Visible and not targetStatusWidth.OVXRow.Visible and not targetStatusHeight.OVXRow.Visible and not targetStatusOffset.OVXRow.Visible)
assert(silent.value and manipulation.value and not packet.value and not Library.OVXRestrictedFlags.silent_aim)
silent:Set(true); assert(silent.value and not pinTiming.value and not pinTiming.OVXRow.Visible and not weaponIcons.OVXRow.Visible and not uiSound.value and not hudSnap.value and not hudStyle.value and not healthCurve.value and not targetNumber.value and not targetNames.value and hudDrag.value and not hudDrag.OVXRow.Visible)
Library:OVXSelectVersion('V2'); assert(not npcHealthBar.OVXRow.Visible and not npcHealthBarAnimate.OVXRow.Visible and not npcHealthBarAnimationTime.OVXRow.Visible and not npcHealthBarCurve.OVXRow.Visible and not npcHealthBarCurveStyle.OVXRow.Visible and not npcHealthBarCurveDirection.OVXRow.Visible and not npcHealthBarStyle.OVXRow.Visible and not npcHealthBarBackground.OVXRow.Visible and not npcHealthBarOutline.OVXRow.Visible and not npcHealthBarGlow.OVXRow.Visible and not npcGradientColors.OVXRow.Visible and not npcGradientOpacity.OVXRow.Visible and hopKey.OVXRow.Visible and npcRange.OVXRow.Visible and hudDrag.OVXRow.Visible and worldItem.OVXRow.Visible); assert(aimNpc.OVXRow.Visible and aimPartControl.OVXRow.Visible and aimPartsControl.OVXRow.Visible and aimVehicles.OVXRow.Visible and aimMultiParts.OVXRow.Visible and aimRandomPart.OVXRow.Visible and targetStatus.OVXRow.Visible and targetStatusWidth.OVXRow.Visible and targetStatusHeight.OVXRow.Visible and targetStatusOffset.OVXRow.Visible); hopKey:Set(true); npcRange:Set(true); assert(npcRange.value); assert(not ugLimit.OVXRow.Visible and not multiMarker.OVXRow.Visible and not opacityFeature.OVXRow.Visible); silent:Set(true); uiSound:Set(true); hudSnap:Set(true); hudDrag:Set(false); manipulation:Set(true); assert(not hudDrag.value and hudDrag.OVXRow.Visible and uiSound.value and hudSnap.value and silent.value and manipulation.value and not packet.OVXRow.Visible and not pinTiming.OVXRow.Visible and not weaponIcons.OVXRow.Visible and not hudStyle.OVXRow.Visible and not healthCurve.OVXRow.Visible and not targetNumber.OVXRow.Visible and not targetNames.OVXRow.Visible)
Library:OVXSelectVersion('V3'); assert(npcHealth.OVXRow.Visible and npcHealthBar.OVXRow.Visible and npcHealthBarAnimate.OVXRow.Visible and npcHealthBarAnimationTime.OVXRow.Visible and npcHealthBarCurve.OVXRow.Visible and npcHealthBarCurveStyle.OVXRow.Visible and npcHealthBarCurveDirection.OVXRow.Visible and npcHealthBarStyle.OVXRow.Visible and npcHealthBarBackground.OVXRow.Visible and npcHealthBarOutline.OVXRow.Visible and npcHealthBarGlow.OVXRow.Visible and npcGradientColors.OVXRow.Visible and npcGradientOpacity.OVXRow.Visible and npcFonts.OVXRow.Visible and npcOpacity.OVXRow.Visible and npcComponents.OVXRow.Visible and tracerFade.OVXRow.Visible and vmMultiplier.OVXRow.Visible); npcHealth:Set(true); npcHealthBar:Set(true); npcHealthBarAnimate:Set(true); npcHealthBarAnimationTime:Set(true); npcHealthBarCurve:Set(true); npcHealthBarCurveStyle:Set(true); npcHealthBarCurveDirection:Set(true); npcHealthBarStyle:Set(true); npcHealthBarBackground:Set(true); npcHealthBarOutline:Set(true); npcHealthBarGlow:Set(true); npcGradientColors:Set(true); npcGradientOpacity:Set(true); npcFonts:Set(true); npcOpacity:Set(true); npcComponents:Set(true); tracerFade:Set(true); vmMultiplier:Set(true); assert(vmMultiplier.value); assert(ugLimit.OVXRow.Visible and multiMarker.OVXRow.Visible and opacityFeature.OVXRow.Visible); opacityFeature:Set(true); multiMarker:Set(true); assert(multiMarker.value); ugLimit:Set(true); assert(ugLimit.value); targetNumber:Set(true); targetNames:Set(true); assert(targetNumber.value and targetNames.value); healthCurve:Set(true); assert(healthCurve.value and healthCurve.OVXRow.Visible); manipulation:Set(true); packet:Set(true); pinTiming:Set(true); weaponIcons:Set(true); hudStyle:Set(true); assert(hudStyle.value and weaponIcons.value and pinTiming.value and silent.OVXRow.Visible and manipulation.OVXRow.Visible and packet.OVXRow.Visible and manipulation.value and packet.value)
Library:OVXSelectVersion('V2'); assert(hopKey.value and npcRange.value and not npcHealth.value and not npcHealthBar.value and not npcHealthBarAnimate.value and not npcHealthBarAnimationTime.value and not npcHealthBarCurve.value and not npcHealthBarCurveStyle.value and not npcHealthBarCurveDirection.value and not npcHealthBarStyle.value and not npcHealthBarBackground.value and not npcHealthBarOutline.value and not npcHealthBarGlow.value and not npcGradientColors.value and not npcGradientOpacity.value and not npcFonts.value and not npcOpacity.value and not npcComponents.value and not tracerFade.value and not tracerFade.OVXRow.Visible and not vmMultiplier.value and not vmMultiplier.OVXRow.Visible); assert(not ugLimit.value and not multiMarker.value and not opacityFeature.value and not targetNumber.value and not targetNames.value and not healthCurve.value)
Library:OVXSelectVersion('V1'); assert(not hopKey.value and not hopKey.OVXRow.Visible)
''')

run('HUD snapping clamps edges and centers', '''
local state={}
''', fragment('function state.snapHudPosition(', '-- Shared Gamesense-style HUD panels.'), '''
local x,y=state.snapHudPosition(6,389,200,100,1000,900,12); assert(x==0 and y==400)
x,y=state.snapHudPosition(795,799,200,100,1000,900,12); assert(x==800 and y==800)
x,y=state.snapHudPosition(312,250,200,100,1000,900,12); assert(x==312 and y==250)
x,y=state.snapHudPosition(-50,2000,1200,1000,1000,900,12); assert(x==0 and y==0)
''')

run('HUD snap ghost previews targets and cleans up', '''
local state={hudSnap=true,hudDragEnabled=true}; local object
local Instance={new=function(kind) object={ClassName=kind}; function object:Destroy() self.destroyed=true end; return object end}
local UDim2={fromOffset=function(x,y) return {x=x,y=y} end}
local Library={UI={ScreenGUI={}},Theme={Default={Accent='purple'}}}
''', fragment('function state.snapHudPosition(', '-- Shared Gamesense-style HUD panels.') + fragment("-- Backtrack-style ghost outline previews a HUD panel's snapped destination.", "-- Backtrack's session-data panel adapted"), '''
local ghost=assert(state.hudSnapGhost)
state.updateHudSnapPreview(5,10,200,100,1000,800,12); assert(ghost.Visible and ghost.Position.x==0 and ghost.Position.y==0 and ghost.Size.x==200 and ghost.Size.y==100)
state.updateHudSnapPreview(20,200,200,100,1000,800,12); assert(not ghost.Visible)
state.hudSnap=false; state.updateHudSnapPreview(5,10,200,100,1000,800,12); assert(not ghost.Visible)
state.hudSnap=true; state.hudDragEnabled=false; state.updateHudSnapPreview(5,10,200,100,1000,800,12); assert(not ghost.Visible)
state.hudDragEnabled=true; state.updateHudSnapPreview(5,10,200,100,1000,800,12); assert(ghost.Visible)
state.hideHudSnapPreview(); assert(not ghost.Visible); state.updateHudSnapPreview(5,10,200,100,1000,800,12); state.destroyHudSnapPreview()
assert(object.destroyed and state.hudSnapGhost==nil)
''')

run('menu click sound opt-in asset validation bounds and throttle', '''
local now=10; local state={}; local pos={X=20,Y=20}; local callbacks={}
local UIS={InputBegan={},GetMouseLocation=function() return pos end}; local UserInputService=UIS
local Enum={UserInputType={MouseButton1='left',Keyboard='key'}}
local window={Parent=true,Visible=true,AbsolutePosition={X=10,Y=10},AbsoluteSize={X=100,Y=100}}
local Library={UI={Faded=false,MainUI=window,ScreenGUI={}}}
function Library:Connection(_,fn) self.handler=fn end
local created={}; local Instance={new=function()
 local s={plays=0,stops=0}; function s:Play() self.plays+=1 end; function s:Stop() self.stops+=1 end
 table.insert(created,s); return s
end}
local os={clock=function() return now end}
local hitFeedback={}; function hitFeedback:Toggle(o) callbacks[o.Flag]=o.Callback end
function hitFeedback:TextBox(o) callbacks[o.Flag]=o.Callback end
function hitFeedback:Slider(o) callbacks[o.Flag]=o.Callback end
''', fragment('-- Backtrack offers menu click audio via externally downloaded files.', 'hitFeedback:Toggle({Name = "Custom hit sound"'), '''
local click=state.uiClickSound; assert(click.parse(' 123 ')=='rbxassetid://123' and click.parse('rbxassetid://55')=='rbxassetid://55' and click.parse('https://evil/1')=='')
Library.handler({UserInputType='left'}); assert(#created==0)
callbacks.ui_sound_asset('123'); callbacks.ui_sound_enabled(true); Library.handler({UserInputType='left'}); assert(#created==1 and created[1].plays==1 and created[1].SoundId=='rbxassetid://123')
Library.handler({UserInputType='left'}); assert(created[1].plays==1)
now+=1; pos={X=500,Y=500}; Library.handler({UserInputType='left'}); assert(created[1].plays==1)
pos={X=20,Y=20}; Library.UI.Faded=true; Library.handler({UserInputType='left'}); assert(created[1].plays==1)
Library.UI.Faded=false; callbacks.ui_sound_volume(2); Library.handler({UserInputType='left'}); assert(created[1].plays==2 and created[1].Volume==2)
callbacks.ui_sound_enabled(false); Library.handler({UserInputType='left'}); assert(created[1].plays==2)
''')

run('HUD drag management stops movement when disabled and snaps on release', '''
local clock=0; local os={clock=function() return clock end}; local state={hudDragEnabled=true,hudSnap=true}
local camera={ViewportSize={X=1000,Y=800}}; local Workspace={CurrentCamera=camera}
local created={}; local function signal() return {} end
local Instance={new=function(kind) local o={kind=kind,InputBegan=signal(),AbsolutePosition={X=6,Y=350},AbsoluteSize={X=200,Y=100}}; table.insert(created,o); return o end}
local UDim2={fromOffset=function(x,y) return {x=x,y=y} end,new=function(...) return {...} end}
local Vector2={}; local Color3={fromRGB=function(...) return {...} end}; local Enum={TextXAlignment={Left=1},TextYAlignment={Top=1},AutomaticSize={Y=1},UserInputType={MouseButton1='down',MouseMovement='move'}}
local UserInputService={InputChanged=signal(),InputEnded=signal()}
local Library={OVXUIManagementEnabled=true,OVXUIManagementEpoch=0,UI={ScreenGUI={},NewFont='font'},Theme={Default={Accent='purple'}}}
function Library:AddTheme() end
function Library:Connection(signal,fn) signal.fn=fn end
local function vec(x,y) return setmetatable({X=x,Y=y},{__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y) end}) end
''', fragment('function state.snapHudPosition(', '-- Shared Gamesense-style HUD panels.') + fragment('local function createHudPanel(title, x, y, onMove)', "-- Backtrack's session-data panel adapted"), '''
local moved={}; local frame,header=createHudPanel('Test',0,0,function(x,y) table.insert(moved,{x,y}) end)
header.InputBegan.fn({UserInputType='down',Position=vec(0,0)})
UserInputService.InputChanged.fn({UserInputType='move',Position=vec(10,0)}); assert(#moved==1 and moved[1][1]==16 and not state.hudSnapGhost.Visible)
clock=0.8; UserInputService.InputChanged.fn({UserInputType='move',Position=vec(5,0)}); assert(#moved==2 and state.hudSnapGhost.Visible and state.hudSnapGhost.Position.x==0 and state.hudSnapGhost.Position.y==350)
state.hudDragEnabled=false; UserInputService.InputChanged.fn({UserInputType='move',Position=vec(20,0)}); clock=1; UserInputService.InputEnded.fn({UserInputType='down'}); assert(#moved==2 and not state.hudSnapGhost.Visible)
state.hudDragEnabled=true; header.InputBegan.fn({UserInputType='down',Position=vec(0,0)}); clock=2; UserInputService.InputEnded.fn({UserInputType='down'}); assert(#moved==3 and moved[3][1]==0 and moved[3][2]==350 and not state.hudSnapGhost.Visible)
Library.OVXUIManagementEnabled=false; Library.OVXUIManagementEpoch=1; header.InputBegan.fn({UserInputType='down',Position=vec(0,0)}); UserInputService.InputChanged.fn({UserInputType='move',Position=vec(30,0)}); UserInputService.InputEnded.fn({UserInputType='down'}); assert(#moved==3)
Library.OVXUIManagementEnabled=true; Library.OVXUIManagementEpoch=2; header.InputBegan.fn({UserInputType='down',Position=vec(0,0)}); Library.OVXUIManagementEnabled=false; Library.OVXUIManagementEpoch=3; Library.OVXUIManagementEnabled=true; Library.OVXUIManagementEpoch=4; UserInputService.InputChanged.fn({UserInputType='move',Position=vec(30,0)}); UserInputService.InputEnded.fn({UserInputType='down'}); assert(#moved==3)
''')

run('target panel dragging follows the V2 HUD snap setting', '''
local clock=0; local os={clock=function() return clock end}; local state={hudSnap=true}
local previewUpdates=0; function state.updateHudSnapPreview() previewUpdates+=1 end; function state.hideHudSnapPreview() end
local camera={ViewportSize={X=1000,Y=800}}; local Workspace={CurrentCamera=camera}
local targetInfo={InputBegan={},AbsolutePosition={X=6,Y=350},AbsoluteSize={X=200,Y=100}}
local targeting={infoX=6,infoY=350}; local UserInputService={InputChanged={},InputEnded={}}
local Enum={UserInputType={MouseButton1='down',MouseMovement='move'}}
local Library={OVXUIManagementEnabled=true,OVXUIManagementEpoch=0}; function Library:Connection(signal,fn) signal.fn=fn end
local function vec(x,y) return setmetatable({X=x,Y=y},{__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y) end}) end
''', fragment('function state.snapHudPosition(', '-- Shared Gamesense-style HUD panels.') + fragment('state.hudDragEnabled, state.hudDragEpoch = true, 0\nlocal targetDrag', 'local targetAvatarId = 0'), '''
targetInfo.InputBegan.fn({UserInputType='down',Position=vec(0,0)}); clock=0.5; UserInputService.InputEnded.fn({UserInputType='down'}); assert(targeting.infoX==6)
targetInfo.InputBegan.fn({UserInputType='down',Position=vec(0,0)}); clock=1.3; UserInputService.InputEnded.fn({UserInputType='down'}); assert(targeting.infoX==0 and targeting.infoY==350)
targetInfo.InputBegan.fn({UserInputType='down',Position=vec(0,0)}); clock=2.1; UserInputService.InputChanged.fn({UserInputType='move',Position=vec(1,0)}); assert(previewUpdates==1 and targeting.infoX==7); UserInputService.InputEnded.fn({UserInputType='down'}); assert(targeting.infoX==0)
targeting.infoX=6; targetInfo.InputBegan.fn({UserInputType='down',Position=vec(0,0)}); state.hudDragEnabled=false; clock=3; UserInputService.InputChanged.fn({UserInputType='move',Position=vec(20,0)}); UserInputService.InputEnded.fn({UserInputType='down'}); assert(targeting.infoX==6)
state.hudDragEnabled=true; state.hudSnap=false; targetInfo.InputBegan.fn({UserInputType='down',Position=vec(0,0)}); clock=4; UserInputService.InputEnded.fn({UserInputType='down'}); assert(targeting.infoX==6)
Library.OVXUIManagementEnabled=false; Library.OVXUIManagementEpoch=1; targetInfo.InputBegan.fn({UserInputType='down',Position=vec(0,0)}); UserInputService.InputChanged.fn({UserInputType='move',Position=vec(30,0)}); UserInputService.InputEnded.fn({UserInputType='down'}); assert(targeting.infoX==6)
Library.OVXUIManagementEnabled=true; Library.OVXUIManagementEpoch=2; targetInfo.InputBegan.fn({UserInputType='down',Position=vec(0,0)}); Library.OVXUIManagementEnabled=false; Library.OVXUIManagementEpoch=3; Library.OVXUIManagementEnabled=true; Library.OVXUIManagementEpoch=4; UserInputService.InputChanged.fn({UserInputType='move',Position=vec(30,0)}); UserInputService.InputEnded.fn({UserInputType='down'}); assert(targeting.infoX==6)
''')

run('watermark FPS averages frame intervals and resets when hidden', '''
local state={}
''', fragment('-- Backtrack\'s watermark counts frames over time.', 'Library:Connection(RunService.RenderStepped, function(dt)\n    local now = os.clock()\n    state.watermarkFps.sample'), '''
local sample=state.watermarkFps; sample.sample(0.01,true); sample.sample(0.03,true); assert(sample.consume()==50)
assert(sample.consume()==nil); sample.sample(0.1,true); sample.sample(0.1,false); assert(sample.consume()==nil)
sample.sample(0,true); sample.sample(-1,true); assert(sample.consume()==nil)
''')

run('peek controls route to Combat and resolver stays in Player', '''
local state={}; local function tab(name) local t={name=name,sections={}}; function t:Section(o) local section={name=o.Name,tab=self}; function section:Toggle(x) return {section=self,option=x} end; function section:Label(x) return {section=self,option=x} end; table.insert(self.sections,section); return section end; return t end
local Combat,PlayerTab,Misc=tab('Combat'),tab('Player'),tab('Misc')
''', fragment('function state.organizeSection(tab, defaultSection, routes)', '-- Adaptive background refresh only:') + fragment('local movement = PlayerTab:Section({Name = "Movement"', 'local originalWalkSpeeds'), '''
local sky=movement:Toggle({Flag='sky_peek'}); local target=movement:Toggle({Flag='target_peek'}); local info=movement:Label({Message='Peek moves your character; may be rejected or unsafe'})
assert(sky.section.tab==Combat and target.section==sky.section and info.section==sky.section)
assert(movement:Toggle({Flag='ug_resolver'}).section.tab==PlayerTab)
''')

run('dropdown outside click and overlapping anchor dismissal', '''
local Library={Popups={}}
''', fragment('    -- Close an open dropdown on an outside click', '    function Library:MultiBox(Options)'), '''
local a={Parent=true,AbsolutePosition={X=10,Y=10},AbsoluteSize={X=100,Y=20}}
local p={Parent=true,AbsolutePosition={X=10,Y=32},AbsoluteSize={X=100,Y=100}}
local popup={Open=true,OVXAnchor=a,OVXPopup=p}; function popup:Toggle() self.Open=false; self.closed=(self.closed or 0)+1 end
Library.Popups={popup}; Library:OVXDismissPopupsAt({X=20,Y=40}); assert(popup.Open)
Library:OVXDismissPopupsAt({X=20,Y=20}); assert(popup.Open)
Library:OVXDismissPopupsAt({X=500,Y=500}); assert(not popup.Open and popup.closed==1)
popup.Open=true; p.AbsolutePosition={X=10,Y=10}; Library:OVXDismissPopupsAt({X=20,Y=20}); assert(popup.Open)
popup.OVXPopupHovered=true; Library:OVXDismissPopupsAt({X=500,Y=500}); assert(popup.Open)
popup.OVXPopupHovered=false; Library:OVXDismissPopupsAt({X=500,Y=500}); assert(not popup.Open and popup.closed==2)
''')

run('inventory grid scrolls all rows and preserves scroll on refresh', '''
local created={}; local function signal() return {} end
local Instance={new=function(kind) local o={kind=kind,MouseEnter=signal(),MouseLeave=signal(),IsLoaded=false}; table.insert(created,o); return o end}
local UDim2={fromOffset=function(x,y) return {X={Offset=x},Y={Offset=y}} end,new=function(a,b,c,d) return {a,b,c,d} end}
local Vector2={new=function(x,y) return {X=x,Y=y} end}; local Color3={new=function(...) return {...} end,fromRGB=function(...) return {...} end}
local Enum={ScaleType={Fit=1},TextXAlignment={Center=1,Right=2}}; local Library={UI={NewFont='font'}}; function Library:Connection(signal,fn) signal.fn=fn end
local state={inventoryColumns=3,inventoryRows=2,inventorySpacing=1,inventoryFilters={renderText=function(item) return item.text end,itemColor='white',attachmentColor='yellow',sectionColor='green'}}
local inventoryText={}; local inventoryScroll={AbsoluteSize={Y=83},CanvasPosition={X=0,Y=0}}; local inventoryHint={}
''', fragment('local inventoryRows = {}', '-- Pin.Reta targets the current aim target'), '''
local items={}; for i=1,10 do table.insert(items,{role='item',text='Item '..i,amount=i==10 and 2 or 1,icon=i==10 and 'image' or ''}) end
renderInventoryRows(items,''); assert(#inventoryRows==10 and inventoryRows[10].frame.Visible and inventoryScroll.CanvasSize.Y.Offset==169)
assert(inventoryRows[10].label.Visible and inventoryRows[10].label.Text=='Item 10'); inventoryRows[10].frame.MouseEnter.fn(); assert(inventoryHint.Text=='Item 10')
inventoryRows[10].icon.IsLoaded=true; inventoryScroll.CanvasPosition={X=0,Y=40}; renderInventoryRows(items,''); assert(inventoryScroll.CanvasPosition.Y==40 and not inventoryRows[10].label.Visible and inventoryRows[10].amount.Text=='x2')
renderInventoryRows({items[1]},''); assert(not inventoryRows[10].frame.Visible and inventoryScroll.CanvasPosition.Y==0 and inventoryScroll.CanvasSize.Y.Offset==40)
renderInventoryRows({},'Empty'); assert(inventoryText.Visible and inventoryText.Text=='Empty' and inventoryScroll.CanvasSize.Y.Offset==0)
''')

run('ESP preview registry supports dynamic registration removal and errors', '''
local preview={features={},order={},resources={},featureState={},listeners={}}
''', fragment('    function preview:RegisterFeature(def)', '    function preview:SetCustomModel(model, entityType)'), '''
local events={}; local unlisten=preview:Subscribe(function(action,id) table.insert(events,action..':'..id) end)
assert(not preview:RegisterFeature({id='bad'}))
local rendered,cleaned=0,0; local f={id='future',name='Example',supports={Player=true},getSettings=function() return {enabled=true} end,renderPreview=function(_,settings) if settings.enabled then rendered+=1 end end,cleanup=function() cleaned+=1 end}
assert(preview:RegisterFeature(f)); assert(not preview:RegisterFeature(f)); local def=preview.features.future; def.renderPreview({},def.getSettings({})); assert(rendered==1)
local object={Destroy=function(self) self.destroyed=true end}; preview.resources.future={object}; assert(preview:UnregisterFeature('future') and object.destroyed and cleaned==1 and #preview.order==0)
assert(not preview:UnregisterFeature('future')); unlisten(); assert(preview:RegisterFeature(f)); assert(#events==2 and events[1]=='registered:future' and events[2]=='removed:future')
''')

run('ESP preview projection uses viewport size and rejects points behind camera', '''
local viewport={AbsoluteSize={X=200,Y=100}}
local camera={FieldOfView=90,CFrame={PointToObjectSpace=function(_,p) return p end}}
local Vector2={new=function(x,y) return {X=x,Y=y} end}; local preview={}
''', fragment('    function preview.project(position)', '    function preview.bounds(model)'), '''
local center=preview.project({X=0,Y=0,Z=-5}); assert(center.X==100 and center.Y==50)
local side=preview.project({X=1,Y=1,Z=-5}); assert(math.abs(side.X-110)<0.001 and math.abs(side.Y-40)<0.001)
assert(preview.project({X=0,Y=0,Z=1})==nil); viewport.AbsoluteSize.X=0; assert(preview.project({X=0,Y=0,Z=-1})==nil)
''')

run('ESP preview adapters read current settings and reuse objects', '''
local registered={}; local preview={}; function preview:RegisterFeature(spec) registered[spec.id]=spec end
local UDim2={fromOffset=function(x,y) return {x=x,y=y} end}; local Color3={new=function() return 'black' end,fromRGB=function(r,g,b) return {r,g,b} end}
local Enum={Font={SourceSans='font',Arial='arial',Code='code'},TextXAlignment={Right='right',Center='center'},ResamplerMode={Default='default',Pixelated='pixel'}}; local skeletonLinks={}; local state={color='purple',fontSize=14,espBoxAlpha=1,espFillAlpha=0.5,espStyles={name={opacity=1,outline=true,outlineColor='black'},secondaryName={opacity=1},distance={opacity=1},health={opacity=1},weapon={opacity=1}},formatEspCase=function(x) return x end,formatEspDistance=function() return '100m' end}
local function paletteColor(value) return {value=value,Lerp=function(self,other,t) return paletteColor(self.value+(other.value-self.value)*t) end} end
state.espSeparateColors=false; state.espHealthThickness=2; state.espHealthGradient=false; state.espStyles.healthBottom={color=paletteColor(0)}; state.espStyles.healthTop={color=paletteColor(1)}; state.healthOptions={background=true,backgroundColor='shared background'}
local objects={}; local settings={names=true,espBox=true,espBoxFill=false,outline=true,distance=true,espHealthBar=true}
local ctx={settings=settings,bounds={x=10,y=20,w=40,h=80},entity={DisplayName='Alice',Model={Name='Alice'}},object=function(key,class) objects[key]=objects[key] or {class=class}; return objects[key] end}
''', fragment('function state.espGradientColors(kind, isNpc)', 'function state.updateEspBoxGradient(') + '\n' + fragment('    function state.healthBarPalette(isNpc)', '    function health.ratio(') + '\n' + fragment('    local function colorFor(ctx, key)', '    function preview:Destroy()'), '''
assert(registered.name and registered.box and registered.distance and registered.health and registered.skeleton and registered.weapon)
state.botEsp={healthPresentation=function(isNpc) if isNpc then return true,'Center' end return false,'Left' end}; ctx.entity.Humanoid={Health=50,MaxHealth=100}; ctx.entity.EntityType='Player'; settings.health=true
registered.health.renderPreview(ctx,settings); assert(objects.health.Visible and objects.health.TextXAlignment=='right' and objects.health.Position.x==10-8-160)
ctx.entity.EntityType='NPC'; registered.health.renderPreview(ctx,settings); assert(objects.health.TextXAlignment=='center' and objects.health.Position.x==10-5-80)
ctx.entity.Humanoid.Health=100; objects.health.Visible=false; registered.health.renderPreview(ctx,settings); assert(not objects.health.Visible); ctx.entity.Humanoid.Health=50
local npcStyle={bottom=paletteColor(0.2),top=paletteColor(0.8),middle=paletteColor(0.5),background='npc background',outline='npc outline',glow='npc glow',thickness=4}
state.botEsp.healthBarStyleFor=function(isNpc) return isNpc and npcStyle or nil end
registered.health.renderPreview(ctx,settings)
assert(objects.bar.Visible and objects.bar.Size.x==4 and objects.background.BackgroundColor3=='npc background' and math.abs(objects.bar.BackgroundColor3.value-0.5)<0.001)

registered.name.renderPreview(ctx,registered.name.getSettings(ctx)); assert(objects.name.Text=='Alice' and objects.name.TextColor3=='purple')
state.color='green'; registered.name.renderPreview(ctx,registered.name.getSettings(ctx)); assert(objects.name.TextColor3=='green')
ctx.botColor='npcColor'; registered.name.renderPreview(ctx,settings); assert(objects.name.TextColor3=='npcColor'); registered.box.renderPreview(ctx,settings); assert(objects.top.BackgroundColor3=='npcColor')
state.botEsp={colorFor=function(key,fallback) return ({name='npcName',box='npcBox'})[key] or fallback end}; registered.name.renderPreview(ctx,settings); registered.box.renderPreview(ctx,settings); assert(objects.name.TextColor3=='npcName' and objects.top.BackgroundColor3=='npcBox')
state.botEsp.fontFor=function(key,fallback) return key=='name' and 2 or fallback end; registered.name.renderPreview(ctx,settings); assert(objects.name.Font=='code'); state.botEsp.fontFor=function(_,fallback) return fallback end; registered.name.renderPreview(ctx,settings); assert(objects.name.Font=='font')
state.botEsp.opacityFor=function(key,fallback) return ({name=0,box=0.3,boxFill=0.2})[key] or fallback end; registered.name.renderPreview(ctx,settings); registered.box.renderPreview(ctx,settings); assert(objects.name.TextTransparency==1 and math.abs(objects.top.BackgroundTransparency-0.7)<0.001)
settings.espBoxFill=true; registered.box.renderPreview(ctx,settings); assert(math.abs(objects.fill.BackgroundTransparency-0.8)<0.001); settings.espBoxFill=false; objects.fill=nil
state.botEsp=nil; ctx.botColor=nil
state.espBothNames=true; state.espSeparateColors=true; state.espColor=function(key) return key=='secondaryName' and 'secondary' or 'named' end; ctx.entity.Player={Name='Account',DisplayName='Alice'}; registered.name.renderPreview(ctx,settings); assert(objects.secondaryName.TextColor3=='secondary'); state.espColor=nil; state.espSeparateColors=false
registered.box.renderPreview(ctx,settings); assert(objects.top.Visible and objects.top.BackgroundColor3=='green' and objects.fill==nil)
settings.espBox=false; settings.espBoxFill=true; objects.top.Visible=false; registered.box.renderPreview(ctx,settings); assert(not objects.top.Visible and objects.fill.Visible and objects.fill.BackgroundTransparency==0.5)
local function col(x) return {x=x,Lerp=function(self,other,t) return col(self.x+(other.x-self.x)*t) end} end
state.espBoxGradientTop=col(0); state.espBoxGradientBottom=col(1); state.espFillGradientTop=col(0); state.espFillGradientBottom=col(1)
state.espBoxGradient=true; state.espFillGradient=true; state.boxGradientOpacity={enabled=true,top=0,bottom=1}; state.fillGradientOpacity={enabled=true,top=1,bottom=0}; settings.espBox=true
for _,kind in ipairs({'Player','NPC'}) do ctx.entity.EntityType=kind; registered.box.renderPreview(ctx,settings); assert(objects.top.BackgroundTransparency==1 and objects.bottom.BackgroundTransparency==0 and objects.fill_1.BackgroundTransparency < objects.fill_12.BackgroundTransparency) end
state.espWeaponName=function(model,player,isNpc) assert(model==ctx.entity.Model); return isNpc and 'NPC Rifle' or 'Rifle' end
state.espWeaponIconAsset=function(name) return name=='Rifle' and 'image' or 'npcImage' end
state.espWeaponIcon=true; state.espWeaponIconColor='white'; state.espWeaponIconOpacity=0.6; state.espWeaponIconSize=22; state.espWeaponIconPixelated=true
settings.weapon=true; ctx.entity.EntityType='Player'; registered.weapon.renderPreview(ctx,settings); assert(objects.weapon.Text=='Rifle' and objects.weaponIcon.Image=='image' and objects.weaponIcon.Visible and objects.weaponIcon.ResampleMode=='pixel')
ctx.entity.EntityType='NPC'; settings.weapon=false; registered.weapon.renderPreview(ctx,settings); assert(objects.weaponIcon.Image=='npcImage' and objects.weaponIcon.ImageTransparency==0.4)

''')

run('ESP preview initialization failure does not abort the rest of the script', '''
local warnings={}; local warn=function(message) table.insert(warnings,message) end
local Library={NewUI=false,UI={ScreenGUI={}}}; local controls={}
function controls:Toggle() end; function controls:Dropdown() end; function controls:Slider() end; function controls:Label() end
local Visuals={Section=function() return controls end}
local panel={Destroy=function(self) self.destroyed=true end}
function Library:CreateObject() return panel end
local UDim2={fromOffset=function() return {} end}; local Color3={fromRGB=function() return {} end}
local Instance={new=function() error('unsupported viewport') end}
''', fragment(';(function()\n    if Library.NewUI then return end\n    -- Preview is optional', 'visual:Toggle({Name = "Infinite range"'), '''
assert(Library.ESPPreview==nil and panel.destroyed and #warnings==1)
assert(string.find(warnings[1], 'unsupported viewport', 1, true))
''')

run('ESP appearance options group under the correct toggle', '''
local holder={}; local other={}; local npcSection={}; local Library={OVXSections={[holder]={name='Player ESP'},[other]={name='Elsewhere'},[npcSection]={name='NPC ESP'}},OVXControls={}}; local state={featureHotkeys={}}
local function control(flag, parent, toggle)
    local c={OVXFlag=flag,OVXRow={Parent=parent},ColorPickers={},ConfigType=toggle and 'toggle' or nil,Hiding=false}
    function c:SetVisible(v) self.Hiding=not v end
    if toggle then function c:AttachFeatureOptions() self.OVXGear={} end end
    table.insert(Library.OVXControls,c); return c
end
local name=control('esp_names',holder,true); local box=control('esp_boxes',holder,true); local second=control('esp_both_names',holder,true)
local color=control('esp_component_name',holder); local opacity=control('esp_opacity_name',holder); local font=control('esp_font_name',holder)
local secondary=control('esp_component_secondaryName',holder); local boxColor=control('esp_component_box',holder)
local fill=control('esp_box_fill',holder,true); local gBox=control('esp_box_gradient_opacity_enabled',holder,true); local gBoxTop=control('esp_box_gradient_opacity_top',holder); local gFill=control('esp_fill_gradient_opacity_enabled',holder,true); local gFillTop=control('esp_fill_gradient_opacity_top',holder)
local chams=control('esp_chams',holder,true); local chamsPulse=control('esp_chams_pulse',holder,true); local healthbar=control('esp_health_bar',holder,true); local healthGlow=control('esp_health_glow',holder,true); local weaponIcon=control('esp_weapon_icon',holder,true); local iconColor=control('esp_weapon_icon_color',holder)
local wrong=control('esp_component_name',other); local global=control('esp_separate_colors',holder,true)
local npcHealth=control('npc_style_health',npcSection,true); local npcHealthOverride=control('npc_health_options_enabled',npcSection); local npcHealthPosition=control('npc_health_options_position',npcSection);
local npcHealthBar=control('npc_style_espHealthBar',npcSection,true); local npcHealthBarStyle=control('npc_health_bar_style_enabled',npcSection); local npcHealthBarBackground=control('npc_health_bar_background_enabled',npcSection); local npcHealthBarOutline=control('npc_health_bar_outline_enabled',npcSection); local npcHealthBarGlow=control('npc_health_bar_glow_enabled',npcSection); local npcHealthBarTop=control('npc_health_bar_top_color',npcSection); local npcHealthBarThickness=control('npc_health_bar_thickness',npcSection)
local npcMaster=control('npc_esp',npcSection,true); local npcGradientColors=control('npc_gradient_colors_enabled',npcSection); local npcGradientOpacity=control('npc_gradient_opacity_enabled',npcSection)
local npcName=control('npc_style_names',npcSection,true); local npcColor=control('npc_component_name',npcSection); local npcOpacity=control('npc_opacity_name',npcSection); local npcFont=control('npc_font_name',npcSection); local npcBox=control('npc_style_espBox',npcSection,true); local npcBoxColor=control('npc_component_box',npcSection); local npcGradientBox=control('npc_gradient_box_top_color',npcSection); local npcGradientBoxOpacity=control('npc_gradient_opacity_box_bottom',npcSection); local npcFill=control('npc_style_espBoxFill',npcSection,true); local npcGradientFill=control('npc_gradient_fill_bottom_color',npcSection); local npcGradientFillOpacity=control('npc_gradient_opacity_fill_top',npcSection)
''', fragment('-- Explicit ownership for ESP appearance rows.', '-- Install the core organization before optional config'), '''
assert(color.OVXOwner=='esp_names' and opacity.OVXOwner=='esp_names' and font.OVXOwner=='esp_names')
assert(name.OVXGear and #name.OVXGroup.children==3 and color.Hiding and color.OVXRow.LayoutOrder>name.OVXRow.LayoutOrder and color.OVXRow.LayoutOrder<box.OVXRow.LayoutOrder)
assert(secondary.OVXOwner=='esp_both_names' and boxColor.OVXOwner=='esp_boxes')
assert(gBox.OVXOwner=='esp_boxes' and gBoxTop.OVXOwner=='esp_boxes' and gFill.OVXOwner=='esp_box_fill' and gFillTop.OVXOwner=='esp_box_fill')
assert(chamsPulse.OVXOwner=='esp_chams' and chamsPulse.Hiding and healthGlow.OVXOwner=='esp_health_bar' and healthGlow.Hiding and iconColor.OVXOwner=='esp_weapon_icon' and iconColor.Hiding)
assert(npcHealthOverride.OVXOwner=='npc_style_health' and npcHealthPosition.OVXOwner=='npc_style_health' and npcHealth.OVXGear and npcHealthPosition.Hiding)
assert(npcOpacity.OVXOwner=='npc_style_names' and npcOpacity.Hiding and npcFont.OVXOwner=='npc_style_names' and npcFont.Hiding); assert(npcColor.OVXOwner=='npc_style_names' and npcColor.Hiding and npcName.OVXGear and npcBoxColor.OVXOwner=='npc_style_espBox' and npcBox.OVXGear)
assert(npcHealthBarStyle.OVXOwner=='npc_style_espHealthBar' and npcHealthBarBackground.OVXOwner=='npc_style_espHealthBar' and npcHealthBarOutline.OVXOwner=='npc_style_espHealthBar' and npcHealthBarGlow.OVXOwner=='npc_style_espHealthBar' and npcHealthBarTop.OVXOwner=='npc_style_espHealthBar' and npcHealthBarThickness.OVXOwner=='npc_style_espHealthBar' and npcHealthBar.OVXGear and npcHealthBarStyle.Hiding and npcHealthBarBackground.Hiding and npcHealthBarOutline.Hiding and npcHealthBarGlow.Hiding)
assert(npcGradientColors.OVXOwner=='npc_esp' and npcGradientOpacity.OVXOwner=='npc_esp' and npcGradientColors.Hiding and npcGradientOpacity.Hiding and npcMaster.OVXGear)
assert(npcGradientBox.OVXOwner=='npc_style_espBox' and npcGradientBoxOpacity.OVXOwner=='npc_style_espBox' and npcGradientFill.OVXOwner=='npc_style_espBoxFill' and npcGradientFillOpacity.OVXOwner=='npc_style_espBoxFill' and npcFill.OVXGear)
assert(not wrong.OVXOwner and not global.OVXOwner and not global.Hiding)
''')

run('ESP appearance grouping failure restores controls and allows startup to continue', '''
local holder={}; local warnings={}; local warn=function(v) table.insert(warnings,v) end
local Library={OVXSections={[holder]={name='Player ESP'}},OVXControls={}}; local state={featureHotkeys={}}
local owner={OVXFlag='esp_names',OVXRow={Parent=holder,LayoutOrder=0},ColorPickers={}}
function owner:AttachFeatureOptions() self.OVXGear={Destroy=function(self) self.destroyed=true end} end
local child={OVXFlag='esp_component_name',OVXRow={Parent=holder,LayoutOrder=0},Hiding=false}
function child:SetVisible(v) self.Hiding=not v; if not v then error('mock layout failure') end end
Library.OVXControls={owner,child}
''', fragment('-- Explicit ownership for ESP appearance rows.', '-- Install the core organization before optional config'), '''
assert(Library.OVXEspGroupingFailed and #warnings==1 and not child.Hiding and not child.OVXOwner and not owner.OVXGroup and not owner.OVXGear)
assert(owner.OVXRow.LayoutOrder==0 and child.OVXRow.LayoutOrder==0)
''')

for prefix in ('MultiBox', 'Dropdown'):
    run(prefix + ' missing popup record during initialization', '''
local POPUP={Visible=true}; local properties={BackgroundTransparency=0}
local Library={Objects={},Popups={}}; local CONTROL={}; local Options={Hiding=false}
local popupRecord={POPUP,properties,false}
'''.replace('POPUP', prefix+'MainOutline').replace('CONTROL',prefix),
        fragment('        table.insert(Library.Popups, '+prefix+')', '        return '+prefix), '''
assert(not POPUP.Visible and Library.Objects[POPUP][2]==properties and Library.Objects[POPUP][3])
assert(Library.Popups[1]==CONTROL)
'''.replace('POPUP',prefix+'MainOutline').replace('CONTROL',prefix))

run('ESP weapon lookup follows replicated player equipment and NPC holding', '''
local state={}
local function node(children) return {FindFirstChild=function(_,name) return children and children[name] end} end
local function holding(name) return {Value={Name=name},IsA=function(_,kind) return kind=='ObjectValue' end} end
local equipped=holding('Replicated Rifle'); local vars=node({EquippedTool=equipped}); local status=node({GameplayVariables=vars}); local data=node({Status=status}); local players=node({Alice=data})
local ReplicatedStorage=node({Players=players}); local character=node({Holding=holding('Held Rifle')}); function character:FindFirstChildOfClass() return {Name='Tool Rifle'} end
''', fragment('function state.espWeaponName(character, player, isNpc)', 'function state.espWeaponIconAsset(weaponName)'), '''
assert(state.espWeaponName(character,{Name='Alice'},false)=='Replicated Rifle')
assert(state.espWeaponName(character,nil,true)=='Held Rifle')
equipped.Value=nil; assert(state.espWeaponName(character,{Name='Alice'},false)=='Held Rifle')
''')

run('watermark brand uses separate name and preserves metrics and dragging', '''
local UDim2={fromOffset=function(x,y) return {X={Offset=x},Y={Offset=y}} end,new=function(a,b,c,d) return {X={Scale=a,Offset=b},Y={Scale=c,Offset=d}} end}
local Library={}; local brand={TextBounds={X=70}}; local text={TextBounds={X=160}}; local frame={}; local moved=false
local Workspace={CurrentCamera={ViewportSize={X=800}}}
''', fragment('            function Library:UpdateWatermark(value, name)', '\n        end\n        --\n        function Library:Notify'), '''
Library:UpdateWatermark('Overtonight | 60 fps','Overtonight'); assert(brand.Text=='Overtonight' and text.Text==' | 60 fps' and frame.Size.X.Offset==268 and text.Position.X.Offset==95)
Library:UpdateWatermark('New name','New name'); assert(brand.Text=='New name' and text.Text=='')
moved=true; frame.Position='dragged'; Library:UpdateWatermark('New name | ping','New name'); assert(frame.Position=='dragged')
Workspace.CurrentCamera.ViewportSize.X=100; Library:UpdateWatermark('New name | long','New name'); assert(frame.Size.X.Offset<=84)
''')

run('bottom centered notification stack respects heights and top-left option', '''
local UDim2={new=function(a,b,c,d) return {X={Scale=a,Offset=b},Y={Scale=c,Offset=d}} end}
local Options={Position='Bottom Center'}; local Notification={}; local Path={{Object={AbsoluteSize={Y=30}}},{Object={AbsoluteSize={Y=20}}}}
local Enum={EasingStyle={Sine=1},EasingDirection={Out=1}}; local TweenInfo={new=function() return {} end}
local Library={TweenObject=function(_,obj,_,props) obj.Position=props.Position end}
''', fragment('                function Notification:UpdatePositions()', '                function Notification:RemoveFrame()'), '''
Notification:UpdatePositions(); assert(Path[2].Object.Position.X.Scale==0.5 and Path[2].Object.Position.Y.Offset==-135)
assert(Path[1].Object.Position.Y.Offset==-161)
Options.Position='Top Left'; Notification:UpdatePositions(); assert(Path[2].Object.Position.X.Offset==5 and Path[2].Object.Position.Y.Offset==80 and Path[1].Object.Position.Y.Offset==106)
''')

run('settings version selector stays synchronized and does not change initial picker', '''
local Library={OVXControls={}}; local state={featureHotkeys={byFlag={}}}; local callback; local selector={value='V3'}; local applied
Library.OVXApplyManipulationVersion=function(v) applied=v end
function selector:Get() return self.value end
function selector:Set(v) if self.value==v then return end; self.value=v; callback(v) end
local Settings={Section=function() return {Dropdown=function(_,options) callback=options.Callback; callback('V3'); return selector end,Label=function() end} end}
''', fragment('-- Feature tiers share the integrated payload.', '\n;(function()\nlocal ok, err = pcall(function()\nlocal config = Configs:Section'), '''
assert(Library.OVXVersion==nil and selector.value=='V3')
Library:OVXSelectVersion('V1'); assert(Library.OVXVersion=='V1' and selector.value=='V1' and applied=='V1')
selector:Set('V2'); assert(Library.OVXVersion=='V2' and selector.value=='V2' and applied=='V2')
selector:Set('V3'); assert(Library.OVXVersion=='V3' and applied=='V3')
''')

run('dropdown item clicks activate without reopening a previously dismissed popup', '''
local Library={}; local handlers={}; function Library:Connection(signal,callback) handlers[signal]=callback end
local Button_4={MouseButton1Click={}}; local Inactive={MouseEnter={},MouseLeave={}}; local Dropdown={Hiding=false,Open=true}; local Item={calls=0}
function Item:Activate() self.calls+=1 end; function Dropdown:Toggle() self.Open=not self.Open end
local Color3={fromRGB=function() return {} end}; local Enum={EasingStyle={Exponential=1},EasingDirection={Out=1}}; local TweenInfo={new=function() return {} end}
''', fragment('                    Library:Connection(Button_4.MouseButton1Click, function()\n                        if Dropdown.Hiding then return end', '                    Library:Connection(Inactive.MouseEnter, function()'), '''
handlers[Button_4.MouseButton1Click](); assert(Item.calls==1 and not Dropdown.Open)
handlers[Button_4.MouseButton1Click](); assert(Item.calls==2 and not Dropdown.Open)
Dropdown.Hiding=true; handlers[Button_4.MouseButton1Click](); assert(Item.calls==2)
''')

run('V1 provides a usable core and keeps advanced features in higher tiers', '''
local function c(flag, initial, default)
    local o={OVXFlag=flag,OVXRow={Visible=true},ConfigType='toggle',OVXDefault=default or false,value=initial or false}
    function o:Get() return self.value end
    function o:Set(v) if v and self.OVXVersionRestricted then return end; self.value=v end
    return o
end
local flags={'aim_enabled','aim_visibility','aim_fov','esp','esp_names','esp_boxes','esp_health_bar','npc_esp','npc_separate','npc_style_espBox','crosshair','crosshair_gap','move_speed','walk_speed','bunnyhop','bunnyhop_power'}
local controls={}; local byFlag={}; for _,flag in ipairs(flags) do local item=c(flag,false); controls[#controls+1]=item; byFlag[flag]=item end
local advanced=c('esp_chams',true); local unclassified=c('no_drown',true); local silent=c('silent_aim',true); local espCurve=c('esp_health_curve',true); local resolveSit=c('resolve_sit',true); local cursor=c('menu_custom_cursor',true,true); local notifyTest=c('notify_test',false); local hudDrag=c('hud_drag_enabled',true,true)
for _,item in ipairs({advanced,unclassified,silent,espCurve,resolveSit,cursor,notifyTest,hudDrag}) do table.insert(controls,item) end
local Library={OVXControls=controls}; local state={featureHotkeys={byFlag={}}}
function Library:OVXPageAllows() return true end
''', fragment('-- Feature tiers share the integrated payload.', '-- Switch tiers without restarting'), '''
Library:OVXSelectVersion('V1')
for _,flag in ipairs(flags) do local item=byFlag[flag]; assert(item.OVXRow.Visible and not item.OVXVersionRestricted,flag); item:Set(true); assert(item.value,flag) end
for _,item in ipairs({advanced,unclassified,espCurve,resolveSit}) do assert(not item.OVXRow.Visible and item.OVXVersionRestricted and not item.value); item:Set(true); assert(not item.value) end
assert(not cursor.OVXRow.Visible and cursor.value and not notifyTest.OVXRow.Visible and hudDrag.value and not hudDrag.OVXRow.Visible)
Library:OVXSelectVersion('V2'); assert(cursor.OVXRow.Visible and notifyTest.OVXRow.Visible and unclassified.OVXRow.Visible and silent.OVXRow.Visible and hudDrag.OVXRow.Visible and not advanced.OVXRow.Visible and not espCurve.OVXRow.Visible and not resolveSit.OVXRow.Visible)
unclassified:Set(true); silent:Set(true); assert(unclassified.value and silent.value)
Library:OVXSelectVersion('V3'); assert(advanced.OVXRow.Visible and espCurve.OVXRow.Visible and resolveSit.OVXRow.Visible and not resolveSit.OVXVersionRestricted); advanced:Set(true); resolveSit:Set(true); assert(advanced.value and resolveSit.value)
Library:OVXSelectVersion('V1'); assert(not advanced.value and not resolveSit.value and silent.value and not unclassified.value and byFlag.esp.value and hudDrag.value and not hudDrag.OVXRow.Visible)
''')

run('muzzle effects share a camera snapshot with bounded staleness', '''
local state={}; local count=0; local a={GetDescendants=function() count+=1; return {count} end}; local b={GetDescendants=function() count+=1; return {count} end}
''', fragment('-- Both muzzle features inspect the same camera tree.', '-- Suppress matching viewmodel'), '''
assert(state.getMuzzleSnapshot(a,1)[1]==1); assert(state.getMuzzleSnapshot(a,1.01)[1]==1 and count==1)
assert(state.getMuzzleSnapshot(a,1.1)[1]==2 and count==2); assert(state.getMuzzleSnapshot(b,1.11)[1]==3 and count==3)
assert(state.getMuzzleSnapshot(a,0)[1]==4 and count==4)
''')

run('Pin.Reta muzzle tint scopes camera effects and restores saved properties', '''
local now=1; local os={clock=function() return now end}; local objects={}
local camera={GetDescendants=function() return objects end}; local Workspace={CurrentCamera=camera}
local state={muzzleSnapshot={}}; function state.getMuzzleSnapshot(cam) return cam:GetDescendants() end
local callbacks={}; local heartbeat={}; local RunService={Heartbeat=heartbeat}
local Library={Connection=function(_,signal,fn) signal.callback=fn end}
local deltaVisuals={Toggle=function(_,o) callbacks[o.Flag]=o.Callback end,Label=function() return {ColorPicker=function(_,o) callbacks[o.Flag]=o.Callback end} end}
local Color3={fromRGB=function(r,g,b) return {r=r,g=g,b=b} end}; local ColorSequence={new=function(color) return {color=color} end}
local function item(name,class,color,parent)
 local o={Name=name,Class=class,Color=color,Parent=parent or {Name='Camera'}}
 function o:IsA(kind) return self.Class==kind end
 return o
end
local lightColor={source='light'}; local emitterColor={source='emitter'}; local partColor={source='part'}; local otherColor={source='other'}
local light=item('MuzzleFlashLight','Light',lightColor); light.Brightness,light.Range=3,8
local emitter=item('MuzzleSmoke','ParticleEmitter',emitterColor)
local part=item('MuzzlePart','BasePart',partColor)
local other=item('RoomLight','Light',otherColor); other.Brightness,other.Range=1,2
local characterEffect=item('MuzzleFlash','ParticleEmitter',{source='character'},{Name='Character'})
objects={light,emitter,part,other}
''', fragment('-- Pin.Reta custom muzzle tint.', "-- Backtrack's local GUI removals, restricted"), '''
local heartbeatFn=heartbeat.callback; local custom={r=40,g=80,b=120}
assert(callbacks.vm_muzzle_color_enabled and callbacks.vm_muzzle_color)
callbacks.vm_muzzle_color_enabled(true); callbacks.vm_muzzle_color(custom); heartbeatFn()
assert(light.Color==custom and light.Brightness==25 and light.Range==25)
assert(emitter.Color.color==custom and part.Color==custom and other.Color==otherColor and characterEffect.Color.source=='character')
now+=0.11; local updated={r=10,g=20,b=30}; callbacks.vm_muzzle_color(updated); heartbeatFn()
assert(light.Color==updated and emitter.Color.color==updated)
callbacks.vm_muzzle_color_enabled(false)
assert(light.Color==lightColor and light.Brightness==3 and light.Range==8 and emitter.Color==emitterColor and part.Color==partColor)
''')

run('Tomboy selected sound previews honor tier and replace prior preview', '''
local callbacks={}; local hitFeedback={Button=function(_,o) callbacks[o.Name]=o.Callback; return {} end}
local created={}; local Instance={new=function() local s={destroyed=false}; function s:Destroy() self.destroyed=true end; function s:Play() self.played=true end; table.insert(created,s); return s end}
local state={hitsoundName='moan',hitsoundVolume=0.5}; local hitSounds={moan='hit'}; local gunAudio={name='oof',replacementVolume=0.7,replacementPitch=1.2}; local gunAudioIds={oof='gun'}
local Library={OVXVersion='V1',UI={ScreenGUI={Destroying={}}},Connection=function(_,_,cb) callbacks.cleanup=cb end}; local game={GetService=function() return {} end}; local Debris={AddItem=function() end}
''', fragment('-- Tomboy offers explicit tests', '-- Pin.Reta client-only skin inventory'), '''
callbacks['Test selected hit sound'](); assert(#created==0)
Library.OVXVersion='V2'; callbacks['Test selected hit sound'](); assert(#created==1 and created[1].SoundId=='hit' and created[1].Volume==0.5 and created[1].TimePosition==2)
callbacks['Test selected gun sound'](); assert(created[1].destroyed and created[2].SoundId=='gun' and created[2].PlaybackSpeed==1.2)
callbacks.cleanup(); assert(created[2].destroyed)
''')

run('feature version fixes manipulation distance and invalidates origins', """
local manipulation={method='V1',distance=5,origin='old',lastTarget='enemy',cursor=9,lastScan=5}; local bulletHook={origin='old',aimOriginMode='V1'}; local instantHitHook={origin='old'}; local Library={}; local targetingSection={Label=function() end}
""", fragment('-- The active feature version owns both method and fixed search distance.', 'targetingSection:Toggle({Name = "Trigger on manipulated target"'), """
Library.OVXApplyManipulationVersion('V1'); assert(manipulation.distance==5 and not manipulation.origin and not manipulation.lastTarget)
Library.OVXApplyManipulationVersion('V2'); assert(manipulation.method=='V2' and manipulation.distance==15 and not bulletHook.origin and bulletHook.aimOriginMode=='V2' and not instantHitHook.origin)
Library.OVXApplyManipulationVersion('V3'); assert(manipulation.method=='V3' and manipulation.distance==50)
manipulation.origin='fresh'; Library.OVXApplyManipulationVersion('V3'); assert(manipulation.origin=='fresh')
Library.OVXApplyManipulationVersion('V1'); assert(manipulation.distance==5 and not manipulation.origin)
""")

run('underground timeout stops pulses and rearms on release', '''
local clock=0; local os={clock=function() return clock end}; local control={}; local heartbeat
local movement={Toggle=function(_,o) control[o.Flag]=o.Callback end,Slider=function(_,o) control[o.Flag]=o.Callback; if o.Default then o.Callback(o.Default) end end,Dropdown=function(_,o) control[o.Flag]=o.Callback; if o.Default then o.Callback(o.Default) end end,Label=function() return {} end}
local vec={}; local Vector3={zero={X=0,Y=0,Z=0},new=function(x,y,z) return {X=x,Y=y,Z=z} end}
local frame={}; frame.__mul=function(a,b) return setmetatable({value=a.value+b.y},frame) end
local function cf(v) return setmetatable({value=v},frame) end
local CFrame={new=function(_,y) return {y=y} end}
local char={Parent=true,pivot=cf(100),pivotCalls=0}; local root={Parent=char,_CFrame=cf(100),AssemblyLinearVelocity=Vector3.new(1,2,3)}; local hum={Parent=char,Health=100,Sit=false,StateCalls=0}
function hum:ChangeState(value) self.State=value; self.StateCalls+=1 end
setmetatable(root,{__index=function(self,key) if key=='CFrame' then return rawget(self,'_CFrame') end end,__newindex=function(self,key,value) if key=='CFrame' then rawset(self,'_CFrame',value); char.pivot=value else rawset(self,key,value) end end})
function char:FindFirstChild(n) if n=='HumanoidRootPart' then return root end end
function char:FindFirstChildOfClass(n) if n=='Humanoid' then return hum end end
function char:GetPivot() return self.pivot end
function char:PivotTo(pivot) if self.failPivotRestore and pivot.value==100 then error('mock PivotTo restore failure') end; self.pivot=pivot; root.CFrame=pivot; self.pivotCalls+=1 end
local Client={Character=char}; local state={}; local manipulation={}; local tpKill={}; local held=false
local Enum={KeyCode={X='X'},HumanoidStateType={Running='Running'}}; local UserInputService={GetFocusedTextBox=function() return nil end,IsKeyDown=function() return held end}
local RunService={Heartbeat={}}; local Library={OVXVersion='V2',Connection=function(_,_,fn) heartbeat=fn end}
''', fragment("-- Backtrack's Sit on Resolve is an opt-in local Humanoid state override.", '-- Backtrack peek pulses,'), '''
control.ug_resolver(true); held=true; heartbeat(); assert(root.CFrame.value==70 and not hum.Sit)
clock=0.11; heartbeat(); assert(root.CFrame.value==100); clock=0.13; heartbeat(); assert(root.CFrame.value==70)
control.ug_resolver(false); assert(root.CFrame.value==100 and not hum.Sit)
control.resolve_sit(true); control.ug_resolver(true); clock=0.5; heartbeat(); assert(root.CFrame.value==70 and hum.Sit)
clock=0.61; heartbeat(); assert(root.CFrame.value==100 and hum.Sit); control.ug_resolver(false); assert(not hum.Sit)
hum.Sit=true; control.ug_resolver(true); clock=0.8; heartbeat(); assert(hum.Sit); hum.Sit=false; control.resolve_sit(false); assert(not hum.Sit); control.ug_resolver(false)
control.ug_alternate_depth(true); control.resolver_running_state(true); control.ug_resolver(true); held=true; clock=0.95; heartbeat()
assert(root.CFrame.value==70 and hum.StateCalls==0); control.ug_resolver(false); assert(root.CFrame.value==100)
control.ug_alternate_depth(false); control.resolver_running_state(false)
control.ug_limit_enabled(true); control.ug_limit_timeout(0.3); control.ug_resolver(true)
clock=1; heartbeat(); clock=1.13; heartbeat(); clock=1.26; heartbeat(); assert(root.CFrame.value==70)
clock=1.31; heartbeat(); assert(root.CFrame.value==100 and underground.timedOut)
clock=1.5; heartbeat(); assert(root.CFrame.value==100)
held=false; heartbeat(); assert(not underground.timedOut); held=true; clock=2; heartbeat(); assert(root.CFrame.value==70)
control.ug_resolver(false); assert(root.CFrame.value==100)
control.ug_method('PivotTo'); control.ug_resolver(true); held=true; clock=3; heartbeat(); assert(root.CFrame.value==70 and char.pivotCalls==0)
clock=3.11; heartbeat(); assert(root.CFrame.value==100 and char.pivotCalls==0); control.ug_resolver(false)
Library.OVXVersion='V3'; control.ug_resolver(true); held=true; clock=4; heartbeat(); assert(root.CFrame.value==70 and char.pivotCalls==1 and char.pivot.value==70)
clock=4.11; heartbeat(); assert(root.CFrame.value==100 and char.pivot.value==100 and char.pivotCalls==2)
control.ug_resolver(false); assert(root.CFrame.value==100)
char.failPivotRestore=true; control.ug_resolver(true); held=true; clock=5; heartbeat(); assert(root.CFrame.value==70 and char.pivotCalls==3)
clock=5.11; heartbeat(); assert(root.CFrame.value==100 and char.pivot.value==100 and underground.root==nil and char.pivotCalls==3)
char.failPivotRestore=false; control.ug_resolver(false); assert(root.CFrame.value==100)
control.ug_alternate_depth(true); control.resolver_running_state(true); control.ug_resolver(true); held=true; clock=6; heartbeat()
assert(root.CFrame.value==60 and hum.State=='Running' and hum.StateCalls==1)
clock=6.11; heartbeat(); assert(root.CFrame.value==100)
clock=6.13; heartbeat(); assert(root.CFrame.value==70 and hum.StateCalls==2)
control.ug_resolver(false); assert(root.CFrame.value==100)
control.ug_alternate_depth(false); control.resolver_running_state(false)
''')

run('underground method selector is hidden until V3', '''
local method={OVXFlag='ug_method',OVXRow={Visible=true},ConfigType='dropdown'}
local Library={OVXControls={method}}
local state={featureHotkeys={byFlag={}}}
''', fragment('-- Feature tiers share the integrated payload.', '-- Switch tiers without restarting'), '''
Library:OVXSelectVersion('V1'); assert(method.OVXVersionHidden and not method.OVXRow.Visible)
Library:OVXSelectVersion('V2'); assert(method.OVXVersionHidden and not method.OVXRow.Visible)
Library:OVXSelectVersion('V3'); assert(not method.OVXVersionHidden and method.OVXRow.Visible)
''')

run('UI management is V2-visible and preserves enabled V1 defaults', '''
local management={OVXFlag='ui_management',OVXRow={Visible=true},ConfigType='toggle',OVXDefault=true,value=true}
function management:Get() return self.value end
function management:Set(value) if value and self.OVXVersionRestricted then return end; self.value=value end
local Library={OVXControls={management}}
local state={featureHotkeys={byFlag={}}}
''', fragment('-- Feature tiers share the integrated payload.', '-- Switch tiers without restarting'), '''
Library:OVXSelectVersion('V1'); assert(not management.OVXRow.Visible and management.value and not management.OVXVersionRestricted)
Library:OVXSelectVersion('V2'); assert(management.OVXRow.Visible and management.value)
management:Set(false); Library:OVXSelectVersion('V1'); assert(not management.OVXRow.Visible and not management.OVXVersionRestricted and not management.value)
Library:OVXSelectVersion('V2'); assert(management.OVXRow.Visible and not management.value)
''')

run('UI management setter cancels resize and toggles main-window dragging', '''
local UserInputService={MouseIconEnabled=false}
local Library={OVXUIManagementEnabled=true,OVXUIManagementEpoch=0,UI={Resizing=true,MainUI={Draggable=true}}}
''', fragment('    function Library:OVXSetUIManagementEnabled(enabled)', '    Library.__index = Library'), '''
Library:OVXSetUIManagementEnabled(false); assert(not Library.OVXUIManagementEnabled and Library.OVXUIManagementEpoch==1 and not Library.UI.Resizing and not Library.UI.MainUI.Draggable and UserInputService.MouseIconEnabled)
Library:OVXSetUIManagementEnabled(false); assert(Library.OVXUIManagementEpoch==1)
Library:OVXSetUIManagementEnabled(true); assert(Library.OVXUIManagementEnabled and Library.OVXUIManagementEpoch==2 and Library.UI.MainUI.Draggable)
''')

run('UI management gates resizing and stops an active resize', '''
local mouse={X=100,Y=100}
local function vec(x,y) return setmetatable({X=x,Y=y},{__sub=function(a,b) return vec(a.X-b.X,a.Y-b.Y) end}) end
local UserInputService={MouseIconEnabled=true,GetMouseLocation=function() return vec(mouse.X,mouse.Y) end,InputEnded={}}
local RunService={PreRender={}}; local Enum={UserInputType={MouseButton1='down'}}
local UDim2={new=function(xs,xo,ys,yo) return {X={Scale=xs,Offset=xo},Y={Scale=ys,Offset=yo}} end}
local Library={OVXUIManagementEnabled=false,UI={Resizing=false}}
function Library:Connection(signal,fn) signal.fn=fn; return {Disconnect=function() end} end
local object={Size=UDim2.new(0,500,0,400),Parent={AbsoluteSize={X=1200,Y=900}}}
local drag={MouseEnter={},MouseLeave={},InputBegan={}}
''', fragment('    function Library:Resizable(', '    function Library:OVXSetUIManagementEnabled(') + fragment('    function Library:OVXSetUIManagementEnabled(', '    Library.__index = Library'), '''
Library:Resizable(object,drag,UDim2.new(0,400,0,300),UDim2.new(0,1000,0,800),nil,false,false)
drag.InputBegan.fn({UserInputType='down'}); RunService.PreRender.fn(); assert(object.Size.X.Offset==500 and object.Size.Y.Offset==400 and not Library.UI.Resizing)
Library.OVXUIManagementEnabled=true; mouse={X=100,Y=100}; drag.InputBegan.fn({UserInputType='down'}); mouse={X=140,Y=150}; RunService.PreRender.fn()
assert(object.Size.X.Offset==540 and object.Size.Y.Offset==450 and Library.UI.Resizing)
Library:OVXSetUIManagementEnabled(false); Library:OVXSetUIManagementEnabled(true); RunService.PreRender.fn()
assert(not Library.UI.Resizing and UserInputService.MouseIconEnabled)
mouse={X=500,Y=500}; RunService.PreRender.fn(); assert(object.Size.X.Offset==540 and object.Size.Y.Offset==450)
''')

run('section drag and resize cancel under UI management', '''
local Library={OVXUIManagementEnabled=false,OVXUIManagementEpoch=0,Theme={Default={Accent='purple'}}}
local Title={MouseButton1Down={}}; local Section={Left={Order=1},Right={Order=1}}
local SectionOutline={}; local Options={ParentOptions={{},{}}}; local Tab={SubSectionEnabled=false,DropdownSectionEnabled=false}
local Left,Right={},{}; local Color3={fromRGB=function(...) return {...} end}; local Enum={UserInputType={MouseMovement='move'}}
local UserInputService={InputChanged={}}
function Library:Connection(signal,fn) signal.fn=fn; return {Disconnect=function(self) self.disconnected=true end} end
function Library:SectionDragging() error('disabled section movement must not inspect drop targets') end
''', fragment('                    do -- Dragging', '                    do -- Resizing'), '''
Title.MouseButton1Down.fn(); assert(UserInputService.InputChanged.fn==nil)
Library.OVXUIManagementEnabled=true; Title.MouseButton1Down.fn(); local active=assert(UserInputService.InputChanged.fn)
Library.OVXUIManagementEnabled=false; Library.OVXUIManagementEpoch=1; Library.OVXUIManagementEnabled=true; Library.OVXUIManagementEpoch=2; active({UserInputType='move',Position={Y=20}})
assert(Section.DragConnection==nil and Title.TextColor3[1]==198)
''')

run('section resize grip obeys UI management and cancels an active resize', '''
local Library={OVXUIManagementEnabled=true,OVXUIManagementEpoch=0,Theme={Default={Accent='purple'}},UI={TweenSpeed=0.1}}
local function signal() return {} end
function Library:Connection(signal,fn) signal.fn=fn; return {Disconnect=function() end} end
local ResizableButton_6={MouseButton2Click=signal(),MouseButton1Down=signal(),InputBegan=signal()}
local Section={ManualSize=false,Hovering=false,CalculateButton=function(self) self.calculated=true end}
local SectionOutline={Size={X={Scale=1,Offset=300},Y={Scale=0,Offset=200}},AbsoluteSize={Y=200}}
local SectionInline={BackgroundColor3='base'}; local UserInputService={InputBegan=signal(),InputChanged=signal(),InputEnded=signal()}
local Enum={UserInputType={MouseButton1='down',MouseMovement='move'}}; local Color3={fromRGB=function(...) return {...} end}
local UDim2={new=function(xs,xo,ys,yo) return {X={Scale=xs,Offset=xo},Y={Scale=ys,Offset=yo}} end}
''', fragment('                    do -- Resizing', '                    --\n                    Library:Connection(UserInputService.InputEnded, function(Input)'), '''
ResizableButton_6.InputBegan.fn({UserInputType='down',Position={Y=100}}); assert(Section.ManualSize)
Library.OVXUIManagementEnabled=false; Library.OVXUIManagementEpoch=1; Library.OVXUIManagementEnabled=true; Library.OVXUIManagementEpoch=2; UserInputService.InputChanged.fn({UserInputType='move',Position={Y=140}})
assert(SectionOutline.Size.Y.Offset==200)
Section.ManualSize=false; Library.OVXUIManagementEnabled=false; ResizableButton_6.InputBegan.fn({UserInputType='down',Position={Y=100}}); assert(not Section.ManualSize)
ResizableButton_6.MouseButton2Click.fn(); assert(not Section.calculated)
local oldColor=ResizableButton_6.ImageColor3; ResizableButton_6.MouseButton1Down.fn(); assert(ResizableButton_6.ImageColor3==oldColor)
''')

run('inventory refresh supports Backtrack interval while retaining legacy default', '''
local state={}; local option; local inventorySection={Slider=function(_,o) option=o; o.Callback(o.Default) end}
''', fragment('inventorySection:Slider({Name = "Refresh (ms)"', 'inventorySection:Label({Message = "Only replicated inventory'), '''
assert(option.Min==20 and option.Max==5000 and option.Default==500 and state.inventoryDelay==0.5)
option.Callback(5000); assert(state.inventoryDelay==5)
option.Callback(50); assert(state.inventoryDelay==0.05)
''')

run('confirmed world hitmarkers are bounded reusable projected and cleaned up', '''
local vec={}; vec.__add=function(a,b) return setmetatable({X=a.X+b.X,Y=a.Y+b.Y},vec) end
local Vector2={new=function(x,y) return setmetatable({X=x,Y=y},vec) end}; local controls={}
local feedback={marker=true,markerDuration=1,markerStyle='Cross',markerSize=1,markerColor='white',markerOutline=true,markerOutlineColor='black',markerOutlineOpacity=0.5}
function feedback.markerSegments() return {{-1,-1,1,1}},10 end
local drawingSupported=true; local made={}; local function drawing(_,props) function props:Remove() self.removed=true end; table.insert(made,props); return props end
local hitFeedback={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Label=function() end}
''', fragment('-- Backtrack displays independent hit-position markers.', '\nhitFeedback:Toggle({Name = "Hitmarker outline"'), '''
feedback.addWorldMarker('first',0); assert(#made==0)
controls.hitmarker_world_multi(true); feedback.addWorldMarker('first',1); feedback.addWorldMarker('second',1.1); assert(#made==32 and #feedback.worldMarkers==2)
local camera={WorldToViewportPoint=function(_,position) return {X=position=='first' and 100 or 200,Y=40,Z=1},true end}
feedback.updateWorldMarkers(camera,1.15); local a,b=feedback.worldMarkers[1],feedback.worldMarkers[2]
assert(a.lines[1].Visible and b.lines[1].Visible and a.lines[1].From.X==90 and b.lines[1].From.X==190 and a.lines[1].Transparency==1)
feedback.updateWorldMarkers(camera,2.1); assert(math.abs(a.lines[1].Transparency-0.5)<0.0001 and math.abs(a.outlines[1].Transparency-0.25)<0.0001)
feedback.updateWorldMarkers(nil,2.11); assert(not a.lines[1].Visible)
for i=1,6 do feedback.addWorldMarker('more',3+i) end; assert(#feedback.worldMarkers==6 and #made==96)
controls.hitmarker_world_multi(false); assert(#feedback.worldMarkers==0); for _,o in ipairs(made) do assert(o.removed) end
controls.hitmarker_world_multi(true); feedback.addWorldMarker('new',10); feedback.marker=false; feedback.updateWorldMarkers(camera,10); assert(#feedback.worldMarkers==0)
''')

run('gradient opacity controls update shared box and fill settings', '''
local state={}; local controls={}; local visual={Toggle=function(_,o) controls[o.Flag]=o.Callback end,Slider=function(_,o) controls[o.Flag]=o.Callback; o.Callback(o.Default) end}
''', fragment('    -- Shared by player and NPC overlays, matching the existing gradient colors.', '    state.espBoxGlowColor ='), '''
assert(not state.boxGradientOpacity.enabled and not state.fillGradientOpacity.enabled and state.boxGradientOpacity.top==1 and state.fillGradientOpacity.bottom==1)
controls.esp_box_gradient_opacity_enabled(true); controls.esp_box_gradient_opacity_top(20); controls.esp_box_gradient_opacity_bottom(80)
controls.esp_fill_gradient_opacity_enabled(true); controls.esp_fill_gradient_opacity_top(70); controls.esp_fill_gradient_opacity_bottom(10)
assert(state.boxGradientOpacity.enabled and state.boxGradientOpacity.top==0.2 and state.boxGradientOpacity.bottom==0.8)
assert(state.fillGradientOpacity.enabled and state.fillGradientOpacity.top==0.7 and state.fillGradientOpacity.bottom==0.1)
controls.esp_box_gradient_opacity_enabled(false); assert(not state.boxGradientOpacity.enabled and state.boxGradientOpacity.top==0.2)
''')

run('R6 and R15 player and NPC skeletons reuse and hide old lines', '''
local state={espStyles={skeleton={opacity=0.6}},espColor=function() return 'playerColor' end}; local Vector2={new=function(x,y) return {X=x,Y=y} end}; local made={}
local function drawing(_,o) table.insert(made,o); return o end
local function part(name) return {Name=name,Position={name=name},IsA=function(_,c) return c=='BasePart' end} end
local function rig(names) local parts={}; for _,n in ipairs(names) do parts[n]=part(n) end; return {parts=parts,FindFirstChild=function(_,n) return parts[n] end} end
local r6=rig({'Head','Torso','Left Arm','Right Arm','Left Leg','Right Leg'})
local r15=rig({'Head','UpperTorso','LowerTorso','LeftUpperArm','LeftLowerArm','LeftHand','RightUpperArm','RightLowerArm','RightHand','LeftUpperLeg','LeftLowerLeg','LeftFoot','RightUpperLeg','RightLowerLeg','RightFoot'})
local camera={WorldToViewportPoint=function(_,pos) return {X=#pos.name,Y=2,Z=1},true end}; local shapes={lines={}}
''', fragment('local skeletonLinks = {', 'local function removeShapes(player)') + '\n' + fragment('function state.renderSkeleton(', '-- Pin.Reta\'s health glow'), '''
for _,color in ipairs({'playerColor','npcColor'}) do
 state.renderSkeleton(shapes,r15,camera,true,color); assert(#shapes.lines==14 and shapes.lines[14].Visible and shapes.lines[1].Color==color and shapes.lines[1].Transparency==0.6)
 state.renderSkeleton(shapes,r6,camera,true,color); assert(#shapes.lines==14 and shapes.lines[5].Visible and not shapes.lines[6].Visible and shapes.lines[1].Color==color)
 r6.parts['Left Arm']=nil; state.renderSkeleton(shapes,r6,camera,true,color); assert(not shapes.lines[2].Visible and shapes.lines[3].Visible); r6.parts['Left Arm']=part('Left Arm')
end
assert(#made==14); state.renderSkeleton(shapes,r6,camera,false,nil); for _,line in ipairs(shapes.lines) do assert(not line.Visible) end
''')

run('skeleton preview resolves R6 and R15 for player and NPC', '''
local state={espStyles={skeleton={opacity=0.7}}}; local registered={}; local function register(id,_,fn) registered[id]=fn end
local vec={}; vec.__sub=function(a,b) return setmetatable({X=a.X-b.X,Y=a.Y-b.Y,Magnitude=10},vec) end
local Vector2={new=function(x,y) return setmetatable({X=x,Y=y},vec) end}; local UDim2={fromOffset=function(x,y) return {x,y} end}
local preview={project=function(p) return Vector2.new(p.x,p.y) end}; local function colorFor(ctx) return ctx.botColor or 'player' end; local function opacityFor(ctx,_,fallback) return ctx.botColor and 0.4 or fallback end
local function rig(names) local parts={}; for i,n in ipairs(names) do parts[n]={Position={x=i,y=i},IsA=function(_,c) return c=='BasePart' end} end; return {FindFirstChild=function(_,n) return parts[n] end} end
local r6=rig({'Head','Torso','Left Arm','Right Arm','Left Leg','Right Leg'}); local r15=rig({'Head','UpperTorso','LowerTorso','LeftUpperArm','LeftLowerArm','LeftHand','RightUpperArm','RightLowerArm','RightHand','LeftUpperLeg','LeftLowerLeg','LeftFoot','RightUpperLeg','RightLowerLeg','RightFoot'})
local objects={}; local ctx={clone=r6,botColor='npc',object=function(k) objects[k]=objects[k] or {}; return objects[k] end}
''', fragment('local skeletonLinks = {', 'local function removeShapes(player)') + '\n' + fragment('    register("skeleton", "Skeleton"', '    function preview:Destroy()'), '''
registered.skeleton(ctx,{espSkeleton=true}); assert(objects['1'].Visible and objects['5'].Visible and objects['5'].BackgroundColor3=='npc' and math.abs(objects['5'].BackgroundTransparency-0.6)<0.0001 and not objects['6'])
ctx.clone=r15; ctx.botColor=nil; registered.skeleton(ctx,{espSkeleton=true}); assert(objects['14'].Visible and objects['14'].BackgroundColor3=='player' and math.abs(objects['14'].BackgroundTransparency-0.3)<0.0001)
''')

run('Backtrack session data fields and missing replication', r"""
local state={}; local controls={}; local section={}
function section:Toggle(o) controls[o.Flag]=o.Callback end
function section:MultiBox(o) controls[o.Flag]=o.Callback end
function section:Label() end
local Misc={Section=function() return section end}
local panel,header,text={},{},{}; local function createHudPanel() return panel,header,text end
local UDim2={fromOffset=function(x,y) return {x,y} end}
local function obj(children,attrs,cls,value)
 local o={children=children or {},attrs=attrs or {},cls=cls,Value=value}
 function o:FindFirstChild(k) return self.children[k] end
 function o:GetAttribute(k) return self.attrs[k] end
 function o:IsA(k) return self.cls==k end
 return o
end
local stats=obj(nil,{K_PVP=8,D_PVP=2}); local data=obj({Status=obj({Journey=obj({Statistics=stats})})})
local ReplicatedStorage=obj({Players=obj({Me=data})}); local Client={Name='Me'}
local Lighting=obj({WeatherStatus=obj({MinutesAfterMidnight=obj(nil,nil,'NumberValue',90.5)},{Weather='Rain'})})
local Players={MaxPlayers=40,GetPlayers=function() return {1,2} end}; local RunService={Heartbeat={}}
local callback; local Library={Connection=function(_,_,fn) callback=fn end}; local os={clock=function() return 10 end}; local warn=function(e) error(e) end
""", fragment("-- Backtrack's session-data panel adapted", "-- Backtrack's look indicator uses a horizontal dot product"), r"""
controls.session_fields({'Player count','Server time','Weather','K/D','Kills','Deaths'}); controls.session_data(true)
assert(panel.Visible and text.Text:find('Player count: 2/40',1,true) and text.Text:find('Server time: 01:30:30',1,true) and text.Text:find('K/D: 4.00',1,true))
ReplicatedStorage.children={}; Lighting.children={}; state.sessionData.last=-math.huge; callback()
assert(text.Text:find('Kills: --',1,true) and text.Text:find('Weather: --',1,true))
controls.session_data(false); assert(not panel.Visible)
assert(state.sessionData.timeText(-1)=='--' and state.sessionData.timeText(1440)=='00:00:00')
""")

run('ESP update interval retains default and supports high refresh', """
local state={}; local selected; local visual={Slider=function(_,options) selected=options end}
""", fragment('visual:Slider({Name = "Update interval (ms)"', '\nvisual:Dropdown({Name = "Box sizing"'), """
assert(selected.Flag=='esp_interval' and selected.Min==4.1 and selected.Max==500 and selected.Default==50)
selected.Callback(selected.Min); assert(math.abs(state.refresh-0.0041)<0.000001)
selected.Callback(selected.Default); assert(state.refresh==0.05)
""")

run('preview R6 entity root fallback', """
local preview={kind='NPC'}; local torso={}; local hum={RigType='R6'}
local model={Name='Bot',Parent=true,PrimaryPart=nil}
function model:FindFirstChild(n) if n=='Torso' then return torso end end
function model:FindFirstChildOfClass(n) if n=='Humanoid' then return hum end end
local state={botEsp={entries={[model]={}}}}
""", fragment('    function preview.entity()', '    function preview.settings(entity)'), """
local entity=preview.entity(); assert(entity.RootPart==torso and entity.EntityType=='NPC' and entity.RigType=='R6')
preview.kind='Custom'; preview.customModel=model; preview.customType='Player'; entity=preview.entity(); assert(entity.RootPart==torso and entity.EntityType=='Player')
""")

run('replicated-position visualizer is V3-only and disables on downgrade', '''
local enabled=false
local marker={OVXFlag='server_position_visualizer',OVXRow={Visible=true},ConfigType='toggle',OVXDefault=false}
function marker:Get() return enabled end
function marker:Set(value) if value and self.OVXVersionRestricted then return end; enabled=value; if self.Callback then self.Callback(value) end end
local state={featureHotkeys={byFlag={}}}; local Library={OVXControls={marker}}
''', fragment('-- Feature tiers share the integrated payload.', '-- Switch tiers without restarting'), '''
Library:OVXSelectVersion('V1'); assert(marker.OVXVersionHidden and not marker.OVXRow.Visible and not enabled)
Library:OVXSelectVersion('V2'); assert(marker.OVXVersionHidden and not marker.OVXRow.Visible and not enabled)
Library:OVXSelectVersion('V3'); assert(not marker.OVXVersionHidden and marker.OVXRow.Visible)
marker:Set(true); enabled=true; Library:OVXSelectVersion('V2'); assert(not enabled and not marker.OVXRow.Visible)
''')

# Removal is across every tier and includes hidden hotkeys/runtime paths.
for token in ('Flag = "fly"', 'Flag = "long_jump"', 'Flag = "move_jump_height"', 'Flag = "move_gravity"', 'state.fly', 'state.longJump', 'feature_key_fly', 'runtime.property(humanoid, "JumpHeight"', 'runtime.property(Workspace, "Gravity"'):
    assert token not in SOURCE, token
assert 'Flag = "freecam"' in SOURCE and 'Flag = "move_speed"' in SOURCE
print('PASS long jump, gravity and character fly removed; bunnyhop retained')

run('Pin.Reta bunnyhop activation, cooldown and alternate key', """
local state={}; local now=0; local os={clock=function() return now end}; local controls={}
local movement={Toggle=function(_,o) controls[o.Flag]=o.Callback end, Slider=function(_,o) controls[o.Flag]=o.Callback end, Dropdown=function(_,o) controls[o.Flag]=o.Callback end, Label=function() end}
local Enum={KeyCode={Space='space',Q='q'},HumanoidStateType={Freefall='air'}}
local pressed={}; local focused=false; local UserInputService={GetFocusedTextBox=function() return focused and {} or nil end,IsKeyDown=function(_,k) return pressed[k] end}
local root={}; local hum={Health=100,GetState=function() return 'ground' end}; local character={FindFirstChild=function(_,n) return n=='HumanoidRootPart' and root or nil end,FindFirstChildOfClass=function() return hum end}; local Client={Character=character}
local Vector3={new=function(x,y,z) return {X=x,Y=y,Z=z} end}; local callback; local RunService={Heartbeat={}}; local Library={Connection=function(_,_,f) callback=f end}
""", fragment('-- Pin.Reta-style bunnyhop restored by request.', '-- Backtrack movement properties:'), """
local hop=state.bunnyHop; pressed.space=true; now=1; callback(); assert(root.AssemblyLinearVelocity==nil)
controls.bunnyhop(true); callback(); assert(root.AssemblyLinearVelocity.Y==22 and hop.last==1)
controls.bunnyhop_power(17); now=1.4; callback(); assert(root.AssemblyLinearVelocity.Y==22)
now=1.5; callback(); assert(root.AssemblyLinearVelocity.Y==17 and root.AssemblyLinearVelocity.X==0)
focused=true; now=2; callback(); assert(hop.last==1.5); focused=false; hum.GetState=function() return 'air' end; callback(); assert(hop.last==1.5)
hum.GetState=function() return 'ground' end; controls.bunnyhop_custom_key('Q'); controls.bunnyhop_custom_enabled(true); callback(); assert(hop.last==1.5); pressed.q=true; callback(); assert(hop.last==2)
controls.bunnyhop(false); now=3; callback(); assert(hop.last==2); controls.bunnyhop(true); hum.Health=0; callback(); assert(hop.last==2)
controls.bunnyhop_custom_enabled(false); hum.Health=100; pressed.q=false; callback(); assert(hop.last==3)
""")
