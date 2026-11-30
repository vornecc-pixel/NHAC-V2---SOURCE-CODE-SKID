-- Compatibility layer for the existing Project Delta section/control API.
-- This module is staged separately; it does not install itself or change the live script.
return function(native, legacy)
    local bridge = {}
    local sequence = 0
    local function nextFlag(o)
        if o.Flag then return o.Flag end
        sequence += 1
        return "__ui_compat_" .. sequence
    end
    local function register(flag, control)
        legacy.Flags[flag] = control
        return control
    end
    local function callback(o, value, extra)
        if o.Callback then o.Callback(value, extra) end
    end
    local function attachExtras(group, result, name)
        function result:ColorPicker(o)
            local flag = nextFlag(o)
            local picker = group:ColorPicker(name, o.Default, {Flag = flag, Alpha = o.AlphaBar ~= false, Callback = function(v, a) callback(o, v, a) end})
            local control = register(flag, {})
            function control:Get() return {Color = picker.Value, Transparency = picker.Alpha} end
            function control:Set(v, alpha)
                if type(v) == "table" then
                    if type(v[1]) ~= "number" or type(v[2]) ~= "number" or type(v[3]) ~= "number" then return end
                    picker:Set(Color3.fromHSV(v[1], v[2], v[3]), false, v[4] or 1)
                elseif typeof(v) == "Color3" then picker:Set(v, false, alpha or 1) end
            end
            return control
        end
        function result:Keybind(o)
            local flag = nextFlag(o)
            local value = o.Default and o.Default.Name or ""
            local control = register(flag, {})
            local function changed(name)
                value = name
                local ok, key = pcall(function() return Enum.KeyCode[name] end)
                if not ok or not key then ok, key = pcall(function() return Enum.UserInputType[name] end) end
                if ok and key then callback(o, key) end
            end
            group:Keybind(name, value, {Flag = flag, Hidden = true, NoMode = true, Callback = changed})
            function control:Get() return value end
            function control:Set(v)
                local name = type(v) == "string" and v or (v and v.Name)
                if not name or not native._set[flag] then return end
                native._set[flag](name)
            end
            return control
        end
        return result
    end
    function bridge.section(group)
        local section = {}
        function section:Toggle(o)
            local flag = nextFlag(o)
            local control = register(flag, {ConfigType = "toggle"})
            local widget = group:Toggle(o.Name or "Toggle", {Flag = flag, Value = o.Default == true, Callback = function(v) callback(o, v) end})
            function control:Get() return widget.Value end
            function control:Set(v) if type(v) == "boolean" and v ~= widget.Value then widget:Set(v) end end
            attachExtras(group, control, o.Name or "Toggle")
            callback(o, widget.Value)
            return control
        end
        function section:Slider(o)
            local flag = nextFlag(o)
            local control = register(flag, {})
            local widget = group:Slider(o.Name or "Slider", {Flag = flag, Min = o.Min or 0, Max = o.Max or 100, Step = o.Decimal or 1, Value = o.Default, Suffix = o.Ending, Callback = function(v) callback(o, v) end})
            function control:Get() return widget.Value end
            function control:Set(v) if type(v) == "number" then widget:Set(v) end end
            callback(o, widget.Value)
            return control
        end
        local function dropdown(o, multi)
            local flag = nextFlag(o)
            local items = table.clone(o.Content or {})
            local initial = o.Default
            if initial == nil then initial = multi and {} or items[1] or "Select" end
            local control = register(flag, {})
            local widget = group:Dropdown(o.Name or "", items, {Flag = flag, Multi = multi, Value = initial, Callback = function(v) callback(o, v) end})
            function control:Get() return widget.Value end
            function control:Set(v)
                if multi then if type(v) == "table" then widget:Set(table.clone(v)) end
                elseif type(v) == "string" and table.find(items, v) then widget:Set(v) end
            end
            function control:AddValue(v)
                if type(v) == "string" and not table.find(items, v) then table.insert(items, v) end
            end
            function control:RemoveValue(v)
                local index = table.find(items, v)
                if index then table.remove(items, index) end
                if not multi and widget.Value == v then widget:Set("Select", true) end
            end
            function control:SetValues(values)
                table.clear(items)
                for _, value in ipairs(values) do self:AddValue(value) end
                if multi then widget:Set({}, true) else widget:Set("Select", true) end
            end
            if o.Default ~= nil then callback(o, widget.Value) end
            return control
        end
        function section:Dropdown(o)
            -- Keep the existing feature-key flags/config format and hotkey engine,
            -- but capture a keyboard key directly instead of showing a dropdown.
            if type(o.Flag) == "string" and o.Flag:sub(1, 12) == "feature_key_" and o.Flag:sub(1, 17) ~= "feature_key_mode_" then
                local flag = nextFlag(o)
                local value = o.Default or "None"
                local control = register(flag, {})
                local function changed(name)
                    value = name == "" and "None" or name
                    callback(o, value)
                end
                group:Keybind(o.Name or "Key", value == "None" and "" or value, {
                    Flag = flag, Hidden = true, NoMode = true, KeyboardOnly = true, Callback = changed,
                })
                function control:Get() return value end
                function control:Set(v)
                    if type(v) ~= "string" then return end
                    if v ~= "None" and v ~= "" then
                        local ok, key = pcall(function() return Enum.KeyCode[v] end)
                        if not ok or not key or v == "Unknown" or v == "Escape" then return end
                    end
                    if native._set[flag] then native._set[flag]((v == "None" and "") or v) end
                end
                if o.Default ~= nil then callback(o, value) end
                return control
            end
            return dropdown(o, false)
        end
        function section:MultiBox(o) return dropdown(o, true) end
        function section:List(o) return dropdown({Name = o.Name or "Select player", Flag = o.Flag, Content = {}, Default = "Select"}, false) end
        function section:TextBox(o)
            local flag = nextFlag(o)
            local control = register(flag, {})
            local widget = group:Textbox(o.Name or "", {Flag = flag, Value = o.Default or "", Callback = function(v) callback(o, v) end})
            function control:Get() return widget.Value end
            function control:Set(v) if type(v) == "string" then widget:Set(v); callback(o, v) end end
            return control
        end
        function section:Button(o) group:Button(o.Name or "Button", o.Callback) end
        function section:Label(o)
            local name = o.Message or ""
            group:Label(name)
            return attachExtras(group, {}, name)
        end
        return section
    end
    function bridge.window(window)
        local adapter = {tabs = {}}
        function adapter:CreateTab(o)
            local tab = window:Tab(o.Name)
            local wrapper = {}
            function wrapper:Section(sectionOptions)
                return bridge.section(tab:Group(sectionOptions.Name or "Section", sectionOptions.Side == "Right" and 2 or 1))
            end
            table.insert(adapter.tabs, wrapper)
            return wrapper
        end
        function adapter:SetTab(_) end
        return adapter
    end
    return bridge
end
