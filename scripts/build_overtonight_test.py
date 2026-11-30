"""Build a standalone opt-in UI migration test from the current Delta script."""
from pathlib import Path
import os

root = Path(__file__).resolve().parents[1]
source = (root / 'gamesense_combined.lua').read_text()
ui = (root / 'ui/overtonight_v2.lua').read_text()
bridge = (root / 'ui/compat.lua').read_text()

def once(old, new):
    global source
    assert source.count(old) == 1, f'expected one occurrence: {old[:100]}'
    source = source.replace(old, new, 1)

once('if Input.KeyCode == Library.UI.CloseBind then\n                    Window.Visible',
     'if not Library.NewUI and Input.KeyCode == Library.UI.CloseBind then\n                    Window.Visible')
once('Building OV-X interface...', 'Building OverTonight interface...')
setup = '''local Window
-- The legacy core remains as a compatibility host for HUDs and cleanup, but
-- the visible menu and controls use the supplied OverTonight UI.
do
    local legacyWindow = Library:Window({Name = "Overtonight", CloseBind = Enum.KeyCode.Insert})
    Library.UI.MainUI.Visible = false
    local native = (function()\n'''+ui+'''\nend)()
    local createBridge = (function()\n'''+bridge+'''\nend)()
    Library.NewUI = native
    native.PanicKey = "" -- avoid hiding the GUI without updating game input state
    local window = native:Window({Title = "OverTonight"})
    native.WindowControl = window
    window.SetSize(760, 600)
    local oldToggle = window.Toggle
    function window:Toggle()
        oldToggle(self)
        Library.UI.Faded = not native._menuOpen
    end
    Library.UI.Faded = false
    local oldColor = Library.UpdateColor
    function Library:UpdateColor(name, color)
        oldColor(self, name, color)
        if name == "Accent" then native:SetAccent(color) end
    end
    Library:UpdateColor("Accent", native.T.Accent)
    Window = createBridge(native, Library).window(window)
end'''
once('local Window = Library:Window({Name = "OV-X", CloseBind = Enum.KeyCode.Insert})',setup)
# Existing hotkeys keep their flags; register remaining toggle controls after
# construction so each toggle has its own inline binding, unbound by default.
old_registration = """    for _, spec in ipairs(actions) do
        local entry = {label = spec[1], flag = spec[2], key = "None", mode = "Toggle"}
        table.insert(binds.entries, entry)
        section:Dropdown({Name = spec[1] .. " key", Flag = "feature_key_" .. entry.flag, Content = choices, Default = "None", Callback = function(v) binds.releaseAll(); entry.key = v; binds.indexDirty = true end})
        section:Dropdown({Name = spec[1] .. " key mode", Flag = "feature_key_mode_" .. entry.flag, Content = {"Toggle", "Hold", "Always on"}, Default = "Toggle", Callback = function(v) binds.releaseAll(); entry.mode, entry.alwaysFailed = v, false; binds.ensureAlways(entry) end})
    end"""
new_registration = """    binds.byFlag = {}
    function binds.register(label, flag)
        if binds.byFlag[flag] then return end
        local entry = {label = label, flag = flag, key = "None", mode = "Toggle"}
        binds.byFlag[flag] = entry
        table.insert(binds.entries, entry)
        section:Dropdown({Name = label .. " key", Flag = "feature_key_" .. flag, Content = choices, Default = "None", Callback = function(v) binds.releaseAll(); entry.key = v; binds.indexDirty = true end})
        section:Dropdown({Name = label .. " key mode", Flag = "feature_key_mode_" .. flag, Content = {"Toggle", "Hold", "Always on"}, Default = "Toggle", Callback = function(v) binds.releaseAll(); entry.mode, entry.alwaysFailed = v, false; binds.ensureAlways(entry) end})
    end
    for _, spec in ipairs(actions) do binds.register(spec[1], spec[2]) end"""
once(old_registration, new_registration)
once('Library:Init()\ndo local intro = getgenv().__OvertonightIntro;', """Library:Init()
;(function()
    local names = {}
    for flag, control in pairs(Library.Flags) do
        if type(flag) == "string" and type(control) == "table" and control.ConfigType == "toggle" and control.GetName and not state.featureHotkeys.byFlag[flag] then
            table.insert(names, flag)
        end
    end
    table.sort(names)
    for _, flag in ipairs(names) do
        local control = Library.Flags[flag]
        state.featureHotkeys.register(control:GetName(), flag)
    end
end)()
do local intro = getgenv().__OvertonightIntro;""")
once('Unbound by default. Duplicate keys use the first action.',
     'Click a key to bind; right-click to select mode; Escape clears. Duplicate keys use the first action.')
once('Callback = function(key) Library.UI.CloseBind = key end})',
     'Callback = function(key) Library.UI.CloseBind = key; if Library.NewUI then Library.NewUI:SetMenuKey(key.Name) end end})')
once('Library.UI.TweenStyle = v ~= "Original" and Enum.EasingStyle[v] or nil end})',
     'Library.UI.TweenStyle = v ~= "Original" and Enum.EasingStyle[v] or nil; if Library.NewUI then Library.NewUI.TweenStyle = Library.UI.TweenStyle end end})')
once('Library.UI.TweenDirection = v ~= "Original" and Enum.EasingDirection[v] or nil end})',
     'Library.UI.TweenDirection = v ~= "Original" and Enum.EasingDirection[v] or nil; if Library.NewUI then Library.NewUI.TweenDirection = Library.UI.TweenDirection end end})')
once('Library.UI.TweenSpeed = 0.8 - (v - 1) * 0.7 / 149 end})',
     'Library.UI.TweenSpeed = 0.8 - (v - 1) * 0.7 / 149; if Library.NewUI then Library.NewUI.TweenScale = Library.UI.TweenSpeed / (0.8 - 99 * 0.7 / 149) end end})')
controls='''local style = Settings:Section({Name = "Style", Fill = true})
style:Toggle({Name = "Animated menu", Flag = "ui_v2_animated", Default = true, Callback = function(v) Library.NewUI.Animated = v end})
style:Toggle({Name = "Menu glow", Flag = "ui_v2_glow", Callback = function(v) Library.NewUI.GlowOn = v end})
style:Toggle({Name = "Compact menu", Flag = "ui_v2_compact", Callback = function(v) Library.NewUI:SetCompact(v) end})
style:Slider({Name = "Menu scale", Flag = "ui_v2_scale", Min = 70, Max = 130, Default = 100, Ending = "%", Callback = function(v) Library.NewUI.WindowControl:SetScale(v / 100) end})'''
once('local style = Settings:Section({Name = "Style", Fill = true})', controls)
once('    return originalUnload(self)\nend\nLibrary:Connection(UserInputService.InputBegan',
     '    if self.NewUI then self.NewUI:Destroy(); self.NewUI = nil end\n    return originalUnload(self)\nend\nLibrary:Connection(UserInputService.InputBegan')
Path(os.environ.get('OVX_EXPERIMENTAL_OUTPUT', root / 'gamesense_new_ui_experimental.lua')).write_text('\n'.join(line.rstrip(' \t') for line in source.split('\n')))
