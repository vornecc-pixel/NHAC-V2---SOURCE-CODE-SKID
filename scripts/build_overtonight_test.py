"""Build a standalone opt-in UI migration test from the current Delta script."""
from pathlib import Path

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
once('Building Gamesense interface...', 'Building OverTonight interface...')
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
once('local Window = Library:Window({Name = "Overtonight", CloseBind = Enum.KeyCode.Insert})',setup)
once('Unbound by default. Duplicate keys use the first action.',
     'Click a key to bind; Escape clears it. Duplicate keys use the first action.')
once('Callback = function(key) Library.UI.CloseBind = key end})',
     'Callback = function(key) Library.UI.CloseBind = key; if Library.NewUI then Library.NewUI:SetMenuKey(key.Name) end end})')
controls='''local style = Settings:Section({Name = "Style", Fill = true})
style:Toggle({Name = "Animated menu", Flag = "ui_v2_animated", Callback = function(v) Library.NewUI.Animated = v end})
style:Toggle({Name = "Menu glow", Flag = "ui_v2_glow", Callback = function(v) Library.NewUI.GlowOn = v end})
style:Toggle({Name = "Compact menu", Flag = "ui_v2_compact", Callback = function(v) Library.NewUI:SetCompact(v) end})
style:Slider({Name = "Menu scale", Flag = "ui_v2_scale", Min = 70, Max = 130, Default = 100, Ending = "%", Callback = function(v) Library.NewUI._uiScale.Scale = v / 100 end})'''
once('local style = Settings:Section({Name = "Style", Fill = true})', controls)
once('    return originalUnload(self)\nend\nLibrary:Connection(UserInputService.InputBegan',
     '    if self.NewUI then self.NewUI:Destroy(); self.NewUI = nil end\n    return originalUnload(self)\nend\nLibrary:Connection(UserInputService.InputBegan')
(root / 'gamesense_overtonight_test.lua').write_text('\n'.join(line.rstrip(' \t') for line in source.split('\n')))
