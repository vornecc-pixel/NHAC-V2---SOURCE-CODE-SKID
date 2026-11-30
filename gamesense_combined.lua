if Library and Library.Unload then
    Library:Unload()
end
-- Bind this run to its own library. An older run can still be yielding during
-- UI construction when getgenv().Library is replaced by a new execution.
local Library
--
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Stats = game:GetService("Stats")
local GuiService = game:GetService("GuiService")
--
local Client = Players.LocalPlayer
local Camera = Workspace.CurrentCamera or Workspace:FindFirstChildWhichIsA("Camera")
local cameraDeadline = os.clock() + 15
while not Camera and os.clock() < cameraDeadline do task.wait(0.1); Camera = Workspace.CurrentCamera or Workspace:FindFirstChildWhichIsA("Camera") end
if not Camera then error("[gamesense] No camera is available; wait for the game to load and rerun") end
local Viewport = Camera.ViewportSize
-- Backtrack-inspired startup: a temporary dimmed, blurred screen and centered
-- brand. Stages describe actual initialization, not a claimed AC bypass.
do
    local env = getgenv()
    local previous = env.__OvertonightIntro
    if type(previous) == "table" and previous.destroy then pcall(previous.destroy) end
    local screen, blur
    local ok, err = pcall(function()
        screen = Instance.new("ScreenGui")
        screen.Name, screen.IgnoreGuiInset, screen.ResetOnSpawn = "OvertonightIntro", true, false
        screen.DisplayOrder, screen.Parent = 10000, gethui()
        local shade = Instance.new("Frame")
        shade.Size, shade.BackgroundColor3, shade.BackgroundTransparency = UDim2.fromScale(1, 1), Color3.new(0, 0, 0), 1
        shade.BorderSizePixel, shade.Active, shade.Parent = 0, false, screen
        local card = Instance.new("Frame")
        card.AnchorPoint, card.Position, card.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(400, 200)
        card.BackgroundColor3, card.BorderColor3, card.Parent = Color3.fromRGB(18, 18, 18), Color3.fromRGB(65, 65, 65), shade
        local accent = Instance.new("Frame")
        accent.Size, accent.Position, accent.BorderSizePixel, accent.Parent = UDim2.new(1, -4, 0, 2), UDim2.fromOffset(2, 2), 0, card
        accent.BackgroundColor3 = Color3.fromRGB(160, 95, 220)
        local glow = Instance.new("ImageLabel")
        glow.Size, glow.Position, glow.BackgroundTransparency = UDim2.fromOffset(92, 92), UDim2.new(0.5, -46, 0, 8), 1
        glow.Image, glow.ImageColor3, glow.ImageTransparency, glow.Parent = "rbxassetid://125798259157903", Color3.fromRGB(153, 70, 232), 0.55, card
        local logoHolder = Instance.new("Frame")
        logoHolder.Name, logoHolder.Size, logoHolder.Position = "IntroLogoHolder", UDim2.fromOffset(72, 72), UDim2.new(0.5, -36, 0, 12)
        logoHolder.BackgroundColor3, logoHolder.BorderColor3, logoHolder.ClipsDescendants, logoHolder.Parent = Color3.fromRGB(25, 13, 37), Color3.fromRGB(130, 63, 183), true, card
        local logo = Instance.new("ImageLabel")
        logo.Name, logo.AnchorPoint, logo.Position = "IntroLogo", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
        logo.Size, logo.BackgroundTransparency = UDim2.fromScale(2.1, 2.1), 1
        logo.Image, logo.Parent = "rbxassetid://125798259157903", logoHolder
        local logoFallback = Instance.new("TextLabel")
        logoFallback.Name, logoFallback.Size, logoFallback.BackgroundTransparency = "IntroLogoFallback", UDim2.fromScale(1, 1), 1
        logoFallback.Font, logoFallback.Text, logoFallback.TextSize, logoFallback.TextColor3 = Enum.Font.GothamBold, "OV-X", 18, Color3.fromRGB(222, 168, 255)
        logoFallback.Visible, logoFallback.Parent = true, logoHolder
        local title = Instance.new("TextLabel")
        title.Size, title.Position, title.BackgroundTransparency = UDim2.new(1, -20, 0, 34), UDim2.fromOffset(10, 90), 1
        title.Font, title.Text, title.TextSize, title.TextColor3 = Enum.Font.GothamBold, "OV-X  /  OVERTONIGHT", 20, Color3.fromRGB(235, 235, 235)
        title.Parent = card
        local status = Instance.new("TextLabel")
        status.Size, status.Position, status.BackgroundTransparency = UDim2.new(1, -20, 0, 22), UDim2.fromOffset(10, 126), 1
        status.Font, status.Text, status.TextSize, status.TextColor3 = Enum.Font.SourceSans, "Preparing interface...", 14, Color3.fromRGB(190, 190, 190)
        status.Parent = card
        local track = Instance.new("Frame")
        track.Size, track.Position, track.BorderSizePixel = UDim2.new(1, -40, 0, 6), UDim2.fromOffset(20, 164), 0
        track.BackgroundColor3, track.Parent = Color3.fromRGB(40, 40, 40), card
        local fill = Instance.new("Frame")
        fill.Size, fill.BorderSizePixel, fill.BackgroundColor3, fill.Parent = UDim2.fromScale(0, 1), 0, Color3.fromRGB(160, 95, 220), track
        pcall(function()
            blur = Instance.new("BlurEffect")
            blur.Name, blur.Size, blur.Parent = "OvertonightIntroBlur", 0, Lighting
        end)
        -- Roblox cannot use a font from a screenshot. Approximate its glossy
        -- purple lettering with a built-in heavy font, gradient, and outline.
        local function glossyHeading(label)
            label.Font, label.TextColor3 = Enum.Font.GothamBlack, Color3.new(1, 1, 1)
            local gradient = Instance.new("UIGradient")
            gradient.Color = ColorSequence.new(Color3.fromRGB(255, 234, 255), Color3.fromRGB(162, 45, 231))
            gradient.Rotation, gradient.Parent = 90, label
            local stroke = Instance.new("UIStroke")
            stroke.Color, stroke.Thickness, stroke.Transparency, stroke.Parent = Color3.fromRGB(123, 49, 177), 1, 0.2, label
        end
        glossyHeading(title)
        local intro = {alive = true, started = os.clock()}
        function intro.bindLogo(library)
            library:BindImage(logo, "rbxassetid://125798259157903")
            library:BindImage(glow, "rbxassetid://125798259157903")
        end
        function intro.refreshLogo()
            if intro.alive then logoFallback.Visible = not logo.IsLoaded end
        end
        pcall(function()
            intro.spin = TweenService:Create(logo, TweenInfo.new(10, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360})
            intro.spin:Play()
        end)
        function intro.destroy()
            if not intro.alive then return end
            intro.alive = false
            if intro.spin then pcall(function() intro.spin:Cancel() end) end
            if intro.haloTween then pcall(function() intro.haloTween:Cancel() end) end
            pcall(function() screen:Destroy() end)
            pcall(function() blur:Destroy() end)
            if env.__OvertonightIntro == intro then env.__OvertonightIntro = nil end
        end
        function intro.stage(message, progress)
            if not intro.alive then return end
            status.Text = message
            TweenService:Create(fill, TweenInfo.new(0.25), {Size = UDim2.fromScale(math.clamp(progress, 0, 1), 1)}):Play()
        end
        function intro.finish(onSelect)
            if not intro.alive or intro.choosing then return end
            intro.choosing = true
            intro.stage("Choose your version", 1)
            -- Keep the brand visible and give the choice its own visual hierarchy.
            card.Size = UDim2.new(0.92, 0, 0, 352)
            local limit = Instance.new("UISizeConstraint")
            limit.MaxSize, limit.Parent = Vector2.new(540, 352), card
            card.BackgroundColor3, card.BorderColor3 = Color3.fromRGB(10, 8, 14), Color3.fromRGB(101, 52, 142)
            shade.BackgroundTransparency = 0.12
            glow.Size, glow.Position, glow.ImageTransparency = UDim2.fromOffset(105, 105), UDim2.new(0.5, -52, 0, 4), 0.48
            logoHolder.Position = UDim2.new(0.5, -36, 0, 12)
            title.Size, title.Position, title.TextSize, title.Text = UDim2.new(1, -20, 0, 29), UDim2.fromOffset(10, 90), 22, "OV-X  /  OVERTONIGHT"
            status.Size, status.Position, status.TextSize = UDim2.new(1, -20, 0, 18), UDim2.fromOffset(10, 148), 13
            status.TextColor3, status.Text = Color3.fromRGB(168, 156, 181), "Choose your feature set · V3 includes all integrated features"
            track.Visible = false
            local heading = Instance.new("TextLabel")
            heading.Size, heading.Position, heading.BackgroundTransparency = UDim2.new(1, -20, 0, 24), UDim2.fromOffset(10, 122), 1
            heading.Text, heading.TextSize, heading.Parent = "SELECT YOUR VERSION", 16, card
            glossyHeading(heading)
            local outer = Instance.new("UIStroke")
            outer.Color, outer.Thickness, outer.Transparency, outer.Parent = Color3.fromRGB(155, 66, 237), 2, 0.25, card
            local ambient = Instance.new("Frame")
            ambient.Size, ambient.Position = UDim2.new(1, 14, 1, 14), UDim2.fromOffset(-7, -7)
            ambient.BackgroundTransparency, ambient.BorderSizePixel, ambient.ZIndex, ambient.Parent = 1, 0, 1, card
            local halo = Instance.new("UIStroke")
            halo.Color, halo.Thickness, halo.Transparency, halo.Parent = Color3.fromRGB(116, 40, 180), 10, 0.8, ambient
            card.BackgroundTransparency = 1
            TweenService:Create(card, TweenInfo.new(0.4), {BackgroundTransparency = 0}):Play()
            intro.haloTween = TweenService:Create(halo, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Transparency = 0.5})
            intro.haloTween:Play()
            for index, spec in ipairs({
                {"V1", "INITIAL", "Aim, ESP & movement"},
                {"V2", "EXPANDED", "More features"},
                {"V3", "PERFECT", "All integrated"},
            }) do
                local button = Instance.new("TextButton")
                button.Name = "Version" .. spec[1]
                button.Size = UDim2.new(1/3, -16, 0, 124)
                button.Position = UDim2.new((index - 1) / 3, 12 - (index - 1) * 4, 0, 187)
                button.AutoButtonColor, button.Text = false, ""
                button.BackgroundColor3, button.BorderColor3 = Color3.fromRGB(23, 16, 32), Color3.fromRGB(101, 57, 136)
                button.Parent = card
                local choiceGlow = Instance.new("UIStroke")
                choiceGlow.Name, choiceGlow.ApplyStrokeMode = "ChoiceGlow", Enum.ApplyStrokeMode.Border
                choiceGlow.Color, choiceGlow.Thickness, choiceGlow.Transparency, choiceGlow.Parent = Color3.fromRGB(190, 91, 255), 3, 1, button
                local line = Instance.new("Frame")
                line.Size, line.BorderSizePixel, line.BackgroundColor3, line.Parent = UDim2.new(1, 0, 0, 2), 0, Color3.fromRGB(178, 83, 242), button
                local name = Instance.new("TextLabel")
                name.Size, name.Position, name.BackgroundTransparency = UDim2.new(1, -10, 0, 30), UDim2.fromOffset(5, 14), 1
                name.Text, name.TextSize, name.Parent = spec[1], 24, button
                glossyHeading(name)
                local tier = Instance.new("TextLabel")
                tier.Size, tier.Position, tier.BackgroundTransparency = UDim2.new(1, -8, 0, 22), UDim2.fromOffset(4, 50), 1
                tier.Text, tier.TextSize, tier.Font, tier.TextColor3, tier.Parent = spec[2], 13, Enum.Font.GothamBold, Color3.fromRGB(238, 226, 248), button
                local description = Instance.new("TextLabel")
                description.Size, description.Position, description.BackgroundTransparency = UDim2.new(1, -8, 0, 18), UDim2.fromOffset(4, 78), 1
                description.Text, description.TextSize, description.Font, description.TextColor3, description.Parent = spec[3], 12, Enum.Font.SourceSans, Color3.fromRGB(167, 153, 180), button
                button.MouseEnter:Connect(function()
                    TweenService:Create(button, TweenInfo.new(0.18), {BackgroundColor3 = Color3.fromRGB(55, 27, 75), BorderColor3 = Color3.fromRGB(220, 153, 255)}):Play()
                    TweenService:Create(choiceGlow, TweenInfo.new(0.18), {Transparency = 0.3, Thickness = 5}):Play()
                end)
                button.MouseLeave:Connect(function()
                    TweenService:Create(button, TweenInfo.new(0.18), {BackgroundColor3 = Color3.fromRGB(23, 16, 32), BorderColor3 = Color3.fromRGB(101, 57, 136)}):Play()
                    TweenService:Create(choiceGlow, TweenInfo.new(0.18), {Transparency = 1, Thickness = 3}):Play()
                end)
                button.MouseButton1Click:Connect(function()
                    if not intro.alive or intro.selected then return end
                    intro.selected = spec[1]
                    intro.destroy()
                    if onSelect then onSelect(spec[1]) end
                end)
            end
        end
        env.__OvertonightIntro = intro
        TweenService:Create(shade, TweenInfo.new(0.4), {BackgroundTransparency = 0.4}):Play()
        if blur then pcall(function() TweenService:Create(blur, TweenInfo.new(0.4), {Size = 18}):Play() end) end
        intro.stage("Preparing interface...", 0.1)
        -- A failed or interrupted initialization cannot leave a permanent blur.
        task.delay(60, function() if intro.alive and not intro.choosing then intro.destroy() end end)
    end)
    if not ok then
        if env.__OvertonightIntro and env.__OvertonightIntro.destroy then pcall(env.__OvertonightIntro.destroy) end
        if screen then pcall(function() screen:Destroy() end) end
        if blur then pcall(function() blur:Destroy() end) end
        warn("[Overtonight] Startup screen unavailable: " .. tostring(err))
    else task.wait(0.15) end
end
--
do -- Folders
    if not isfolder("gamesense") then
        makefolder("gamesense")
    end
    --
    if not isfolder("gamesense/Configs") then
        makefolder("gamesense/Configs")
    end
end
--
do -- Library
    Library = {
        Connections = {},
        Popups = {},
        Errors = {},
        Tweens = {},
        Objects = {},
        Sections = {},
        ThemeSections = {},
        Flags = {},
        UnnamedFlags = 0,
        Build = "Beta",
        UID = "1",
        UnsafeMode = false,
        InitTime = os.clock(),
        Folder = "gamesense",
        ConfigFolder = "gamesense/Configs",
        UI = {
            Name = "gamesense",
            CloseBind = Enum.KeyCode.Insert,
            SectionResizeIncrements = 1,
            WatermarkRefreshRate = 1,
            MainUI = nil,
            Initialized = false,
            Faded = false,
            LastCopiedColor = nil,
            TabIndex = 0,
            Viewing = false,
            CurrentSelectedColorPicker = nil,
            CurrentSelectedColorPickerExtra = nil,
            CurrentSelectedKeybindMode = nil,
            TotalColorPickers = 0,
            TotalKeybindModes = 0,
            WatermarkPosition = "Top Right",
            SectionZIndex = 100,
            Resizing = false,
            DropdownZIndex = 1,
            OpenColorFrames = 0,
            ScreenGUI = nil,
            TweenSpeed = 0.15,
            NewFont = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            FontSize = 13,
            DraggingGui = nil,
            Notifications = {TopLeft = {}, Middle = {}},
            Keys = {
                [Enum.KeyCode.LeftShift] = "LSHF",
                [Enum.KeyCode.RightShift] = "RSHF",
                [Enum.KeyCode.LeftControl] = "LCTR",
                [Enum.KeyCode.RightControl] = "RCTR",
                [Enum.KeyCode.LeftAlt] = "LALT",
                [Enum.KeyCode.RightAlt] = "RALT",
                [Enum.KeyCode.CapsLock] = "CAPS",
                [Enum.KeyCode.Space] = "SPCE",
                [Enum.KeyCode.One] = "ONE",
                [Enum.KeyCode.Two] = "TWO",
                [Enum.KeyCode.Three] = "THREE",
                [Enum.KeyCode.Four] = "FOUR",
                [Enum.KeyCode.Five] = "FIVE",
                [Enum.KeyCode.Six] = "SIX",
                [Enum.KeyCode.Seven] = "SEVEN",
                [Enum.KeyCode.Eight] = "EIGHT",
                [Enum.KeyCode.Nine] = "NINE",
                [Enum.KeyCode.Zero] = "ZERO",
                [Enum.KeyCode.KeypadOne] = "NUM1",
                [Enum.KeyCode.KeypadTwo] = "NUM2",
                [Enum.KeyCode.KeypadThree] = "NUM3",
                [Enum.KeyCode.KeypadFour] = "NUM4",
                [Enum.KeyCode.KeypadFive] = "NUM5",
                [Enum.KeyCode.KeypadSix] = "NUM6",
                [Enum.KeyCode.KeypadSeven] = "NUM7",
                [Enum.KeyCode.KeypadEight] = "NUM8",
                [Enum.KeyCode.KeypadNine] = "NUM9",
                [Enum.KeyCode.KeypadZero] = "NUM0",
                [Enum.KeyCode.Insert] = "INS",
                [Enum.KeyCode.Minus] = "-",
                [Enum.KeyCode.Equals] = "=",
                [Enum.KeyCode.Tilde] = "~",
                [Enum.KeyCode.LeftBracket] = "[",
                [Enum.KeyCode.RightBracket] = "]",
                [Enum.KeyCode.RightParenthesis] = ")",
                [Enum.KeyCode.LeftParenthesis] = "(",
                [Enum.KeyCode.Semicolon] = ",",
                [Enum.KeyCode.Quote] = "'",
                [Enum.KeyCode.BackSlash] = "\\",
                [Enum.KeyCode.Comma] = ",",
                [Enum.KeyCode.Period] = ".",
                [Enum.KeyCode.Slash] = "/",
                [Enum.KeyCode.Asterisk] = "*",
                [Enum.KeyCode.Plus] = "+",
                [Enum.KeyCode.Period] = ".",
                [Enum.KeyCode.Backquote] = "`",
                [Enum.UserInputType.MouseButton1] = "M1",
                [Enum.UserInputType.MouseButton2] = "M2",
                [Enum.UserInputType.MouseButton3] = "M3"
            },
        },
        Theme = {
            Objects = {},
            Default = {
                Accent = Color3.fromRGB(155, 69, 255),
                SecondAccent = Color3.fromRGB(97, 17, 171),
                TextColor = Color3.fromRGB(205, 205, 205),
                Risky = Color3.fromRGB(165, 165, 120),
            }
        }
    }
    getgenv().Library = Library
    --
    function Library:Validate(Defaults, Options)
        for Index, Value in Defaults do
            if Options[Index] == nil then
                Options[Index] = Value
            end
        end
        --
        return Options
    end
    --
    function Library:Connection(Signal, Func, Name, Table)
        Name = Name or "Unknown"
        Table = Table or Library.Connections
        -- A temporary missing character/camera must not permanently disconnect
        -- an entire feature. Back off persistent errors instead of spamming.
        local retryAt, failures = 0, 0
        local Connection = Signal:Connect(function(...)
            if os.clock() < retryAt then return end
            local Args = table.pack(...)
            local Success, Message = pcall(function() coroutine.wrap(Func)(table.unpack(Args, 1, Args.n)) end)
            if Success then
                retryAt, failures = 0, 0
                return
            end
            failures += 1
            retryAt = os.clock() + math.min(0.25 * 2 ^ math.min(failures - 1, 6), 10)
            local key = tostring(Name) .. ": " .. tostring(Message)
            if not Library.Errors[key] then
                Library.Errors[key] = true
                warn(("[gamesense] %s: %s (retrying)"):format(Name, tostring(Message)))
                if Library.Notify then pcall(function() Library:Notify({Message = "Error in " .. Name .. "; retrying. See console.", Delay = 6}) end) end
            end
        end)
        if Connection and Table then table.insert(Table, Connection) end
        return Connection
    end
    --
    function Library:TweenObject(Object, Info, Goal, Callback)
        if not Object then return end
        --
        if Library.UI.TweenStyle or Library.UI.TweenDirection then
            Info = TweenInfo.new(Info.Time, Library.UI.TweenStyle or Info.EasingStyle, Library.UI.TweenDirection or Info.EasingDirection, Info.RepeatCount, Info.Reverses, Info.DelayTime)
        end
        local Tween = TweenService:Create(Object, Info, Goal)
        --
        Library:Connection(Tween.Completed, Callback or function() end)
        --
        Tween:Play()
        --
        Library.Tweens[#Library.Tweens + 1] = Tween
    end
    --
    function Library:NewFlag()
        Library.UnnamedFlags += 1
        --
        return ("UnknownFlag%s"):format(tostring(Library.UnnamedFlags))
    end
    --
    function Library:ClampString(String, MaxWidth)
        local Clamped = String
        --
        local TextLabel = Library:CreateObject("TextLabel", {
            FontFace = Library.UI.NewFont,
            TextStrokeTransparency = 0,
            Text = String,
            Size = UDim2.new(1, 0, 1, 0),
            BorderSizePixel = 0,
            TextScaled = false,
            TextWrapped = false,
            Visible = false,
            TextSize = Library.UI.FontSize,
            Parent = Client.PlayerGui
        })
        --
        if TextLabel.TextBounds.X <= MaxWidth then
            TextLabel:Destroy()
            --
            return String
        end
        --
        while TextLabel.TextBounds.X > MaxWidth and #Clamped > 0 do
            Clamped = Clamped:sub(1, #Clamped - 1)
            --
            TextLabel.Text = Clamped .. "..."
            --
            task.wait()
        end
        --
        TextLabel:Destroy()
        --
        return Clamped .. "..."
    end
    --
    function Library:GetConfig()
        local Config = {}
        for Index, Value in Library.Flags do
            if Value.Get and Index ~= "config_name" and Index ~= "config_selection" and Index ~= "ovx_version" and Index ~= "tpkill" and not string.find(Index, "_Status") then
                local ok, current = pcall(function() return Value:Get() end)
                if ok and current ~= nil then
                    if typeof(current) == "table" and current.Color and current.Transparency ~= nil then
                        local h, sat, v = current.Color:ToHSV()
                        Config[Index] = {h, sat, v, current.Transparency}
                    else Config[Index] = current end
                end
            end
        end
        return HttpService:JSONEncode(Config)
    end
    --
    function Library:LoadConfig(encoded)
        local Config = HttpService:JSONDecode(encoded)
        if type(Config) ~= "table" then error("Invalid config data") end
        local keys, toggles, errors = {}, {}, {}
        for index in pairs(Config) do
            local control = Library.Flags[index]
            if control and control.Set and not (Library.OVXRestrictedFlags and Library.OVXRestrictedFlags[index]) and index ~= "config_name" and index ~= "config_selection" and index ~= "ovx_version" and index ~= "tpkill" then
                table.insert(control.ConfigType == "toggle" and toggles or keys, index)
            end
        end
        table.sort(keys); table.sort(toggles)
        for _, group in ipairs({keys, toggles}) do
            for _, index in ipairs(group) do
                local ok, err = pcall(function() Library.Flags[index]:Set(Config[index]) end)
                if not ok then table.insert(errors, index .. ": " .. tostring(err)) end
            end
        end
        if #errors > 0 then
            warn("[gamesense] Some config values could not be loaded: " .. table.concat(errors, "; "))
            if Library.Notify then Library:Notify({Message = "Some config values could not be loaded; see console.", Delay = 6}) end
        end
    end
    --
    function Library:SectionDragging(Frame)
        local MousePosition = UserInputService:GetMouseLocation()
        local Position = Frame.AbsolutePosition
        local Size = Frame.AbsoluteSize
        --
        local InsideX = MousePosition.X >= Position.X and MousePosition.X <= Position.X + Size.X
        local InsideY = MousePosition.Y >= Position.Y and MousePosition.Y <= Position.Y + Size.Y
        --
        return InsideX and InsideY
    end
    --
    function Library:CreateObject(Type, Properties, Hidden)
        local Hidden = Hidden or false
        local Object = Instance.new(Type)
        --
        for Index, Value in Properties do
            if (not RunService:IsStudio()) and Index == "Name" and not string.match(Value, "%d") then
                Value = "\0"
            end
            --
            if Index == "TextStrokeTransparency" and Value == 0 then
                local Stroke = Instance.new("UIStroke")
                --
                Stroke.Parent = Object
                Stroke.LineJoinMode = Enum.LineJoinMode.Miter
                --
                Library.Objects[Stroke] = {Stroke, {Parent = Object, LineJoinMode = Enum.LineJoinMode.Miter}, Hidden}
            else
                Object[Index] = Value
            end
        end
        --
        Library.Objects[Object] = {Object, Properties, Hidden}
        --
        return Object
    end
    --
    -- Asset IDs can point to decals rather than directly displayable images.
    -- Try the supplied ID first, then safely inspect an unparented asset for a
    -- texture if Roblox has not loaded it. No downloaded scripts are executed.
    function Library:BindImage(image, asset)
        self.OVXImageBindings = self.OVXImageBindings or {}
        local entry = self.OVXImageBindings[asset]
        if not entry then
            entry = {images = {}}
            self.OVXImageBindings[asset] = entry
            task.delay(4, function()
                local loaded = false
                for _, candidate in ipairs(entry.images) do
                    local ok, value = pcall(function() return candidate.Parent and candidate.IsLoaded end)
                    if ok and value then loaded = true; break end
                end
                if loaded then return end
                local ok, roots = pcall(function() return game:GetObjects(asset) end)
                local texture
                if ok and type(roots) == "table" then
                    for _, root in ipairs(roots) do
                        local scan = {root}
                        local descendantsOk, descendants = pcall(function() return root:GetDescendants() end)
                        if descendantsOk then for _, child in ipairs(descendants) do table.insert(scan, child) end end
                        for _, object in ipairs(scan) do
                            local valid, value = pcall(function()
                                if object:IsA("Decal") or object:IsA("Texture") then return object.Texture end
                                if object:IsA("ImageLabel") or object:IsA("ImageButton") then return object.Image end
                            end)
                            if valid and type(value) == "string" and value ~= "" then texture = value; break end
                        end
                        pcall(function() root:Destroy() end)
                    end
                end
                if texture then
                    entry.resolved = texture
                    for _, candidate in ipairs(entry.images) do pcall(function() if candidate.Parent then candidate.Image = texture end end) end
                else
                    warn("[OV-X] Could not resolve image " .. tostring(asset) .. "; check Roblox asset permissions or use its image ID.")
                end
            end)
        end
        table.insert(entry.images, image)
        image.Image = entry.resolved or asset
    end
    --
    function Library:AddTheme(Object, Properties)
        for Index, Value in Properties do
            Library.Theme.Objects[Object] = Library.Theme.Objects[Object] or {}
            Library.Theme.Objects[Object][Index] = Value
        end
    end
    --
    function Library:GetTableIndexes(Table, Custom)
        local Table2 = {}
        --
        for Index, Value in Table do
            Table2[Custom and Value[1] or #Table2 + 1] = Index 
        end
        --
        return Table2
    end
    --
    function Library:UpdateConfigList(List, Type)
        for _, File in listfiles("gamesense/Configs") do
            local FileName = File:gsub("\\", "/"):gsub("gamesense/Configs/", ""):gsub(".cfg", "")
            --
            if Type == "Remove" then
                List:RemoveValue(FileName)
            else
                List:AddValue(FileName)
            end
        end
    end
    --
    function Library:GetObjectsTable(MainUI, AddMain, Ignored)
        local AddMain = AddMain or false
        local Ignored = Ignored or {}
        local DescendantTable = {}
        local NewTable = {}
        --
        for _, Descendant in MainUI:GetDescendants() do
            if table.find(Ignored, Descendant) then continue end
            --
            DescendantTable[#DescendantTable + 1] = Descendant
        end
        --
        if AddMain then
            DescendantTable[#DescendantTable + 1] = MainUI
        end
        --
        for _, Descendant in DescendantTable do
            local Found = Library.Objects[Descendant]
            --
            if Found then
                local Properties = Found[2]
                local HiddenValue = Found[3]
                --
                NewTable[#NewTable + 1] = {Descendant, Properties, HiddenValue}
            end
        end
        --
        return NewTable
    end
    --
    function Library:SetTableVisible(Table, State, Ignored)
        local Ignored = Ignored or {}
        --
        for _, Object in Table do
            if table.find(Ignored, Object) then continue end
            --
            if typeof(Object) == "table" and Object.SetVisible then 
                Object:SetVisible(State)
            end
        end
    end
    --
    function Library:UpdateColor(ColorType, ColorValue)
        Library.Theme.Default[ColorType] = ColorValue
        --
        for Object, Properties in Library.Theme.Objects do
            for Property, ThemeKeys in Properties do
                if typeof(ThemeKeys) == "table" then
                    if Object:IsA("UIGradient") and Property == "Color" then
                        if Library.Theme.Default[ThemeKeys[1]] then
                            Object.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, Library.Theme.Default[ThemeKeys[1]]), ColorSequenceKeypoint.new(1, Library.Theme.Default[ThemeKeys[2]])}
                        end
                    end
                else
                    if ThemeKeys == ColorType then
                        Object[Property] = Library.Theme.Default[ThemeKeys]
                    end
                end
            end
        end
    end
    --
    function Library:ViewPlayer(Player)
        if not Library.UI.Viewing then
            Camera.CameraSubject = Player.Character.Humanoid
        else
            if Client.Character and Client.Character:FindFirstChildOfClass("Humanoid") and Workspace.CurrentCamera then
                Workspace.CurrentCamera.CameraSubject = Client.Character:FindFirstChildOfClass("Humanoid")
            end
        end
        --
        Library.UI.Viewing = not Library.UI.Viewing
    end
    --
    function Library:GetTableLength(Table)
        local Length = 0
        --
        for Index, Value in pairs(Table) do
            Length += 1
        end
        --
        return Length
    end
    --
    function Library:ScrollingCheck(ScrollingFrame, Frame)
        if not ScrollingFrame:IsA("ScrollingFrame") then return true end
        --
        local VisibleTopLeft = ScrollingFrame.CanvasPosition
        local VisibleBottomRight = VisibleTopLeft + ScrollingFrame.AbsoluteWindowSize
        --
        local FrameTopLeft = Frame.AbsolutePosition - ScrollingFrame.AbsolutePosition + ScrollingFrame.CanvasPosition
        local FrameBottomRight = FrameTopLeft + Frame.AbsoluteSize
        --
        return FrameBottomRight.X > VisibleTopLeft.X and FrameTopLeft.X < VisibleBottomRight.X and FrameBottomRight.Y > VisibleTopLeft.Y and FrameTopLeft.Y < VisibleBottomRight.Y
    end
    --
    function Library:ClampPosition(Object, Position, Offset)
        local ClampedX = math.clamp(Position.X.Offset, Offset, Viewport.X - Object.AbsoluteSize.X - Offset)
        local ClampedY = math.clamp(Position.Y.Offset, Offset, Viewport.Y - Object.AbsoluteSize.Y - Offset)
        --
        return UDim2.new(Position.X.Scale, ClampedX, Position.Y.Scale, ClampedY)
    end
    --
    function Library:Fade(State, Table, MainUI, Speed)
        local IsMainUI = Table == Library.Objects
        Library.OVXFadeVersion = Library.OVXFadeVersion or setmetatable({}, {__mode = "k"})
        local fadeVersion = (Library.OVXFadeVersion[MainUI] or 0) + 1
        Library.OVXFadeVersion[MainUI] = fadeVersion
        --
        MainUI.Active = State
        --
        if State then
            MainUI.Visible = true
        end
        --
        if IsMainUI then
            Library.UI.Faded = not State
        end
        --  handle toggle transparency when fading out since im not using fade out for now as it causes fps issues
        if not State and IsMainUI then
            -- find all toggle elements and force them transparent immediately instead of waiting since some things may not leave instantly
            for _, obj in pairs(MainUI:GetDescendants()) do
                if obj.ClassName == "Frame" then
                    if obj.Name == "ToggleMain" then
                        obj.BackgroundTransparency = 1
                    end
                end
            end
        end
        --
        for _, Object in Table do
            if not Object[3] then
                if Object[1].ClassName == "Frame" and (Object[2]["BackgroundTransparency"] or 0) ~= 1 then
                    -- Library:TweenObject(Object[1], TweenInfo.new(Speed, Enum.EasingStyle.Linear, State and Enum.EasingDirection["Out"] or Enum.EasingDirection["In"]), {BackgroundTransparency = State and (Object[2]["BackgroundTransparency"] or 0) or 1})
                    Object[1].BackgroundTransparency = State and (Object[2]["BackgroundTransparency"] or 0) or 1
                elseif Object[1].ClassName == "ImageLabel" or Object[1].ClassName == "ImageButton" then
                    if (Object[2]["BackgroundTransparency"] or 0) ~= 1 then
                        -- Library:TweenObject(Object[1], TweenInfo.new(Speed, Enum.EasingStyle.Linear, State and Enum.EasingDirection["Out"] or Enum.EasingDirection["In"]), {BackgroundTransparency = State and (Object[2]["BackgroundTransparency"] or 0) or 1})
                        Object[1].BackgroundTransparency = State and (Object[2]["BackgroundTransparency"] or 0) or 1
                    end
                    --
                    if (Object[2]["ImageTransparency"] or 0) ~= 1 then
                        -- Library:TweenObject(Object[1], TweenInfo.new(Speed, Enum.EasingStyle.Linear, State and Enum.EasingDirection["Out"] or Enum.EasingDirection["In"]), {ImageTransparency = State and (Object[2]["ImageTransparency"] or 0) or 1})
                        Object[1].ImageTransparency = State and (Object[2]["ImageTransparency"] or 0) or 1
                    end
                elseif Object[1].ClassName == "TextLabel" or Object[1].ClassName == "TextButton" or Object[1].ClassName == "TextBox" then
                    if (Object[2]["BackgroundTransparency"] or 0) ~= 1 then
                        -- Library:TweenObject(Object[1], TweenInfo.new(Speed, Enum.EasingStyle.Linear, State and Enum.EasingDirection["Out"] or Enum.EasingDirection["In"]), {BackgroundTransparency = State and (Object[2]["BackgroundTransparency"] or 0) or 1})
                        Object[1].BackgroundTransparency = State and (Object[2]["BackgroundTransparency"] or 0) or 1
                    end
                    --
                    if (Object[2]["TextTransparency"] or 0) ~= 1 then
                        -- Library:TweenObject(Object[1], TweenInfo.new(Speed, Enum.EasingStyle.Linear, State and Enum.EasingDirection["Out"] or Enum.EasingDirection["In"]), {TextTransparency = State and (Object[2]["TextTransparency"] or 0) or 1})
                        Object[1].TextTransparency = State and (Object[2]["TextTransparency"] or 0) or 1
                    end
                elseif Object[1].ClassName == "ScrollingFrame" then
                    if (Object[2]["BackgroundTransparency"] or 0) ~= 1 then
                        -- Library:TweenObject(Object[1], TweenInfo.new(Speed, Enum.EasingStyle.Linear, State and Enum.EasingDirection["Out"] or Enum.EasingDirection["In"]), {BackgroundTransparency = State and (Object[2]["BackgroundTransparency"] or 0) or 1})
                        Object[1].BackgroundTransparency = State and (Object[2]["BackgroundTransparency"] or 0) or 1
                    end
                    --
                    if (Object[2]["ScrollBarImageTransparency"] or 0) ~= 1 then
                        -- Library:TweenObject(Object[1], TweenInfo.new(Speed, Enum.EasingStyle.Linear, State and Enum.EasingDirection["Out"] or Enum.EasingDirection["In"]), {ScrollBarImageTransparency = State and (Object[2]["ScrollBarImageTransparency"] or 0) or 1})
                        Object[1].ScrollBarImageTransparency = State and (Object[2]["ScrollBarImageTransparency"] or 0) or 1
                    end
                elseif Object[1].ClassName == "UIStroke" then
                    -- Library:TweenObject(Object[1], TweenInfo.new(Speed, Enum.EasingStyle.Linear, State and Enum.EasingDirection["Out"] or Enum.EasingDirection["In"]), {Transparency = State and (Object[2]["Transparency"] or 0) or 1})
                    Object[1].Transparency = State and (Object[2]["Transparency"] or 0) or 1
                end
            end
        end
        --
        if not State then
            task.delay(Speed, function()
                if not MainUI.Parent or Library.OVXFadeVersion[MainUI] ~= fadeVersion then return end
                MainUI.Visible = false
            end)
        end
    end
    --
    function Library:CheckFrameFirst(FrameA, FrameB)
        local Parent = FrameA.Parent
        local Frames = {}
        local IndexA, IndexB
        --
        for _, Child in Parent:GetChildren() do
            if Child:IsA("Frame") then
                table.insert(Frames, Child)
            end
        end
        --
        table.sort(Frames, function(a, b)
            if a.LayoutOrder == b.LayoutOrder then
                for _, Child in Parent:GetChildren() do
                    if Child == a then return true end
                    if Child == b then return false end
                end
            end
            --
            return a.LayoutOrder < b.LayoutOrder
        end)
        --
        for i, Frame in Frames do
            if Frame == FrameA then IndexA = i end
            if Frame == FrameB then IndexB = i end
        end
        --
        return IndexA and IndexB and IndexA < IndexB
    end
    --
    function Library:Resizable(Object, DragFrame, MinResize, MaxResize, Increments, UseIcon, UseParent, Delay)
        local StartingSize, ObjectSize, Dragging, MouseLocation, PerformanceDragUI, NewMouse, Hovering
        --
        local function UpdateSize()
            if not MouseLocation then return end
            --
            Library.UI.Resizing = true
            --
            local CurrentMousePosition = UserInputService:GetMouseLocation()
            local Delta = CurrentMousePosition - MouseLocation
            local NewSizeX = StartingSize.X.Offset + Delta.X
            local NewSizeY = StartingSize.Y.Offset + Delta.Y
            local Parent = Object.Parent
            local ParentSize = Parent.AbsoluteSize
            --
            if UseParent then
                local OccupiedSpaceY = 0
                local FrameCount = 0
                --
                for _, Child in Parent:GetChildren() do
                    if Child:IsA("Frame") and Child ~= Object then
                        FrameCount += 1
                        --
                        if Library:CheckFrameFirst(Object, Child) then
                            if Child.AbsoluteSize.Y >= (ParentSize.Y - Object.AbsoluteSize.Y) - 57 then
                                Child.Size = UDim2.new(Child.Size.X.Scale, Child.Size.X.Offset, 0, math.max(50, (ParentSize.Y - Object.AbsoluteSize.Y) - 57))
                            end
                        else
                            OccupiedSpaceY += Child.AbsoluteSize.Y + 19
                        end
                    end
                end
                --
                if OccupiedSpaceY == 0 then
                    MaxResize = UDim2.new(0, 0, 0, (ParentSize.Y - OccupiedSpaceY) - (FrameCount * (50 + 19)) - 38)
                else
                    MaxResize = UDim2.new(0, 0, 0, (ParentSize.Y - OccupiedSpaceY) - 38)
                end
            end
            --
            if Increments then
                NewSizeY = math.clamp(math.round(NewSizeY / Increments) * Increments, MinResize.Y.Offset, MaxResize.Y.Offset)
            else
                NewSizeY = math.clamp(NewSizeY, MinResize.Y.Offset, MaxResize.Y.Offset)
                NewSizeX = math.clamp(NewSizeX, MinResize.X.Offset, MaxResize.X.Offset)
            end
            --
            return UseParent and UDim2.new(1, 0, 0, NewSizeY) or UDim2.new(0, NewSizeX, 0, NewSizeY)
        end
        
        --
        Library:Connection(DragFrame.MouseEnter, function()
            Hovering = true
        end)
        --
        Library:Connection(DragFrame.MouseLeave, function()
            if NewMouse then NewMouse:Destroy() NewMouse = nil end
            --
            UserInputService.MouseIconEnabled = true
            Hovering = false
        end)
        --
        Library:Connection(DragFrame.InputBegan, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                Dragging = true
                MouseLocation = UserInputService:GetMouseLocation()
                StartingSize = Object.Size
            end
        end)
        --
        Library:Connection(RunService.PreRender, function()
            if (Hovering or Dragging) and UseIcon then
                local MousePosition = UserInputService:GetMouseLocation()
                --
                UserInputService.MouseIconEnabled = false
                --
                if not NewMouse then
                    NewMouse = Library:CreateObject("ImageLabel", {
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Image = "rbxassetid://87982048533100",
                        BackgroundTransparency = 1,
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Name = "Transparency",
                        Size = UDim2.new(0, 35, 0, 35),
                        ZIndex = 10000,
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Parent = Library.UI.ScreenGUI
                    }, true)
                end
                --
                NewMouse.Position = UDim2.new(0, MousePosition.X, 0, MousePosition.Y)
            end
            --
            if Dragging then
                if Delay then task.delay(Delay, function()
                        Object.Size = UpdateSize()
                    end)
                else
                    Object.Size = UpdateSize()
                end
            end
        end)
        --
        Library:Connection(UserInputService.InputEnded, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 and Dragging then
                if NewMouse then NewMouse:Destroy() NewMouse = nil end
                --
                if UseParent then
                    for _, Child in Object.Parent:GetChildren() do
                        if Child:IsA("Frame") and Child ~= Object then
                            if Library:CheckFrameFirst(Object, Child) then
                                if Child.AbsoluteSize.Y >= (Object.Parent.AbsoluteSize.Y - Object.AbsoluteSize.Y) - 57 then
                                    Child.Size = UDim2.new(Child.Size.X.Scale, Child.Size.X.Offset, 0, math.max(50, (Object.Parent.AbsoluteSize.Y - Object.AbsoluteSize.Y) - 57))
                                end
                            end
                        end
                    end
                end
                --
                UserInputService.MouseIconEnabled = true
                Dragging = false
                Library.UI.Resizing = false
            end
        end)
    end
    --
    Library.__index = Library
    Library.Sections.__index = Library.Sections
    --
    local Sections = Library.Sections
    --
    function Library:ColorPicker(Options)
        Options = Library:Validate({
            Name = "Preview Color Picker",
            Default = Library.Theme.Default.Accent,
            Alpha = 0,
            AlphaBar = true,
            Parent = nil,
            MainUI = nil,
            TabUI = nil,
            Count = 1,
            Keybind = false,
            Flag = Library:NewFlag(),
            Callback = function() end,
        }, Options or {})
        --
        local Hue, Saturation, Value = Options.Default:ToHSV()
        --
        local ColorPicker = {
            Hover = false,
            Active = false,
            MouseDown = false,
            MainFrameHover = false,
            Color = Options.Default,
            SecondColor = Color3.fromRGB(math.max(math.floor(Options.Default.R * 255) - 14, 0), math.max(math.floor(Options.Default.G * 255) - 14, 0), math.max(math.floor(Options.Default.B * 255) - 14, 0)),
            Saturation = {Saturation, Value},
            Alpha = Options.Alpha,
            Hue = Hue,
            ActiveFrame = false,
            LastCopiedColor = {self.Color, self.Alpha},
            FrameOpened = false,
        }
        --
        Library.Flags[Options.Flag] = ColorPicker
        --
        Library.UI.TotalColorPickers += 1
        --
        if Options.Keybind then
            Options.Count += 1
        end
        --
        local ColorPickerOutline_1 = Library:CreateObject("Frame", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            AnchorPoint = Vector2.new(1, 0),
            Name = "ColorPickerOutline" .. Library.UI.TotalColorPickers,
            Position = UDim2.new(1, 0 - (Options.Count - 1) * 22, 0, 0),
            Size = UDim2.new(0, 17, 0, 9),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            Parent = Options.Parent
        })
        --
        local ColorPickerChecker = Library:CreateObject("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, 4),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 1),
            Visible = false,
            BorderSizePixel = 0,
            Parent = ColorPickerOutline_1
        })
        --
        local Button_9 = Library:CreateObject("TextButton", {
            FontFace = Library.UI.NewFont,
            TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "Button_9",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            BorderSizePixel = 0,
            TextTransparency = 1,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = ColorPickerOutline_1
        })
        --
        local ColorPickerTransparency = Library:CreateObject("ImageLabel", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Image = "rbxassetid://18249241978",
            ImageColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 1,
            Name = "Transparency",
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.new(0, 1, 0, 1),
            BorderSizePixel = 0,
            ZIndex = 3,
            ScaleType = Enum.ScaleType.Tile,
            TileSize = UDim2.new(0, 6, 0, 6),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = ColorPickerOutline_1
        })
        --
        local ColorPickerInline_1 = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Name = "ColorPickerInline_1",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundTransparency = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = ColorPickerOutline_1
        })
        --
        local UIGradient_24 = Library:CreateObject("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, ColorPicker.Color),
                ColorSequenceKeypoint.new(1, ColorPicker.SecondColor)
            },
            Parent = ColorPickerInline_1
        })
        --
        do -- Functions
            function ColorPicker:SetVisible(Bool)
                ColorPickerOutline_1.Visible = Bool
                --
                if Bool == false then
                    ColorPicker:RemoveFrame()
                end
            end
            --
            function ColorPicker:AddFrame()
                Library.UI.CurrentSelectedColorPicker = {ColorPicker = ColorPicker, ColorPickerOutline = ColorPickerOutline_1, Parent = Options.Parent}
                --
                Library.UI.OpenColorFrames += 1
                --
                local ColorPickerOutline = Library:CreateObject("Frame", {
                    Size = UDim2.new(0, 180, 0, 175),
                    Name = "ColorPickerFrame" .. Library.UI.TotalColorPickers,
                    Position = UDim2.new(0, 0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 250,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = Library.UI.ScreenGUI
                })
                --
                ColorPickerOutline.BackgroundTransparency = 1
                --
                local ColorPickerInline = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, -2, 1, -2),
                    Name = "ColorPickerInline",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 250,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(60, 60, 60),
                    Parent = ColorPickerOutline
                })
                --
                ColorPickerInline.BackgroundTransparency = 1
                --
                local ColorPickerMain = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, -2, 1, -2),
                    Name = "ColorPickerMain",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 250,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(40, 40, 40),
                    Parent = ColorPickerInline
                })
                --
                ColorPickerMain.BackgroundTransparency = 1
                --
                local MainPicker = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, -24, 1, -19),
                    Name = "MainPicker",
                    Position = UDim2.new(0, 2, 0, 2),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 250,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = ColorPickerMain
                })
                --
                MainPicker.BackgroundTransparency = 1
                --
                local Button_91 = Library:CreateObject("TextButton", {
                    FontFace = Library.UI.NewFont,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "Button_9",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextTransparency = 1,
                    ZIndex = 250,
                    TextSize = Library.UI.FontSize,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = MainPicker
                })
                --
                local MainPickerColor = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, -2, 1, -2),
                    Name = "MainPickerColor",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 250,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = MainPicker
                })
                --
                MainPickerColor.BackgroundTransparency = 1
                --
                local UIGradient_20 = Library:CreateObject("UIGradient", {
                    Rotation = 180,
                    Color = ColorSequence.new{
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 4)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
                    },
                    Parent = MainPickerColor
                })
                --
                local BackImage = Library:CreateObject("ImageLabel", {
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Image = "rbxassetid://13966897785",
                    BackgroundTransparency = 1,
                    Name = "BackImage",
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 250,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                    Parent = MainPickerColor
                })
                --
                BackImage.ImageTransparency = 1
                --
                local DraggingMainOutline = Library:CreateObject("Frame", {
                    Size = UDim2.new(0, 4, 0, 4),
                    Name = "DraggingMainOutline",
                    Position = UDim2.new(0, 0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 251,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = MainPicker
                })
                --
                DraggingMainOutline.BackgroundTransparency = 1
                --
                local DraggingMain = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, -2, 1, -2),
                    Name = "DraggingMain",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 251,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = DraggingMainOutline
                })
                --
                DraggingMain.BackgroundTransparency = 1
                --
                local SaturationSlider = Library:CreateObject("Frame", {
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    AnchorPoint = Vector2.new(0, 1),
                    Name = "SaturationSlider",
                    Position = UDim2.new(0, 2, 1, -2),
                    Size = UDim2.new(1, -24, 0, 12),
                    ZIndex = 250,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = ColorPickerMain
                })
                --
                SaturationSlider.BackgroundTransparency = 1
                --
                local Button_915241 = Library:CreateObject("TextButton", {
                    FontFace = Library.UI.NewFont,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "Button_9",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextTransparency = 1,
                    ZIndex = 250,
                    TextSize = Library.UI.FontSize,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = SaturationSlider
                })
                --
                local SaturationColor = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, -2, 1, -2),
                    Name = "SaturationColor",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 251,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = SaturationSlider
                })
                --
                SaturationColor.BackgroundTransparency = 1
                --
                local UIGradient_21 = Library:CreateObject("UIGradient", {
                    Color = ColorSequence.new{
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 4)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
                    },
                    Transparency = NumberSequence.new{
                        NumberSequenceKeypoint.new(0, 0.10000000149011612),
                        NumberSequenceKeypoint.new(0.5, 0.800000011920929),
                        NumberSequenceKeypoint.new(1, 1)
                    },
                    Rotation = 180,
                    Parent = SaturationColor
                })
                --
                local BackImage_1 = Library:CreateObject("ImageLabel", {
                    ScaleType = Enum.ScaleType.Tile,
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "BackImage_1",
                    TileSize = UDim2.new(0, 12, 0, 12),
                    Image = "rbxassetid://18249241978",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    ZIndex = 250,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                    Parent = SaturationSlider
                })
                --
                BackImage_1.ImageTransparency = 1
                --
                local DraggingSatOutline = Library:CreateObject("Frame", {
                    Size = UDim2.new(0, 4, 1, 0),
                    Name = "DraggingSatOutline",
                    Position = UDim2.new(0, 0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 251,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = SaturationSlider
                })
                --
                DraggingSatOutline.BackgroundTransparency = 1
                --
                local DraggingSatMain = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, -2, 1, -2),
                    Name = "DraggingSatMain",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 251,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = DraggingSatOutline
                })
                --
                DraggingSatMain.BackgroundTransparency = 1
                --
                local HueSlider = Library:CreateObject("Frame", {
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    AnchorPoint = Vector2.new(1, 0),
                    Name = "HueSlider",
                    Position = UDim2.new(1, -2, 0, 2),
                    Size = UDim2.new(0, 17, 1, -19),
                    ZIndex = 250,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = ColorPickerMain
                })
                --
                HueSlider.BackgroundTransparency = 1
                --
                local Button_9141 = Library:CreateObject("TextButton", {
                    FontFace = Library.UI.NewFont,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "Button_9",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextTransparency = 1,
                    ZIndex = 250,
                    TextSize = Library.UI.FontSize,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = HueSlider
                })
                --
                local BackImage_2 = Library:CreateObject("ImageLabel", {
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "BackImage_2",
                    TileSize = UDim2.new(0, 12, 0, 12),
                    Image = "rbxassetid://8180989234",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    ZIndex = 250,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                    Parent = HueSlider
                })
                --
                BackImage_2.ImageTransparency = 1
                --
                local DraggingHueOutline = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, 0, 0, 4),
                    Name = "DraggingHueOutline",
                    Position = UDim2.new(0, 0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 251,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = HueSlider
                })
                --
                DraggingHueOutline.BackgroundTransparency = 1
                --
                local DraggingHueMain = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, -2, 1, -2),
                    Name = "DraggingHueMain",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 251,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = DraggingHueOutline
                })
                --
                DraggingHueMain.BackgroundTransparency = 1
                --
                do -- Functions
                    function ColorPicker:UpdateSize()
                        ColorPickerOutline.Position = UDim2.new(0, ColorPickerOutline_1.AbsolutePosition.X, 0, (ColorPickerOutline_1.AbsolutePosition.Y + ColorPickerOutline_1.AbsoluteSize.Y + GuiService:GetGuiInset().Y + 2))
                    end
                    --
                    ColorPicker:UpdateSize()
                    --
                    Library:Connection(Options.MainUI:GetPropertyChangedSignal("AbsolutePosition"), ColorPicker.UpdateSize)
                    --
                    local StartingY = ColorPickerOutline_1.AbsolutePosition.Y
                    local MainUIStartingY = Options.MainUI.AbsolutePosition.Y
                    local StartingCanvasPosition = Options.Parent.Parent.CanvasPosition
                    --
                    Library:Connection(ColorPickerOutline_1:GetPropertyChangedSignal("AbsolutePosition"), function()
                        local CurrentY = ColorPickerOutline_1.AbsolutePosition.Y
                        local MainUICurrentY = Options.MainUI.AbsolutePosition.Y
                        local CurrentCanvasPosition = Options.Parent.Parent.CanvasPosition
                        --
                        if MainUICurrentY ~= MainUIStartingY then
                            MainUIStartingY = MainUICurrentY
                            StartingY = CurrentY
                            --
                            return
                        end
                        --
                        if CurrentCanvasPosition ~= StartingCanvasPosition then
                            StartingCanvasPosition = CurrentCanvasPosition
                            StartingY = CurrentY
                            --
                            return
                        end
                        --
                        if Library.UI.Resizing then
                            return
                        end
                        --
                        if CurrentY ~= StartingY then
                            ColorPicker:RemoveFrame(true)
                        end
                        --
                        StartingY = CurrentY
                    end)
                    --
                    Library:Connection(Options.MainUI:GetPropertyChangedSignal("AbsoluteSize"), function()
                        if ColorPicker.Active then
                            ColorPickerOutline.Visible = Library:ScrollingCheck(Options.Parent.Parent, ColorPickerChecker)
                        end
                        --
                        ColorPicker:UpdateSize()
                    end)
                    --
                    if Options.Parent.Parent:IsA("ScrollingFrame") then
                        Library:Connection(Options.Parent.Parent:GetPropertyChangedSignal("CanvasPosition"), function()
                            ColorPicker:UpdateSize()
                            --
                            if ColorPicker.Active then
                                ColorPickerOutline.Visible = Library:ScrollingCheck(Options.Parent.Parent, ColorPickerChecker)
                            end
                        end)
                    end
                    --
                    Library:Connection(Options.MainUI:GetPropertyChangedSignal("Visible"), function()
                        if not Options.MainUI.Visible then
                            ColorPickerOutline.Visible = false
                        else
                            ColorPickerOutline.Visible = ColorPicker.Active
                        end
                    end)
                    --
                    Library:Connection(Options.Parent.Parent:GetPropertyChangedSignal("Visible"), function()
                        if not Options.Parent.Parent.Visible then
                            ColorPickerOutline.Visible = false
                        else
                            ColorPickerOutline.Visible = ColorPicker.Active
                        end
                    end)
                    --
                    function ColorPicker:Update()
                        ColorPicker.Color = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Saturation[1], ColorPicker.Saturation[2])
                        ColorPicker.SecondColor = Color3.fromRGB(math.max(math.floor(ColorPicker.Color.R * 255) - 23, 0), math.max(math.floor(ColorPicker.Color.G * 255) - 23, 0), math.max(math.floor(ColorPicker.Color.B * 255) - 23, 0))
                        --
                        UIGradient_24.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, ColorPicker.Color), ColorSequenceKeypoint.new(1, ColorPicker.SecondColor)}
                        UIGradient_20.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, ColorPicker.Color), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))}
                        UIGradient_21.Color = ColorSequence.new{ColorSequenceKeypoint.new(0, ColorPicker.Color), ColorSequenceKeypoint.new(1, ColorPicker.Color)}
                        UIGradient_20.Color = ColorSequence.new{ColorSequenceKeypoint.new(0.000, Color3.fromHSV(ColorPicker.Hue, 1, 1)), ColorSequenceKeypoint.new(1.000, Color3.fromRGB(255, 255, 255))}
                        --
                        local MaxSaturationX = math.max(0, MainPickerColor.AbsoluteSize.X - DraggingMainOutline.AbsoluteSize.X) / MainPickerColor.AbsoluteSize.X
                        local MaxSaturationY = math.max(0, MainPickerColor.AbsoluteSize.Y - DraggingMainOutline.AbsoluteSize.Y) / MainPickerColor.AbsoluteSize.Y
                        local MaxAlpha = math.max(0, SaturationColor.AbsoluteSize.X - DraggingSatOutline.AbsoluteSize.X) / SaturationColor.AbsoluteSize.X
                        local MaxHue = math.max(0, BackImage_2.AbsoluteSize.Y - DraggingHueOutline.AbsoluteSize.Y) / BackImage_2.AbsoluteSize.Y
                        --
                        Library:TweenObject(DraggingMainOutline, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.fromScale(math.clamp(ColorPicker.Saturation[1], 0, MaxSaturationX), math.clamp(1 - ColorPicker.Saturation[2], 0, MaxSaturationY))})
                        Library:TweenObject(DraggingSatOutline, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(math.clamp(1 - ColorPicker.Alpha, 0, MaxAlpha), 0, 0, 0)})
                        Library:TweenObject(DraggingHueOutline, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(0, 0, math.clamp(ColorPicker.Hue, 0, MaxHue), 0)})
                        --
                        DraggingMain.BackgroundColor3 = ColorPicker.Color
                        DraggingSatMain.BackgroundColor3 = ColorPicker.Color
                        DraggingHueMain.BackgroundColor3 = ColorPicker.Color
                        ColorPickerInline_1.BackgroundTransparency = ColorPicker.Alpha
                        UIGradient_21.Transparency = NumberSequence.new{NumberSequenceKeypoint.new(0, 0.304 + (0.604 - 0.304) * ColorPicker.Alpha), NumberSequenceKeypoint.new(0.5, 0.7), NumberSequenceKeypoint.new(1, 1)}
                        --
                        Options.Callback(ColorPicker.Color, ColorPicker.Alpha)
                        Library.Flags[Options.Flag] = ColorPicker
                    end
                    --
                    function ColorPicker:Set(Color, Transparency)
                        if typeof(Color) == "table" then
                            ColorPicker.Color = Color3.fromHSV(Color[1], Color[2], Color[3])
                            ColorPicker.Alpha = Color[4]
                            ColorPicker.Hue = Color[1]
                            ColorPicker.Saturation[1] = Color[2]
                            ColorPicker.Saturation[2] = Color[3]
                            ColorPicker:Update()
                            Options.Callback(ColorPicker.Color, ColorPicker.Alpha)
                        elseif typeof(Color) == "Color3" then
                            local h, s, v = Color:ToHSV()
                            --
                            ColorPicker.Color = Color3.fromHSV(h, s, v)
                            ColorPicker.Alpha = Transparency or 1
                            ColorPicker.Hue = h
                            ColorPicker.Saturation[1] = s
                            ColorPicker.Saturation[2] = v
                            ColorPicker:Update()
                            Options.Callback(ColorPicker.Color, ColorPicker.Alpha)
                        end
                    end
                    --
                    function ColorPicker:Get()
                        return {Color = ColorPicker.Color, Transparency = ColorPicker.Alpha}
                    end
                    --
                    function ColorPicker:UpdateHue(Percentage)
                        local Percentage = typeof(Percentage) == "number" and math.clamp(Percentage, 0, 1) or 0
                        --
                        ColorPicker.Hue = Percentage
                        --
                        ColorPicker:Update()
                    end
                    --
                    function ColorPicker:UpdateAlpha(Percentage)
                        local Percentage = typeof(Percentage) == "number" and math.clamp(Percentage, 0, 1) or 0
                        --
                        ColorPicker.Alpha = Percentage
                        --
                        ColorPicker:Update()
                    end
                    --
                    function ColorPicker:UpdateSaturation(PercentageX, PercentageY)
                        local PercentageX = typeof(PercentageX) == "number" and math.clamp(PercentageX, 0, 1) or 0
                        local PercentageY = typeof(PercentageY) == "number" and math.clamp(PercentageY, 0, 1) or 0
                        --
                        ColorPicker.Saturation[1] = PercentageX
                        ColorPicker.Saturation[2] = 1 - PercentageY
                        --
                        ColorPicker:Update()
                    end
                end
                --
                do -- Connections
                    Library:Connection(Button_91.InputBegan, function(Input)
                        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                            Library.UI.DraggingGui = MainPickerColor
                            --
                            local InputPosition = Vector2.new(Input.Position.X, Input.Position.Y)
                            local Percentage = (InputPosition - MainPickerColor.AbsolutePosition) / MainPickerColor.AbsoluteSize
                            --
                            ColorPicker:UpdateSaturation(Percentage.X, Percentage.Y)
                        end
                    end)
                    --
                    Library:Connection(Button_915241.InputBegan, function(Input)
                        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                            Library.UI.DraggingGui = SaturationColor
                            --
                            local InputPosition = Vector2.new(Input.Position.X, Input.Position.Y)
                            local GuiPosition = SaturationColor.AbsolutePosition.X
                            local GuiSize = SaturationColor.AbsoluteSize.X
                            local Percentage = ((GuiPosition + GuiSize - InputPosition.X) / GuiSize)
                            --
                            ColorPicker:UpdateAlpha(Percentage)
                        end
                    end)
                    --
                    Library:Connection(Button_9141.InputBegan, function(Input)
                        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                            Library.UI.DraggingGui = BackImage_2
                            --
                            local InputPosition = Vector2.new(Input.Position.X, Input.Position.Y)
                            local Percentage = (InputPosition - BackImage_2.AbsolutePosition) / BackImage_2.AbsoluteSize
                            --
                            ColorPicker:UpdateHue(Percentage.Y)
                        end
                    end)
                    --
                    Library:Connection(UserInputService.InputChanged, function(Input)
                        if (Library.UI.DraggingGui ~= SaturationColor and Library.UI.DraggingGui ~= MainPickerColor and Library.UI.DraggingGui ~= BackImage_2) then return end
                        --
                        if not (UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) then
                            Library.UI.DraggingGui = nil
                            return
                        end
                        --
                        local InputPosition = Vector2.new(Input.Position.X, Input.Position.Y)
                        --
                        if (Input.UserInputType == Enum.UserInputType.MouseMovement) then
                            if Library.UI.DraggingGui == MainPickerColor then
                                local Percentage = (InputPosition - MainPickerColor.AbsolutePosition) / MainPickerColor.AbsoluteSize
                                --
                                ColorPicker:UpdateSaturation(Percentage.X, Percentage.Y)
                            end
                            --
                            if Library.UI.DraggingGui == SaturationColor then
                                local GuiPosition = SaturationColor.AbsolutePosition.X
                                local GuiSize = SaturationColor.AbsoluteSize.X
                                local Percentage = ((GuiPosition + GuiSize - InputPosition.X) / GuiSize)
                                --
                                ColorPicker:UpdateAlpha(Percentage)
                            end
                            --
                            if Library.UI.DraggingGui == BackImage_2 then
                                local Percentage = (InputPosition - BackImage_2.AbsolutePosition) / BackImage_2.AbsoluteSize
                                --
                                ColorPicker:UpdateHue(Percentage.Y)
                            end
                        end
                    end)
                end
                --
                ColorPicker:Update()
                Library:Fade(true, Library:GetObjectsTable(ColorPickerOutline, true), ColorPickerOutline, 0.1)
            end
            --
            function ColorPicker:RemoveFrame(Fast)
                local Fast = Fast or false
                --
                for Index, Value in Library.UI.ScreenGUI:GetChildren() do
                    if Value:IsA("Frame") and Value.Name == "ColorPickerFrame" .. Library.UI.TotalColorPickers then
                        if Fast then
                            Value:Destroy()
                        else
                            Library:Fade(false, Library:GetObjectsTable(Value, true), Value, 0.1)
                            --
                            task.delay(Library.UI.TweenSpeed, function()
                                Value:Destroy()
                            end)
                        end
                    end
                end
            end
            --
            function ColorPicker:FindFrame()
                for Index, Value in Library.UI.ScreenGUI:GetChildren() do
                    if Value:IsA("Frame") and Value.Name == "ColorPickerFrame" .. Library.UI.TotalColorPickers then
                        return true
                    end
                end
                --
                return false
            end
            --
            function ColorPicker:Toggle()
                if Library.UI.CurrentSelectedColorPicker and Library.UI.CurrentSelectedColorPicker.ColorPickerOutline.Name ~= ColorPickerOutline_1.Name then
                    Library.UI.CurrentSelectedColorPicker.ColorPicker:RemoveFrame()
                end
                --
                if not ColorPicker:FindFrame() then
                    ColorPicker.Active = true
                    ColorPicker:AddFrame()
                else
                    ColorPicker.Active = false
                    ColorPicker:RemoveFrame()
                end
            end
            --
            function ColorPicker:AddOtherFrame()
                Library.UI.CurrentSelectedColorPickerExtra = {ColorPicker = ColorPicker, ColorPickerObject = ColorPickerOutline_1, Parent = Options.Parent}
                --
                local KeybindModePickerOutline = Library:CreateObject("Frame", {
                    Name = "ColorPickerOutline" .. Library.UI.TotalColorPickers,
                    Position = UDim2.new(0, 0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(0, 100, 0, 55),
                    BorderSizePixel = 0,
                    ZIndex = 25,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = Library.UI.ScreenGUI
                })
                --
                local KeybindModePickerMain = Library:CreateObject("Frame", {
                    Name = "KeybindModePickerMain",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    ZIndex = 25,
                    BackgroundColor3 = Color3.fromRGB(35, 35, 35),
                    Parent = KeybindModePickerOutline
                })
                --
                KeybindModePickerOutline.BackgroundTransparency = 1
                KeybindModePickerMain.BackgroundTransparency = 1
                --
                local UIListLayout_9 = Library:CreateObject("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = KeybindModePickerMain
                })
                --
                function ColorPicker:UpdateSize()
                    KeybindModePickerOutline.Position = UDim2.new(0, ColorPickerOutline_1.AbsolutePosition.X - 2, 0, ColorPickerOutline_1.AbsolutePosition.Y + ColorPickerOutline_1.AbsoluteSize.Y + KeybindModePickerOutline.AbsoluteSize.Y - 4)
                end
                --
                ColorPicker:UpdateSize()
                --
                Library:Connection(Options.MainUI:GetPropertyChangedSignal("AbsolutePosition"), ColorPicker.UpdateSize)
                --
                local StartingY = ColorPickerOutline_1.AbsolutePosition.Y
                local MainUIStartingY = Options.MainUI.AbsolutePosition.Y
                local StartingCanvasPosition = Options.Parent.Parent.CanvasPosition
                --
                Library:Connection(ColorPickerOutline_1:GetPropertyChangedSignal("AbsolutePosition"), function()
                    local CurrentY = ColorPickerOutline_1.AbsolutePosition.Y
                    local MainUICurrentY = Options.MainUI.AbsolutePosition.Y
                    local CurrentCanvasPosition = Options.Parent.Parent.CanvasPosition
                    --
                    if MainUICurrentY ~= MainUIStartingY then
                        MainUIStartingY = MainUICurrentY
                        StartingY = CurrentY
                        --
                        return
                    end
                    --
                    if CurrentCanvasPosition ~= StartingCanvasPosition then
                        StartingCanvasPosition = CurrentCanvasPosition
                        StartingY = CurrentY
                        --
                        return
                    end
                    --
                    if Library.UI.Resizing then
                        return
                    end
                    --
                    if CurrentY ~= StartingY then
                        ColorPicker:RemoveOtherFrame(true)
                    end
                    --
                    StartingY = CurrentY
                end)
                --
                Library:Connection(Options.MainUI:GetPropertyChangedSignal("AbsoluteSize"), function()
                    if ColorPicker.ActiveFrame then
                        KeybindModePickerOutline.Visible = Library:ScrollingCheck(Options.Parent.Parent, ColorPickerChecker)
                    end
                    --
                    ColorPicker:UpdateSize()
                end)
                --
                if Options.Parent.Parent:IsA("ScrollingFrame") then
                    Library:Connection(Options.Parent.Parent:GetPropertyChangedSignal("CanvasPosition"), function()
                        ColorPicker:UpdateSize()
                        --
                        if ColorPicker.ActiveFrame then
                            KeybindModePickerOutline.Visible = Library:ScrollingCheck(Options.Parent.Parent, ColorPickerChecker)
                        end
                    end)
                end
                --
                for Index, Value in {"Copy", "Paste", "Reset"} do
                    local ModeItem = {
                        Active = false,
                        Hovering = false,
                    }
                    --
                    local Inactive = Library:CreateObject("TextLabel", {
                        FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
                        TextColor3 = Color3.fromRGB(208, 208, 208),
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Name = Value,
                        Text = Value,
                        RichText = true,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Size = UDim2.new(1, 0, 0, 17),
                        BorderSizePixel = 0,
                        TextSize = Library.UI.FontSize,
                        ZIndex = 25,
                        BackgroundColor3 = Color3.fromRGB(35, 35, 35),
                        Parent = KeybindModePickerMain
                    })
                    --
                    local Button_4 = Library:CreateObject("TextButton", {
                        FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
                        TextColor3 = Color3.fromRGB(0, 0, 0),
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Name = "Button_4",
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 1, 0),
                        BorderSizePixel = 0,
                        TextTransparency = 1,
                        TextSize = Library.UI.FontSize,
                        ZIndex = 25,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Parent = Inactive
                    })
                    --
                    local UIPadding_48 = Library:CreateObject("UIPadding", {
                        PaddingLeft = UDim.new(0, 8),
                        Parent = Inactive
                    })
                    --
                    Inactive.TextTransparency = 1
                    --
                    do -- Functions
                        function ModeItem:Activate()
                            if not ModeItem.Active then
                                ModeItem.Active = true
                                --
                                Inactive.Text = "<b>" .. Value .. "</b>"
                                Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Library.Theme.Default.Accent})
                                --
                                if Value == "Copy" then
                                    Library.UI.LastCopiedColor = {Color = ColorPicker.Color, Alpha = ColorPicker.Alpha}
                                elseif Value == "Paste" then
                                    if Library.UI.LastCopiedColor then
                                        ColorPicker:Set(Library.UI.LastCopiedColor.Color, Library.UI.LastCopiedColor.Alpha)
                                    end
                                elseif Value == "Reset" then
                                    ColorPicker:Set(Options.Default, Options.Alpha)
                                end
                                --
                                ColorPicker:RemoveOtherFrame()
                            end
                        end
                        --
                        function ModeItem:Deactivate()
                            if ModeItem.Active then
                                ModeItem.Active = false
                                ModeItem.Hovering = false
                                Inactive.Text = Value
                                Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(205, 205, 205)})
                            end
                        end
                    end
                    --
                    do -- Connections
                        Library:Connection(Button_4.MouseButton1Click, function()
                            ModeItem:Activate()
                        end)
                        --
                        Library:Connection(Inactive.MouseEnter, function()
                            Inactive.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                            --
                            if ModeItem.Active then return end
                            --
                            Inactive.Text = "<b>" .. Value .. "</b>"
                        end)
                        --
                        Library:Connection(Inactive.MouseLeave, function()
                            Inactive.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                            --
                            if ModeItem.Active then return end
                            --
                            Inactive.Text = Value
                            Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(205, 205, 205)})
                        end)
                    end
                end
                --
                Library:Fade(true, Library:GetObjectsTable(KeybindModePickerOutline, true), KeybindModePickerOutline, 0.1)
            end
            --
            function ColorPicker:RemoveOtherFrame(Fast)
                local Fast = Fast or false
                --
                for Index, Value in Library.UI.ScreenGUI:GetChildren() do
                    if Value:IsA("Frame") and Value.Name == "ColorPickerOutline" .. Library.UI.TotalColorPickers then
                        if Fast then
                            Value:Destroy()
                        else
                            Library:Fade(false, Library:GetObjectsTable(Value, true), Value, 0.1)
                            --
                            task.delay(Library.UI.TweenSpeed, function()
                                Value:Destroy()
                            end)
                        end
                    end
                end
            end
            --
            function ColorPicker:FindOtherFrame()
                for Index, Value in Library.UI.ScreenGUI:GetChildren() do
                    if Value:IsA("Frame") and Value.Name == "ColorPickerOutline" .. Library.UI.TotalColorPickers then
                        return true
                    end
                end
                --
                return false
            end
            --
            function ColorPicker:ToggleOtherFrame()
                if Library.UI.CurrentSelectedColorPickerExtra and Library.UI.CurrentSelectedColorPickerExtra.ColorPickerObject.Name ~= ColorPickerOutline_1.Name then
                    Library.UI.CurrentSelectedColorPickerExtra.ColorPicker:RemoveFrame()
                end
                --
                if not ColorPicker:FindOtherFrame() then
                    ColorPicker.ActiveFrame = true
                    ColorPicker:AddOtherFrame()
                else
                    ColorPicker.ActiveFrame = false
                    ColorPicker:RemoveOtherFrame()
                end
            end
        end
        --
        do -- Connections
            Library:Connection(Button_9.MouseButton2Click, function()
                ColorPicker:ToggleOtherFrame()
            end)
            --
            Library:Connection(Button_9.MouseButton1Click, function()
                ColorPicker:Toggle()
            end)
        end
        --
        ColorPicker:AddFrame()
        ColorPicker:Update()
        ColorPicker:RemoveFrame()
        --
        return ColorPicker
    end
    --
    function Library:Keybind(Options)
        Options = Library:Validate({
            Default = Enum.KeyCode.Backspace,
            Mode = "Toggle",
            UseMode = true,
            HideFromList = false,
            Blacklisted = {},
            Parent = nil,
            Toggle = nil,
            MainUI = nil,
            Hiding = false,
            ToggleState = false,
            Flag = Library.NewFlag(),
            Count = 1,
            ChangeToggle = false,
            Callback = function() end,
        }, Options or {})
        --
        if Options.Toggle == nil then return end
        --
        local Keybind = {
            Hover = false,
            ActiveFrame = false,
            Keybind = Options.Default,
            RegKeybind = nil,
            State = false,
            SelectingKeybind = false,
            Toggle = false,
            Connection = nil,
            Mode = Options.Mode,
            ConfigKeybind = nil,
            Current = {},
            CurrentMode = nil,
            Hiding = false,
        }
        --
        Library.Flags[Options.Flag] = Keybind
        Library.UI.TotalKeybindModes += 1
        --
        local KeybindObject = Library:CreateObject("TextLabel", {
            FontFace = Font.new("rbxassetid://12187371840", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            TextColor3 = Color3.fromRGB(117, 117, 117),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Text = "[-]",
            Name = "KeybindOutline" .. Library.UI.TotalKeybindModes,
            AnchorPoint = Vector2.new(1, 0),
            BorderSizePixel = 0,
            Size = UDim2.new(0, 16, 0, 7),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, 0 - (Options.Count - 1) * 22, 0, 0),
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 3,
            TextStrokeTransparency = 0,
            TextSize = 9,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = Options.Parent
        })
        --
        local KeybindChecker = Library:CreateObject("Frame", {
            Position = UDim2.new(0, 0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 1),
            Visible = false,
            BorderSizePixel = 0,
            Parent = KeybindObject
        })
        --
        local Button_4 = Library:CreateObject("TextButton", {
            FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "Button_4",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            BorderSizePixel = 0,
            TextTransparency = 1,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = KeybindObject
        })
        --
        local UserInputTypeBinds = {"MouseButton1", "MouseButton2", "MouseButton3"}
        --
        do -- Functions
            function Keybind:SetVisible(Bool)
                local OldValues = Library.Objects[KeybindObject]
                --
                Keybind.Hiding = not Bool
                --
                if Bool then
                    Library.Objects[KeybindObject] = {KeybindObject, OldValues[2], true}
                end
                --
                Library:Fade(Bool, Library:GetObjectsTable(KeybindObject), KeybindObject, 0.075)
                Library:TweenObject(KeybindObject, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Bool and UDim2.new(1, 0, 0, 8) or UDim2.new(1, 0, 0, -10)}, function()
                    if not Bool then
                        Library.Objects[KeybindObject] = {KeybindObject, OldValues[2], false}
                    end
                end)
            end
            --
            function Keybind:Set(Key)
                if Keybind.Hiding then return end
                if typeof(Key) == "boolean" then return end
                --
                if typeof(Key) == "EnumItem" then
                    Keybind.RegKeybind = Key
                elseif typeof(Key) == "string" then
                    if table.find(UserInputTypeBinds, Key) then
                        Keybind.RegKeybind = Enum.UserInputType[Key]
                        Key = Enum.UserInputType[Key]
                    else
                        Keybind.RegKeybind = Enum.KeyCode[Key]
                        Key = Enum.KeyCode[Key]
                    end
                end
                --
                if typeof(Key) == "string" then
                    if Key:find("KEY") then
                        Key = Enum.KeyCode[Key:gsub("KEY_", "")]
                    elseif Key:find("Input") then
                        Key = Enum.UserInputType[Key:gsub("Input_", "")]
                    end
                end
                --
                local ValidKey = false
                local KeyString = ""
                --
                if table.find(Options.Blacklisted, Key) then
                    Key = nil
                end
                --
                if Key then
                    if ((Key.EnumType == Enum.KeyCode and UserInputService:GetStringForKeyCode(Key) ~= "") or Library.UI.Keys[Key]) then
                        ValidKey = true
                        KeyString = Library.UI.Keys[Key] or UserInputService:GetStringForKeyCode(Key)
                    end
                end
                --
                if ValidKey then
                    Keybind.Keybind = KeyString
                    KeybindObject.Text = "[" .. KeyString:upper() .. "]"
                    --
                    Options.Callback(Key)
                    Library.Flags[Options.Flag] = Keybind
                else
                    Keybind.Keybind = "[-]"
                    KeybindObject.Text = Keybind.Keybind
                end
                --
                Library:TweenObject(KeybindObject, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(117, 117, 117)})
                KeybindObject.Size = UDim2.new(0, KeybindObject.TextBounds.X + 2, 0, 7)
            end
            --
            function Keybind:Toggle(Bool)
                if Keybind.Hiding then return end
                --
                if Bool == nil then
                    Keybind.State = not Keybind.State
                else
                    Keybind.State = Bool
                end
                --
                if not Options.HideFromList then
                    if Keybind.State then
                        --Library:AddKeybindFrame(Keybind.Mode, Options.Toggle:GetName(), Keybind.Keybind, Options.Toggle:GetSection())
                    else
                        --Library:RemoveKeybindFrame(Options.Toggle:GetName(), Options.Toggle:GetSection())
                    end
                end
                --
                if Options.Toggle.GetFlag then
                    Library.Flags[Options.Toggle:GetFlag()] = Keybind
                end
                --
                if Options.ChangeToggle then
                    -- viuslaly toggle the UI element and update its state
                    Options.Toggle:Set(Keybind.State)
                else
                    Options.Toggle:GetCallback(Keybind.State)
                end
            end
            --
            task.delay(1, function()
                if not Keybind.RegKeybind then Keybind:Set(Options.Default) end
            end)
            --
            function Keybind:Get()
                if not Keybind.RegKeybind then return nil end
                local KeyString = Keybind.RegKeybind.EnumType == Enum.KeyCode and tostring(Keybind.RegKeybind):match("^Enum%.KeyCode%.(.+)$") or tostring(Keybind.RegKeybind):match("^Enum%.UserInputType%.(.+)$")
                --
                return KeyString
            end
            --
            function Keybind:Active()
                return (Keybind.Keybind:lower() == "[-]" and true or Keybind.State)
            end
            --
            if Options.Mode == "Always on" then
                Keybind:Toggle(true)
            end
            --
            function Keybind:SetMode(Mode)
                Keybind.Mode = Mode
                --
                if Mode == "Always on" then
                    if Mode == "Always on" then
                        Keybind:Toggle(true)
                    end
                    --
                    if not Keybind.State then
                        Keybind.State = true
                        --
                        --Library:AddKeybindFrame(Mode, Options.Toggle:GetName(), Keybind.Keybind, Options.Toggle:GetSection())
                    else
                        --Library:UpdateKeybindFrame(Mode, Options.Toggle:GetName(), Keybind.Keybind, Options.Toggle:GetSection())
                    end
                elseif Mode == "Toggle" then
                    if Keybind.State then
                        --Library:UpdateKeybindFrame(Mode, Options.Toggle:GetName(), Keybind.Keybind, Options.Toggle:GetSection())
                    end
                elseif Mode == "On hotkey" then
                    Keybind.State = false
                    --
                    --Library:RemoveKeybindFrame(Options.Toggle:GetName(), Options.Toggle:GetSection())
                end
            end
            --
            function Keybind:AddFrame()
                Library.UI.CurrentSelectedKeybindMode = {Keybind = Keybind, KeybindObject = KeybindObject, Parent = Options.Parent}
                --
                local KeybindModePickerOutline = Library:CreateObject("Frame", {
                    Name = "KeybindModePickerOutline" .. Library.UI.TotalKeybindModes,
                    Position = UDim2.new(0, 0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(0, 100, 0, 55),
                    BorderSizePixel = 0,
                    ZIndex = 25,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = Library.UI.ScreenGUI
                })
                --
                local KeybindModePickerMain = Library:CreateObject("Frame", {
                    Name = "KeybindModePickerMain",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    ZIndex = 25,
                    BackgroundColor3 = Color3.fromRGB(35, 35, 35),
                    Parent = KeybindModePickerOutline
                })
                --
                KeybindModePickerOutline.BackgroundTransparency = 1
                KeybindModePickerMain.BackgroundTransparency = 1
                --
                local UIListLayout_9 = Library:CreateObject("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = KeybindModePickerMain
                })
                --
                function Keybind:UpdateSize()
                    KeybindModePickerOutline.Position = UDim2.new(0, KeybindObject.AbsolutePosition.X , 0, KeybindObject.AbsolutePosition.Y + KeybindObject.AbsoluteSize.Y + KeybindModePickerOutline.AbsoluteSize.Y - 2)
                end
                --
                Keybind:UpdateSize()
                --
                Library:Connection(Options.MainUI:GetPropertyChangedSignal("AbsolutePosition"), Keybind.UpdateSize)
                --
                local StartingY = KeybindObject.AbsolutePosition.Y
                local MainUIStartingY = Options.MainUI.AbsolutePosition.Y
                local StartingCanvasPosition = Options.Parent.Parent.CanvasPosition
                --
                Library:Connection(KeybindObject:GetPropertyChangedSignal("AbsolutePosition"), function()
                    local CurrentY = KeybindObject.AbsolutePosition.Y
                    local MainUICurrentY = Options.MainUI.AbsolutePosition.Y
                    local CurrentCanvasPosition = Options.Parent.Parent.CanvasPosition
                    --
                    if MainUICurrentY ~= MainUIStartingY then
                        MainUIStartingY = MainUICurrentY
                        StartingY = CurrentY
                        --
                        return
                    end
                    --
                    if CurrentCanvasPosition ~= StartingCanvasPosition then
                        StartingCanvasPosition = CurrentCanvasPosition
                        StartingY = CurrentY
                        --
                        return
                    end
                    --
                    if Library.UI.Resizing then
                        return
                    end
                    --
                    if CurrentY ~= StartingY then
                        Keybind:RemoveFrame(true)
                    end
                    --
                    StartingY = CurrentY
                end)
                --
                Library:Connection(Options.MainUI:GetPropertyChangedSignal("AbsoluteSize"), function()
                    if Keybind.ActiveFrame then
                        KeybindModePickerOutline.Visible = Library:ScrollingCheck(Options.Parent.Parent, KeybindChecker)
                    end
                    --
                    Keybind:UpdateSize()
                end)
                --
                Library:Connection(KeybindObject:GetPropertyChangedSignal("AbsoluteSize"), function()
                    Keybind:UpdateSize()
                end)
                --
                if Options.Parent.Parent:IsA("ScrollingFrame") then
                    Library:Connection(Options.Parent.Parent:GetPropertyChangedSignal("CanvasPosition"), function()
                        Keybind:UpdateSize()
                        --
                        if Keybind.ActiveFrame then
                            KeybindModePickerOutline.Visible = Library:ScrollingCheck(Options.Parent.Parent, KeybindChecker)
                        end
                    end)
                end
                --
                for Index, Value in {"Always on", "On hotkey", "Toggle"} do
                    local ModeItem = {
                        Active = false,
                        Hovering = false,
                    }
                    --
                    local Inactive = Library:CreateObject("TextLabel", {
                        FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
                        TextColor3 = Color3.fromRGB(208, 208, 208),
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Name = Value,
                        Text = Value,
                        RichText = true,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Size = UDim2.new(1, 0, 0, 17),
                        BorderSizePixel = 0,
                        TextSize = Library.UI.FontSize,
                        ZIndex = 25,
                        BackgroundColor3 = Color3.fromRGB(35, 35, 35),
                        Parent = KeybindModePickerMain
                    })
                    --
                    local Button_4 = Library:CreateObject("TextButton", {
                        FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
                        TextColor3 = Color3.fromRGB(0, 0, 0),
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Name = "Button_4",
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 1, 0),
                        BorderSizePixel = 0,
                        TextTransparency = 1,
                        TextSize = Library.UI.FontSize,
                        ZIndex = 25,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Parent = Inactive
                    })
                    --
                    local UIPadding_48 = Library:CreateObject("UIPadding", {
                        PaddingLeft = UDim.new(0, 8),
                        Parent = Inactive
                    })
                    --
                    Inactive.TextTransparency = 1
                    --
                    do -- Functions
                        function ModeItem:Activate()
                            if not ModeItem.Active then
                                if Keybind.CurrentMode ~= nil then
                                    Keybind.CurrentMode:Deactivate()
                                end
                                --
                                ModeItem.Active = true
                                --
                                Keybind.Mode = Value
                                Keybind.CurrentMode = ModeItem
                                --
                                Inactive.Text = "<b>" .. Value .. "</b>"
                                Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Library.Theme.Default.Accent})
                                --
                                if Value == "Always on" then
                                    if Keybind.Mode == "Always on" then
                                        Keybind:Toggle(true)
                                    end
                                    --
                                    if not Keybind.State then
                                        Keybind.State = true
                                        --
                                        --Library:AddKeybindFrame(Value, Options.Toggle:GetName(), Keybind.Keybind, Options.Toggle:GetSection())
                                    else
                                        --Library:UpdateKeybindFrame(Value, Options.Toggle:GetName(), Keybind.Keybind, Options.Toggle:GetSection())
                                    end
                                elseif Value == "Toggle" then
                                    if Keybind.State then
                                        --Library:UpdateKeybindFrame(Value, Options.Toggle:GetName(), Keybind.Keybind, Options.Toggle:GetSection())
                                    end
                                elseif Value == "On hotkey" then
                                    Keybind.State = false
                                    --
                                    --Library:RemoveKeybindFrame(Options.Toggle:GetName(), Options.Toggle:GetSection())
                                end
                            end
                        end
                        --
                        function ModeItem:Deactivate()
                            if ModeItem.Active then
                                ModeItem.Active = false
                                ModeItem.Hovering = false
                                Inactive.Text = Value
                                Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(205, 205, 205)})
                            end
                        end
                    end
                    --
                    do -- Connections
                        Library:Connection(Button_4.MouseButton1Click, function()
                            ModeItem:Activate()
                        end)
                        --
                        Library:Connection(Inactive.MouseEnter, function()
                            Inactive.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                            --
                            if ModeItem.Active then return end
                            --
                            Inactive.Text = "<b>" .. Value .. "</b>"
                        end)
                        --
                        Library:Connection(Inactive.MouseLeave, function()
                            Inactive.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                            --
                            if ModeItem.Active then return end
                            --
                            Inactive.Text = Value
                            Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(205, 205, 205)})
                        end)
                    end
                    --
                    if Value == Keybind.Mode then
                        ModeItem:Activate()
                    end
                end
                --
                Library:Fade(true, Library:GetObjectsTable(KeybindModePickerOutline, true), KeybindModePickerOutline, 0.1)
            end
            --
            function Keybind:RemoveFrame(Fast)
                local Fast = Fast or false
                --
                for Index, Value in Library.UI.ScreenGUI:GetChildren() do
                    if Value:IsA("Frame") and Value.Name == "KeybindModePickerOutline" .. Library.UI.TotalKeybindModes then
                        if Fast then
                            Value:Destroy()
                        else
                            Library:Fade(false, Library:GetObjectsTable(Value, true), Value, 0.1)
                            --
                            task.delay(Library.UI.TweenSpeed, function()
                                Value:Destroy()
                            end)
                        end
                    end
                end
            end
            --
            function Keybind:FindFrame()
                for Index, Value in Library.UI.ScreenGUI:GetChildren() do
                    if Value:IsA("Frame") and Value.Name == "KeybindModePickerOutline" .. Library.UI.TotalKeybindModes then
                        return true
                    end
                end
                --
                return false
            end
            --
            function Keybind:ToggleFrame()
                Library:TweenObject(KeybindObject, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(176, 176, 176)})
                --
                if Library.UI.CurrentSelectedKeybindMode and Library.UI.CurrentSelectedKeybindMode.KeybindObject.Name ~= KeybindObject.Name then
                    Library.UI.CurrentSelectedKeybindMode.Keybind:RemoveFrame()
                    --
                    Library:TweenObject(Library.UI.CurrentSelectedKeybindMode.KeybindObject, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(117, 117, 117)})
                end
                --
                if not Keybind:FindFrame() then
                    Keybind.ActiveFrame = true
                    Keybind:AddFrame()
                else
                    Keybind.ActiveFrame = false
                    Keybind:RemoveFrame()
                end
            end
        end
        --
        do -- Connections
            Library:Connection(KeybindObject.MouseEnter, function()
                if Keybind.SelectingKeybind then return end
                --
                Library:TweenObject(KeybindObject, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(176, 176, 176)})
            end)
            --
            Library:Connection(KeybindObject.MouseLeave, function()
                if Keybind.SelectingKeybind then return end
                --
                Library:TweenObject(KeybindObject, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(117, 117, 117)})
            end)
            --
            Library:Connection(Button_4.MouseButton2Click, function()
                if not Options.UseMode then return end
                --
                Keybind:ToggleFrame()
            end)
            --
            Library:Connection(Button_4.MouseButton1Click, function()
                if Keybind.Connection then
                    Keybind.Connection:Disconnect()
                end
                --
                Keybind.SelectingKeybind = true
                --
                Library:TweenObject(KeybindObject, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(255, 0, 0)})
                --
                Keybind.Connection = Library:Connection(UserInputService.InputBegan, function(Input)
                    Keybind:Set(Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode or Input.UserInputType)
                    --
                    if Keybind.Connection then
                        Keybind.Connection:Disconnect()
                        --
                        task.delay(0.1, function()
                            Keybind.Connection = nil
                            Keybind.SelectingKeybind = false
                        end)
                    end
                end)
            end)
            --
            Library:Connection(UserInputService.InputBegan, function(Input, Proccessed)
                if Proccessed then return end
                --
                if (Input.UserInputType == Enum.UserInputType.Keyboard and Keybind.Keybind ~= "[-]" and Input.KeyCode == Keybind.RegKeybind) or (Input.UserInputType == Enum.UserInputType.MouseButton1 and Keybind.Keybind == "MB1") or (Input.UserInputType == Enum.UserInputType.MouseButton2 and Keybind.Keybind == "MB2") or (Input.UserInputType == Enum.UserInputType.MouseButton3 and Keybind.Keybind == "MMB") then
                    if Keybind.Mode == "Always on" then
                        Keybind:Toggle(true)
                    else
                        Keybind:Toggle()
                    end
                end
            end)
            --
            Library:Connection(UserInputService.InputEnded, function(Input, Proccessed)
                if Proccessed then return end
                --
                if Keybind.Mode == "On hotkey" then
                    if (Input.UserInputType == Enum.UserInputType.Keyboard and Keybind.Keybind ~= "[-]" and Input.KeyCode == Keybind.RegKeybind) or (Input.UserInputType == Enum.UserInputType.MouseButton1 and Keybind.Keybind == "MB1") or (Input.UserInputType == Enum.UserInputType.MouseButton2 and Keybind.Keybind == "MB2") or (Input.UserInputType == Enum.UserInputType.MouseButton3 and Keybind.Keybind == "MMB") then
                        Keybind:Toggle()
                    end
                end
            end)
        end
        --
        if Options.Hiding then
            Keybind:SetVisible(false)
        end
        --
        return Keybind
    end
    --
    -- Close an open dropdown on an outside click. Hover takes priority over
    -- coordinate checks because safe-area insets can shift pointer coordinates.
    function Library:OVXDismissPopupsAt(point)
        local function contains(gui)
            if not gui or not gui.Parent then return false end
            local p, size = gui.AbsolutePosition, gui.AbsoluteSize
            return point.X >= p.X and point.X < p.X + size.X and point.Y >= p.Y and point.Y < p.Y + size.Y
        end
        for _, popup in ipairs(self.Popups) do
            if popup.Open and popup.OVXAnchor and popup.OVXPopup then
                local onAnchor, onPopup = contains(popup.OVXAnchor), contains(popup.OVXPopup)
                if not popup.OVXPopupHovered and not onPopup and not onAnchor then popup:Toggle(true) end
            end
        end
    end
    function Library:MultiBox(Options)
        Options = Library:Validate({
            Default = "None",
            Name = "Preview MultiBox",
            Content = {},
            Parent = nil,
            MainUI = nil,
            Hiding = false,
            TabUI = nil,
            Risky = false,
            Flag = Library.NewFlag(),
            Callback = function() end
        }, Options or {})
        --
        local MultiBox = {
            Open = false,
            Hover = false,
            Items = {},
            Scrollable = false,
            Value = {},
            SelectedOrder = {},
            AllItems = {},
        }
        --
        Library.Flags[Options.Flag] = MultiBox
        Options.Callback(Options.Default)
        --
        local PreviewMultiBox_5 = Library:CreateObject("Frame", {
            Name = "PreviewMultiBox_5",
            BackgroundTransparency = 1,
            Size = Options.Name == "" and UDim2.new(1, 0, 0, 20) or UDim2.new(1, 0, 0, 31),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = Options.Parent
        })
        MultiBox.OVXRow = PreviewMultiBox_5
        MultiBox.OVXFlag = Options.Flag
        MultiBox.OVXName = Options.Name
        Library.OVXControls = Library.OVXControls or {}
        table.insert(Library.OVXControls, MultiBox)
        --
        local MultiBoxOutline_5 = Library:CreateObject("Frame", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            AnchorPoint = Vector2.new(0, 1),
            Name = "MultiBoxOutline_5",
            Position = UDim2.new(0, -1, 1, 0),
            Size = UDim2.new(1, -19, 0, 20),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            Parent = PreviewMultiBox_5
        })
        --
        local MultiBoxChecker = Library:CreateObject("Frame", {
            Name = "MultiBoxChecker",
            Position = UDim2.new(0, 0, 1, 0),
            Visible = false,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 1),
            BorderSizePixel = 0,
            Parent = MultiBoxOutline_5
        })
        --
        local MultiBoxBack_5 = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Name = "MultiBoxBack_5",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(220, 220, 220),
            Parent = MultiBoxOutline_5
        })
        --
        local MultiBoxArrow = Library:CreateObject("ImageLabel", {
            ImageColor3 = Color3.fromRGB(151, 151, 151),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "MultiBoxArrow",
            Image = "rbxassetid://15556784588",
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -11, 0, 6),
            Size = UDim2.new(0, 5, 0, 4),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = MultiBoxBack_5
        })
        --
        local UIGradient_34 = Library:CreateObject("UIGradient", {
            Rotation = -90,
            Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.fromRGB(39, 39, 39)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 35, 35))
            },
            Parent = MultiBoxBack_5
        })
        --
        local MultiBoxValue_5 = Library:CreateObject("TextLabel", {
            FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            TextColor3 = Color3.fromRGB(152, 152, 152),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Text = "None",
            Name = "MultiBoxValue_5",
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 3,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = MultiBoxBack_5
        })
        --
        local UIPadding_87 = Library:CreateObject("UIPadding", {
            PaddingLeft = UDim.new(0, 5),
            Parent = MultiBoxValue_5
        })
        --
        local Button_44 = Library:CreateObject("TextButton", {
            FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "Button_44",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            BorderSizePixel = 0,
            TextTransparency = 1,
            TextSize = 14,
            ZIndex = 5,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = MultiBoxOutline_5
        })
        --
        local MultiBoxName_5 = Library:CreateObject("TextLabel", {
            FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            TextColor3 = Library.Theme.Default.TextColor,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Text = Options.Name,
            Name = "MultiBoxName_5",
            ZIndex = 3,
            Size = UDim2.new(1, -19, 1, 0),
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 0, 0, -4),
            TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = PreviewMultiBox_5
        })
        --
        local UIPadding_88 = Library:CreateObject("UIPadding", {
            PaddingLeft = UDim.new(0, 20),
            Parent = PreviewMultiBox_5
        })
        --
        local MultiBoxMainOutline = Library:CreateObject("Frame", {
            Name = "MultiBoxMainOutline",
            Position = UDim2.new(0, 0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 10,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            Parent = Library.UI.ScreenGUI
        })
        -- Keep the original fade properties even if a yielding default
        -- callback or another UI cleanup removes this record during setup.
        local popupRecord = Library.Objects[MultiBoxMainOutline] or {MultiBoxMainOutline, {BackgroundTransparency = 0}, false}
        --
        local MultiBoxMain = Library:CreateObject("ScrollingFrame", {
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = Color3.fromRGB(90, 90, 90),
            Name = "MultiBoxMain",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, -2, 1, -2),
            BorderSizePixel = 0,
            ZIndex = 10,
            ClipsDescendants = true,
            BackgroundColor3 = Color3.fromRGB(35, 35, 35),
            Parent = MultiBoxMainOutline
        })
        --
        MultiBox.OVXAnchor, MultiBox.OVXPopup = MultiBoxOutline_5, MultiBoxMainOutline
        Library:Connection(MultiBoxMainOutline.MouseEnter, function() MultiBox.OVXPopupHovered = true end, "MultiBox popup hover")
        Library:Connection(MultiBoxMainOutline.MouseLeave, function() MultiBox.OVXPopupHovered = false end, "MultiBox popup leave")
        MultiBoxMainOutline.BackgroundTransparency = 1
        MultiBoxMain.BackgroundTransparency = 1
        --
        local UIListLayout_9 = Library:CreateObject("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = MultiBoxMain
        })
        --
        do -- Functions
            function MultiBox:Set(Values)
                if type(Values) ~= "table" then return end
                if Options.Dynamic then
                    MultiBox.Pending = {}
                    for _, value in ipairs(Values) do
                        if type(value) == "string" and not MultiBox.AllItems[value] then MultiBox.Pending[value] = true end
                    end
                end
                for name, item in pairs(MultiBox.AllItems) do
                    if table.find(Values, name) then item:Activate() else item:Deactivate() end
                end
            end
            --
            function MultiBox:Get()
                if not Options.Dynamic or not MultiBox.Pending then return MultiBox.Value end
                local result = table.clone(MultiBox.Value)
                for value in pairs(MultiBox.Pending) do table.insert(result, value) end
                return result
            end
            --
            function MultiBox:SetVisible(Bool)
                if not Bool and MultiBox.Open then MultiBox:Toggle(true) end
                local OldValues = Library.Objects[PreviewMultiBox_5]
                --
                MultiBox.Hiding = not Bool
                --
                if Bool then
                    Library.Objects[PreviewMultiBox_5] = {PreviewMultiBox_5, OldValues[2], true}
                end
                --
                Library:Fade(Bool, Library:GetObjectsTable(PreviewMultiBox_5), PreviewMultiBox_5, 0.075)
                Library:TweenObject(PreviewMultiBox_5, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Bool and (Options.Name == "" and UDim2.new(1, 0, 0, 20) or UDim2.new(1, 0, 0, 31)) or UDim2.new(1, 0, 0, -10)}, function()
                    if not Bool and MultiBox.Hiding then
                        Library.Objects[PreviewMultiBox_5] = {PreviewMultiBox_5, OldValues[2], false}
                    end
                end)
            end
            --
            function MultiBox:AddValue(Value)
                if MultiBox.AllItems[Value] then return end
                if not table.find(Options.Content, Value) then table.insert(Options.Content, Value) end
                local Item = {
                    Active = false,
                    Hovering = false,
                }
                --
                MultiBox.Items[Value] = Item
                MultiBox.AllItems[Value] = Item
                --
                local Inactive = Library:CreateObject("TextLabel", {
                    FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
                    TextColor3 = Color3.fromRGB(208, 208, 208),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = Value,
                    Text = Value,
                    RichText = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0,
                    TextSize = Library.UI.FontSize,
                    ZIndex = 10,
                    BackgroundColor3 = Color3.fromRGB(35, 35, 35),
                    Parent = MultiBoxMain
                })
                --
                local Button_4 = Library:CreateObject("TextButton", {
                    FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "Button_4",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextTransparency = 1,
                    TextSize = Library.UI.FontSize,
                    ZIndex = 11,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = Inactive
                })
                --
                local UIPadding_48 = Library:CreateObject("UIPadding", {
                    PaddingLeft = UDim.new(0, 8),
                    Parent = Inactive
                })
                --
                Inactive.TextTransparency = 1
                --
                do -- Functions
                    function Item:GetSelectedItems()
                        local SelectedItems = {}
                        --
                        for _, Item in MultiBox.SelectedOrder do
                            if MultiBox.Items[Item] then
                                table.insert(SelectedItems, Item)
                            end
                        end
                        --
                        return SelectedItems
                    end
                    --
                    function MultiBox:UpdateValue()
                        MultiBox.Value = Item:GetSelectedItems()
                        --
                        MultiBoxValue_5.Text = Library:ClampString(table.concat(MultiBox.Value, ", "), MultiBoxMain.AbsoluteSize.X - MultiBoxArrow.AbsoluteSize.X - 4)
                    end
                    --
                    function Item:SelectItem(Item)
                        if not table.find(MultiBox.SelectedOrder, Item) then
                            table.insert(MultiBox.SelectedOrder, Item)
                        end
                        --
                        MultiBox:UpdateValue()
                    end

                    function Item:DeselectItem(Item)
                        for Index, Value in MultiBox.SelectedOrder do
                            if Value == Item then
                                table.remove(MultiBox.SelectedOrder, Index)
                                --
                                break
                            end
                        end
                        --
                        MultiBox:UpdateValue()
                    end
                    --
                    function Item:Activate()
                        if not Item.Active then
                            Item.Active = true
                            MultiBox.CurrentItem = Item
                            MultiBox.Items[Value] = true
                            Library.Flags[Options.Flag] = MultiBox
                            Item:SelectItem(Value)
                            Options.Callback(MultiBox.Value)
                            --
                            Inactive.Text = "<b>" .. Value .. "</b>"
                            Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Library.Theme.Default.Accent})
                            Library:AddTheme(Inactive, {
                                TextColor3 = "Accent",
                            })
                        end
                    end
                    --
                    function Item:Deactivate()
                        if Item.Active then
                            Item.Active = false
                            Item.Hovering = false
                            MultiBox.CurrentItem = nil
                            Library.Flags[Options.Flag] = MultiBox
                            MultiBox.Items[Value] = false
                            Item:DeselectItem(Value)
                            Options.Callback(MultiBox.Value)
                            --
                            Inactive.Text = Value
                            Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(205, 205, 205)})
                            Library:AddTheme(Inactive, {
                                TextColor3 = "TextColor",
                            })
                        end
                    end
                    --
                    function Item:Toggle()
                        MultiBox.Items[Value] = not MultiBox.Items[Value]
                        --
                        if MultiBox.Items[Value] then
                            Item:Activate()
                        else
                            Item:Deactivate()
                        end
                    end
                end
                --
                do -- Connections
                    Library:Connection(Button_4.MouseButton1Click, function()
                        if MultiBox.Hiding then return end
                        --
                        Item:Toggle()
                    end)
                    --
                    Library:Connection(Inactive.MouseEnter, function()
                        Inactive.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                        --
                        if Item.Active then return end
                        --
                        Inactive.Text = "<b>" .. Value .. "</b>"
                    end)
                    --
                    Library:Connection(Inactive.MouseLeave, function()
                        Inactive.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                        --
                        if Item.Active then return end
                        --
                        Inactive.Text = Value
                        Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(205, 205, 205)})
                    end)
                end
                --
                if typeof(Options.Default) == "table" and table.find(Options.Default, Value) then
                    Item:Activate()
                    Item:SelectItem(Value)
                else
                    MultiBox.Items[Value] = false
                end
                if MultiBox.Pending and MultiBox.Pending[Value] then
                    MultiBox.Pending[Value] = nil
                    Item:Activate()
                end
            end
            --
            function MultiBox:Toggle(Fast)
                if not MultiBox.Open then
                    for _, popup in ipairs(Library.Popups) do if popup ~= MultiBox and popup.Open then popup:Toggle(true) end end
                end
                MultiBox.Open = not MultiBox.Open
                local record = Library.Objects[MultiBoxMainOutline] or popupRecord
                Library.Objects[MultiBoxMainOutline] = {MultiBoxMainOutline, record[2], not MultiBox.Open}
                if MultiBox.Open then
                    local height = math.min(#Options.Content * 20 + 2, 202)
                    MultiBoxMainOutline.Size = UDim2.new(0, MultiBoxOutline_5.AbsoluteSize.X, 0, height)
                    Library:Fade(true, Library:GetObjectsTable(MultiBoxMainOutline, true), MultiBoxMainOutline, 0)
                    MultiBox:Update()
                else
                    MultiBox.OVXPopupHovered = false
                    MultiBoxMainOutline.Visible = false
                end
            end
            --
            function MultiBox:Update()
                local height = math.max(22, math.min(#Options.Content * 20 + 2, 202))
                local width = math.max(1, MultiBoxOutline_5.AbsoluteSize.X)
                MultiBoxMainOutline.Size = UDim2.fromOffset(width, height)
                local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                local y = MultiBoxOutline_5.AbsolutePosition.Y + MultiBoxOutline_5.AbsoluteSize.Y + 2
                local x = math.clamp(MultiBoxOutline_5.AbsolutePosition.X, 0, math.max(0, viewport.X - width))
                if y + height > viewport.Y then
                    local right = MultiBoxOutline_5.AbsolutePosition.X + MultiBoxOutline_5.AbsoluteSize.X + 4
                    local left = MultiBoxOutline_5.AbsolutePosition.X - width - 4
                    if right + width <= viewport.X or left >= 0 then
                        x = right + width <= viewport.X and right or left
                        y = math.clamp(MultiBoxOutline_5.AbsolutePosition.Y, 0, math.max(0, viewport.Y - height))
                    else
                        y = math.max(0, MultiBoxOutline_5.AbsolutePosition.Y - height - 22)
                    end
                end
                MultiBoxMainOutline.Position = UDim2.fromOffset(x, y)
                --
                if MultiBox.Open then
                    MultiBoxMainOutline.Visible = Library:ScrollingCheck(Options.Parent, MultiBoxOutline_5)
                end
            end
            --
            MultiBox:Update()
            --
            Library:Connection(MultiBoxOutline_5:GetPropertyChangedSignal("AbsolutePosition"), MultiBox.Update)
            Library:Connection(MultiBoxOutline_5:GetPropertyChangedSignal("AbsoluteSize"), MultiBox.Update)
            --
            local StartingX = PreviewMultiBox_5.AbsolutePosition.X
            local StartingY = PreviewMultiBox_5.AbsolutePosition.Y
            local MainUIStartingX = Options.MainUI.AbsolutePosition.X
            local MainUIStartingY = Options.MainUI.AbsolutePosition.Y
            local StartingCanvasPosition = Options.Parent.CanvasPosition
            --
            Library:Connection(PreviewMultiBox_5:GetPropertyChangedSignal("AbsolutePosition"), function()
                if not MultiBox.Open then return end
                --
                local CurrentX = PreviewMultiBox_5.AbsolutePosition.X
                local CurrentY = PreviewMultiBox_5.AbsolutePosition.Y
                local MainUICurrentX = Options.MainUI.AbsolutePosition.X
                local MainUICurrentY = Options.MainUI.AbsolutePosition.Y
                local CurrentCanvasPosition = Options.Parent.CanvasPosition
                --
                if MainUICurrentX ~= MainUIStartingX or MainUICurrentY ~= MainUIStartingY then
                    MainUIStartingX = MainUICurrentX
                    MainUIStartingY = MainUICurrentY
                    StartingX = CurrentX
                    StartingY = CurrentY
                    --
                    return
                end
                --
                if CurrentCanvasPosition ~= StartingCanvasPosition then
                    StartingCanvasPosition = CurrentCanvasPosition
                    StartingX = CurrentX
                    StartingY = CurrentY
                    --
                    return
                end
                --
                if Library.UI.Resizing then
                    return
                end
                --
                if CurrentX ~= StartingX or CurrentY ~= StartingY then
                    MultiBox:Toggle(true)
                end
                --
                StartingX = CurrentX
                StartingY = CurrentY
            end)
            --
            if Options.Parent:IsA("ScrollingFrame") then
                Library:Connection(Options.Parent:GetPropertyChangedSignal("CanvasPosition"), function()
                    MultiBox:Update()
                end)
            end
        end
        --
        do -- Connections
            Library:Connection(Button_44.MouseButton1Click, function()
                if MultiBox.Hiding then return end
                --
                MultiBox:Toggle()
            end)
            --
            Library:Connection(MultiBoxOutline_5.MouseEnter, function()
                if Library.UI.Faded then return end
                --
                if not MultiBox.Open then
                    MultiBox.Hovering = true
                    Library:TweenObject(MultiBoxBack_5, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
                end	
            end)
            --
            Library:Connection(MultiBoxOutline_5.MouseLeave, function()
                if Library.UI.Faded then return end
                --
                if not MultiBox.Open then
                    MultiBox.Hovering = false
                    Library:TweenObject(MultiBoxBack_5, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(220, 220, 220)})
                end	
            end)
        end
        --
        for Index, Value in Options.Content do
            if typeof(Value) == "boolean" or typeof(Value) == "table" then continue end
            --
            MultiBox:AddValue(Value)
        end
        --
        table.insert(Library.Popups, MultiBox)
        MultiBoxMainOutline.Visible = false
        local record = Library.Objects[MultiBoxMainOutline] or popupRecord
        Library.Objects[MultiBoxMainOutline] = {MultiBoxMainOutline, record[2], true}
        if Options.Hiding then MultiBox:SetVisible(false) end
        --
        return MultiBox
    end
    --
    function Library:Dropdown(Options)
        Options = Library:Validate({
            Default = "None",
            Name = "Preview Dropdown",
            Content = {},
            Parent = nil,
            MainUI = nil,
            Hiding = false,
            TabUI = nil,
            Risky = false,
            Flag = Library.NewFlag(),
            Callback = function() end
        }, Options or {})
        --
        local Dropdown = {
            Open = false,
            Active = false,
            Hovering = false,
            CurrentItem = nil,
            Scrollable = false,
            Hiding = false,
            Items = {},
            Value = Options.Default,
        }
        --
        Library.Flags[Options.Flag] = Dropdown
        --
        local PreviewDropdown_5 = Library:CreateObject("Frame", {
            Name = "PreviewDropdown_5",
            BackgroundTransparency = 1,
            Size = Options.Name == "" and UDim2.new(1, 0, 0, 20) or UDim2.new(1, 0, 0, 31),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = Options.Parent
        })
        Dropdown.OVXRow = PreviewDropdown_5
        Dropdown.OVXFlag = Options.Flag
        Dropdown.OVXName = Options.Name
        Library.OVXControls = Library.OVXControls or {}
        table.insert(Library.OVXControls, Dropdown)
        --
        local DropdownOutline_5 = Library:CreateObject("Frame", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            AnchorPoint = Vector2.new(0, 1),
            Name = "DropdownOutline_5",
            Position = UDim2.new(0, -1, 1, 0),
            Size = UDim2.new(1, -19, 0, 20),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            Parent = PreviewDropdown_5
        })
        --
        local DropdownChecker = Library:CreateObject("Frame", {
            Name = "DropdownChecker",
            Position = UDim2.new(0, 0, 1, 0),
            Visible = false,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 0, 1),
            BorderSizePixel = 0,
            Parent = DropdownOutline_5
        })
        --
        local DropdownBack_5 = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Name = "DropdownBack_5",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(220, 220, 220),
            Parent = DropdownOutline_5
        })
        --
        local DropdownArrow = Library:CreateObject("ImageLabel", {
            ImageColor3 = Color3.fromRGB(151, 151, 151),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "DropdownArrow",
            Image = "rbxassetid://15556784588",
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -11, 0, 6),
            Size = UDim2.new(0, 5, 0, 4),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = DropdownBack_5
        })
        --
        local UIGradient_34 = Library:CreateObject("UIGradient", {
            Rotation = -90,
            Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.fromRGB(39, 39, 39)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 35, 35))
            },
            Parent = DropdownBack_5
        })
        --
        local DropdownValue_5 = Library:CreateObject("TextLabel", {
            FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            TextColor3 = Color3.fromRGB(152, 152, 152),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Text = Options.Default ~= "None" and table.find(Options.Content, Options.Default) and Options.Default or "None",
            Name = "DropdownValue_5",
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 3,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = DropdownBack_5
        })
        --
        local UIPadding_87 = Library:CreateObject("UIPadding", {
            PaddingLeft = UDim.new(0, 5),
            Parent = DropdownValue_5
        })
        --
        local Button_44 = Library:CreateObject("TextButton", {
            FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "Button_44",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            BorderSizePixel = 0,
            TextTransparency = 1,
            TextSize = 14,
            ZIndex = 5,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = DropdownOutline_5
        })
        --
        local DropdownName_5 = Library:CreateObject("TextLabel", {
            FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            TextColor3 = Library.Theme.Default.TextColor,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Text = Options.Name,
            Name = "DropdownName_5",
            ZIndex = 3,
            Position = UDim2.new(0, 0, 0, -4),
            Size = UDim2.new(1, -19, 1, 0),
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = PreviewDropdown_5
        })
        --
        local UIPadding_88 = Library:CreateObject("UIPadding", {
            PaddingLeft = UDim.new(0, 20),
            Parent = PreviewDropdown_5
        })
        --
        local DropdownMainOutline = Library:CreateObject("Frame", {
            Name = "DropdownMainOutline",
            Position = UDim2.new(0, 0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 10,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            Parent = Library.UI.ScreenGUI
        })
        -- Keep the original fade properties even if a yielding default
        -- callback or another UI cleanup removes this record during setup.
        local popupRecord = Library.Objects[DropdownMainOutline] or {DropdownMainOutline, {BackgroundTransparency = 0}, false}
        --
        local DropdownMain = Library:CreateObject("ScrollingFrame", {
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4,
            ScrollBarImageColor3 = Color3.fromRGB(90, 90, 90),
            Name = "DropdownMain",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, -2, 1, -2),
            BorderSizePixel = 0,
            ZIndex = 10,
            ClipsDescendants = true,
            BackgroundColor3 = Color3.fromRGB(35, 35, 35),
            Parent = DropdownMainOutline
        })
        --
        Dropdown.OVXAnchor, Dropdown.OVXPopup = DropdownOutline_5, DropdownMainOutline
        Library:Connection(DropdownMainOutline.MouseEnter, function() Dropdown.OVXPopupHovered = true end, "Dropdown popup hover")
        Library:Connection(DropdownMainOutline.MouseLeave, function() Dropdown.OVXPopupHovered = false end, "Dropdown popup leave")
        DropdownMainOutline.BackgroundTransparency = 1
        DropdownMain.BackgroundTransparency = 1
        --
        local UIListLayout_9 = Library:CreateObject("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DropdownMain
        })
        --
        do -- Functions
            function Dropdown:Set(State)
                if Options.Flag == "manipulation_method" then
                    if State == "Tomboy" then State = "V1" elseif State == "Pin.Reta" then State = "V2" end
                end
                for Index, Value in Dropdown.Items do
                    if Index == State then
                        Value:Activate()
                    else
                        Value:Deactivate()
                    end
                end
            end
            --
            function Dropdown:Get()
                return Dropdown.Value
            end
            --
            function Dropdown:SetVisible(Bool)
                if not Bool and Dropdown.Open then Dropdown:Toggle(true) end
                local OldValues = Library.Objects[PreviewDropdown_5]
                --
                Dropdown.Hiding = not Bool
                --
                if Bool then
                    Library.Objects[PreviewDropdown_5] = {PreviewDropdown_5, OldValues[2], true}
                end
                --
                Library:Fade(Bool, Library:GetObjectsTable(PreviewDropdown_5), PreviewDropdown_5, 0.075)
                Library:TweenObject(PreviewDropdown_5, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Bool and (Options.Name == "" and UDim2.new(1, 0, 0, 20) or UDim2.new(1, 0, 0, 31)) or UDim2.new(1, 0, 0, -10)}, function()
                    if not Bool and Dropdown.Hiding then
                        Library.Objects[PreviewDropdown_5] = {PreviewDropdown_5, OldValues[2], false}
                    end
                end)
            end
            --
            function Dropdown:AddValue(Value)
                local Item = {
                    Active = false,
                    Hovering = false,
                }
                --
                Dropdown.Items[Value] = Item
                --
                local Inactive = Library:CreateObject("TextLabel", {
                    FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
                    TextColor3 = Color3.fromRGB(208, 208, 208),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = Value,
                    Text = Value,
                    RichText = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0,
                    TextSize = Library.UI.FontSize,
                    ZIndex = 10,
                    BackgroundColor3 = Color3.fromRGB(35, 35, 35),
                    Parent = DropdownMain
                })
                --
                Item.Object = Inactive
                local Button_4 = Library:CreateObject("TextButton", {
                    FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "Button_4",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextTransparency = 1,
                    TextSize = Library.UI.FontSize,
                    ZIndex = 11,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = Inactive
                })
                --
                local UIPadding_48 = Library:CreateObject("UIPadding", {
                    PaddingLeft = UDim.new(0, 8),
                    Parent = Inactive
                })
                --
                Inactive.TextTransparency = 1
                --
                do -- Functions
                    function Item:Activate()
                        if not Item.Active then
                            if Dropdown.CurrentItem ~= nil then
                                Dropdown.CurrentItem:Deactivate()
                            end
                            --
                            Item.Active = true
                            Dropdown.CurrentItem = Item
                            Dropdown.Value = Value
                            Library.Flags[Options.Flag] = Dropdown
                            Options.Callback(Value)
                            DropdownValue_5.Text = Value
                            --
                            Inactive.Text = "<b>" .. Value .. "</b>"
                            Inactive.BorderColor3, Inactive.BorderSizePixel = Library.Theme.Default.Accent, 1
                            Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Library.Theme.Default.Accent})
                            Library:AddTheme(Inactive, {
                                TextColor3 = "Accent",
                            })
                        end
                    end
                    --
                    function Item:Deactivate()
                        if Item.Active then
                            Item.Active = false
                            Item.Hovering = false
                            Inactive.Text = Value
                            Inactive.BorderSizePixel = 0
                            Inactive.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                            Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(205, 205, 205)})
                            Library:AddTheme(Inactive, {
                                TextColor3 = "TextColor",
                            })
                        end
                    end
                end
                --
                do -- Connections
                    Library:Connection(Button_4.MouseButton1Click, function()
                        if Dropdown.Hiding then return end
                        --
                        Item:Activate()
                        if Dropdown.Open then Dropdown:Toggle() end
                    end)
                    --
                    Library:Connection(Inactive.MouseEnter, function()
                        Inactive.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                        --
                        if Item.Active then return end
                        --
                        Inactive.Text = "<b>" .. Value .. "</b>"
                    end)
                    --
                    Library:Connection(Inactive.MouseLeave, function()
                        Inactive.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                        --
                        if Item.Active then return end
                        --
                        Inactive.Text = Value
                        Library:TweenObject(Inactive, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Color3.fromRGB(205, 205, 205)})
                    end)
                end
                --
                if Value == Options.Default then
                    Item:Activate()
                end
            end
            --
            -- Replace dynamic choices without recreating the enclosing control.
            function Dropdown:SetValues(values)
                if Dropdown.Open then Dropdown:Toggle(true) end
                for _, item in pairs(Dropdown.Items) do
                    if item.Object then
                        for _, object in ipairs(item.Object:GetDescendants()) do
                            Library.Objects[object], Library.Theme.Objects[object] = nil, nil
                        end
                        Library.Objects[item.Object], Library.Theme.Objects[item.Object] = nil, nil
                        item.Object:Destroy()
                    end
                end
                Dropdown.Items, Dropdown.CurrentItem = {}, nil
                Dropdown.Value = "Select config"
                DropdownValue_5.Text = Dropdown.Value
                Options.Content = values
                for _, value in ipairs(values) do Dropdown:AddValue(value) end
            end
            --
            function Dropdown:Toggle(Fast)
                if not Dropdown.Open then
                    for _, popup in ipairs(Library.Popups) do if popup ~= Dropdown and popup.Open then popup:Toggle(true) end end
                end
                Dropdown.Open = not Dropdown.Open
                local record = Library.Objects[DropdownMainOutline] or popupRecord
                Library.Objects[DropdownMainOutline] = {DropdownMainOutline, record[2], not Dropdown.Open}
                if Dropdown.Open then
                    local height = math.min(#Options.Content * 20 + 2, 202)
                    DropdownMainOutline.Size = UDim2.new(0, DropdownOutline_5.AbsoluteSize.X, 0, height)
                    Library:Fade(true, Library:GetObjectsTable(DropdownMainOutline, true), DropdownMainOutline, 0)
                    Dropdown:Update()
                else
                    Dropdown.OVXPopupHovered = false
                    DropdownMainOutline.Visible = false
                end
            end
            --
            function Dropdown:Update()
                local height = math.max(22, math.min(#Options.Content * 20 + 2, 202))
                local width = math.max(1, DropdownOutline_5.AbsoluteSize.X)
                DropdownMainOutline.Size = UDim2.fromOffset(width, height)
                local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                local y = DropdownOutline_5.AbsolutePosition.Y + DropdownOutline_5.AbsoluteSize.Y + 2
                local x = math.clamp(DropdownOutline_5.AbsolutePosition.X, 0, math.max(0, viewport.X - width))
                if y + height > viewport.Y then
                    local right = DropdownOutline_5.AbsolutePosition.X + DropdownOutline_5.AbsoluteSize.X + 4
                    local left = DropdownOutline_5.AbsolutePosition.X - width - 4
                    if right + width <= viewport.X or left >= 0 then
                        x = right + width <= viewport.X and right or left
                        y = math.clamp(DropdownOutline_5.AbsolutePosition.Y, 0, math.max(0, viewport.Y - height))
                    else
                        y = math.max(0, DropdownOutline_5.AbsolutePosition.Y - height - 22)
                    end
                end
                DropdownMainOutline.Position = UDim2.fromOffset(x, y)
                --
                if Dropdown.Open then
                    DropdownMainOutline.Visible = Library:ScrollingCheck(Options.Parent, DropdownOutline_5)
                end
            end
            --
            Dropdown:Update()
            --
            Library:Connection(DropdownOutline_5:GetPropertyChangedSignal("AbsolutePosition"), Dropdown.Update)
            Library:Connection(DropdownOutline_5:GetPropertyChangedSignal("AbsoluteSize"), Dropdown.Update)
            --
            local StartingX = PreviewDropdown_5.AbsolutePosition.X
            local StartingY = PreviewDropdown_5.AbsolutePosition.Y
            local MainUIStartingX = Options.MainUI.AbsolutePosition.X
            local MainUIStartingY = Options.MainUI.AbsolutePosition.Y
            local StartingCanvasPosition = Options.Parent.CanvasPosition
            --
            Library:Connection(PreviewDropdown_5:GetPropertyChangedSignal("AbsolutePosition"), function()
                if not Dropdown.Open then return end
                --
                local CurrentX = PreviewDropdown_5.AbsolutePosition.X
                local CurrentY = PreviewDropdown_5.AbsolutePosition.Y
                local MainUICurrentX = Options.MainUI.AbsolutePosition.X
                local MainUICurrentY = Options.MainUI.AbsolutePosition.Y
                local CurrentCanvasPosition = Options.Parent.CanvasPosition
                --
                if MainUICurrentX ~= MainUIStartingX or MainUICurrentY ~= MainUIStartingY then
                    MainUIStartingX = MainUICurrentX
                    MainUIStartingY = MainUICurrentY
                    StartingX = CurrentX
                    StartingY = CurrentY
                    --
                    return
                end
                --
                if CurrentCanvasPosition ~= StartingCanvasPosition then
                    StartingCanvasPosition = CurrentCanvasPosition
                    StartingX = CurrentX
                    StartingY = CurrentY
                    --
                    return
                end
                --
                if Library.UI.Resizing then
                    return
                end
                --
                if CurrentX ~= StartingX or CurrentY ~= StartingY then
                    Dropdown:Toggle(true)
                end
                --
                StartingX = CurrentX
                StartingY = CurrentY
            end)
            --
            if Options.Parent:IsA("ScrollingFrame") then
                Library:Connection(Options.Parent:GetPropertyChangedSignal("CanvasPosition"), function()
                    Dropdown:Update()
                end)
            end
        end
        --
        do -- Connections
            Library:Connection(Button_44.MouseButton1Click, function()
                if Dropdown.Hiding then return end
                --
                Dropdown:Toggle()
            end)
            --
            Library:Connection(DropdownOutline_5.MouseEnter, function()
                if Library.UI.Faded then return end
                --
                if not Dropdown.Open then
                    Dropdown.Hovering = true
                    Library:TweenObject(DropdownBack_5, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
                end	
            end)
            --
            Library:Connection(DropdownOutline_5.MouseLeave, function()
                if Library.UI.Faded then return end
                --
                if not Dropdown.Open then
                    Dropdown.Hovering = false
                    Library:TweenObject(DropdownBack_5, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(220, 220, 220)})
                end	
            end)
        end
        --
        for _, Value in Options.Content do
            Dropdown:AddValue(Value)
        end
        --
        table.insert(Library.Popups, Dropdown)
        DropdownMainOutline.Visible = false
        local record = Library.Objects[DropdownMainOutline] or popupRecord
        Library.Objects[DropdownMainOutline] = {DropdownMainOutline, record[2], true}
        if Options.Hiding then Dropdown:SetVisible(false) end
        --
        return Dropdown
    end
    --
    function Library:Slider(Options)
        Options = Library:Validate({
            Name = "Preview Slider",
            Min = 0,
            Max = 100,
            Default = 1,
            Decimal = 1,
            UseIcons = true,
            Ending = "",
            Disable = {},
            Hidden = false,
            Risky = false,
            Parent = nil,
            OverrideLimit = false, -- new parameter to allow values beyond max
            Flag = Library.NewFlag(),
            Callback = function() end
        }, Options or {})
        --
        local Slider = {
            MouseDown = false,
            Hiding = false,
            Hovering = false,
            Connection = nil,
            CurrentValue = -9999,
            LeftControlDown = false,
        }
        --
        Library.Flags[Options.Flag] = Slider
        --
        local PreviewSlider = Library:CreateObject("Frame", {
            Name = "PreviewSlider",
            BackgroundTransparency = 1,
            Size = Options.Name == "" and UDim2.new(1, 0, 0, 7) or UDim2.new(1, 0, 0, 20),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = Options.Parent
        })
        Slider.OVXRow = PreviewSlider
        Slider.OVXFlag = Options.Flag
        Slider.OVXName = Options.Name
        Library.OVXControls = Library.OVXControls or {}
        table.insert(Library.OVXControls, Slider)
        --
        local SliderOutline = Library:CreateObject("Frame", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            AnchorPoint = Vector2.new(0, 1),
            Name = "SliderOutline",
            Position = UDim2.new(0, -1, 1, 0),
            Size = UDim2.new(1, -19, 0, 7),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            Parent = PreviewSlider
        })
        --
        local SliderBack = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Name = "SliderBack",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(205, 205, 205),
            Parent = SliderOutline
        })
        --
        local UIGradient_2 = Library:CreateObject("UIGradient", {
            Rotation = -90,
            Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.fromRGB(81, 81, 81)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(68, 68, 68))
            },
            Parent = SliderBack
        })
        --
        local SliderDrag = Library:CreateObject("Frame", {
            Name = "Slider",
            Size = UDim2.new(0.5, 0, 1, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = SliderBack
        })
        --
        local UIGradient_3 = Library:CreateObject("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Library.Theme.Default.Accent),
                ColorSequenceKeypoint.new(1, Library.Theme.Default.SecondAccent)
            },
            Parent = SliderDrag
        })
        --
        Library:AddTheme(UIGradient_3, {
            Color = {"Accent", "SecondAccent"},
        })
        --
        local Button_4 = Library:CreateObject("TextButton", {
            FontFace = Library.UI.NewFont,
            TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "Button_4",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            BorderSizePixel = 0,
            TextTransparency = 1,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = SliderOutline
        })
        --
        local SliderName = Library:CreateObject("TextLabel", {
            FontFace = Library.UI.NewFont,
            TextColor3 = Options.Risky and Library.Theme.Default.Risky or Library.Theme.Default.TextColor,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Text = Options.Name,
            Name = "SliderName",
            ZIndex = 3,
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = PreviewSlider
        })
        --
        if Options.Risky then
            Library:AddTheme(SliderName, {
                TextColor3 = "Risky",
            })
        end
        --
        local UIPadding_3 = Library:CreateObject("UIPadding", {
            PaddingTop = UDim.new(0, -4),
            PaddingLeft = UDim.new(0, 20),
            Parent = PreviewSlider
        })
        --
        local SliderValue = Library:CreateObject("TextBox", {
            FontFace = Library.UI.NewFont,
            TextColor3 = Color3.fromRGB(198, 198, 198),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Text = Options.Default,
            Name = "SliderValue",
            ZIndex = 3,
            AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.new(0, 10, 0, 10),
            Position = UDim2.new(0, 100, 0, 0),
            BackgroundTransparency = 1,
            RichText = true,
            BorderSizePixel = 0,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextSize = Library.UI.FontSize,
            TextStrokeTransparency = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = SliderDrag
        })
        --
        local AddButton = Library:CreateObject("Frame", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            AnchorPoint = Vector2.new(1, 1),
            Name = "AddButton",
            Position = UDim2.new(1, -13, 1, -3),
            Size = UDim2.new(0, 3, 0, 1),
            ZIndex = 3,
            BorderSizePixel = 0,
            Visible = Options.UseIcons,
            BackgroundColor3 = Color3.fromRGB(100, 100, 100),
            Parent = PreviewSlider
        })
        --
        local AddButton2 = Library:CreateObject("Frame", {
            Size = UDim2.new(0, 1, 0, 3),
            Name = "AddButton2",
            Position = UDim2.new(0, 1, 0, -1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            Visible = Options.UseIcons,
            BackgroundColor3 = Color3.fromRGB(100, 100, 100),
            Parent = AddButton
        })
        --
        local AddActualButton = Library:CreateObject("TextButton", {
            FontFace = Library.UI.NewFont,
            TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "AddActualButton",
            TextTransparency = 1,
            AnchorPoint = Vector2.new(1, 1),
            Size = UDim2.new(0, 11, 0, 7),
            Visible = Options.UseIcons,
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -9, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 3,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = PreviewSlider
        })
        --
        local MinusActualButton = Library:CreateObject("TextButton", {
            FontFace = Library.UI.NewFont,
            TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "MinusActualButton",
            TextTransparency = 1,
            Visible = Options.UseIcons,
            AnchorPoint = Vector2.new(0, 1),
            Size = UDim2.new(0, 11, 0, 7),
            BackgroundTransparency = 1,
            Position = UDim2.new(0, -12, 1, 0),
            BorderSizePixel = 0,
            ZIndex = 3,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = PreviewSlider
        })
        --
        local MinusButton = Library:CreateObject("Frame", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            AnchorPoint = Vector2.new(0, 1),
            Name = "MinusButton",
            Visible = Options.UseIcons,
            Position = UDim2.new(0, -8, 1, -3),
            Size = UDim2.new(0, 3, 0, 1),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(100, 100, 100),
            Parent = PreviewSlider
        })
        --
        local function GetValue(Value)
            return typeof(Value) == "string" and Value or ("%.14g"):format(Value)
        end
        --
        local function SetValue(Value, IgnoreLimit, Force)
            if (not Value) or (Slider.Hiding and not Force) then return end
            --
            local OriginalValue = Value
            -- check if we should allow values beyond the max
            if Options.OverrideLimit and IgnoreLimit then
                -- allow any value (still enforce min and decimal rounding)
                Value = Value and math.max(Options.Decimal * math.round(tonumber(Value) / Options.Decimal), Options.Min) or 0
            else
                -- default behavior: clamp between min and max
                Value = Value and math.clamp(Options.Decimal * math.round(tonumber(Value) / Options.Decimal), Options.Min, Options.Max) or 0
            end
            
            local ValueText = Options.Disable[1] and ((Value <= Options.Disable[2] or Value >= Options.Disable[3]) and Options.Disable[1]) or tostring(GetValue(Value)) .. Options.Ending
            --
            SliderValue.Text = "<b>" .. ValueText .. "</b>"
            --
            if Value ~= Slider.CurrentValue then
                Slider.CurrentValue = Value
                --
                -- always display the slider within bounds, even if the value is beyond max
                local DisplayValue = math.min(Value, Options.Max)
                Library:TweenObject(SliderDrag, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = UDim2.new((DisplayValue - Options.Min) / (Options.Max - Options.Min), 0, 1, 0)})
                --
                SliderValue.Size = UDim2.fromOffset(SliderValue.TextBounds.X, SliderValue.TextBounds.Y)
                SliderValue.Position = UDim2.new(1, SliderValue.TextBounds.X / 2, 0, -4)
            end
            --
            Library.Flags[Options.Flag] = Slider
            Options.Callback(tonumber(GetValue(Value)))
        end
        --
        SetValue(Options.Default)
        --
        function Slider:Get()
            return tonumber(GetValue(Slider.CurrentValue))
        end
        --
        function Slider:Max()
            return Options.Max
        end
        --
        function Slider:Min()
            return Options.Min
        end
        --
        function Slider:Set(Value)
            if not Value then return end
            --
            SetValue(Value, Options.OverrideLimit, true) -- programmatic config/range changes also apply while collapsed
        end
        --
        function Slider:SetRange(minimum, maximum, value)
            if type(minimum) ~= "number" or type(maximum) ~= "number" or maximum <= minimum then return end
            Options.Min, Options.Max = minimum, maximum
            Slider.CurrentValue = -9999 -- redraw even if the value did not change
            SetValue(value or minimum, false, true)
        end
        --
        function Slider:GetName()
            return Options.Name
        end
        --
        function Slider:SetVisible(Bool)
            local OldValues = Library.Objects[PreviewSlider]
            --
            Slider.Hiding = not Bool
            SliderValue.Visible = Bool
            --
            if Bool then
                Library.Objects[PreviewSlider] = {PreviewSlider, OldValues[2], true}
            end
            --
            Library:Fade(Bool, Library:GetObjectsTable(PreviewSlider), PreviewSlider, 0.075)
            Library:TweenObject(PreviewSlider, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Bool and (Options.Name == "" and UDim2.new(1, 0, 0, 7) or UDim2.new(1, 0, 0, 20)) or UDim2.new(1, 0, 0, -10)}, function()
                if not Bool and Slider.Hiding then
                    Library.Objects[PreviewSlider] = {PreviewSlider, OldValues[2], false}
                end
            end)
        end
        --
        local function SlideBar(Input)
            local SizeX = (Input.Position.X - SliderBack.AbsolutePosition.X) / SliderBack.AbsoluteSize.X
            local Value = math.clamp((Options.Max - Options.Min) * SizeX + Options.Min, Options.Min, Options.Max)
            --
            SetValue(Value)
        end
        --
        do -- Connections
            Library:Connection(SliderOutline.MouseEnter, function()
                if Library.UI.Faded then return end
                --
                Library:TweenObject(SliderBack, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
            end)
            --
            Library:Connection(SliderOutline.MouseLeave, function()
                if Library.UI.Faded then return end
                --
                Library:TweenObject(SliderBack, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(205, 205, 205)})
            end)
            --
            Library:Connection(MinusActualButton.MouseButton1Click, function()
                if Library.UI.Faded then return end
                --
                Slider:Set(Slider.CurrentValue - Options.Decimal)
            end)
            --
            Library:Connection(AddActualButton.MouseButton1Click, function()
                if Library.UI.Faded then return end
                --
                Slider:Set(Slider.CurrentValue + Options.Decimal)
            end)
            --
            Library:Connection(Button_4.MouseButton1Down, function()
                if Library.UI.Faded then return end
                --
                Library.UI.DraggingGui = SliderDrag
                Slider.MouseDown = true
                SlideBar({Position = UserInputService:GetMouseLocation()})
            end)
            --
            Library:Connection(SliderValue.FocusLost, function()
                local NewValue = tonumber(SliderValue.Text)
                --
                if NewValue then
                    SetValue(NewValue, Options.OverrideLimit) -- pass true to allow exceeding max
                else
                    SetValue(Options.Min)
                end
            end)
            --
            Library:Connection(UserInputService.InputChanged, function(Input)
                if Library.UI.Faded then return end
                --
                if Library.UI.DraggingGui ~= SliderDrag and not (UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)) then
                    return
                end
                --
                if Slider.MouseDown and Input.UserInputType == Enum.UserInputType.MouseMovement then
                    SlideBar(Input)
                end
            end)
            --
            Library:Connection(UserInputService.InputEnded, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    Slider.MouseDown = false
                end
            end)
        end
        --
        if Options.Hidden then
            Slider:SetVisible(false)
        end
        --
        return Slider
    end
    --
    function Library:Toggle(Options)
        Options = Library:Validate({
            Default = false,
            Name = "Preview Toggle",
            Risky = false,
            SectionName = nil,
            Parent = nil,
            Hidden = false,
            AnchorPoint = Vector2.new(0, 0),
            MainUI = nil,
            Size = UDim2.new(1, 0, 0, 8),
            Position = UDim2.new(0, 0, 0, 0),
            UseToggleOutline = false,
            ZIndex = 2,
            Flag = Library:NewFlag(),
            Callback = function() end
        }, Options or {})
        --
        local Toggle = {
            Active = false,
            Hovering = false,
            State = false,
            Hiding = false,
            MainUI = Options.MainUI,
            TabUI = Options.TabUI,
            ColorPickers = {},
            KeybindState = false,
        }
        --
        Library.Flags[Options.Flag] = Toggle
        --
        local PreviewToggle = Library:CreateObject("Frame", {
            Name = "PreviewToggle",
            BackgroundTransparency = 1,
            Size = Options.Size,
            Position = Options.Position,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            AnchorPoint = Options.AnchorPoint,
            ZIndex = Options.ZIndex or 2,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = Options.Parent
        })
        Toggle.OVXRow = PreviewToggle
        Toggle.OVXFlag = Options.Flag
        Toggle.OVXName = Options.Name
        Toggle.OVXDefault = Options.Default == true
        Library.OVXControls = Library.OVXControls or {}
        table.insert(Library.OVXControls, Toggle)
        --
        local ToggleOutline = Library:CreateObject("Frame", {
            Name = "ToggleOutline",
            Size = UDim2.new(0, 8, 0, 8),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = Options.ZIndex or 2,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            Parent = PreviewToggle
        })
        --
        if Options.UseToggleOutline then
            ToggleOutline.AnchorPoint = Options.AnchorPoint
            ToggleOutline.Position = Options.Position
        end
        --
        local ToggleInline = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Name = "ToggleInline",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = Options.ZIndex or 2,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(227, 227, 227),
            Parent = ToggleOutline
        })
        --
        local UIGradient_3 = Library:CreateObject("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.fromRGB(84, 84, 84)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(74, 74, 74))
            },
            Parent = ToggleInline
        })
        --
        local ToggleMain = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Name = "ToggleInline",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = Options.ZIndex or 2,
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = ToggleOutline
        })
        --
        Library.Objects[ToggleMain] = {ToggleMain, {BackgroundTransparency = ToggleMain.BackgroundTransparency}, false}
        --
        local UIGradient_32 = Library:CreateObject("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Library.Theme.Default.Accent),
                ColorSequenceKeypoint.new(1, Library.Theme.Default.SecondAccent)
            },
            Parent = ToggleMain
        })
        --
        Library:AddTheme(UIGradient_32, {
            Color = {"Accent", "SecondAccent"},
        })
        --
        local ToggleName = Library:CreateObject("TextLabel", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "ToggleName",
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = Options.ZIndex or 2,
            FontFace = Library.UI.NewFont,
            RichText = true,
            Text = Options.Name,
            TextColor3 = Options.Risky and Library.Theme.Default.Risky or Library.Theme.Default.TextColor,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = PreviewToggle
        })
        --
        if Options.Risky then
            Library:AddTheme(ToggleName, {
                TextColor3 = "Risky",
            })
        end
        --
        local UIPadding_7 = Library:CreateObject("UIPadding", {
            PaddingLeft = UDim.new(0, 20),
            Parent = ToggleName
        })
        --
        local Button_9 = Library:CreateObject("TextButton", {
            FontFace = Library.UI.NewFont,
            TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "Button_9",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            BorderSizePixel = 0,
            TextTransparency = 1,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = PreviewToggle
        })
        --
        do -- Functions
            function Toggle:ToggleGUI(Bool)
                if Toggle.OVXVersionRestricted and (Bool == true or (Bool == nil and not Toggle.State)) then return end
                if Bool == nil then
                    Toggle.State = not Toggle.State
                else
                    Toggle.State = Bool
                end
                --
                Library:TweenObject(ToggleMain, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundTransparency = Toggle.State and 0 or 1})
                
                -- update the stored transparency value in the objects table, this is for the temp fix for the toggle out and toggle in 
                -- since this uses instant out and instant in instead of the normal fade in and fade out
                if Library.Objects[ToggleMain] then
                    Library.Objects[ToggleMain][2].BackgroundTransparency = Toggle.State and 0 or 1
                end
                
                --
                Library.Flags[Options.Flag] = Toggle
                Options.Callback(Toggle.State)
            end
            --
            function Toggle:GetName()
                return Options.Name
            end
            --
            function Toggle:GetFlag()
                return Options.Flag
            end
            --
            function Toggle:GetSection()
                return Options.SectionName
            end
            --
            function Toggle:GetState()
                return Toggle.State
            end
            --
            function Toggle:GetCallback(b)
                Options.Callback(b)
            end
            --
            Toggle.ConfigType = "toggle"
            function Toggle:Set(Value)
                if type(Value) ~= "boolean" or Toggle.State == Value then return end
                Toggle:ToggleGUI(Value)
            end
            --
            function Toggle:SetName(Name)
                Options.Name = Name
                ToggleName.Text = Name
            end
            --
            function Toggle:Get()
                return Toggle.State
            end
            --
            function Toggle:SetVisible(Bool)
                local OldValues = Library.Objects[PreviewToggle]
                --
                Toggle.Hiding = not Bool
                --
                if Bool then
                    Library.Objects[PreviewToggle] = {PreviewToggle, OldValues[2], true}
                end
                --
                Library:Fade(Bool, Library:GetObjectsTable(PreviewToggle), PreviewToggle, 0.075)
                Library:TweenObject(PreviewToggle, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Bool and UDim2.new(1, 0, 0, 8) or UDim2.new(1, 0, 0, -10)}, function()
                    if not Bool and Toggle.Hiding then
                        Library.Objects[PreviewToggle] = {PreviewToggle, OldValues[2], false}
                    end
                end)
            end
            --
            -- Attached after all color pickers have been created, so the key
            -- reserves its own click area instead of covering their controls.
            function Toggle:AttachFeatureOptions(offset, stateBinds, isMaster)
                if Toggle.OVXGear then return end
                offset = offset or 0
                Button_9.Size = UDim2.new(1, -(offset + 17), 1, 0)
                ToggleName.Size = UDim2.new(1, -(offset + 17), 1, 0)
                ToggleName.TextTruncate = Enum.TextTruncate.AtEnd
                local gear = Library:CreateObject("TextButton", {
                    Name = "FeatureGear", AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -offset, 0, -2), Size = UDim2.fromOffset(16, 14),
                    BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(190, 165, 220),
                    TextSize = 14, Font = Enum.Font.Code, Text = isMaster and "⚙" or "+", ZIndex = 6, Parent = PreviewToggle,
                })
                Toggle.OVXGear = gear
                function Toggle:OVXSetGroupOpen(open)
                    if not Toggle.OVXGroup or Toggle.OVXGroup.open == open then return end
                    local group = Toggle.OVXGroup
                    group.open = open
                    Library:TweenObject(gear, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Rotation = group.open and (isMaster and 90 or 45) or 0})
                    if stateBinds and stateBinds.closePopup then stateBinds.closePopup() end
                    for _, popup in ipairs(Library.Popups) do if popup.Open then popup:Toggle(true) end end
                    for _, child in ipairs(group.children) do
                        if not group.open then
                            for _, picker in pairs({Library.UI.CurrentSelectedColorPicker, Library.UI.CurrentSelectedColorPickerExtra}) do
                                if picker and picker.Parent and (picker.Parent == child.OVXRow or picker.Parent:IsDescendantOf(child.OVXRow)) and picker.ColorPicker then
                                    pcall(function() picker.ColorPicker:RemoveFrame() end)
                                end
                            end
                        end
                        if child.SetVisible then
                            child:SetVisible(group.open and not child.OVXVersionHidden)
                            if not group.open or child.OVXVersionHidden or (Library.OVXPageAllows and not Library:OVXPageAllows(child)) then child.OVXRow.Visible = false end
                        end
                    end
                end
                Library:Connection(gear.MouseButton1Click, function()
                    if Library.UI.Faded or not Toggle.OVXGroup then return end
                    Toggle:OVXSetGroupOpen(not Toggle.OVXGroup.open)
                end, "feature options")
            end
            function Toggle:AttachFeatureBinding(entry, binds)
                local offset = #Toggle.ColorPickers * 22
                local button = Library:CreateObject("TextButton", {
                    Name = "FeatureKey", AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -offset, 0, -2), Size = UDim2.fromOffset(42, 12),
                    BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(175, 160, 195),
                    TextSize = 10, Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Right,
                    Text = "[-]", ZIndex = 6, Parent = PreviewToggle,
                })
                Toggle:AttachFeatureOptions(offset + 44, binds, true)
                function entry.refresh()
                    button.Text = binds.capturing == entry and "[...]" or (entry.key == "None" and "[-]" or "[" .. entry.key .. "]")
                end
                Library:Connection(button.MouseButton1Click, function()
                    if Library.UI.Faded then return end
                    binds.closePopup()
                    if binds.capturing then binds.capturing.refresh() end
                    binds.capturing = entry; entry.refresh()
                end, "feature key capture")
                Library:Connection(button.MouseButton2Click, function()
                    if Library.UI.Faded then return end
                    if binds.capturing then local previous = binds.capturing; binds.capturing = nil; previous.refresh() end
                    binds.openPopup(entry, button)
                end, "feature key mode")
            end
            --
            function Toggle:ColorPicker(Options)
                Options = Library:Validate({
                    Name = "Preview Color Picker",
                    Default = Library.Theme.Default.Accent,
                    Flag = Library.NewFlag(),
                    Alpha = 0,
                    AlphaBar = true,
                    Callback = function() end,
                }, Options or {})
                --
                local ColorPicker = {}
                --
                Toggle.ColorPickers[#Toggle.ColorPickers + 1] = ColorPicker
                --
                local ColorPickerFrame = Library:ColorPicker({
                    Name = Options.Name,
                    Default = Options.Default,
                    Flag = Options.Flag,
                    Alpha = Options.Alpha,
                    AlphaBar = Options.AlphaBar,
                    MainUI = Toggle.MainUI,
                    TabUI = Toggle.TabUI,
                    Callback = Options.Callback,
                    Parent = PreviewToggle,
                    Keybind = Toggle.KeybindState,
                    Count = #Toggle.ColorPickers,
                })
                --
                return ColorPickerFrame
            end
            --
            function Toggle:Keybind(Options)
                Options = Library:Validate({
                    Default = Enum.KeyCode.Backspace,
                    Mode = "Toggle",
                    UseMode = true,
                    HideFromList = false,
                    Blacklisted = {},
                    Hiding = false,
                    ChangeToggle = false,
                    Flag = Library.NewFlag(),
                    Callback = function() end,
                }, Options or {})
                --
                local Keybind = {}
                --
                Toggle.KeybindState = true
                --
                Library:Keybind({
                    Default = Options.Default,
                    Mode = Options.Mode,
                    HideFromList = Options.HideFromList,
                    Blacklisted = Options.Blacklisted,
                    Parent = PreviewToggle,
                    UseMode = Options.UseMode,
                    Toggle = Toggle,
                    MainUI = Toggle.MainUI,
                    TabUI = Toggle.TabUI,
                    Hiding = Options.Hiding,
                    ToggleState = Toggle.State,
                    ChangeToggle = Options.ChangeToggle,
                    Flag = Options.Flag,
                    Callback = Options.Callback,
                    Count = #Toggle.ColorPickers + 1,
                })
                --
                return Keybind
            end
        end
        --
        do -- Connections
            Library:Connection(PreviewToggle.MouseEnter, function()
                if Library.UI.Faded then return end
                --
                Library:TweenObject(ToggleInline, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
            end)
            --
            Library:Connection(PreviewToggle.MouseLeave, function()
                if Library.UI.Faded then return end
                --
                Library:TweenObject(ToggleInline, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(227, 227, 227)})
            end)
            --
            Library:Connection(Button_9.MouseButton1Click, function()
                if Library.UI.Faded then return end
                --
                if Toggle.Hiding then return end
                --
                Toggle:ToggleGUI()
            end)
        end
        --
        Toggle:ToggleGUI(Options.Default)
        --
        if Options.Hidden then
            Toggle:SetVisible(false)
        end
        --
        return Toggle
    end
    --
    function Library:Label(Options)
        Options = Library:Validate({
            Message = "Preview Label",
            Side = "Left",
            Risky = false,
            Parent = nil,
            MainUI = nil,
            SectionName = nil,
            Hidden = false,
            TabUI = nil,
            Callback = function() end
        }, Options or {})
        --
        local Label = {
            ColorPickers = {},
            KeybindState = false,
            Hiding = false,
            MainUI = Options.MainUI,
            TabUI = Options.TabUI,
            State = true,
        }
        --
        local PreviewLabel = Library:CreateObject("Frame", {
            Name = "PreviewLabel",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 7),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 2,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = Options.Parent
        })
        Label.OVXRow = PreviewLabel
        Label.OVXIsLabel = true
        Label.OVXFlag = Options.Flag
        Library.OVXControls = Library.OVXControls or {}
        table.insert(Library.OVXControls, Label)
        --
        local LabelText = Library:CreateObject("TextLabel", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "ToggleName",
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment[Options.Side],
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, -1),
            ZIndex = 2,
            FontFace = Library.UI.NewFont,
            RichText = true,
            Text = Options.Message,
            TextColor3 = Color3.fromRGB(198, 198, 198),
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = PreviewLabel
        })
        --
        local UIPadding_7 = Library:CreateObject("UIPadding", {
            PaddingLeft = UDim.new(0, 20),
            Parent = LabelText
        })
        --
        do -- Functions
            function Label:GetName()
                return Options.Message
            end
            --
            function Label:GetState()
                return Label.State
            end
            --
            function Label:GetSection()
                return Options.SectionName
            end
            --
            function Label:GetCallback(Bool)
                Options.Callback(Bool)
            end
            --
            function Label:SetVisible(Bool)
                local OldValues = Library.Objects[PreviewLabel]
                --
                Label.Hiding = not Bool
                --
                if Bool then
                    Library.Objects[PreviewLabel] = {PreviewLabel, OldValues[2], true}
                end
                --
                Library:Fade(Bool, Library:GetObjectsTable(PreviewLabel), PreviewLabel, 0.075)
                Library:TweenObject(PreviewLabel, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Bool and UDim2.new(1, 0, 0, 8) or UDim2.new(1, 0, 0, -10)}, function()
                    if not Bool and Label.Hiding then
                        Library.Objects[PreviewLabel] = {PreviewLabel, OldValues[2], false}
                    end
                end)
            end
            --
            function Label:ColorPicker(Options)
                Options = Library:Validate({
                    Name = "Preview Color Picker",
                    Default = Library.Theme.Default.Accent,
                    Flag = Library.NewFlag(),
                    Alpha = 0,
                    AlphaBar = true,
                    MainUI = nil,
                    Callback = function() end,
                }, Options or {})
                --
                Label.OVXFlag = Options.Flag
                local ColorPicker = {}
                --
                Label.ColorPickers[#Label.ColorPickers + 1] = ColorPicker
                --
                local ColorPickerFrame = Library:ColorPicker({
                    Name = Options.Name,
                    Default = Options.Default,
                    Flag = Options.Flag,
                    Alpha = Options.Alpha,
                    AlphaBar = Options.AlphaBar,
                    MainUI = Label.MainUI,
                    TabUI = Label.TabUI,
                    Callback = Options.Callback,
                    Parent = PreviewLabel,
                    Keybind = Label.KeybindState,
                    Count = #Label.ColorPickers,
                })
                --
                return ColorPickerFrame
            end
            --
            function Label:Keybind(Options)
                Options = Library:Validate({
                    Default = Enum.KeyCode.Backspace,
                    Mode = "Toggle",
                    UseMode = true,
                    HideFromList = false,
                    Blacklisted = {},
                    Hiding = false,
                    Flag = Library.NewFlag(),
                    Callback = function() end,
                }, Options or {})
                Label.OVXFlag = Options.Flag
                --
                local Keybind = {}
                --
                Label.KeybindState = true
                --
                Library:Keybind({
                    Default = Options.Default,
                    Mode = Options.Mode,
                    HideFromList = Options.HideFromList,
                    Blacklisted = Options.Blacklisted,
                    Parent = PreviewLabel,
                    Toggle = Label,
                    UseMode = Options.UseMode,
                    MainUI = Label.MainUI,
                    TabUI = Label.TabUI,
                    Hiding = Options.Hiding,
                    ToggleState = Label.State,
                    Flag = Options.Flag,
                    Callback = Options.Callback,
                    Count = #Label.ColorPickers + 1,
                })
                --
                return Keybind
            end
            --
            --[[function Label:Update()
                LabelText.Size = UDim2.new(LabelText.Size.X.Scale, LabelText.Size.X.Offset, 0, math.huge)
                LabelText.Size = UDim2.new(LabelText.Size.X.Scale, LabelText.Size.X.Offset, 0, LabelText.TextBounds.Y)
                PreviewLabel.Size = UDim2.new(PreviewLabel.Size.X.Scale, PreviewLabel.Size.X.Offset, 0, LabelName.TextBounds.Y + 6)
            end]]
        end
        --
        --Label:Update()
        --
        if Options.Hidden then
            Label:SetVisible(false)
        end
        --
        return Label
    end
    --
    function Library:TextBox(Options)
        Options = Library:Validate({
            Default = "",
            Name = "Preview TextBox",
            Labelled = false,
            Placeholder = "",
            Max = 32,
            Parent = nil,
            Size = UDim2.new(1, 0, 0, 19),
            Position = UDim2.new(0, 0, 0, 0),
            NumbersOnly = false,
            ClearOnFocus = false,
            Hidden = false,
            TypedCheck = false,
            CheckIfPressedEnter = false,
            Risky = false,
            Flag = Library.NewFlag(),
            Callback = function() end
        }, Options or {})
        --
        local TextBox = {
            Focused = false,
            Hovering = false,
            Hiding = false,
        }
        --
        Library.Flags[Options.Flag] = TextBox
        --
        local PreviewTextBox = Library:CreateObject("Frame", {
            Name = "PreviewTextBox",
            BackgroundTransparency = 1,
            Size = Options.Size,
            Position = Options.Position,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = Options.Parent
        })
        TextBox.OVXRow = PreviewTextBox
        TextBox.OVXFlag = Options.Flag
        TextBox.OVXName = Options.Name
        Library.OVXControls = Library.OVXControls or {}
        table.insert(Library.OVXControls, TextBox)
        --
        if Options.Labelled then
            Library:CreateObject("TextLabel", {
                Name = "TextBoxLabel", Text = Options.Name, Position = UDim2.fromOffset(0, 0), Size = UDim2.new(1, -5, 0, 17),
                BackgroundTransparency = 1, TextColor3 = Library.Theme.Default.TextColor, FontFace = Library.UI.NewFont,
                TextSize = Library.UI.FontSize, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 3, Parent = PreviewTextBox,
            })
        end
        local TextBoxOutline = Library:CreateObject("Frame", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "TextBoxOutline",
            Position = Options.Labelled and UDim2.fromOffset(-1, 18) or UDim2.new(0, -1, 0, 0),
            Size = UDim2.new(1, -19, 0, 19),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            Parent = PreviewTextBox
        })
        --
        local TextBoxInline = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Name = "TextBoxInline",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(50, 50, 50),
            Parent = TextBoxOutline
        })
        --
        local TextBoxMain = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Name = "TextBoxMain",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(24, 24, 24),
            Parent = TextBoxInline
        })
        --
        local TextBoxObject = Library:CreateObject("TextBox", {
            FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            TextColor3 = Library.Theme.Default.TextColor,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Text = "",
            ZIndex = 3,
            Size = UDim2.new(1, 0, 1, 0),
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            SelectionStart = 1,
            ClearTextOnFocus = Options.ClearOnFocus,
            PlaceholderColor3 = Library.Theme.Default.TextColor,
            TextXAlignment = Enum.TextXAlignment.Left,
            PlaceholderText = Options.Labelled and (Options.Placeholder ~= "" and Options.Placeholder or ("Enter " .. Options.Name)) or "_",
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = TextBoxMain
        })
        --
        TextBox.Object = TextBoxObject
        --
        local UIPadding_6 = Library:CreateObject("UIPadding", {
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 5),
            Parent = TextBoxObject
        })
        --
        local UIPadding_7 = Library:CreateObject("UIPadding", {
            PaddingLeft = UDim.new(0, 20),
            Parent = PreviewTextBox
        })
        --
        do -- Functions
            function TextBox:SetVisible(Bool)
                local OldValues = Library.Objects[PreviewTextBox]
                --
                TextBox.Hiding = not Bool
                TextBoxObject.Visible = Bool
                --
                if Bool then
                    Library.Objects[PreviewTextBox] = {PreviewTextBox, OldValues[2], true}
                end
                --
                Library:Fade(Bool, Library:GetObjectsTable(PreviewTextBox), PreviewTextBox, 0.075)
                Library:TweenObject(PreviewTextBox, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Bool and Options.Size or UDim2.new(1, 0, 0, -10)}, function()
                    if not Bool and TextBox.Hiding then
                        Library.Objects[PreviewTextBox] = {PreviewTextBox, OldValues[2], false}
                    end
                end)
            end
            --
            function TextBox:Get()
                return TextBoxObject.Text
            end
            function TextBox:Set(Value)
                if type(Value) ~= "string" then return end
                TextBoxObject.Text = Value:sub(1, Options.Max)
                Options.Callback(TextBoxObject.Text)
            end
        end
        --
        do -- Connections
            Library:Connection(TextBoxObject:GetPropertyChangedSignal("Text"), function()
                TextBoxObject.Text = TextBoxObject.Text:sub(1, Options.Max)
                --
                if Options.NumbersOnly then
                    TextBoxObject.Text = TextBoxObject.Text:gsub('[^%d%.%-]+', '')
                end
                --
                if Options.TypedCheck then
                    Library.Flags[Options.Flag] = TextBox
                    Options.Callback(TextBoxObject.Text)
                end
                --
                TextBox.Focused = true
            end)
            --
            Library:Connection(TextBoxObject.Focused, function()
                if Library.UI.Faded then return end
                --
                if TextBox.Hiding then
                    TextBoxObject:ReleaseFocus()
                    --
                    return
                end
                --
                TextBox.Focused = true
                --
                TextBoxObject.TextColor3 = Library.Theme.Default.Accent
                --
                Library:AddTheme(TextBoxObject, {
                    TextColor3 = "Accent",
                })
                --
                TextBoxObject.PlaceholderText = ""
            end)
            --
            Library:Connection(TextBoxObject.FocusLost, function(EnterPressed)
                if Options.CheckIfPressedEnter and not EnterPressed then return end
                --
                TextBox.Focused = false
                TextBoxObject.PlaceholderText = "_"
                --
                TextBoxObject.TextColor3 = Library.Theme.Default.TextColor
                --
                Library:AddTheme(TextBoxObject, {
                    TextColor3 = "TextColor",
                })
                --
                Library.Flags[Options.Flag] = TextBox
                Options.Callback(TextBoxObject.Text)
            end)
        end
        --
        if Options.Hidden then
            TextBox:SetVisible(false)
        end
        --
        return TextBox
    end
    --
    function Library:List(Options)
        Options = Library:Validate({
            Size = 100,
            Hidden = false,
            Flag = Library.NewFlag(),
            Callback = function() end
        }, Options or {})
        --
        local List = {
            CurrentValue = nil,
            CurrentValueName = nil,
            Items = {},
        }
        --
        Library.Flags[Options.Flag] = List
        --
        local PreviewList = Library:CreateObject("Frame", {
            Name = "PreviewList",
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Options.Size),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = Options.Parent
        })
        List.OVXRow = PreviewList
        List.OVXFlag = Options.Flag
        List.OVXName = Options.Name
        Library.OVXControls = Library.OVXControls or {}
        table.insert(Library.OVXControls, List)
        --
        local UIPadding_11 = Library:CreateObject("UIPadding", {
            PaddingLeft = UDim.new(0, 20),
            Parent = PreviewList
        })
        --
        local ListOutline = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -19, 1, -18),
            Name = "ListOutline",
            Position = UDim2.new(0, -1, 0, 18),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            Parent = PreviewList
        })
        --
        local ListMain = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Name = "ListMain",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 4,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(35, 35, 35),
            Parent = ListOutline
        })
        --
        local DownArrow = Library:CreateObject("ImageButton", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "DownArrow",
            Image = "rbxassetid://15540867448",
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -10, 1, -9),
            Size = UDim2.new(0, 5, 0, 4),
            ZIndex = 7,
            Visible = false,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = ListMain
        })
        --
        local UpArrow = Library:CreateObject("ImageButton", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "UpArrow",
            Image = "rbxassetid://15540851994",
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -10, 0, 5),
            Size = UDim2.new(0, 5, 0, 4),
            ZIndex = 7,
            Visible = false,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = ListMain
        })
        --
        local ListScrolling = Library:CreateObject("ScrollingFrame", {
            ScrollBarImageColor3 = Color3.fromRGB(65, 65, 65),
            MidImage = "rbxassetid://158362264",
            Active = true,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ScrollBarThickness = 5,
            Name = "ListScrolling",
            ZIndex = 3,
            TopImage = "rbxassetid://158362264",
            Position = UDim2.new(0, 1, 0, 1),
            Size = UDim2.new(1, -2, 1, -2),
            BottomImage = "rbxassetid://158362264",
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            CanvasPosition = Vector2.new(0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Color3.fromRGB(40, 40, 40),
            Parent = ListOutline
        })
        --
        local UIListLayout_2 = Library:CreateObject("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ListScrolling
        })
        --
        local TextBox = Library:TextBox({Parent = PreviewList, TypedCheck = true, Size = UDim2.new(1, 20, 0, 19), Position = UDim2.new(0, -20, 0, 0), Callback = function(Text)
            List:UpdateSection()
            --
            for _, Frame in ListScrolling:GetChildren() do
                if Frame:IsA("Frame") then
                    Frame.Visible = string.find(Frame.Name:lower(), Text:lower()) and true or false
                end
            end
        end})
        --
        do -- Functions
            function List:Get()
                return List.CurrentValueName
            end
            --
            function List:SetVisible(Bool)
                local OldValues = Library.Objects[PreviewList]
                --
                TextBox.Object.Visible = Bool
                --
                if Bool then
                    Library.Objects[PreviewList] = {PreviewList, OldValues[2], true}
                end
                --
                Library:Fade(Bool, Library:GetObjectsTable(PreviewList, false), PreviewList, 0.075)
                Library:TweenObject(PreviewList, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Bool and UDim2.new(1, 0, 0, Options.Size) or UDim2.new(1, 0, 0, -10)}, function()
                    if not Bool and List.Hiding then
                        Library.Objects[PreviewList] = {PreviewList, OldValues[2], false}
                    end
                end)
            end
            --
            function List:AddValue(Value, Icon)
                if List.Items[Value] then return end
                --
                local ListValue = {
                    Active = false,
                    Hovering = false,
                }
                --
                local InactiveValue = Library:CreateObject("Frame", {
                    Name = Value .. "1",
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 5,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(35, 35, 35),
                    Parent = ListScrolling
                })
                ListValue.Object = InactiveValue
                List.Items[Value] = ListValue
                --
                local Button_912 = Library:CreateObject("TextButton", {
                    FontFace = Library.UI.NewFont,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "Button_9",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextTransparency = 1,
                    TextSize = Library.UI.FontSize,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = InactiveValue
                })
                --
                local ValueName_1 = Library:CreateObject("TextLabel", {
                    FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
                    TextColor3 = Color3.fromRGB(208, 208, 208),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "ValueName_1",
                    BorderSizePixel = 0,
                    Text = Value,
                    RichText = true,
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, 0, 1, 0),
                    ZIndex = 5,
                    TextSize = Library.UI.FontSize,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = InactiveValue
                })
                --
                if Icon then
                    local Color = Icon.Color or Color3.fromRGB(255, 255, 255)
                    --
                    local IconImage = Library:CreateObject("ImageLabel", {
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Image = Icon.Image,
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = Icon.Position or UDim2.new(0, 7, 0.5, 0),
                        BackgroundTransparency = 1,
                        Name = "BackImage",
                        Size = Icon.Size or UDim2.new(0, 13, 0, 13),
                        ZIndex = 5,
                        BorderSizePixel = 0,
                        ImageColor3 = Color,
                        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                        Parent = InactiveValue
                    })
                    --
                    local UIPadding_135 = Library:CreateObject("UIPadding", {
                        PaddingLeft = UDim.new(0, 10),
                        Parent = IconImage
                    })
                end
                --
                ValueName_1.Text = Library:ClampString(Value, ValueName_1.AbsoluteSize.X - 25)
                --
                local UIPadding_13 = Library:CreateObject("UIPadding", {
                    PaddingLeft = UDim.new(0, (Icon and 25 or 10)),
                    Parent = ValueName_1
                })
                --
                do -- Functions
                    function ListValue:Activate()
                        if not ListValue.Active then
                            --
                            if List.CurrentValue then
                                List.CurrentValue:Deactivate()
                            end
                            --
                            ListValue.Active = true
                            --
                            ValueName_1.TextColor3 = Library.Theme.Default.Accent
                            ValueName_1.Text = "<b>" .. Value .. "</b>"
                            --
                            Library:AddTheme(ValueName_1, {
                                TextColor3 = "Accent",
                            })
                            --
                            List.CurrentValue = ListValue
                            List.CurrentValueName = Value
                            Library.Flags[Options.Flag] = List
                            Options.Callback(Value)
                        end
                    end
                    --
                    function ListValue:Deactivate()
                        if ListValue.Active then
                            ListValue.Active = false
                            ListValue.Hovering = false
                            ValueName_1.TextColor3 = Library.Theme.Default.TextColor
                            --
                            Library:AddTheme(ValueName_1, {
                                TextColor3 = "TextColor",
                            })
                        end
                    end
                end
                --
                do -- Connections
                    local OldText = ValueName_1.Text
                    --
                    ListValue.SizeConnection = Library:Connection(PreviewList:GetPropertyChangedSignal("AbsoluteSize"), function()
                        ValueName_1.Text = Library:ClampString(Value, ValueName_1.AbsoluteSize.X - 25)
                    end)
                    --
                    Library:Connection(InactiveValue.MouseEnter, function()
                        if Library.UI.Faded then return end
                        --
                        InactiveValue.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                        OldText = ValueName_1.Text
                        --
                        if not ListValue.Active then
                            ValueName_1.Text = "<b>" .. OldText .. "</b>"
                        end
                    end)
                    --
                    Library:Connection(InactiveValue.MouseLeave, function()
                        if Library.UI.Faded then return end
                        --
                        InactiveValue.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                        --
                        if not ListValue.Active then
                            ValueName_1.Text = OldText
                        end
                    end)
                    --
                    Library:Connection(Button_912.MouseButton1Click, function()
                        if Library.UI.Faded then return end
                        --
                        ListValue:Activate()
                    end)
                end
            end
            --
            function List:RemoveValue(Value)
                local item = List.Items[Value]
                if not item then return end
                if List.CurrentValue == item then List.CurrentValue, List.CurrentValueName = nil, nil end
                if item.SizeConnection then item.SizeConnection:Disconnect() end
                if item.Object then
                    for _, object in ipairs(item.Object:GetDescendants()) do
                        Library.Objects[object], Library.Theme.Objects[object] = nil, nil
                    end
                    Library.Objects[item.Object], Library.Theme.Objects[item.Object] = nil, nil
                    item.Object:Destroy()
                end
                List.Items[Value] = nil
            end
            --
            function List:UpdateSection()
                local CanvasSize = ListScrolling.AbsoluteCanvasSize.Y
                local AbsoluteSize = ListMain.AbsoluteSize.Y
                --
                if CanvasSize > AbsoluteSize then
                    ListMain.Size = UDim2.new(1, -8, 1, -2)
                    UpArrow.Visible = not List:CheckArrows("Up")
                    DownArrow.Visible = not List:CheckArrows("Down")
                else
                    ListMain.Size = UDim2.new(1, -2, 1, -2)
                    UpArrow.Visible = false
                    DownArrow.Visible = false
                end
            end
            --
            function List:CheckArrows(Type)
                if Type == "Up" then
                    return ListScrolling.CanvasPosition == Vector2.new(0, 0)
                elseif Type == "Down" then
                    return ListScrolling.CanvasPosition == Vector2.new(0, ListScrolling.AbsoluteCanvasSize.Y - ListScrolling.AbsoluteSize.Y)
                else
                    return false
                end
            end
        end
        --
        List:UpdateSection()
        --
        do -- Connections
            Library:Connection(ListScrolling.ChildAdded, function()
                List:UpdateSection()
            end)
            --
            Library:Connection(ListScrolling.ChildRemoved, function()
                List:UpdateSection()
            end)
            --
            Library:Connection(ListOutline:GetPropertyChangedSignal("AbsoluteSize"), function()
                List:UpdateSection()
            end)
            --
            Library:Connection(ListScrolling:GetPropertyChangedSignal("AbsoluteSize"), function()
                List:UpdateSection()
            end)
            --
            Library:Connection(ListScrolling:GetPropertyChangedSignal("CanvasPosition"), function()
                List:UpdateSection()
            end)
            --
            Library:Connection(UpArrow.MouseButton1Click, function()
                if Library.UI.Faded then return end
                --
                if not UpArrow.Visible then return end
                --
                Library:TweenObject(ListScrolling, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {CanvasPosition = Vector2.new(0, 0)})
            end)
            --
            Library:Connection(DownArrow.MouseButton1Click, function()
                if Library.UI.Faded then return end
                --
                if not DownArrow.Visible then return end
                --
                Library:TweenObject(ListScrolling, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {CanvasPosition = Vector2.new(0, ListScrolling.AbsoluteCanvasSize.Y - ListScrolling.AbsoluteSize.Y)})
            end)
        end
        --
        if Options.Hidden then
            List:SetVisible(false)
        end
        --
        return List
    end
    --
    function Library:Button(Options)
        Options = Library:Validate({
            Name = "Preview Button",
            Confirmation = false,
            Parent = nil,
            Hidden = false,
            Size = UDim2.new(1, 0, 0, 25),
            Position = UDim2.new(0, 0, 0, 0),
            Risky = false,
            Callback = function() end
        }, Options or {})
        --
        local Button = {
            MouseDown = false,
            Hovering = false,
            WaitingForConfirm = false,
            Hiding = false,
            ConfirmationTime = 0,
            ConfirmationConnection = nil,
        }
        --
        local PreviewButton = Library:CreateObject("Frame", {
            Name = "PreviewButton",
            BackgroundTransparency = 1,
            Size = Options.Size,
            Position = Options.Position,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = Options.Parent
        })
        Button.OVXRow = PreviewButton
        Button.OVXFlag = Options.Flag
        Button.OVXName = Options.Name
        Library.OVXControls = Library.OVXControls or {}
        table.insert(Library.OVXControls, Button)
        --
        local ButtonOutline = Library:CreateObject("Frame", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "ButtonOutline",
            Position = UDim2.new(0, -1, 0, 0),
            Size = UDim2.new(1, -19, 0, 25),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            Parent = PreviewButton
        })
        --
        local ButtonInline = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Name = "ButtonInline",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(50, 50, 50),
            Parent = ButtonOutline
        })
        --
        local ButtonMain_1 = Library:CreateObject("Frame", {
            Size = UDim2.new(1, -2, 1, -2),
            Name = "ButtonMain_1",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            ZIndex = 3,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(220, 220, 220),
            Parent = ButtonInline
        })
        --
        local UIGradient_4 = Library:CreateObject("UIGradient", {
            Rotation = 90,
            Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.fromRGB(39, 39, 39)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(35, 35, 35))
            },
            Parent = ButtonMain_1
        })
        --
        local Button_6 = Library:CreateObject("TextButton", {
            FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            TextColor3 = Options.Risky and Library.Theme.Default.Risky or Library.Theme.Default.TextColor,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "Button_6",
            RichText = true,
            Text = "<b>" .. Options.Name .. "</b>",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 3,
            TextSize = Library.UI.FontSize,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = ButtonOutline
        })
        --
        if Options.Risky then
            Library:AddTheme(Button_6, {
                TextColor3 = "Risky",
            })
        end
        --
        local UIPadding_8 = Library:CreateObject("UIPadding", {
            PaddingLeft = UDim.new(0, 20),
            Parent = PreviewButton
        })
        --
        do -- Functions
            function Button:UpdateSize(Size)
                ButtonOutline.Size = Size
            end
            --
            function Button:UpdatePosition(Position)
                PreviewButton.Position = Position
            end
            --
            function Button:SetVisible(Bool)
                local OldValues = Library.Objects[PreviewButton]
                --
                Button.Hiding = not Bool
                --
                if Bool then
                    Library.Objects[PreviewButton] = {PreviewButton, OldValues[2], true}
                end
                --
                Library:Fade(Bool, Library:GetObjectsTable(PreviewButton), PreviewButton, 0.075)
                Library:TweenObject(PreviewButton, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = Bool and Options.Size or UDim2.new(1, 0, 0, -10)}, function()
                    if not Bool and Button.Hiding then
                        Library.Objects[PreviewButton] = {PreviewButton, OldValues[2], false}
                    end
                end)
            end
            --
            function Button:ConfirmationStart()
                Button.MouseDown = true
                Button.WaitingForConfirm = true
                Button.ConfirmationTime = 3
                Button_6.Text = "<b>Are you sure?</b>"
                --
                if Button.ConfirmationConnection then
                    coroutine.close(Button.ConfirmationConnection)
                    Button.ConfirmationConnection = nil
                end
                --
                Button.ConfirmationConnection = coroutine.create(function()
                    for i = 1, 3 do 
                        task.wait(1)
                        --
                        Button.ConfirmationTime = Button.ConfirmationTime - 1
                        --
                        if Button.ConfirmationTime <= 0 then
                            Button_6.Text = "<b>" .. Options.Name .. "</b>"
                            --
                            if Button.MouseDown then
                                Library:TweenObject(Button_6, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {TextColor3 = Library.Theme.Default.TextColor})
                                --
                                Button.MouseDown = false
                                Button.WaitingForConfirm = false
                            end
                            --
                            break
                        end
                    end
                end)
                --
                coroutine.resume(Button.ConfirmationConnection)
            end
        end
        --
        do -- Connections
            Library:Connection(Button_6.MouseButton1Down, function()
                if Library.UI.Faded then return end
                --
                if Button.Hiding or Button.OVXVersionHidden then return end
                --
                Library:TweenObject(ButtonMain_1, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(180, 180, 180)})
                --
                if Options.Confirmation then
                    if not Button.WaitingForConfirm then
                        Button:ConfirmationStart()
                    else
                        if Button.ConfirmationConnection then
                            coroutine.close(Button.ConfirmationConnection)
                            Button.ConfirmationConnection = nil
                        end
                        --
                        Options.Callback()
                        Button.MouseDown = true
                        Button.Hovering = false
                        Button.WaitingForConfirm = false
                        --
                        Library:TweenObject(ButtonMain_1, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(180, 180, 180)})
                        --
                        Button_6.Text = "<b>" .. Options.Name .. "</b>"
                    end
                else
                    Options.Callback()
                    Button.MouseDown = true
                end
            end)
            --
            Library:Connection(UserInputService.InputEnded, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 and Button.MouseDown and not Button.WaitingForConfirm then
                    Button.Hovering = false
                    Button.MouseDown = false
                end
                --
                Library:TweenObject(ButtonMain_1, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(220, 220, 220)})
            end)
            --
            Library:Connection(ButtonOutline.MouseEnter, function()
                if Library.UI.Faded then return end
                --
                if not Button.MouseDown then
                    Button.Hovering = true
                    Library:TweenObject(ButtonMain_1, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(255, 255, 255)})
                end	
            end)
            --
            Library:Connection(ButtonOutline.MouseLeave, function()
                if Library.UI.Faded then return end
                --
                if not Button.MouseDown then
                    Button.Hovering = false
                    Library:TweenObject(ButtonMain_1, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(220, 220, 220)})
                end	
            end)
        end
        --
        if Options.Hidden then
            Button:SetVisible(false)
        end
        --
        return Button
    end
    --
    -- OV-X header uses the supplied logo asset; availability depends on Roblox.
    function Library:CreateBrandHeader(parent)
        local header = Library:CreateObject("Frame", {
            Name = "OVXHeader", Position = UDim2.new(0, 1, 0, 5), Size = UDim2.new(1, -2, 0, 38),
            BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(25, 19, 35), Parent = parent,
        })
        local line = Library:CreateObject("Frame", {
            Name = "OVXAccent", Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1),
            BorderSizePixel = 0, BackgroundColor3 = Library.Theme.Default.Accent, Parent = header,
        })
        Library:AddTheme(line, {BackgroundColor3 = "Accent"})
        local holder = Library:CreateObject("Frame", {
            Name = "OVXLogoHolder", Position = UDim2.fromOffset(5, 1), Size = UDim2.fromOffset(42, 36),
            BackgroundTransparency = 1, ClipsDescendants = true, Parent = header,
        })
        local glow = Library:CreateObject("ImageLabel", {
            Name = "LogoGlow", Image = "rbxassetid://125798259157903", ImageColor3 = Color3.fromRGB(173, 76, 255),
            ImageTransparency = 0.68, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1.35, 1.35), Parent = holder,
        })
        local logo = Library:CreateObject("ImageLabel", {
            Name = "OVXLogo", Image = "rbxassetid://125798259157903", ScaleType = Enum.ScaleType.Fit,
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(2.1, 2.1), BackgroundTransparency = 1, Visible = true, Parent = holder,
        })
        Library:BindImage(logo, "rbxassetid://125798259157903")
        Library:BindImage(glow, "rbxassetid://125798259157903")
        Library:Connection(RunService.RenderStepped, function(dt)
            if Library.UI.Faded then return end
            holder.Rotation = (holder.Rotation + math.min(dt, 0.1) * 35) % 360
            glow.ImageTransparency = 0.6 + 0.12 * math.sin(os.clock() * 2)
        end, "OV-X logo animation")
        local brandTitle = Library:CreateObject("TextLabel", {
            Name = "OVXTitle", Text = "OV-X", Position = UDim2.fromOffset(49, 1), Size = UDim2.new(1, -57, 1, -2),
            BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(236, 224, 249), TextSize = 19,
            Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left, Parent = header,
        })
        Library:CreateObject("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(255, 235, 255), Color3.fromRGB(176, 70, 230)), Rotation = 90, Parent = brandTitle})
        Library:CreateObject("UIStroke", {Color = Color3.fromRGB(104, 46, 145), Thickness = 1, Transparency = 0.35, Parent = brandTitle})
        return header
    end
    function Library:Window(Options)
        Options = Library:Validate({
            Name = "gamesense",
            Size = UDim2.new(0, 700, 0, 612),
            MinResize = UDim2.new(0, 500, 0, 400),
            MaxResize = UDim2.new(0, 10000, 0, 10000),
            CloseBind = Enum.KeyCode.Insert,
        }, Options or {})
        --
        local Window = {
            Visible = true,
            CurrentTab = nil,
            Tabs = {},
        }
        --
        local MainUI = Library:CreateObject("ScreenGui", {
            ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
            DisplayOrder = 1000,
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
            Name = "\0",
            Parent = gethui()
        })
        --
        Library.UI.ScreenGUI = MainUI
        --
        local Outline = Library:CreateObject("Frame", {
            Name = "Outline",
            Position = UDim2.new(0.5, 0, 0.5, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = Options.Size,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            Parent = MainUI
        })
        --
        Outline:SetAttribute("g", Window.CurrentTab)
        Library.UI.MainUI = Outline
        --
        Outline.Position = UDim2.fromOffset((Viewport.X / 2) - (Outline.Size.X.Offset / 2), (Viewport.Y / 2) - (Outline.Size.Y.Offset / 2))
        Outline.Active = true
        Outline.Draggable = true
        --
        local Inline = Library:CreateObject("Frame", {
            Name = "Inline",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, -2, 1, -2),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(60, 60, 60),
            Parent = Outline
        })
        --
        local Inner = Library:CreateObject("Frame", {
            Name = "Inner",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, -2, 1, -2),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(40, 40, 40),
            Parent = Inline
        })
        --
        local Outline_1 = Library:CreateObject("Frame", {
            Name = "Outline_1",
            Position = UDim2.new(0, 3, 0, 3),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, -6, 1, -6),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(60, 60, 60),
            Parent = Inner
        })
        --
        local PatternHolder = Library:CreateObject("Frame", {
            Name = "PatternHolder",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, -2, 1, -2),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(20, 20, 20),
            Parent = Outline_1
        })
        --
        local Pattern = Library:CreateObject("ImageLabel", {
            ImageColor3 = Color3.fromRGB(12, 12, 12),
            ScaleType = Enum.ScaleType.Tile,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Image = "rbxassetid://8547666218",
            BackgroundTransparency = 1,
            Name = "Pattern",
            Size = UDim2.new(1, 0, 1, 0),
            TileSize = UDim2.new(0, 8, 0, 8),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = PatternHolder
        })
        --
        local TopBarGradientHolder = Library:CreateObject("Frame", {
            Name = "TopBarGradientHolder",
            Position = UDim2.new(0, 1, 0, 1),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, -2, 0, 4),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = Outline_1
        })
        --
        local GradientBar = Library:CreateObject("ImageLabel", {
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Image = "rbxassetid://8508019876",
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 1, 0, 1),
            Name = "GradientBar",
            Size = UDim2.new(1, -2, 1, -2),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = TopBarGradientHolder
        })
        --
        local UIGradient = Library:CreateObject("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new{
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(1, 0.550000011920929)
            },
            Color = ColorSequence.new{
                ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 12, 12)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0))
            },
            Parent = TopBarGradientHolder
        })
        --
        local brandHeader = Library:CreateBrandHeader(Outline_1)
        local tabTitle = Library:CreateObject("TextLabel", {
            Name = "ActiveTabHeader", Position = UDim2.fromOffset(122, 0), Size = UDim2.new(1, -320, 1, 0),
            BackgroundTransparency = 1, Text = "", TextColor3 = Color3.fromRGB(196, 169, 225),
            Font = Enum.Font.GothamBlack, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5, Parent = brandHeader,
        })
        --
        -- Search real controls, not explanatory labels or duplicate proxies.
        function Library:OVXSearchControls(query)
            query = tostring(query or ""):lower():match("^%s*(.-)%s*$")
            local matches = {}
            if #query == 0 then return matches end
            for index, control in ipairs(self.OVXControls or {}) do
                local row = control.OVXRow
                local info = row and self.OVXSections and self.OVXSections[row.Parent]
                local flag = type(control.OVXFlag) == "string" and control.OVXFlag or ""
                local isDescription = control.OVXIsLabel and flag == ""
                local ok, name = pcall(function() return control.GetName and control:GetName() or control.OVXName end)
                if info and not control.OVXVersionHidden and not isDescription and ok and type(name) == "string" and name ~= "" then
                    local lower = name:lower()
                    local namePos = lower:find(query, 1, true)
                    local flagPos = flag:lower():find(query, 1, true)
                    local sectionPos = tostring(info.name):lower():find(query, 1, true)
                    if namePos or flagPos or sectionPos then
                        local rank = lower == query and 0 or namePos == 1 and 1 or namePos and 2 or flagPos and 3 or 4
                        table.insert(matches, {control = control, info = info, name = name, rank = rank, order = index})
                    end
                end
            end
            table.sort(matches, function(a, b)
                if a.rank ~= b.rank then return a.rank < b.rank end
                return a.order < b.order
            end)
            return matches
        end
        -- Feature search navigates to existing controls rather than duplicating them.
        function Library.OVXInstallSearch()
            local search = Library:CreateObject("TextBox", {
                Name = "QuickSearch", Position = UDim2.new(1, -184, 0, 8), Size = UDim2.fromOffset(172, 22),
                BackgroundColor3 = Color3.fromRGB(35, 27, 48), BorderColor3 = Color3.fromRGB(105, 65, 140),
                Text = "", PlaceholderText = "Find a feature...", TextColor3 = Color3.fromRGB(230, 220, 240),
                PlaceholderColor3 = Color3.fromRGB(150, 130, 165), ClearTextOnFocus = false,
                Font = Enum.Font.Code, TextSize = 12, ZIndex = 7, Parent = brandHeader,
            })
            local results = Library:CreateObject("Frame", {
                Name = "SearchResults", BackgroundColor3 = Color3.fromRGB(24, 19, 32), BorderColor3 = Color3.fromRGB(125, 75, 168),
                Size = UDim2.fromOffset(300, 52), Visible = false, ZIndex = 9000, Parent = MainUI,
            }, true)
            local heading = Library:CreateObject("TextLabel", {
                Name = "SearchStatus", BackgroundColor3 = Color3.fromRGB(39, 28, 52), BorderSizePixel = 0,
                Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 0, 27),
                Text = "| SEARCHING... |", TextColor3 = Color3.fromRGB(214, 180, 240),
                TextSize = 12, Font = Enum.Font.GothamBold, ZIndex = 9001, Parent = results,
            }, true)
            local list = Library:CreateObject("ScrollingFrame", {
                Name = "SearchList", Position = UDim2.fromOffset(1, 29), Size = UDim2.new(1, -2, 1, -30),
                CanvasSize = UDim2.new(), BackgroundTransparency = 1, BorderSizePixel = 0,
                ScrollBarThickness = 4, ScrollBarImageColor3 = Color3.fromRGB(144, 92, 185),
                ZIndex = 9001, Parent = results,
            }, true)
            local buttons, matches, generation, searchOpen = {}, {}, 0, false
            local function close()
                generation += 1
                searchOpen = false
                results.Visible = false
            end
            local function position()
                local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                local width = math.min(300, math.max(120, viewport.X - 8))
                local anchor = search.AbsolutePosition
                local x = math.clamp(anchor.X + search.AbsoluteSize.X - width, 4, math.max(4, viewport.X - width - 4))
                local y = math.clamp(anchor.Y + search.AbsoluteSize.Y + 3, 4, math.max(4, viewport.Y - results.AbsoluteSize.Y - 4))
                results.Position = UDim2.fromOffset(x, y)
                if results.Size.X.Offset ~= width then results.Size = UDim2.fromOffset(width, results.Size.Y.Offset) end
            end
            local function navigate(item)
                if not item or not item.control.OVXRow.Parent or not item.info.frame.Parent then return end
                local control, info = item.control, item.info
                if info.selectPage and control.OVXPage and control.OVXPage ~= 0 then info.selectPage(control.OVXPage) end
                if control.OVXOwner then
                    local master = Library.Flags[control.OVXOwner]
                    if master and master.OVXGroup and master.OVXSetGroupOpen then master:OVXSetGroupOpen(true) end
                end
                info.tab:Activate()
                local function scrollTo()
                    if not info.frame.Parent or not control.OVXRow.Parent or Library.UI.Faded then return end
                    local outer, section = info.frame.Parent, info.frame
                    local y = section.AbsolutePosition.Y - outer.AbsolutePosition.Y + outer.CanvasPosition.Y
                    outer.CanvasPosition = Vector2.new(0, math.max(0, y - 5))
                    local inner = control.OVXRow.Parent
                    local iy = control.OVXRow.AbsolutePosition.Y - inner.AbsolutePosition.Y + inner.CanvasPosition.Y
                    inner.CanvasPosition = Vector2.new(0, math.max(0, iy - 15))
                end
                task.defer(scrollTo)
                task.delay(math.max(0.25, Library.UI.TweenSpeed + 0.05), scrollTo)
                close(); search.Text = ""; search:ReleaseFocus()
            end
            local function makeButton(i)
                local button = Library:CreateObject("TextButton", {
                    Name = "SearchResult", Position = UDim2.fromOffset(0, (i - 1) * 46), Size = UDim2.new(1, -5, 0, 46),
                    BackgroundColor3 = Color3.fromRGB(31, 25, 42), BorderSizePixel = 0, Text = "",
                    AutoButtonColor = false, ZIndex = 9002, Parent = list,
                }, true)
                local title = Library:CreateObject("TextLabel", {
                    Name = "ResultName", BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 2),
                    Size = UDim2.new(1, -18, 0, 25), TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = Color3.fromRGB(238, 229, 246), TextSize = 12, Font = Enum.Font.Code, ZIndex = 9003, Parent = button,
                }, true)
                local path = Library:CreateObject("TextLabel", {
                    Name = "ResultPath", BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 27),
                    Size = UDim2.new(1, -18, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
                    TextColor3 = Color3.fromRGB(170, 143, 190), TextSize = 10, Font = Enum.Font.Code, ZIndex = 9003, Parent = button,
                }, true)
                Library:Connection(button.MouseEnter, function() button.BackgroundColor3 = Color3.fromRGB(61, 42, 79) end, "search hover")
                Library:Connection(button.MouseLeave, function() button.BackgroundColor3 = Color3.fromRGB(31, 25, 42) end, "search hover end")
                Library:Connection(button.MouseButton1Click, function() navigate(matches[i]) end, "quick search result")
                buttons[i] = {button = button, title = title, path = path}
            end
            local function refresh()
                generation += 1
                local request = generation
                local query = search.Text:lower():match("^%s*(.-)%s*$")
                if Library.UI.Faded then close(); return end
                if not searchOpen then
                    if UserInputService:GetFocusedTextBox() ~= search then close(); return end
                    searchOpen = true
                end
                table.clear(matches)
                for _, entry in ipairs(buttons) do entry.button.Visible = false end
                results.Size = UDim2.fromOffset(300, 56)
                heading.Text = #query == 0 and "| TYPE TO SEARCH |" or "| SEARCHING... |"
                results.Visible = true; position()
                if #query == 0 then return end
                task.delay(0.12, function()
                    if generation ~= request or not results.Parent or Library.UI.Faded then return end
                    local found = Library:OVXSearchControls(query)
                    local limit = math.min(#found, 100)
                    for i = 1, limit do
                        matches[i] = found[i]
                        if not buttons[i] then makeButton(i) end
                        local entry = buttons[i]
                        entry.title.Text = found[i].name
                        entry.path.Text = (found[i].info.tab.Name or "") .. "  /  " .. found[i].info.name
                        entry.button.Visible = true
                    end
                    heading.Text = limit == 0 and "| NO RESULTS |" or ("| RESULTS  ·  " .. #found .. " |")
                    local height = math.max(26, math.min(limit * 46, 322))
                    results.Size = UDim2.fromOffset(300, 30 + height)
                    list.CanvasSize = UDim2.fromOffset(0, limit * 46)
                    list.CanvasPosition = Vector2.new(0, 0)
                    position()
                end)
            end
            Library:Connection(search:GetPropertyChangedSignal("Text"), refresh, "quick search")
            Library:Connection(search.Focused, function() searchOpen = true; refresh() end, "quick search focus")
            Library:Connection(UserInputService.InputBegan, function(input)
                if input.KeyCode == Enum.KeyCode.Escape then close(); search:ReleaseFocus(); return end
                if input.UserInputType == Enum.UserInputType.MouseButton1 and results.Visible then
                    local p = UserInputService:GetMouseLocation()
                    local function inside(gui)
                        local a, size = gui.AbsolutePosition, gui.AbsoluteSize
                        return p.X >= a.X and p.Y >= a.Y and p.X <= a.X + size.X and p.Y <= a.Y + size.Y
                    end
                    if not inside(results) and not inside(search) then close() end
                end
            end, "quick search dismiss")
            Library:Connection(RunService.RenderStepped, function()
                if results.Visible then if Library.UI.Faded then close() else position() end end
            end, "quick search visibility")
        end
        --
        local SideBarMain = Library:CreateObject("Frame", {
            Name = "SideBarMain",
            Position = UDim2.new(0, 1, 0, 44),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(0, 75, 1, -45),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
            ClipsDescendants = true,
            Parent = Outline_1
        })
        --
        local Outline_2 = Library:CreateObject("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Name = "Outline_2",
            Position = UDim2.new(1, 0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(0, 1, 1, 0),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(40, 40, 40),
            Parent = SideBarMain
        })
        --
        local Holder = Library:CreateObject("ScrollingFrame", {
            BackgroundTransparency = 1,
            Name = "Holder", CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 2, ScrollBarImageColor3 = Color3.fromRGB(90, 48, 125), ScrollingDirection = Enum.ScrollingDirection.Y,
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(1, 0, 1, -70),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = SideBarMain
        })
        --
        local BottomHolder = Library:CreateObject("Frame", {
            Name = "BottomTabHolder", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -3),
            Size = UDim2.new(1, 0, 0, 64), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = SideBarMain,
        })
        local UIListLayout = Library:CreateObject("UIListLayout", {
            Padding = UDim.new(0, 0),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = Holder
        })
        --
        local UIPadding = Library:CreateObject("UIPadding", {
            PaddingTop = UDim.new(0, 10),
            Parent = Holder
        })
        --
        local Inline_4 = Library:CreateObject("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Name = "Inline_4",
            Position = UDim2.new(1, -1, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Size = UDim2.new(0, 1, 1, 0),
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            Parent = SideBarMain
        })
        --
        local ResizeButton = Library:CreateObject("TextButton", {
            FontFace = Library.UI.NewFont,
            TextColor3 = Color3.fromRGB(0, 0, 0),
            BorderColor3 = Color3.fromRGB(0, 0, 0),
            Name = "Button",
            AnchorPoint = Vector2.new(1, 1),
            Size = UDim2.new(0, 20, 0, 20),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, 0, 1, 0),
            BorderSizePixel = 0,
            TextTransparency = 1,
            TextSize = Library.UI.FontSize,
            ZIndex = 5,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = Outline
        })
        --
        do -- Functions
            function Window:SetTab(Number)
                for _, popup in ipairs(Library.Popups) do if popup.Open then popup:Toggle(true) end end
                for Index, Tab in Window.Tabs do
                    if Index == Number then
                        if Window.CurrentTab ~= nil then
                            Window.CurrentTab:Deactivate()
                        end
                        --
                        Tab:Activate()
                    end
                end
            end
        end
        --
        do -- Connections
            Library:Connection(UserInputService.InputBegan, function(Input)
                if Input.KeyCode == Library.UI.CloseBind then
                    Window.Visible = not Window.Visible
                    if not Window.Visible then for _, popup in ipairs(Library.Popups) do if popup.Open then popup:Toggle(true) end end end
                    --
                    Library:Fade(Window.Visible, Library.Objects, Outline, 0.2)
                end
            end)
            --
            Library:Resizable(Outline, ResizeButton, Options.MinResize, Options.MaxResize)
        end
        --
        function Window:CreateTab(Options)
            Options = Library:Validate({
                Icon = "rbxassetid://8547236654",
                Name = "",
            }, Options or {})
            --
            local Tab = {
                Name = Options.Name,
                Hovering = false,
                Active = false,
                Index = Library.UI.TabIndex + 1,
                SubSectionEnabled = false,
                DropdownSectionEnabled = false,
                Position = "Bottom",
                Sides = {
                    Left = {
                        Sections = {},
                        Sizes = 0,
                    },
                    Right = {
                        Sections = {},
                        Sizes = 0,
                    }
                }
            }
            --
            Library.UI.TabIndex = Tab.Index
            --
            local TabActive = Library:CreateObject("Frame", {
                BackgroundTransparency = 1,
                Name = "TabActive",
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                Size = UDim2.new(1, -2, 0, 64),
                LayoutOrder = Tab.Index,
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Parent = Options.Name == "Settings" and BottomHolder or Holder
            })
            --
            local Outline_3 = Library:CreateObject("Frame", {
                Name = "Outline_3",
                Size = UDim2.new(1, 0, 1, 0),
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                ZIndex = 2,
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                Visible = false,
                Parent = TabActive
            })
            --
            local tabIndicator = Library:CreateObject("Frame", {
                Name = "SelectedTabAccent", Size = UDim2.new(0, 3, 1, -12), Position = UDim2.fromOffset(0, 6),
                BorderSizePixel = 0, BackgroundColor3 = Color3.fromRGB(192, 93, 248), ZIndex = 4, Visible = false, Parent = TabActive,
            })
            local Inline_1 = Library:CreateObject("Frame", {
                Size = UDim2.new(1, 1, 1, -2),
                Name = "Inline_1",
                Position = UDim2.new(0, 0, 0, 1),
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                ZIndex = 2,
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.fromRGB(82, 42, 108),
                Parent = Outline_3
            })
            --
            local Main = Library:CreateObject("Frame", {
                Size = UDim2.new(1, 1, 1, -2),
                Name = "Main",
                Position = UDim2.new(0, 0, 0, 1),
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                ZIndex = 2,
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.fromRGB(26, 16, 36),
                Parent = Inline_1
            })
            --
            local Pattern_1 = Library:CreateObject("ImageLabel", {
                ImageColor3 = Color3.fromRGB(12, 12, 12),
                ScaleType = Enum.ScaleType.Tile,
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                Name = "Pattern_1",
                Image = "rbxassetid://8547666218",
                BackgroundTransparency = 1,
                TileSize = UDim2.new(0, 8, 0, 8),
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 2,
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                Parent = Main
            })
            --
            local Button = Library:CreateObject("TextButton", {
                FontFace = Font.new("rbxasset://fonts/families/Zekton.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                Name = "Button",
                Text = Options.Icon,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                TextColor3 = Color3.fromRGB(90, 90, 90),
                BorderSizePixel = 0,
                TextTransparency = 1,
                TextSize = Library.UI.FontSize,
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Parent = TabActive
            })
            --
            local Icon = Library:CreateObject("ImageLabel", {
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                Name = "Button",
                Image = Options.Icon,
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(62, 62), ScaleType = Enum.ScaleType.Fit,
                ImageColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                ZIndex = 3,
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Parent = TabActive
            })
            --
            Library:BindImage(Icon, Options.Icon)
            --
            local SectionsHolder = Library:CreateObject("Frame", {
                Name = "SectionsHolder",
                BackgroundTransparency = 1,
                Visible = true,
                Position = UDim2.new(0, 76, 0, 44),
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                Size = UDim2.new(1, -78, 1, -45),
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                ClipsDescendants = true,
                Parent = Outline_1
            })
            --
            local Left = Library:CreateObject("ScrollingFrame", {
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollBarThickness = 4,
                ScrollBarImageColor3 = Color3.fromRGB(70, 70, 70),
                Active = true,
                BackgroundTransparency = 1,
                Name = "Left",
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                Size = UDim2.new(0.5, 0, 1, 0),
                Position = UDim2.new(0, 1, 0, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                ClipsDescendants = true,
                Parent = SectionsHolder
            })
            --
            local UIPadding_1 = Library:CreateObject("UIPadding", {
                PaddingTop = UDim.new(0, 19),
                PaddingBottom = UDim.new(0, 19),
                PaddingRight = UDim.new(0, 8),
                PaddingLeft = UDim.new(0, 21),
                Parent = Left
            })
            --
            local UIListLayout12 = Library:CreateObject("UIListLayout", {
                Padding = UDim.new(0, 19),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = Left
            })
            --
            local Right = Library:CreateObject("ScrollingFrame", {
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollBarThickness = 4,
                ScrollBarImageColor3 = Color3.fromRGB(70, 70, 70),
                Active = true,
                Name = "Right",
                BackgroundTransparency = 1,
                Position = UDim2.new(0.5, 1, 0, 0),
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                Size = UDim2.new(0.5, 0, 1, 0),
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                ClipsDescendants = true,
                Parent = SectionsHolder
            })
            --
            local UIPadding_2 = Library:CreateObject("UIPadding", {
                PaddingTop = UDim.new(0, 19),
                PaddingBottom = UDim.new(0, 19),
                PaddingRight = UDim.new(0, 19),
                PaddingLeft = UDim.new(0, 10),
                Parent = Right
            })
            --
            local UIListLayout52 = Library:CreateObject("UIListLayout", {
                Padding = UDim.new(0, 19),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = Right
            })
            --
            local SectionsHolder2 = Library:CreateObject("Frame", {
                Name = "SectionsHolder",
                BackgroundTransparency = 1,
                Visible = true,
                Position = UDim2.new(0, 76, 0, 44),
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                Size = UDim2.new(1, -78, 1, -45),
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                ClipsDescendants = true,
                Parent = Outline_1
            })
            --
            local SubSectionHolder = Library:CreateObject("Frame", {
                Name = "SubSectionHolder",
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                Size = UDim2.new(1, -39, 0, 61),
                BorderSizePixel = 0,
                ZIndex = 1,
                Visible = false,
                BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                Parent = SectionsHolder2
            })
            --
            Left.Position = UDim2.new(0, 0, 0, Left.AbsoluteSize.Y)
            Right.Position = UDim2.new(0.5, 1, 0, Right.AbsoluteSize.Y)
            SubSectionHolder.Position = UDim2.new(0, 21, 0, SectionsHolder2.AbsoluteSize.Y + SubSectionHolder.AbsoluteSize.Y)
            --
            do -- Functions
                function Tab:MoveSides(State)
                    Tab.MoveGeneration = (Tab.MoveGeneration or 0) + 1
                    local generation = Tab.MoveGeneration
                    task.spawn(function()
                        if generation ~= Tab.MoveGeneration then return end
                        if State then
                            if Tab.Position == "Bottom" then
                                Left.Position = UDim2.new(0, 0, 0, Left.AbsoluteSize.Y)
                                Right.Position = UDim2.new(0.5, 1, 0, Right.AbsoluteSize.Y)
                                SubSectionHolder.Position = UDim2.new(0, 21, 0, SectionsHolder2.AbsoluteSize.Y + SubSectionHolder.AbsoluteSize.Y)
                            else
                                Left.Position = UDim2.new(0, 0, 0, -Left.AbsoluteSize.Y)
                                Right.Position = UDim2.new(0.5, 1, 0, -Right.AbsoluteSize.Y)
                                SubSectionHolder.Position = UDim2.new(0, 21, 0, -(SectionsHolder2.AbsoluteSize.Y + SubSectionHolder.AbsoluteSize.Y))
                            end
                            --
                            Library:TweenObject(SubSectionHolder, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(0, 21, 0, 19)})
                            Library:TweenObject(Left, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(0, 0, 0, 0)})
                            Library:TweenObject(Right, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, 1, 0, 0)})
                        else
                            task.wait(0.001)
                            if generation ~= Tab.MoveGeneration then return end
                            --
                            local SubSectionPosition = Tab.Position == "Bottom" and SectionsHolder2.AbsoluteSize.Y + 10 or -SectionsHolder2.AbsoluteSize.Y
                            local LeftPosition = Tab.Position == "Bottom" and Left.AbsoluteSize.Y + 10 or -Left.AbsoluteSize.Y
                            local RightPosition = Tab.Position == "Bottom" and Right.AbsoluteSize.Y + 10 or -Right.AbsoluteSize.Y
                            --
                            Library:TweenObject(SubSectionHolder, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(0, 21, 0, SubSectionPosition)})
                            Library:TweenObject(Left, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(0, 0, 0, LeftPosition)})
                            Library:TweenObject(Right, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, 1, 0, RightPosition)})
                        end
                    end)
                end
                --
                function Tab:Activate()
                    if not Tab.Active then
                        --
                        if Window.CurrentTab ~= nil then
                            Window.CurrentTab:Deactivate()
                        end
                        --
                        Tab.Active = true
                        Tab:MoveSides(true)
                        --
                        Library:TweenObject(Icon, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {ImageColor3 = Color3.fromRGB(255, 255, 255)})
                        Outline_3.Visible, tabIndicator.Visible = true, true
                        --
                        Window.CurrentTab = Tab
                        tabTitle.Text = "|  " .. string.upper(Options.Name) .. "  |"
                        Outline:SetAttribute("g", table.find(Window.Tabs, Tab))
                    end
                end
                --
                function Tab:Deactivate()
                    if Tab.Active then
                        Tab.Active = false
                        Tab.Hovering = false
                        TabActive.BackgroundTransparency = 1
                        Outline_3.Visible, tabIndicator.Visible = false, false
                        Library:TweenObject(Icon, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {ImageColor3 = Color3.fromRGB(255, 255, 255)})
                        --
                        Tab:MoveSides(false)
                    end
                end
            end
            --
            do -- Connections
                Library:Connection(Outline:GetAttributeChangedSignal("g"), function()
                    if Outline:GetAttribute("g") > Tab.Index then
                        Tab.Position = "Top"
                    elseif Outline:GetAttribute("g") < Tab.Index then
                        Tab.Position = "Bottom"
                    end
                end)
                --
                Library:Connection(Outline:GetPropertyChangedSignal("AbsoluteSize"), function()
                    if not Tab.Active then
                        SubSectionHolder.Position = UDim2.new(0, 21, 0, SectionsHolder2.AbsoluteSize.Y + SubSectionHolder.AbsoluteSize.Y)
                        Left.Position = UDim2.new(0, 0, 0, Left.AbsoluteSize.Y)
                        Right.Position = UDim2.new(0.5, 1, 0, Right.AbsoluteSize.Y)
                    else
                        Left.Position = UDim2.new(0, 0, 0, 0)
                        Right.Position = UDim2.new(0.5, 1, 0, 0)
                    end
                end)
                --
                Library:Connection(Button.MouseButton1Click, function()
                    Tab:Activate()
                end)
                --
                Library:Connection(TabActive.MouseEnter, function()
                    if not Tab.Active then
                        Tab.Hovering = true
                        TabActive.BackgroundTransparency, TabActive.BackgroundColor3 = 0.55, Color3.fromRGB(63, 34, 82)
                        Library:TweenObject(Icon, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {ImageColor3 = Color3.fromRGB(255, 255, 255)})
                    end
                end)
                --
                Library:Connection(TabActive.MouseLeave, function()
                    if not Tab.Active then
                        Tab.Hovering = false
                        TabActive.BackgroundTransparency = 1
                        Library:TweenObject(Icon, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {ImageColor3 = Color3.fromRGB(255, 255, 255)})
                    end
                end)
            end
            --
            Window.Tabs[#Window.Tabs + 1] = Tab
            --
            function Tab:Section(Options)
                Options = Library:Validate({
                    Name = "Preview Section",
                    Side = "Left",
                    Fill = false,
                    Size = 40,
                    ParentOptions = {},
                    Icon = nil,
                    Parent = nil,
                }, Options or {})
                --
                local Section = {
                    Elements = {},
                    SizeButton = nil,
                    Hovering = false,
                    DragConnection = nil,
                    Left = {
                        Order = 1,
                    },
                    Right = {
                        Order = 1,
                    },
                }
                --
                local Parent = Options.Side == "Left" and Left or Right
                --
                local SectionOutline = Library:CreateObject("Frame", {
                    Name = "SectionOutline",
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(1, -6, 0, 70),
                    AutomaticSize = Enum.AutomaticSize.None,
                    BorderSizePixel = 0,
                    ZIndex = 1,
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = Options.Parent or Parent
                })
                --
                table.insert(Tab.Sides[Options.Side].Sections, SectionOutline)
                --
                local SectionInline = Library:CreateObject("Frame", {
                    Name = "SectionInline",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(40, 40, 40),
                    Parent = SectionOutline
                })
                --
                local SectionScrolling = Library:CreateObject("ScrollingFrame", {
                    ScrollBarImageColor3 = Color3.fromRGB(65, 65, 65),
                    MidImage = "rbxassetid://158362264",
                    Active = true,
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ScrollBarThickness = 5,
                    Size = UDim2.new(1, -2, 1, -2),
                    TopImage = "rbxassetid://158362264",
                    Position = UDim2.new(0, 1, 0, 1),
                    CanvasSize = UDim2.new(0, 0, 0, 0),
                    CanvasPosition = Vector2.new(0, 0),
                    BottomImage = "rbxassetid://158362264",
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(40, 40, 40),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    Parent = SectionInline
                })
                --
                local UIListLayout_3 = Library:CreateObject("UIListLayout", {
                    Padding = UDim.new(0, 10),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = SectionScrolling
                })
                --
                local UIPadding_8 = Library:CreateObject("UIPadding", {
                    PaddingTop = UDim.new(0, 19),
                    PaddingBottom = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 18),
                    PaddingLeft = UDim.new(0, 18),
                    Parent = SectionScrolling
                })
                --
                local SectionMain = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, -2, 1, -2),
                    Name = "SectionMain_1",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 1,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(23, 23, 23),
                    Parent = SectionInline
                })
                --
                local SectionFader = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, 0, 0, 20),
                    AnchorPoint = Vector2.new(0, 1),
                    Name = "SectionFader",
                    Position = UDim2.new(0, 0, 1, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 3,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(23, 23, 23),
                    Parent = SectionMain
                })
                --
                local DownArrow = Library:CreateObject("ImageButton", {
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "DownArrow",
                    Image = "rbxassetid://15540867448",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -10, 1, -9),
                    Size = UDim2.new(0, 5, 0, 4),
                    ZIndex = 4,
                    BorderSizePixel = 0,
                    Visible = false,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = SectionMain
                })
                --
                local UpArrow = Library:CreateObject("ImageButton", {
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "UpArrow",
                    Image = "rbxassetid://15540851994",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -10, 0, 5),
                    Size = UDim2.new(0, 5, 0, 4),
                    ZIndex = 4,
                    BorderSizePixel = 0,
                    Visible = false,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = SectionMain
                })
                --
                local UIGradient = Library:CreateObject("UIGradient", {
                    Rotation = -90,
                    Transparency = NumberSequence.new{
                        NumberSequenceKeypoint.new(0, 0),
                        NumberSequenceKeypoint.new(1, 1)
                    },
                    Parent = SectionFader
                })
                --
                local SectionFader2 = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, 0, 0, 20),
                    Name = "SectionFader",
                    Position = UDim2.new(0, 0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 3,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(23, 23, 23),
                    Parent = SectionMain
                })
                --
                local UIGradient = Library:CreateObject("UIGradient", {
                    Rotation = 90,
                    Transparency = NumberSequence.new{
                        NumberSequenceKeypoint.new(0, 0),
                        NumberSequenceKeypoint.new(1, 1)
                    },
                    Parent = SectionFader2
                })
                --
                local TitleInline = Library:CreateObject("Frame", {
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BackgroundTransparency = 0,
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "TitleInline",
                    BorderSizePixel = 0,
                    Parent = SectionOutline,
                    Position = UDim2.new(0, 9, 0, 0),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 5
                })
                --
                local UIGradient2 = Library:CreateObject("UIGradient", {
                    Rotation = 90,
                    Color = ColorSequence.new{
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(19, 19, 19)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 24, 24))
                    },
                    Parent = TitleInline
                })
                --
                local Title = Library:CreateObject("TextButton", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    Parent = SectionOutline,
                    Position = UDim2.new(0, 12, 0, 0),
                    Size = UDim2.new(1, -26, 0, 15),
                    ZIndex = 5,
                    FontFace = Library.UI.NewFont,
                    RichText = true,
                    Text = "<b>" .. Options.Name .. "</b>",
                    TextColor3 = Color3.fromRGB(198, 198, 198),
                    TextSize = Library.UI.FontSize,
                    TextStrokeTransparency = 1,
                    TextXAlignment = "Left"
                })
                --
                local ResizableButton_6 = Library:CreateObject("ImageButton", {
                    ImageColor3 = Color3.fromRGB(40, 40, 40),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    AnchorPoint = Vector2.new(1, 1),
                    Image = "http://www.roblox.com/asset/?id=127012144286347",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -2, 1, -2),
                    Name = "ResizableButton_6",
                    Size = UDim2.new(0, 16, 0, 16),
                    BorderSizePixel = 0,
                    ZIndex = 5,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = SectionOutline
                })
                --
                Section.Elements = {
                    Name = Title,
                    ContentHolder = SectionScrolling,
                }
                Library.OVXSections = Library.OVXSections or {}
                Library.OVXSections[SectionScrolling] = {tab = Tab, outer = Parent, frame = SectionOutline, name = Options.Name}

                --
                Title.Size = UDim2.fromOffset(Title.TextBounds.X, 15)
                TitleInline.Size = UDim2.new(0, Title.TextBounds.X + 6, 0, 2)
                --
                do -- Functions
                    function Section:UpdateSection()
                        local CanvasSizeFloored = math.floor(SectionScrolling.AbsoluteCanvasSize.Y)
                        local AbsoluteSizeFloored = math.floor(SectionMain.AbsoluteSize.Y)
                        --
                        if CanvasSizeFloored > AbsoluteSizeFloored then
                            SectionMain.Size = UDim2.new(1, -8, 1, -2)
                            UpArrow.Visible = not Section:CheckArrows("Up")
                            DownArrow.Visible = not Section:CheckArrows("Down")
                        elseif CanvasSizeFloored == AbsoluteSizeFloored then
                            SectionMain.Size = UDim2.new(1, -2, 1, -2)
                            UpArrow.Visible = false
                            DownArrow.Visible = false
                        end
                    end
                    --
                    function Section:CheckArrows(Type)
                        if Type == "Up" then
                            return SectionScrolling.CanvasPosition == Vector2.new(0, 0)
                        elseif Type == "Down" then
                            return SectionScrolling.CanvasPosition == Vector2.new(0, SectionScrolling.AbsoluteCanvasSize.Y - SectionScrolling.AbsoluteSize.Y)
                        else
                            return false
                        end
                    end
                    --
                    function Section:CalculateHeight(Section, Container)
                        local Padding = 10
                        local Height = 0
                        --
                        for _, Child in Container:GetChildren() do
                            if Child:IsA("GuiObject") and Child.Visible then
                                Height = Height + Child.AbsoluteSize.Y + Padding
                            end
                        end
                        --
                        Section.Size = UDim2.new(Section.Size.X.Scale, Section.Size.X.Offset, 0, math.clamp(Height + 31, 50, SectionOutline.Parent.AbsoluteSize.Y))
                    end
                    --
                    function Section:CalculateButton(Position)
                        if Section.SizeButton then return end
                        --
                        local ButtonOutline = Library:CreateObject("Frame", {
                            Name = "SectionOutline",
                            BorderColor3 = Color3.fromRGB(0, 0, 0),
                            Size = UDim2.new(0, 30, 0, 25),
                            BorderSizePixel = 0,
                            Position = Position,
                            ZIndex = 5,
                            BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                            Parent = Library.UI.ScreenGUI
                        })
                        --
                        local ButtonMain = Library:CreateObject("Frame", {
                            Size = UDim2.new(1, -2, 1, -2),
                            Name = "SectionMain_1",
                            Position = UDim2.new(0, 1, 0, 1),
                            BorderColor3 = Color3.fromRGB(0, 0, 0),
                            ZIndex = 5,
                            BorderSizePixel = 0,
                            BackgroundColor3 = Color3.fromRGB(35, 35, 35),
                            Parent = ButtonOutline
                        })
                        --
                        local ButtonText = Library:CreateObject("TextLabel", {
                            AnchorPoint = Vector2.new(0, 0.5),
                            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                            BackgroundTransparency = 1,
                            BorderColor3 = Color3.fromRGB(0, 0, 0),
                            BorderSizePixel = 0,
                            Parent = ButtonOutline,
                            Position = UDim2.new(0, 0, 0.5, -1),
                            Size = UDim2.new(1, 0, 1, 0),
                            ZIndex = 5,
                            FontFace = Library.UI.NewFont,
                            RichText = true,
                            Text = "Calculate height",
                            TextColor3 = Color3.fromRGB(198, 198, 198),
                            TextSize = Library.UI.FontSize,
                            TextStrokeTransparency = 1,
                            TextXAlignment = "Left"
                        })
                        --
                        local UIPadding_82 = Library:CreateObject("UIPadding", {
                            PaddingLeft = UDim.new(0, 8),
                            Parent = ButtonText
                        })
                        --
                        local Button_945 = Library:CreateObject("TextButton", {
                            FontFace = Library.UI.NewFont,
                            TextColor3 = Color3.fromRGB(0, 0, 0),
                            BorderColor3 = Color3.fromRGB(0, 0, 0),
                            Name = "Button_9",
                            BackgroundTransparency = 1,
                            ZIndex = 5,
                            Size = UDim2.new(1, 0, 1, 0),
                            BorderSizePixel = 0,
                            TextTransparency = 1,
                            TextSize = Library.UI.FontSize,
                            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                            Parent = ButtonOutline
                        })
                        --
                        Section.SizeButton = ButtonOutline
                        ButtonOutline.Size = UDim2.fromOffset(ButtonText.TextBounds.X + 16, 25)
                        ButtonOutline.BackgroundTransparency = 1
                        ButtonMain.BackgroundTransparency = 1
                        ButtonText.TextTransparency = 1
                        Button_945.TextTransparency = 1
                        --
                        do -- Connections
                            Library:Connection(Button_945.MouseEnter, function()
                                Section.Hovering = true
                            end)
                            --
                            Library:Connection(Button_945.MouseLeave, function()
                                Section.Hovering = false
                            end)
                            --
                            Library:Connection(Button_945.MouseButton1Click, function()
                                Section.ManualSize = false
                                Section:CalculateHeight(SectionOutline, SectionScrolling)
                                Library:Fade(false, Library:GetObjectsTable(ButtonOutline, true), ButtonOutline, 0.1)
                                --
                                task.delay(Library.UI.TweenSpeed, function()
                                    for _, Value in ButtonOutline:GetDescendants() do
                                        Value:Destroy()
                                    end
                                    --
                                    ButtonOutline:Destroy()
                                    Section.SizeButton = nil
                                end)
                            end)
                        end
                        --
                        Library:Fade(true, Library:GetObjectsTable(ButtonOutline, true), ButtonOutline, 0.1)
                    end
                end
                --
                do -- Connections
                    Library:Connection(SectionScrolling.ChildAdded, function()
                        Section:UpdateSection()
                    end)
                    --
                    Library:Connection(SectionScrolling.ChildRemoved, function()
                        Section:UpdateSection()
                    end)
                    --
                    Library:Connection(SectionOutline:GetPropertyChangedSignal("AbsoluteSize"), function()
                        Section:UpdateSection()
                    end)
                    --
                    -- Fit content as gear groups open and close; manual dragging opts out.
                    local function fitSection()
                        Section:UpdateSection()
                        if not Section.ManualSize then
                            local maxHeight = math.max(100, math.min(480, SectionOutline.Parent.AbsoluteSize.Y - 20))
                            local height = math.clamp(UIListLayout_3.AbsoluteContentSize.Y + 33, 55, maxHeight)
                            if math.abs(SectionOutline.Size.Y.Offset - height) > 1 then
                                Library:TweenObject(SectionOutline, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(1, -6, 0, height)})
                            end
                        end
                    end
                    Library:Connection(UIListLayout_3:GetPropertyChangedSignal("AbsoluteContentSize"), fitSection)
                    Library:Connection(Parent:GetPropertyChangedSignal("AbsoluteSize"), fitSection)
                    task.defer(fitSection)
                    --
                    Library:Connection(SectionScrolling:GetPropertyChangedSignal("CanvasPosition"), function()
                        UpArrow.Visible = not Section:CheckArrows("Up")
                        DownArrow.Visible = not Section:CheckArrows("Down")
                    end)
                    --
                    Library:Connection(UpArrow.MouseButton1Click, function()
                        if not UpArrow.Visible then return end
                        --
                        Library:TweenObject(SectionScrolling, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {CanvasPosition = Vector2.new(0, 0)})
                    end)
                    --
                    Library:Connection(DownArrow.MouseButton1Click, function()
                        if not DownArrow.Visible then return end
                        --
                        Library:TweenObject(SectionScrolling, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {CanvasPosition = Vector2.new(0, SectionScrolling.AbsoluteCanvasSize.Y - SectionScrolling.AbsoluteSize.Y)})
                    end)
                    --
                    do -- Dragging
                        Library:Connection(Title.MouseButton1Down, function()
                            Title.TextColor3 = Library.Theme.Default.Accent
                            --
                            Section.DragConnection = Library:Connection(UserInputService.InputChanged, function(Input)
                                if Input.UserInputType == Enum.UserInputType.MouseMovement then
                                    local SelectedOptions = {["SubSection"] = Options.ParentOptions, ["Other"] = {Left, Right}}
                                    local Selected = Tab.SubSectionEnabled and "SubSection" or "Other"
                                    local NewLeft, NewRight = SelectedOptions[Selected][1], SelectedOptions[Selected][2]
                                    local Parent2 = Library:SectionDragging(NewLeft) and NewLeft or Library:SectionDragging(NewRight) and NewRight
                                    local ParentName = Parent2 == NewLeft and "Left" or "Right"
                                    local TopHalf = Parent2 and Input.Position.Y < Parent2.AbsoluteSize.Y / 2
                                    --
                                    if not Parent2 then return end
                                    --
                                    SectionOutline.Parent = Parent2
                                    --
                                    for _, SectionChild in Parent2:GetChildren() do
                                        if SectionChild:IsA("Frame") and SectionChild.Visible then
                                            if SectionChild == SectionOutline then
                                                if TopHalf then
                                                    SectionChild.LayoutOrder = (Tab.DropdownSectionEnabled and Parent2 == NewLeft and 2) or 1
                                                else
                                                    SectionChild.LayoutOrder = Section[ParentName].Order + 1
                                                end
                                            else
                                                if SectionChild.Name == "DropdownSection1" then
                                                    SectionChild.LayoutOrder = 1
                                                else
                                                    SectionChild.LayoutOrder = Section[ParentName].Order
                                                    Section[ParentName].Order = 3
                                                end
                                            end
                                        end
                                    end
                                end
                            end)
                        end)
                    end
                    --
                    do -- Resizing
                        Library:Connection(ResizableButton_6.MouseButton2Click, function()
                            Section:CalculateButton(UDim2.fromOffset(ResizableButton_6.AbsolutePosition.X + ResizableButton_6.AbsoluteSize.X + 4, ResizableButton_6.AbsolutePosition.Y + ResizableButton_6.AbsoluteSize.Y + GuiService:GetGuiInset().Y))
                        end)
                        --
                        Library:Connection(ResizableButton_6.MouseButton1Down, function()
                            ResizableButton_6.ImageColor3 = Library.Theme.Default.Accent
                            SectionInline.BackgroundColor3 = Library.Theme.Default.Accent
                            --
                            SectionOutline.Size = UDim2.new(SectionOutline.Size.X.Scale, SectionOutline.Size.X.Offset, 0, SectionOutline.AbsoluteSize.Y)
                        end)
                        --
                        Library:Connection(UserInputService.InputBegan, function(Input)
                            if Input.UserInputType == Enum.UserInputType.MouseButton1 and Section.SizeButton and not Section.Hovering then
                                Library:Fade(false, Library:GetObjectsTable(Section.SizeButton, true), Section.SizeButton, 0.1)
                                --
                                task.delay(Library.UI.TweenSpeed, function()
                                    for _, Value in Section.SizeButton:GetDescendants() do
                                        Value:Destroy()
                                    end
                                    --
                                    Section.SizeButton:Destroy()
                                    Section.SizeButton = nil
                                end)
                            end
                        end)
                        --
                        do
                            local resizing, startY, startHeight = false, 0, 0
                            Library:Connection(ResizableButton_6.InputBegan, function(input)
                                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                                    Section.ManualSize = true
                                    resizing, startY, startHeight = true, input.Position.Y, SectionOutline.AbsoluteSize.Y
                                end
                            end)
                            Library:Connection(UserInputService.InputChanged, function(input)
                                if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
                                    SectionOutline.Size = UDim2.new(1, -6, 0, math.clamp(startHeight + input.Position.Y - startY, 140, 1600))
                                end
                            end)
                            Library:Connection(UserInputService.InputEnded, function(input)
                                if input.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
                            end)
                        end
                    end
                    --
                    Library:Connection(UserInputService.InputEnded, function(Input)
                        if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                            if Section.DragConnection then Section.DragConnection:Disconnect() Section.DragConnection = nil end
                            Section.Left.Order = 1
                            Section.Right.Order = 1
                            Title.TextColor3 = Color3.fromRGB(198, 198, 198)
                            --
                            ResizableButton_6.ImageColor3 = Color3.fromRGB(40, 40, 40)
                            SectionInline.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
                        end
                    end)
                end
                --
                return setmetatable(Section, Library.Sections)
            end
            --
            function Tab:SubSection(Options)
                Options = Library:Validate({
                    Name = "Preview Sub Section",
                    Options = {},
                    Flag = Library:NewFlag(),
                    Callback = function() end
                }, Options or {})
                --
                local SubSection = {
                    CurrentSection = nil,
                    Sections = {},
                    List = {},
                    Elements = {},
                }
                --
                SubSectionHolder.Visible = true
                Tab.SubSectionEnabled = true
                Tab.Sides.Right.Sizes = 0
                Tab.Sides.Left.Sizes = 0
                --
                local SectionOutline = Library:CreateObject("Frame", {
                    Name = "SectionOutline",
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    ZIndex = 1,
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = SubSectionHolder
                })
                --
                SectionOutline:SetAttribute("g", 0)
                --
                local SectionInline = Library:CreateObject("Frame", {
                    Name = "SectionInline",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    ZIndex = 2,
                    BackgroundColor3 = Color3.fromRGB(40, 40, 40),
                    Parent = SectionOutline
                })
                --
                local SectionMain = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, -2, 1, -2),
                    Name = "SectionMain_1",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(23, 23, 23),
                    Parent = SectionInline
                })
                --
                local UIPadding_81 = Library:CreateObject("UIPadding", {
                    PaddingRight = UDim.new(0, 10),
                    PaddingLeft = UDim.new(0, 10),
                    Parent = SectionMain
                })
                --
                local UIListLayout52 = Library:CreateObject("UIListLayout", {
                    Padding = UDim.new(0, -0),
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    HorizontalAlignment = Enum.HorizontalAlignment.Left,
                    Parent = SectionMain
                })
                --
                local TitleInline = Library:CreateObject("Frame", {
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BackgroundTransparency = 0,
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "TitleInline",
                    BorderSizePixel = 0,
                    Parent = SectionOutline,
                    Position = UDim2.new(0, 9, 0, 0),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 5
                })
                --
                local UIGradient2 = Library:CreateObject("UIGradient", {
                    Rotation = 90,
                    Color = ColorSequence.new{
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(19, 19, 19)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 24, 24))
                    },
                    Parent = TitleInline
                })
                --
                local Title = Library:CreateObject("TextLabel", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    Parent = SectionOutline,
                    Position = UDim2.new(0, 12, 0, 0),
                    Size = UDim2.new(1, -26, 0, 15),
                    ZIndex = 5,
                    FontFace = Library.UI.NewFont,
                    RichText = true,
                    Text = "<b>" .. Options.Name .. "</b>",
                    TextColor3 = Color3.fromRGB(198, 198, 198),
                    TextSize = Library.UI.FontSize,
                    TextStrokeTransparency = 1,
                    TextXAlignment = "Left"
                })
                --
                for Index, Value in Options.Options do
                    local SectionItem = {
                        Active = false,
                        Hovering = false,
                        Position = "Bottom",
                        Elements = {},
                    }
                    --
                    local SectionsHolder2 = Library:CreateObject("Frame", {
                        Name = "SectionsHolder",
                        BackgroundTransparency = 1,
                        Visible = false,
                        Position = UDim2.new(0, 97, 0, 33),
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Size = UDim2.new(1, -112, 1, -34),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        ClipsDescendants = true,
                        Parent = Outline_1
                    })
                    --
                    local UIPadding_141 = Library:CreateObject("UIPadding", {
                        PaddingTop = UDim.new(0, 52),
                        Parent = SectionsHolder2
                    })
                    --
                    local Left2 = Library:CreateObject("Frame", {
                        BackgroundTransparency = 1,
                        Name = "Left2",
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Size = UDim2.new(0.5, 0, 1, 0),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Parent = SectionsHolder2
                    })
                    --
                    local UIPadding_11 = Library:CreateObject("UIPadding", {
                        PaddingTop = UDim.new(0, 19),
                        PaddingBottom = UDim.new(0, 19),
                        PaddingRight = UDim.new(0, 12),
                        Parent = Left2
                    })
                    --
                    local UIListLayout12 = Library:CreateObject("UIListLayout", {
                        Padding = UDim.new(0, 19),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Parent = Left2
                    })
                    --
                    local Right2 = Library:CreateObject("Frame", {
                        Name = "Right2",
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0.5, 0, 0, 0),
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Size = UDim2.new(0.5, 0, 1, 0),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Parent = SectionsHolder2
                    })
                    --
                    local UIPadding_21 = Library:CreateObject("UIPadding", {
                        PaddingTop = UDim.new(0, 19),
                        PaddingBottom = UDim.new(0, 19),
                        PaddingRight = UDim.new(0, 6),
                        PaddingLeft = UDim.new(0, 6),
                        Parent = Right2
                    })
                    --
                    local UIListLayout521 = Library:CreateObject("UIListLayout", {
                        Padding = UDim.new(0, 19),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Parent = Right2
                    })
                    --
                    local Icon = Library:CreateObject("ImageButton", {
                        ImageColor3 = Color3.fromRGB(100, 100, 100),
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Name = "Icon",
                        Image = Value,
                        BackgroundTransparency = 1,
                        Size = UDim2.new(0, 75, 0, 57),
                        ZIndex = 2,
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Parent = SectionMain
                    })
                    --
                    Left2.Position = UDim2.new(0, -(Left2.AbsoluteSize.X * 2), 0, 0)
                    Right2.Position = UDim2.new(0.5, -(Right2.AbsoluteSize.X * 2), 0, 0)
                    --
                    do -- Functions
                        function SectionItem:MoveSides(State)
                            task.spawn(function()
                                if State then
                                    if SectionItem.Position == "Bottom" then
                                        Left2.Position = UDim2.new(0, (Left2.AbsoluteSize.X * 2), 0, 0)
                                        Right2.Position = UDim2.new(0.5, (Right2.AbsoluteSize.X * 2), 0, 0)
                                    else
                                        Left2.Position = UDim2.new(0, -(Left2.AbsoluteSize.X * 2), 0, 0)
                                        Right2.Position = UDim2.new(0.5, -(Right2.AbsoluteSize.X * 2), 0, 0)
                                    end
                                    --
                                    SectionsHolder2.Visible = Outline:GetAttribute("g") == table.find(Window.Tabs, Tab)
                                    Library:TweenObject(Left2, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(0, 1, 0, 0)})
                                    Library:TweenObject(Right2, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, 1, 0, 0)})
                                else
                                    task.wait(0.001)
                                    --
                                    local LeftPosition = SectionItem.Position == "Bottom" and (Left2.AbsoluteSize.X * 2) + 10 or -(Left2.AbsoluteSize.X * 2)
                                    local RightPosition = SectionItem.Position == "Bottom" and (Right2.AbsoluteSize.X * 2) + 10 or -(Right2.AbsoluteSize.X * 2)
                                    --
                                    Library:TweenObject(Left2, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(0, LeftPosition, 0, 0)})
                                    Library:TweenObject(Right2, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Position = UDim2.new(0.5, RightPosition, 0, 0)})
                                end
                            end)
                        end
                        --
                        function SectionItem:Activate()
                            if not SectionItem.Active then
                                if SubSection.CurrentSection ~= nil then
                                    SubSection.CurrentSection:Deactivate()
                                end
                                --
                                SectionItem.Active = true
                                --
                                SectionItem:MoveSides(true)
                                Icon.ImageColor3 = Color3.fromRGB(188, 188, 188)
                                --
                                SubSection.CurrentSection = SectionItem
                                SectionOutline:SetAttribute("g", Index)
                            end
                        end
                        --
                        function SectionItem:Deactivate()
                            if SectionItem.Active then
                                SectionItem.Active = false
                                SectionItem.Hovering = false
                                --
                                SectionItem:MoveSides(false)
                                Icon.ImageColor3 = Color3.fromRGB(93, 93, 93)
                            end
                        end
                        --
                        function SectionItem:Section(Options)
                            Options = Library:Validate({
                                Name = "Preview Section",
                                Side = "Left",
                                Size = 40,
                            }, Options or {})
                            --
                            local Section = Tab:Section({
                                Name = Options.Name,
                                Side = Options.Side,
                                Fill = Options.Fill,
                                Size = Options.Size,
                                Parent = Options.Side == "Left" and Left2 or Right2,
                                ParentOptions = {Left2, Right2},
                                Icon = Icon,
                            })
                            --
                            return Section
                        end
                    end
                    --
                    do -- Connections
                        Library:Connection(Outline:GetPropertyChangedSignal("AbsoluteSize"), function()
                            if not SectionItem.Active then
                                Left2.Position = UDim2.new(0, Left2.AbsoluteSize.X * 2, 0, 0)
                                Right2.Position = UDim2.new(0.5, Right2.AbsoluteSize.X * 2, 0, 0)
                            end
                        end)
                        --
                        Library:Connection(Outline:GetAttributeChangedSignal("g"), function()
                            if Outline:GetAttribute("g") == table.find(Window.Tabs, Tab) then
                                SectionsHolder2.Visible = true
                            end
                        end)
                        --
                        Library:Connection(SectionOutline:GetAttributeChangedSignal("g"), function()
                            if SectionOutline:GetAttribute("g") > Index then
                                SectionItem.Position = "Top"
                            elseif SectionOutline:GetAttribute("g") < Index then
                                SectionItem.Position = "Bottom"
                            end
                        end)
                        --
                        Library:Connection(Left:GetPropertyChangedSignal("AbsolutePosition"), function()
                            if SectionItem.Active then
                                Left2.Position = Left.Position
                            end
                        end)
                        --
                        Library:Connection(Right:GetPropertyChangedSignal("AbsolutePosition"), function()
                            if SectionItem.Active then
                                Right2.Position = Right.Position
                            end
                        end)
                        --
                        Library:Connection(Icon.MouseButton1Click, function()
                            SectionItem:Activate()
                        end)
                        --
                        Library:Connection(Icon.MouseEnter, function()
                            if not SectionItem.Active then
                                SectionItem.Hovering = true
                                Icon.ImageColor3 = Color3.fromRGB(124, 124, 124)
                            end
                        end)
                        --
                        Library:Connection(Icon.MouseLeave, function()
                            if not SectionItem.Active then
                                SectionItem.Hovering = false
                                Icon.ImageColor3 = Color3.fromRGB(93, 93, 93)
                            end
                        end)
                    end
                    --
                    if SubSection.CurrentSection == nil then
                        SectionItem:Activate()
                    end
                    --
                    SubSection.Sections[#SubSection.Sections + 1] = setmetatable(SectionItem, Library.Sections)
                end
                --
                SubSection.Elements = {
                    Name = Title,
                    ContentHolder = SectionMain,
                }
                --
                TitleInline.Size = UDim2.new(0, Title.TextBounds.X + 6, 0, 2)
                --
                return table.unpack(SubSection.Sections)
            end
            --
            function Tab:ImageDropdown(Options)
                Options = Library:Validate({
                    Name = "Weapon Type",
                    Options = {},
                    Default = nil,
                    Flag = Library:NewFlag(),
                    Callback = function() end
                }, Options or {})
                --
                local ImageDropdown = {
                    Open = false,
                    Active = false,
                    Hovering = false,
                    CurrentItem = nil,
                    Scrollable = false,
                    Hiding = false,
                    ContentLength = Library:GetTableLength(Options.Options),
                }
                --
                Tab.DropdownSectionEnabled = true
                Tab.Sides.Left.Sizes = 70
                --
                local DropdownImageOutline = Library:CreateObject("Frame", {
                    Name = "DropdownSection1",
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(1, 0, 0, 51),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = Left
                })
                --
                local DropdownChecker = Library:CreateObject("Frame", {
                    Name = "DropdownChecker",
                    Position = UDim2.new(0, 0, 1, 0),
                    Visible = false,
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    Parent = DropdownImageOutline
                })
                --
                local DropdownImageInline = Library:CreateObject("Frame", {
                    Name = "DropdownImageInline",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(40, 40, 40),
                    Parent = DropdownImageOutline
                })
                --
                local DropdownImageMain = Library:CreateObject("Frame", {
                    Size = UDim2.new(1, -2, 1, -2),
                    Name = "DropdownImageMain",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(23, 23, 23),
                    Parent = DropdownImageInline
                })
                --
                local Button_92 = Library:CreateObject("TextButton", {
                    FontFace = Library.UI.NewFont,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "Button_9",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextTransparency = 1,
                    TextSize = Library.UI.FontSize,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = DropdownImageMain
                })
                --
                local DownArrow = Library:CreateObject("ImageLabel", {
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "DownArrow",
                    Size = UDim2.new(0, 5, 0, 4),
                    AnchorPoint = Vector2.new(1, 0.5),
                    Image = "rbxassetid://15540867448",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -6, 0.5, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    ImageColor3 = Color3.fromRGB(210, 210, 210),
                    Parent = DropdownImageMain
                })
                --
                local Icon = Library:CreateObject("ImageLabel", {
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "Icon",
                    Size = UDim2.new(0, 50, 1, -6),
                    AnchorPoint = Vector2.new(1, 0.5),
                    Image = "rbxassetid://18657040454",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -14, 0.5, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    ImageColor3 = Color3.fromRGB(210, 210, 210),
                    Parent = DropdownImageMain
                })
                --
                local ToggleHolder = Library:CreateObject("Frame", {
                    Name = "ToggleHolder",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 100, 1, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = DropdownImageMain
                })
                --
                local ActualToggleButton = Library:Toggle({
                    Default = false,
                    Name = "Global",
                    SectionName = "ToggleHolder",
                    Parent = ToggleHolder,
                    Risky = false,
                    MainUI = Outline,
                    ZIndex = 2,
                    TabUI = SideBarMain,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    UseToggleOutline = true,
                    Hidden = false,
                    Flag = Options.Flag .. "Extra",
                    Callback = function(State)
                        if ImageDropdown.CurrentItem then
                            ImageDropdown.CurrentItem:SetValue(State)
                            Library.Flags[Options.Flag] = ImageDropdown.CurrentItem
                            Options.Callback(ImageDropdown.CurrentItem.Name, ImageDropdown.CurrentItem.CurrentValue)
                        end
                    end,
                })
                --
                local UIPadding = Library:CreateObject("UIPadding", {
                    PaddingLeft = UDim.new(0, 18),
                    Parent = ToggleHolder
                })
                --
                local TitleInline = Library:CreateObject("Frame", {
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BackgroundTransparency = 0,
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Name = "TitleInline",
                    BorderSizePixel = 0,
                    Parent = DropdownImageOutline,
                    Position = UDim2.new(0, 9, 0, 0),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 5
                })
                --
                local UIGradient2 = Library:CreateObject("UIGradient", {
                    Rotation = 90,
                    Color = ColorSequence.new{
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(19, 19, 19)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 24, 24))
                    },
                    Parent = TitleInline
                })
                --
                local Title = Library:CreateObject("TextButton", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    BorderSizePixel = 0,
                    Parent = DropdownImageOutline,
                    Position = UDim2.new(0, 12, 0, 0),
                    Size = UDim2.new(1, -26, 0, 15),
                    ZIndex = 5,
                    FontFace = Library.UI.NewFont,
                    RichText = true,
                    Text = "<b>" .. Options.Name .. "</b>",
                    TextColor3 = Color3.fromRGB(198, 198, 198),
                    TextSize = Library.UI.FontSize,
                    TextStrokeTransparency = 1,
                    TextXAlignment = "Left"
                })
                --
                local DropdownMainOutline = Library:CreateObject("Frame", {
                    Name = "DropdownMainOutline",
                    Position = UDim2.new(0, 0, 0, 0),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    ZIndex = 50,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(12, 12, 12),
                    Parent = Library.UI.ScreenGUI
                })
                --
                local DropdownMain = Library:CreateObject("Frame", {
                    Name = "DropdownMain",
                    Position = UDim2.new(0, 1, 0, 1),
                    BorderColor3 = Color3.fromRGB(0, 0, 0),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    ZIndex = 50,
                    ClipsDescendants = true,
                    BackgroundColor3 = Color3.fromRGB(35, 35, 35),
                    Parent = DropdownMainOutline
                })
                --
                DropdownMainOutline.BackgroundTransparency = 1
                DropdownMain.BackgroundTransparency = 1
                --
                local UIListLayout_9 = Library:CreateObject("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = DropdownMain
                })
                --
                Title.Size = UDim2.fromOffset(Title.TextBounds.X, 15)
                TitleInline.Size = UDim2.new(0, Title.TextBounds.X + 6, 0, 2)
                --
                for Index, Value in Options.Options do
                    local DropdownOption = {
                        Hovering = false,
                        Active = false,
                        CurrentValue = false,
                        Name = Index,
                    }
                    --
                    local ButtonMain = Library:CreateObject("Frame", {
                        Name = "DropdownMain",
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Size = UDim2.new(1, 0, 0, 30),
                        BorderSizePixel = 0,
                        ZIndex = 50,
                        ClipsDescendants = true,
                        LayoutOrder = Value.Order,
                        BackgroundColor3 = Color3.fromRGB(35, 35, 35),
                        Parent = DropdownMain
                    })
                    --
                    local Button_925 = Library:CreateObject("TextButton", {
                        FontFace = Library.UI.NewFont,
                        TextColor3 = Color3.fromRGB(0, 0, 0),
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Name = "Button_9",
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 1, 0),
                        BorderSizePixel = 0,
                        ZIndex = 50,
                        TextTransparency = 1,
                        TextSize = Library.UI.FontSize,
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Parent = ButtonMain
                    })
                    --
                    ButtonMain.BackgroundTransparency = 1
                    --
                    local ToggleButton = Library:Toggle({
                        Default = false,
                        Name = Index,
                        SectionName = "ImageDropdown",
                        Parent = ButtonMain,
                        Risky = false,
                        MainUI = Outline,
                        ZIndex = 50,
                        TabUI = SideBarMain,
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 15, 0.5, 0),
                        Hidden = false,
                        Callback = function(State)

                        end,
                    })
                    --
                    local IconButton = Library:CreateObject("ImageLabel", {
                        BorderColor3 = Color3.fromRGB(0, 0, 0),
                        Name = "Icon",
                        Size = UDim2.new(0, 35, 1, 0),
                        AnchorPoint = Vector2.new(1, 0.5),
                        Image = Value.Icon,
                        BackgroundTransparency = 1,
                        Position = UDim2.new(1, -10, 0.5, 0),
                        ZIndex = 50,
                        BorderSizePixel = 0,
                        ImageColor3 = Color3.fromRGB(124, 124, 124),
                        Parent = ButtonMain
                    })
                    --
                    do -- Functions
                        function DropdownOption:Activate()
                            if not DropdownOption.Active then
                                if ImageDropdown.CurrentItem ~= nil then
                                    ImageDropdown.CurrentItem:Deactivate()
                                end
                                --
                                DropdownOption.Active = true
                                ImageDropdown.CurrentItem = DropdownOption
                                --
                                IconButton.ImageColor3 = Color3.fromRGB(210, 210, 210)
                                Icon.Image = Value.Icon
                                ActualToggleButton:SetName(Index)
                            end
                        end
                        --
                        function DropdownOption:Deactivate()
                            if DropdownOption.Active then
                                DropdownOption.Active = false
                                DropdownOption.Hovering = false
                                ImageDropdown.CurrentItem = nil
                                --
                                ButtonMain.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                                IconButton.ImageColor3 = Color3.fromRGB(124, 124, 124)
                            end
                        end
                        --
                        function DropdownOption:SetValue(Value)
                            ToggleButton:Set(Value)
                            DropdownOption.CurrentValue = Value
                        end
                        --
                        function DropdownOption:Get()
                            return {Name = DropdownOption.Name, Value = DropdownOption.CurrentValue}
                        end
                    end
                    --
                    do -- Connections
                        Library:Connection(ButtonMain.MouseEnter, function()
                            ButtonMain.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
                            IconButton.ImageColor3 = Color3.fromRGB(210, 210, 210)
                        end)
                        --
                        Library:Connection(ButtonMain.MouseLeave, function()
                            ButtonMain.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
                            --
                            if DropdownOption.Active then return end
                            --
                            IconButton.ImageColor3 = Color3.fromRGB(124, 124, 124)
                        end)
                        --
                        Library:Connection(Button_925.MouseButton1Click, function()
                            DropdownOption:Activate()
                            ActualToggleButton:Set(DropdownOption.CurrentValue)
                        end)
                    end
                    --
                    if Options.Default == Index then
                        DropdownOption:Activate()
                    end
                    --
                    Library:Fade(false, Library:GetObjectsTable(DropdownMainOutline, true), DropdownMainOutline, 0.1)
                end
                --
                do -- Functions
                    function ImageDropdown:Toggle(Fast)
                        local Fast = Fast or false
                        local OldValues = Library.Objects[DropdownMainOutline]
                        --
                        if ImageDropdown.Open then
                            if Fast then
                                Library:Fade(false, Library:GetObjectsTable(DropdownMainOutline, true), DropdownMainOutline, 0)
                                DropdownMainOutline.Size = UDim2.new(0, DropdownImageOutline.AbsoluteSize.X, 0, 0)
                                Library.Objects[DropdownMainOutline] = {DropdownMainOutline, OldValues[2], true}
                            else
                                Library:Fade(false, Library:GetObjectsTable(DropdownMainOutline, true), DropdownMainOutline, 0.1)
                                Library:TweenObject(DropdownMainOutline, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = UDim2.new(0, DropdownImageOutline.AbsoluteSize.X, 0, 0)}, function()
                                    Library.Objects[DropdownMainOutline] = {DropdownMainOutline, OldValues[2], true}
                                end)
                            end
                        else
                            Library.Objects[DropdownMainOutline] = {DropdownMainOutline, OldValues[2], false}
                            --
                            if Fast then
                                Library:Fade(true, Library:GetObjectsTable(DropdownMainOutline, true), DropdownMainOutline, 0)
                                DropdownMainOutline.Size = UDim2.new(0, DropdownImageOutline.AbsoluteSize.X, 0, (ImageDropdown.ContentLength * 30) + 2)
                            else
                                Library:Fade(true, Library:GetObjectsTable(DropdownMainOutline, true), DropdownMainOutline, 0.1)
                                Library:TweenObject(DropdownMainOutline, TweenInfo.new(Library.UI.TweenSpeed, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {Size = UDim2.new(0, DropdownImageOutline.AbsoluteSize.X, 0, (ImageDropdown.ContentLength * 30) + 2)})
                            end	
                        end
                        --
                        ImageDropdown.Open = not ImageDropdown.Open
                    end
                    --
                    function ImageDropdown:Update()
                        DropdownMainOutline.Size = UDim2.new(0, DropdownImageOutline.AbsoluteSize.X, 0, DropdownMainOutline.AbsoluteSize.Y)
                        DropdownMainOutline.Position = UDim2.new(0, DropdownImageOutline.AbsolutePosition.X, 0, ((DropdownImageOutline.AbsolutePosition.Y + DropdownImageOutline.AbsoluteSize.Y) + GuiService:GetGuiInset().Y + 2))
                    end
                end
                --
                do -- Dropdown Connections
                    ImageDropdown:Update()
                    --
                    Library:Connection(DropdownImageOutline:GetPropertyChangedSignal("AbsolutePosition"), ImageDropdown.Update)
                    Library:Connection(DropdownImageOutline:GetPropertyChangedSignal("AbsoluteSize"), ImageDropdown.Update)
                    --
                    local StartingY = DropdownImageOutline.AbsolutePosition.Y
                    local MainUIStartingY = Outline.AbsolutePosition.Y
                    --
                    Library:Connection(DropdownImageOutline:GetPropertyChangedSignal("AbsolutePosition"), function()
                        if not ImageDropdown.Open then return end
                        --
                        local CurrentY = DropdownImageOutline.AbsolutePosition.Y
                        local MainUICurrentY = Outline.AbsolutePosition.Y
                        --
                        if MainUICurrentY ~= MainUIStartingY then
                            MainUIStartingY = MainUICurrentY
                            StartingY = CurrentY
                            --
                            return
                        end
                        --
                        if Library.UI.Resizing then
                            return
                        end
                        --
                        if CurrentY ~= StartingY then
                            ImageDropdown:Toggle(true)
                        end
                        --
                        StartingY = CurrentY
                    end)
                end
                --
                do -- Connections
                    Library:Connection(Button_92.MouseButton1Click, function()
                        ImageDropdown:Toggle()
                    end)
                end
            end
            --
            function Sections:Dropdown(Options)
                Options = Library:Validate({
                    Default = "None",
                    Name = "Preview Dropdown",
                    Content = {},
                    Hiding = false,
                    Risky = false,
                    Flag = Library.NewFlag(),
                    Callback = function() end
                }, Options or {})
                --
                local Dropdown = Library:Dropdown({
                    Default = Options.Default,
                    Name = Options.Name,
                    Content = Options.Content,
                    MainUI = Outline,
                    TabUI = SideBarMain,
                    Hiding = Options.Hiding,
                    Risky = Options.Risky,
                    Flag = Options.Flag,
                    Callback = Options.Callback,
                    Parent = self.Elements.ContentHolder
                })
                --
                return Dropdown
            end
            --
            function Sections:MultiBox(Options)
                Options = Library:Validate({
                    Default = {},
                    Name = "Preview MultiBox",
                    Content = {},
                    Hiding = false,
                    Risky = false,
                    Flag = Library.NewFlag(),
                    Callback = function() end
                }, Options or {})
                --
                local Dropdown = Library:MultiBox({
                    Default = Options.Default,
                    Dynamic = Options.Dynamic,
                    Name = Options.Name,
                    Content = Options.Content,
                    MainUI = Outline,
                    TabUI = SideBarMain,
                    Hiding = Options.Hiding,
                    Risky = Options.Risky,
                    Flag = Options.Flag,
                    Callback = Options.Callback,
                    Parent = self.Elements.ContentHolder
                })
                --
                return Dropdown
            end
            --
            function Sections:Toggle(Options)
                Options = Library:Validate({
                    Default = false,
                    Name = "Preview Toggle",
                    Risky = false,
                    Hidden = false,
                    Flag = Library:NewFlag(),
                    Callback = function() end
                }, Options or {})
                --
                local Toggle = Library:Toggle({
                    Default = Options.Default,
                    Name = Options.Name,
                    SectionName = self.Elements.Name,
                    Parent = self.Elements.ContentHolder,
                    Risky = Options.Risky,
                    MainUI = Outline,
                    TabUI = SideBarMain,
                    Hidden = Options.Hidden,
                    Flag = Options.Flag,
                    Callback = Options.Callback
                })
                --
                return Toggle
            end
            --
            function Sections:Slider(Options)
                Options = Library:Validate({
                    Name = "Preview Slider",
                    Min = 0,
                    Max = 100,
                    Default = 1,
                    Decimal = 1,
                    Ending = "",
                    Hidden = false,
                    UseIcons = true,
                    Disable = {},
                    Risky = false,
                    OverrideLimit = false, -- new parameter to allow values beyond max
                    Flag = Library.NewFlag(),
                    Callback = function() end
                }, Options or {})
                --
                local Slider = Library:Slider({
                    Name = Options.Name,
                    Min = Options.Min,
                    Max = Options.Max,
                    Default = Options.Default,
                    Decimal = Options.Decimal,
                    Ending = Options.Ending,
                    Hidden = Options.Hidden,
                    Parent = self.Elements.ContentHolder,
                    Risky = Options.Risky,
                    Disable = Options.Disable,
                    OverrideLimit = Options.OverrideLimit, -- pass the parameter
                    Flag = Options.Flag,
                    UseIcons = Options.UseIcons,
                    Callback = Options.Callback
                })
                --
                return Slider
            end
            --
            function Sections:Label(Options)
                Options = Library:Validate({
                    Message = "Preview Label",
                    Risky = false,
                    Side = "Left",
                    Hidden = false,
                }, Options or {})
                --
                local Label = Library:Label({
                    Message = Options.Message,
                    Side = Options.Side,
                    Risky = Options.Risky,
                    MainUI = Outline,
                    Hidden = Options.Hidden,
                    TabUI = SideBarMain,
                    SectionName = self.Elements.Name,
                    Callback = Options.Callback,
                    Parent = self.Elements.ContentHolder
                })
                --
                return Label
            end
            --
            function Sections:TextBox(Options)
                Options = Library:Validate({
                    Default = "",
                    Name = "Preview TextBox",
                    Placeholder = "",
                    Max = 32,
                    NumbersOnly = false,
                    ClearOnFocus = false,
                    CheckIfPressedEnter = false,
                    Risky = false,
                    Hidden = false,
                    Flag = Library.NewFlag(),
                    Callback = function() end
                }, Options or {})
                --
                local TextBox = Library:TextBox({
                    Default = Options.Default,
                    Name = Options.Name,
                    Labelled = true, Placeholder = Options.Placeholder, Size = UDim2.new(1, 0, 0, 37),
                    Max = Options.Max,
                    NumbersOnly = Options.NumbersOnly,
                    ClearOnFocus = Options.ClearOnFocus,
                    CheckIfPressedEnter = Options.CheckIfPressedEnter,
                    Risky = Options.Risky,
                    Hidden = Options.Hidden,
                    Parent = self.Elements.ContentHolder,
                    Flag = Options.Flag,
                    Callback = Options.Callback
                })
                --
                return TextBox
            end
            --
            function Sections:List(Options)
                Options = Library:Validate({
                    Size = 100,
                    Hidden = false,
                    Flag = Library.NewFlag(),
                    Callback = function() end
                }, Options or {})
                --
                local TextBox = Library:List({
                    Size = Options.Size,
                    Hidden = Options.Hidden,
                    Parent = self.Elements.ContentHolder,
                    Flag = Options.Flag,
                    Callback = Options.Callback
                })
                --
                return TextBox
            end
            --
            function Sections:Button(Options)
                Options = Library:Validate({
                    Name = "Preview Button",
                    Confirmation = false,
                    Risky = false,
                    Hidden = false,
                    Callback = function() end
                }, Options or {})
                --
                local Button = Library:Button({
                    Name = Options.Name,
                    Confirmation = Options.Confirmation,
                    Risky = Options.Risky,
                    Hidden = Options.Hidden,
                    Parent = self.Elements.ContentHolder,
                    Callback = Options.Callback
                })
                --
                return Button
            end
            --
            return Tab
        end
        --
        function Library:CreateWatermark()
            local frame = Library:CreateObject("Frame", {
                Name = "Watermark", Position = UDim2.new(1, -250, 0, 8),
                Size = UDim2.fromOffset(240, 24), BorderSizePixel = 1,
                BorderColor3 = Color3.fromRGB(5, 5, 5), BackgroundColor3 = Color3.fromRGB(18, 18, 18),
                Active = true, ZIndex = 10000, Parent = Library.UI.ScreenGUI,
            }, true)
            local inline = Library:CreateObject("Frame", {
                Size = UDim2.new(1, -2, 1, -2), Position = UDim2.fromOffset(1, 1),
                BorderSizePixel = 1, BorderColor3 = Color3.fromRGB(55, 55, 55),
                BackgroundColor3 = Color3.fromRGB(28, 28, 28), ZIndex = 10001, Parent = frame,
            }, true)
            local accent = Library:CreateObject("Frame", {
                Size = UDim2.new(1, -4, 0, 2), Position = UDim2.fromOffset(2, 2),
                BorderSizePixel = 0, BackgroundColor3 = Library.Theme.Default.Accent,
                ZIndex = 10002, Parent = inline,
            }, true)
            Library:AddTheme(accent, {BackgroundColor3 = "Accent"})
            local watermarkLogo = Library:CreateObject("ImageLabel", {
                Name = "WatermarkLogo", Image = "rbxassetid://125798259157903", BackgroundTransparency = 1,
                Size = UDim2.fromOffset(17, 17), Position = UDim2.fromOffset(5, 4), ZIndex = 10003, Parent = inline,
            }, true)
            Library:BindImage(watermarkLogo, "rbxassetid://125798259157903")
            local brand = Library:CreateObject("TextLabel", {
                Name = "WatermarkBrand", Position = UDim2.fromOffset(25, 3), Size = UDim2.fromOffset(90, 18),
                BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Color3.fromRGB(236, 224, 249), Font = Enum.Font.GothamBlack,
                TextSize = 13, Text = "Overtonight", TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 10003, Parent = inline,
            }, true)
            Library:CreateObject("UIGradient", {Color = ColorSequence.new(Color3.fromRGB(255, 235, 255), Color3.fromRGB(176, 70, 230)), Rotation = 90, Parent = brand}, true)
            local text = Library:CreateObject("TextLabel", {
                Name = "WatermarkFields", Size = UDim2.new(1, -34, 1, -4), Position = UDim2.fromOffset(25, 3),
                BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Color3.fromRGB(220, 220, 220), FontFace = Library.UI.NewFont,
                TextSize = 13, Text = "", RichText = false, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 10002, Parent = inline,
            }, true)
            local dragging, start, initial, moved = false, nil, nil, false
            Library:Connection(frame.InputBegan, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    dragging, start, initial = true, input.Position, frame.AbsolutePosition
                end
            end, "watermark drag start")
            Library:Connection(UserInputService.InputChanged, function(input)
                if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                    local delta = input.Position - start
                    frame.Position = UDim2.fromOffset(initial.X + delta.X, initial.Y + delta.Y)
                    moved = true
                end
            end, "watermark drag")
            Library:Connection(UserInputService.InputEnded, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
            end, "watermark drag end")
            function Library:ToggleWatermark(enabled) frame.Visible = enabled end
            function Library:UpdateWatermark(value, name)
                value = tostring(value or "")
                name = name ~= nil and tostring(name) or ""
                brand.Text = name
                local suffix = value
                if name ~= "" and value:sub(1, #name) == name then suffix = value:sub(#name + 1) end
                text.Text = suffix
                local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize
                local maxWidth = math.max(80, viewport and viewport.X - 16 or 1000)
                local brandWidth = math.min(brand.TextBounds.X, math.max(0, maxWidth - 38))
                brand.Size = UDim2.fromOffset(brandWidth, 18)
                text.Position, text.Size = UDim2.fromOffset(25 + brandWidth, 3), UDim2.new(1, -(34 + brandWidth), 1, -4)
                local width = math.min(brandWidth + text.TextBounds.X + 38, maxWidth)
                frame.Size = UDim2.fromOffset(math.max(80, width), 24)
                if not moved then frame.Position = UDim2.new(1, -frame.Size.X.Offset - 8, 0, 8) end
            end
        end
        --
        function Library:Notify(Options)
            Options = Library:Validate({
                Message = "Notification",
                Delay = 3,
                Position = "Bottom Center",
            }, Options or {})
            --
            local Notification = {}
            local Path = Options.Position == "Top Left" and Library.UI.Notifications.TopLeft or Library.UI.Notifications.Middle
            --
            local NotificationFrameObject = Library:CreateObject("Frame", {
                Name = "OVXNotification",
                Position = UDim2.new(0, 0, 0, 0),
                AnchorPoint = Options.Position == "Top Left" and Vector2.new(0, 0) or Vector2.new(0.5, 1),
                BorderColor3 = Color3.fromRGB(112, 63, 153),
                Size = UDim2.new(0, 400, 0, 20),
                BorderSizePixel = 0,
                ZIndex = 10000,
                BackgroundColor3 = Color3.fromRGB(27, 19, 38),
                Parent = Library.UI.ScreenGUI
            }, true)
            local notificationAccent = Library:CreateObject("Frame", {
                Name = "NotificationAccent", Size = UDim2.new(1, 0, 0, 2), BorderSizePixel = 0,
                BackgroundColor3 = Library.Theme.Default.Accent, ZIndex = 10001, Parent = NotificationFrameObject,
            }, true)
            Library:AddTheme(notificationAccent, {BackgroundColor3 = "Accent"})
            --
            NotificationFrameObject.BackgroundTransparency = 1
            --
            local UIGradient = Library:CreateObject("UIGradient", {
                Transparency = NumberSequence.new{
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.25, 0.6119999885559082),
                    NumberSequenceKeypoint.new(0.5, 0.625),
                    NumberSequenceKeypoint.new(0.75, 0.625),
                    NumberSequenceKeypoint.new(1, 1)
                },
                Parent = NotificationFrameObject
            }, true)
            --
            local UIStroke = Library:CreateObject("UIStroke", {
                Color = Color3.fromRGB(132, 76, 176), Parent = NotificationFrameObject
            }, true)
            --
            UIStroke.Transparency = 1
            --
            local UIGradient_1 = Library:CreateObject("UIGradient", {
                Transparency = NumberSequence.new{
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.232, 0.4000000059604645),
                    NumberSequenceKeypoint.new(0.5, 0.4000000059604645),
                    NumberSequenceKeypoint.new(0.75, 0.4000000059604645),
                    NumberSequenceKeypoint.new(1, 1)
                },
                Parent = UIStroke
            }, true)
            --
            local NotificationText = Library:CreateObject("TextLabel", {
                FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
                TextColor3 = Color3.fromRGB(235, 224, 245),
                BorderColor3 = Color3.fromRGB(0, 0, 0),
                Text = Options.Message,
                Name = "Text",
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 10000,
                BackgroundTransparency = 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                BorderSizePixel = 0,
                RichText = true,
                TextSize = 14,
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Parent = NotificationFrameObject
            }, true)
            --
            local Stroke = Library:CreateObject("UIStroke", {
                Parent = NotificationText,
                LineJoinMode = Enum.LineJoinMode.Miter,
                Color = Color3.fromRGB(50, 50, 50),
            }, true)
            --
            Stroke.Transparency = 1
            --
            NotificationText.TextTransparency = 1
            --
            local UIPadding = Library:CreateObject("UIPadding", {
                PaddingRight = UDim.new(0, 22),
                PaddingLeft = UDim.new(0, 22),
                Parent = NotificationText
            }, true)
            --
            local NotificationFrame = {
                Class = "Notification",
                Object = NotificationFrameObject,
                Text = NotificationText,
            }
            --
            NotificationFrameObject.Position = Options.Position == "Top Left" and UDim2.new(0, -70, 0, 80 + (#Path * 24)) or UDim2.new(0.5, 0, 1, -135)
            --
            do -- Functions
                function Notification:UpdatePositions()
                    local TotalHeight = Options.Position == "Top Left" and 80 or 135
                    local Padding = 6
                    --
                    for Index = #Path, 1, -1 do
                        local Value = Path[Index]
                        local NewPosition
                        --
                        if Options.Position == "Top Left" then
                            NewPosition = UDim2.new(0, 5, 0, TotalHeight)
                            TotalHeight = TotalHeight + Value.Object.AbsoluteSize.Y + Padding
                        else
                            NewPosition = UDim2.new(0.5, 0, 1, -TotalHeight)
                            TotalHeight = TotalHeight + math.max(Value.Object.AbsoluteSize.Y, 20) + Padding
                        end
                        --
                        Library:TweenObject(Value.Object, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Position = NewPosition})
                    end
                end
                --
                function Notification:RemoveFrame()
                    if not NotificationFrameObject.Parent then return end
                    Library:TweenObject(NotificationFrameObject, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
                    Library:TweenObject(notificationAccent, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {BackgroundTransparency = 1})
					Library:TweenObject(NotificationText, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {TextTransparency = 1})
					Library:TweenObject(UIStroke, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Transparency = 1})
					Library:TweenObject(Stroke, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Transparency = 1})
                    --
                    task.delay(0.25, function()
                        for _, object in ipairs(NotificationFrameObject:GetDescendants()) do
                            Library.Objects[object], Library.Theme.Objects[object] = nil, nil
                        end
                        Library.Objects[NotificationFrameObject], Library.Theme.Objects[NotificationFrameObject] = nil, nil
                        NotificationFrameObject:Destroy()
                        local index = table.find(Path, NotificationFrame)
                        if index then table.remove(Path, index) end
                        if Library.UI.ScreenGUI and Library.UI.ScreenGUI.Parent then Notification:UpdatePositions() end
                    end)
                end
                --
                function Notification:UpdateText(Text)
                    NotificationText.Text = Text
                    NotificationFrameObject.Size = UDim2.new(NotificationFrameObject.Size.X.Scale, NotificationText.TextBounds.X + 44, 0, NotificationText.TextBounds.Y + 4)
                end
                --
                function Notification:Update()
                    local TotalHeight = 50
                    local Padding = 6
                    --
					Library:TweenObject(NotificationFrameObject, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {BackgroundTransparency = 0})
					Library:TweenObject(NotificationText, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {TextTransparency = 0})
					Library:TweenObject(UIStroke, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Transparency = 0})
					Library:TweenObject(Stroke, TweenInfo.new(0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Transparency = 0})
                    NotificationFrameObject.Size = UDim2.new(NotificationFrameObject.Size.X.Scale, NotificationText.TextBounds.X + 44, 0, NotificationText.TextBounds.Y + 4)
                    --
                    for _, Value in Path do
                        TotalHeight = TotalHeight + Value.Object.AbsoluteSize.Y + Padding
                    end
                    --
                    local NewPosition = Options.Position == "Top Left" and UDim2.new(0, 5, 0, TotalHeight) or UDim2.new(0.5, 0, 1, -135)
                    --
                    Library:TweenObject(NotificationFrameObject, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {Position = NewPosition}, function()
                        if Options.Delay ~= math.huge then
                            task.delay(Options.Delay, Notification.RemoveFrame)
                        end
                    end)
                end
            end
            --
            Notification:Update()
            if Options.Flashing then
                task.spawn(function()
                    local endTime = os.clock() + math.max(0, tonumber(Options.Delay) or 3)
                    local lit = false
                    while NotificationFrameObject.Parent and os.clock() < endTime do
                        lit = not lit
                        pcall(function() TweenService:Create(NotificationFrameObject, TweenInfo.new(0.35), {BackgroundColor3 = lit and Library.Theme.Default.SecondAccent or Color3.new(0, 0, 0)}):Play() end)
                        task.wait(0.4)
                    end
                end)
            end
            --
            table.insert(Path, 1, NotificationFrame)
            --
            Notification:UpdatePositions()
            --
            return Notification
        end
        --
        function Library:Init()
            Library.UI.Initialized = true
            if Library.OVXInstallSearch then
                local ok, err = pcall(Library.OVXInstallSearch)
                if not ok then warn("[OV-X] Search setup: " .. tostring(err)) end
            end
            --
            local ok, err = pcall(function() Library:CreateWatermark() end)
            if not ok then warn("[OV-X] Watermark setup: " .. tostring(err)) end
            --
            local viewportConnection
            local function watchCamera()
                Camera = Workspace.CurrentCamera or Camera
                if not Camera then return end
                if viewportConnection then viewportConnection:Disconnect() end
                local function updateViewport()
                    Viewport = Camera.ViewportSize
                    Outline.Position = UDim2.fromOffset((Viewport.X / 2) - (Outline.Size.X.Offset / 2), (Viewport.Y / 2) - (Outline.Size.Y.Offset / 2))
                end
                viewportConnection = Library:Connection(Camera:GetPropertyChangedSignal("ViewportSize"), updateViewport, "viewport size")
                updateViewport()
            end
            Library:Connection(Workspace:GetPropertyChangedSignal("CurrentCamera"), watchCamera, "camera change")
            watchCamera()
        end
        --
        function Library:Unload()
            if self.OVXRestoreCursor then self.OVXRestoreCursor(); self.OVXRestoreCursor = nil end
            if Client.Character and Client.Character:FindFirstChildOfClass("Humanoid") and Workspace.CurrentCamera then
                Workspace.CurrentCamera.CameraSubject = Client.Character:FindFirstChildOfClass("Humanoid")
            end
            --
            for Index, Value in Library.Connections do
                Value:Disconnect()
            end
            --
            for _, Objects in Library.Objects do
                Objects[1]:Destroy()
            end
            --
            MainUI:Destroy()
        end
        --
        function Library:Disable()
            for Index, Value in Library.Flags do
                if Value.Set then
                    Value:Set(false)
                end
            end
        end
        --
        return setmetatable(Window, Library)
    end
end
--
-- Standalone integration: this file does not load either supplied script remotely.
do local intro = getgenv().__OvertonightIntro; if intro then intro.stage("Building OV-X interface...", 0.35) end end
local Window = Library:Window({Name = "OV-X", CloseBind = Enum.KeyCode.Insert})
Library:Connection(UserInputService.InputBegan, function(input)
    if input.KeyCode == Enum.KeyCode.Escape then
        for _, popup in ipairs(Library.Popups) do if popup.Open then popup:Toggle(true) end end
    elseif input.UserInputType == Enum.UserInputType.MouseButton1 and Library.OVXDismissPopupsAt then
        Library:OVXDismissPopupsAt(UserInputService:GetMouseLocation())
    end
end, "dismiss dropdowns on outside click")
do local intro = getgenv().__OvertonightIntro; if intro and intro.bindLogo then pcall(intro.bindLogo, Library) end end
-- Keep the cursor above the menu in its own ScreenGui, as in the supplied UI.
-- If Roblox cannot load the asset, retain the system pointer instead of hiding it.
;(function()
    if Library.NewUI then return end
    local cursorGui = Instance.new("ScreenGui")
    cursorGui.Name, cursorGui.ResetOnSpawn, cursorGui.IgnoreGuiInset = "OVXCursor", false, true
    cursorGui.DisplayOrder, cursorGui.ZIndexBehavior = 11000, Enum.ZIndexBehavior.Sibling
    cursorGui.Parent = gethui()
    local cursor = Instance.new("ImageLabel")
    cursor.Name, cursor.Size = "OVXCursorImage", UDim2.fromOffset(32, 32)
    cursor.AnchorPoint, cursor.BackgroundTransparency = Vector2.new(0.5, 0.5), 1
    cursor.ZIndex, cursor.Visible, cursor.Parent = 100, true, cursorGui
    Library:BindImage(cursor, "rbxassetid://131488895603017")
    local previous, active = nil, false
    Library.OVXCustomCursor = true
    cursorGui.Enabled = false
    Library:Connection(RunService.RenderStepped, function(dt)
        local intro = getgenv().__OvertonightIntro
        if intro and intro.refreshLogo then intro.refreshLogo() end
        local choosing = intro and intro.alive and intro.choosing
        local shown = choosing or (not Library.UI.Faded and Library.UI.MainUI and Library.UI.MainUI.Visible)
        if shown then
            if not active then previous, active = UserInputService.MouseIconEnabled, true end
            cursorGui.Enabled = Library.OVXCustomCursor ~= false
            if cursorGui.Enabled and cursor.IsLoaded then UserInputService.MouseIconEnabled = false else UserInputService.MouseIconEnabled = true end
            local position = UserInputService:GetMouseLocation()
            cursor.Position = UDim2.fromOffset(position.X, position.Y)
            cursor.Rotation = (cursor.Rotation + math.min(dt, 0.1) * 90) % 360
        elseif active then
            active, cursorGui.Enabled = false, false
            UserInputService.MouseIconEnabled = previous
        end
    end, "OV-X cursor")
    Library.OVXRestoreCursor = function()
        if active then UserInputService.MouseIconEnabled = previous; active = false end
        cursorGui:Destroy()
    end
end)()
local Combat = Window:CreateTab({Name = "Combat", Icon = "rbxassetid://98048636112372"})
local PlayerTab = Window:CreateTab({Name = "Player Exploits", Icon = "rbxassetid://107700628806994"})
local Visuals = Window:CreateTab({Name = "ESP", Icon = "rbxassetid://110282446055291"})
local Misc = Window:CreateTab({Name = "Misc", Icon = "rbxassetid://138293215990537"})
local Settings = Window:CreateTab({Name = "Settings", Icon = "rbxassetid://77904687373861"})
local Configs = Window:CreateTab({Name = "Configs", Icon = "rbxassetid://113550523940690"})
Window:SetTab(3)
-- Schedule the welcome as soon as the window exists, not after every feature.
-- If later setup stalls or fails, the intro still clears and the message appears.
task.spawn(function()
    local intro, activeLibrary = getgenv().__OvertonightIntro, Library
    local sent = false
    local function ready()
        if sent or activeLibrary.OVXStartupError then return end
        sent = true
        local function selected(version)
            if getgenv().Library ~= activeLibrary then return end
            if activeLibrary.OVXSelectVersion then activeLibrary:OVXSelectVersion(version) end
            if activeLibrary.UI.ScreenGUI and activeLibrary.UI.ScreenGUI.Parent then
                pcall(function() activeLibrary:Notify({Message = "WELCOME TO OVERTONIGHT  |  " .. version, Delay = 8}) end)
            end
        end
        if intro and intro.alive then intro.finish(selected) else selected("V3") end
    end
    activeLibrary.OVXReady = ready
    if intro then intro.ready = ready end
end)

if Library then Library.OVXStage = "initializing settings" end
task.delay(8, function()
    if getgenv().Library ~= Library or Library.OVXBuildFinished or not Library.UI.MainUI or not Library.UI.MainUI.Parent then return end
    local stage = tostring(Library.OVXStage or "unknown")
    warn("[OV-X] Initialization is still running at " .. stage)
    pcall(function()
        local status = Instance.new("TextLabel")
        status.Name = "OVXLoadingStatus"
        status.Size, status.Position = UDim2.new(1, -110, 0, 46), UDim2.fromOffset(90, 55)
        status.BackgroundColor3, status.BorderColor3 = Color3.fromRGB(36, 26, 46), Color3.fromRGB(145, 90, 185)
        status.TextColor3, status.TextSize, status.Font = Color3.fromRGB(230, 220, 240), 13, Enum.Font.Code
        status.TextWrapped, status.Text = true, "OV-X features are still loading: " .. stage .. ". Check the console if this remains."
        status.ZIndex, status.Parent = 10000, Library.UI.MainUI
        Library.OVXLoadingStatus = status
    end)
end)
local startupOk, startupError = xpcall(function()
local state = {
    esp = false, names = true, distance = true, health = true, weapon = true,
    color = Color3.fromRGB(255,255,255), outline = true, fontSize = 14, maxDistance = 1000,
    fov = 70, zoom = false, zoomSize = 30,
    crosshair = false, crosshairColor = Color3.fromRGB(255,255,255), gap = 5,
    radius = 10, thickness = 1, crosshairOutline = true, dot = false,
    watermark = true, watermarkText = "Overtonight", refresh = 0.05,
    watermarkFields = {"FPS", "Ping", "UID", "Game", "Date", "Time", "Version"},
    crosshairSpeed = 0, espFont = 0, zoomKey = Enum.KeyCode.Z,
    crosshairRainbow = false, crosshairPulse = false, crosshairText = false, crosshairTextValue = "gamesense", crosshairTextOffset = 20,
    npcs = false, corpses = false, infiniteRange = false, inventory = false,
    espBox = false, espSkeleton = false, espChams = false,
    espBoxFill = false, espBoxOutline = false, espBoxAlpha = 1, espFillAlpha = 0.5,
    espHealthBar = false, espHealthThickness = 2, espChamsVisible = false, espChamsAlpha = 0.6, espRealName = false,
    inventoryX = 200, inventoryY = 200, inventoryDelay = 0.5, inventoryScale = 1, inventorySpacing = 1,
    speedEnabled = false, walkSpeed = 18.2, bunnyhop = false, fovEnabled = false,
    fly = false, flySpeed = 10, flyVerticalSpeed = 10, noFall = false, walkWater = false,
    inventoryFull = false, inventoryValue = false, inventoryTarget = "Auto target", screenEffects = false,
    viewmodelEnabled = false, viewmodelX = 0, viewmodelY = 0, viewmodelZ = 0,
    customHitsound = false, hitsoundName = "never lose", hitsoundVolume = 1,
    aaEnabled = false, aaMode = "Reverse", aaYaw = 0, aaPitch = 0, aaOffset = false, aaOffsetRadius = 5,
    ghostEnabled = false, ghostColor = Color3.fromRGB(153, 196, 39), ghostTransparency = 0.4,
    bunnyPower = 22, fakeLag = false, fakeLagInterval = 0.4, floorClip = false, floorDepth = 3,
}
-- Organize controls without changing their flags, callbacks or saved configs.
-- Label controls are routed by their visible name; other controls use flags.
function state.organizeSection(tab, defaultSection, routes)
    local sections = {}
    local proxy = {}
    function proxy.resolve(options)
        local keys = {tostring(options.Flag or ""):lower(), tostring(options.Message or ""):lower(), tostring(options.Name or ""):lower()}
        for _, route in ipairs(routes) do
            for _, pattern in ipairs(route.patterns) do
                if keys[1]:find(pattern, 1, true) or keys[2]:find(pattern, 1, true) or keys[3]:find(pattern, 1, true) then
                    if not sections[route.name] then sections[route.name] = (route.tab or tab):Section({Name = route.name, Side = route.side or "Right", Fill = true}) end
                    return sections[route.name]
                end
            end
        end
        return defaultSection
    end
    for _, method in ipairs({"Toggle", "Slider", "Dropdown", "MultiBox", "TextBox", "Label", "Button", "List"}) do
        local methodName = method
        proxy[methodName] = function(_, options)
            local section = proxy.resolve(options or {})
            return section[methodName](section, options)
        end
    end
    return proxy
end
-- Adaptive background refresh only: never throttle camera, input, hooks or movement.
;(function()
    local performance = {enabled = false, frameTime = nil, elapsed = 0, level = 0}
    state.performance = performance
    function performance.sample(dt)
        if not performance.enabled then performance.frameTime, performance.elapsed, performance.level = nil, 0, 0; return end
        if type(dt) ~= "number" or dt <= 0 then return end
        dt = math.min(dt, 0.5)
        local alpha = 1 - math.exp(-dt / 2)
        performance.frameTime = performance.frameTime and (performance.frameTime + (dt - performance.frameTime) * alpha) or dt
        performance.elapsed += dt
        if performance.elapsed < 2 then return end
        performance.elapsed = 0
        local fps = 1 / math.max(performance.frameTime, 0.001)
        -- Different entry/exit thresholds avoid oscillating around a boundary.
        if performance.level == 0 then
            if fps < 45 then performance.level = 1 end
        elseif performance.level == 1 then
            if fps < 25 then performance.level = 2 elseif fps > 55 then performance.level = 0 end
        elseif fps > 32 then performance.level = 1 end
    end
    function performance.interval(kind, configured)
        if not performance.enabled or performance.level == 0 then return configured end
        local minimums = kind == "esp" and {0.10, 0.20} or kind == "world" and {0.30, 0.50} or kind == "inventory" and {0.75, 1.25} or kind == "finder" and {1.5, 3} or {0, 0}
        return math.max(configured, minimums[performance.level])
    end
    local section = Settings:Section({Name = "Performance", Side = "Left", Fill = false})
    section:Toggle({Name = "Adaptive background refresh", Flag = "performance_adaptive", Callback = function(v) performance.enabled = v; if not v then performance.sample(0) end end})
    section:Label({Message = "Reduces ESP, world and inventory refresh at low FPS; combat and movement remain unchanged."})
    -- A cap can reduce load, but never increases the actual frame rate.
    performance.capValue = 60
    function performance.report(message)
        pcall(function() Library:Notify({Message = message, Delay = 5}) end)
    end
    function performance.readCap()
        if type(getfpscap) ~= "function" then return nil end
        local ok, value = pcall(getfpscap)
        return ok and type(value) == "number" and value or nil
    end
    function performance.applyCap()
        if type(setfpscap) ~= "function" then performance.report("FPS cap is not supported by this executor"); return end
        local current = performance.readCap()
        if not performance.capOwned then performance.originalCap = current end
        local ok, err = pcall(setfpscap, performance.capValue)
        if not ok then performance.report("FPS cap failed: " .. tostring(err)); return end
        performance.capOwned, performance.appliedCap = true, performance.capValue
        performance.report(current == nil and "FPS cap applied; original cap unavailable, restore it manually" or "FPS cap applied")
    end
    function performance.restoreCap(quiet)
        if not performance.capOwned then if not quiet then performance.report("No FPS cap to restore") end; return end
        local current = performance.readCap()
        if performance.originalCap ~= nil and current == performance.appliedCap and type(setfpscap) == "function" then
            local ok = pcall(setfpscap, performance.originalCap)
            if not ok then if not quiet then performance.report("Failed to restore FPS cap") end; return end
            if not quiet then performance.report("Original FPS cap restored") end
        elseif not quiet then
            performance.report(current == nil and "Cannot verify or restore original FPS cap" or "FPS cap changed externally; not restoring")
        end
        performance.capOwned, performance.originalCap, performance.appliedCap = false, nil, nil
    end
    section:Slider({Name = "FPS cap value", Flag = "performance_fps_cap_value", Min = 10, Max = 240, Default = 60, Ending = " FPS", Callback = function(v) performance.capValue = math.floor(v) end})
    section:Button({Name = "Apply FPS cap", Callback = performance.applyCap})
    section:Button({Name = "Restore previous FPS cap", Callback = function() performance.restoreCap(false) end})
    section:Label({Message = "Cap limits maximum FPS; it cannot create extra frames."})
    Library:Connection(RunService.RenderStepped, performance.sample, "adaptive performance")
end)()
-- Backtrack's experimental camera aspect matrix, with ownership-aware restore.
function state.createAspect(section)
    local aspect = {enabled = false, horizontal = 100, vertical = 100}
    state.aspectRatio = aspect
    function aspect.restore()
        local camera = aspect.camera
        if camera and aspect.applied and camera.CFrame == aspect.applied then
            pcall(function() camera.CFrame = aspect.original end)
        end
        aspect.camera, aspect.original, aspect.applied = nil, nil, nil
    end
    function aspect.update(camera)
        if not aspect.enabled or not camera then aspect.restore(); return end
        if aspect.camera and aspect.camera ~= camera then aspect.restore() end
        if aspect.camera == camera and aspect.applied and camera.CFrame == aspect.applied then camera.CFrame = aspect.original end
        local original = camera.CFrame
        local x,y,z,r00,r01,r02,r10,r11,r12,r20,r21,r22 = original:GetComponents()
        local h, v = aspect.horizontal / 100, aspect.vertical / 100
        camera.CFrame = CFrame.new(x,y,z,r00*h,r01*v,r02,r10,r11*v,r12,r20*h,r21*v,r22)
        aspect.camera, aspect.original, aspect.applied = camera, original, camera.CFrame
    end
    section:Toggle({Name = "Aspect ratio", Flag = "camera_aspect", Callback = function(v) aspect.enabled = v; if not v then aspect.restore() end end})
    section:Slider({Name = "Aspect horizontal", Flag = "camera_aspect_horizontal", Min = 1, Max = 100, Decimal = 0.1, Default = 100, Ending = "%", Callback = function(v) aspect.horizontal = v end})
    section:Slider({Name = "Aspect vertical", Flag = "camera_aspect_vertical", Min = 1, Max = 100, Decimal = 0.1, Default = 100, Ending = "%", Callback = function(v) aspect.vertical = v end})
    section:Label({Message = "Aspect scaling may conflict with camera aim or freecam."})
    Library:Connection(RunService.RenderStepped, function() aspect.update(Workspace.CurrentCamera) end, "camera aspect scaling")
end
-- Tomboy's "Instant Mosin (R7)" actually writes RecoilStrength on every
-- replicated AmmoTypes child. Keep the name descriptive and restore ownership.
function state.createAmmoRecoil(weaponMods)
    local ammo = {enabled = false, saved = setmetatable({}, {__mode = "k"}), lastScan = 0}
    state.ammoRecoil = ammo
    function ammo.restoreItem(item)
        local saved = ammo.saved[item]
        if not saved then return end
        pcall(function()
            if item.Parent and item:GetAttribute("RecoilStrength") == saved.applied then item:SetAttribute("RecoilStrength", saved.original) end
        end)
        ammo.saved[item] = nil
    end
    function ammo.clear()
        for item in pairs(ammo.saved) do ammo.restoreItem(item) end
    end
    function ammo.update()
        if not ammo.enabled then return end
        local seen, folder = {}, ReplicatedStorage:FindFirstChild("AmmoTypes")
        if folder then for _, item in ipairs(folder:GetChildren()) do
            seen[item] = true
            pcall(function()
                local current = item:GetAttribute("RecoilStrength")
                local saved = ammo.saved[item]
                if not saved then saved = {original = current}; ammo.saved[item] = saved
                elseif current ~= saved.applied then saved.original = current end
                if current ~= 1 then item:SetAttribute("RecoilStrength", 1) end
                saved.applied = 1
            end)
        end end
        for item in pairs(ammo.saved) do if not seen[item] then ammo.restoreItem(item) end end
    end
    weaponMods:Toggle({Name = "Ammo recoil strength override", Flag = "ammo_recoil_override", Callback = function(v)
        ammo.enabled = v
        if v then ammo.update() else ammo.clear() end
    end})
    weaponMods:Label({Message = "Tomboy R7 sets every AmmoTypes RecoilStrength to 1; server effect unknown."})
    Library:Connection(RunService.Heartbeat, function()
        if ammo.enabled and os.clock() - ammo.lastScan >= 1 then ammo.lastScan = os.clock(); ammo.update() end
    end, "ammo recoil override")
end
-- Tomboy force render: request streaming around missing nearby player characters.
-- Streaming is advisory and can affect client bandwidth/memory; it cannot be cancelled.
function state.createStreamRequests(section)
    local stream = {enabled = false, busy = false, nextAt = 0, cursor = 1, cooldown = {}, range = 12000}
    state.streamRequests = stream
    function stream.setEnabled(value)
        stream.enabled = not not value
        stream.nextAt, stream.cursor, stream.cooldown = 0, 1, {}
    end
    function stream.update(now)
        if not stream.enabled or stream.busy or now < stream.nextAt then return end
        stream.nextAt = now + 0.5
        local character = Client.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not root or not root:IsA("BasePart") then return end
        local replicated = ReplicatedStorage:FindFirstChild("Players")
        if not replicated then return end
        local players = Players:GetPlayers()
        local present = {}
        for _, player in ipairs(players) do present[player] = true end
        for player in pairs(stream.cooldown) do if not present[player] then stream.cooldown[player] = nil end end
        local count = #players
        for offset = 0, count - 1 do
            local index = ((stream.cursor + offset - 1) % count) + 1
            local player = players[index]
            local other = player.Character
            if player ~= Client and (not other or not other:FindFirstChild("HumanoidRootPart")) and now >= (stream.cooldown[player] or 0) then
                local data = replicated:FindFirstChild(player.Name)
                local status = data and data:FindFirstChild("Status")
                local uac = status and status:FindFirstChild("UAC")
                local position = uac and uac:GetAttribute("LastVerifiedPos")
                if typeof(position) == "Vector3" and position.X == position.X and position.Y == position.Y and position.Z == position.Z and (position - root.Position).Magnitude <= stream.range then
                    stream.cursor = index % count + 1
                    stream.cooldown[player] = now + 1.5
                    stream.busy = true
                    task.spawn(function()
                        local ok, err = pcall(function() Client:RequestStreamAroundAsync(position, 0.5) end)
                        stream.busy = false
                        if not ok then warn("[Overtonight] Streaming request failed: " .. tostring(err)) end
                    end)
                    return
                end
            end
        end
    end
    section:Toggle({Name = "Force render nearby players", Flag = "esp_force_stream", Callback = stream.setEnabled})
    section:Slider({Name = "Force render range", Flag = "esp_force_stream_range", Min = 100, Max = 12000, Default = 12000, Callback = function(v) stream.range = v end})
    section:Label({Message = "Requests streaming for missing characters; may increase bandwidth and memory."})
    Library:Connection(RunService.Heartbeat, function() stream.update(os.clock()) end, "player streaming requests")
end
-- Tomboy's CreateBullet autoshoot path uses the game's Bullet module and
-- replicated magazine rather than synthesizing input or sending packet RPCs.
function state.createModuleAuto(section, targeting, selectTarget, canSee)
    local auto = {enabled = false, generation = 0, busy = false, nextAt = 0, multiplier = 1, requireVisibility = true}
    state.moduleAuto = auto
    function auto.setEnabled(value)
        auto.enabled = not not value
        auto.generation += 1
        auto.nextAt = 0
    end
    function auto.update(now)
        if not auto.enabled or auto.busy or now < auto.nextAt then return end
        auto.nextAt = now + 0.15
        if not Library.UI.Faded or UserInputService:GetFocusedTextBox() then return end
        if targeting.trigger or (targeting.autoShoot and targeting.autoShoot.enabled) or (state.packetAuto and state.packetAuto.enabled) then return end
        local camera, character = Workspace.CurrentCamera, Client.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not camera or not humanoid or humanoid.Health <= 0 then return end
        local targetOk, part = pcall(selectTarget, camera)
        if not targetOk or not part or not part.Parent or not part:IsA("BasePart") then return end
        if auto.requireVisibility then
            local visibleOk, visible = pcall(canSee, camera, part.Parent, part)
            if not visibleOk or not visible then return end
        end
        local players = ReplicatedStorage:FindFirstChild("Players")
        local data = players and players:FindFirstChild(Client.Name)
        local status = data and data:FindFirstChild("Status")
        local vars = status and status:FindFirstChild("GameplayVariables")
        local equipped = vars and vars:FindFirstChild("EquippedTool")
        local item = equipped and equipped:IsA("ObjectValue") and equipped.Value
        local inventory = data and data:FindFirstChild("Inventory")
        local weapon = item and inventory and inventory:FindFirstChild(item.Name)
        local settings = weapon and weapon:FindFirstChild("SettingsModule")
        local attachments = weapon and weapon:FindFirstChild("Attachments")
        local magazineSlot = attachments and attachments:FindFirstChild("Magazine")
        local magazine = magazineSlot and magazineSlot:FindFirstChildOfClass("StringValue")
        local properties = magazine and magazine:FindFirstChild("ItemProperties")
        local loaded = properties and properties:FindFirstChild("LoadedAmmo")
        local ammo = loaded and loaded:FindFirstChildOfClass("Folder")
        local ammoType = ammo and ammo:GetAttribute("AmmoType")
        local viewmodel = camera:FindFirstChild("ViewModel")
        local aimPart = viewmodel and viewmodel:FindFirstChild("AimPart")
        local characterWeapon = item and character:FindFirstChild(item.Name)
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local fps = modules and modules:FindFirstChild("FPS")
        local bulletModule = fps and fps:FindFirstChild("Bullet")
        if not settings or not ammoType or not aimPart or not characterWeapon or not bulletModule then return end
        local generation, targetParent = auto.generation, part.Parent
        auto.busy = true
        task.spawn(function()
            local okSettings, values = pcall(require, settings)
            local okBullet, bullet = pcall(require, bulletModule)
            local rate = okSettings and type(values) == "table" and tonumber(rawget(values, "FireRate")) or nil
            if auto.enabled and auto.generation == generation and Library.UI.Faded and not UserInputService:GetFocusedTextBox()
                and not targeting.trigger and not (targeting.autoShoot and targeting.autoShoot.enabled) and not (state.packetAuto and state.packetAuto.enabled)
                and Workspace.CurrentCamera == camera and Client.Character == character and humanoid.Health > 0 and equipped.Value == item and part.Parent == targetParent and targetParent.Parent
                and weapon.Parent == inventory and aimPart.Parent == viewmodel and characterWeapon.Parent == character and ammo.Parent == loaded and ammo:GetAttribute("AmmoType") == ammoType
                and okBullet and type(bullet) == "table" and type(rawget(bullet, "CreateBullet")) == "function"
                and rate and rate == rate and rate > 0 then
                auto.nextAt = os.clock() + math.clamp(rate * auto.multiplier, 0.1, 3)
                local ok, err = pcall(bullet.CreateBullet, bullet, weapon, characterWeapon, viewmodel, "Idle", ammoType, 0, 1, aimPart)
                if not ok then warn("[OV-X] Module auto shoot failed: " .. tostring(err)) end
            end
            auto.busy = false
        end)
    end
    section:Toggle({Name = "Module auto shoot", Flag = "module_autoshoot", Callback = auto.setEnabled})
    section:Slider({Name = "Module fire interval multiplier", Flag = "module_speed_multiplier", Min = 1, Max = 30, Default = 10, Callback = function(v) auto.multiplier = v / 10 end})
    section:Toggle({Name = "Module require visibility", Flag = "module_visibility", Default = true, Callback = function(v) auto.requireVisibility = v end})
    section:Label({Message = "Tomboy CreateBullet path; silent aim needed for redirection. Hits unverified."})
    section:Label({Message = "Paused while triggerbot, mouse auto shoot or packet auto shoot is enabled."})
    Library:Connection(RunService.Heartbeat, function() auto.update(os.clock()) end, "module auto shoot")
end
-- Tomboy packet autoshoot: explicit opt-in, one in-flight request at a time.
-- It sends real remotes and is not proof of server-authorized damage.
function state.createPacketAuto(section, targeting, manipulation, selectTarget, canSee)
    local packet = {enabled = false, generation = 0, busy = false, nextAt = 0, scanAt = 0, multiplier = 1, requireVisibility = true}
    state.packetAuto = packet
    function packet.setEnabled(value)
        packet.enabled = not not value
        packet.generation += 1
        packet.nextAt, packet.scanAt = 0, 0
    end
    function packet.update(now)
        if not packet.enabled or packet.busy or now < packet.nextAt or now < packet.scanAt then return end
        packet.scanAt = now + 0.1
        if not Library.UI.Faded or UserInputService:GetFocusedTextBox() then return end
        if targeting.trigger or (targeting.autoShoot and targeting.autoShoot.enabled) then return end
        local camera, character = Workspace.CurrentCamera, Client.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not camera or not humanoid or humanoid.Health <= 0 then return end
        local ok, part = pcall(selectTarget, camera)
        if not ok or not part or not part.Parent or not part:IsA("BasePart") then return end
        local origin = camera.CFrame.Position
        local manipulated = manipulation.enabled and manipulation.lastTarget == part and manipulation.lastScan and now - manipulation.lastScan <= 0.2 and manipulation.origin
        if manipulated then origin = manipulated
        elseif state.freecamOn then
            local head = character:FindFirstChild("Head")
            if head and head:IsA("BasePart") then origin = head.Position end
        end
        if packet.requireVisibility and not manipulated then
            local visibleOk, visible = pcall(canSee, camera, part.Parent, part)
            if not visibleOk or not visible then return end
        end
        local players = ReplicatedStorage:FindFirstChild("Players")
        local data = players and players:FindFirstChild(Client.Name)
        local status = data and data:FindFirstChild("Status")
        local vars = status and status:FindFirstChild("GameplayVariables")
        local equipped = vars and vars:FindFirstChild("EquippedTool")
        local item = equipped and equipped:IsA("ObjectValue") and equipped.Value
        local inventory = data and data:FindFirstChild("Inventory")
        local weapon = item and inventory and inventory:FindFirstChild(item.Name)
        local settings = weapon and weapon:FindFirstChild("SettingsModule")
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local fire = remotes and remotes:FindFirstChild("FireProjectile")
        local inflict = remotes and remotes:FindFirstChild("ProjectileInflict")
        if not settings or not fire or not fire:IsA("RemoteFunction") or not inflict or not inflict:IsA("RemoteEvent") then return end
        local settingsOk, values = pcall(require, settings)
        local rate = settingsOk and type(values) == "table" and tonumber(rawget(values, "FireRate")) or nil
        local delta = part.Position - origin
        if not rate or rate ~= rate or rate <= 0 or delta.Magnitude < 0.001 then return end
        -- Tomboy draws from the viewmodel muzzle unless using manipulation or
        -- free camera. This is only a visual origin; packet direction is unchanged.
        local tracerOrigin = origin
        if not manipulated and not state.freecamOn then
            local viewmodel = camera:FindFirstChild("ViewModel")
            local aimPart = viewmodel and viewmodel:FindFirstChild("AimPart")
            if aimPart and aimPart:IsA("BasePart") then tracerOrigin = aimPart.Position end
        end
        local generation, targetParent = packet.generation, part.Parent
        local seed, shotAt = math.random(-10000, 10000), tick()
        local direction, timestamp = delta.Unit, shotAt - delta.Magnitude / 1000
        packet.nextAt, packet.busy = now + math.clamp(rate * packet.multiplier, 0.1, 3), true
        task.spawn(function()
            local fired, accepted = pcall(function() return fire:InvokeServer(direction, seed, timestamp) end)
            if fired and accepted and packet.enabled and packet.generation == generation and not targeting.trigger and not (targeting.autoShoot and targeting.autoShoot.enabled) and Client.Character == character and equipped.Value == item and part.Parent == targetParent and targetParent.Parent then
                local sent, err = pcall(function() inflict:FireServer(part, part.CFrame:ToObjectSpace(CFrame.new(0, 0.0001, 0)), seed, tick()) end)
                if not sent then warn("[Overtonight] Packet inflict failed: " .. tostring(err))
                elseif packet.onShot then pcall(packet.onShot, part, tracerOrigin) end
            end
            packet.busy = false
        end)
    end
    section:Toggle({Name = "Packet auto shoot", Flag = "packet_autoshoot", Callback = packet.setEnabled})
    section:Slider({Name = "Packet fire interval multiplier", Flag = "packet_speed_multiplier", Min = 1, Max = 30, Default = 10, Callback = function(v) packet.multiplier = v / 10 end})
    section:Toggle({Name = "Packet require visibility", Flag = "packet_visibility", Default = true, Callback = function(v) packet.requireVisibility = v end})
    section:Label({Message = "Sends real projectile remotes; server acceptance and damage are unverified."})
    section:Label({Message = "Paused while triggerbot or mouse auto shoot is enabled."})
    Library:Connection(RunService.Heartbeat, function() packet.update(os.clock()) end, "packet auto shoot")
end
-- Pin.Reta-inspired position spoofing. This is feature-specific and is not a
-- general anti-cheat bypass. The metamethod hook remains installed but inert
-- after unload: removing a global hook can overwrite another script's hook.
local hookKey = "__gamesense_delta_index_hook_v1"
local function installPositionHook()
    local env = getgenv()
    local existing = env[hookKey]
    if type(existing) == "table" and existing.installed then return existing end
    if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(checkcaller) ~= "function" then
        return nil, "Real must provide hookmetamethod, newcclosure and checkcaller"
    end
    local manager = {active = false, root = nil, real = nil, installed = false}
    local oldIndex
    local ok, result = pcall(function()
        return hookmetamethod(game, "__index", newcclosure(function(instance, key)
            if manager.active and manager.real and instance == manager.root and not checkcaller() then
                if key == "CFrame" then return manager.real end
                if key == "Position" then return manager.real.Position end
            end
            return oldIndex(instance, key)
        end))
    end)
    if not ok or type(result) ~= "function" then return nil, "Failed to install position hook: " .. tostring(result) end
    oldIndex = result
    manager.installed = true
    env[hookKey] = manager
    return manager
end
local positionHook
local manipulation = {enabled = false, distance = 5, origin = nil, fireTime = 0, lastScan = 0, lastTarget = nil, trigger = false, method = "V1", cursor = 1}
function manipulation.usable(part, now)
    return not not (manipulation.enabled and part and part.Parent and manipulation.origin and manipulation.lastTarget == part
        and manipulation.lastScan and now >= manipulation.lastScan and now - manipulation.lastScan <= 0.2)
end
local desync = {root = nil, humanoid = nil, real = nil, spoofed = false, frozen = nil, lastFreeze = 0, autoRotate = nil}
local function restoreRealPosition()
    local root = desync.root
    if root and root.Parent and desync.spoofed and desync.real then
        local linear, angular = root.AssemblyLinearVelocity, root.AssemblyAngularVelocity
        root.CFrame = desync.real
        root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = linear, angular
    end
    desync.spoofed = false
end
local function stopDesync()
    if positionHook then positionHook.active = false; positionHook.root = nil; positionHook.real = nil end
    restoreRealPosition()
    if desync.humanoid and desync.humanoid.Parent and desync.autoRotate ~= nil then
        desync.humanoid.AutoRotate = desync.autoRotate
    end
    desync.root, desync.humanoid, desync.real, desync.frozen, desync.autoRotate = nil, nil, nil, nil, nil
end
if Library then Library.OVXStage = "combat" end
local combat = Combat:Section({Name = "Anti-aim and desync", Fill = false})
-- Backtrack-style independent local-space position and rotation spoofers.
do
    local spoofer = {position = false, rotation = false, x = 0, y = 0, z = 0,
        pitch = 0, yaw = 0, roll = 0, spinPitch = false, spinYaw = false, spinRoll = false,
        pitchSpeed = 1, yawSpeed = 1, rollSpeed = 1, angles = {pitch = 0, yaw = 0, roll = 0}}
    state.transformSpoof = spoofer
    function spoofer.apply(cf, dt)
        if spoofer.position then cf += cf:VectorToWorldSpace(Vector3.new(spoofer.x, spoofer.y, spoofer.z)) end
        if spoofer.rotation then
            for _, axis in ipairs({"pitch", "yaw", "roll"}) do
                local title = axis:sub(1, 1):upper() .. axis:sub(2)
                if spoofer["spin" .. title] then spoofer.angles[axis] = (spoofer.angles[axis] + spoofer[axis .. "Speed"] * 60 * math.clamp(dt, 0, 0.1)) % 360 end
            end
            cf *= CFrame.Angles(math.rad(spoofer.spinPitch and spoofer.angles.pitch or spoofer.pitch), math.rad(spoofer.spinYaw and spoofer.angles.yaw or spoofer.yaw), math.rad(spoofer.spinRoll and spoofer.angles.roll or spoofer.roll))
        end
        return cf
    end
    for _, spec in ipairs({{"Position spoofer", "transform_position", "position"}, {"Rotation spoofer", "transform_rotation", "rotation"}}) do
        local flag, key = spec[2], spec[3]
        combat:Toggle({Name = spec[1], Flag = flag, Callback = function(v)
            if v then
                local hook, err = installPositionHook()
                if not hook then warn("[gamesense] " .. err); Library.Flags[flag]:Set(false); return end
                positionHook = hook
            end
            spoofer[key] = v
            if not spoofer.position and not spoofer.rotation and not state.aaEnabled and not state.fakeLag then stopDesync() end
        end})
    end
    for _, spec in ipairs({{"X", "x", -10, 10}, {"Y", "y", -4, 6}, {"Z", "z", -10, 10}}) do
        local key = spec[2]
        combat:Slider({Name = "Spoof position " .. spec[1], Flag = "transform_" .. key, Min = spec[3], Max = spec[4], Decimal = 0.1, Default = 0, Callback = function(v) spoofer[key] = v end})
    end
    for _, axis in ipairs({"pitch", "yaw", "roll"}) do
        local title = axis:sub(1, 1):upper() .. axis:sub(2)
        combat:Slider({Name = "Spoof " .. title, Flag = "transform_" .. axis, Min = -180, Max = 180, Default = 0, Callback = function(v) spoofer[axis] = v end})
        combat:Toggle({Name = "Spin " .. title, Flag = "transform_spin_" .. axis, Callback = function(v) spoofer["spin" .. title] = v end})
        combat:Slider({Name = title .. " spin speed", Flag = "transform_spin_speed_" .. axis, Min = 0.1, Max = 25, Decimal = 0.1, Default = 1, Callback = function(v) spoofer[axis .. "Speed"] = v end})
    end
end
combat:Toggle({Name = "Anti-aim", Flag = "aa_enabled", Callback = function(v)
    if v then
        local hook, err = installPositionHook()
        if not hook then warn("[gamesense] " .. err); Library.Flags.aa_enabled:Set(false); return end
        positionHook = hook
    end
    state.aaEnabled = v
    if not state.aaEnabled and not state.fakeLag and not state.transformSpoof.position and not state.transformSpoof.rotation then stopDesync() end
end})
combat:Dropdown({Name = "Anti-aim mode", Flag = "aa_mode", Default = "Reverse", Content = {"Reverse", "Spin", "Random", "FlatRandom", "None"}, Callback = function(v) state.aaMode = v end})
combat:Slider({Name = "Yaw offset", Flag = "aa_yaw", Min = -360, Max = 360, Default = 0, Callback = function(v) state.aaYaw = v end})
combat:Slider({Name = "Look direction tilt", Flag = "aa_pitch", Min = -250, Max = 250, Default = 0, Callback = function(v) state.aaPitch = v end})
combat:Toggle({Name = "Custom position offset", Flag = "aa_offset", Callback = function(v) state.aaOffset = v end})
combat:Slider({Name = "Position offset radius", Flag = "aa_offset_radius", Min = 1, Max = 5, Decimal = 0.1, Default = 5, Callback = function(v) state.aaOffsetRadius = v end})
combat:Toggle({Name = "Fake lag desync", Flag = "fake_lag", Callback = function(v)
    if v then
        local hook, err = installPositionHook()
        if not hook then warn("[gamesense] " .. err); Library.Flags.fake_lag:Set(false); return end
        positionHook = hook
    end
    state.fakeLag = v
    if not state.aaEnabled and not state.fakeLag and not state.transformSpoof.position and not state.transformSpoof.rotation then stopDesync() end
end})
combat:Slider({Name = "Fake lag interval", Flag = "fake_lag_interval", Min = 0.1, Max = 0.7, Decimal = 0.1, Default = 0.4, Callback = function(v) state.fakeLagInterval = v end})
combat:Toggle({Name = "Visualize fake-lag position", Flag = "fake_lag_ghost", Callback = function(v) state.ghostEnabled = v end})
combat:Label({Message = "Fake-lag ghost color"}):ColorPicker({Flag = "fake_lag_ghost_color", Default = state.ghostColor, Callback = function(v) state.ghostColor = v end})
combat:Slider({Name = "Ghost transparency", Flag = "fake_lag_ghost_transparency", Min = 0, Max = 100, Default = 40, Callback = function(v) state.ghostTransparency = v / 100 end})
combat:Toggle({Name = "Floor clip", Flag = "aa_floor_clip", Callback = function(v) state.floorClip = v end})
combat:Slider({Name = "Floor depth", Flag = "aa_floor_depth", Min = 0, Max = 5, Decimal = 0.1, Default = 3, Callback = function(v) state.floorDepth = v end})
combat:Label({Message = "Experimental; not a universal bypass"})

-- Backtrack's custom pitch rewrites only the game-originated UpdateTilt call.
-- Keep this independent of projectile/skin hooks and opt-in.
do
    local function installPitchHook()
        local env, key = getgenv(), "__gamesense_delta_pitch_v1"
        if type(env[key]) == "table" and env[key].installed then return env[key] end
        if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(getnamecallmethod) ~= "function" or type(checkcaller) ~= "function" or type(setnamecallmethod) ~= "function" then return nil end
        local manager = {enabled = false, remote = nil, value = 0, installed = false}
        local original
        local ok, old = pcall(function() return hookmetamethod(game, "__namecall", newcclosure(function(object, ...)
            if not manager.enabled or object ~= manager.remote or checkcaller() then return original(object, ...) end
            local method = getnamecallmethod()
            if method ~= "FireServer" then return original(object, ...) end
            local args = table.pack(...)
            args[1], args[2], args[3], args[4] = manager.value, nil, 0, 0
            args.n = math.max(args.n, 4)
            setnamecallmethod(method)
            return original(object, table.unpack(args, 1, args.n))
        end)) end)
        if not ok or type(old) ~= "function" then return nil end
        original, manager.installed, env[key] = old, true, manager
        return manager
    end
    function state.updatePitchRemote()
        local manager = state.pitchHook
        if not manager or not manager.enabled then return end
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local remote = remotes and remotes:FindFirstChild("UpdateTilt")
        manager.remote = remote and remote:IsA("RemoteEvent") and remote or nil
    end
    combat:Toggle({Name = "Custom pitch", Flag = "custom_pitch", Callback = function(v)
        if v then
            local manager = installPitchHook()
            if not manager then warn("[Overtonight] Custom pitch requires namecall hook APIs"); Library.Flags.custom_pitch:Set(false); return end
            state.pitchHook = manager
            manager.value = state.customPitchValue or 0
        end
        if state.pitchHook then state.pitchHook.enabled = v; if not v then state.pitchHook.remote = nil else state.updatePitchRemote() end end
    end})
    combat:Slider({Name = "Custom pitch value (radians)", Flag = "custom_pitch_value", Min = -0.7, Max = 0.7, Decimal = 0.1, Default = 0, Callback = function(v)
        state.customPitchValue = v
        if state.pitchHook then state.pitchHook.value = v end
    end})
    combat:Label({Message = "Game UpdateTilt only; server acceptance is unknown"})
    Library:Connection(RunService.Heartbeat, state.updatePitchRemote, "custom pitch remote tracking")
end

-- Backtrack's custom animation uses only a track created by this script; it
-- does not stop other game tracks or claim replication/server acceptance.
do
    local animation = {enabled = false, id = "", speed = 0, position = 0, track = nil, object = nil, animator = nil, loadedId = nil, lastTry = -math.huge}
    state.customAnimation = animation
    function animation.clear()
        if animation.track then pcall(function() animation.track:Stop() end); pcall(function() animation.track:Destroy() end) end
        if animation.object then pcall(function() animation.object:Destroy() end) end
        animation.track, animation.object, animation.animator, animation.loadedId = nil, nil, nil, nil
    end
    function animation.setPosition()
        if animation.track then pcall(function() animation.track.TimePosition = animation.position end) end
    end
    function animation.setSpeed()
        if animation.track then pcall(function() animation.track:AdjustSpeed(animation.speed) end) end
    end
    function animation.update(now)
        local character = Client.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
        if not animation.enabled or animation.id == "" or not animator or not humanoid or humanoid.Health <= 0 then animation.clear(); return end
        if animation.animator ~= animator or animation.loadedId ~= animation.id then animation.clear() end
        if animation.track or now - animation.lastTry < 2 then return end
        animation.lastTry = now
        local object = Instance.new("Animation")
        object.AnimationId = animation.id
        local ok, track = pcall(animator.LoadAnimation, animator, object)
        if not ok or not track then
            object:Destroy()
            local message = "Could not load animation: " .. tostring(track)
            if animation.lastError ~= message then warn("[Overtonight] " .. message); animation.lastError = message end
            return
        end
        animation.track, animation.object, animation.animator, animation.loadedId = track, object, animator, animation.id
        local started, err = pcall(function()
            track.Looped = true; track:Play(); animation.setPosition(); animation.setSpeed()
        end)
        if not started then
            local message = "Could not play animation: " .. tostring(err)
            if animation.lastError ~= message then warn("[Overtonight] " .. message); animation.lastError = message end
            animation.clear()
        else animation.lastError = nil end
    end
    combat:Toggle({Name = "Play custom animation", Flag = "custom_animation", Callback = function(v)
        animation.enabled = v
        if not v then animation.clear() else animation.lastTry = -math.huge; animation.update(os.clock()) end
    end})
    combat:TextBox({Name = "Animation asset ID", Flag = "custom_animation_id", Default = "", Max = 64, Placeholder = "Enter Roblox animation ID", Callback = function(v)
        local text = tostring(v):match("^%s*(%d+)%s*$") or tostring(v):match("^%s*rbxassetid://(%d+)%s*$")
        local id = text and "rbxassetid://" .. text or ""
        if animation.id ~= id then animation.id = id; animation.clear(); animation.lastTry = -math.huge end
    end})
    combat:Slider({Name = "Animation time position", Flag = "custom_animation_time", Min = 0, Max = 15, Decimal = 0.01, Default = 0, Callback = function(v) animation.position = v; animation.setPosition() end})
    combat:Slider({Name = "Animation speed", Flag = "custom_animation_speed", Min = 0, Max = 10, Decimal = 0.1, Default = 0, Callback = function(v) animation.speed = v; animation.setSpeed() end})
    combat:Label({Message = "Only plays the chosen track; game/asset permissions apply"})
    Library:Connection(RunService.Heartbeat, function() if animation.enabled then animation.update(os.clock()) end end, "custom animation")
end

local fakeLagGhosts = {}
local function clearFakeLagGhosts()
    for _, ghost in ipairs(fakeLagGhosts) do pcall(function() ghost:Destroy() end) end
    table.clear(fakeLagGhosts)
end
local function spawnFakeLagGhost(character, frame)
    local wasArchivable = character.Archivable
    local ok, ghost = pcall(function() character.Archivable = true; return character:Clone() end)
    character.Archivable = wasArchivable
    if not ok or not ghost then return end
    ghost.Name = "FakeLagGhost_ESP_IGNORE"
    for _, object in ipairs(ghost:GetDescendants()) do
        if object:IsA("BasePart") then
            object.Material, object.Color, object.Transparency = Enum.Material.ForceField, state.ghostColor, state.ghostTransparency
            object.CanCollide, object.CanTouch, object.CanQuery, object.Anchored = false, false, false, true
        elseif object:IsA("Decal") or object:IsA("Texture") or object:IsA("Clothing") or object:IsA("Accessory") or object:IsA("Script") or object:IsA("LocalScript") or object:IsA("SurfaceAppearance") or object:IsA("Humanoid") then
            object:Destroy()
        end
    end
    ghost.Parent = Workspace.Terrain
    pcall(function() ghost:PivotTo(frame) end)
    table.insert(fakeLagGhosts, ghost)
    Debris:AddItem(ghost, 0.5)
    task.delay(0.5, function() local index = table.find(fakeLagGhosts, ghost); if index then table.remove(fakeLagGhosts, index) end end)
    for _, part in ipairs(ghost:GetDescendants()) do
        if part:IsA("BasePart") then TweenService:Create(part, TweenInfo.new(0.5, Enum.EasingStyle.Linear), {Transparency = 1}):Play() end
    end
end

-- Restore before physics and rendering, following the supplied Pin.Reta logic.
Library:Connection(RunService.Stepped, restoreRealPosition, "desync physics restore")
Library:Connection(RunService.RenderStepped, restoreRealPosition, "desync visual restore")
Library:Connection(RunService.Heartbeat, function(dt)
    local now = os.clock()
    local manipShot = manipulation.usable(manipulation.lastTarget, now) and now - manipulation.fireTime >= 0 and now - manipulation.fireTime < 0.05
    if not state.aaEnabled and not state.fakeLag and not state.transformSpoof.position and not state.transformSpoof.rotation and not manipShot then
        if desync.root then stopDesync() end
        return
    end
    if state.fly then stopDesync(); return end
    local character = Client.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local camera = Workspace.CurrentCamera
    if not root or not humanoid or humanoid.Health <= 0 or not camera then stopDesync(); return end
    if desync.root ~= root then stopDesync(); desync.root, desync.humanoid = root, humanoid end
    if not positionHook then return end
    desync.real = root.CFrame
    positionHook.root, positionHook.real, positionHook.active = root, desync.real, true
    if state.aaEnabled then
        if desync.autoRotate == nil then desync.autoRotate = humanoid.AutoRotate end
        humanoid.AutoRotate = false
    elseif desync.autoRotate ~= nil then
        humanoid.AutoRotate = desync.autoRotate
        desync.autoRotate = nil
    end
    if state.fakeLag then
        local now = os.clock()
        if not desync.frozen or now - desync.lastFreeze >= state.fakeLagInterval then
            desync.frozen, desync.lastFreeze = desync.real, now
            if state.ghostEnabled then spawnFakeLagGhost(character, desync.frozen) end
        end
    else
        desync.frozen = nil
    end
    local position = (desync.frozen or desync.real).Position
    if manipShot then
        position = desync.real.Position + (manipulation.origin - camera.CFrame.Position)
        root.CFrame = CFrame.new(position) * (desync.real - desync.real.Position)
    elseif state.aaEnabled then
        position += Vector3.new(0, state.floorClip and -state.floorDepth or 0.2, 0)
        if state.aaOffset then
            local direction = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1)
            if direction.Magnitude > 0 then
                local offset = direction.Unit * math.random() * state.aaOffsetRadius
                local params = RaycastParams.new()
                params.FilterType, params.FilterDescendantsInstances, params.IgnoreWater = Enum.RaycastFilterType.Exclude, {character, camera}, true
                local hit = Workspace:Raycast(desync.real.Position, offset, params)
                position += hit and direction.Unit * math.max(0, (hit.Position - desync.real.Position).Magnitude - 0.5) or offset
            end
        end
        local look = camera.CFrame.LookVector
        local yaw = -math.atan2(look.Z, look.X) + math.rad(-90)
        if state.aaMode == "Reverse" then yaw += math.pi
        elseif state.aaMode == "Spin" then yaw += os.clock() * 10
        elseif state.aaMode == "Random" then yaw += math.pi + math.rad(math.random(-120, 120))
        elseif state.aaMode == "FlatRandom" then yaw = math.rad(math.random(0, 360)) end
        local pitch = state.aaMode == "FlatRandom" and math.rad(90) or 0
        root.CFrame = CFrame.new(position) * CFrame.Angles(0, yaw + math.rad(state.aaYaw), 0) * CFrame.Angles(pitch, 0, 0)
    elseif desync.frozen then
        root.CFrame = desync.frozen
    end
    -- Shot-time manipulation takes precedence over extra transform spoofing.
    if not manipShot and (state.transformSpoof.position or state.transformSpoof.rotation) then
        root.CFrame = state.transformSpoof.apply(root.CFrame, dt)
    end
    desync.spoofed = true
end, "experimental desync")
local lastTilt = 0
Library:Connection(RunService.Heartbeat, function()
    if not state.aaEnabled or state.fly or os.clock() - lastTilt < 0.1 then return end
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local remote = remotes and remotes:FindFirstChild("UpdateTilt")
    if remote and remote:IsA("RemoteEvent") then
        lastTilt = os.clock()
        pcall(function() remote:FireServer(state.aaMode == "FlatRandom" and 250 or state.aaPitch) end)
    end
end, "anti-aim look tilt")

-- Project Delta FPS updateClient settings, adapted from Pin.Reta.
-- Applied lazily and only to existing settings fields; unavailable executors
-- leave these options off instead of installing an unverified global hook.
local gunSettings = {rapid = false, delay = 0.05, instantAim = false, fireModes = false, obstruction = false}
local wrappedFrameworks = {}
local savedGunFields = setmetatable({}, {__mode = "k"})
local function restoreGunFields()
    for settings, saved in pairs(savedGunFields) do
        for key, value in pairs(saved) do pcall(function() settings[key] = value end) end
        savedGunFields[settings] = nil
    end
end
local function cleanupGunFrameworks()
    restoreGunFields()
    for _, entry in ipairs(wrappedFrameworks) do
        pcall(function() if rawget(entry.owner, "updateClient") == entry.wrapper then entry.owner.updateClient = entry.original end end)
    end
    table.clear(wrappedFrameworks)
end
local function installGunFrameworks()
    if #wrappedFrameworks > 0 then return true end
    if type(getgc) ~= "function" then return false, "getgc is unavailable" end
    local ok, objects = pcall(getgc, true)
    if not ok or type(objects) ~= "table" then return false, "Could not inspect the Project Delta FPS framework" end
    for _, owner in pairs(objects) do
        if type(owner) == "table" then
            local original = rawget(owner, "updateClient")
            if type(original) == "function" then
                local wrapper = function(...)
                    local settings = select(1, ...)
                    if type(settings) == "table" then
                        local saved = savedGunFields[settings]
                        local function setExisting(key, value)
                            if rawget(settings, key) == nil then return end
                            if not saved then saved = {}; savedGunFields[settings] = saved end
                            if saved[key] == nil then saved[key] = settings[key] end
                            settings[key] = value
                        end
                        local ok, err = pcall(function()
                            if gunSettings.rapid then setExisting("FireRate", gunSettings.delay) end
                            if gunSettings.instantAim then setExisting("AimInSpeed", 0); setExisting("AimOutSpeed", 0) end
                            if gunSettings.fireModes then setExisting("FireModes", {"Auto", "Semi"}) end
                            if gunSettings.obstruction then
                                for _, key in ipairs({"TouchWallPosY", "TouchWallPosZ", "TouchWallRotX", "TouchWallRotY"}) do setExisting(key, 0) end
                            end
                        end)
                        if not ok then warn("[gamesense] weapon settings: " .. tostring(err)) end
                    end
                    return original(...)
                end
                local setOk = pcall(function() owner.updateClient = wrapper end)
                if setOk and rawget(owner, "updateClient") == wrapper then
                    table.insert(wrappedFrameworks, {owner = owner, original = original, wrapper = wrapper})
                end
            end
        end
    end
    return #wrappedFrameworks > 0, "No writable Project Delta updateClient function was found; enter the game before enabling"
end
local weaponMods = Combat:Section({Name = "Weapon settings", Side = "Right", Fill = false})
local function setGunOption(flag, name, value)
    if value then
        local ok, err = installGunFrameworks()
        if not ok then warn("[gamesense] " .. err); Library.Flags[flag]:Set(false); return end
    end
    restoreGunFields()
    gunSettings[name] = value
end
state.createAmmoRecoil(weaponMods)
weaponMods:Toggle({Name = "Rapid fire", Flag = "gun_rapid", Callback = function(v) setGunOption("gun_rapid", "rapid", v) end})
weaponMods:Slider({Name = "Fire delay (seconds)", Flag = "gun_delay", Min = 0.01, Max = 0.5, Decimal = 0.01, Default = 0.05, Callback = function(v) gunSettings.delay = v end})
weaponMods:Toggle({Name = "Instant aim", Flag = "gun_instant_aim", Callback = function(v) setGunOption("gun_instant_aim", "instantAim", v) end})
weaponMods:Toggle({Name = "Unlock fire modes", Flag = "gun_fire_modes", Callback = function(v) setGunOption("gun_fire_modes", "fireModes", v) end})
-- Pin.Reta/Tomboy advance camera viewmodel Equip tracks; do not alter other tracks.
local instantEquip, modifiedEquipTracks = false, setmetatable({}, {__mode = "k"})
local function restoreEquipTracks()
    for track, speed in pairs(modifiedEquipTracks) do
        pcall(function() if track.Speed == 15 then track:AdjustSpeed(speed) end end)
        modifiedEquipTracks[track] = nil
    end
end
weaponMods:Toggle({Name = "Instant equip", Flag = "gun_instant_equip", Callback = function(v)
    instantEquip = v
    if not v then restoreEquipTracks() end
end})
Library:Connection(RunService.RenderStepped, function()
    if not instantEquip then return end
    local camera = Workspace.CurrentCamera
    if not camera then return end
    for _, vm in ipairs(camera:GetChildren()) do
        -- Camera may contain other models; Tomboy excludes the local character.
        if vm:IsA("Model") and vm ~= Client.Character and vm.Name ~= Client.Name then
            local humanoid = vm:FindFirstChildOfClass("Humanoid")
            local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
            if animator then
                for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
                    local animation = track.Animation
                    if animation and animation.Name == "Equip" and not modifiedEquipTracks[track] then
                        local original = track.Speed
                        local ok = pcall(function() track:AdjustSpeed(15) end)
                        if ok then
                            modifiedEquipTracks[track] = original
                            pcall(function() if track.Length > 0.01 then track.TimePosition = track.Length - 0.01 end end)
                        end
                    end
                end
            end
        end
    end
end, "Project Delta instant equip")


-- Backtrack accelerates the viewmodel's Use, UseAlt and Stab tracks. This is
-- visual/client timing only; it does not promise a faster server attack.
do
    local knife = {enabled = false, rate = 1, tracks = setmetatable({}, {__mode = "k"})}
    state.rapidKnife = knife
    function knife.restore(track, saved)
        pcall(function() if track.Speed == saved.applied then track:AdjustSpeed(saved.original) end end)
        knife.tracks[track] = nil
    end
    function knife.clear()
        for track, saved in pairs(knife.tracks) do knife.restore(track, saved) end
    end
    function knife.update()
        if not knife.enabled then knife.clear(); return end
        local camera = Workspace.CurrentCamera
        local vm = camera and camera:FindFirstChild("ViewModel")
        local humanoid = vm and vm:FindFirstChildOfClass("Humanoid")
        local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
        local seen = {}
        if animator then for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            local animation = track.Animation
            local name = animation and animation.Name
            if name == "Use" or name == "UseAlt" or name == "Stab" then
                seen[track] = true
                local saved = knife.tracks[track]
                if not saved then saved = {original = track.Speed}; knife.tracks[track] = saved
                elseif track.Speed ~= saved.applied then saved.original = track.Speed end
                local ok = pcall(track.AdjustSpeed, track, knife.rate)
                if ok then saved.applied = knife.rate end
            end
        end end
        for track, saved in pairs(knife.tracks) do if not seen[track] then knife.restore(track, saved) end end
    end
    weaponMods:Toggle({Name = "Rapid knife animation", Flag = "rapid_knife", Callback = function(v) knife.enabled = v; knife.update() end})
    weaponMods:Slider({Name = "Knife animation speed", Flag = "rapid_knife_rate", Min = 1, Max = 100, Default = 1, Callback = function(v) knife.rate = v; knife.update() end})
    Library:Connection(RunService.Heartbeat, function()
        if not knife.enabled then return end
        knife.update()
    end, "rapid knife animations")
end

-- Pin.Reta's AccuracyDeviation override; inactive after unload.
local noSpreadHook
local function installNoSpreadHook()
    local key = "__gamesense_delta_attribute_hook_v2"
    local env = getgenv()
    if type(env[key]) == "table" and env[key].installed then return env[key] end
    if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(checkcaller) ~= "function" or type(getnamecallmethod) ~= "function" then
        return nil, "No-spread requires namecall hook APIs"
    end
    local manager = {enabled = false, blockADS = false, noSprint = false, sprinting = nil, installed = false}
    local original
    local ok, result = pcall(function()
        return hookmetamethod(game, "__namecall", newcclosure(function(object, ...)
            if (manager.enabled or manager.blockADS or manager.noSprint) and not checkcaller() and getnamecallmethod() == "GetAttribute" then
                local attribute = select(1, ...)
                if manager.enabled and attribute == "AccuracyDeviation" then return 0 end
                if manager.blockADS and attribute == "BlockADS" then return false end
                if manager.noSprint and manager.sprinting and object == manager.sprinting and attribute == "Value" then return false end
            end
            return original(object, ...)
        end))
    end)
    if not ok or type(result) ~= "function" then return nil, "Could not install no-spread hook: " .. tostring(result) end
    original, manager.installed = result, true
    env[key] = manager
    return manager
end
weaponMods:Toggle({Name = "No spread", Flag = "gun_no_spread", Callback = function(v)
    if v then
        local manager, err = installNoSpreadHook()
        if not manager then warn("[gamesense] " .. err); Library.Flags.gun_no_spread:Set(false); return end
        noSpreadHook = manager
    end
    if noSpreadHook then noSpreadHook.enabled = v end
end})

-- Backtrack's two additional weapon options, separately controlled from
-- spread. Sprint masking is restricted to the local replicated Sprinting value.
weaponMods:Toggle({Name = "Remove weapon obstruction", Flag = "gun_no_obstruction", Callback = function(v)
    if v then
        local manager, err = installNoSpreadHook()
        if not manager then warn("[gamesense] " .. err); Library.Flags.gun_no_obstruction:Set(false); return end
        local ok, frameworkError = installGunFrameworks()
        if not ok then warn("[gamesense] " .. frameworkError); Library.Flags.gun_no_obstruction:Set(false); return end
        noSpreadHook = manager
    end
    restoreGunFields()
    gunSettings.obstruction = v
    if noSpreadHook then noSpreadHook.blockADS = v end
end})
weaponMods:Toggle({Name = "Remove sprint animation", Flag = "gun_no_sprint_animation", Callback = function(v)
    if v then
        local manager, err = installNoSpreadHook()
        if not manager then warn("[gamesense] " .. err); Library.Flags.gun_no_sprint_animation:Set(false); return end
        noSpreadHook = manager
    end
    if noSpreadHook then noSpreadHook.noSprint = v; if not v then noSpreadHook.sprinting = nil end end
end})
Library:Connection(RunService.Heartbeat, function()
    if not noSpreadHook or not noSpreadHook.noSprint then return end
    local players = ReplicatedStorage:FindFirstChild("Players")
    local data = players and players:FindFirstChild(Client.Name)
    local status = data and data:FindFirstChild("Status")
    local variables = status and status:FindFirstChild("GameplayVariables")
    noSpreadHook.sprinting = variables and variables:FindFirstChild("Sprinting") or nil
end, "sprint animation target")

-- The Pin.Reta recoil/no-bob controls operate on spring shove/update tables.
-- Wrap table members only while enabled; cached function references may not be affected.
local springState = {recoil = false, bob = false}
local springHooks = {}
local function cleanupSprings()
    for _, entry in ipairs(springHooks) do
        pcall(function()
            if rawget(entry.owner, "shove") == entry.shoveWrapper then entry.owner.shove = entry.shove end
            if rawget(entry.owner, "update") == entry.updateWrapper then entry.owner.update = entry.update end
        end)
    end
    table.clear(springHooks)
end
local function installSprings()
    if #springHooks > 0 then return true end
    if type(getgc) ~= "function" then return false, "getgc is unavailable" end
    local ok, objects = pcall(getgc, true)
    if not ok or type(objects) ~= "table" then return false, "Could not inspect spring tables" end
    for _, owner in pairs(objects) do
        if type(owner) == "table" then
            local shove, update = rawget(owner, "shove"), rawget(owner, "update")
            if type(shove) == "function" and type(update) == "function" then
                local shoveWrapper = function(...) if springState.recoil then return true end; return shove(...) end
                local updateWrapper = function(...) if springState.bob then return Vector3.zero end; return update(...) end
                local changed = pcall(function() owner.shove = shoveWrapper; owner.update = updateWrapper end)
                if changed and rawget(owner, "shove") == shoveWrapper and rawget(owner, "update") == updateWrapper then
                    table.insert(springHooks, {owner=owner, shove=shove, update=update, shoveWrapper=shoveWrapper, updateWrapper=updateWrapper})
                else
                    pcall(function() if rawget(owner, "shove") == shoveWrapper then owner.shove = shove end end)
                    pcall(function() if rawget(owner, "update") == updateWrapper then owner.update = update end end)
                end
            end
        end
    end
    return #springHooks > 0, "No writable spring tables found; enter the game before enabling"
end
local function setSpringOption(flag, option, value)
    if value then
        local ok, err = installSprings()
        if not ok then warn("[gamesense] " .. err); Library.Flags[flag]:Set(false); return end
    end
    springState[option] = value
    if not springState.recoil and not springState.bob then cleanupSprings() end
end
weaponMods:Toggle({Name = "No recoil", Flag = "gun_no_recoil", Callback = function(v) setSpringOption("gun_no_recoil", "recoil", v) end})
weaponMods:Toggle({Name = "No gun bob", Flag = "gun_no_bob", Callback = function(v) setSpringOption("gun_no_bob", "bob", v) end})

-- Backtrack identifies the weapon framework by its springs.sway.Position.
-- These targeted property overrides are separate from Pin.Reta's wrappers.
do
    local runtime = {sway = false, lean = false, frameworks = setmetatable({}, {__mode = "k"}), saved = {}, lastScan = -math.huge, lastUpdate = 0}
    state.weaponSpring = runtime
    function runtime.write(spring, key, value)
        if type(spring) ~= "table" then return end
        pcall(function()
            local current = spring[key]
            if current == nil then return end
            local fields = runtime.saved[spring]
            if not fields then fields = {}; runtime.saved[spring] = fields end
            local entry = fields[key]
            if not entry then entry = {original = current}; fields[key] = entry
            elseif current ~= entry.applied then entry.original = current end
            spring[key] = value
            entry.applied = value
        end)
    end
    function runtime.restore(spring, key)
        local fields = runtime.saved[spring]
        local entry = fields and fields[key]
        if not entry then return end
        pcall(function() if spring[key] == entry.applied then spring[key] = entry.original end end)
        fields[key] = nil
        if next(fields) == nil then runtime.saved[spring] = nil end
    end
    function runtime.clear()
        for spring, fields in pairs(runtime.saved) do
            for key in pairs(fields) do runtime.restore(spring, key) end
        end
        table.clear(runtime.frameworks)
        runtime.lastScan = -math.huge
    end
    function runtime.discover()
        if type(getgc) ~= "function" then return false end
        local ok, objects = pcall(getgc, true)
        if not ok or type(objects) ~= "table" then return false end
        local found, activeSprings = setmetatable({}, {__mode = "k"}), {}
        for _, owner in pairs(objects) do
            if type(owner) == "table" then
                local springs = rawget(owner, "springs")
                if type(springs) == "table" then
                    local sway, wall, lean = rawget(springs, "sway"), rawget(springs, "wallTouchTilt"), rawget(springs, "leanAlpha")
                    if type(sway) == "table" and type(wall) == "table" and type(lean) == "table" and typeof(rawget(sway, "Position")) == "Vector3" then
                        found[springs] = true
                        activeSprings[sway], activeSprings[wall], activeSprings[lean] = true, true, true
                    end
                end
            end
        end
        runtime.frameworks = found
        for spring, fields in pairs(runtime.saved) do
            if not activeSprings[spring] then for key in pairs(fields) do runtime.restore(spring, key) end end
        end
        return true
    end
    function runtime.update()
        local active = runtime.sway or runtime.lean or gunSettings.obstruction
        if not active then if next(runtime.saved) or next(runtime.frameworks) then runtime.clear() end; return end
        local now = os.clock()
        if now - runtime.lastScan >= 3 then
            runtime.lastScan = now
            local inspected = runtime.discover()
            if (not inspected or not next(runtime.frameworks)) and not runtime.warned then
                runtime.warned = true
                warn("[Overtonight] Weapon spring framework not found; overrides will retry")
            elseif inspected and next(runtime.frameworks) then runtime.warned = false end
        end
        for springs in pairs(runtime.frameworks) do
            local sway, wall, lean = rawget(springs, "sway"), rawget(springs, "wallTouchTilt"), rawget(springs, "leanAlpha")
            if runtime.sway then
                runtime.write(sway, "Force", 0); runtime.write(sway, "Speed", 0); runtime.write(sway, "Position", Vector3.zero)
            elseif type(sway) == "table" then
                runtime.restore(sway, "Force"); runtime.restore(sway, "Speed"); runtime.restore(sway, "Position")
            end
            if gunSettings.obstruction then runtime.write(wall, "Force", 0); runtime.write(wall, "Speed", 0)
            elseif type(wall) == "table" then runtime.restore(wall, "Force"); runtime.restore(wall, "Speed") end
            if runtime.lean then runtime.write(lean, "Force", 25); runtime.write(lean, "Speed", 50)
            elseif type(lean) == "table" then runtime.restore(lean, "Force"); runtime.restore(lean, "Speed") end
        end
    end
    weaponMods:Toggle({Name = "No sway", Flag = "gun_spring_no_sway", Callback = function(v) runtime.sway = v; if not v then runtime.update() end end})
    weaponMods:Toggle({Name = "Instant lean", Flag = "gun_spring_instant_lean", Callback = function(v) runtime.lean = v; if not v then runtime.update() end end})
    Library:Connection(RunService.Heartbeat, function()
        if os.clock() - runtime.lastUpdate < 0.15 then return end
        runtime.lastUpdate = os.clock(); runtime.update()
    end, "weapon framework spring overrides")
end

local overlay = {}
local playerShapes = {}
local skeletonLinks = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
}
-- Keep the source R15 links and supply a minimal R6 compatibility mapping.
-- This extends the existing skeleton; it is not a new ESP renderer.
state.r6SkeletonLinks = {
    {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
    {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}
function state.skeletonLinksFor(character)
    if character and not character:FindFirstChild("UpperTorso") and character:FindFirstChild("Torso") then
        return state.r6SkeletonLinks
    end
    return skeletonLinks
end
local function removeShapes(player)
    local shapes = playerShapes[player]
    if not shapes then return end
    for _, name in ipairs({"box", "boxFill", "boxOutline", "healthBar", "healthBack", "healthOutline"}) do
        if shapes[name] then pcall(function() shapes[name]:Remove() end) end
    end
    for _, line in ipairs(shapes.lines) do pcall(function() line:Remove() end) end
    for _, item in ipairs(shapes.healthGlow or {}) do
        for _, object in ipairs(item) do pcall(function() object:Remove() end) end
    end
    for _, object in ipairs(shapes.healthSegments or {}) do pcall(function() object:Remove() end) end
    for _, object in ipairs(shapes.boxGradient or {}) do pcall(function() object:Remove() end) end
    for _, object in ipairs(shapes.fillGradient or {}) do pcall(function() object:Remove() end) end
    for _, object in ipairs(shapes.boxGlow or {}) do pcall(function() object:Remove() end) end
    if shapes.chams then shapes.chams:Destroy() end
    if state.boxChams then state.boxChams.clear(shapes) end
    if shapes.weaponIcon then shapes.weaponIcon:Destroy() end
    playerShapes[player] = nil
end
local worldOverlay = {}
local playerList
local crosshair = {}
local outlineLines = {}
local initialFov = Workspace.CurrentCamera and Workspace.CurrentCamera.FieldOfView
local drawingSupported = false
do
    -- Some executors expose Drawing as userdata rather than a Lua table.
    local ok, constructor = pcall(function() return Drawing and Drawing.new end)
    drawingSupported = ok and type(constructor) == "function"
end
local function drawing(kind, properties)
    local object = Drawing.new(kind)
    -- Drawing transparency is opacity (1 is opaque); executors differ in defaults.
    object.Transparency = 1
    for key, value in pairs(properties) do object[key] = value end
    return object
end
-- Shared by players and tracked NPC proxies; keep old line pools reusable.
function state.renderSkeleton(shapes, character, camera, enabled, botColor, opacity)
    if not enabled then
        for _, line in ipairs(shapes.lines) do if line.Visible then line.Visible = false end end
        return
    end
    local links = state.skeletonLinksFor(character)
    for index, link in ipairs(links) do
        local line = shapes.lines[index]
        if not line then line = drawing("Line", {Visible = false, Thickness = 1}); shapes.lines[index] = line end
        local a, b = character:FindFirstChild(link[1]), character:FindFirstChild(link[2])
        line.Visible = false
        if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
            local pa, va = camera:WorldToViewportPoint(a.Position)
            local pb, vb = camera:WorldToViewportPoint(b.Position)
            if va and vb and pa.Z > 0 and pb.Z > 0 then
                line.From, line.To = Vector2.new(pa.X, pa.Y), Vector2.new(pb.X, pb.Y)
                line.Color, line.Transparency, line.Visible = botColor or state.espColor("skeleton"), opacity == nil and state.espStyles.skeleton.opacity or opacity, true
            end
        end
    end
    for index = #links + 1, #shapes.lines do shapes.lines[index].Visible = false end
end

-- Pin.Reta's health glow uses six translucent strokes and rounded caps.
-- Allocate only when enabled, and reuse drawings across frames.
function state.updateHealthGlow(shapes, enabled, ratio)
    if enabled and not shapes.healthGlow then
        shapes.healthGlow = {}
        for i = 1, 6 do
            shapes.healthGlow[i] = {
                drawing("Line", {Visible = false, ZIndex = 1}),
                drawing("Circle", {Visible = false, Filled = true, ZIndex = 1}),
                drawing("Circle", {Visible = false, Filled = true, ZIndex = 1}),
            }
        end
    end
    if not shapes.healthGlow then return end
    for i, item in ipairs(shapes.healthGlow) do
        local line, top, bottom = item[1], item[2], item[3]
        local show = not not (enabled and ratio > 0)
        line.Visible, top.Visible, bottom.Visible = show, show, show
        if show then
            local thickness = math.max(1, (state.espGlowSize or 5) * i / 6)
            local opacity = 0.3 - i * 0.04
            line.From, line.To = shapes.healthBar.From, shapes.healthBar.To
            line.Color, line.Thickness, line.Transparency = (state.healthOptions and state.healthOptions.glowColorEnabled) and state.healthOptions.glowColor or shapes.healthBar.Color, thickness, opacity
            top.Position, bottom.Position = line.To, line.From
            top.Radius, bottom.Radius = thickness / 2, thickness / 2
            top.Color, bottom.Color = line.Color, line.Color
            top.Transparency, bottom.Transparency = opacity, opacity
        end
    end
end

-- Ten small segments reproduce the source's vertical red-to-green gradient.
function state.updateHealthGradient(shapes, enabled, ratio)
    if enabled and not shapes.healthSegments then
        shapes.healthSegments = {}
        for i = 1, 10 do shapes.healthSegments[i] = drawing("Line", {Visible = false, ZIndex = 3}) end
    end
    if not shapes.healthSegments then return end
    local bar = shapes.healthBar
    local low = state.espSeparateColors and state.espStyles.healthBottom.color or Color3.fromRGB(255, 0, 0)
    local high = state.espSeparateColors and state.espStyles.healthTop.color or Color3.fromRGB(0, 255, 0)
    for i, segment in ipairs(shapes.healthSegments) do
        local lower, upper = (i - 1) / 10, math.min(i / 10, ratio)
        segment.Visible = not not (enabled and upper > lower and ratio > 0)
        if segment.Visible then
            -- healthBar.To is already clipped to the current health fraction.
            segment.From, segment.To = bar.From:Lerp(bar.To, lower / ratio), bar.From:Lerp(bar.To, upper / ratio)
            segment.Color, segment.Thickness = state.healthOptions and state.healthOptions.color(low, high, (lower + upper) / 2) or low:Lerp(high, (lower + upper) / 2), state.espHealthThickness
        end
    end
end

-- A limited set of reusable Drawing objects approximates Backtrack's box
-- gradients without introducing an additional ScreenGui or per-frame objects.
function state.espGradientOpacity(kind, t)
    local base = kind == "box" and state.espBoxAlpha or state.espFillAlpha
    local options = kind == "box" and state.boxGradientOpacity or state.fillGradientOpacity
    if not options or not options.enabled then return base end
    local amount = options.top + (options.bottom - options.top) * math.clamp(t, 0, 1)
    return math.clamp(base * amount, 0, 1)
end

function state.updateEspBoxGradient(shapes, boxOn, fillOn, pos, size)
    local steps = 12
    if boxOn and not shapes.boxGradient then
        shapes.boxGradient = {}
        for i = 1, steps * 2 + 2 do shapes.boxGradient[i] = drawing("Line", {Visible = false, Thickness = 1, ZIndex = 3}) end
    end
    if fillOn and not shapes.fillGradient then
        shapes.fillGradient = {}
        for i = 1, steps do shapes.fillGradient[i] = drawing("Square", {Visible = false, Filled = true, ZIndex = 1}) end
    end
    if shapes.boxGradient then
        for _, line in ipairs(shapes.boxGradient) do line.Visible = not not boxOn end
        if boxOn then
            for i = 1, steps do
                local y1, y2 = pos.Y + size.Y * (i - 1) / steps, pos.Y + size.Y * i / steps
                local color = state.espBoxGradientTop:Lerp(state.espBoxGradientBottom, (i - 0.5) / steps)
                local left, right = shapes.boxGradient[i * 2 - 1], shapes.boxGradient[i * 2]
                left.From, left.To = Vector2.new(pos.X, y1), Vector2.new(pos.X, y2)
                right.From, right.To = Vector2.new(pos.X + size.X, y1), Vector2.new(pos.X + size.X, y2)
                local opacity = state.espGradientOpacity("box", (i - 0.5) / steps)
                left.Color, right.Color, left.Transparency, right.Transparency = color, color, opacity, opacity
            end
            local top, bottom = shapes.boxGradient[steps * 2 + 1], shapes.boxGradient[steps * 2 + 2]
            top.From, top.To = Vector2.new(pos.X, pos.Y), Vector2.new(pos.X + size.X, pos.Y)
            bottom.From, bottom.To = Vector2.new(pos.X, pos.Y + size.Y), Vector2.new(pos.X + size.X, pos.Y + size.Y)
            top.Color, bottom.Color, top.Transparency, bottom.Transparency = state.espBoxGradientTop, state.espBoxGradientBottom, state.espGradientOpacity("box", 0), state.espGradientOpacity("box", 1)
        end
    end
    if shapes.fillGradient then
        for i, strip in ipairs(shapes.fillGradient) do
            strip.Visible = not not fillOn
            if fillOn then
                strip.Position = Vector2.new(pos.X, pos.Y + size.Y * (i - 1) / steps)
                strip.Size = Vector2.new(size.X, size.Y / steps + 0.5)
                strip.Color = state.espFillGradientTop:Lerp(state.espFillGradientBottom, (i - 0.5) / steps)
                strip.Transparency = state.espGradientOpacity("fill", (i - 0.5) / steps)
            end
        end
    end
end

function state.updateEspBoxGlow(shapes, enabled, pos, size)
    if enabled and not shapes.boxGlow then
        shapes.boxGlow = {}
        for i = 1, 5 do shapes.boxGlow[i] = drawing("Square", {Visible = false, Filled = false, Thickness = 1, ZIndex = 1}) end
    end
    if not shapes.boxGlow then return end
    for i, glow in ipairs(shapes.boxGlow) do
        glow.Visible = not not enabled
        if enabled then
            local spread = i * (state.espBoxGlowSize or 5) / 5
            glow.Position, glow.Size = Vector2.new(pos.X - spread, pos.Y - spread), Vector2.new(size.X + spread * 2, size.Y + spread * 2)
            glow.Color = state.espBoxGlowColor
            glow.Transparency = math.clamp((state.espBoxGlowOpacity or 0.5) * (1 - (i - 1) / 5), 0, 1)
        end
    end
end

local function removePlayer(player)
    removeShapes(player)
    local entry = overlay[player]
    if entry then
        for _, object in pairs(entry) do pcall(function() object:Remove() end) end
        overlay[player] = nil
    end
end
local function addPlayer(player)
    if player == Client or overlay[player] or not drawingSupported then return end
    overlay[player] = {
        name = drawing("Text", {Center = true, Visible = false}),
        secondaryName = drawing("Text", {Center = true, Visible = false}),
        flagKd = drawing("Text", {Center = false, Visible = false}),
        flagVisible = drawing("Text", {Center = false, Visible = false}),
        flagDesync = drawing("Text", {Center = false, Visible = false}),
        flagTransparent = drawing("Text", {Center = false, Visible = false}),
        distance = drawing("Text", {Center = true, Visible = false}),
        weapon = drawing("Text", {Center = true, Visible = false}),
        health = drawing("Text", {Center = false, Visible = false}),
    }
end
if drawingSupported then
    for _, player in ipairs(Players:GetPlayers()) do addPlayer(player) end
    for i = 1, 4 do
        outlineLines[i] = drawing("Line", {Visible = false, Color = Color3.new(0, 0, 0), ZIndex = 1})
        crosshair[i] = drawing("Line", {Visible = false, ZIndex = 2})
    end
    crosshair.dot = drawing("Circle", {Visible = false, Filled = true, Radius = 2})
    crosshair.label = drawing("Text", {Visible = false, Center = true, Outline = true, Size = 14, Font = 2})
    crosshair.logo = drawing("Text", {Visible = false, Center = true, Outline = true, Size = 13, Font = 2, Text = "Overtonight"})
end
Library:Connection(Players.PlayerAdded, function(player)
    addPlayer(player)
    if playerList then playerList:AddValue(player.Name) end
end, "player added")
Library:Connection(Players.PlayerRemoving, function(player)
    removePlayer(player)
    if playerList then playerList:RemoveValue(player.Name) end
end, "player removed")

-- Track source AiZones humanoid models with the same reusable drawing renderer.
do
    local botEsp = {entries = {}, lastScan = 0}
    state.botEsp = botEsp
    function botEsp.clear()
        for model, proxy in pairs(botEsp.entries) do removePlayer(proxy); botEsp.entries[model] = nil end
    end
    function botEsp.update()
        if not state.npcs or not drawingSupported then botEsp.clear(); return end
        local seen = {}
        local zones = Workspace:FindFirstChild("AiZones")
        if zones then for _, zone in ipairs(zones:GetChildren()) do for _, model in ipairs(zone:GetChildren()) do
            if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") then
                seen[model] = true
                local proxy = botEsp.entries[model]
                if not proxy then
                    proxy = {Name = model.Name, DisplayName = model.Name, Character = model, isNpc = true}
                    botEsp.entries[model] = proxy
                    addPlayer(proxy)
                else proxy.Name, proxy.DisplayName = model.Name, model.Name end
            end
        end end end
        for model, proxy in pairs(botEsp.entries) do
            if not seen[model] then removePlayer(proxy); botEsp.entries[model] = nil end
        end
    end
    Library:Connection(RunService.Heartbeat, function()
        if os.clock() - botEsp.lastScan < 0.5 then return end
        botEsp.lastScan = os.clock(); botEsp.update()
    end, "NPC ESP tracking")
end

if Library then Library.OVXStage = "players" end
local playersSection = PlayerTab:Section({Name = "Players", Fill = true})
playerList = playersSection:List({Size = 200, Flag = "selected_player"})
for _, player in ipairs(Players:GetPlayers()) do if player ~= Client then playerList:AddValue(player.Name) end end
-- Backtrack's per-player priority classifications, stored for this session.
do
    local policy = {classes = {}, teammates = {}, lastRefresh = -math.huge, targetFriendlies = false, prioritizeEnemies = true}
    state.targetPolicy = policy
    function policy.assign(classification)
        local name = playerList:Get()
        local player = name and Players:FindFirstChild(name)
        if not player or player == Client then Library:Notify({Message = "Select a player first", Delay = 3}); return false end
        policy.classes[player.UserId] = classification ~= "Neutral" and classification or nil
        Library:Notify({Message = player.Name .. " priority: " .. classification, Delay = 3})
        return true
    end
    function policy.refresh(now)
        if now - policy.lastRefresh < 2 then return end
        policy.lastRefresh = now
        local teammates = {}
        local ok = pcall(function()
            local clans = ReplicatedStorage:FindFirstChild("Clans")
            if not clans then return end
            for _, clan in ipairs(clans:GetChildren()) do
                local owner = clan:GetAttribute("Owner")
                if owner == Client.Name or clan:FindFirstChild(Client.Name) then
                    if type(owner) == "string" and owner ~= Client.Name then teammates[owner] = true end
                    for _, member in ipairs(clan:GetChildren()) do
                        if member.Name ~= Client.Name then teammates[member.Name] = true end
                    end
                    break
                end
            end
        end)
        if ok then policy.teammates = teammates end
    end
    function policy.rank(player)
        local class = policy.classes[player.UserId] or "Neutral"
        local friendly = class == "Friendly" or (class ~= "Enemy" and policy.teammates[player.Name])
        if friendly and not policy.targetFriendlies then return nil end
        if not policy.prioritizeEnemies then return 2 end
        if class == "Enemy" then return 1 end
        return friendly and 3 or 2
    end
    playersSection:Button({Name = "Mark selected player enemy", Callback = function() policy.assign("Enemy") end})
    playersSection:Button({Name = "Mark selected player friendly", Callback = function() policy.assign("Friendly") end})
    playersSection:Button({Name = "Reset selected player priority", Callback = function() policy.assign("Neutral") end})
    playersSection:Label({Message = "Priority labels last for this session"})
end
playersSection:Button({Name = "Spectate selected player", Callback = function()
    local player = Players:FindFirstChild(playerList:Get() or "")
    local humanoid = player and player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid and Workspace.CurrentCamera then state.spectating = true; Workspace.CurrentCamera.CameraSubject = humanoid end
end})
playersSection:Button({Name = "Stop spectating", Callback = function()
    state.spectating = false
    local humanoid = Client.Character and Client.Character:FindFirstChildOfClass("Humanoid")
    if humanoid and Workspace.CurrentCamera then Workspace.CurrentCamera.CameraSubject = humanoid end
end})

-- Visible camera aim and target selection. This is not silent aim.
local targeting = {enabled = false, showFov = false, fov = 150, useFov = true, visibility = true,
    npcs = false, helicopters = false, targetPlayers = true, sorting = "Screen center", distanceCheck = true, deadCheck = true, prioritize = false, part = "Head", smoothing = 8, maxDistance = 2500,
    silent = false, trigger = false, hitChance = 100, indicator = false, line = false, infoX = 20, infoY = 350, randomPart = false,
    status = false, statusWidth = 100, statusHeight = 6, statusOffset = 32, fovGlow = false, glowIntensity = 1, fovColor = Color3.new(1, 1, 1)}
local targetCircle = drawingSupported and drawing("Circle", {Visible = false, Filled = false, Thickness = 1, NumSides = 64, Color = Color3.fromRGB(255,255,255), ZIndex = 3}) or nil
local statusBg = drawingSupported and drawing("Square", {Visible = false, Filled = true, Color = Color3.fromRGB(20, 20, 20), ZIndex = 2}) or nil
local statusFill = drawingSupported and drawing("Square", {Visible = false, Filled = true, ZIndex = 3}) or nil
local fovGlow = {}
if drawingSupported then for i = 1, 20 do fovGlow[i] = drawing("Circle", {Visible = false, Filled = false, NumSides = 64, ZIndex = 1}) end end
local targetLine = drawingSupported and drawing("Line", {Visible = false, Thickness = 1, Color = Color3.new(1, 1, 1), ZIndex = 2}) or nil
-- Pin.Reta's target panel layout, restyled to match the Gamesense menu.
local targetInfo = Instance.new("Frame")
targetInfo.Name, targetInfo.Size, targetInfo.Position = "GamesenseTargetInfo", UDim2.fromOffset(250, 110), UDim2.fromOffset(20, 350)
targetInfo.BackgroundColor3, targetInfo.BorderColor3 = Color3.fromRGB(18, 18, 18), Color3.fromRGB(5, 5, 5)
targetInfo.Visible, targetInfo.Active, targetInfo.ZIndex, targetInfo.Parent = false, true, 100, Library.UI.ScreenGUI
local targetInner = Instance.new("Frame")
targetInner.Size, targetInner.Position = UDim2.new(1, -2, 1, -2), UDim2.fromOffset(1, 1)
targetInner.BackgroundColor3, targetInner.BorderColor3, targetInner.ZIndex, targetInner.Parent = Color3.fromRGB(27, 27, 27), Color3.fromRGB(55, 55, 55), 101, targetInfo
local targetAccent = Instance.new("Frame")
targetAccent.Size, targetAccent.Position, targetAccent.BorderSizePixel = UDim2.new(1, -4, 0, 2), UDim2.fromOffset(2, 2), 0
targetAccent.BackgroundColor3, targetAccent.ZIndex, targetAccent.Parent = Library.Theme.Default.Accent, 102, targetInner
Library:AddTheme(targetAccent, {BackgroundColor3 = "Accent"})
do
local targetLogo = Instance.new("ImageLabel")
targetLogo.Name, targetLogo.Image = "OVXLogo", "rbxassetid://125798259157903"
targetLogo.Size, targetLogo.Position = UDim2.fromOffset(14, 14), UDim2.new(1, -18, 0, 4)
targetLogo.BackgroundTransparency, targetLogo.ZIndex, targetLogo.Parent = 1, 104, targetInner
if Library.BindImage then Library:BindImage(targetLogo, "rbxassetid://125798259157903") end
end
local function targetLabel(x, y, w, color)
    local label = Instance.new("TextLabel")
    label.Position, label.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, 16)
    label.BackgroundTransparency, label.TextColor3, label.TextSize = 1, color, 13
    label.FontFace, label.TextXAlignment, label.TextTruncate = Library.UI.NewFont, Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
    label.ZIndex, label.Parent = 103, targetInner
    return label
end
local targetAvatar = Instance.new("ImageLabel")
targetAvatar.Size, targetAvatar.Position = UDim2.fromOffset(72, 72), UDim2.fromOffset(8, 12)
targetAvatar.BackgroundColor3, targetAvatar.BorderColor3 = Color3.fromRGB(35, 35, 35), Color3.fromRGB(60, 60, 60)
targetAvatar.ZIndex, targetAvatar.Parent = 102, targetInner
local targetTitle = targetLabel(89, 10, 150, Library.Theme.Default.Accent)
local targetDetails = targetLabel(89, 30, 150, Color3.fromRGB(220, 220, 220))
local targetWeapon = targetLabel(89, 49, 150, Color3.fromRGB(220, 220, 220))
local targetBarBg = Instance.new("Frame")
targetBarBg.Size, targetBarBg.Position, targetBarBg.BorderSizePixel = UDim2.fromOffset(150, 12), UDim2.fromOffset(89, 73), 0
targetBarBg.BackgroundColor3, targetBarBg.ZIndex, targetBarBg.Parent = Color3.fromRGB(8, 8, 8), 102, targetInner
local targetBar = Instance.new("Frame")
targetBar.Size, targetBar.Position, targetBar.BorderSizePixel = UDim2.new(1, -2, 1, -2), UDim2.fromOffset(1, 1), 0
targetBar.BackgroundColor3, targetBar.ZIndex, targetBar.Parent = Library.Theme.Default.Accent, 103, targetBarBg
local targetHealth = targetLabel(89, 89, 150, Color3.fromRGB(220, 220, 220))
state.hudDragEnabled = true
local targetDrag, targetDragStart, targetDragOrigin, targetDragAt = false, nil, nil, 0
Library:Connection(targetInfo.InputBegan, function(input)
    if state.hudDragEnabled and input.UserInputType == Enum.UserInputType.MouseButton1 then targetDrag, targetDragStart, targetDragOrigin, targetDragAt = true, input.Position, targetInfo.AbsolutePosition, os.clock() end
end, "target panel drag start")
Library:Connection(UserInputService.InputChanged, function(input)
    if targetDrag and state.hudDragEnabled and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - targetDragStart
        targeting.infoX, targeting.infoY = math.max(0, targetDragOrigin.X + delta.X), math.max(0, targetDragOrigin.Y + delta.Y)
    end
end, "target panel drag")
Library:Connection(UserInputService.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local camera = Workspace.CurrentCamera
        if targetDrag and state.hudDragEnabled and state.hudSnap and state.snapHudPosition and camera and os.clock() - targetDragAt >= 0.75 then
            local size, viewport = targetInfo.AbsoluteSize, camera.ViewportSize
            targeting.infoX, targeting.infoY = state.snapHudPosition(targeting.infoX, targeting.infoY, size.X, size.Y, viewport.X, viewport.Y, 12)
        end
        targetDrag = false
    end
end, "target panel drag end")
local targetAvatarId = 0
if Library then Library.OVXStage = "targeting" end
local targetingSection = Combat:Section({Name = "Targeting (hold right mouse)", Fill = true})
targetingSection = state.organizeSection(Combat, targetingSection, {})
targetingSection:Toggle({Name = "Camera aim", Flag = "aim_enabled", Callback = function(v) targeting.enabled = v end})
targetingSection:Toggle({Name = "Show FOV", Flag = "aim_show_fov", Callback = function(v) targeting.showFov = v end})
targetingSection:Label({Message = "FOV color"}):ColorPicker({Flag = "aim_fov_color", Default = targeting.fovColor, Callback = function(v) targeting.fovColor = v end})
-- Backtrack-style optional FOV fill and outline; Drawing circles are solid,
-- not a reproduction of the source GUI's rotating gradients.
do
    local style = {fill = false, outline = false, fillColor = Color3.fromRGB(153, 196, 39), outlineColor = Color3.new(0, 0, 0), fillOpacity = 0.15, outlineOpacity = 1}
    targeting.fovStyle = style
    style.gradient = false
    style.lineLeft, style.lineRight = Color3.fromRGB(255, 98, 127), Color3.fromRGB(203, 79, 104)
    style.fillLeft, style.fillRight = Color3.fromRGB(255, 98, 127), Color3.fromRGB(203, 79, 104)
    style.lineOpacityLeft, style.lineOpacityRight = 1, 1
    style.fillOpacityLeft, style.fillOpacityRight = 0.5, 0.5
    style.spin, style.spinSpeed, style.dirty = false, 1, true
    function style.buildGradient()
        if style.holder then return end
        local holder = Instance.new("Frame")
        holder.Name, holder.AnchorPoint = "OVXFovGradient", Vector2.new(0.5, 0.5)
        holder.BackgroundTransparency, holder.BorderSizePixel, holder.Visible = 1, 0, false
        holder.ZIndex, holder.Parent = 3, Library.UI.ScreenGUI
        local fill = Instance.new("Frame")
        fill.Size, fill.BackgroundColor3, fill.BorderSizePixel = UDim2.fromScale(1, 1), Color3.new(1, 1, 1), 0
        fill.ZIndex, fill.Parent = 3, holder
        local corner = Instance.new("UICorner"); corner.CornerRadius, corner.Parent = UDim.new(1, 0), fill
        local fillGradient = Instance.new("UIGradient"); fillGradient.Parent = fill
        local stroke = Instance.new("UIStroke"); stroke.Color, stroke.Thickness, stroke.Parent = Color3.new(1, 1, 1), 1, fill
        local lineGradient = Instance.new("UIGradient"); lineGradient.Parent = stroke
        style.holder, style.gradientFill, style.fillGradient, style.gradientStroke, style.lineGradient = holder, fill, fillGradient, stroke, lineGradient
        style.dirty = true
    end
    function style.updateGradient(position, radius, visible)
        if not style.gradient then if style.holder then style.holder.Visible = false end; return end
        if not visible then if style.holder then style.holder.Visible = false end; return end
        style.buildGradient()
        style.holder.Position = UDim2.fromOffset(position.X, position.Y)
        style.holder.Size = UDim2.fromOffset(radius * 2, radius * 2)
        style.holder.Visible = true
        style.gradientFill.BackgroundTransparency = style.fill and 0 or 1
        style.gradientStroke.Thickness = targeting.fovThickness or 1
        if style.dirty then
            style.lineGradient.Color = ColorSequence.new(style.lineLeft, style.lineRight)
            style.fillGradient.Color = ColorSequence.new(style.fillLeft, style.fillRight)
            style.lineGradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1 - style.lineOpacityLeft), NumberSequenceKeypoint.new(1, 1 - style.lineOpacityRight)})
            style.fillGradient.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1 - style.fillOpacityLeft), NumberSequenceKeypoint.new(1, 1 - style.fillOpacityRight)})
            style.dirty = false
        end
        local angle = style.spin and (os.clock() * 100 * style.spinSpeed) % 360 or 0
        style.lineGradient.Rotation, style.fillGradient.Rotation = angle, angle
    end
    function style.hide()
        if style.holder then style.holder.Visible = false end
        if style.fillObject then style.fillObject.Visible = false end
        if style.outlineObject then style.outlineObject.Visible = false end
    end
    function style.clear()
        if style.holder then style.holder:Destroy(); style.holder = nil end
        for _, key in ipairs({"fillObject", "outlineObject"}) do
            if style[key] then pcall(function() style[key]:Remove() end); style[key] = nil end
        end
    end
    function style.update(position, radius, visible)
        if not drawingSupported then return end
        style.updateGradient(position, radius, visible)
        if style.fill and visible and not style.gradient and not style.fillObject then style.fillObject = drawing("Circle", {Visible = false, Filled = true, NumSides = 64, ZIndex = 0}) end
        if style.outline and visible and not style.outlineObject then style.outlineObject = drawing("Circle", {Visible = false, Filled = false, NumSides = 64, Thickness = 3, ZIndex = 2}) end
        for _, spec in ipairs({{"fillObject", "fill", "fillColor", "fillOpacity"}, {"outlineObject", "outline", "outlineColor", "outlineOpacity"}}) do
            local object = style[spec[1]]
            if object then
                object.Visible = not not (visible and style[spec[2]] and (spec[1] ~= "fillObject" or not style.gradient))
                if object.Visible then
                    object.Position, object.Radius, object.Color, object.Transparency = position, radius, style[spec[3]], style[spec[4]]
                    if spec[1] == "outlineObject" then object.Thickness = (targeting.fovThickness or 1) + 2 end
                end
            end
        end
    end
    targetingSection:Toggle({Name = "FOV fill", Flag = "aim_fov_fill", Callback = function(v) style.fill = v end})
    targetingSection:Label({Message = "FOV fill color"}):ColorPicker({Flag = "aim_fov_fill_color", Default = style.fillColor, Callback = function(v) style.fillColor = v end})
    targetingSection:Slider({Name = "FOV fill opacity", Flag = "aim_fov_fill_opacity", Min = 0, Max = 100, Default = 15, Ending = "%", Callback = function(v) style.fillOpacity = v / 100 end})
    targetingSection:Toggle({Name = "FOV gradient (Backtrack)", Flag = "aim_fov_gradient", Callback = function(v) style.gradient = v; if not v and style.holder then style.holder.Visible = false end end})
    for _, spec in ipairs({{"FOV line left", "lineLeft"}, {"FOV line right", "lineRight"}, {"FOV fill left", "fillLeft"}, {"FOV fill right", "fillRight"}}) do
        local key = spec[2]
        targetingSection:Label({Message = spec[1] .. " gradient color"}):ColorPicker({Flag = "aim_fov_gradient_" .. key, Default = style[key], Callback = function(v) style[key] = v; style.dirty = true end})
    end
    for _, spec in ipairs({{"Line left", "lineOpacityLeft"}, {"Line right", "lineOpacityRight"}, {"Fill left", "fillOpacityLeft"}, {"Fill right", "fillOpacityRight"}}) do
        local key = spec[2]
        targetingSection:Slider({Name = "FOV " .. spec[1] .. " opacity", Flag = "aim_fov_gradient_" .. key, Min = 0, Max = 100, Default = style[key] * 100, Ending = "%", Callback = function(v) style[key] = v / 100; style.dirty = true end})
    end
    targetingSection:Toggle({Name = "Spin FOV gradients", Flag = "aim_fov_gradient_spin", Callback = function(v) style.spin = v end})
    targetingSection:Slider({Name = "FOV gradient spin speed", Flag = "aim_fov_gradient_speed", Min = -5, Max = 5, Decimal = 0.1, Default = 1, Callback = function(v) style.spinSpeed = v end})
    targetingSection:Toggle({Name = "FOV outline", Flag = "aim_fov_outline", Callback = function(v) style.outline = v end})
    targetingSection:Label({Message = "FOV outline color"}):ColorPicker({Flag = "aim_fov_outline_color", Default = style.outlineColor, Callback = function(v) style.outlineColor = v end})
    targetingSection:Slider({Name = "FOV outline opacity", Flag = "aim_fov_outline_opacity", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) style.outlineOpacity = v / 100 end})
end
-- Backtrack exposes two glow colors and opacities. Drawing circles cannot
-- reproduce its image gradient, so the optional approximation blends rings.
do
    local glow = {gradient = false, inner = Color3.fromRGB(255, 98, 127), outer = Color3.fromRGB(203, 79, 104), innerOpacity = 0.5, outerOpacity = 0.5}
    targeting.glowStyle = glow
    function glow.sample(layer, fallback)
        if not glow.gradient then return fallback, 1 end
        local t = math.clamp((layer - 1) / 9, 0, 1)
        return glow.inner:Lerp(glow.outer, t), glow.innerOpacity + (glow.outerOpacity - glow.innerOpacity) * t
    end
    targetingSection:Toggle({Name = "FOV glow colors", Flag = "aim_fov_glow_gradient", Callback = function(v) glow.gradient = v end})
    targetingSection:Label({Message = "FOV glow inner color"}):ColorPicker({Flag = "aim_fov_glow_inner", Default = glow.inner, Callback = function(v) glow.inner = v end})
    targetingSection:Label({Message = "FOV glow outer color"}):ColorPicker({Flag = "aim_fov_glow_outer", Default = glow.outer, Callback = function(v) glow.outer = v end})
    targetingSection:Slider({Name = "FOV glow inner opacity", Flag = "aim_fov_glow_inner_opacity", Min = 0, Max = 100, Default = 50, Ending = "%", Callback = function(v) glow.innerOpacity = v / 100 end})
    targetingSection:Slider({Name = "FOV glow outer opacity", Flag = "aim_fov_glow_outer_opacity", Min = 0, Max = 100, Default = 50, Ending = "%", Callback = function(v) glow.outerOpacity = v / 100 end})
end
targetingSection:Toggle({Name = "FOV glow", Flag = "aim_fov_glow", Callback = function(v) targeting.fovGlow = v end})
targetingSection:Slider({Name = "FOV glow intensity", Flag = "aim_fov_glow_intensity", Min = 0.1, Max = 10, Decimal = 0.1, Default = 1, Callback = function(v) targeting.glowIntensity = v end})
targetingSection:Toggle({Name = "Use FOV", Flag = "aim_use_fov", Default = true, Callback = function(v) targeting.useFov = v end})
targetingSection:Slider({Name = "FOV line thickness", Flag = "aim_fov_thickness", Min = 1, Max = 5, Default = 1, Callback = function(v) targeting.fovThickness = v end})
targetingSection:Slider({Name = "FOV radius", Flag = "aim_fov", Min = 10, Max = 800, Default = 150, Callback = function(v) targeting.fov = v end})
targetingSection:Toggle({Name = "Visibility check", Flag = "aim_visibility", Default = true, Callback = function(v) targeting.visibility = v end})
targetingSection:Toggle({Name = "Dead check", Flag = "aim_dead_check", Default = true, Callback = function(v) targeting.deadCheck = v end})
targetingSection:Toggle({Name = "Target friendlies", Flag = "aim_target_friendlies", Callback = function(v) state.targetPolicy.targetFriendlies = v end})
targetingSection:Toggle({Name = "Prioritize marked enemies", Flag = "aim_prioritize_enemies", Default = true, Callback = function(v) state.targetPolicy.prioritizeEnemies = v end})
targetingSection:Toggle({Name = "Target players", Flag = "aim_target_players", Default = true, Callback = function(v) targeting.targetPlayers = v end})
targetingSection:Dropdown({Name = "Target sorting", Flag = "aim_target_sorting", Content = {"Screen center", "Mouse", "Distance"}, Default = "Screen center", Callback = function(v) targeting.sorting = v end})
targetingSection:Toggle({Name = "Limit target distance", Flag = "aim_distance_check", Default = true, Callback = function(v) targeting.distanceCheck = v end})
targetingSection:Toggle({Name = "Target NPCs", Flag = "aim_npcs", Callback = function(v) targeting.npcs = v end})
targetingSection:Toggle({Name = "Target MI24V / BTR80", Flag = "aim_vehicles", Callback = function(v) targeting.helicopters = v end})
targetingSection:Toggle({Name = "Prioritize selected player", Flag = "aim_priority", Callback = function(v) targeting.prioritize = v end})
local aimParts = {"Head", "FaceHitBox", "HeadTopHitBox", "UpperTorso", "LowerTorso", "HumanoidRootPart", "LeftFoot", "LeftLowerLeg", "LeftUpperLeg", "LeftHand", "LeftLowerArm", "LeftUpperArm", "RightFoot", "RightLowerLeg", "RightUpperLeg", "RightHand", "RightLowerArm", "RightUpperArm"}
targetingSection:Dropdown({Name = "Aim part", Flag = "aim_part", Content = aimParts, Default = "Head", Callback = function(v) targeting.part = v end})
targetingSection:Toggle({Name = "Use multiple aim parts", Flag = "aim_multi_parts", Callback = function(v) targeting.multiParts = v end})
targetingSection:MultiBox({Name = "Aim parts", Flag = "aim_parts", Content = aimParts, Default = {"Head"}, Callback = function(v) targeting.selectedParts = v end})
targetingSection:Toggle({Name = "Random aim part", Flag = "aim_random_part", Callback = function(v) targeting.randomPart = v end})
-- Backtrack aim assist supports Camera and Mouse methods. Mouse movement is
-- best-effort and never falls back to changing the camera on API failure.
do
    targeting.aimMethod = "Camera"
    function targeting.applyAim(camera, part, dt)
        local factor = math.clamp(dt * targeting.smoothing, 0, 1)
        if targeting.aimMethod == "Mouse" then
            if type(mousemoverel) ~= "function" then return false, "mousemoverel unavailable" end
            local point, visible = camera:WorldToViewportPoint(part.Position)
            if not visible or point.Z <= 0 then return true end
            local cursor = UserInputService:GetMouseLocation()
            local ok, err = pcall(mousemoverel, (point.X - cursor.X) * factor, (point.Y - cursor.Y) * factor)
            return ok, err
        end
        camera.CFrame = camera.CFrame:Lerp(CFrame.new(camera.CFrame.Position, part.Position), factor)
        return true
    end
    targetingSection:Dropdown({Name = "Aim assist method", Flag = "aim_method", Content = {"Camera", "Mouse"}, Default = "Camera", Callback = function(v)
        if v == "Mouse" and type(mousemoverel) ~= "function" then
            warn("[Overtonight] Mouse aim requires mousemoverel")
            targeting.aimMethod = "Camera"
            if Library.Flags.aim_method then Library.Flags.aim_method:Set("Camera") end
            return
        end
        targeting.aimMethod = v
    end})
end
targetingSection:Slider({Name = "Aim speed", Flag = "aim_smoothing", Min = 1, Max = 30, Default = 8, Callback = function(v) targeting.smoothing = v end})
targetingSection:Slider({Name = "Max distance", Flag = "aim_max_distance", Min = 100, Max = 3000, Default = 2500, Callback = function(v) targeting.maxDistance = v end})
targetingSection:Toggle({Name = "Crosshair target status", Flag = "target_status", Callback = function(v) targeting.status = v end})
-- Tomboy's textual visibility/manipulation indicator, independent of the bar.
do
    local status = {enabled = false, size = 16, offset = 20}
    targeting.textStatus = status
    function status.hide() if status.object then status.object.Visible = false end end
    function status.clear() if status.object then pcall(function() status.object:Remove() end); status.object = nil end end
    function status.update(camera, part, isVisible, hasOrigin)
        if not status.enabled or not camera or not part or not part.Parent or not drawingSupported then status.hide(); return end
        if not status.object then status.object = drawing("Text", {Visible = false, Center = true, Outline = true, ZIndex = 4}) end
        local text = status.object
        text.Text = isVisible and "visible" or (hasOrigin and "manipulated" or "hidden")
        text.Color = isVisible and Color3.new(0, 1, 0) or (hasOrigin and Color3.new(1, 1, 0) or Color3.new(1, 0, 0))
        text.Position = camera.ViewportSize / 2 + Vector2.new(0, (targeting.showFov and targeting.useFov and targeting.fov + 5 or status.offset))
        text.Size, text.Visible = status.size, true
    end
    targetingSection:Toggle({Name = "Crosshair status text", Flag = "target_status_text", Callback = function(v) status.enabled = v; if not v then status.hide() end end})
    targetingSection:Slider({Name = "Status text size", Flag = "target_status_text_size", Min = 10, Max = 30, Default = 16, Callback = function(v) status.size = v end})
    targetingSection:Slider({Name = "Status text offset", Flag = "target_status_text_offset", Min = 0, Max = 200, Default = 20, Callback = function(v) status.offset = v end})
end
targetingSection:Slider({Name = "Status width", Flag = "target_status_width", Min = 10, Max = 300, Default = 100, Callback = function(v) targeting.statusWidth = v end})
targetingSection:Slider({Name = "Status height", Flag = "target_status_height", Min = 1, Max = 50, Default = 6, Callback = function(v) targeting.statusHeight = v end})
targetingSection:Slider({Name = "Status offset", Flag = "target_status_offset", Min = -100, Max = 200, Default = 32, Callback = function(v) targeting.statusOffset = v end})
targetingSection:Toggle({Name = "Target info", Flag = "target_info", Callback = function(v) targeting.indicator = v end})
-- Pin.Reta target weapon strip: only replicated item/attachment icons are used.
do
    local strip = {enabled = false, slots = {}, last = -math.huge, character = nil, data = nil}
    targeting.weaponStrip = strip
    function strip.icon(items, name)
        local ref = items and name and items:FindFirstChild(name)
        local properties = ref and ref:FindFirstChild("ItemProperties")
        local value = properties and properties:FindFirstChild("ItemIcon")
        if not value then return "" end
        local ok, image = pcall(function()
            if value:IsA("ImageLabel") or value:IsA("ImageButton") then return value.Image end
            if value:IsA("StringValue") then return value.Value end
        end)
        return ok and type(image) == "string" and image or ""
    end
    function strip.collect(character, data, items)
        local inventory = character and character:FindFirstChild("Inventory")
        if not inventory or #inventory:GetChildren() == 0 then inventory = data and data:FindFirstChild("Inventory") end
        local result = {}
        if not inventory or not items then return result end
        local positions = {Magazine = 1, Sight = 2, Muzzle = 3, Extra = 4}
        for _, item in ipairs(inventory:GetChildren()) do
            if #result >= 3 then break end
            local slot, attachments = item:GetAttribute("Slot"), item:FindFirstChild("Attachments")
            if type(slot) == "string" and not slot:find("Clothing", 1, true) and attachments then
                local weapon = {image = strip.icon(items, item.Name), attachments = {}}
                for _, attachment in ipairs(attachments:GetChildren()) do
                    local index = positions[attachment:GetAttribute("Slot")]
                    if index then weapon.attachments[index] = strip.icon(items, attachment.Name) end
                end
                table.insert(result, weapon)
            end
        end
        return result
    end
    for i = 1, 3 do
        local frame = Instance.new("Frame")
        frame.Size, frame.Position, frame.BorderColor3 = UDim2.fromOffset(50, 50), UDim2.new(0.5, (i - 2) * 55 - 25, 0, -57), Color3.fromRGB(55, 55, 55)
        frame.BackgroundColor3, frame.ZIndex, frame.Visible, frame.Parent = Color3.fromRGB(27, 27, 27), 104, false, targetInfo
        local icon = Instance.new("ImageLabel")
        icon.Size, icon.BackgroundTransparency, icon.ScaleType, icon.ZIndex, icon.Parent = UDim2.fromScale(1, 1), 1, Enum.ScaleType.Fit, 105, frame
        local attachments = {}
        for j = 1, 4 do
            local image = Instance.new("ImageLabel")
            image.Size, image.Position, image.BackgroundColor3 = UDim2.fromOffset(12, 12), UDim2.fromOffset((j - 1) * 12 + 1, 37), Color3.fromRGB(42, 30, 50)
            image.BorderSizePixel, image.ScaleType, image.ZIndex, image.Visible, image.Parent = 0, Enum.ScaleType.Fit, 106, false, frame
            attachments[j] = image
        end
        strip.slots[i] = {frame = frame, icon = icon, attachments = attachments}
    end
    function strip.clear()
        for _, slot in ipairs(strip.slots) do slot.frame.Visible = false end
    end
    function strip.update(character, data, now)
        if not strip.enabled or not character then strip.character, strip.data, strip.last = nil, nil, -math.huge; strip.clear(); return end
        if character == strip.character and data == strip.data and now - strip.last < 0.5 then return end
        strip.character, strip.data, strip.last = character, data, now
        local items = ReplicatedStorage:FindFirstChild("ItemsList")
        local weapons = strip.collect(character, data, items)
        local count = #weapons
        for index, slot in ipairs(strip.slots) do
            local weapon = weapons[index]
            slot.frame.Visible = weapon ~= nil and weapon.image ~= ""
            if weapon then
                slot.frame.Position = UDim2.new(0.5, (index - (count + 1) / 2) * 55 - 25, 0, -57)
                slot.icon.Image = weapon.image
                for j, image in ipairs(slot.attachments) do
                    image.Image = weapon.attachments[j] or ""
                    image.Visible = image.Image ~= ""
                end
            end
        end
    end
    targetingSection:Toggle({Name = "Target weapon icons", Flag = "target_info_weapon_icons", Callback = function(v)
        strip.enabled = v; strip.last = -math.huge; if not v then strip.clear() end
    end})
end
-- Backtrack throttles target-indicator target changes; this optional adaptation
-- keeps health and other data live while limiting switches between valid targets.
do
    local switch = {enabled = false, delay = 0.2, part = nil, last = -math.huge}
    targeting.hudSwitch = switch
    function switch.reset()
        switch.part, switch.last = nil, -math.huge
    end
    function switch.select(candidate, now)
        if not switch.enabled then switch.reset(); return candidate end
        if not candidate or not candidate.Parent then switch.reset(); return nil end
        if not switch.part or not switch.part.Parent then
            switch.part, switch.last = candidate, now
        elseif candidate.Parent == switch.part.Parent then
            switch.part = candidate
        elseif now - switch.last >= switch.delay then
            switch.part, switch.last = candidate, now
        end
        return switch.part
    end
    targetingSection:Toggle({Name = "Limit target panel switching", Flag = "target_info_switch_limit", Callback = function(v) switch.enabled = v; switch.reset() end})
    targetingSection:Slider({Name = "Target panel switch interval", Flag = "target_info_switch_interval", Min = 0.1, Max = 5, Decimal = 0.01, Default = 0.2, Ending = "s", Callback = function(v) switch.delay = v end})
end
-- Pin.Reta exposes target panel background, border, accent and glow colors.
-- Customization remains opt-in to retain the existing Gamesense appearance.
do
    local style = {custom = false, background = Color3.fromRGB(15, 15, 15), border = Color3.fromRGB(45, 45, 45), accent = Color3.fromRGB(120, 110, 180), glow = Color3.fromRGB(120, 110, 180), glowSize = 0}
    targeting.hudStyle = style
    local outline = Instance.new("UIStroke")
    outline.Color, outline.Thickness, outline.Transparency, outline.Parent = style.glow, 1, 1, targetInfo
    function style.apply()
        targetInfo.BackgroundColor3 = style.custom and style.background or Color3.fromRGB(18, 18, 18)
        targetInner.BackgroundColor3 = style.custom and style.background or Color3.fromRGB(27, 27, 27)
        targetInfo.BorderColor3 = style.custom and style.border or Color3.fromRGB(5, 5, 5)
        targetInner.BorderColor3 = style.custom and style.border or Color3.fromRGB(55, 55, 55)
        targetAccent.BackgroundColor3 = style.custom and style.accent or Library.Theme.Default.Accent
        targetTitle.TextColor3 = style.custom and style.accent or Library.Theme.Default.Accent
        outline.Color = style.glow
        outline.Thickness = math.max(1, style.glowSize)
        outline.Transparency = style.custom and style.glowSize > 0 and 0.55 or 1
    end
    targetingSection:Toggle({Name = "Custom target panel colors", Flag = "target_info_style_custom", Callback = function(v) style.custom = v; style.apply() end})
    for _, spec in ipairs({{"Background", "background"}, {"Border", "border"}, {"Accent", "accent"}, {"Glow", "glow"}}) do
        local label, key = spec[1], spec[2]
        targetingSection:Label({Message = "Target panel " .. label .. " color"}):ColorPicker({Flag = "target_info_style_" .. key, Default = style[key], Callback = function(v) style[key] = v; style.apply() end})
    end
    targetingSection:Slider({Name = "Target panel glow", Flag = "target_info_style_glow_size", Min = 0, Max = 10, Decimal = 0.1, Default = 0, Callback = function(v) style.glowSize = v; style.apply() end})
end
-- Pin.Reta's target panel includes replicated K/D and played hours. Avoid its
-- unbounded recursive search by checking the source's known replicated paths.
do
    local stats = {showKd = false, showHours = false, lastScan = -math.huge, lastData = nil, kd = nil, hours = nil}
    targeting.hudStats = stats
    stats.label = targetLabel(8, 108, 232, Color3.fromRGB(205, 205, 205))
    stats.label.Visible = false
    function stats.layout()
        local active = stats.showKd or stats.showHours
        targetInfo.Size = UDim2.fromOffset(250, active and 132 or 110)
        stats.label.Visible = active
    end
    function stats.read(data, now)
        if data == stats.lastData and now - stats.lastScan < 1 then return end
        stats.lastData, stats.lastScan, stats.kd, stats.hours = data, now, nil, nil
        if not data then return end
        local status = data:FindFirstChild("Status")
        local journey = status and status:FindFirstChild("Journey")
        local statistics = (journey and (journey:FindFirstChild("WipeStatistics") or journey:FindFirstChild("Statistics")))
            or data:FindFirstChild("WipeStatistics") or data:FindFirstChild("Statistics")
        local function number(object, ...)
            if not object then return nil end
            for _, key in ipairs({...}) do
                local ok, value = pcall(object.GetAttribute, object, key)
                value = ok and tonumber(value) or nil
                if value and value == value and value >= 0 and value <= 1000000000 then return value end
            end
        end
        local kills, deaths = number(statistics, "Kills", "K_PVP"), number(statistics, "Deaths", "D_PVP")
        if kills and deaths then stats.kd = string.format("%.2f (%d/%d)", kills / math.max(1, deaths), math.floor(kills), math.floor(deaths)) end
        local lifetime = (journey and journey:FindFirstChild("Statistics")) or (status and status:FindFirstChild("Statistics")) or statistics
        local seconds = number(lifetime, "TimePlayed")
        if seconds then stats.hours = math.floor(seconds / 3600) end
    end
    function stats.update(data, now)
        if not stats.showKd and not stats.showHours then return end
        stats.read(data, now)
        local text = {}
        if stats.showKd then table.insert(text, "K/D: " .. (stats.kd or "--")) end
        if stats.showHours then table.insert(text, "Time: " .. (stats.hours and (tostring(stats.hours) .. "h") or "--")) end
        stats.label.Text = table.concat(text, "  |  ")
    end
    targetingSection:Toggle({Name = "Target K/D", Flag = "target_info_kd", Callback = function(v) stats.showKd = v; stats.layout() end})
    targetingSection:Toggle({Name = "Target play time", Flag = "target_info_hours", Callback = function(v) stats.showHours = v; stats.layout() end})
    targetingSection:Label({Message = "Target stats depend on replicated data; unknown values are shown as --."})
end
-- Tomboy's target HUD can show display name and account name together.
do
    local names = {enabled = false}
    targeting.hudNames = names
    function names.title(player, character)
        local username = player and player.Name or character.Name
        local display = player and player.DisplayName
        if names.enabled and type(display) == "string" and display ~= "" and username then
            return display .. " (@" .. username .. ")"
        end
        return username or "Unknown"
    end
    targetingSection:Toggle({Name = "Target display and account name", Flag = "target_info_dual_name", Callback = function(v) names.enabled = v end})
end
do
    local healthStyle = {enabled = false, high = Color3.fromRGB(124, 255, 139), low = Color3.fromRGB(255, 72, 118), animate = false, animateNumber = false, duration = 0.15, easing = "Circular", direction = "InOut"}
    targeting.healthStyle = healthStyle
    function healthStyle.ratio(character, target, now)
        local cache = healthStyle.cache
        if not healthStyle.animate or not cache or cache.character ~= character then
            healthStyle.cache = {character = character, from = target, target = target, start = now}
            return target
        end
        local progress = math.clamp((now - cache.start) / math.max(0.01, healthStyle.duration), 0, 1)
        local eased = TweenService:GetValue(progress, Enum.EasingStyle[healthStyle.easing], Enum.EasingDirection[healthStyle.direction])
        local current = cache.from + (cache.target - cache.from) * eased
        if target ~= cache.target then cache.from, cache.target, cache.start = current, target, now end
        return current
    end
    -- The source interpolates the numeric value linearly even if the bar is
    -- eased. Keep a single interruptible cache instead of spawning tweens.
    function healthStyle.number(character, target, now)
        local cache = healthStyle.numberCache
        if not healthStyle.animate or not healthStyle.animateNumber or not cache or cache.character ~= character then
            healthStyle.numberCache = {character = character, from = target, target = target, start = now}
            return target
        end
        local progress = math.clamp((now - cache.start) / math.max(0.01, healthStyle.duration), 0, 1)
        local current = cache.from + (cache.target - cache.from) * progress
        if target ~= cache.target then cache.from, cache.target, cache.start = current, target, now end
        return current
    end
    function healthStyle.reset()
        healthStyle.cache, healthStyle.numberCache = nil, nil
    end
    targetingSection:Toggle({Name = "Animate target health", Flag = "target_health_animate", Callback = function(v) healthStyle.animate = v; healthStyle.reset() end})
    targetingSection:Toggle({Name = "Animate target health number", Flag = "target_health_number_animate", Callback = function(v) healthStyle.animateNumber = v; healthStyle.numberCache = nil end})
    targetingSection:Slider({Name = "Target health animation time", Flag = "target_health_animation_time", Min = 0.05, Max = 1, Decimal = 0.01, Default = 0.15, Callback = function(v) healthStyle.duration = v end})
    targetingSection:Dropdown({Name = "Target health easing", Flag = "target_health_easing", Content = {"Linear", "Quad", "Sine", "Circular", "Exponential"}, Default = "Circular", Callback = function(v) healthStyle.easing = v end})
    targetingSection:Dropdown({Name = "Target health direction", Flag = "target_health_direction", Content = {"In", "Out", "InOut"}, Default = "InOut", Callback = function(v) healthStyle.direction = v end})
    targetingSection:Toggle({Name = "Target health gradient", Flag = "target_health_gradient", Callback = function(v) healthStyle.enabled = v end})
    targetingSection:Label({Message = "Target health high color"}):ColorPicker({Flag = "target_health_high", Default = healthStyle.high, Callback = function(v) healthStyle.high = v end})
    targetingSection:Label({Message = "Target health low color"}):ColorPicker({Flag = "target_health_low", Default = healthStyle.low, Callback = function(v) healthStyle.low = v end})
end
targetingSection:Toggle({Name = "Target line", Flag = "target_line", Callback = function(v) targeting.line = v end})
-- Backtrack-inspired snapline styling, separate from target acquisition.
do
    local style = {origin = "Screen center", gradient = false, fromColor = Color3.new(1, 1, 1), toColor = Color3.fromRGB(203, 79, 104), opacity = 1, outline = false, outlineColor = Color3.new(0, 0, 0), thickness = 1, segments = {}, renderer = "Drawing", fromOpacity = 1, toOpacity = 1, outlineOpacity = 1, generation = 1}
    targeting.lineStyle = style
    function style.hide()
        if style.outlineObject then style.outlineObject.Visible = false end
        if style.gui then style.gui.frame.Visible = false end
        for _, line in ipairs(style.segments) do line.Visible = false end
    end
    function style.clear()
        style.hide()
        if style.gui then style.gui.frame:Destroy(); style.gui = nil end
        if style.outlineObject then pcall(function() style.outlineObject:Remove() end); style.outlineObject = nil end
        for _, line in ipairs(style.segments) do pcall(function() line:Remove() end) end
        style.segments = {}
    end
    function style.update(line, from, to)
        line.From, line.To, line.Color, line.Thickness, line.Transparency = from, to, style.fromColor, style.thickness, style.opacity
        local guiMode = style.gradient and style.renderer == "UIGradient"
        line.Visible = not style.gradient
        if style.outline and not guiMode and not style.outlineObject then style.outlineObject = drawing("Line", {Visible = false, ZIndex = 1}) end
        if style.outlineObject then
            local outline = style.outlineObject
            outline.Visible = style.outline and not guiMode
            outline.From, outline.To, outline.Color, outline.Thickness, outline.Transparency = from, to, style.outlineColor, style.thickness + 2, style.opacity * style.outlineOpacity
        end
        if guiMode then
            if not style.gui then
                local frame = Instance.new("Frame")
                frame.Name, frame.AnchorPoint, frame.BackgroundColor3 = "OVXSnapline", Vector2.new(0, 0.5), Color3.new(1, 1, 1)
                frame.BorderSizePixel, frame.ZIndex, frame.Parent = 0, 3, Library.UI.ScreenGUI
                local fill = Instance.new("UIGradient"); fill.Parent = frame
                local outline = Instance.new("UIStroke"); outline.Thickness, outline.Parent = 1, frame
                style.gui = {frame = frame, fill = fill, outline = outline, generation = 0}
            end
            local gui, delta = style.gui, to - from
            gui.frame.Position, gui.frame.Size = UDim2.fromOffset(from.X, from.Y), UDim2.fromOffset(delta.Magnitude, style.thickness)
            gui.frame.Rotation, gui.frame.Visible = math.deg(math.atan2(delta.Y, delta.X)), true
            gui.outline.Enabled, gui.outline.Color, gui.outline.Transparency = style.outline, style.outlineColor, 1 - style.opacity * style.outlineOpacity
            if gui.generation ~= style.generation then
                gui.fill.Color = ColorSequence.new(style.fromColor, style.toColor)
                gui.fill.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1 - style.opacity * style.fromOpacity), NumberSequenceKeypoint.new(1, 1 - style.opacity * style.toOpacity)})
                gui.generation = style.generation
            end
        elseif style.gui then style.gui.frame.Visible = false end
        if style.gradient and not guiMode and #style.segments == 0 then for i = 1, 12 do style.segments[i] = drawing("Line", {Visible = false, ZIndex = 2}) end end
        for i, segment in ipairs(style.segments) do
            segment.Visible = style.gradient and not guiMode
            if segment.Visible then
                local a, b = (i - 1) / #style.segments, i / #style.segments
                local t = (a + b) / 2
                segment.From, segment.To = from + (to - from) * a, from + (to - from) * b
                segment.Color, segment.Thickness, segment.Transparency = style.fromColor:Lerp(style.toColor, t), style.thickness, style.opacity * (style.fromOpacity + (style.toOpacity - style.fromOpacity) * t)
            end
        end
    end
    targetingSection:Dropdown({Name = "Target line origin", Flag = "target_line_origin", Content = {"Screen center", "Mouse"}, Default = "Screen center", Callback = function(v) style.origin = v end})
    targetingSection:Toggle({Name = "Target line gradient", Flag = "target_line_gradient", Callback = function(v) style.gradient = v end})
    targetingSection:Dropdown({Name = "Target line gradient renderer", Flag = "target_line_renderer", Content = {"Drawing", "UIGradient"}, Default = "Drawing", Callback = function(v) style.hide(); style.renderer = v end})
    targetingSection:Label({Message = "Target line start color"}):ColorPicker({Flag = "target_line_color", Default = style.fromColor, Callback = function(v) style.fromColor = v; style.generation += 1 end})
    targetingSection:Label({Message = "Target line end color"}):ColorPicker({Flag = "target_line_end_color", Default = style.toColor, Callback = function(v) style.toColor = v; style.generation += 1 end})
    targetingSection:Slider({Name = "Target line opacity", Flag = "target_line_opacity", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) style.opacity = v / 100; style.generation += 1 end})
    for _, spec in ipairs({{"Start", "fromOpacity"}, {"End", "toOpacity"}, {"Outline", "outlineOpacity"}}) do
        local key = spec[2]
        targetingSection:Slider({Name = "Target line " .. spec[1] .. " opacity", Flag = "target_line_" .. key, Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) style[key] = v / 100; style.generation += 1 end})
    end
    targetingSection:Slider({Name = "Target line thickness", Flag = "target_line_thickness", Min = 1, Max = 6, Default = 1, Callback = function(v) style.thickness = v end})
    targetingSection:Toggle({Name = "Target line outline", Flag = "target_line_outline", Callback = function(v) style.outline = v end})
    targetingSection:Label({Message = "Target line outline color"}):ColorPicker({Flag = "target_line_outline_color", Default = style.outlineColor, Callback = function(v) style.outlineColor = v end})
end
targetingSection:Slider({Name = "Target panel transparency", Flag = "target_info_transparency", Min = 0, Max = 90, Default = 0, Ending = "%", Callback = function(v)
    targetInfo.BackgroundTransparency, targetInner.BackgroundTransparency = v / 100, v / 100
end})
targetingSection:Slider({Name = "Target info X", Flag = "target_info_x", Min = 0, Max = 2000, Default = 20, Callback = function(v) targeting.infoX = v end})
targetingSection:Slider({Name = "Target info Y", Flag = "target_info_y", Min = 0, Max = 1200, Default = 350, Callback = function(v) targeting.infoY = v end})
local function visibleTarget(camera, character, part)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local ignored = {camera}
    if Client.Character then table.insert(ignored, Client.Character) end
    local noCollision = Workspace:FindFirstChild("NoCollision")
    if noCollision then table.insert(ignored, noCollision) end
    params.FilterDescendantsInstances, params.IgnoreWater = ignored, true
    local origin = camera.CFrame.Position
    if state.freecamOn and state.freecamVisOriginal and Client.Character then
        local head = Client.Character:FindFirstChild("Head") or Client.Character:FindFirstChild("HumanoidRootPart")
        if head and head:IsA("BasePart") then origin = head.Position end
    end
    local result = Workspace:Raycast(origin, part.Position - origin, params)
    return not result or result.Instance:IsDescendantOf(character)
end
targeting.wallbang = {enabled = false, manager = nil}
local function findAimTarget(camera, infoOnly)
    local center = camera.ViewportSize / 2
    local sortOrigin = targeting.sorting == "Mouse" and UserInputService:GetMouseLocation() or center
    local best, bestDistance, bestPriority = nil, math.huge, math.huge
    local policy = state.targetPolicy
    if policy then policy.refresh(os.clock()) end
    local chosen = targeting.prioritize and playerList:Get() or nil
    -- Backtrack uses HeadTopHitBox while Pin.Reta and Tomboy spell the same
    -- optional hitbox HeadTopHitbox. Prefer the requested spelling, then fall
    -- back only to the other supplied-source spelling.
    local function findTargetPart(character, name)
        local part = character:FindFirstChild(name)
        if part and part:IsA("BasePart") then return part end
        local alternate = name == "HeadTopHitBox" and "HeadTopHitbox" or name == "HeadTopHitbox" and "HeadTopHitBox" or nil
        local fallback = alternate and character:FindFirstChild(alternate)
        if fallback and fallback:IsA("BasePart") then return fallback end
        return nil
    end
    local function consider(character, prioritized, vehicle, priority)
        if not character then return end
        local rank = prioritized and 0 or (priority or 2)
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not vehicle and (not humanoid or (targeting.deadCheck ~= false and humanoid.Health <= 0)) then return end
        local candidates = {}
        if vehicle then
            local part = character:FindFirstChild("CollisionPilot", true) or character:FindFirstChild("Mi24_Prop_M", true)
            if part then table.insert(candidates, part) end
        elseif targeting.multiParts then
            for _, name in ipairs(targeting.selectedParts or {}) do
                local part = findTargetPart(character, name)
                if part then table.insert(candidates, part) end
            end
        elseif targeting.randomPart then
            for _, name in ipairs(aimParts) do
                local part = findTargetPart(character, name)
                if part then table.insert(candidates, part) end
            end
            if #candidates > 0 then candidates = {candidates[math.random(1, #candidates)]} end
        else
            local part = findTargetPart(character, targeting.part)
            if part then table.insert(candidates, part) end
        end
        for _, part in ipairs(candidates) do
            if part:IsA("BasePart") then
                local worldDistance = (part.Position - camera.CFrame.Position).Magnitude
                if targeting.distanceCheck == false or worldDistance <= targeting.maxDistance then
                    local position, onScreen = camera:WorldToViewportPoint(part.Position)
                    if onScreen and position.Z > 0 then
                        local distance = (Vector2.new(position.X, position.Y) - center).Magnitude
                        if (infoOnly or not targeting.useFov or distance <= targeting.fov) and (infoOnly or not targeting.visibility or manipulation.enabled or (targeting.wallbang.enabled and targeting.silent) or visibleTarget(camera, character, part)) then
                            local sortDistance = targeting.sorting == "Distance" and worldDistance or (Vector2.new(position.X, position.Y) - sortOrigin).Magnitude
                            if rank < bestPriority or (rank == bestPriority and sortDistance < bestDistance) then
                                best, bestDistance, bestPriority = part, sortDistance, rank
                            end
                        end
                    end
                end
            end
        end
    end
    if targeting.targetPlayers ~= false then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Client then
                local rank = policy and policy.rank(player) or (not policy and 2)
                if rank then consider(player.Character, chosen ~= nil and player.Name == chosen, false, rank) end
            end
        end
    end
    local zones = (targeting.npcs or targeting.helicopters) and Workspace:FindFirstChild("AiZones")
    if zones then for _, zone in ipairs(zones:GetChildren()) do for _, npc in ipairs(zone:GetChildren()) do
        local vehicle = npc.Name == "MI24V" or npc.Name == "BTR80"
        if (vehicle and targeting.helicopters) or (not vehicle and targeting.npcs) then consider(npc, false, vehicle) end
    end end end
    return best
end
state.createPacketAuto(targetingSection, targeting, manipulation, findAimTarget, visibleTarget)
state.createModuleAuto(targetingSection, targeting, findAimTarget, visibleTarget)
-- Pin.Reta's replicated LastVerifiedPos resolver and hitbox lifting. Only
-- restore a transform if it still matches our last local write, so a new
-- replication update is not overwritten during cleanup.
local resolver = {enabled = false, lift = false, height = 2, roots = setmetatable({}, {__mode = "k"})}
local function restoreResolvedRoots()
    for root, saved in pairs(resolver.roots) do
        pcall(function()
            if root.Parent and (root.Position - saved.applied.Position).Magnitude < 0.05 then root.CFrame = saved.base end
        end)
        resolver.roots[root] = nil
    end
end
targetingSection:Toggle({Name = "Resolve replicated position", Flag = "resolve_desync", Callback = function(v)
    resolver.enabled = v
    if not resolver.enabled and not resolver.lift then restoreResolvedRoots() end
end})
targetingSection:Toggle({Name = "Lift enemy hitboxes", Flag = "lift_hitboxes", Callback = function(v)
    resolver.lift = v
    if not resolver.enabled and not resolver.lift then restoreResolvedRoots() end
end})
targetingSection:Slider({Name = "Hitbox lift height", Flag = "lift_height", Min = 1, Max = 10, Decimal = 0.1, Default = 2, Callback = function(v) resolver.height = v end})
Library:Connection(RunService.RenderStepped, function()
    if not resolver.enabled and not resolver.lift then return end
    local replicated = ReplicatedStorage:FindFirstChild("Players")
    local seen = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Client then
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            if root and root:IsA("BasePart") then
                seen[root] = true
                local current = root.CFrame
                local last = resolver.roots[root]
                local base = current
                if last and (current.Position - last.applied.Position).Magnitude < 0.05 then
                    base = (current - current.Position) + last.base.Position
                end
                local unmodifiedBase = base
                if resolver.enabled and replicated then
                    local data = replicated:FindFirstChild(player.Name)
                    local status = data and data:FindFirstChild("Status")
                    local uac = status and status:FindFirstChild("UAC")
                    local verified = uac and uac:GetAttribute("LastVerifiedPos")
                    if typeof(verified) == "Vector3" then base = (base - base.Position) + verified end
                end
                local applied = resolver.lift and base + Vector3.new(0, resolver.height, 0) or base
                resolver.roots[root] = {base = unmodifiedBase, applied = applied}
                root.CFrame = applied
            end
        end
    end
    for root in pairs(resolver.roots) do if not seen[root] then resolver.roots[root] = nil end end
end, "Pin.Reta replicated position resolver")

-- Backtrack's wallbang changes bullet-module Raycast results only. This is a
-- client-side prediction; the server may still reject an obstructed hit.
do
    local function installWallbangHook()
        local env, key = getgenv(), "__gamesense_delta_wallbang_v1"
        if type(env[key]) == "table" and env[key].installed then return env[key] end
        if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(checkcaller) ~= "function" or type(getnamecallmethod) ~= "function" or type(debug) ~= "table" or type(debug.traceback) ~= "function" then
            return nil, "Wallbang needs namecall hooks and debug.traceback"
        end
        local manager = {enabled = false, target = nil, installed = false}
        local original
        local ok, old = pcall(function()
            return hookmetamethod(game, "__namecall", newcclosure(function(object, ...)
                if manager.enabled and manager.target and not checkcaller() and object == Workspace and getnamecallmethod() == "Raycast" then
                    local origin = select(1, ...)
                    local target = manager.target
                    if typeof(origin) == "Vector3" and target.Parent then
                        local traceOk, trace = pcall(debug.traceback)
                        if traceOk and type(trace) == "string" and trace:find("Bullet", 1, true) then
                            local position = target.Position
                            return {Instance = target, Position = position, Distance = (position - origin).Magnitude, Normal = Vector3.new(1, 0, 0), Material = target.Material}
                        end
                    end
                end
                return original(object, ...)
            end))
        end)
        if not ok or type(old) ~= "function" then return nil, "Could not install wallbang hook: " .. tostring(old) end
        original, manager.installed = old, true
        env[key] = manager
        return manager
    end
    targetingSection:Toggle({Name = "Wallbang", Flag = "aim_wallbang", Callback = function(v)
        if v then
            local manager, err = installWallbangHook()
            if not manager then warn("[gamesense] " .. err); Library.Flags.aim_wallbang:Set(false); return end
            targeting.wallbang.manager = manager
        end
        targeting.wallbang.enabled = v
        if targeting.wallbang.manager then targeting.wallbang.manager.enabled = v; if not v then targeting.wallbang.manager.target = nil end end
    end})
    targetingSection:Label({Message = "Wallbang requires silent aim; server dependent"})
end

-- Opt-in CreateBullet hook derived from Pin.Reta.  A single persistent hook is
-- reused after reload; it becomes inert on disable/unload, avoiding hook-chain damage.
local bulletHookKey = "__gamesense_delta_bullet_hook_v5"
local bulletHook
local function installBulletHook()
    local env = getgenv()
    if type(env[bulletHookKey]) == "table" and env[bulletHookKey].installed then return env[bulletHookKey] end
    for _, legacyKey in ipairs({"__gamesense_delta_bullet_hook_v2", "__gamesense_delta_bullet_hook_v3", "__gamesense_delta_bullet_hook_v4"}) do
        local legacy = env[legacyKey]
        if type(legacy) == "table" then legacy.enabled, legacy.doubleTap, legacy.target, legacy.origin, legacy.onBullet = false, false, nil, nil, nil end
    end
    if type(hookfunction) ~= "function" or type(newcclosure) ~= "function" then return nil, "hookfunction/newcclosure unavailable" end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local fps = modules and modules:FindFirstChild("FPS")
    local module = fps and fps:FindFirstChild("Bullet")
    if not module then return nil, "Project Delta bullet module not found" end
    local ok, framework = pcall(require, module)
    if not ok or type(framework) ~= "table" or type(framework.CreateBullet) ~= "function" then return nil, "Project Delta CreateBullet unavailable" end
    local manager = {enabled = false, target = nil, hitChance = 100, installed = false}
    local original
    local success, old = pcall(function()
        return hookfunction(framework.CreateBullet, newcclosure(function(self, ...)
            local args = table.pack(...)
            local target = manager.enabled and manager.target
            local aimPart, loadedAmmo
            local ammoTypes = ReplicatedStorage:FindFirstChild("AmmoTypes")
            if target or manager.onBullet or manager.doubleTap then
                for i = 1, args.n do
                    local value = args[i]
                    if typeof(value) == "Instance" and value.Name == "AimPart" and value:IsA("BasePart") then aimPart = value end
                    if type(value) == "string" and ammoTypes and ammoTypes:FindFirstChild(value) then loadedAmmo = true end
                end
            end
            local redirect = target and target.Parent and math.random(1, 100) <= manager.hitChance
            if aimPart and loadedAmmo and manager.onBullet then pcall(manager.onBullet, aimPart, redirect and target or nil, redirect and manager.origin or nil) end
            if redirect then
                if aimPart and loadedAmmo then
                    local oldCFrame = aimPart.CFrame
                    local redirected = pcall(function()
                        local origin = manager.origin or aimPart.Position
                        if manager.origin and (manager.aimOriginMode == "V1" or manager.aimOriginMode == "V3" or manager.aimOriginMode == "Tomboy") then
                            aimPart.CFrame = CFrame.new(aimPart.Position, aimPart.Position + (target.Position - origin))
                        else
                            aimPart.CFrame = CFrame.new(origin, target.Position)
                        end
                    end)
                    if redirected then
                        if manager.doubleTap then pcall(original, self, table.unpack(args, 1, args.n)) end
                        local result = table.pack(pcall(original, self, table.unpack(args, 1, args.n)))
                        pcall(function() aimPart.CFrame = oldCFrame end)
                        if not result[1] then error(result[2], 0) end
                        return table.unpack(result, 2, result.n)
                    end
                end
            end
            if manager.doubleTap and aimPart and loadedAmmo then pcall(original, self, table.unpack(args, 1, args.n)) end
            return original(self, table.unpack(args, 1, args.n))
        end))
    end)
    if not success or type(old) ~= "function" then return nil, "Failed to hook CreateBullet: " .. tostring(old) end
    original = old
    manager.installed = true
    env[bulletHookKey] = manager
    return manager
end
-- Pin.Reta instant-hit timestamp adjustment for the FireProjectile RPC.
-- This is server-dependent; it does not guarantee a registered hit.
local instantHitHook
local instantHitState = false
local function installInstantHitHook()
    local env, key = getgenv(), "__gamesense_delta_instant_hit_v2"
    if type(env[key]) == "table" and env[key].installed then return env[key] end
    if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(getnamecallmethod) ~= "function" or type(checkcaller) ~= "function" or type(setnamecallmethod) ~= "function" then
        return nil, "Instant hit requires namecall hook APIs"
    end
    local manager = {enabled = false, instant = false, target = nil, origin = nil, onFire = nil, remotes = ReplicatedStorage:FindFirstChild("Remotes"), installed = false}
    local original
    local ok, old = pcall(function()
        return hookmetamethod(game, "__namecall", newcclosure(function(object, ...)
            local method = getnamecallmethod()
            if manager.enabled and not checkcaller() and method == "InvokeServer" and typeof(object) == "Instance" and object.Name == "FireProjectile" and object.Parent == manager.remotes and manager.remotes ~= nil then
                local args = table.pack(...)
                pcall(function()
                    local target, camera = manager.target, Workspace.CurrentCamera
                    if target and target.Parent and camera then
                        local origin = manager.origin or camera.CFrame.Position
                        if manager.origin then
                            local direction = target.Position - origin
                            if direction.Magnitude > 0 then args[1] = direction.Unit end
                            if manager.onFire then manager.onFire() end
                        end
                        if manager.instant and type(args[3]) == "number" then args[3] = tick() - (target.Position - origin).Magnitude / 1000 end
                    end
                end)
                setnamecallmethod(method)
                return original(object, table.unpack(args, 1, args.n))
            end
            return original(object, ...)
        end))
    end)
    if not ok or type(old) ~= "function" then return nil, "Could not install instant-hit hook: " .. tostring(old) end
    original, manager.installed = old, true
    env[key] = manager
    return manager
end
targetingSection:Toggle({Name = "Instant hit", Flag = "instant_hit", Callback = function(v)
    if v then
        local manager, err = installInstantHitHook()
        if not manager then warn("[gamesense] " .. err); Library.Flags.instant_hit:Set(false); return end
        instantHitHook = manager
    end
    instantHitState = v
    if instantHitHook then
        instantHitHook.instant, instantHitHook.enabled = v, v or manipulation.enabled
        if not instantHitHook.enabled then instantHitHook.target = nil end
    end
end})
targetingSection:Toggle({Name = "Manipulation", Flag = "aim_manipulation", Callback = function(v)
    if v then
        local position, positionError = installPositionHook()
        local manager, hookError = installInstantHitHook()
        if not position or not manager then
            warn("[gamesense] manipulation: " .. tostring(positionError or hookError)); Library.Flags.aim_manipulation:Set(false); return
        end
        positionHook, instantHitHook = position, manager
        manager.onFire = function() manipulation.fireTime = os.clock() end
    end
    manipulation.enabled, manipulation.origin, manipulation.lastTarget, manipulation.cursor = v, nil, nil, 1
    if not v and bulletHook then bulletHook.origin = nil end
    if instantHitHook then
        instantHitHook.enabled = v or instantHitState
        if not v then instantHitHook.origin, instantHitHook.onFire = nil, nil end
    end
    if not v and not state.aaEnabled and not state.fakeLag and not state.transformSpoof.position and not state.transformSpoof.rotation then stopDesync() end
end})
targetingSection:Label({Message = "Manipulation requires silent aim"})
-- The active feature version owns both method and fixed search distance.
function manipulation.selectVersion(version)
    local nextVersion = ({V1="V1", V2="V2", V3="V3"})[version] or "V3"
    local distance = ({V1=5, V2=15, V3=50})[nextVersion]
    if manipulation.method == nextVersion and manipulation.versionApplied and manipulation.distance == distance then return end
    manipulation.method, manipulation.distance = nextVersion, distance
    manipulation.origin, manipulation.lastTarget, manipulation.cursor, manipulation.lastScan = nil, nil, 1, 0
    manipulation.versionApplied = true
    if bulletHook then bulletHook.origin, bulletHook.aimOriginMode = nil, nextVersion end
    if instantHitHook then instantHitHook.origin = nil end
end
Library.OVXApplyManipulationVersion = manipulation.selectVersion
targetingSection:Label({Message = "Manipulation follows version: V1 5, V2 15, V3 50 studs. Requires silent aim."})
targetingSection:Toggle({Name = "Trigger on manipulated target", Flag = "trigger_manipulation", Callback = function(v) manipulation.trigger = v end})
-- Tomboy's wider, target-sorted offset search with cached-origin validation.
-- Work is bounded per scan and resumes on the next scan at longer ranges.
local function findManipulatedOrigin(camera, part, cached)
    if not part or not part.Parent then manipulation.cursor = 1; return nil end
    local params = RaycastParams.new()
    params.FilterType, params.IgnoreWater = Enum.RaycastFilterType.Exclude, true
    local excluded = {camera}
    if Client.Character then table.insert(excluded, Client.Character) end
    local noCollision = Workspace:FindFirstChild("NoCollision")
    if noCollision then table.insert(excluded, noCollision) end
    params.FilterDescendantsInstances = excluded
    local base, target = camera.CFrame.Position, part.Position
    local direction = target - base
    if direction.Magnitude < 0.001 then manipulation.cursor = 1; return nil end
    local function clearToTarget(origin)
        local hit = Workspace:Raycast(origin, target - origin, params)
        return not hit or (hit.Instance and hit.Instance:IsDescendantOf(part.Parent))
    end
    if clearToTarget(base) then manipulation.cursor = 1; return nil end
    local maxDistance = math.clamp(math.floor(manipulation.distance), 5, manipulation.method == "V2" and 15 or 50)
    if cached then
        local offset = cached - base
        local cacheLimit = maxDistance
        if offset.Magnitude <= cacheLimit and (target - cached).Magnitude < 600 and not Workspace:Raycast(base, offset, params) and clearToTarget(cached) then
            manipulation.cursor = 1
            return cached
        end
    end
    local right, up, toward = camera.CFrame.RightVector, camera.CFrame.UpVector, direction.Unit
    local directions = {}
    for _, candidate in ipairs({right, -right, up, -up, right + up, -right + up, right - up, -right - up, right + toward, -right + toward}) do
        if candidate.Magnitude > 0.001 then table.insert(directions, candidate.Unit) end
    end
    table.sort(directions, function(a, b) return a:Dot(toward) > b:Dot(toward) end)
    local total = #directions * maxDistance
    local first = math.clamp(manipulation.cursor or 1, 1, math.max(total, 1))
    for index = first, math.min(total, first + 99) do
        local distance = math.floor((index - 1) / #directions) + 1
        local dir = directions[(index - 1) % #directions + 1]
        local offset = dir * distance
        if not Workspace:Raycast(base, offset, params) then
            local origin = base + offset
            if clearToTarget(origin) then
                -- Keep Tomboy's buffer probe inside the version's fixed range.
                local buffer = math.min(maxDistance, distance + 1.5)
                local bufferedOffset = dir * buffer
                local buffered = base + bufferedOffset
                manipulation.cursor = 1
                if buffer > distance and not Workspace:Raycast(base, bufferedOffset, params) and clearToTarget(buffered) then return buffered end
                return origin
            end
        end
    end
    manipulation.cursor = first + 100 > total and 1 or first + 100
    return nil
end

local triggerHeld, tpRequestFire = false, false
local function releaseTrigger()
    if triggerHeld then
        triggerHeld = false
        if type(mouse1release) == "function" then pcall(mouse1release) end
    end
end
weaponMods:Toggle({Name = "Double tap", Flag = "gun_double_tap", Callback = function(v)
    if v then
        local manager, err = installBulletHook()
        if not manager then warn("[gamesense] " .. err); Library.Flags.gun_double_tap:Set(false); return end
        bulletHook = manager
    end
    if bulletHook then bulletHook.doubleTap = v end
end})
weaponMods:Label({Message = "Duplicates local CreateBullet calls; server acceptance is unknown"})
targetingSection:Toggle({Name = "Silent aim", Flag = "silent_aim", Callback = function(v)
    if v then
        local manager, err = installBulletHook()
        if not manager then warn("[gamesense] " .. err); Library.Flags.silent_aim:Set(false); return end
        bulletHook = manager
    end
    targeting.silent = v
    if bulletHook then bulletHook.enabled = v; if not v then bulletHook.target = nil end end
end})
targetingSection:Slider({Name = "Silent aim hit chance", Flag = "silent_chance", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) targeting.hitChance = v end})
-- Pin.Reta tracer styles, rendered locally from the shot's chosen origin.
-- These show the intended client path, not server-confirmed ballistics.
local tracer = {enabled = false, packetEnabled = false, thickness = 0.5, lifetime = 1, color = Color3.new(1, 1, 1), color2 = Color3.fromRGB(153, 196, 39), style = "Tracer 1", active = {}, texture = "Neon", textureSpeed = 1, curve1 = 0, curve2 = 0, randomCurve = false, segments = 10, opacity1 = 1, opacity2 = 1, holdFade = false, fading = {}}
local function clearTracers()
    for _, object in ipairs(tracer.active) do pcall(function() object:Destroy() end) end
    table.clear(tracer.active)
    table.clear(tracer.fading)
end
-- Backtrack holds a beam for its lifetime, then fades it instead of shrinking it.
function tracer.updateFades(now)
    for folder, fade in pairs(tracer.fading) do
        local progress = math.clamp((now - fade.start) / 0.2, 0, 1)
        if progress > 0 then
            local a = fade.alpha1 + (1 - fade.alpha1) * progress
            local b = fade.alpha2 + (1 - fade.alpha2) * progress
            pcall(function() fade.beam.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, b)}) end)
        end
        if progress >= 1 then tracer.fading[folder] = nil end
    end
end
local function emitTracer(aimPart, target, manipulatedOrigin, packetShot)
    if not tracer.enabled and not (packetShot and tracer.packetEnabled) then return end
    local origin = manipulatedOrigin or aimPart.Position
    local endpoint = target and target.Position or (origin + aimPart.CFrame.LookVector * 1000)
    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "GamesenseTracer", Workspace
    local function anchor(position)
        local part = Instance.new("Part")
        part.Size, part.Transparency, part.Anchored = Vector3.new(0.05, 0.05, 0.05), 1, true
        part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
        part.CFrame, part.Parent = tracer.style == "Backtrack" and (endpoint - origin).Magnitude > 0.001 and CFrame.new(position, position + (endpoint - origin)) or CFrame.new(position), folder
        local attachment = Instance.new("Attachment"); attachment.Parent = part
        if tracer.style == "Backtrack" then attachment.CFrame = CFrame.Angles(0, math.pi / 2, 0) end
        return attachment
    end
    local from, to = anchor(origin), anchor(endpoint)
    local function makeBeam(width, color)
        local beam = Instance.new("Beam")
        beam.Attachment0, beam.Attachment1 = from, to
        beam.Color, beam.Width0, beam.Width1 = color, width, width
        beam.FaceCamera, beam.LightEmission, beam.LightInfluence, beam.Parent = true, 1, 0, folder
        return beam
    end
    local color = ColorSequence.new(tracer.color)
    local beam = makeBeam(tracer.thickness * (tracer.style == "Beam" and 2 or 1), color)
    local beams = {beam}
    if tracer.style == "Beam" then
        beam.Texture, beam.TextureLength, beam.TextureSpeed, beam.TextureMode = "rbxassetid://446111271", 14, 12, Enum.TextureMode.Wrap
    elseif tracer.style == "Tracer 2" then
        beam.Color = ColorSequence.new(tracer.color, tracer.color2)
        table.insert(beams, makeBeam(tracer.thickness * 2, ColorSequence.new(tracer.color2)))
    elseif tracer.style == "Backtrack" then
        local textures = {DNA = "rbxassetid://119094363918228", Energy = "rbxassetid://6091329339", Laser = "rbxassetid://7136858729", Lightning = "rbxassetid://7151778302", Neon = "rbxassetid://2950987173", Pulsing = "rbxassetid://5889875399"}
        beam.Color = ColorSequence.new(tracer.color, tracer.color2)
        beam.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1 - tracer.opacity1), NumberSequenceKeypoint.new(1, 1 - tracer.opacity2)})
        beam.Texture, beam.TextureSpeed, beam.TextureMode = textures[tracer.texture] or textures.Neon, tracer.textureSpeed, Enum.TextureMode.Wrap
        local function curve(value) return tracer.randomCurve and (math.random(0, 1) == 0 and -math.abs(value) or math.abs(value)) or value end
        beam.CurveSize0, beam.CurveSize1, beam.Segments = curve(tracer.curve1), curve(tracer.curve2), tracer.segments
    end
    if #tracer.active >= 100 then
        local old = table.remove(tracer.active, 1)
        tracer.fading[old] = nil
        pcall(function() old:Destroy() end)
    end
    table.insert(tracer.active, folder)
    local holdFade = tracer.style == "Backtrack" and tracer.holdFade
    local duration = tracer.lifetime + (holdFade and 0.2 or 0)
    if holdFade then
        tracer.fading[folder] = {beam = beam, start = os.clock() + tracer.lifetime, alpha1 = 1 - tracer.opacity1, alpha2 = 1 - tracer.opacity2}
    else
        for _, effect in ipairs(beams) do
            TweenService:Create(effect, TweenInfo.new(tracer.lifetime, Enum.EasingStyle.Linear), {Width0 = 0, Width1 = 0}):Play()
        end
    end
    Debris:AddItem(folder, duration)
    task.delay(duration, function()
        tracer.fading[folder] = nil
        local index = table.find(tracer.active, folder)
        if index then table.remove(tracer.active, index) end
    end)
end
-- Tomboy's packet path renders a local tracer after its inflict request.
Library:Connection(RunService.Heartbeat, function() if next(tracer.fading) then tracer.updateFades(os.clock()) end end, "tracer fade")
-- It does not prove the server registered damage and never replaces the remote.
if state.packetAuto then
    state.packetAuto.onShot = function(target, origin)
        if tracer.packetEnabled then pcall(emitTracer, nil, target, origin, true) end
    end
end
targetingSection:Toggle({Name = "Packet shot tracer", Flag = "packet_tracer", Callback = function(v) tracer.packetEnabled = v end})
targetingSection:Label({Message = "Packet tracer shows the requested path, not confirmed damage."})
-- Backtrack's predicted impact is a client-selected target point, not a hit.
;(function()
    local impact = {enabled = false, material = "ForceField", color = Color3.fromRGB(255, 98, 127), opacity = 1, lifetime = 1.5, active = {}}
    state.shotImpact = impact
    function impact.clear()
        for _, object in ipairs(impact.active) do pcall(function() object:Destroy() end) end
        table.clear(impact.active)
    end
    function impact.emit(target)
        if not impact.enabled or not target or not target.Parent then return end
        local marker = Instance.new("Part")
        marker.Name, marker.Size, marker.Position = "OvertonightPredictedImpact", Vector3.new(0.5, 0.5, 0.5), target.Position
        marker.Anchored, marker.CanCollide, marker.CanTouch, marker.CanQuery = true, false, false, false
        marker.Material, marker.Color, marker.Transparency = Enum.Material[impact.material] or Enum.Material.ForceField, impact.color, 1 - impact.opacity
        marker.Parent = Workspace
        if #impact.active >= 100 then pcall(function() table.remove(impact.active, 1):Destroy() end) end
        table.insert(impact.active, marker)
        Debris:AddItem(marker, impact.lifetime)
        task.delay(impact.lifetime, function()
            local index = table.find(impact.active, marker)
            if index then table.remove(impact.active, index) end
        end)
    end
    function impact.dispatch(aimPart, target, origin)
        -- Isolate visual errors from each other and the weapon hook.
        if tracer.enabled then pcall(emitTracer, aimPart, target, origin) end
        if impact.enabled then pcall(impact.emit, target) end
    end
    function impact.sync()
        if bulletHook then bulletHook.onBullet = (tracer.enabled or impact.enabled) and impact.dispatch or nil end
    end
    targetingSection:Toggle({Name = "Predicted shot impact", Flag = "shot_impact", Callback = function(v)
        if v then
            local manager, err = installBulletHook()
            if not manager then warn("[gamesense] " .. tostring(err)); Library.Flags.shot_impact:Set(false); return end
            bulletHook = manager
        end
        impact.enabled = v
        impact.sync()
        if not v then impact.clear() end
    end})
    targetingSection:Label({Message = "Predicted target point only; not a confirmed hit"})
    targetingSection:Dropdown({Name = "Shot impact material", Flag = "shot_impact_material", Content = {"ForceField", "Glass", "Neon", "SmoothPlastic"}, Default = "ForceField", Callback = function(v) impact.material = v end})
    targetingSection:Label({Message = "Shot impact color"}):ColorPicker({Flag = "shot_impact_color", Default = impact.color, Callback = function(v) impact.color = v end})
    targetingSection:Slider({Name = "Shot impact opacity", Flag = "shot_impact_opacity", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) impact.opacity = v / 100 end})
    targetingSection:Slider({Name = "Shot impact lifetime", Flag = "shot_impact_lifetime", Min = 0.1, Max = 10, Decimal = 0.1, Default = 1.5, Callback = function(v) impact.lifetime = v end})
end)()
targetingSection:Toggle({Name = "Bullet tracer", Flag = "bullet_tracer", Callback = function(v)
    if v then
        local manager, err = installBulletHook()
        if not manager then warn("[gamesense] " .. err); Library.Flags.bullet_tracer:Set(false); return end
        bulletHook = manager
    end
    tracer.enabled = v
    state.shotImpact.sync()
    if not v then clearTracers() end
end})
targetingSection:Dropdown({Name = "Tracer style", Flag = "tracer_style", Content = {"Tracer 1", "Tracer 2", "Beam", "Backtrack"}, Default = "Tracer 1", Callback = function(v) tracer.style = v end})
targetingSection:Dropdown({Name = "Backtrack tracer texture", Flag = "tracer_texture", Content = {"DNA", "Energy", "Laser", "Lightning", "Neon", "Pulsing"}, Default = "Neon", Callback = function(v) tracer.texture = v end})
targetingSection:Slider({Name = "Tracer texture speed", Flag = "tracer_texture_speed", Min = 0.1, Max = 5, Decimal = 0.1, Default = 1, Callback = function(v) tracer.textureSpeed = v end})
targetingSection:Toggle({Name = "Randomize tracer curves", Flag = "tracer_random_curve", Callback = function(v) tracer.randomCurve = v end})
targetingSection:Slider({Name = "Tracer near curve", Flag = "tracer_curve1", Min = -20, Max = 20, Decimal = 0.1, Default = 0, Callback = function(v) tracer.curve1 = v end})
targetingSection:Slider({Name = "Tracer far curve", Flag = "tracer_curve2", Min = -20, Max = 20, Decimal = 0.1, Default = 0, Callback = function(v) tracer.curve2 = v end})
targetingSection:Slider({Name = "Tracer curve segments", Flag = "tracer_segments", Min = 1, Max = 75, Default = 10, Callback = function(v) tracer.segments = math.floor(v) end})
targetingSection:Slider({Name = "Tracer start opacity", Flag = "tracer_opacity1", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) tracer.opacity1 = v / 100 end})
targetingSection:Slider({Name = "Tracer end opacity", Flag = "tracer_opacity2", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) tracer.opacity2 = v / 100 end})
targetingSection:Label({Message = "Tracer second color"}):ColorPicker({Flag = "tracer_color2", Default = tracer.color2, Callback = function(v) tracer.color2 = v end})
targetingSection:Label({Message = "Tracer color"}):ColorPicker({Flag = "tracer_color", Default = tracer.color, Callback = function(v) tracer.color = v end})
targetingSection:Slider({Name = "Tracer thickness", Flag = "tracer_thickness", Min = 0.1, Max = 10, Decimal = 0.1, Default = 0.5, Callback = function(v) tracer.thickness = v end})
targetingSection:Slider({Name = "Tracer lifetime", Flag = "tracer_lifetime", Min = 0.1, Max = 10, Decimal = 0.1, Default = 1, Callback = function(v) tracer.lifetime = v end})
targetingSection:Toggle({Name = "Backtrack tracer hold and fade", Flag = "tracer_hold_fade", Callback = function(v) tracer.holdFade = v end})
-- Backtrack auto-shoot uses a delay, scan interval and short mouse pulse.
-- Share the existing trigger ownership so disabling never leaves a held click.
do
    local auto = {enabled = false, delay = 0.01, interval = 0.2, last = -math.huge, target = nil, ready = nil, untilTime = nil}
    targeting.autoShoot = auto
    function auto.reset()
        auto.target, auto.ready, auto.untilTime = nil, nil, nil
    end
    function auto.update(now, part, allowed)
        if not auto.enabled or not allowed or not part then auto.reset(); return false end
        if auto.target ~= part then auto.target, auto.ready, auto.untilTime = part, now + auto.delay, nil end
        if auto.untilTime then
            if now < auto.untilTime then return true end
            auto.untilTime = nil
            return false
        end
        if now >= auto.ready and now - auto.last >= math.max(auto.interval, 0.05) then
            auto.last, auto.untilTime = now, now + 0.05
            return true
        end
        return false
    end
    targetingSection:Toggle({Name = "Auto shoot", Flag = "auto_shoot", Callback = function(v)
        if v and (type(mouse1press) ~= "function" or type(mouse1release) ~= "function") then
            warn("[gamesense] Auto shoot requires mouse1press and mouse1release"); Library.Flags.auto_shoot:Set(false); return
        end
        auto.enabled = v
        if not v then auto.reset(); if not targeting.trigger and not tpRequestFire then releaseTrigger() end end
    end})
    targetingSection:Slider({Name = "Auto shoot delay", Flag = "auto_shoot_delay", Min = 0, Max = 1, Decimal = 0.01, Default = 0.01, Callback = function(v) auto.delay = v end})
    targetingSection:Slider({Name = "Auto shoot interval", Flag = "auto_shoot_interval", Min = 0.01, Max = 1, Decimal = 0.01, Default = 0.2, Callback = function(v) auto.interval = v end})
    targetingSection:Label({Message = "Requires silent aim and visible target; sends mouse input"})
end
targetingSection:Toggle({Name = "Triggerbot (visible targets)", Flag = "triggerbot", Callback = function(v)
    if v and (type(mouse1press) ~= "function" or type(mouse1release) ~= "function") then
        warn("[gamesense] Triggerbot requires mouse1press and mouse1release")
        Library.Flags.triggerbot:Set(false); return
    end
    targeting.trigger = v
    if not v then releaseTrigger() end
end})
Library:Connection(RunService.RenderStepped, function(dt)
    local camera = Workspace.CurrentCamera
    if not camera then
        if targetCircle then targetCircle.Visible = false end
        if targeting.fovStyle then targeting.fovStyle.hide() end
        if targetLine then targetLine.Visible = false end
        if statusBg then statusBg.Visible, statusFill.Visible = false, false end
        if targeting.textStatus then targeting.textStatus.hide() end
        for _, circle in ipairs(fovGlow) do circle.Visible = false end
        if targetInfo then targetInfo.Visible = false end
        if bulletHook then bulletHook.target, bulletHook.origin = nil, nil end
        if instantHitHook then instantHitHook.target = nil end
        if targeting.wallbang.manager then targeting.wallbang.manager.target = nil end
        targeting.currentTarget = nil
        if targeting.autoShoot then targeting.autoShoot.reset() end
        releaseTrigger(); return
    end
    if targetCircle then
        targetCircle.Visible = targeting.showFov and not targeting.fovStyle.gradient
        targetCircle.Thickness = targeting.fovThickness or 1
        targetCircle.Position, targetCircle.Radius, targetCircle.Color = camera.ViewportSize / 2, targeting.fov, targeting.fovColor
        targeting.fovStyle.update(targetCircle.Position, targetCircle.Radius, targeting.showFov)
        if targeting.showFov and targeting.useFov and targeting.fovGlow then
            for i, circle in ipairs(fovGlow) do
                local layer = ((i - 1) % 10) + 1
                local radiusOffset = layer * targeting.glowIntensity * 0.5
                circle.Position, circle.Radius = camera.ViewportSize / 2, math.max(0, targeting.fov + (i <= 10 and radiusOffset or -radiusOffset))
                local glowColor, glowOpacity = targeting.glowStyle.sample(layer, targeting.fovColor)
                circle.Color, circle.Transparency, circle.Thickness = glowColor, math.max(0, 0.2 - layer * 0.02) * glowOpacity, 1 + targeting.glowIntensity * 0.5
                circle.Visible = true
            end
        else
            for _, circle in ipairs(fovGlow) do if circle.Visible then circle.Visible = false end end
        end
    end
    local focused = UserInputService:GetFocusedTextBox() ~= nil
    local cameraAim = targeting.enabled and not focused and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    local part = (cameraAim or targeting.silent or targeting.trigger or targeting.indicator or targeting.line or targeting.status or targeting.textStatus.enabled or instantHitState or (state.peek and state.peek.target) or (state.packetAuto and state.packetAuto.enabled and manipulation.enabled) or (state.moduleAuto and state.moduleAuto.enabled and manipulation.enabled)) and findAimTarget(camera) or nil
    targeting.currentTarget = part
    if bulletHook then bulletHook.target, bulletHook.hitChance = part, targeting.hitChance end
    if targeting.wallbang.manager then targeting.wallbang.manager.target = targeting.silent and part or nil end
    if manipulation.enabled and (part ~= manipulation.lastTarget or os.clock() - manipulation.lastScan >= 0.15) then
        local cached = manipulation.lastTarget == part and manipulation.origin or nil
        if manipulation.lastTarget ~= part then manipulation.cursor = 1 end
        manipulation.lastTarget, manipulation.lastScan = part, os.clock()
        manipulation.origin = part and findManipulatedOrigin(camera, part, cached) or nil
    end
    local usableOrigin = manipulation.usable(part, os.clock()) and manipulation.origin or nil
    -- The two status displays share one ray before camera aim runs. Shooting
    -- checks remain independent because camera position can change later.
    local frameVisibility
    local function frameVisible()
        if frameVisibility == nil then frameVisibility = not not (part and part.Parent and visibleTarget(camera, part.Parent, part)) end
        return frameVisibility
    end
    if statusBg then
        local showStatus = targeting.status and part ~= nil
        statusBg.Visible, statusFill.Visible = showStatus, showStatus
        if showStatus then
            local barPos = camera.ViewportSize / 2 + Vector2.new(-targeting.statusWidth / 2, 26 + targeting.statusOffset)
            statusBg.Position, statusBg.Size = barPos - Vector2.new(1, 1), Vector2.new(targeting.statusWidth + 2, targeting.statusHeight + 2)
            statusFill.Position, statusFill.Size = barPos, Vector2.new(targeting.statusWidth, targeting.statusHeight)
            statusFill.Color = frameVisible() and Color3.new(0, 1, 0) or (usableOrigin and Color3.new(1, 1, 0) or Color3.new(0, 0, 0))
        end
    end
    if targeting.textStatus.enabled then
        local isVisible = frameVisible()
        targeting.textStatus.update(camera, part, isVisible, usableOrigin ~= nil)
    else targeting.textStatus.hide() end
    if bulletHook then bulletHook.origin = targeting.silent and usableOrigin or nil; bulletHook.aimOriginMode = manipulation.method end
    if instantHitHook then
        instantHitHook.target = targeting.silent and part or nil
        instantHitHook.origin = targeting.silent and usableOrigin or nil
        if not instantHitHook.remotes then instantHitHook.remotes = ReplicatedStorage:FindFirstChild("Remotes") end
    end
    if cameraAim and part and Library.UI.Faded then
        local ok, err = targeting.applyAim(camera, part, dt)
        if not ok then
            warn("[Overtonight] Aim assist: " .. tostring(err))
            Library.Flags.aim_enabled:Set(false)
        end
    end
    local manualShoot = not focused and (tpRequestFire or (targeting.trigger and part and part.Parent and (visibleTarget(camera, part.Parent, part) or (manipulation.trigger and usableOrigin ~= nil))))
    local auto = targeting.autoShoot
    local autoAllowed = auto.enabled and targeting.silent and not focused and Library.UI.Faded and not manualShoot and part and part.Parent and visibleTarget(camera, part.Parent, part)
    local autoShoot = auto.update(os.clock(), part, autoAllowed)
    local canShoot = manualShoot or autoShoot
    if canShoot and not triggerHeld then
        local ok, err = pcall(mouse1press)
        if ok then triggerHeld = true else
            warn("[gamesense] triggerbot: " .. tostring(err))
            Library.Flags.triggerbot:Set(false)
            if auto.enabled then Library.Flags.auto_shoot:Set(false) end
            if tpRequestFire and Library.Flags.tpkill_auto_trigger then Library.Flags.tpkill_auto_trigger:Set(false) end
            tpRequestFire = false
        end
    elseif not canShoot then releaseTrigger() end
end, "Project Delta target selection")

-- Keep the line independent from aim/trigger updates. If aim filters find no
-- target, show the closest on-screen character as a visual-only fallback.
Library:Connection(RunService.RenderStepped, function()
    if not targetLine then return end
    local camera = Workspace.CurrentCamera
    if not camera or not targeting.line then targetLine.Visible = false; if targeting.lineStyle then targeting.lineStyle.hide() end; return end
    local ok, part = pcall(findAimTarget, camera)
    if not ok or not part then
        local fallbackOk, fallback = pcall(findAimTarget, camera, true)
        part = fallbackOk and fallback or nil
    end
    if not part or not part.Parent then targetLine.Visible = false; if targeting.lineStyle then targeting.lineStyle.hide() end; return end
    local point, visible = camera:WorldToViewportPoint(part.Position)
    targetLine.Visible = visible and point.Z > 0
    if targetLine.Visible then
        local from = targeting.lineStyle and targeting.lineStyle.origin == "Mouse" and UserInputService:GetMouseLocation() or camera.ViewportSize / 2
        local to = Vector2.new(point.X, point.Y)
        if targeting.lineStyle then targeting.lineStyle.update(targetLine, from, to) else targetLine.From, targetLine.To = from, to end
    elseif targeting.lineStyle then targeting.lineStyle.hide() end
end, "target line drawing")

-- Keep the HUD independent of the combat update loop so a transient aiming
-- error cannot permanently stop the panel from refreshing.
Library:Connection(RunService.RenderStepped, function()
    local camera = Workspace.CurrentCamera
    if not camera or not targeting.indicator then
        targetInfo.Visible = false
        if targeting.hudSwitch then targeting.hudSwitch.reset() end
        if targeting.healthStyle and targeting.healthStyle.reset then targeting.healthStyle.reset() end
        if targeting.weaponStrip then targeting.weaponStrip.update(nil, nil, os.clock()) end
        return
    end
    local infoPart = targeting.currentTarget
    if not infoPart or not infoPart.Parent then infoPart = targeting.indicator and findAimTarget(camera, true) or nil end
    if targeting.hudSwitch then infoPart = targeting.hudSwitch.select(infoPart, os.clock()) end
    targetInfo.Visible = targeting.indicator
    targetInfo.Position = UDim2.fromOffset(targeting.infoX, targeting.infoY)
    if targeting.indicator and not infoPart then
        targetTitle.Text, targetDetails.Text, targetWeapon.Text, targetHealth.Text = "Target info", "No target in view", "weapon: --", "-- / -- HP"
        targetAvatar.Image, targetAvatarId = "", 0
        targetBar.Size = UDim2.new(0, 0, 1, -2)
        if targeting.healthStyle and targeting.healthStyle.reset then targeting.healthStyle.reset() end
        if targeting.hudStats then targeting.hudStats.update(nil, os.clock()) end
        if targeting.weaponStrip then targeting.weaponStrip.update(nil, nil, os.clock()) end
    end
    if targeting.indicator and infoPart then
        local part = infoPart
        local character = part.Parent
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local player = Players:GetPlayerFromCharacter(character)
        local distance = math.floor((part.Position - camera.CFrame.Position).Magnitude * 0.333)
        local hp, maxHp = humanoid and humanoid.Health or 0, humanoid and humanoid.MaxHealth or 100
        targetInfo.Position = UDim2.fromOffset(targeting.infoX, targeting.infoY)
        targetTitle.Text = targeting.hudNames and targeting.hudNames.title(player, character) or (player and player.Name or character.Name)
        local hudStyle = targeting.hudStyle
        targetTitle.TextColor3 = hudStyle and hudStyle.custom and hudStyle.accent or Library.Theme.Default.Accent
        if hudStyle and hudStyle.custom then targetAccent.BackgroundColor3 = hudStyle.accent end
        targetDetails.Text = string.format("%dm  |  %s", distance, visibleTarget(camera, character, part) and "visible" or "occluded")
        local tool = character:FindFirstChildOfClass("Tool")
        local data = player and ReplicatedStorage:FindFirstChild("Players")
        data = data and data:FindFirstChild(player.Name)
        if targeting.hudStats then targeting.hudStats.update(data, os.clock()) end
        if targeting.weaponStrip then targeting.weaponStrip.update(character, data, os.clock()) end
        local status = data and data:FindFirstChild("Status")
        local vars = status and status:FindFirstChild("GameplayVariables")
        local equipped = vars and vars:FindFirstChild("EquippedTool")
        local weapon = equipped and equipped:IsA("ObjectValue") and equipped.Value or tool
        targetWeapon.Text = "weapon: " .. (weapon and weapon.Name or "unknown")
        local healthStyle = targeting.healthStyle
        local healthNow = os.clock()
        local displayHp = healthStyle and healthStyle.number and healthStyle.number(character, hp, healthNow) or hp
        targetHealth.Text = string.format("%d / %d HP", math.floor(displayHp), math.floor(maxHp))
        local fraction = math.clamp(hp / math.max(maxHp, 1), 0, 1)
        if healthStyle and healthStyle.ratio then fraction = healthStyle.ratio(character, fraction, healthNow) end
        targetBar.Size = UDim2.new(fraction, -2 * fraction, 1, -2)
        targetBar.BackgroundColor3 = healthStyle and healthStyle.enabled and healthStyle.low:Lerp(healthStyle.high, fraction) or (hudStyle and hudStyle.custom and hudStyle.accent or Library.Theme.Default.Accent)
        local uid = player and player.UserId or 0
        if uid ~= targetAvatarId then
            targetAvatarId, targetAvatar.Image = uid, ""
            if uid ~= 0 then task.spawn(function()
                local ok, image = pcall(function() return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
                if ok and targetAvatarId == uid and targetAvatar.Parent then targetAvatar.Image = image end
            end) end
        end
    end
end, "target info HUD")

-- Timed teleport-above-target from Pin.Reta. It refuses to run alongside
-- movement/desync overrides rather than silently changing those options.
local tpKill = {active = false, height = 200, start = 0, lastUsed = -math.huge, target = nil, root = nil, original = nil, platform = nil, autoLook = false, autoTrigger = false, showBar = true}
local tpSection = targetingSection
local tpBar = Instance.new("Frame")
tpBar.Size, tpBar.Position, tpBar.AnchorPoint = UDim2.fromOffset(102, 8), UDim2.new(0.5, 0, 0.5, 20), Vector2.new(0.5, 0)
tpBar.BackgroundColor3, tpBar.BorderColor3 = Color3.fromRGB(15, 15, 15), Color3.fromRGB(55, 55, 55)
tpBar.Visible, tpBar.ZIndex, tpBar.Parent = false, 100, Library.UI.ScreenGUI
local tpBarFill = Instance.new("Frame")
tpBarFill.Size, tpBarFill.Position, tpBarFill.BorderSizePixel = UDim2.new(1, -2, 1, -2), UDim2.fromOffset(1, 1), 0
tpBarFill.BackgroundColor3, tpBarFill.ZIndex, tpBarFill.Parent = Library.Theme.Default.Accent, 101, tpBar
local function stopTpKill()
    local wasActive = tpKill.active
    tpKill.active, tpRequestFire = false, false
    if wasActive then tpKill.lastUsed = os.clock() end
    if tpKill.platform then tpKill.platform:Destroy(); tpKill.platform = nil end
    local currentRoot = Client.Character and Client.Character:FindFirstChild("HumanoidRootPart")
    if tpKill.root and tpKill.root == currentRoot and currentRoot.Parent and tpKill.original then
        pcall(function()
            currentRoot.CFrame = tpKill.original + Vector3.new(0, 2, 0)
            currentRoot.AssemblyLinearVelocity = Vector3.zero
            local humanoid = Client.Character:FindFirstChildOfClass("Humanoid")
            if humanoid and humanoid.Health > 0 then humanoid:ChangeState(Enum.HumanoidStateType.Landed) end
        end)
    end
    tpKill.target, tpKill.root, tpKill.original = nil, nil, nil
    if not targeting.trigger then releaseTrigger() end
end
tpSection:Toggle({Name = "TP kill (5 seconds)", Flag = "tpkill", Callback = function(v)
    if not v then stopTpKill(); return end
    local character, camera = Client.Character, Workspace.CurrentCamera
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if state.fly or state.aaEnabled or state.fakeLag or (state.transformSpoof and (state.transformSpoof.position or state.transformSpoof.rotation)) or manipulation.enabled or (state.peek and state.peek.active) then
        warn("[gamesense] Disable fly, anti-aim, transform spoofers, fake lag, manipulation and peeking before TP kill")
        Library.Flags.tpkill:Set(false); return
    end
    if os.clock() - tpKill.lastUsed < 5 or not root or not humanoid or humanoid.Health <= 0 or not camera then
        warn("[gamesense] TP kill unavailable: cooldown, character or camera")
        Library.Flags.tpkill:Set(false); return
    end
    local target = findAimTarget(camera)
    if not target then warn("[gamesense] TP kill needs a target in aim FOV"); Library.Flags.tpkill:Set(false); return end
    tpKill.active, tpKill.root, tpKill.original, tpKill.target, tpKill.start = true, root, root.CFrame, target, os.clock()
    local platform = Instance.new("Part")
    platform.Name, platform.Size, platform.Transparency = "GamesenseTPPlatform", Vector3.new(10, 1, 10), 1
    platform.Anchored, platform.CanCollide, platform.CanTouch, platform.CanQuery = true, true, false, false
    platform.Parent = Workspace
    tpKill.platform = platform
    local destination = target.Position + Vector3.new(0, tpKill.height, 0)
    platform.CFrame = CFrame.new(destination - Vector3.new(0, 3.5, 0))
    root.CFrame = CFrame.new(destination) * root.CFrame.Rotation
end})
tpSection:Slider({Name = "Height", Flag = "tpkill_height", Min = 5, Max = 300, Default = 200, Callback = function(v) tpKill.height = v end})
tpSection:Toggle({Name = "Auto look", Flag = "tpkill_auto_look", Callback = function(v) tpKill.autoLook = v end})
tpSection:Toggle({Name = "Auto trigger", Flag = "tpkill_auto_trigger", Callback = function(v)
    if v and (type(mouse1press) ~= "function" or type(mouse1release) ~= "function") then
        warn("[gamesense] Auto trigger requires mouse1press/mouse1release"); Library.Flags.tpkill_auto_trigger:Set(false); return
    end
    tpKill.autoTrigger = v
    if not v then tpRequestFire = false; if not targeting.trigger then releaseTrigger() end end
end})
tpSection:Toggle({Name = "Show charge bar", Flag = "tpkill_bar", Default = true, Callback = function(v) tpKill.showBar = v end})
Library:Connection(RunService.Heartbeat, function()
    if tpKill.active then
        local root = Client.Character and Client.Character:FindFirstChild("HumanoidRootPart")
        local humanoid = Client.Character and Client.Character:FindFirstChildOfClass("Humanoid")
        if os.clock() - tpKill.start >= 5 or root ~= tpKill.root or not humanoid or humanoid.Health <= 0 or not tpKill.target or not tpKill.target.Parent or state.fly or state.aaEnabled or state.fakeLag or (state.transformSpoof and (state.transformSpoof.position or state.transformSpoof.rotation)) or manipulation.enabled then
            Library.Flags.tpkill:Set(false)
            return
        end
        local destination = tpKill.target.Position + Vector3.new(0, tpKill.height, 0)
        root.CFrame = CFrame.new(destination) * root.CFrame.Rotation
        if tpKill.platform then tpKill.platform.CFrame = CFrame.new(destination - Vector3.new(0, 3.5, 0)) end
    end
    local age = os.clock() - tpKill.lastUsed
    tpBar.Visible = tpKill.showBar and (tpKill.active or age < 5)
    if tpBar.Visible then
        local fraction = tpKill.active and math.clamp(1 - (os.clock() - tpKill.start) / 5, 0, 1) or math.clamp(age / 5, 0, 1)
        tpBarFill.Size, tpBarFill.BackgroundColor3 = UDim2.new(fraction, -2 * fraction, 1, -2), Library.Theme.Default.Accent
    end
end, "timed target teleport")
Library:Connection(RunService.RenderStepped, function()
    tpRequestFire = tpKill.active and tpKill.autoTrigger and tpKill.target ~= nil and tpKill.target.Parent ~= nil
    local camera = Workspace.CurrentCamera
    if tpKill.active and tpKill.autoLook and camera and tpKill.target and tpKill.target.Parent then
        camera.CFrame = CFrame.new(camera.CFrame.Position, tpKill.target.Position)
    end
end, "timed teleport aiming")

if Library then Library.OVXStage = "movement" end
local movement = PlayerTab:Section({Name = "Movement", Side = "Right", Fill = true})
movement = state.organizeSection(PlayerTab, movement, {
    {name = "Movement: flight and water", side = "Left", patterns = {"fly", "water", "drown", "fall damage", "no_fall"}},
    {name = "Combat peeks", side = "Right", tab = Combat, patterns = {"peek"}},
    {name = "Movement: resolver", side = "Right", patterns = {"ug_", "underground"}},
    {name = "Free camera and third person", side = "Left", patterns = {"freecam", "free camera", "third_person", "third person"}},
    {name = "Item actions", side = "Left", tab = Misc, patterns = {"multi_use", "multi use", "pickup"}},
})
local originalWalkSpeeds = setmetatable({}, {__mode = "k"})
local function restoreWalkSpeed()
    for humanoid, speed in pairs(originalWalkSpeeds) do
        if humanoid.Parent then humanoid.WalkSpeed = speed end
        originalWalkSpeeds[humanoid] = nil
    end
end
movement:Toggle({Name = "Speed", Flag = "move_speed", Callback = function(v)
    state.speedEnabled = v
    if not v then restoreWalkSpeed() end
end})
movement:Slider({Name = "Walk speed", Flag = "walk_speed", Min = 10, Max = 22, Decimal = 0.1, Default = 18.2, Ending = " sps", Callback = function(v) state.walkSpeed = v end})
movement:Toggle({Name = "Bunnyhop (hold Space)", Flag = "bunnyhop", Callback = function(v) state.bunnyhop = v end})
movement:Slider({Name = "Bunnyhop jump power", Flag = "bunnyhop_power", Min = 1, Max = 28, Default = 22, Callback = function(v) state.bunnyPower = v end})
-- Backtrack movement properties: capture and restore the most recent outside value.
do
    local runtime = {jump = false, jumpHeight = 3, slope = false, slopeAngle = 89, gravity = false, gravityValue = Workspace.Gravity, saved = setmetatable({}, {__mode = "k"})}
    state.extraMovement = runtime
    function runtime.property(object, property, enabled, value)
        if not object then return end
        local bucket = runtime.saved[object]
        local saved = bucket and bucket[property]
        if enabled then
            if not bucket then bucket = {}; runtime.saved[object] = bucket end
            local current = object[property]
            if not saved then saved = {original = current}; bucket[property] = saved
            elseif current ~= saved.applied then saved.original = current end
            object[property] = value; saved.applied = value
        elseif saved then
            if object[property] == saved.applied then object[property] = saved.original end
            bucket[property] = nil
            if not next(bucket) then runtime.saved[object] = nil end
        end
    end
    function runtime.update()
        local humanoid = Client.Character and Client.Character:FindFirstChildOfClass("Humanoid")
        for object, bucket in pairs(runtime.saved) do
            if object ~= Workspace and object ~= humanoid then
                for property in pairs(bucket) do pcall(runtime.property, object, property, false) end
            end
        end
        if humanoid then
            runtime.property(humanoid, "JumpHeight", runtime.jump, runtime.jumpHeight)
            runtime.property(humanoid, "MaxSlopeAngle", runtime.slope, runtime.slopeAngle)
        end
        runtime.property(Workspace, "Gravity", runtime.gravity, runtime.gravityValue)
    end
    function runtime.clear()
        for object, bucket in pairs(runtime.saved) do
            for property in pairs(bucket) do pcall(runtime.property, object, property, false) end
        end
    end
    movement:Toggle({Name = "Jump height override", Flag = "move_jump_height", Callback = function(v) runtime.jump = v; runtime.update() end})
    movement:Slider({Name = "Jump height", Flag = "move_jump_value", Min = 0.1, Max = 20, Decimal = 0.1, Default = 3, Callback = function(v) runtime.jumpHeight = v; runtime.update() end})
    movement:Toggle({Name = "Gravity override", Flag = "move_gravity", Callback = function(v) runtime.gravity = v; runtime.update() end})
    movement:Slider({Name = "Gravity", Flag = "move_gravity_value", Min = 1, Max = 300, Default = math.clamp(Workspace.Gravity, 1, 300), Callback = function(v) runtime.gravityValue = v; runtime.update() end})
    movement:Toggle({Name = "Max slope override", Flag = "move_slope", Callback = function(v) runtime.slope = v; runtime.update() end})
    movement:Slider({Name = "Max slope angle", Flag = "move_slope_value", Min = 1, Max = 89, Default = 89, Callback = function(v) runtime.slopeAngle = v; runtime.update() end})
    Library:Connection(RunService.Heartbeat, function() runtime.update() end, "extra movement properties")
end
-- Backtrack long jump uses a mass-scaled impulse and an independent cooldown.
do
    local jump = {enabled = false, forward = 8, upward = 1.5, cooldown = 1, last = -math.huge, key = Enum.KeyCode.J}
    state.longJump = jump
    function jump.fire(now)
        if not jump.enabled or now - jump.last < jump.cooldown then return false end
        local character = Client.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local root = character and character:FindFirstChild("HumanoidRootPart")
        if not humanoid or humanoid.Health <= 0 or not root then return false end
        local direction = humanoid.MoveDirection
        if direction.Magnitude == 0 then direction = root.CFrame.LookVector end
        if direction.Magnitude == 0 then return false end
        local ok = pcall(function()
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            root:ApplyImpulse(direction.Unit * jump.forward * root.AssemblyMass * 5 + Vector3.new(0, jump.upward * root.AssemblyMass, 0))
        end)
        if ok then jump.last = now end
        return ok
    end
    movement:Toggle({Name = "Long jump", Flag = "long_jump", Callback = function(v) jump.enabled = v end})
    movement:Slider({Name = "Long jump forward force", Flag = "long_jump_forward", Min = 1, Max = 15, Decimal = 0.1, Default = 8, Callback = function(v) jump.forward = v end})
    movement:Slider({Name = "Long jump upward force", Flag = "long_jump_up", Min = 0, Max = 10, Decimal = 0.1, Default = 1.5, Callback = function(v) jump.upward = v end})
    movement:Slider({Name = "Long jump cooldown", Flag = "long_jump_cooldown", Min = 0.1, Max = 3, Decimal = 0.1, Default = 1, Callback = function(v) jump.cooldown = v end})
    movement:Label({Message = "Long jump key (press)"}):Keybind({Default = Enum.KeyCode.J, UseMode = false, Flag = "long_jump_key", Callback = function(key) jump.key = key end})
    Library:Connection(UserInputService.InputBegan, function(input, processed)
        if not processed and not UserInputService:GetFocusedTextBox() and input.KeyCode == jump.key then jump.fire(os.clock()) end
    end, "long jump input")
end
movement:Toggle({Name = "Fly", Flag = "fly", Callback = function(v) state.fly = v; if v then stopDesync() end end})
movement:Slider({Name = "Fly speed", Flag = "fly_speed", Min = 1, Max = 50, Default = 10, Callback = function(v) state.flySpeed = v end})
movement:Slider({Name = "Fly vertical speed", Flag = "fly_vertical_speed", Min = 1, Max = 50, Default = 10, Callback = function(v) state.flyVerticalSpeed = v end})
-- Backtrack's fly speed multiplier and downward LeftShift option, while
-- preserving Pin.Reta's default LeftControl input.
movement:Slider({Name = "Fly speed multiplier", Flag = "fly_multiplier", Min = 0.1, Max = 10, Decimal = 0.1, Default = 1, Callback = function(v) state.flyMultiplier = v end})
movement:Dropdown({Name = "Fly descend key", Flag = "fly_descend_key", Content = {"LeftControl", "LeftShift"}, Default = "LeftControl", Callback = function(v) state.flyDescendKey = v end})
movement:Toggle({Name = "No fall damage", Flag = "no_fall", Callback = function(v) state.noFall = v end})
movement:Toggle({Name = "Walk on water", Flag = "walk_water", Callback = function(v) state.walkWater = v end})
do
    local water = {enabled = false, current = nil, original = nil}
    state.waterPhysics = water
    function water.restore()
        if water.current and water.original ~= nil then pcall(function()
            if not water.current:GetStateEnabled(Enum.HumanoidStateType.Swimming) then water.current:SetStateEnabled(Enum.HumanoidStateType.Swimming, water.original) end
        end) end
        water.current, water.original = nil, nil
    end
    function water.update()
        local humanoid = Client.Character and Client.Character:FindFirstChildOfClass("Humanoid")
        if water.current ~= humanoid or not water.enabled then water.restore() end
        if not water.enabled or not humanoid then return end
        if not water.current then
            local ok, prior = pcall(humanoid.GetStateEnabled, humanoid, Enum.HumanoidStateType.Swimming)
            if not ok then return end
            water.current, water.original = humanoid, prior
        end
        pcall(humanoid.SetStateEnabled, humanoid, Enum.HumanoidStateType.Swimming, false)
    end
    movement:Toggle({Name = "No water physics", Flag = "no_water_physics", Callback = function(v) water.enabled = v; water.update() end})
    Library:Connection(RunService.Heartbeat, function() water.update() end, "water physics state")
end
-- Backtrack blocks the local Health/Drowning remote, not unrelated remotes.
do
    local function installDrownHook()
        local env, key = getgenv(), "__gamesense_delta_drown_v1"
        if type(env[key]) == "table" and env[key].installed then return env[key] end
        if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(getnamecallmethod) ~= "function" or type(checkcaller) ~= "function" then return nil end
        local manager, original = {enabled = false, remote = nil, installed = false}, nil
        local ok, old = pcall(function() return hookmetamethod(game, "__namecall", newcclosure(function(object, ...)
            if manager.enabled and object == manager.remote and not checkcaller() and getnamecallmethod() == "FireServer" then return end
            return original(object, ...)
        end)) end)
        if not ok or type(old) ~= "function" then return nil end
        original, manager.installed, env[key] = old, true, manager
        return manager
    end
    movement:Toggle({Name = "No drowning", Flag = "no_drown", Callback = function(v)
        if v then
            local manager = installDrownHook()
            if not manager then warn("[Overtonight] No drowning requires namecall hook APIs"); Library.Flags.no_drown:Set(false); return end
            state.drownHook = manager
        end
        if state.drownHook then state.drownHook.enabled = v; if not v then state.drownHook.remote = nil end end
    end})
    Library:Connection(RunService.Heartbeat, function()
        local manager = state.drownHook
        if not manager or not manager.enabled then return end
        local character = Client.Character
        local health = character and character:FindFirstChild("Health")
        local remote = health and health:FindFirstChild("Drowning")
        manager.remote = remote and remote:IsA("RemoteEvent") and remote or nil
    end, "drowning remote tracking")
end
-- Backtrack repeats Consume FireServer calls; defer copies until the original
-- namecall has returned so observing it cannot corrupt another hook's method.
do
    local function installMultiUseHook()
        local env, key = getgenv(), "__gamesense_delta_multiuse_v1"
        if type(env[key]) == "table" and env[key].installed then return env[key] end
        if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(getnamecallmethod) ~= "function" or type(checkcaller) ~= "function" or type(setnamecallmethod) ~= "function" then return nil end
        local manager = {enabled = false, count = 3, generation = 0, installed = false, client = nil, storage = nil, last = -math.huge}
        local original
        local ok, old = pcall(function() return hookmetamethod(game, "__namecall", newcclosure(function(object, ...)
            if not manager.enabled or checkcaller() then return original(object, ...) end
            local method = getnamecallmethod()
            if method == "FireServer" and typeof(object) == "Instance" and object.Name == "Consume" then
                local generation, count = manager.generation, manager.count
                pcall(task.defer, function()
                    if not manager.enabled or manager.generation ~= generation then return end
                    local valid = false
                    pcall(function()
                        local character = manager.client and manager.client.Character
                        local remotes = manager.storage and manager.storage:FindFirstChild("Remotes")
                        valid = object:IsA("RemoteEvent") and ((character and object:IsDescendantOf(character)) or (remotes and object:IsDescendantOf(remotes)))
                    end)
                    local now = os.clock()
                    if not valid or now - manager.last < 0.1 then return end
                    manager.last = now
                    for _ = 2, count do
                        if not manager.enabled or manager.generation ~= generation then break end
                        pcall(function() object:FireServer() end)
                    end
                end)
                setnamecallmethod(method)
            end
            return original(object, ...)
        end)) end)
        if not ok or type(old) ~= "function" then return nil end
        original, manager.installed, env[key] = old, true, manager
        return manager
    end
    movement:Toggle({Name = "Multi use", Flag = "multi_use", Callback = function(v)
        if v then
            local manager = installMultiUseHook()
            if not manager then warn("[Overtonight] Multi use requires namecall hook APIs"); Library.Flags.multi_use:Set(false); return end
            state.multiUse = manager
            manager.client, manager.storage = Client, ReplicatedStorage
            manager.count = state.multiUseCount or 3
        end
        if state.multiUse then
            state.multiUse.generation += 1
            state.multiUse.enabled = v
        end
    end})
    movement:Slider({Name = "Multi use total attempts", Flag = "multi_use_count", Min = 2, Max = 4, Default = 3, Callback = function(v)
        state.multiUseCount = math.clamp(math.floor(v), 2, 4)
        if state.multiUse then state.multiUse.count = state.multiUseCount end
    end})
    movement:Label({Message = "Multi use sends extra Consume requests; server acceptance varies"})
end
-- Backtrack's DroppedItems/Remotes.Take pickup path, opt-in and rate-limited.
do
    local pickup = {enabled = false, interval = 1, range = 8, lastScan = 0, attempted = setmetatable({}, {__mode = "k"})}
    state.pickupAura = pickup
    function pickup.scan(now)
        if not pickup.enabled or now - pickup.lastScan < pickup.interval then return end
        pickup.lastScan = now
        local character = Client.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local items = Workspace:FindFirstChild("DroppedItems")
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local take = remotes and remotes:FindFirstChild("Take")
        if not root or not humanoid or humanoid.Health <= 0 or not items or not take or not take:IsA("RemoteEvent") then return end
        local sent, children = 0, items:GetChildren()
        local count = #children
        for offset = 0, count - 1 do
            local index = ((pickup.cursor or 1) + offset - 1) % count + 1
            local item = children[index]
            if item:IsA("Model") and not item:FindFirstChildOfClass("Humanoid") and now - (pickup.attempted[item] or -math.huge) >= 1 then
                local handle = item.PrimaryPart
                if not handle then for _, child in ipairs(item:GetChildren()) do if child:IsA("BasePart") then handle = child; break end end end
                if handle and (handle.Position - root.Position).Magnitude <= pickup.range then
                    pickup.attempted[item] = now
                    pcall(function() take:FireServer(item, handle.Position) end)
                    sent += 1
                    if sent >= 10 then pickup.cursor = index % count + 1; break end
                end
            end
        end
    end
    movement:Toggle({Name = "Pickup aura", Flag = "pickup_aura", Callback = function(v) pickup.enabled = v end})
    movement:Slider({Name = "Pickup scan interval", Flag = "pickup_interval", Min = 0.1, Max = 1, Decimal = 0.01, Default = 1, Callback = function(v) pickup.interval = v end})
    movement:Slider({Name = "Pickup range", Flag = "pickup_range", Min = 0.1, Max = 20, Decimal = 0.1, Default = 8, Callback = function(v) pickup.range = v end})
    Library:Connection(RunService.Heartbeat, function() pickup.scan(os.clock()) end, "pickup aura")
end
-- Backtrack trader helpers: only local replicated models are modified. These
-- do not unlock trades on the server and server replication may undo a move.
do
    local traders = {enabled = false, selected = {}, reveal = setmetatable({}, {__mode = "k"}), moved = setmetatable({}, {__mode = "k"}), hidden = setmetatable({}, {__mode = "k"})}
    state.traders = traders
    function traders.write(store, object, property, value)
        local bucket = store[object]
        if not bucket then bucket = {}; store[object] = bucket end
        local saved = bucket[property]
        local current = object[property]
        if not saved then saved = {original = current}; bucket[property] = saved
        elseif current ~= saved.applied then saved.original = current end
        object[property] = value; saved.applied = value
    end
    function traders.restore(store)
        for object, bucket in pairs(store) do
            for property, saved in pairs(bucket) do
                pcall(function() if object.Parent and object[property] == saved.applied then object[property] = saved.original end end)
            end
            store[object] = nil
        end
    end
    function traders.clearReveal()
        traders.restore(traders.reveal)
        for model, saved in pairs(traders.hidden) do
            pcall(function() if model.Parent and model:GetAttribute("Hidden") == false then model:SetAttribute("Hidden", saved.value) end end)
            traders.hidden[model] = nil
        end
    end
    function traders.update()
        if not traders.enabled then traders.clearReveal(); return end
        for _, name in ipairs({"Boss", "Jake"}) do
            local model = Workspace:FindFirstChild(name)
            if model and model:IsA("Model") then
                if not traders.hidden[model] then traders.hidden[model] = {value = model:GetAttribute("Hidden")} end
                model:SetAttribute("Hidden", false)
                for _, object in ipairs(model:GetDescendants()) do
                    if object:IsA("BasePart") and object.Name ~= "HumanoidRootPart" and object.Name ~= "FaceHitBox" and object.Name ~= "HeadTopHitBox" and (not object.Parent or object.Parent.Name ~= "Hint") then
                        traders.write(traders.reveal, object, "Transparency", 0)
                    elseif object:IsA("Decal") and object.Name == "face" then
                        traders.write(traders.reveal, object, "Transparency", 0)
                    elseif object:IsA("BillboardGui") and object.Parent and (object.Parent.Name == "Head" or object.Parent.Name == "TargetAttachment") then
                        traders.write(traders.reveal, object, "Enabled", true)
                    end
                end
            end
        end
    end
    function traders.move()
        traders.restore(traders.moved)
        local root = Client.Character and Client.Character:FindFirstChild("HumanoidRootPart")
        if not root then return 0 end
        local count, moved = #traders.selected, 0
        if count == 0 then return 0 end
        for i, name in ipairs(traders.selected) do
            local model = Workspace:FindFirstChild(name)
            local target = model and model:IsA("Model") and model:FindFirstChild("HumanoidRootPart")
            if target and target:IsA("BasePart") then
                local angle = i / count * math.pi * 2
                local position = root.Position + Vector3.new(math.sin(angle) * 6, 0, math.cos(angle) * 6)
                traders.write(traders.moved, target, "CFrame", CFrame.lookAt(position, root.Position))
                for _, object in ipairs(model:GetDescendants()) do
                    if object:IsA("BasePart") then traders.write(traders.moved, object, "CanCollide", false) end
                end
                moved += 1
            end
        end
        return moved
    end
    local section = Misc:Section({Name = "Traders (local only)", Side = "Right", Fill = true})
    section:Toggle({Name = "Reveal Boss and Jake locally", Flag = "trader_reveal", Callback = function(v) traders.enabled = v; traders.update() end})
    section:MultiBox({Name = "Traders", Flag = "trader_selected", Content = {"Anna", "Blaze", "Boss", "Designer", "Jake", "Mihkel", "Nurse", "Seryozha"}, Default = {"Blaze", "Mihkel", "Nurse", "Seryozha"}, Callback = function(v) traders.selected = v end})
    section:Button({Name = "Bring selected traders locally", Confirmation = true, Callback = function()
        local count = traders.move()
        Library:Notify({Message = string.format("Moved %d replicated trader(s) locally; server unchanged", count), Delay = 5})
    end})
    section:Button({Name = "Restore trader positions", Callback = function() traders.restore(traders.moved) end})
    section:Label({Message = "Server access and trade unlocks are unchanged"})
    Library:Connection(RunService.Heartbeat, function()
        if not traders.enabled or os.clock() - (traders.last or 0) < 1 then return end
        traders.last = os.clock(); traders.update()
    end, "local trader reveal")
end

-- Backtrack landmine touch utility. It is an explicit one-shot action, never
-- config-activated, and reports touch attempts rather than server outcomes.
do
    local mines = {mode = "One", busy = false, generation = 0}
    state.landmineUtility = mines
    function mines.run()
        if mines.busy then return end
        if type(firetouchinterest) ~= "function" then Library:Notify({Message = "Landmine utility requires firetouchinterest", Delay = 5}); return end
        local character = Client.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local zones = Workspace:FindFirstChild("AiZones")
        local folder = zones and zones:FindFirstChild("OutpostLandmines")
        if not root or not humanoid or humanoid.Health <= 0 or not folder then Library:Notify({Message = "Character or landmine folder unavailable", Delay = 5}); return end
        mines.busy, mines.generation = true, mines.generation + 1
        local generation, mode = mines.generation, mines.mode
        task.spawn(function()
            local attempted = 0
            for _, mine in ipairs(folder:GetChildren()) do
                if generation ~= mines.generation or not root.Parent or humanoid.Health <= 0 then break end
                local trigger = mine:FindFirstChild("Trigger")
                if trigger and trigger:IsA("BasePart") then
                    local ok = pcall(firetouchinterest, root, trigger, 0)
                    if ok then
                        task.wait()
                        -- Always send the matching touch end even if cancelled.
                        pcall(firetouchinterest, root, trigger, 1)
                        attempted += 1
                        if mode == "One" then break end
                    end
                end
            end
            mines.busy = false
            if generation == mines.generation then Library:Notify({Message = string.format("Landmine touch attempts: %d (server result unknown)", attempted), Delay = 5}) end
        end)
    end
    local section = Misc:Section({Name = "Landmine utility", Side = "Left", Fill = true})
    section:Dropdown({Name = "Detonation mode", Flag = "landmine_mode", Content = {"One", "All"}, Default = "One", Callback = function(v) mines.mode = v end})
    section:Button({Name = "Attempt landmine touches", Confirmation = true, Callback = mines.run})
    section:Button({Name = "Cancel landmine touches", Callback = function() if mines.busy then mines.generation += 1 end end})
    section:Label({Message = "Can harm your character; server results are not guaranteed"})
end

-- Backtrack vehicle interaction sequence. Only unoccupied matching vehicles
-- are considered; requests are explicit, server-side and not guaranteed.
do
    local utility = {mode = "Nearest", busy = false, generation = 0}
    state.uazUtility = utility
    function utility.select(root)
        local vehicles = Workspace:FindFirstChild("Vehicles")
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local interaction = remotes and remotes:FindFirstChild("VehicleInteractions")
        if not vehicles or not interaction or not interaction:IsA("RemoteEvent") then return nil end
        local options = {}
        for _, model in ipairs(vehicles:GetChildren()) do
            local body = model:FindFirstChild("Body")
            local mesh = body and body:FindFirstChildOfClass("MeshPart")
            local doorFolder = body and body:FindFirstChild("FRdoor")
            local door = doorFolder and doorFolder:FindFirstChild("FR_Door")
            local chassis = model:FindFirstChild("Chassis")
            local seat = chassis and chassis:FindFirstChild("SeatFR")
            local vehicleRemotes = model:FindFirstChild("Remotes")
            local exit = vehicleRemotes and vehicleRemotes:FindFirstChild("ExitSeat")
            local occupied = false
            for _, object in ipairs(model:GetDescendants()) do
                if (object:IsA("Seat") or object:IsA("VehicleSeat")) and object.Occupant then occupied = true; break end
            end
            if not occupied and mesh and door and seat and (seat:IsA("Seat") or seat:IsA("VehicleSeat")) and exit and exit:IsA("RemoteEvent") then
                table.insert(options, {model = model, mesh = mesh, door = door, seat = seat, exit = exit, interaction = interaction, distance = (mesh.Position - root.Position).Magnitude})
            end
        end
        if #options == 0 then return nil end
        if utility.mode == "Random" then return options[math.random(1, #options)] end
        table.sort(options, function(a, b) if utility.mode == "Farthest" then return a.distance > b.distance end; return a.distance < b.distance end)
        return options[1]
    end
    function utility.run()
        if utility.busy then return end
        local character = Client.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local selected = root and humanoid and humanoid.Health > 0 and utility.select(root)
        if not selected then Library:Notify({Message = "No eligible unoccupied UAZ or vehicle remotes found", Delay = 6}); return end
        utility.busy, utility.generation = true, utility.generation + 1
        local generation = utility.generation
        task.spawn(function()
            local ok, err = pcall(function()
                local function valid()
                    return generation == utility.generation and Client.Character == character and humanoid.Health > 0 and selected.model.Parent and not selected.seat.Occupant
                end
                if not valid() then return end
                selected.seat:Sit(humanoid)
                local function enter() selected.interaction:FireServer({Vehicle = selected.model, Action = "Enter", Door = selected.door}) end
                -- Once seated, the local humanoid is a valid occupant.
                local function stillValid()
                    if generation ~= utility.generation or Client.Character ~= character or humanoid.Health <= 0 or not selected.model.Parent then return false end
                    for _, object in ipairs(selected.model:GetDescendants()) do
                        if (object:IsA("Seat") or object:IsA("VehicleSeat")) and object.Occupant and object.Occupant ~= humanoid then return false end
                    end
                    return true
                end
                for _ = 1, 2 do if not stillValid() then return end; enter(); task.wait(0.2) end
                if not stillValid() then return end
                selected.exit:FireServer(); task.wait(0.1)
                if not stillValid() then return end
                selected.interaction:FireServer({Vehicle = selected.model, Action = "Exit", Door = selected.door})
                selected.exit:FireServer()
            end)
            -- If interrupted while still seated, attempt a safe seat exit.
            if (not ok or generation ~= utility.generation) and selected.seat.Occupant == humanoid then pcall(function() selected.exit:FireServer() end) end
            utility.busy = false
            if generation == utility.generation then
                Library:Notify({Message = ok and "Vehicle interaction attempted; server result unknown" or ("Vehicle request failed: " .. tostring(err)), Delay = 6})
            end
        end)
    end
    local section = Misc:Section({Name = "Vehicle utility", Side = "Right", Fill = true})
    section:Dropdown({Name = "UAZ selection", Flag = "uaz_selection", Content = {"Nearest", "Farthest", "Random"}, Default = "Nearest", Callback = function(v) utility.mode = v end})
    section:Button({Name = "Attempt UAZ interaction", Confirmation = true, Callback = utility.run})
    section:Button({Name = "Cancel UAZ interaction", Callback = function() if utility.busy then utility.generation += 1 end end})
    section:Label({Message = "Skips occupied vehicles; this sends server requests"})
end

-- Pin.Reta UG resolver: hold X for short, reversible underground pulses.
-- Skip pulses while other options own the local character transform.
local underground = {enabled = false, depth = 30, root = nil, original = nil, velocity = nil, started = 0, lastPulse = -math.huge}
local function restoreUnderground()
    if underground.root and underground.root.Parent and underground.original then
        local root = underground.root
        pcall(function()
            root.CFrame = underground.original
            root.AssemblyLinearVelocity = Vector3.new(underground.velocity.X, 0, underground.velocity.Z)
        end)
    end
    underground.root, underground.original, underground.velocity = nil, nil, nil
end
-- Backtrack's resolver has an optional hold timeout. Off by default to keep
-- the existing Pin.Reta/Tomboy-style unlimited hold behavior intact.
function underground.holdAllowed(now, held, eligible)
    if not held then underground.holdStarted, underground.timedOut = nil, false; return false end
    if not eligible then underground.holdStarted = nil; return false end
    if not underground.limitEnabled then underground.holdStarted, underground.timedOut = nil, false; return true end
    if underground.timedOut then return false end
    if not underground.holdStarted then underground.holdStarted = now end
    if now - underground.holdStarted >= underground.timeout then underground.timedOut = true; return false end
    return true
end
movement:Toggle({Name = "Underground resolver (hold X)", Flag = "ug_resolver", Callback = function(v)
    underground.enabled = v
    if not v then underground.holdStarted, underground.timedOut = nil, false; restoreUnderground() end
end})
movement:Slider({Name = "Underground depth", Flag = "ug_depth", Min = 5, Max = 100, Default = 30, Callback = function(v) underground.depth = v end})
underground.timeout = 1
movement:Toggle({Name = "Limit underground hold", Flag = "ug_limit_enabled", Callback = function(v) underground.limitEnabled = v; underground.holdStarted, underground.timedOut = nil, false end})
movement:Slider({Name = "Underground hold timeout", Flag = "ug_limit_timeout", Min = 0.1, Max = 3, Decimal = 0.1, Default = 1, Ending = "s", Callback = function(v) underground.timeout = v end})
Library:Connection(RunService.Heartbeat, function()
    local now = os.clock()
    local held = UserInputService:IsKeyDown(Enum.KeyCode.X)
    local eligible = underground.enabled and not state.fly and not state.aaEnabled and not state.fakeLag and not (state.transformSpoof and (state.transformSpoof.position or state.transformSpoof.rotation)) and not manipulation.enabled and not tpKill.active and not (state.peek and state.peek.active) and not UserInputService:GetFocusedTextBox()
    local allowed = underground.holdAllowed(now, held, eligible)
    if underground.root and (not allowed or now - underground.started >= 0.1 or not Client.Character or underground.root.Parent ~= Client.Character) then restoreUnderground() end
    if not allowed or underground.root or now - underground.lastPulse < 0.12 then return end
    local root = Client.Character and Client.Character:FindFirstChild("HumanoidRootPart")
    local humanoid = Client.Character and Client.Character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health <= 0 then return end
    underground.root, underground.original, underground.velocity = root, root.CFrame, root.AssemblyLinearVelocity
    underground.started, underground.lastPulse = now, now
    root.CFrame = root.CFrame * CFrame.new(0, -underground.depth, 0)
    root.AssemblyLinearVelocity = Vector3.zero
end, "underground resolver")
-- Backtrack peek pulses, with hold keys, a time limit and explicit transform
-- ownership. These move the real local character and are server-dependent.
do
    local peek = {sky = false, target = false, skyHeight = 30, targetHeight = 50, timeout = 1, skyKey = Enum.KeyCode.Z, targetKey = Enum.KeyCode.V, active = false, armed = true, lastPulse = -math.huge}
    state.peek = peek
    function peek.restore()
        local root, saved, applied = peek.root, peek.saved, peek.applied
        pcall(function()
            local current = Client.Character and Client.Character:FindFirstChild("HumanoidRootPart")
            if root and current == root and root.Parent and saved and applied and (root.Position - applied.Position).Magnitude < 6 then root.CFrame = saved end
        end)
        peek.root, peek.saved, peek.applied = nil, nil, nil
    end
    function peek.stop()
        peek.restore(); peek.active, peek.mode = false, nil
    end
    function peek.update(now, skyHeld, targetHeld, blocked)
        if peek.root then peek.restore() end
        if not skyHeld and not targetHeld then peek.armed = true; peek.stop(); return end
        if blocked then peek.armed = false; peek.stop(); return end
        if peek.active and ((peek.mode == "sky" and (not peek.sky or not skyHeld)) or (peek.mode == "target" and (not peek.target or not targetHeld)) or now - peek.started >= peek.timeout) then peek.armed = false; peek.stop(); return end
        if not peek.active and peek.armed then
            local mode = peek.sky and skyHeld and "sky" or (peek.target and targetHeld and "target" or nil)
            if not mode then return end
            peek.mode, peek.active, peek.started, peek.armed = mode, true, now, false
        end
        if not peek.active or now - peek.lastPulse < 0.12 then return end
        local character = Client.Character
        local root = character and character:FindFirstChild("HumanoidRootPart")
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        local target = peek.mode == "target" and targeting.currentTarget or nil
        if not root or not humanoid or humanoid.Health <= 0 or (peek.mode == "target" and (not target or not target.Parent)) then peek.stop(); return end
        local ok = pcall(function()
            local saved = root.CFrame
            local destination = peek.mode == "sky" and (saved + Vector3.new(0, peek.skyHeight, 0)) or (CFrame.new(target.Position + Vector3.new(0, peek.targetHeight, 0)) * saved.Rotation)
            peek.root, peek.saved, peek.applied = root, saved, destination
            root.CFrame = destination
        end)
        if not ok then peek.stop() else peek.lastPulse = now end
    end
    movement:Toggle({Name = "Sky peek (hold key)", Flag = "sky_peek", Callback = function(v) peek.sky = v; if not v and peek.mode == "sky" then peek.stop() end end})
    movement:Slider({Name = "Sky peek height", Flag = "sky_peek_height", Min = 10, Max = 300, Default = 30, Callback = function(v) peek.skyHeight = v end})
    movement:Label({Message = "Sky peek key"}):Keybind({Default = Enum.KeyCode.Z, UseMode = false, Flag = "sky_peek_key", Callback = function(v) peek.skyKey = v end})
    movement:Toggle({Name = "Target peek (hold key)", Flag = "target_peek", Callback = function(v) peek.target = v; if not v and peek.mode == "target" then peek.stop() end end})
    movement:Slider({Name = "Target peek height", Flag = "target_peek_height", Min = 1, Max = 300, Default = 50, Callback = function(v) peek.targetHeight = v end})
    movement:Label({Message = "Target peek key"}):Keybind({Default = Enum.KeyCode.V, UseMode = false, Flag = "target_peek_key", Callback = function(v) peek.targetKey = v end})
    movement:Slider({Name = "Peek hold timeout", Flag = "peek_timeout", Min = 0.1, Max = 3, Decimal = 0.1, Default = 1, Callback = function(v) peek.timeout = v end})
    movement:Label({Message = "Peek moves your character; may be rejected or unsafe"})
    Library:Connection(RunService.Heartbeat, function()
        local blocked = state.fly or state.aaEnabled or state.fakeLag or (state.transformSpoof and (state.transformSpoof.position or state.transformSpoof.rotation)) or manipulation.enabled or tpKill.active or underground.root ~= nil or state.freecamOn or UserInputService:GetFocusedTextBox() ~= nil
        peek.update(os.clock(), UserInputService:IsKeyDown(peek.skyKey), UserInputService:IsKeyDown(peek.targetKey), blocked)
    end, "peek pulses")
end
-- Pin.Reta uses the normal Roblox zoom camera and aligns the root to the
-- camera's horizontal look direction. Subject the camera to the live head so
-- animated head movement and respawns are followed as well.
local thirdPerson = {enabled = false, distance = 10, original = nil, cameraSaved = nil, mouseSaved = nil}
function thirdPerson.releaseMouse()
    if thirdPerson.mouseSaved ~= nil then
        if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then UserInputService.MouseBehavior = thirdPerson.mouseSaved end
        thirdPerson.mouseSaved = nil
    end
end
function thirdPerson.releaseCamera()
    local saved = thirdPerson.cameraSaved
    if not saved then return end
    pcall(function()
        local camera = saved.camera
        local ownsSubject = camera.CameraSubject == saved.appliedSubject
        if ownsSubject then
            local subject = saved.subject
            if saved.character ~= Client.Character and subject and subject:IsDescendantOf(saved.character) then subject = nil end
            if not subject or not subject.Parent then
                subject = Client.Character and Client.Character:FindFirstChildOfClass("Humanoid") or nil
            end
            if subject then camera.CameraSubject = subject end
        end
        if ownsSubject and camera.CameraType == Enum.CameraType.Custom and saved.appliedType then camera.CameraType = saved.type end
    end)
    thirdPerson.cameraSaved = nil
end
local function restoreThirdPerson()
    if not state.freecamOn then thirdPerson.releaseMouse(); thirdPerson.releaseCamera() end
    local saved = thirdPerson.original
    if not saved then return end
    -- Set max before min to avoid invalid zoom ranges.
    Client.CameraMaxZoomDistance = math.max(Client.CameraMaxZoomDistance, saved.min, saved.max)
    Client.CameraMinZoomDistance = saved.min
    Client.CameraMaxZoomDistance = saved.max
    Client.CameraMode = saved.mode
    thirdPerson.original = nil
end
movement:Toggle({Name = "Third person", Flag = "third_person", Callback = function(v)
    thirdPerson.enabled = v
    if v and not thirdPerson.original then
        thirdPerson.original = {min = Client.CameraMinZoomDistance, max = Client.CameraMaxZoomDistance, mode = Client.CameraMode}
    elseif not v then restoreThirdPerson() end
end})
movement:Slider({Name = "Third person distance", Flag = "third_person_distance", Min = 0, Max = 50, Decimal = 0.1, Default = 10, Callback = function(v) thirdPerson.distance = v end})
function thirdPerson.update()
    if not thirdPerson.enabled then return end
    -- Freecam owns camera type, subject and mouse until it is turned off.
    if state.freecamOn then return end
    Client.CameraMode = Enum.CameraMode.Classic
    Client.CameraMaxZoomDistance = math.max(Client.CameraMaxZoomDistance, thirdPerson.distance)
    Client.CameraMinZoomDistance = thirdPerson.distance
    Client.CameraMaxZoomDistance = thirdPerson.distance
    if state.spectating or Library.UI.Viewing then
        thirdPerson.releaseMouse()
        thirdPerson.releaseCamera()
        return
    end
    local camera, character = Workspace.CurrentCamera, Client.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local head = character and character:FindFirstChild("Head")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not camera or not humanoid or humanoid.Health <= 0 then thirdPerson.releaseMouse(); return end
    local subject = head and head:IsA("BasePart") and head or humanoid
    if thirdPerson.cameraSaved and thirdPerson.cameraSaved.camera ~= camera then thirdPerson.releaseCamera() end
    if not thirdPerson.cameraSaved then
        thirdPerson.cameraSaved = {camera = camera, type = camera.CameraType, subject = camera.CameraSubject, character = character}
    end
    local saved = thirdPerson.cameraSaved
    camera.CameraSubject = subject
    saved.appliedSubject = subject
    if camera.CameraType ~= Enum.CameraType.Custom then camera.CameraType = Enum.CameraType.Custom; saved.appliedType = true end
    -- As in Pin.Reta, let the menu or text inputs use the mouse normally.
    if not Library.UI.Faded or UserInputService:GetFocusedTextBox() then thirdPerson.releaseMouse(); return end
    if thirdPerson.mouseSaved == nil then thirdPerson.mouseSaved = UserInputService.MouseBehavior end
    UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
    -- Avoid fighting transform-owning options and skip vertical look vectors.
    if root and not state.fly and not state.aaEnabled and not state.fakeLag and not (state.transformSpoof and (state.transformSpoof.position or state.transformSpoof.rotation)) and not manipulation.enabled and not tpKill.active and not underground.root and not (state.peek and state.peek.active) then
        local look = camera.CFrame.LookVector
        local horizontal = Vector3.new(look.X, 0, look.Z)
        if horizontal.Magnitude > 0.001 then root.CFrame = CFrame.new(root.Position, root.Position + horizontal) end
    end
end
Library:Connection(RunService.RenderStepped, thirdPerson.update, "third person")

-- Local camera only; disabling restores the captured camera and mouse state.
local freecam = {enabled = false, speed = 50, saved = nil, pitch = 0, yaw = 0, frame = nil, showDistance = true}
local freecamDistance = drawingSupported and drawing("Text", {Center = true, Visible = false, Outline = true}) or nil
-- Pin.Reta's optional real-character ghost and streaming focus. Focus is only
-- restored if it is still ours, so another system's later change is preserved.
function freecam.clearGhost()
    if freecam.ghost then pcall(function() freecam.ghost:Destroy() end) end
    freecam.ghost, freecam.ghostCharacter = nil, nil
end
function freecam.clearFocus()
    if freecam.focus then
        pcall(function() if Client.ReplicationFocus == freecam.focus then Client.ReplicationFocus = freecam.previousFocus end end)
        pcall(function() freecam.focus:Destroy() end)
    end
    freecam.focus, freecam.previousFocus = nil, nil
end
function freecam.ensureGhost()
    local char = Client.Character
    if not freecam.showGhost or not char then freecam.clearGhost(); return end
    if freecam.ghost and freecam.ghostCharacter == char and freecam.ghost.Parent then
        pcall(function() freecam.ghost:PivotTo(char:GetPivot()) end)
        return
    end
    freecam.clearGhost()
    if os.clock() - (freecam.lastGhostAttempt or -math.huge) < 3 then return end
    freecam.lastGhostAttempt = os.clock()
    local wasArchivable = char.Archivable
    local ok, ghost = pcall(function() char.Archivable = true; return char:Clone() end)
    char.Archivable = wasArchivable
    if not ok or not ghost then return end
    local built = pcall(function()
        ghost.Name = "FreecamGhost_ESP_IGNORE"
        for _, object in ipairs(ghost:GetDescendants()) do
            if object:IsA("BasePart") then
                object.Anchored, object.CanCollide, object.CanTouch, object.CanQuery = true, false, false, false
                object.Material, object.Color, object.Transparency = Enum.Material.ForceField, state.color, 0.45
            elseif object:IsA("Humanoid") or object:IsA("Script") or object:IsA("LocalScript") or object:IsA("ModuleScript") or object:IsA("Tool") or object:IsA("Accessory") or object:IsA("Decal") or object:IsA("Texture") or object:IsA("SurfaceAppearance") then object:Destroy() end
        end
        ghost.Parent = Workspace.Terrain
        ghost:PivotTo(char:GetPivot())
    end)
    if built then freecam.ghost, freecam.ghostCharacter = ghost, char else pcall(function() ghost:Destroy() end) end
end
function freecam.ensureFocus()
    if not freecam.stream then freecam.clearFocus(); return end
    if freecam.focus then
        -- Don't overwrite a focus that another feature has since taken over.
        local ok, current = pcall(function() return Client.ReplicationFocus end)
        if not ok or current ~= freecam.focus or not freecam.focus.Parent then freecam.clearFocus(); freecam.stream = false; return end
    else
        local ok, previous = pcall(function() return Client.ReplicationFocus end)
        if not ok then freecam.stream = false; warn("[Overtonight] ReplicationFocus is unavailable"); return end
        local focus = Instance.new("Part")
        focus.Name, focus.Size, focus.Transparency = "OvertonightFreecamFocus", Vector3.new(0.1, 0.1, 0.1), 1
        focus.Anchored, focus.CanCollide, focus.CanTouch, focus.CanQuery = true, false, false, false
        focus.CFrame, focus.Parent = freecam.frame, Workspace.Terrain
        local changed = pcall(function() Client.ReplicationFocus = focus end)
        if not changed then focus:Destroy(); freecam.stream = false; warn("[Overtonight] Cannot set ReplicationFocus"); return end
        freecam.focus, freecam.previousFocus = focus, previous
    end
    freecam.focus.CFrame = freecam.frame
    if not freecam.streamPending and os.clock() - (freecam.lastStream or -math.huge) >= 1 then
        freecam.lastStream, freecam.streamPending = os.clock(), true
        local position = freecam.frame.Position
        task.spawn(function()
            pcall(function() Client:RequestStreamAroundAsync(position, 0.5) end)
            freecam.streamPending = false
        end)
    end
end

local function stopFreecam()
    local saved = freecam.saved
    freecam.enabled, state.freecamOn = false, false
    freecam.clearGhost(); freecam.clearFocus()
    if freecamDistance then freecamDistance.Visible = false end
    if saved then
        pcall(function()
            if saved.camera.Parent then
                saved.camera.CameraType, saved.camera.CameraSubject, saved.camera.CFrame = saved.type, saved.subject, saved.frame
            end
            UserInputService.MouseBehavior = saved.mouse
        end)
    end
    freecam.saved, freecam.frame = nil, nil
    if not thirdPerson.enabled then thirdPerson.releaseMouse(); thirdPerson.releaseCamera() end
end
movement:Toggle({Name = "Free camera", Flag = "freecam", Callback = function(v)
    if not v then stopFreecam(); return end
    local camera = Workspace.CurrentCamera
    if not camera then warn("[gamesense] No camera available for freecam"); Library.Flags.freecam:Set(false); return end
    freecam.saved = {camera = camera, type = camera.CameraType, subject = camera.CameraSubject, frame = camera.CFrame, mouse = UserInputService.MouseBehavior}
    local pitch, yaw = camera.CFrame:ToOrientation()
    freecam.pitch, freecam.yaw, freecam.frame, freecam.enabled = pitch, yaw, camera.CFrame, true
    state.freecamOn = true
    camera.CameraType = Enum.CameraType.Scriptable
end})
movement:Toggle({Name = "Freecam distance to character", Flag = "freecam_distance", Default = true, Callback = function(v) freecam.showDistance = v end})
movement:Toggle({Name = "Freecam visibility from character", Flag = "freecam_original_visibility", Callback = function(v) state.freecamVisOriginal = v end})
movement:Toggle({Name = "Freecam character ghost", Flag = "freecam_ghost", Callback = function(v) freecam.showGhost = v; if not v then freecam.clearGhost() end end})
movement:Toggle({Name = "Stream around freecam", Flag = "freecam_stream", Callback = function(v) freecam.stream = v; if not v then freecam.clearFocus() end end})
movement:Slider({Name = "Free camera speed", Flag = "freecam_speed", Min = 10, Max = 575, Default = 50, Callback = function(v) freecam.speed = v end})
Library:Connection(RunService.RenderStepped, function(dt)
    if not freecam.enabled then return end
    local camera = Workspace.CurrentCamera
    if not camera or camera ~= freecam.saved.camera then Library.Flags.freecam:Set(false); return end
    local focused = UserInputService:GetFocusedTextBox() ~= nil
    local rotating = not focused and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    UserInputService.MouseBehavior = rotating and Enum.MouseBehavior.LockCurrentPosition or freecam.saved.mouse
    if rotating then
        local delta = UserInputService:GetMouseDelta()
        freecam.yaw -= delta.X * 0.005
        freecam.pitch = math.clamp(freecam.pitch - delta.Y * 0.005, -math.pi / 2 + 0.01, math.pi / 2 - 0.01)
    end
    local orientation = CFrame.fromOrientation(freecam.pitch, freecam.yaw, 0)
    local move = Vector3.zero
    if not focused then
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += orientation.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= orientation.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += orientation.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= orientation.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.E) or UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
        if UserInputService:IsKeyDown(Enum.KeyCode.Q) or UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end
    end
    if move.Magnitude > 0 then move = move.Unit end
    freecam.frame = CFrame.new(freecam.frame.Position + move * freecam.speed * math.min(dt, 0.1)) * orientation
    camera.CameraType, camera.CFrame = Enum.CameraType.Scriptable, freecam.frame
    if freecamDistance then
        local root = Client.Character and Client.Character:FindFirstChild("HumanoidRootPart")
        freecamDistance.Visible = false
        if root and freecam.showDistance then
            local point, visible = camera:WorldToViewportPoint(root.Position)
            if visible and point.Z > 0 then
                freecamDistance.Text = string.format("%d studs", math.floor((root.Position - camera.CFrame.Position).Magnitude))
                freecamDistance.Position = Vector2.new(point.X, point.Y)
                freecamDistance.Size, freecamDistance.Font, freecamDistance.Color = state.fontSize, state.espFont, state.color
                freecamDistance.Visible = true
            end
        end
    end
end, "free camera")
Library:Connection(RunService.Heartbeat, function()
    if not freecam.enabled or not freecam.frame then return end
    freecam.ensureGhost()
    freecam.ensureFocus()
    if Library.Flags.freecam_stream and Library.Flags.freecam_stream:Get() and not freecam.stream then Library.Flags.freecam_stream:Set(false) end
end, "free camera ghost and streaming")
local lastBunnyHop = 0
Library:Connection(RunService.Heartbeat, function()
    if not state.bunnyhop or UserInputService:GetFocusedTextBox() or not UserInputService:IsKeyDown(Enum.KeyCode.Space) or os.clock() - lastBunnyHop < 0.5 then return end
    local character = Client.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if root and humanoid and humanoid.Health > 0 and humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then
        root.AssemblyLinearVelocity = Vector3.new(0, state.bunnyPower, 0)
        lastBunnyHop = os.clock()
    end
end, "Pin.Reta bunnyhop")
local waterPlatform
local waterRayParams = RaycastParams.new()
waterRayParams.FilterType = Enum.RaycastFilterType.Include
waterRayParams.FilterDescendantsInstances = {Workspace.Terrain}
waterRayParams.IgnoreWater = false
local function clearWaterPlatform()
    if waterPlatform then waterPlatform:Destroy(); waterPlatform = nil end
end
Library:Connection(RunService.Heartbeat, function(dt)
    local character = Client.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local camera = Workspace.CurrentCamera
    if state.fly and root and humanoid and humanoid.Health > 0 and camera then
        local look = camera.CFrame.LookVector
        local forward = Vector3.new(look.X, 0, look.Z)
        local direction = Vector3.zero
        if not UserInputService:GetFocusedTextBox() then
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then direction += forward end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction -= forward end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction += Vector3.new(-forward.Z, 0, forward.X) end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then direction += Vector3.new(forward.Z, 0, -forward.X) end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction += Vector3.yAxis end
            if UserInputService:IsKeyDown(Enum.KeyCode[state.flyDescendKey or "LeftControl"]) then direction -= Vector3.yAxis end
        end
        if direction.Magnitude > 0 then direction = direction.Unit end
        root.CFrame += Vector3.new(direction.X * state.flySpeed, direction.Y * state.flyVerticalSpeed, direction.Z * state.flySpeed) * (state.flyMultiplier or 1) * dt
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then part.AssemblyLinearVelocity = Vector3.zero end
        end
    end
    if state.noFall and root and humanoid and humanoid:GetState() == Enum.HumanoidStateType.Freefall and root.AssemblyLinearVelocity.Y < -12.5 then
        humanoid:ChangeState(Enum.HumanoidStateType.Landed)
    end
    if state.walkWater and root then
        local result = Workspace:Raycast(root.Position, Vector3.new(0, -10, 0), waterRayParams)
        if result and result.Material == Enum.Material.Water then
            if not waterPlatform then
                waterPlatform = Instance.new("Part")
                waterPlatform.Name = "GamesenseWaterPlatform"
                waterPlatform.Transparency, waterPlatform.Size = 1, Vector3.new(10, 1, 10)
                waterPlatform.Anchored, waterPlatform.CanCollide = true, true
                waterPlatform.CanTouch, waterPlatform.CanQuery = false, false
                waterPlatform.Parent = Workspace:FindFirstChild("NoCollision") or Workspace
            end
            waterPlatform.Position = result.Position
        else clearWaterPlatform() end
    else clearWaterPlatform() end
end, "Project Delta movement")

-- Pin.Reta streaming and detector checks use replicated UAC/status data only.
-- Signals are heuristics, not evidence that a player is staff or cheating.
local detectors = {stream = false, mods = false, suspicious = false, lastScan = 0, lastStream = 0}
local detectorAlerts, streamRequests, pendingDetectorAlerts = {}, {}, {}
local detectorSection = Settings:Section({Name = "Streaming and detectors", Side = "Left", Fill = true})
detectorSection:Toggle({Name = "Request streamed players", Flag = "force_render", Callback = function(v) detectors.stream = v end})
detectorSection:Toggle({Name = "Staff signals (unverified)", Flag = "mod_detector", Callback = function(v) detectors.mods = v end})
detectorSection:Toggle({Name = "Suspicious statistics", Flag = "cheat_detector", Callback = function(v) detectors.suspicious = v end})
detectorSection:Label({Message = "Indicators are not proof"})
local function detectorAlert(player, reason)
    local key = tostring(player.UserId) .. ":" .. reason
    if detectorAlerts[key] then return end
    detectorAlerts[key] = true
    table.insert(pendingDetectorAlerts, player.Name .. ": " .. reason)
end
Library:Connection(RunService.Heartbeat, function()
    local now = os.clock()
    local replicated = ReplicatedStorage:FindFirstChild("Players")
    if not replicated then return end
    if detectors.stream and now - detectors.lastStream >= 0.5 then
        detectors.lastStream = now
        local root = Client.Character and Client.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local count = 0
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= Client and (not player.Character or not player.Character:FindFirstChild("HumanoidRootPart")) and now - (streamRequests[player] or -math.huge) >= 1.5 then
                    local data = replicated:FindFirstChild(player.Name)
                    local status = data and data:FindFirstChild("Status")
                    local uac = status and status:FindFirstChild("UAC")
                    local position = uac and uac:GetAttribute("LastVerifiedPos")
                    if typeof(position) == "Vector3" and (position - root.Position).Magnitude <= 12000 then
                        streamRequests[player] = now
                        task.spawn(function() pcall(function() Client:RequestStreamAroundAsync(position, 0.5) end) end)
                        count += 1
                        if count >= 3 then break end
                    end
                end
            end
        end
    end
    if (detectors.mods or detectors.suspicious) and now - detectors.lastScan >= 3 then
        detectors.lastScan = now
        local report = ReplicatedStorage:FindFirstChild("ReportList")
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Client then
                local data = replicated:FindFirstChild(player.Name)
                local status = data and data:FindFirstChild("Status")
                if detectors.mods then
                    local variables = status and status:FindFirstChild("GameplayVariables")
                    local premium = variables and variables:GetAttribute("PremiumLevel")
                    if type(premium) == "number" and premium >= 4 then detectorAlert(player, "high premium level") end
                end
                if detectors.suspicious then
                    local journey = status and status:FindFirstChild("Journey")
                    local wipe = journey and journey:FindFirstChild("WipeStatistics")
                    local kills = wipe and tonumber(wipe:GetAttribute("Kills")) or 0
                    local deaths = wipe and tonumber(wipe:GetAttribute("Deaths")) or 0
                    if kills >= 15 and kills / math.max(deaths, 1) >= 5 then detectorAlert(player, "high K/D") end
                    local mostWanted = report and report:FindFirstChild("MostWanted")
                    local recent = report and report:FindFirstChild("Recent")
                    local entry = (mostWanted and mostWanted:FindFirstChild(player.Name)) or (recent and recent:FindFirstChild(player.Name))
                    if entry then
                        local hsr = tonumber(entry:GetAttribute("HSR")) or 0
                        local flags = tonumber(entry:GetAttribute("TotalFlags")) or 0
                        local age = tonumber(entry:GetAttribute("Age")) or 0
                        if kills >= 15 and hsr >= 95 then detectorAlert(player, "high headshot ratio") end
                        if flags >= 75 and age <= 50 then detectorAlert(player, "report-list flags") end
                    end
                end
            end
        end
        if #pendingDetectorAlerts > 0 then
            local count = #pendingDetectorAlerts
            local message = pendingDetectorAlerts[1]
            if count > 1 then message ..= " (and " .. tostring(count - 1) .. " more)" end
            Library:Notify({Message = message .. " — unverified", Delay = 6})
            table.clear(pendingDetectorAlerts)
        end
    end
end, "Project Delta streaming and detectors")
Library:Connection(Players.PlayerRemoving, function(player) streamRequests[player] = nil end, "stream request cleanup")

if Library then Library.OVXStage = "ESP" end
local visual = Visuals:Section({Name = "Player ESP", Fill = true})
visual = state.organizeSection(Visuals, visual, {
    {name = "NPC ESP", side = "Left", patterns = {"npc_", "npc "}},
})
visual:Toggle({Name = "Enabled", Flag = "esp", Callback = function(v) state.esp = v end})
visual:Toggle({Name = "NPCs (AiZones)", Flag = "npc_esp", Callback = function(v) state.npcs = v end})
do
    local bot = state.botEsp
    bot.settings = {names = true, distance = true, health = true, weapon = true, outline = true, espBox = false, espBoxFill = false, espBoxOutline = false, espHealthBar = false, espSkeleton = false, espChams = false, espChamsVisible = false}
    bot.color = Color3.fromRGB(255, 255, 255)
    visual:Toggle({Name = "Separate NPC settings", Flag = "npc_separate", Callback = function(v) bot.separate = v end})
    -- Off by default: retain the existing shared player/NPC range and infinity.
    bot.rangeEnabled, bot.range = false, 1000
    visual:Toggle({Name = "Separate NPC render distance", Flag = "npc_range_enabled", Callback = function(v) bot.rangeEnabled = v end})
    visual:Slider({Name = "NPC render distance", Flag = "npc_range", Min = 50, Max = 3000, Default = 1000, Ending = " studs", Callback = function(v) bot.range = v end})
    visual:Label({Message = "Separate NPC range overrides infinite range for NPCs only."})
    for _, spec in ipairs({{"Names", "names"}, {"Distance", "distance"}, {"Health number", "health"}, {"Weapon", "weapon"}, {"Text outline", "outline"}, {"Boxes", "espBox"}, {"Box fill", "espBoxFill"}, {"Box outline", "espBoxOutline"}, {"Health bar", "espHealthBar"}, {"Skeleton", "espSkeleton"}, {"Chams", "espChams"}, {"Chams visible only", "espChamsVisible"}}) do
        local label, key = spec[1], spec[2]
        visual:Toggle({Name = "NPC " .. label, Flag = "npc_style_" .. key, Default = bot.settings[key], Callback = function(v) bot.settings[key] = v end})
    end
    visual:Label({Message = "NPC color"}):ColorPicker({Flag = "npc_style_color", Default = bot.color, Callback = function(v) bot.color = v end})
    -- Independent flat component colors are an opt-in extension of the
    -- shared NPC renderer; gradients and effects retain their own colors.
    bot.componentColors, bot.useComponentColors = {}, false
    function bot.colorFor(key, fallback)
        return bot.separate and bot.useComponentColors and bot.componentColors[key] or fallback
    end
    visual:Toggle({Name = "Separate NPC component colors", Flag = "npc_component_enabled", Callback = function(v) bot.useComponentColors = v end})
    for _, spec in ipairs({{"Name", "name"}, {"Second name", "secondaryName"}, {"Distance", "distance"}, {"Weapon", "weapon"}, {"Health number", "health"}, {"Box", "box"}, {"Box fill", "boxFill"}, {"Skeleton", "skeleton"}, {"Chams fill", "chamsFill"}, {"Chams outline", "chamsOutline"}}) do
        local label, key = spec[1], spec[2]
        bot.componentColors[key] = Color3.fromRGB(255, 255, 255)
        visual:Label({Message = "NPC " .. label .. " color"}):ColorPicker({Flag = "npc_component_" .. key, Default = bot.componentColors[key], Callback = function(v) bot.componentColors[key] = v end})
    end
    visual:Label({Message = "Requires separate NPC settings; gradients and effects use their own colors."})
    bot.componentOpacity, bot.useComponentOpacity = {}, false
    function bot.opacityFor(key, fallback)
        local value = bot.separate and bot.useComponentOpacity and bot.componentOpacity[key]
        if value == nil or value == false then return fallback end
        return value
    end
    visual:Toggle({Name = "Separate NPC component opacity", Flag = "npc_opacity_enabled", Callback = function(v) bot.useComponentOpacity = v end})
    for _, spec in ipairs({{"Name", "name", 100}, {"Second name", "secondaryName", 100}, {"Distance", "distance", 100}, {"Weapon", "weapon", 100}, {"Health number", "health", 100}, {"Box", "box", 100}, {"Box fill", "boxFill", 50}, {"Skeleton", "skeleton", 100}}) do
        local label, key, default = spec[1], spec[2], spec[3]
        bot.componentOpacity[key] = default / 100
        visual:Slider({Name = "NPC " .. label .. " opacity", Flag = "npc_opacity_" .. key, Min = 0, Max = 100, Default = default, Ending = "%", Callback = function(v) bot.componentOpacity[key] = v / 100 end})
    end
    visual:Label({Message = "NPC opacity needs separate settings; gradients and effects keep shared opacity."})

end
-- Share the replicated equipped-item and icon lookup with the preview and live ESP.
function state.espWeaponName(character, player, isNpc)
    local tool = character:FindFirstChildOfClass("Tool")
    local name = tool and tool.Name
    local holding = character:FindFirstChild("Holding")
    if holding and holding:IsA("ObjectValue") and holding.Value then name = holding.Value.Name end
    local players = not isNpc and player and ReplicatedStorage:FindFirstChild("Players")
    local data = players and players:FindFirstChild(player.Name)
    local status = data and data:FindFirstChild("Status")
    local vars = status and status:FindFirstChild("GameplayVariables")
    local equipped = vars and vars:FindFirstChild("EquippedTool")
    if equipped and equipped:IsA("ObjectValue") and equipped.Value then name = equipped.Value.Name end
    return name
end
function state.espWeaponIconAsset(weaponName)
    local list = weaponName and ReplicatedStorage:FindFirstChild("ItemsList")
    local item = list and list:FindFirstChild(weaponName)
    local props = item and item:FindFirstChild("ItemProperties")
    local image = props and props:FindFirstChild("ItemIcon")
    if image then
        local ok, asset = pcall(function()
            if image:IsA("ImageLabel") or image:IsA("ImageButton") then return image.Image end
            if image:IsA("StringValue") then return image.Value end
        end)
        if ok then return asset end
    end
end
-- A local, illustrative preview: it never creates a player or changes ESP state.
-- Registry-backed preview adapters read the existing state; the live renderer
-- remains authoritative. World objects and advanced effects need adapters.
;(function()
    if Library.NewUI then return end
    -- Preview is optional: failure to create a viewport must not abort the
    -- remaining ESP controls, feature initialization, or loading screen.
    local ok, err = pcall(function()
    local preview = {enabled = false, kind = "Player", elapsed = 0, angle = 0, speed = 20, zoom = 1, resources = {}, featureState = {}, source = nil, clone = nil, listeners = {}, features = {}, order = {}}
    Library.ESPPreview = preview

    -- ESPFeatureRegistry: providers declare settings, eligibility and a render
    -- callback. Registration is explicit; arbitrary legacy code is not guessed.
    function preview:RegisterFeature(def)
        if self.destroyed then return false, "Preview destroyed" end
        if type(def) ~= "table" or type(def.id) ~= "string" or def.id == "" or type(def.renderPreview) ~= "function" or type(def.getSettings) ~= "function" or type(def.supports) ~= "table" then
            return false, "Expected id, supports, getSettings and renderPreview"
        end
        if self.features[def.id] then return false, "Duplicate feature id" end
        self.features[def.id] = def
        table.insert(self.order, def.id)
        for _, listener in pairs(self.listeners) do pcall(listener, "registered", def.id, def) end
        return true
    end
    function preview:UnregisterFeature(id)
        local def = self.features[id]
        if not def then return false end
        if def.cleanup then pcall(def.cleanup, self.resources[id]) end
        for _, object in pairs(self.resources[id] or {}) do pcall(function() object:Destroy() end) end
        self.resources[id], self.featureState[id], self.features[id] = nil, nil, nil
        local index = table.find(self.order, id); if index then table.remove(self.order, index) end
        for _, listener in pairs(self.listeners) do pcall(listener, "removed", id, def) end
        return true
    end
    function preview:Subscribe(callback)
        if type(callback) ~= "function" then return function() end end
        local token = {}; self.listeners[token] = callback
        return function() self.listeners[token] = nil end
    end
    function preview:SetCustomModel(model, entityType)
        if self.destroyed then return false end
        local ok, valid = pcall(function() return model == nil or (model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") ~= nil) end)
        if not ok or not valid then return false end
        self.customModel, self.customType, self.source = model, entityType == "NPC" and "NPC" or "Player", nil
        return true
    end
    function preview:SetNPCModel(model)
        if self.destroyed then return false end
        local ok, valid = pcall(function() return model == nil or (model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") ~= nil) end)
        if not ok or not valid then return false end
        self.npcModel, self.source = model, nil
        return true
    end
    local controls = Visuals:Section({Name = "ESP preview", Side = "Right", Fill = true})
    controls:Toggle({Name = "Show ESP preview", Flag = "esp_preview_enabled", Callback = function(v) preview.enabled = v end})
    controls:Dropdown({Name = "Preview type", Flag = "esp_preview_type", Content = {"Player", "NPC", "Custom"}, Default = "Player", Callback = function(v) preview.kind = v; preview.source = nil end})
    controls:Slider({Name = "Preview rotation speed", Flag = "esp_preview_speed", Min = 0, Max = 90, Default = 20, Callback = function(v) preview.speed = v end})
    controls:Slider({Name = "Preview zoom", Flag = "esp_preview_zoom", Min = 0.5, Max = 2, Decimal = 0.05, Default = 1, Callback = function(v) preview.zoom = v end})
    controls:Label({Message = "Player uses the selected player or your character; NPC uses detected models."})
    controls:Label({Message = "Separate ESP colors enables per-component colors; separate NPC settings use NPC color."})
    local panel = Library:CreateObject("Frame", {
        Name = "ESPPreview", Size = UDim2.fromOffset(220, 290), BackgroundColor3 = Color3.fromRGB(21, 17, 29),
        BorderColor3 = Color3.fromRGB(111, 65, 154), Visible = false, ZIndex = 200, Parent = Library.UI.ScreenGUI,
    }, true)
    preview.panel = panel
    local title = Instance.new("TextLabel")
    title.Size, title.Position, title.BackgroundTransparency = UDim2.new(1, -12, 0, 20), UDim2.fromOffset(6, 4), 1
    title.Text, title.TextSize, title.TextColor3, title.Font, title.ZIndex, title.Parent = "ESP PREVIEW", 12, Color3.fromRGB(222, 205, 240), Enum.Font.GothamBold, 201, panel
    local viewport = Instance.new("ViewportFrame")
    viewport.Name, viewport.Position, viewport.Size = "ESPPreviewViewport", UDim2.fromOffset(6, 28), UDim2.new(1, -12, 1, -34)
    viewport.BackgroundColor3, viewport.BorderSizePixel, viewport.ZIndex, viewport.Parent = Color3.fromRGB(15, 13, 20), 0, 201, panel
    viewport.Ambient, viewport.LightColor, viewport.LightDirection = Color3.fromRGB(170, 170, 170), Color3.new(1, 1, 1), Vector3.new(-1, -1, -1)
    local world = Instance.new("WorldModel"); world.Parent = viewport
    local camera = Instance.new("Camera"); camera.FieldOfView, camera.Parent = 45, viewport; viewport.CurrentCamera = camera
    local layer = Instance.new("Frame")
    layer.Name, layer.Position, layer.Size, layer.BackgroundTransparency, layer.ClipsDescendants, layer.ZIndex, layer.Parent = "PreviewOverlay", viewport.Position, viewport.Size, 1, true, 202, panel
    local notice = Instance.new("TextLabel")
    notice.Size, notice.BackgroundTransparency, notice.TextWrapped, notice.TextSize = UDim2.fromScale(1, 1), 1, true, 13
    notice.TextColor3, notice.Font, notice.ZIndex, notice.Parent = Color3.fromRGB(205, 190, 218), Enum.Font.SourceSans, 203, layer

    -- ESPPreviewProjection uses the viewport's actual GUI size, not the game
    -- camera's viewport size. Points behind the camera are rejected.
    function preview.project(position)
        local size = viewport.AbsoluteSize
        if size.X <= 0 or size.Y <= 0 then return nil end
        local point = camera.CFrame:PointToObjectSpace(position)
        local depth = -point.Z
        if depth <= 0.01 then return nil end
        local focal = size.Y / (2 * math.tan(math.rad(camera.FieldOfView) / 2))
        return Vector2.new(size.X / 2 + point.X * focal / depth, size.Y / 2 - point.Y * focal / depth)
    end
    function preview.bounds(model)
        local frame, size = model:GetBoundingBox()
        local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
        for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do
            local p = preview.project(frame * Vector3.new(size.X * x / 2, size.Y * y / 2, size.Z * z / 2))
            if not p then return nil end
            minX, minY, maxX, maxY = math.min(minX, p.X), math.min(minY, p.Y), math.max(maxX, p.X), math.max(maxY, p.Y)
        end end end
        return {x = minX, y = minY, w = maxX - minX, h = maxY - minY}
    end
    function preview.clearClone()
        if preview.clone then preview.clone:Destroy(); preview.clone = nil end
        preview.source, preview.tintParts, preview.tintActive = nil, nil, false
    end
    function preview.setSource(model)
        if preview.source == model and preview.clone and preview.clone.Parent then return true end
        preview.clearClone()
        if not model or not model.Parent then return false end
        local previous = model.Archivable
        local ok, copy = pcall(function() model.Archivable = true; return model:Clone() end)
        pcall(function() model.Archivable = previous end)
        if not ok or not copy then return false end
        local tintParts = {}
        for _, object in ipairs(copy:GetDescendants()) do
            if object:IsA("LuaSourceContainer") then object:Destroy()
            elseif object:IsA("BasePart") then
                object.Anchored = true; object.CanCollide = false
                if object.Name ~= "HumanoidRootPart" and object.Transparency < 1 then table.insert(tintParts, {part = object, color = object.Color}) end
            end
        end
        preview.tintParts = tintParts
        copy.Parent = world
        preview.source, preview.clone = model, copy
        return true
    end
    -- ESPEntityAdapter follows the live player's selected character and the
    -- existing AiZones proxy registry; explicit custom NPCs need not be there.
    function preview.entity()
        local model, player, kind
        if preview.kind == "Custom" then model, kind = preview.customModel, preview.customType or "Player"
        elseif preview.kind == "NPC" then
            kind = "NPC"; model = preview.npcModel and preview.npcModel.Parent and preview.npcModel or nil
            if not model then for candidate in pairs(state.botEsp.entries) do if candidate.Parent then model = candidate; break end end end
        else
            kind = "Player"; local selected = playerList and playerList:Get()
            player = selected and Players:FindFirstChild(selected) or nil
            player = player or Client; model = player.Character
        end
        if not model or not model.Parent then return nil end
        local humanoid = model:FindFirstChildOfClass("Humanoid")
        if not humanoid then return nil end
        return {Model = model, Humanoid = humanoid, RootPart = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or model.PrimaryPart,
            EntityType = kind, RigType = tostring(humanoid.RigType), DisplayName = player and player.DisplayName or model.Name, Player = player}
    end
    function preview.settings(entity)
        local npc = entity.EntityType == "NPC"
        local bot = state.botEsp
        return npc and bot.separate and bot.settings or state, npc and bot.separate and bot.color or nil, npc and state.npcs or (not npc and state.esp)
    end
    function preview.object(id, key, class)
        if class ~= "Frame" and class ~= "TextLabel" and class ~= "ImageLabel" then error("Unsupported preview GUI class: " .. tostring(class)) end
        local group = preview.resources[id]
        if not group then group = {}; preview.resources[id] = group end
        local object = group[key]
        if not object then
            object = Instance.new(class); object.Name = "Preview_" .. id .. "_" .. key
            object.ZIndex, object.Visible, object.Parent = 204, false, layer
            group[key] = object
        end
        return object
    end
    function preview.restoreTint()
        if not preview.tintActive then return end
        for _, entry in ipairs(preview.tintParts or {}) do pcall(function() if entry.part.Parent then entry.part.Color = entry.color end end) end
        preview.tintActive = false
    end
    local function colorFor(ctx, key)
        if ctx.botColor then
            return state.botEsp and state.botEsp.colorFor and state.botEsp.colorFor(key, ctx.botColor) or ctx.botColor
        end
        return (state.espColor and state.espColor(key)) or state.color
    end
    local function opacityFor(ctx, key, fallback)
        if ctx.botColor and state.botEsp and state.botEsp.opacityFor then return state.botEsp.opacityFor(key, fallback) end
        return fallback
    end
    local function text(ctx, key, value, x, y)
        local label = ctx.object(key, "TextLabel")
        local styleKey = key
        local style = state.espStyles and state.espStyles[styleKey]
        label.BackgroundTransparency, label.Size, label.Position = 1, UDim2.fromOffset(160, 18), UDim2.fromOffset(x - 80, y)
        label.Text = state.formatEspCase and state.formatEspCase(value) or value
        label.TextColor3, label.TextTransparency, label.TextSize = colorFor(ctx, styleKey), 1 - opacityFor(ctx, styleKey, style and style.opacity or 1), state.fontSize
        local font = style and style.font or state.espFont or 0
        label.Font = ({[0] = Enum.Font.SourceSans, [1] = Enum.Font.Arial, [2] = Enum.Font.Code, [3] = Enum.Font.Code})[font] or Enum.Font.SourceSans
        label.TextStrokeTransparency, label.TextStrokeColor3 = ctx.settings.outline and style and style.outline and 0 or 1, style and style.outlineColor or Color3.new()
        label.Visible = true
    end
    local function register(id, name, fn)
        preview:RegisterFeature({id = id, name = name, category = "Character ESP", supports = {Player = true, NPC = true}, getSettings = function(ctx) return ctx.settings end, renderPreview = fn})
    end
    register("box", "Box", function(ctx, settings)
        local r = ctx.bounds
        local function edge(key, x, y, w, h, color, opacity, z)
            local line = ctx.object(key, "Frame")
            line.Position, line.Size, line.BorderSizePixel = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 0
            line.BackgroundColor3, line.BackgroundTransparency, line.ZIndex, line.Visible = color, 1 - math.clamp(opacity, 0, 1), z, true
        end
        if settings.espBoxFill then
            if state.espFillGradient then
                for i = 1, 12 do
                    local color = state.espFillGradientTop:Lerp(state.espFillGradientBottom, (i - 0.5) / 12)
                    edge("fill_" .. i, r.x, r.y + r.h * (i - 1) / 12, r.w, r.h / 12 + 0.5, color, state.espGradientOpacity("fill", (i - 0.5) / 12), 203)
                end
            else edge("fill", r.x, r.y, r.w, r.h, colorFor(ctx, "boxFill"), opacityFor(ctx, "boxFill", state.espFillAlpha), 203) end
        end
        if not settings.espBox then return end
        if state.espBoxGlow then
            for i = 1, 5 do
                local d = i * (state.espBoxGlowSize or 5) / 5
                local color, opacity = state.espBoxGlowColor, (state.espBoxGlowOpacity or 0.5) * (1 - (i - 1) / 5)
                edge("glow_top_" .. i, r.x - d, r.y - d, r.w + d * 2, 1, color, opacity, 203)
                edge("glow_bottom_" .. i, r.x - d, r.y + r.h + d, r.w + d * 2, 1, color, opacity, 203)
                edge("glow_left_" .. i, r.x - d, r.y - d, 1, r.h + d * 2, color, opacity, 203)
                edge("glow_right_" .. i, r.x + r.w + d, r.y - d, 1, r.h + d * 2, color, opacity, 203)
            end
        end
        if settings.espBoxOutline then
            local style = state.espStyles and state.espStyles.boxOutline
            local color, opacity = style and style.outlineColor or Color3.new(0, 0, 0), style and style.opacity or 1
            edge("outline_top", r.x - 1, r.y - 1, r.w + 2, 3, color, opacity, 203)
            edge("outline_bottom", r.x - 1, r.y + r.h - 2, r.w + 2, 3, color, opacity, 203)
            edge("outline_left", r.x - 1, r.y, 3, r.h, color, opacity, 203)
            edge("outline_right", r.x + r.w - 2, r.y, 3, r.h, color, opacity, 203)
        end
        local opacity = opacityFor(ctx, "box", state.espBoxAlpha)
        if state.espBoxGradient then
            edge("top", r.x, r.y, r.w, 1, state.espBoxGradientTop, state.espGradientOpacity("box", 0), 204)
            edge("bottom", r.x, r.y + r.h - 1, r.w, 1, state.espBoxGradientBottom, state.espGradientOpacity("box", 1), 204)
            for i = 1, 12 do
                local color = state.espBoxGradientTop:Lerp(state.espBoxGradientBottom, (i - 0.5) / 12)
                local gradientOpacity = state.espGradientOpacity("box", (i - 0.5) / 12)
                edge("left_" .. i, r.x, r.y + r.h * (i - 1) / 12, 1, r.h / 12 + 0.5, color, gradientOpacity, 204)
                edge("right_" .. i, r.x + r.w - 1, r.y + r.h * (i - 1) / 12, 1, r.h / 12 + 0.5, color, gradientOpacity, 204)
            end
        else
            local color = colorFor(ctx, "box")
            edge("top", r.x, r.y, r.w, 1, color, opacity, 204)
            edge("bottom", r.x, r.y + r.h - 1, r.w, 1, color, opacity, 204)
            edge("left", r.x, r.y, 1, r.h, color, opacity, 204)
            edge("right", r.x + r.w - 1, r.y, 1, r.h, color, opacity, 204)
        end
    end)
    register("name", "Name", function(ctx, settings)
        local p, r = ctx.entity.Player, ctx.bounds
        local account = p and p.Name or ctx.entity.Model.Name
        local display = p and p.DisplayName or ctx.entity.DisplayName
        if settings.names then text(ctx, "name", state.espRealName and account or display, r.x + r.w / 2, r.y - 19) end
        if state.espBothNames and (not settings.names or account ~= display) then
            text(ctx, "secondaryName", state.espRealName and display or account, r.x + r.w / 2, r.y - (settings.names and 37 or 19))
        end
    end)
    register("distance", "Distance", function(ctx, settings)
        if settings.distance then text(ctx, "distance", state.formatEspDistance and state.formatEspDistance(300) or "100m", ctx.bounds.x + ctx.bounds.w / 2, ctx.bounds.y + ctx.bounds.h + 2) end
    end)
    register("health", "Health", function(ctx, settings)
        local human, r = ctx.entity.Humanoid, ctx.bounds
        local ratio = math.clamp(human.Health / math.max(human.MaxHealth, 1), 0, 1)
        local health = state.healthOptions
        if health and health.ratio and ctx.memory then ratio = health.ratio(ctx.memory, ctx.entity.Model, ratio, ctx.now) end
        if settings.espHealthBar then
            local thickness = state.espHealthThickness or 2
            if health and health.background then
                local background = ctx.object("background", "Frame")
                background.BorderSizePixel, background.Position, background.Size = 0, UDim2.fromOffset(r.x - 6, r.y), UDim2.fromOffset(thickness + 2, r.h)
                background.BackgroundColor3, background.ZIndex, background.Visible = health.backgroundColor, 203, true
            end
            local bar = ctx.object("bar", "Frame")
            bar.BorderSizePixel, bar.Position, bar.Size = 0, UDim2.fromOffset(r.x - 5, r.y + r.h * (1 - ratio)), UDim2.fromOffset(thickness, r.h * ratio)
            local styles = state.espStyles
            local color = state.espSeparateColors and styles.healthBottom.color:Lerp(styles.healthTop.color, ratio) or Color3.fromRGB(math.floor(255 * (1 - ratio)), math.floor(255 * ratio), 0)
            if state.espHealthGradient and health and health.color and styles then color = health.color(styles.healthBottom.color, styles.healthTop.color, ratio) end
            bar.BackgroundColor3, bar.Visible = color, true
        end
        if settings.health and (not state.espHealthDamagedOnly or human.Health < human.MaxHealth) then text(ctx, "health", tostring(math.floor(human.Health)), r.x - 10, r.y + r.h * (1 - ratio)) end
    end)
    register("weapon", "Weapon", function(ctx, settings)
        local weaponName = state.espWeaponName(ctx.entity.Model, ctx.entity.Player, ctx.entity.EntityType == "NPC")
        local r = ctx.bounds
        local y = r.y + r.h + (settings.distance and (state.fontSize + 1) or 2)
        if settings.weapon and weaponName then text(ctx, "weapon", weaponName, r.x + r.w / 2, y) end
        if state.espWeaponIcon and weaponName then
            local asset = state.espWeaponIconAsset(weaponName)
            if asset and asset ~= "" then
                local icon = ctx.object("weaponIcon", "ImageLabel")
                local size = state.espWeaponIconSize or 22
                icon.BackgroundTransparency, icon.BorderSizePixel = 1, 0
                icon.Image, icon.ImageColor3, icon.ImageTransparency = asset, state.espWeaponIconColor, 1 - state.espWeaponIconOpacity
                icon.Size, icon.Position = UDim2.fromOffset(size, size), UDim2.fromOffset(r.x + r.w / 2 - size / 2, y + (settings.weapon and (state.fontSize + 1) or 1))
                icon.ResampleMode = state.espWeaponIconPixelated and Enum.ResamplerMode.Pixelated or Enum.ResamplerMode.Default
                icon.Visible = true
            end
        end
    end)
    register("chams", "Chams", function(ctx, settings)
        if not settings.espChams then preview.restoreTint(); return end
        -- ViewportFrame Highlight support differs by client; tint only the
        -- clone's parts and reuse the live chams color/effect calculation.
        local style = {FillColor = colorFor(ctx, "chamsFill"), OutlineColor = colorFor(ctx, "chamsOutline"), FillTransparency = state.espChamsAlpha, OutlineTransparency = state.espChamsOutlineAlpha}
        local humanoid = ctx.entity.Humanoid
        local team = ctx.entity.Player and ctx.entity.Player.TeamColor
        if state.chamsEffects then state.chamsEffects.apply(style, humanoid.Health, humanoid.MaxHealth, ctx.now, true, team and team.Color) end
        local strength = math.clamp(1 - (style.FillTransparency or 0), 0, 1)
        for _, entry in ipairs(preview.tintParts or {}) do
            if entry.part.Parent then entry.part.Color = entry.color:Lerp(style.FillColor, strength) end
        end
        preview.tintActive = true
    end)
    register("skeleton", "Skeleton", function(ctx, settings)
        if not settings.espSkeleton then return end
        for i, link in ipairs(state.skeletonLinksFor(ctx.clone)) do
            local a, b = ctx.clone:FindFirstChild(link[1]), ctx.clone:FindFirstChild(link[2])
            if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
                local p, q = preview.project(a.Position), preview.project(b.Position)
                if p and q then local line = ctx.object(tostring(i), "Frame"); local delta = q - p
                    line.AnchorPoint, line.Position, line.Size = Vector2.new(0, 0.5), UDim2.fromOffset(p.X, p.Y), UDim2.fromOffset(delta.Magnitude, 1)
                    line.Rotation, line.BorderSizePixel, line.BackgroundColor3 = math.deg(math.atan2(delta.Y, delta.X)), 0, colorFor(ctx, "skeleton")
                    line.BackgroundTransparency, line.Visible = 1 - opacityFor(ctx, "skeleton", state.espStyles.skeleton.opacity or 1), true
                end
            end
        end
    end)
    function preview:Destroy()
        if self.destroyed then return end
        self.destroyed = true
        local ids = table.clone(self.order)
        for _, id in ipairs(ids) do self:UnregisterFeature(id) end
        self.listeners = {}; self.clearClone(); panel:Destroy()
        if Library.ESPPreview == self then Library.ESPPreview = nil end
    end
    Library:Connection(RunService.RenderStepped, function(dt)
        if preview.destroyed then return end
        local visible = preview.enabled and not Library.UI.Faded and Window.CurrentTab == Visuals
        panel.Visible = visible
        if not visible then return end
        preview.elapsed += dt
        if preview.elapsed < 0.1 then return end
        local elapsed = preview.elapsed; preview.elapsed = 0
        local main, gameCamera = Library.UI.MainUI, Workspace.CurrentCamera
        local screen = gameCamera and gameCamera.ViewportSize or Vector2.new(1920, 1080)
        local x = main.AbsolutePosition.X + main.AbsoluteSize.X + 10
        if x + 220 > screen.X then x = math.max(0, main.AbsolutePosition.X - 230) end
        panel.Position = UDim2.fromOffset(x, math.clamp(main.AbsolutePosition.Y, 0, math.max(0, screen.Y - 290)))
        title.Text = "ESP PREVIEW  |  " .. string.upper(preview.kind)
        for _, group in pairs(preview.resources) do for _, object in pairs(group) do object.Visible = false end end
        local entity = preview.entity()
        if not entity then preview.clearClone(); notice.Text, notice.Visible = "No preview character available", true; return end
        if not preview.setSource(entity.Model) then notice.Text, notice.Visible = "Cannot clone preview character", true; return end
        local center, size = preview.clone:GetBoundingBox()
        preview.angle = (preview.angle + math.rad(preview.speed) * elapsed) % (math.pi * 2)
        local distance = math.max(size.X, size.Y, size.Z, 2) * 1.8 / preview.zoom
        camera.CFrame = CFrame.lookAt(center.Position + Vector3.new(math.sin(preview.angle) * distance, size.Y * 0.12, math.cos(preview.angle) * distance), center.Position)
        local bounds = preview.bounds(preview.clone)
        if not bounds then notice.Text, notice.Visible = "Character is outside preview camera", true; return end
        notice.Visible = false
        local cfg, botColor, master = preview.settings(entity)
        if not master or not preview.features.chams or not cfg.espChams then preview.restoreTint() end
        if not master then return end
        for _, id in ipairs(preview.order) do
            local def = preview.features[id]
            if def and def.supports[entity.EntityType] then
                preview.featureState[id] = preview.featureState[id] or {}
                local context = {entity = entity, clone = preview.clone, bounds = bounds, settings = cfg, botColor = botColor, now = os.clock(), memory = preview.featureState[id], project = preview.project, object = function(key, class) return preview.object(id, key, class) end}
                local ok, err = pcall(function() local settings = def.getSettings(context); if settings ~= nil then def.renderPreview(context, settings) end end)
                if not ok and not def._previewError then def._previewError = true; warn("[OV-X] Preview " .. id .. ": " .. tostring(err)) end
            end
        end
    end, "ESP preview")
    end)
    if not ok then
        local failed = Library.ESPPreview
        if failed then
            failed.destroyed = true
            if failed.panel then pcall(function() failed.panel:Destroy() end) end
            Library.ESPPreview = nil
        end
        warn("[OV-X] ESP preview initialization failed; other features will continue: " .. tostring(err))
    end
end)()
visual:Toggle({Name = "Infinite range", Flag = "esp_infinite", Callback = function(v) state.infiniteRange = v end})
visual:Toggle({Name = "Boxes", Flag = "esp_boxes", Callback = function(v) state.espBox = v end})
visual:Toggle({Name = "Filled boxes", Flag = "esp_box_fill", Callback = function(v) state.espBoxFill = v end})
visual:Toggle({Name = "Box outline", Flag = "esp_box_outline", Callback = function(v) state.espBoxOutline = v end})
visual:Slider({Name = "Box opacity", Flag = "esp_box_alpha", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) state.espBoxAlpha = v / 100 end})
visual:Slider({Name = "Box fill opacity", Flag = "esp_fill_alpha", Min = 0, Max = 100, Default = 50, Ending = "%", Callback = function(v) state.espFillAlpha = v / 100 end})
do
    state.espBoxGradientTop, state.espBoxGradientBottom = Color3.new(1, 1, 1), Color3.new(1, 1, 1)
    state.espFillGradientTop, state.espFillGradientBottom = Color3.new(1, 1, 1), Color3.new(1, 1, 1)
    visual:Toggle({Name = "Gradient box", Flag = "esp_box_gradient", Callback = function(v) state.espBoxGradient = v end})
    visual:Toggle({Name = "Gradient box fill", Flag = "esp_fill_gradient", Callback = function(v) state.espFillGradient = v end})
    -- Shared by player and NPC overlays, matching the existing gradient colors.
    state.boxGradientOpacity = {enabled = false, top = 1, bottom = 1}
    state.fillGradientOpacity = {enabled = false, top = 1, bottom = 1}
    for _, spec in ipairs({{"Box", "box", state.boxGradientOpacity}, {"Fill", "fill", state.fillGradientOpacity}}) do
        local name, key, config = spec[1], spec[2], spec[3]
        visual:Toggle({Name = name .. " gradient opacity", Flag = "esp_" .. key .. "_gradient_opacity_enabled", Callback = function(v) config.enabled = v end})
        visual:Slider({Name = name .. " gradient top opacity", Flag = "esp_" .. key .. "_gradient_opacity_top", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) config.top = v / 100 end})
        visual:Slider({Name = name .. " gradient bottom opacity", Flag = "esp_" .. key .. "_gradient_opacity_bottom", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) config.bottom = v / 100 end})
    end
    state.espBoxGlowColor = Color3.new(1, 1, 1)
    visual:Toggle({Name = "Box glow", Flag = "esp_box_glow", Callback = function(v) state.espBoxGlow = v end})
    visual:Slider({Name = "Box glow size", Flag = "esp_box_glow_size", Min = 1, Max = 15, Default = 5, Callback = function(v) state.espBoxGlowSize = v end})
    visual:Slider({Name = "Box glow opacity", Flag = "esp_box_glow_opacity", Min = 0, Max = 100, Default = 50, Ending = "%", Callback = function(v) state.espBoxGlowOpacity = v / 100 end})
    visual:Label({Message = "Box glow color"}):ColorPicker({Flag = "esp_box_glow_color", Default = state.espBoxGlowColor, Callback = function(v) state.espBoxGlowColor = v end})
    for _, spec in ipairs({{"Box top", "espBoxGradientTop"}, {"Box bottom", "espBoxGradientBottom"}, {"Fill top", "espFillGradientTop"}, {"Fill bottom", "espFillGradientBottom"}}) do
        local label, key = spec[1], spec[2]
        visual:Label({Message = label .. " gradient"}):ColorPicker({Flag = "esp_gradient_" .. key, Default = state[key], Callback = function(v) state[key] = v end})
    end
end
state.createStreamRequests(visual)
visual:Toggle({Name = "Health bar", Flag = "esp_health_bar", Callback = function(v) state.espHealthBar = v end})
visual:Slider({Name = "Health bar thickness", Flag = "esp_health_thickness", Min = 1, Max = 10, Default = 2, Callback = function(v) state.espHealthThickness = v end})
visual:Toggle({Name = "Skeleton", Flag = "esp_skeleton", Callback = function(v) state.espSkeleton = v end})
visual:Toggle({Name = "Chams", Flag = "esp_chams", Callback = function(v) state.espChams = v end})
visual:Toggle({Name = "Chams visible only", Flag = "esp_chams_visible", Callback = function(v) state.espChamsVisible = v end})
visual:Slider({Name = "Chams transparency", Flag = "esp_chams_alpha", Min = 0, Max = 100, Default = 60, Ending = "%", Callback = function(v) state.espChamsAlpha = v / 100 end})
-- Tomboy-inspired optional animated/health-reactive Highlight chams.
do
    local effects = {colorMode = "Static", pulse = false, outlinePulse = false, strobe = false, strobeOutline = false, rainbowOutline = false, intensity = 0.5, split = false, occludedColor = Color3.fromRGB(255, 50, 50), speed = 2, saturation = 1}
    state.chamsEffects = effects
    function effects.apply(highlight, health, maxHealth, now, visible, teamColor)
        if effects.colorMode == "Rainbow" then highlight.FillColor = Color3.fromHSV((now * 0.15) % 1, effects.saturation, 1)
        elseif effects.colorMode == "Health" then
            local ratio = math.clamp(health / math.max(maxHealth, 1), 0, 1)
            highlight.FillColor = Color3.fromHSV(ratio / 3, effects.saturation, 1)
        elseif effects.split and not visible then highlight.FillColor = effects.occludedColor
        elseif effects.colorMode == "Team" and teamColor then highlight.FillColor = teamColor end
        local phase = (math.sin(now * effects.speed) + 1) / 2
        local offset = (effects.intensity - 0.5) * 2
        if effects.rainbowOutline then highlight.OutlineColor = Color3.fromHSV((now * 0.25) % 1, effects.saturation, 1) end
        if effects.pulse then highlight.FillTransparency = math.clamp(state.espChamsAlpha + (1 - state.espChamsAlpha) * phase * 0.8 + offset, 0, 0.99) end
        if effects.outlinePulse then highlight.OutlineTransparency = math.clamp(state.espChamsOutlineAlpha + (1 - state.espChamsOutlineAlpha) * phase * 0.8 + offset, 0, 0.99) end
        if math.floor(now * effects.speed * 2) % 2 == 1 then
            if effects.strobe then highlight.FillTransparency = 1 end
            if effects.strobeOutline then highlight.OutlineTransparency = 1 end
        end
        if effects.split then highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end
    end
    visual:Dropdown({Name = "Chams color effect", Flag = "esp_chams_effect", Content = {"Static", "Rainbow", "Health", "Team"}, Default = "Static", Callback = function(v) effects.colorMode = v end})
    visual:Toggle({Name = "Chams visibility split", Flag = "esp_chams_split", Callback = function(v) effects.split = v end})
    visual:Label({Message = "Occluded chams color"}):ColorPicker({Flag = "esp_chams_occluded_color", Default = effects.occludedColor, Callback = function(v) effects.occludedColor = v end})
    visual:Toggle({Name = "Strobe chams fill", Flag = "esp_chams_strobe", Callback = function(v) effects.strobe = v end})
    visual:Toggle({Name = "Strobe chams outline", Flag = "esp_chams_strobe_outline", Callback = function(v) effects.strobeOutline = v end})
    visual:Toggle({Name = "Rainbow chams outline", Flag = "esp_chams_rainbow_outline", Callback = function(v) effects.rainbowOutline = v end})
    visual:Slider({Name = "Chams pulse intensity", Flag = "esp_chams_intensity", Min = 0, Max = 100, Default = 50, Ending = "%", Callback = function(v) effects.intensity = v / 100 end})
    visual:Toggle({Name = "Pulse chams fill", Flag = "esp_chams_pulse", Callback = function(v) effects.pulse = v end})
    visual:Toggle({Name = "Pulse chams outline", Flag = "esp_chams_outline_pulse", Callback = function(v) effects.outlinePulse = v end})
    visual:Slider({Name = "Chams pulse speed", Flag = "esp_chams_pulse_speed", Min = 0.1, Max = 10, Decimal = 0.1, Default = 2, Callback = function(v) effects.speed = v end})
    visual:Slider({Name = "Chams saturation", Flag = "esp_chams_saturation", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) effects.saturation = v / 100 end})
end
visual:Toggle({Name = "Use account name", Flag = "esp_real_name", Callback = function(v) state.espRealName = v end})
visual:Toggle({Name = "Second name (account/display)", Flag = "esp_both_names", Callback = function(v) state.espBothNames = v end})
visual:Toggle({Name = "Gradient health bar", Flag = "esp_health_gradient", Callback = function(v) state.espHealthGradient = v end})
visual:Toggle({Name = "Health bar glow", Flag = "esp_health_glow", Callback = function(v) state.espHealthGlow = v end})
visual:Slider({Name = "Health glow size", Flag = "esp_health_glow_size", Min = 1, Max = 20, Default = 5, Callback = function(v) state.espGlowSize = v end})
local highKd = {enabled = false, color = Color3.fromRGB(255, 0, 0), cache = {}}
visual:Toggle({Name = "Highlight high K/D (unverified)", Flag = "esp_high_kd", Callback = function(v) highKd.enabled = v end})
visual:Label({Message = "High K/D outline"}):ColorPicker({Flag = "esp_high_kd_color", Default = highKd.color, Callback = function(v) highKd.color = v end})
local function playerHighKd(player, now)
    if not highKd.enabled or (type(player) == "table" and player.isNpc) then return false end
    local cached = highKd.cache[player]
    if not cached or now - cached.time > 2 then
        local players = ReplicatedStorage:FindFirstChild("Players")
        local data = players and players:FindFirstChild(player.Name)
        local stats = data and (data:FindFirstChild("WipeStatistics", true) or data:FindFirstChild("Statistics", true))
        local kills = stats and tonumber(stats:GetAttribute("Kills")) or 0
        local deaths = stats and tonumber(stats:GetAttribute("Deaths")) or 0
        cached = {time = now, marked = kills / math.max(1, deaths) > 5}
        highKd.cache[player] = cached
    end
    return cached.marked
end
Library:Connection(Players.PlayerRemoving, function(player) highKd.cache[player] = nil end, "K/D marker cleanup")
visual:Toggle({Name = "Names", Flag = "esp_names", Default = true, Callback = function(v) state.names = v end})
visual:Toggle({Name = "Distance", Flag = "esp_distance", Default = true, Callback = function(v) state.distance = v end})
visual:Toggle({Name = "Health", Flag = "esp_health", Default = true, Callback = function(v) state.health = v end})
visual:Toggle({Name = "Weapon", Flag = "esp_weapon", Default = true, Callback = function(v) state.weapon = v end})
do
    state.espWeaponIconColor, state.espWeaponIconSize, state.espWeaponIconOpacity = Color3.new(1, 1, 1), 22, 1
    visual:Toggle({Name = "Weapon icon", Flag = "esp_weapon_icon", Callback = function(v) state.espWeaponIcon = v end})
    visual:Slider({Name = "Weapon icon size", Flag = "esp_weapon_icon_size", Min = 10, Max = 50, Default = 22, Callback = function(v) state.espWeaponIconSize = v end})
    visual:Slider({Name = "Weapon icon opacity", Flag = "esp_weapon_icon_opacity", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) state.espWeaponIconOpacity = v / 100 end})
    visual:Label({Message = "Weapon icon color"}):ColorPicker({Flag = "esp_weapon_icon_color", Default = state.espWeaponIconColor, Callback = function(v) state.espWeaponIconColor = v end})
    visual:Toggle({Name = "Pixelated weapon icon", Flag = "esp_weapon_icon_pixelated", Callback = function(v) state.espWeaponIconPixelated = v end})
    function state.updateWeaponIcon(shapes, weaponName, visible, x, y)
        local icon = state.espWeaponIcon and visible and state.espWeaponIconAsset(weaponName) or nil
        if not icon or icon == "" then if shapes.weaponIcon then shapes.weaponIcon.Visible = false end; return end
        if not shapes.weaponIcon then
            local image = Instance.new("ImageLabel")
            image.Name, image.BackgroundTransparency, image.AnchorPoint = "OvertonightWeaponIcon", 1, Vector2.new(0.5, 0)
            image.ZIndex, image.Parent = 30, Library.UI.ScreenGUI
            shapes.weaponIcon = image
        end
        local image = shapes.weaponIcon
        image.Image, image.ImageColor3, image.ImageTransparency = icon, state.espWeaponIconColor, 1 - state.espWeaponIconOpacity
        image.Size, image.Position = UDim2.fromOffset(state.espWeaponIconSize, state.espWeaponIconSize), UDim2.fromOffset(x, y)
        image.ResampleMode = state.espWeaponIconPixelated and Enum.ResamplerMode.Pixelated or Enum.ResamplerMode.Default
        image.Visible = true
    end
end
visual:Toggle({Name = "Text outline", Flag = "esp_outline", Default = true, Callback = function(v) state.outline = v end})
visual:Label({Message = "ESP color"}):ColorPicker({Flag = "esp_color", Default = state.color, Callback = function(v) state.color = v end})
visual:Dropdown({Name = "ESP font", Flag = "esp_font", Content = {"UI", "System", "Plex", "Monospace"}, Default = "UI", Callback = function(v)
    state.espFont = ({UI = 0, System = 1, Plex = 2, Monospace = 3})[v] or 0
end})
visual:Slider({Name = "Font size", Flag = "esp_size", Min = 10, Max = 30, Default = 14, Callback = function(v) state.fontSize = v end})
visual:Slider({Name = "Render distance", Flag = "esp_range", Min = 50, Max = 3000, Default = 1000, Callback = function(v) state.maxDistance = v end})
-- Backtrack allows up to 240 Hz; 4.1 ms is the closest 0.1 ms setting.
-- Rendering remains bounded by the actual frame rate and adaptive throttling.
visual:Slider({Name = "Update interval (ms)", Flag = "esp_interval", Min = 4.1, Max = 500, Decimal = 0.1, Default = 50, Callback = function(v) state.refresh = v / 1000 end})
visual:Dropdown({Name = "Box sizing", Flag = "esp_box_sizing", Content = {"Legacy", "Static", "Dynamic"}, Default = "Legacy", Callback = function(v) state.espBoxSizing = v end})
visual:Slider({Name = "Static box width", Flag = "esp_static_width", Min = 2, Max = 4, Decimal = 0.1, Default = 3.6, Callback = function(v) state.espStaticWidth = v end})
visual:Slider({Name = "Static box height", Flag = "esp_static_height", Min = 5, Max = 6, Decimal = 0.1, Default = 5, Callback = function(v) state.espStaticHeight = v end})
visual:Slider({Name = "Dynamic box padding", Flag = "esp_dynamic_padding", Min = 0.7, Max = 2, Decimal = 0.01, Default = 1, Callback = function(v) state.espDynamicPadding = v end})
-- Backtrack's static projection and dynamic projected extremities; legacy stays default.
function state.espBoundingBox(camera, character, root)
    if state.espBoxSizing == "Static" then
        local sizeY = state.espStaticHeight or 5
        local top, vt = camera:WorldToViewportPoint(root.Position + Vector3.new(0, sizeY / 2, 0))
        local bottom, vb = camera:WorldToViewportPoint(root.Position - Vector3.new(0, sizeY / 2, 0))
        if not vt or not vb or top.Z <= 0 or bottom.Z <= 0 then return nil end
        local height = math.max(4, math.abs(top.Y - bottom.Y) * 1.2)
        local width = math.max(1, height * (state.espStaticWidth or 3.6) / sizeY)
        return Vector2.new((top.X + bottom.X - width) / 2, (top.Y + bottom.Y - height) / 2 + 2), Vector2.new(width, height)
    elseif state.espBoxSizing == "Dynamic" then
        local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
        -- Preserve Backtrack's R15 extremities; use R6 limbs for models with
        -- a Torso instead of projecting only their head. Applies to NPCs too.
        local r6 = not character:FindFirstChild("UpperTorso") and character:FindFirstChild("Torso")
        local names = r6 and {"Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"}
            or {"HeadTopHitBox", "Head", "LeftUpperArm", "RightUpperArm", "LeftFoot", "RightFoot", "LeftHand", "RightHand"}
        for _, name in ipairs(names) do
            local part = character:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                local half = part.Size * (0.5 * (state.espDynamicPadding or 1))
                for _, x in ipairs({-1, 1}) do for _, y in ipairs({-1, 1}) do for _, z in ipairs({-1, 1}) do
                    local point, visible = camera:WorldToViewportPoint(part.CFrame:PointToWorldSpace(Vector3.new(half.X*x, half.Y*y, half.Z*z)))
                    if visible and point.Z > 0 then minX, minY, maxX, maxY = math.min(minX,point.X), math.min(minY,point.Y), math.max(maxX,point.X), math.max(maxY,point.Y) end
                end end end
            end
        end
        if minX == math.huge then return nil end
        return Vector2.new(minX, minY), Vector2.new(math.max(1, maxX - minX), math.max(4, maxY - minY))
    end
    return nil
end
-- Backtrack text casing, optional so existing names remain unchanged by default.
function state.formatEspCase(text)
    if state.espTextCase == "Uppercase" then return string.upper(text) end
    if state.espTextCase == "Lowercase" then return string.lower(text) end
    if state.espTextCase == "Titlecase" then return (string.lower(text):gsub("(%a)([%w']*)", function(first, rest) return string.upper(first) .. rest end)) end
    return text
end
visual:Dropdown({Name = "ESP text case", Flag = "esp_text_case", Content = {"Original", "Uppercase", "Lowercase", "Titlecase"}, Default = "Original", Callback = function(v) state.espTextCase = v end})
visual:Dropdown({Name = "Distance unit", Flag = "esp_distance_unit", Content = {"Meters", "Studs"}, Default = "Meters", Callback = function(v) state.espDistanceUnit = v end})
visual:Toggle({Name = "Show distance unit", Flag = "esp_distance_suffix", Default = true, Callback = function(v) state.espDistanceSuffix = v end})
function state.formatEspDistance(distance)
    local meters = state.espDistanceUnit ~= "Studs"
    local value = math.floor(distance * (meters and 0.333 or 1))
    local suffix = state.espDistanceSuffix == false and "" or (meters and "m" or "st")
    return tostring(value) .. suffix
end

-- Pin.Reta exposes independent opacity and colors for ESP components. Keep
-- the existing global color as the default; per-component colors are opt-in.
do
    state.espStyles = {
        name = {opacity = 1}, secondaryName = {opacity = 1}, distance = {opacity = 1}, weapon = {opacity = 1}, health = {opacity = 1},
        flagKd = {opacity = 1}, flagVisible = {opacity = 1}, flagDesync = {opacity = 1}, flagTransparent = {opacity = 1},
        skeleton = {opacity = 1}, boxOutline = {opacity = 1, color = Color3.new(0, 0, 0)},
        box = {}, boxFill = {}, chamsFill = {}, chamsOutline = {color = Color3.new(1, 1, 1)},
        healthTop = {color = Color3.fromRGB(0, 255, 0)}, healthBottom = {color = Color3.fromRGB(255, 0, 0)},
    }
    state.espSeparateColors = false
    visual:Toggle({Name = "Separate ESP colors", Flag = "esp_separate_colors", Callback = function(v) state.espSeparateColors = v end})
    for _, spec in ipairs({
        {"Name", "name"}, {"Second name", "secondaryName"}, {"Distance", "distance"}, {"Weapon", "weapon"}, {"Health number", "health"},
        {"Skeleton", "skeleton"}, {"Box outline", "boxOutline"},
    }) do
        local label, key = spec[1], spec[2]
        visual:Slider({Name = label .. " opacity", Flag = "esp_opacity_" .. key, Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) state.espStyles[key].opacity = v / 100 end})
    end
    for _, spec in ipairs({
        {"Name", "name"}, {"Second name", "secondaryName"}, {"Distance", "distance"}, {"Weapon", "weapon"}, {"Health number", "health"},
        {"Skeleton", "skeleton"}, {"Box", "box"}, {"Box fill", "boxFill"},
        {"Chams fill", "chamsFill"}, {"Chams outline", "chamsOutline"},
        {"Health high", "healthTop"}, {"Health low", "healthBottom"},
    }) do
        local label, key = spec[1], spec[2]
        local default = state.espStyles[key].color or Color3.new(1, 1, 1)
        state.espStyles[key].color = default
        visual:Label({Message = label .. " color"}):ColorPicker({Flag = "esp_component_" .. key, Default = default, Callback = function(v) state.espStyles[key].color = v end})
    end
    -- Backtrack allows an independent font for each text component.
    for _, spec in ipairs({{"Name", "name"}, {"Second name", "secondaryName"}, {"Distance", "distance"}, {"Weapon", "weapon"}, {"Health number", "health"}}) do
        local label, key = spec[1], spec[2]
        local item = state.espStyles[key]
        visual:Dropdown({Name = label .. " font", Flag = "esp_font_" .. key, Content = {"Global", "UI", "System", "Plex", "Monospace"}, Default = "Global", Callback = function(v) item.font = ({UI = 0, System = 1, Plex = 2, Monospace = 3})[v] end})
    end
    for _, spec in ipairs({{"K/D flag", "flagKd"}, {"Visible flag", "flagVisible"}, {"Position difference flag", "flagDesync"}, {"Transparent head flag", "flagTransparent"}}) do
        local label, key = spec[1], spec[2]
        local style = state.espStyles[key]
        style.color, style.outline, style.outlineColor, style.visibleOutlineColor = Color3.new(1, 1, 1), true, Color3.new(0, 0, 0), Color3.new(0, 0, 0)
        visual:Toggle({Name = label, Flag = "esp_" .. key, Callback = function(v) style.enabled = v end})
        visual:Label({Message = label .. " color"}):ColorPicker({Flag = "esp_component_" .. key, Default = style.color, Callback = function(v) style.color = v end})
        visual:Slider({Name = label .. " opacity", Flag = "esp_opacity_" .. key, Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) style.opacity = v / 100 end})
        visual:Toggle({Name = label .. " outline", Flag = "esp_flag_outline_" .. key, Default = true, Callback = function(v) style.outline = v end})
        visual:Label({Message = label .. " outline color"}):ColorPicker({Flag = "esp_flag_outline_color_" .. key, Default = style.outlineColor, Callback = function(v) style.outlineColor = v end})
    end
    visual:Dropdown({Name = "Flag font", Flag = "esp_flag_font", Content = {"Global", "UI", "System", "Plex", "Monospace"}, Default = "Global", Callback = function(v)
        local font = ({UI = 0, System = 1, Plex = 2, Monospace = 3})[v]
        for _, key in ipairs({"flagKd", "flagVisible", "flagDesync", "flagTransparent"}) do state.espStyles[key].font = font end
    end})
    visual:Slider({Name = "Position difference threshold", Flag = "esp_desync_threshold", Min = 1, Max = 50, Default = 3, Callback = function(v) state.espDesyncThreshold = v end})
    visual:Toggle({Name = "Health number when damaged only", Flag = "esp_health_damaged", Callback = function(v) state.espHealthDamagedOnly = v end})
    visual:Toggle({Name = "Visible-target outline colors", Flag = "esp_visible_outline", Callback = function(v) state.espVisibleOutline = v end})
    for _, spec in ipairs({{"Name", "name"}, {"Second name", "secondaryName"}, {"Distance", "distance"}, {"Weapon", "weapon"}, {"Health number", "health"}, {"Box", "boxOutline"}}) do
        local label, key = spec[1], spec[2]
        local style = state.espStyles[key]
        style.outline, style.outlineColor, style.visibleOutlineColor = true, Color3.new(0, 0, 0), Color3.fromRGB(153, 196, 39)
        if key ~= "boxOutline" then
            visual:Toggle({Name = label .. " text outline", Flag = "esp_text_outline_" .. key, Default = true, Callback = function(v) style.outline = v end})
        end
        visual:Label({Message = label .. " outline color"}):ColorPicker({Flag = "esp_outline_color_" .. key, Default = style.outlineColor, Callback = function(v) style.outlineColor = v end})
        visual:Label({Message = label .. " visible outline color"}):ColorPicker({Flag = "esp_outline_visible_color_" .. key, Default = style.visibleOutlineColor, Callback = function(v) style.visibleOutlineColor = v end})
    end
    visual:Slider({Name = "Chams outline transparency", Flag = "esp_chams_outline_transparency", Min = 0, Max = 100, Default = 0, Ending = "%", Callback = function(v) state.espChamsOutlineAlpha = v / 100 end})
    state.espChamsOutlineAlpha = state.espChamsOutlineAlpha or 0
    function state.espColor(key)
        return state.espSeparateColors and state.espStyles[key].color or state.color
    end
end

-- Backtrack-inspired health-bar presentation, opt-in except the existing background.
do
    local health = {animate = false, duration = 0.2, background = true, backgroundColor = Color3.new(0, 0, 0), outline = false,
        outlineColor = Color3.fromRGB(100, 100, 100), middleEnabled = false, middleColor = Color3.fromRGB(255, 255, 0), position = "Left", glowColorEnabled = false, glowColor = Color3.new(1, 1, 1), curve = false, easing = "Circular", direction = "InOut"}
    state.healthOptions = health
    function health.ratio(shapes, character, target, now)
        local cache = shapes.healthAnimation
        if not cache or cache.character ~= character or (not health.animate and not cache.preview) then
            shapes.healthAnimation = {character = character, from = target, target = target, start = now}
            return target
        end
        local progress = math.clamp((now - cache.start) / math.max(health.duration, 0.01), 0, 1)
        local eased = health.curve and TweenService:GetValue(progress, Enum.EasingStyle[health.easing], Enum.EasingDirection[health.direction]) or progress
        local current = cache.from + (cache.target - cache.from) * eased
        if target ~= cache.target then cache.from, cache.target, cache.start = current, target, now
        elseif progress >= 1 then cache.preview = false end
        return current
    end
    function health.testAnimation(now)
        for player, shapes in pairs(playerShapes) do
            pcall(function()
                local character = player.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid.Health > 0 then
                    local target = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
                    shapes.healthAnimation = {character = character, from = 0, target = target, start = now, preview = true}
                end
            end)
        end
    end
    function health.color(low, high, fraction)
        if not health.middleEnabled then return low:Lerp(high, fraction) end
        if fraction <= 0.5 then return low:Lerp(health.middleColor, fraction * 2) end
        return health.middleColor:Lerp(high, (fraction - 0.5) * 2)
    end
    function health.updateOutline(shapes, visible)
        if health.outline and visible and not shapes.healthOutline then shapes.healthOutline = drawing("Line", {Visible = false, ZIndex = 1}) end
        local line = shapes.healthOutline
        if not line then return end
        line.Visible = not not (visible and health.outline)
        if line.Visible then
            line.From, line.To = shapes.healthBack.From, shapes.healthBack.To
            line.Thickness, line.Color = state.espHealthThickness + 4, health.outlineColor
        end
    end
    visual:Toggle({Name = "Animate health bar", Flag = "esp_health_animate", Callback = function(v) health.animate = v end})
    visual:Slider({Name = "Health animation duration", Flag = "esp_health_animation_time", Min = 0.1, Max = 1, Decimal = 0.01, Default = 0.2, Callback = function(v) health.duration = v end})
    visual:Toggle({Name = "Custom health animation curve", Flag = "esp_health_curve", Callback = function(v) health.curve = v end})
    visual:Dropdown({Name = "Health animation easing", Flag = "esp_health_curve_style", Content = {"Linear", "Quad", "Sine", "Circular", "Exponential"}, Default = "Circular", Callback = function(v) health.easing = v end})
    visual:Dropdown({Name = "Health animation direction", Flag = "esp_health_curve_direction", Content = {"In", "Out", "InOut"}, Default = "InOut", Callback = function(v) health.direction = v end})
    visual:Toggle({Name = "Health bar background", Flag = "esp_health_background", Default = true, Callback = function(v) health.background = v end})
    visual:Label({Message = "Health background color"}):ColorPicker({Flag = "esp_health_background_color", Default = health.backgroundColor, Callback = function(v) health.backgroundColor = v end})
    visual:Toggle({Name = "Health bar outline", Flag = "esp_health_bar_outline", Callback = function(v) health.outline = v end})
    visual:Label({Message = "Health bar outline color"}):ColorPicker({Flag = "esp_health_bar_outline_color", Default = health.outlineColor, Callback = function(v) health.outlineColor = v end})
    visual:Toggle({Name = "Three-color health gradient", Flag = "esp_health_middle", Callback = function(v) health.middleEnabled = v end})
    visual:Label({Message = "Health middle color"}):ColorPicker({Flag = "esp_health_middle_color", Default = health.middleColor, Callback = function(v) health.middleColor = v end})
    visual:Dropdown({Name = "Health number position", Flag = "esp_health_position", Content = {"Left", "Center"}, Default = "Left", Callback = function(v) health.position = v end})
    visual:Toggle({Name = "Custom health glow color", Flag = "esp_health_glow_custom", Callback = function(v) health.glowColorEnabled = v end})
    visual:Label({Message = "Health glow color"}):ColorPicker({Flag = "esp_health_glow_color", Default = health.glowColor, Callback = function(v) health.glowColor = v end})
end

-- Backtrack's separate box-adornment chams and glow, scoped to body parts.
do
    local config = {player = false, npc = false, glowPlayer = false, glowNpc = false, color = Color3.new(1, 1, 1), glowColor = Color3.new(1, 1, 1), transparency = 0.5, glowTransparency = 0.7, intensity = 1, shading = "Default", npcSeparate = false, npcColor = Color3.new(1, 1, 1), npcGlowColor = Color3.new(1, 1, 1), npcTransparency = 0.5, npcGlowTransparency = 0.7, npcIntensity = 1, npcShading = "Default"}
    state.boxChams = config
    local parts = {Head=true, Torso=true, UpperTorso=true, LowerTorso=true, LeftUpperArm=true, LeftLowerArm=true, LeftHand=true, RightUpperArm=true, RightLowerArm=true, RightHand=true, LeftUpperLeg=true, LeftLowerLeg=true, LeftFoot=true, RightUpperLeg=true, RightLowerLeg=true, RightFoot=true, ["Left Arm"]=true, ["Right Arm"]=true, ["Left Leg"]=true, ["Right Leg"]=true}
    function config.clear(shapes)
        for _, entry in pairs(shapes.boxChamParts or {}) do
            for _, item in pairs(entry) do pcall(function() item:Destroy() end) end
        end
        shapes.boxChamParts, shapes.boxChamCharacter = nil, nil
    end
    function config.update(shapes, character, shown, isNpc)
        local main = isNpc and config.npc or not isNpc and config.player
        local glow = isNpc and config.glowNpc or not isNpc and config.glowPlayer
        local separate = isNpc and config.npcSeparate
        local mainColor = separate and config.npcColor or config.color
        local glowColor = separate and config.npcGlowColor or config.glowColor
        local mainTransparency = separate and config.npcTransparency or config.transparency
        local glowTransparency = separate and config.npcGlowTransparency or config.glowTransparency
        local intensity = separate and config.npcIntensity or config.intensity
        local shading = separate and config.npcShading or config.shading
        if not shown or not character or not (main or glow) then config.clear(shapes); return end
        if shapes.boxChamCharacter ~= character then config.clear(shapes); shapes.boxChamCharacter = character end
        shapes.boxChamParts = shapes.boxChamParts or {}
        local seen = {}
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") and parts[part.Name] then
                seen[part] = true
                local entry = shapes.boxChamParts[part] or {}
                shapes.boxChamParts[part] = entry
                for _, kind in ipairs({"main", "glow"}) do
                    local enabled = kind == "main" and main or kind == "glow" and glow
                    local adornment = entry[kind]
                    if enabled and not adornment then
                        adornment = Instance.new("BoxHandleAdornment")
                        adornment.Name, adornment.Adornee, adornment.AlwaysOnTop = "OvertonightBodyCham", part, true
                        adornment.Parent = Library.UI.ScreenGUI
                        entry[kind] = adornment
                    end
                    if adornment then
                        adornment.Visible = not not enabled
                        if enabled then
                            local margin = kind == "glow" and 0.15 or 0.17
                            adornment.Size = part.Name == "Head" and (kind == "glow" and Vector3.new(1.251, 1.42, 1.251) or Vector3.new(1.252, 1.43, 1.252)) or part.Size + Vector3.new(margin, margin, margin)
                            local color = kind == "glow" and glowColor or mainColor
                            adornment.Color3 = kind == "glow" and Color3.new(color.R * intensity, color.G * intensity, color.B * intensity) or color
                            adornment.Transparency = kind == "glow" and glowTransparency or mainTransparency
                            adornment.ZIndex = kind == "glow" and -1 or 0
                            adornment.Shading = kind == "glow" and ({Default = Enum.AdornShading.XRay, Occluded = Enum.AdornShading.Default, Shaded = Enum.AdornShading.XRayShaded})[shading] or Enum.AdornShading.XRay
                        end
                    end
                end
            end
        end
        for part, entry in pairs(shapes.boxChamParts) do
            if not seen[part] then for _, item in pairs(entry) do pcall(function() item:Destroy() end) end; shapes.boxChamParts[part] = nil end
        end
    end
    for _, spec in ipairs({{"Player box chams", "player"}, {"NPC box chams", "npc"}, {"Player glow chams", "glowPlayer"}, {"NPC glow chams", "glowNpc"}}) do
        local key = spec[2]
        visual:Toggle({Name = spec[1], Flag = "esp_body_chams_" .. key, Callback = function(v) config[key] = v end})
    end
    visual:Slider({Name = "Body glow intensity", Flag = "esp_body_glow_intensity", Min = 1, Max = 5, Decimal = 0.1, Default = 1, Callback = function(v) config.intensity = v end})
    visual:Dropdown({Name = "Body glow shading", Flag = "esp_body_glow_shading", Content = {"Default", "Occluded", "Shaded"}, Default = "Default", Callback = function(v) config.shading = v end})
    visual:Label({Message = "Body cham color"}):ColorPicker({Flag = "esp_body_color", Default = config.color, Callback = function(v) config.color = v end})
    visual:Label({Message = "Body glow color"}):ColorPicker({Flag = "esp_body_glow_color", Default = config.glowColor, Callback = function(v) config.glowColor = v end})
    visual:Slider({Name = "Body cham opacity", Flag = "esp_body_opacity", Min = 0, Max = 100, Default = 50, Ending = "%", Callback = function(v) config.transparency = 1 - v / 100 end})
    visual:Slider({Name = "Body glow opacity", Flag = "esp_body_glow_opacity", Min = 0, Max = 100, Default = 30, Ending = "%", Callback = function(v) config.glowTransparency = 1 - v / 100 end})
    visual:Toggle({Name = "Separate NPC body chams style", Flag = "esp_body_npc_separate", Callback = function(v) config.npcSeparate = v end})
    visual:Label({Message = "NPC body cham color"}):ColorPicker({Flag = "esp_body_npc_color", Default = config.npcColor, Callback = function(v) config.npcColor = v end})
    visual:Label({Message = "NPC body glow color"}):ColorPicker({Flag = "esp_body_npc_glow_color", Default = config.npcGlowColor, Callback = function(v) config.npcGlowColor = v end})
    visual:Slider({Name = "NPC body cham opacity", Flag = "esp_body_npc_opacity", Min = 0, Max = 100, Default = 50, Ending = "%", Callback = function(v) config.npcTransparency = 1 - v / 100 end})
    visual:Slider({Name = "NPC body glow opacity", Flag = "esp_body_npc_glow_opacity", Min = 0, Max = 100, Default = 30, Ending = "%", Callback = function(v) config.npcGlowTransparency = 1 - v / 100 end})
    visual:Slider({Name = "NPC body glow intensity", Flag = "esp_body_npc_glow_intensity", Min = 1, Max = 5, Decimal = 0.1, Default = 1, Callback = function(v) config.npcIntensity = v end})
    visual:Dropdown({Name = "NPC body glow shading", Flag = "esp_body_npc_glow_shading", Content = {"Default", "Occluded", "Shaded"}, Default = "Default", Callback = function(v) config.npcShading = v end})
end

-- Player material chams, independent of the Highlight and local viewmodel.
-- SurfaceAppearance is deliberately left intact rather than destroyed.
do
    local runtime = {enabled = false, material = "Neon", players = {}, lastScan = 0}
    state.playerMaterial = runtime
    function runtime.restore(player)
        local entry = runtime.players[player]
        if not entry then return end
        for part, saved in pairs(entry.parts) do
            pcall(function()
                if part.Parent then
                    if part.Material == saved.appliedMaterial then part.Material = saved.material end
                    if part.Color == saved.appliedColor then part.Color = saved.color end
                end
            end)
        end
        runtime.players[player] = nil
    end
    function runtime.clear()
        for player in pairs(runtime.players) do runtime.restore(player) end
    end
    function runtime.apply(player, character)
        local entry = runtime.players[player]
        if entry and entry.character ~= character then runtime.restore(player); entry = nil end
        if not character or not character.Parent then runtime.restore(player); return end
        if not entry then entry = {character = character, parts = {}}; runtime.players[player] = entry end
        local material = Enum.Material[runtime.material] or Enum.Material.Neon
        local color = state.espColor("chamsFill")
        local eligible = {}
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and not part:FindFirstAncestorOfClass("Tool") then
                eligible[part] = true
                pcall(function()
                    local saved = entry.parts[part]
                    if not saved and part.Transparency < 1 then
                        saved = {material = part.Material, color = part.Color}
                        entry.parts[part] = saved
                    end
                    if saved then
                        -- Keep external changes as the new restore baseline.
                        if saved.appliedMaterial and part.Material ~= saved.appliedMaterial then saved.material = part.Material end
                        if saved.appliedColor and part.Color ~= saved.appliedColor then saved.color = part.Color end
                        part.Material, part.Color = material, color
                        saved.appliedMaterial, saved.appliedColor = material, color
                    end
                end)
            end
        end
        for part, saved in pairs(entry.parts) do
            if not part.Parent or not eligible[part] then
                pcall(function()
                    if part.Parent then
                        if part.Material == saved.appliedMaterial then part.Material = saved.material end
                        if part.Color == saved.appliedColor then part.Color = saved.color end
                    end
                end)
                entry.parts[part] = nil
            end
        end
    end
    visual:Toggle({Name = "Player material chams (local)", Flag = "esp_material_chams", Callback = function(v) runtime.enabled = v; if not v then runtime.clear() end end})
    visual:Dropdown({Name = "Player chams material", Flag = "esp_material_type", Content = {"Neon", "ForceField", "Glass", "SmoothPlastic"}, Default = "Neon", Callback = function(v) runtime.material = v end})
    Library:Connection(RunService.Heartbeat, function()
        if not runtime.enabled or os.clock() - runtime.lastScan < 0.5 then return end
        runtime.lastScan = os.clock()
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Client then runtime.apply(player, player.Character) end
        end
    end, "player material chams")
    Library:Connection(Players.PlayerRemoving, runtime.restore, "player material chams cleanup")
end

-- Backtrack world categories and Pin.Reta corpse-specific settings.
do
    local section = Visuals:Section({Name = "World ESP", Side = "Right", Fill = true})
    section = state.organizeSection(Visuals, section, {})
    local styles = {
        corpse = {enabled = false, name = true, distance = false, outline = false, color = Color3.fromRGB(0, 255, 0), opacity = 1},
        item = {enabled = false, name = true, distance = false, outline = true, color = Color3.new(1, 1, 1), opacity = 1},
        vehicle = {enabled = false, name = true, distance = false, outline = true, color = Color3.new(1, 1, 1), opacity = 1},
        exit = {enabled = false, name = true, distance = false, outline = true, color = Color3.new(1, 1, 1), opacity = 1},
        heli = {enabled = false, name = true, distance = false, outline = true, color = Color3.new(1, 1, 1), opacity = 1},
    }
    state.worldEsp = {enabled = true, styles = styles, range = 1000, selfColor = Color3.fromRGB(255, 98, 127), selfOpacity = 1, selfIconColor = Color3.fromRGB(255, 98, 127), selfIconOpacity = 1, highlightSelf = false, icons = {}}
    function state.worldEsp.textStyle(style, fallbackFont, fallbackSize)
        return style.font ~= nil and style.font or fallbackFont, style.fontSize or fallbackSize
    end
    section:Toggle({Name = "World ESP master", Flag = "world_esp_master", Default = true, Callback = function(v) state.worldEsp.enabled = v end})
    section:Toggle({Name = "Corpse ESP", Flag = "corpse_esp", Callback = function(v) state.corpses = v end})
    section:Slider({Name = "World render distance", Flag = "world_esp_range", Min = 50, Max = 5000, Default = 1000, Callback = function(v) state.worldEsp.range = v end})
    for _, spec in ipairs({{"Corpse", "corpse"}, {"Dropped item", "item"}, {"Vehicle", "vehicle"}, {"Exit", "exit"}, {"Helicopter", "heli"}}) do
        local label, key = spec[1], spec[2]
        local style = styles[key]
        if key ~= "corpse" then section:Toggle({Name = label .. " ESP", Flag = "world_esp_" .. key, Callback = function(v) style.enabled = v end}) end
        style.icon, style.iconAsset, style.iconColor, style.iconSize, style.iconOpacity = false, "", Color3.new(1, 1, 1), 18, 1
        section:Dropdown({Name = label .. " font", Flag = "world_font_" .. key, Content = {"Global", "UI", "System", "Plex", "Monospace"}, Default = "Global", Callback = function(v) style.font = ({UI = 0, System = 1, Plex = 2, Monospace = 3})[v] end})
        section:Toggle({Name = label .. " custom text size", Flag = "world_custom_size_" .. key, Callback = function(v) style.fontSize = v and (style.chosenSize or 14) or nil end})
        section:Slider({Name = label .. " text size", Flag = "world_size_" .. key, Min = 10, Max = 30, Default = 14, Callback = function(v) style.chosenSize = v; if style.fontSize then style.fontSize = v end end})
        section:Toggle({Name = label .. " icon", Flag = "world_icon_" .. key, Callback = function(v) style.icon = v end})
        section:TextBox({Name = label .. " icon asset ID", Flag = "world_icon_asset_" .. key, Default = "", Max = 64, Placeholder = "Enter Roblox image ID", Callback = function(v)
            local id = tostring(v):match("^%s*(%d+)%s*$") or tostring(v):match("^%s*rbxassetid://(%d+)%s*$")
            style.iconAsset = id and ("rbxassetid://" .. id) or ""
        end})
        section:Label({Message = label .. " icon color"}):ColorPicker({Flag = "world_icon_color_" .. key, Default = style.iconColor, Callback = function(v) style.iconColor = v end})
        section:Slider({Name = label .. " icon size", Flag = "world_icon_size_" .. key, Min = 10, Max = 50, Default = 18, Callback = function(v) style.iconSize = v end})
        section:Slider({Name = label .. " icon opacity", Flag = "world_icon_opacity_" .. key, Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) style.iconOpacity = v / 100 end})
        section:Toggle({Name = label .. " name", Flag = "world_name_" .. key, Default = true, Callback = function(v) style.name = v end})
        section:Toggle({Name = label .. " distance", Flag = "world_distance_" .. key, Callback = function(v) style.distance = v end})
        section:Toggle({Name = label .. " outline", Flag = "world_outline_" .. key, Default = style.outline, Callback = function(v) style.outline = v end})
        section:Label({Message = label .. " color"}):ColorPicker({Flag = "world_color_" .. key, Default = style.color, Callback = function(v) style.color = v end})
        style.outlineColor = Color3.new(0, 0, 0)
        section:Label({Message = label .. " outline color"}):ColorPicker({Flag = "world_outline_color_" .. key, Default = style.outlineColor, Callback = function(v) style.outlineColor = v end})
        section:Slider({Name = label .. " opacity", Flag = "world_opacity_" .. key, Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) style.opacity = v / 100 end})
    end
    section:Toggle({Name = "Highlight own corpse", Flag = "world_corpse_self", Callback = function(v) state.worldEsp.highlightSelf = v end})
    section:Label({Message = "Own corpse color"}):ColorPicker({Flag = "world_corpse_self_color", Default = state.worldEsp.selfColor, Callback = function(v) state.worldEsp.selfColor = v end})
    section:Slider({Name = "Own corpse text opacity", Flag = "world_corpse_self_opacity", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) state.worldEsp.selfOpacity = v / 100 end})
    section:Label({Message = "Own corpse icon color"}):ColorPicker({Flag = "world_corpse_self_icon_color", Default = state.worldEsp.selfIconColor, Callback = function(v) state.worldEsp.selfIconColor = v end})
    section:Slider({Name = "Own corpse icon opacity", Flag = "world_corpse_self_icon_opacity", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) state.worldEsp.selfIconOpacity = v / 100 end})
    section:Label({Message = "Icons require asset IDs; dropped items can use replicated item icons"})
    function state.worldEsp.clearIcon(object)
        local icon = state.worldEsp.icons[object]
        if icon then pcall(function() icon:Destroy() end); state.worldEsp.icons[object] = nil end
    end
    function state.worldEsp.hideIcons()
        for _, icon in pairs(state.worldEsp.icons) do icon.Visible = false end
    end
    function state.worldEsp.updateIcon(object, kind, point, visible, own)
        local style = styles[kind]
        local image = style.iconAsset
        if style.icon and image == "" and kind == "item" then
            local items = ReplicatedStorage:FindFirstChild("ItemsList")
            local item = items and items:FindFirstChild(object.Name)
            local props = item and item:FindFirstChild("ItemProperties")
            local value = props and props:FindFirstChild("ItemIcon")
            if value then pcall(function()
                if value:IsA("ImageLabel") or value:IsA("ImageButton") then image = value.Image
                elseif value:IsA("StringValue") then image = value.Value end
            end) end
        end
        local shown = visible and style.icon and type(image) == "string" and image ~= ""
        local icon = state.worldEsp.icons[object]
        if shown and not icon then
            icon = Instance.new("ImageLabel")
            icon.Name, icon.BackgroundTransparency, icon.AnchorPoint = "OvertonightWorldIcon", 1, Vector2.new(0.5, 0)
            icon.ZIndex, icon.Parent = 30, Library.UI.ScreenGUI
            state.worldEsp.icons[object] = icon
        end
        if not icon then return end
        icon.Visible = not not shown
        if shown then
            icon.Image, icon.ImageColor3, icon.ImageTransparency = image, own and state.worldEsp.selfIconColor or style.iconColor, 1 - (own and state.worldEsp.selfIconOpacity or style.iconOpacity)
            icon.Size = UDim2.fromOffset(style.iconSize, style.iconSize)
            icon.Position = UDim2.fromOffset(point.X, point.Y + ((style.name or style.distance) and ((style.fontSize or state.fontSize) + 3) or 0))
        end
    end
    function state.worldEsp.mark(object, kind, camera, seen)
        local style = styles[kind]
        if not style or not object.Parent then return end
        local position
        if object:IsA("BasePart") then position = object.Position
        elseif object:IsA("Model") then
            local ok, pivot = pcall(function() return object:GetPivot() end)
            if ok and pivot then position = pivot.Position end
        end
        if not position then return end
        seen[object] = true
        local text = worldOverlay[object]
        if not text then text = drawing("Text", {Center = true, Visible = false}); worldOverlay[object] = text end
        local point, onScreen = camera:WorldToViewportPoint(position)
        local distance = (camera.CFrame.Position - position).Magnitude
        local shown = onScreen and point.Z > 0 and distance <= state.worldEsp.range
        local own = kind == "corpse" and state.worldEsp.highlightSelf and object.Name == Client.Name
        state.worldEsp.updateIcon(object, kind, point, shown, own)
        text.Visible = (style.name or style.distance) and shown
        if not text.Visible then return end
        local name = kind == "corpse" and (object.Name .. "'s corpse") or kind == "exit" and "Exit" or kind == "heli" and "MI24V" or object.Name
        local label = style.name and name or ""
        if style.distance then label ..= (label ~= "" and " [" or "") .. state.formatEspDistance(distance) .. (label ~= "" and "]" or "") end
        if state.espTextCase and state.espTextCase ~= "Original" then label = state.formatEspCase(label) end
        text.Text, text.Position = label, Vector2.new(point.X, point.Y)
        text.Color, text.Transparency = own and state.worldEsp.selfColor or style.color, own and state.worldEsp.selfOpacity or style.opacity
        text.Font, text.Size = state.worldEsp.textStyle(style, state.espFont, state.fontSize)
        text.Outline = style.outline
        pcall(function() text.OutlineColor = style.outlineColor end)
    end
end

if Library then Library.OVXStage = "misc visuals" end
local display = Misc:Section({Name = "Crosshair and camera", Side = "Right", Fill = true})
display = state.organizeSection(Misc, display, {
    {name = "Camera and FOV", side = "Right", patterns = {"fov_enabled", "zoom", "camera fov", "override fov", "camera_aspect", "aspect"}},
})
state.createAspect(display)
display:Toggle({Name = "Crosshair", Flag = "crosshair", Callback = function(v) state.crosshair = v end})
display:Dropdown({Name = "Crosshair geometry", Flag = "crosshair_geometry", Content = {"Gamesense", "Pin.Reta"}, Default = "Gamesense", Callback = function(v) state.crosshairGeometry = v end})
display:Dropdown({Name = "Crosshair position", Flag = "crosshair_position", Content = {"Screen center", "Mouse", "Target"}, Default = "Screen center", Callback = function(v) state.crosshairPosition = v end})
-- Backtrack target positioning is visual only and does not change aim selection.
function state.crosshairCenter(camera)
    local center = camera.ViewportSize / 2
    if state.crosshairPosition == "Mouse" then return UserInputService:GetMouseLocation() end
    if state.crosshairPosition == "Target" then
        local part = targeting.currentTarget
        if not part or not part.Parent then
            local ok, candidate = pcall(findAimTarget, camera, true)
            part = ok and candidate or nil
        end
        if part and part.Parent then
            local point, visible = camera:WorldToViewportPoint(part.Position)
            if visible and point.Z > 0 then return Vector2.new(point.X, point.Y) end
        end
    end
    return center
end
-- Source formulas with a zero-gap guard. The legacy geometry stays default.
function state.pinCrosshairDistances(radius, gap, angle, divide, animated)
    if animated then
        local base = radius - 20
        local c = math.cos(angle)
        local inner = base - (divide and (base * c / 4) or (base * c - 4))
        return inner, radius + radius * math.sin(angle) / 9
    end
    local base = radius - 20
    return base - (divide and (base / math.max(gap, 0.1)) or (base - gap)), radius
end
-- Pin.Reta advances one shared phase for spoke rotation and resize, and a
-- separate reversing alpha accumulator for its logo. Enabled only on request.
function state.pinCrosshairAdvance(dt)
    local elapsed = math.max(0, tonumber(dt) or 0)
    local speed = state.crosshairPinSpeed or 3
    local angle = (state.crosshairPinAngle or 0) + speed * elapsed
    if angle >= 90 then angle = 0 end
    state.crosshairPinAngle = angle
    local alpha, reverse = state.crosshairPinAlpha or 0, state.crosshairPinReverse or false
    local offset = state.crosshairLogoFade or 0
    if not reverse then
        alpha += speed * elapsed
        if alpha >= 1.5 + offset then reverse = true end
    else
        alpha -= speed * elapsed
        if alpha <= -offset then reverse = false end
    end
    state.crosshairPinAlpha, state.crosshairPinReverse = alpha, reverse
    return angle, math.clamp(alpha, 0, 1)
end

display:Label({Message = "Crosshair color"}):ColorPicker({Flag = "crosshair_color", Default = state.crosshairColor, Callback = function(v) state.crosshairColor = v end})
-- Backtrack advances resize as a triangular phase. The legacy smooth sine
-- remains the default for existing configurations.
function state.crosshairResizePhase(dt)
    local speed = state.crosshairAnimationSpeed or 1
    local phase = ((state.crosshairResizeElapsed or 0) + math.max(0, dt) * speed) % 2
    state.crosshairResizeElapsed = phase
    return phase <= 1 and phase or 2 - phase
end
-- Backtrack's spoke gradients, approximated by reusable Drawing segments.
do
    local gradient = {enabled = false, inner = Color3.new(1, 1, 1), outer = Color3.fromRGB(153, 196, 39), innerOpacity = 1, outerOpacity = 1, outline = Color3.new(0, 0, 0), outlineOpacity = 1, segments = {}, renderer = "Drawing", gui = {}, generation = 1}
    state.crosshairGradient = gradient
    function gradient.hide()
        for _, lines in pairs(gradient.segments) do for _, line in ipairs(lines) do line.Visible = false end end
        for _, item in pairs(gradient.gui) do item.frame.Visible = false end
    end
    function gradient.clear()
        for _, lines in pairs(gradient.segments) do for _, line in ipairs(lines) do pcall(function() line:Remove() end) end end
        for _, item in pairs(gradient.gui) do pcall(function() item.frame:Destroy() end) end
        gradient.segments, gradient.gui = {}, {}
    end
    function gradient.updateGui(index, from, to, thickness, visible)
        local item = gradient.gui[index]
        if not item and visible then
            local frame = Instance.new("Frame")
            frame.Name, frame.BackgroundColor3, frame.BorderSizePixel = "OVXCrosshairSpoke", Color3.new(1, 1, 1), 0
            frame.AnchorPoint, frame.ZIndex, frame.Parent = Vector2.new(0, 0.5), 2, Library.UI.ScreenGUI
            local color = Instance.new("UIGradient"); color.Parent = frame
            local outline = Instance.new("UIStroke"); outline.Thickness, outline.Parent = 1, frame
            item = {frame = frame, color = color, outline = outline, generation = 0}; gradient.gui[index] = item
        end
        if not item then return end
        item.frame.Visible = visible
        if not visible then return end
        local delta = to - from
        item.frame.Position = UDim2.fromOffset(from.X, from.Y)
        item.frame.Size = UDim2.fromOffset(delta.Magnitude, thickness)
        item.frame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
        item.outline.Enabled, item.outline.Color, item.outline.Transparency = not not state.crosshairOutline, gradient.outline, 1 - gradient.outlineOpacity
        if item.generation ~= gradient.generation then
            item.color.Color = ColorSequence.new(gradient.inner, gradient.outer)
            item.color.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1 - gradient.innerOpacity), NumberSequenceKeypoint.new(1, 1 - gradient.outerOpacity)})
            item.generation = gradient.generation
        end
    end
    function gradient.update(index, from, to, thickness, visible)
        if gradient.renderer == "UIGradient" then
            local lines = gradient.segments[index]
            if lines then for _, line in ipairs(lines) do if line.Visible then line.Visible = false end end end
            gradient.updateGui(index, from, to, thickness, visible)
            return
        end
        if gradient.gui[index] then gradient.gui[index].frame.Visible = false end
        local lines = gradient.segments[index]
        if not lines and visible then
            lines = {}; gradient.segments[index] = lines
            for i = 1, 8 do lines[i] = drawing("Line", {Visible = false, ZIndex = 2}) end
        end
        if not lines then return end
        for i, line in ipairs(lines) do
            line.Visible = visible
            if visible then
                local a, b = (i - 1) / #lines, i / #lines
                local t = (a + b) / 2
                line.From, line.To = from + (to - from) * a, from + (to - from) * b
                line.Color = gradient.inner:Lerp(gradient.outer, t)
                line.Transparency = gradient.innerOpacity + (gradient.outerOpacity - gradient.innerOpacity) * t
                line.Thickness = thickness
            end
        end
    end
    display:Toggle({Name = "Crosshair gradient", Flag = "crosshair_gradient", Callback = function(v) gradient.enabled = v; if not v then gradient.hide() end end})
    display:Dropdown({Name = "Crosshair gradient renderer", Flag = "crosshair_gradient_renderer", Content = {"Drawing", "UIGradient"}, Default = "Drawing", Callback = function(v) gradient.hide(); gradient.renderer = v end})
    display:Label({Message = "Crosshair gradient inner"}):ColorPicker({Flag = "crosshair_gradient_inner", Default = gradient.inner, Callback = function(v) gradient.inner = v; gradient.generation += 1 end})
    display:Label({Message = "Crosshair gradient outer"}):ColorPicker({Flag = "crosshair_gradient_outer", Default = gradient.outer, Callback = function(v) gradient.outer = v; gradient.generation += 1 end})
    display:Slider({Name = "Gradient inner opacity", Flag = "crosshair_gradient_inner_opacity", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) gradient.innerOpacity = v / 100; gradient.generation += 1 end})
    display:Slider({Name = "Gradient outer opacity", Flag = "crosshair_gradient_outer_opacity", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) gradient.outerOpacity = v / 100; gradient.generation += 1 end})
    display:Label({Message = "Crosshair outline color"}):ColorPicker({Flag = "crosshair_outline_color", Default = gradient.outline, Callback = function(v) gradient.outline = v end})
    display:Slider({Name = "Crosshair outline opacity", Flag = "crosshair_outline_opacity", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) gradient.outlineOpacity = v / 100 end})
end
display:Toggle({Name = "Outline", Flag = "crosshair_outline", Default = true, Callback = function(v) state.crosshairOutline = v end})
display:Toggle({Name = "Center dot", Flag = "crosshair_dot", Callback = function(v) state.dot = v end})
display:Toggle({Name = "Divide crosshair gap", Flag = "crosshair_divide_gap", Callback = function(v) state.crosshairDivideGap = v end})
display:Dropdown({Name = "Crosshair text font", Flag = "crosshair_font", Content = {"UI", "System", "Plex", "Monospace"}, Default = "Plex", Callback = function(v) state.crosshairFont = ({UI = 0, System = 1, Plex = 2, Monospace = 3})[v] or 2 end})
display:Toggle({Name = "Rainbow", Flag = "crosshair_rainbow", Callback = function(v) state.crosshairRainbow = v end})
display:Toggle({Name = "Pulse radius", Flag = "crosshair_pulse", Callback = function(v) state.crosshairPulse = v end})
display:Toggle({Name = "Crosshair text", Flag = "crosshair_text", Callback = function(v) state.crosshairText = v end})
state.crosshairLogoColor, state.crosshairLabelColor = Color3.new(1, 1, 1), Color3.new(1, 1, 1)
display:Toggle({Name = "Crosshair logo", Flag = "crosshair_logo", Callback = function(v) state.crosshairLogo = v end})
display:Label({Message = "Crosshair logo color"}):ColorPicker({Flag = "crosshair_logo_color", Default = state.crosshairLogoColor, Callback = function(v) state.crosshairLogoColor = v end})
display:Slider({Name = "Logo fade offset", Flag = "crosshair_logo_fade", Min = 0, Max = 5, Decimal = 0.1, Default = 0, Callback = function(v) state.crosshairLogoFade = v end})
display:Toggle({Name = "Separate crosshair text color", Flag = "crosshair_text_separate_color", Callback = function(v) state.crosshairTextSeparate = v end})
display:Label({Message = "Crosshair text color"}):ColorPicker({Flag = "crosshair_text_color", Default = state.crosshairLabelColor, Callback = function(v) state.crosshairLabelColor = v end})
display:TextBox({Name = "Crosshair label", Flag = "crosshair_text_value", Default = "gamesense", Placeholder = "Enter crosshair text", Callback = function(v) state.crosshairTextValue = v end})
display:Slider({Name = "Text offset", Flag = "crosshair_text_offset", Min = 0, Max = 100, Default = 20, Callback = function(v) state.crosshairTextOffset = v end})
display:Slider({Name = "Gap", Flag = "crosshair_gap", Min = 0, Max = 50, Default = 5, Callback = function(v) state.gap = v end})
display:Slider({Name = "Radius", Flag = "crosshair_radius", Min = 1, Max = 100, Default = 10, Callback = function(v) state.radius = v end})
display:Slider({Name = "Rotation angle", Flag = "crosshair_rotation", Min = -180, Max = 180, Default = 0, Callback = function(v) state.crosshairRotation = v end})
display:Toggle({Name = "Animate length (Gamesense geometry)", Flag = "crosshair_animate_length", Callback = function(v) state.crosshairAnimateLength = v end})
display:Slider({Name = "Animated length", Flag = "crosshair_length_value", Min = 1, Max = 100, Default = 19, Callback = function(v) state.crosshairLengthValue = v end})
display:Toggle({Name = "Animate gap (Gamesense geometry)", Flag = "crosshair_animate_gap", Callback = function(v) state.crosshairAnimateGap = v end})
display:Slider({Name = "Animated gap", Flag = "crosshair_gap_value", Min = 0, Max = 100, Default = 36, Callback = function(v) state.crosshairGapValue = v end})
display:Toggle({Name = "Pin.Reta source timing", Flag = "crosshair_pin_timing", Callback = function(v)
    state.crosshairPinTiming = v
    state.crosshairPinAngle, state.crosshairPinAlpha, state.crosshairPinReverse = 0, 0, false
end})
display:Toggle({Name = "Pin.Reta resize", Flag = "crosshair_pin_resize", Callback = function(v) state.crosshairPinResize = v end})
display:Slider({Name = "Pin.Reta animation speed", Flag = "crosshair_pin_speed", Min = 0.1, Max = 15, Decimal = 0.1, Default = 3, Callback = function(v) state.crosshairPinSpeed = v end})
display:Toggle({Name = "Backtrack linear resize", Flag = "crosshair_source_resize", Callback = function(v) state.crosshairSourceResize = v; state.crosshairResizeElapsed = 0 end})
display:Slider({Name = "Crosshair animation speed", Flag = "crosshair_animation_speed", Min = 0.1, Max = 5, Decimal = 0.1, Default = 1, Callback = function(v) state.crosshairAnimationSpeed = v end})
display:Slider({Name = "Rotation speed", Flag = "crosshair_speed", Min = -360, Max = 360, Default = 0, Callback = function(v) state.crosshairSpeed = v end})
display:Slider({Name = "Thickness", Flag = "crosshair_thickness", Min = 0.1, Max = 10, Decimal = 0.1, Default = 1, Callback = function(v) state.thickness = v end})
display:Toggle({Name = "Override FOV", Flag = "fov_enabled", Callback = function(v)
    state.fovEnabled = v
    if not v and not state.zoom and initialFov and Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = initialFov end
end})
display:Slider({Name = "Camera FOV", Flag = "camera_fov", Min = 40, Max = 120, Default = 70, Callback = function(v) state.fov = v end})
display:Toggle({Name = "Zoom", Flag = "zoom", Callback = function(v)
    state.zoom = v
    if not v and not state.fovEnabled and initialFov and Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = initialFov end
end})
display:Label({Message = "Zoom hotkey (toggle)"}):Keybind({Default = Enum.KeyCode.Z, UseMode = false, Callback = function(key) state.zoomKey = key end})
display:Slider({Name = "Zoom FOV", Flag = "zoom_fov", Min = 10, Max = 70, Default = 30, Callback = function(v) state.zoomSize = v end})

local deltaVisuals = Misc:Section({Name = "Project Delta visuals", Side = "Right", Fill = true})
deltaVisuals = state.organizeSection(Misc, deltaVisuals, {
    {name = "Viewmodel appearance", side = "Right", patterns = {"vm_", "viewmodel", "arm chams", "gun chams", "muzzle"}},
    {name = "Self chams and pitch", side = "Right", patterns = {"self_", "self cham", "visual_pitch", "visualize_pitch", "pitch"}},
    {name = "Interface removals", side = "Right", patterns = {"ui_removals", "hide_game_ui", "interface removal", "hide game ui", "whiz"}},
})
deltaVisuals:Toggle({Name = "Remove screen effects", Flag = "remove_screen_fx", Callback = function(v) state.screenEffects = v end})
deltaVisuals:Toggle({Name = "Viewmodel offset", Flag = "vm_enabled", Callback = function(v) state.viewmodelEnabled = v end})
deltaVisuals:Slider({Name = "Viewmodel X", Flag = "vm_x", Min = -5, Max = 5, Decimal = 0.1, Default = 0, Callback = function(v) state.viewmodelX = v end})
deltaVisuals:Slider({Name = "Viewmodel Y", Flag = "vm_y", Min = -5, Max = 5, Decimal = 0.1, Default = 0, Callback = function(v) state.viewmodelY = v end})
deltaVisuals:Slider({Name = "Viewmodel Z", Flag = "vm_z", Min = -5, Max = 5, Decimal = 0.1, Default = 0, Callback = function(v) state.viewmodelZ = v end})

-- Backtrack-style third-person pitch visualization, local joint only.
-- This never changes the UpdateTilt remote or outgoing projectile calls.
do
    local pitch = {enabled = false, custom = false, value = 0, joint = nil, base = nil, applied = nil}
    state.pitchVisual = pitch
    function pitch.restore()
        pcall(function() if pitch.joint and pitch.joint.Parent and pitch.base and pitch.joint.C0 == pitch.applied then pitch.joint.C0 = pitch.base end end)
        pitch.joint, pitch.base, pitch.applied = nil, nil, nil
    end
    function pitch.update(character, thirdEnabled)
        local torso = character and character:FindFirstChild("UpperTorso")
        local joint = torso and torso:FindFirstChild("Waist")
        if not pitch.enabled or not thirdEnabled or not joint or not joint:IsA("Motor6D") then pitch.restore(); return end
        if pitch.joint ~= joint then pitch.restore(); pitch.joint, pitch.base = joint, joint.C0 end
        pcall(function()
            if pitch.applied and joint.C0 ~= pitch.applied then pitch.base = joint.C0 end
            local value = pitch.custom and pitch.value or character:GetAttribute("UpAngle")
            value = type(value) == "number" and math.clamp(value, -0.7, 0.7) or 0
            local applied = pitch.base * CFrame.Angles(value, 0, 0)
            joint.C0, pitch.applied = applied, applied
        end)
    end
    deltaVisuals:Toggle({Name = "Visualize pitch (third person)", Flag = "visualize_pitch", Callback = function(v) pitch.enabled = v; if not v then pitch.restore() end end})
    deltaVisuals:Toggle({Name = "Custom visual pitch", Flag = "visual_pitch_custom", Callback = function(v) pitch.custom = v end})
    deltaVisuals:Slider({Name = "Visual pitch (radians)", Flag = "visual_pitch_value", Min = -0.7, Max = 0.7, Decimal = 0.1, Default = 0, Callback = function(v) pitch.value = v end})
    deltaVisuals:Label({Message = "Local appearance only; does not spoof server pitch"})
    Library:Connection(RunService.Heartbeat, function()
        if not pitch.enabled then return end
        pitch.update(Client.Character, thirdPerson.enabled and not state.freecamOn)
    end, "local third person pitch")
end

-- Project Delta viewmodels use textured meshes and SurfaceAppearance. Suppress
-- those assets locally while chams are active, and restore them on disable.
local vmStyle = {arms = false, gun = false, hideArms = false, removeClothing = false, armTransparency = 0, gunTransparency = 0, armColor = Color3.new(1, 1, 1), gunColor = Color3.new(1, 1, 1), armMaterial = "SmoothPlastic", gunMaterial = "SmoothPlastic"}
local vmParts, vmSurfaces = {}, {}
local function restoreVmPart(part, saved)
    pcall(function()
        if part.Parent then
            part.Color, part.Material, part.LocalTransparencyModifier = saved.color, saved.material, saved.transparency
            if saved.texture ~= nil and part:IsA("MeshPart") then part.TextureID = saved.texture end
        end
    end)
    vmParts[part] = nil
end
local function restoreVmParts()
    for part, saved in pairs(vmParts) do restoreVmPart(part, saved) end
    for surface, parent in pairs(vmSurfaces) do
        pcall(function() if parent.Parent then surface.Parent = parent end end)
        vmSurfaces[surface] = nil
    end
end
-- Backtrack viewmodel highlight, independent of texture-altering chams.
do
    local glow = {enabled = false, fill = Color3.fromRGB(255, 98, 127), outline = Color3.fromRGB(255, 98, 127), fillAlpha = 0.5, outlineAlpha = 0.5, useMultipliers = false, fillMultiplier = 1, outlineMultiplier = 1}
    state.viewmodelHighlight = glow
    function glow.clear()
        if glow.object then pcall(function() glow.object:Destroy() end) end
        glow.object, glow.model = nil, nil
    end
    function glow.update()
        local camera = Workspace.CurrentCamera
        local model = camera and camera:FindFirstChild("ViewModel")
        if not glow.enabled or not model then glow.clear(); return end
        if glow.model ~= model or not glow.object then
            glow.clear()
            local object = Instance.new("Highlight")
            object.Name, object.Parent = "OvertonightViewmodelHighlight", Library.UI.ScreenGUI
            glow.object, glow.model = object, model
        end
        local object = glow.object
        object.Adornee, object.Enabled = model, true
        object.DepthMode = Enum.HighlightDepthMode.Occluded
        object.FillColor, object.OutlineColor = glow.fill, glow.outline
        local fillMultiplier = glow.useMultipliers and glow.fillMultiplier or 1
        local outlineMultiplier = glow.useMultipliers and glow.outlineMultiplier or 1
        object.FillTransparency = math.clamp(glow.fillAlpha * fillMultiplier, 0, 1)
        object.OutlineTransparency = math.clamp(glow.outlineAlpha * outlineMultiplier, 0, 1)
    end
    deltaVisuals:Toggle({Name = "Viewmodel highlight", Flag = "vm_highlight", Callback = function(v) glow.enabled = v; glow.update() end})
    deltaVisuals:Label({Message = "Viewmodel highlight fill"}):ColorPicker({Flag = "vm_highlight_fill", Default = glow.fill, Callback = function(v) glow.fill = v end})
    deltaVisuals:Label({Message = "Viewmodel highlight outline"}):ColorPicker({Flag = "vm_highlight_outline", Default = glow.outline, Callback = function(v) glow.outline = v end})
    deltaVisuals:Slider({Name = "Highlight fill transparency", Flag = "vm_highlight_fill_alpha", Min = 0, Max = 100, Default = 50, Ending = "%", Callback = function(v) glow.fillAlpha = v / 100 end})
    deltaVisuals:Slider({Name = "Highlight outline transparency", Flag = "vm_highlight_outline_alpha", Min = 0, Max = 100, Default = 50, Ending = "%", Callback = function(v) glow.outlineAlpha = v / 100 end})
    deltaVisuals:Toggle({Name = "Use highlight transparency multipliers", Flag = "vm_highlight_multiplier_enabled", Callback = function(v) glow.useMultipliers = v; glow.update() end})
    deltaVisuals:Slider({Name = "Highlight fill multiplier", Flag = "vm_highlight_multiplier_fill", Min = -20, Max = 20, Decimal = 0.1, Default = 1, Callback = function(v) glow.fillMultiplier = v; glow.update() end})
    deltaVisuals:Slider({Name = "Highlight outline multiplier", Flag = "vm_highlight_multiplier_outline", Min = -20, Max = 20, Decimal = 0.1, Default = 1, Callback = function(v) glow.outlineMultiplier = v; glow.update() end})
    Library:Connection(RunService.Heartbeat, function()
        if not glow.enabled or os.clock() - (glow.last or 0) < 0.2 then return end
        glow.last = os.clock(); glow.update()
    end, "viewmodel highlight")
end
deltaVisuals:Toggle({Name = "Arm chams", Flag = "vm_arm_chams", Callback = function(v) vmStyle.arms = v end})
deltaVisuals:Toggle({Name = "Gun chams", Flag = "vm_gun_chams", Callback = function(v) vmStyle.gun = v end})
deltaVisuals:Toggle({Name = "Remove viewmodel clothing", Flag = "vm_remove_clothing", Callback = function(v) vmStyle.removeClothing = v end})
deltaVisuals:Toggle({Name = "Hide arms", Flag = "vm_hide_arms", Callback = function(v) vmStyle.hideArms = v end})
deltaVisuals:Label({Message = "Arm color"}):ColorPicker({Flag = "vm_arm_color", Default = vmStyle.armColor, Callback = function(v) vmStyle.armColor = v end})
deltaVisuals:Label({Message = "Gun color"}):ColorPicker({Flag = "vm_gun_color", Default = vmStyle.gunColor, Callback = function(v) vmStyle.gunColor = v end})
deltaVisuals:Slider({Name = "Arm chams transparency", Flag = "vm_arm_transparency", Min = 0, Max = 100, Default = 0, Ending = "%", Callback = function(v) vmStyle.armTransparency = v / 100 end})
deltaVisuals:Slider({Name = "Gun chams transparency", Flag = "vm_gun_transparency", Min = 0, Max = 99, Default = 0, Ending = "%", Callback = function(v) vmStyle.gunTransparency = v / 100 end})
local vmMaterials = {"SmoothPlastic", "ForceField", "Neon", "Plastic", "Glass"}
deltaVisuals:Dropdown({Name = "Arm material", Flag = "vm_arm_material", Content = vmMaterials, Default = "SmoothPlastic", Callback = function(v) vmStyle.armMaterial = v end})
deltaVisuals:Dropdown({Name = "Gun material", Flag = "vm_gun_material", Content = vmMaterials, Default = "SmoothPlastic", Callback = function(v) vmStyle.gunMaterial = v end})
local lastVmStyle = 0
Library:Connection(RunService.Heartbeat, function()
    if os.clock() - lastVmStyle < 0.1 then return end
    lastVmStyle = os.clock()
    local camera = Workspace.CurrentCamera
    local vm = camera and (camera:FindFirstChild("ViewModel") or camera:FindFirstChildOfClass("Model"))
    local active = vm and (vmStyle.arms or vmStyle.gun or vmStyle.hideArms or vmStyle.removeClothing)
    if not active then restoreVmParts(); return end
    local item = vm:FindFirstChild("Item")
    local excluded = {Muzzle=true, SightMark=true, AimPart=true, SmokePart=true, FirePoint=true, Flash=true, Flame=true}
    local desiredParts, desiredSurfaces, clothing = {}, {}, {}
    if vmStyle.removeClothing then
        for _, model in ipairs(vm:GetChildren()) do
            if model:IsA("Model") then
                local itemType = model:GetAttribute("ItemType")
                if itemType == "Shirt" or itemType == "Gloves" then clothing[model] = true end
            end
        end
    end
    for _, part in ipairs(vm:GetDescendants()) do
        if part:IsA("BasePart") then
            local gun = item and (part == item or part:IsDescendantOf(item)) and not excluded[part.Name] and part.Transparency < 1
            local name = part.Name:lower()
            local container = part.Parent
            local shirt = container and container:IsA("Model") and (container:FindFirstChild("LL") or container:FindFirstChild("LH"))
            local arm = not gun and (name:find("arm", 1, true) or name:find("hand", 1, true) or shirt)
            local clothingPart = false
            for model in pairs(clothing) do if part:IsDescendantOf(model) then clothingPart = true; break end end
            local hide = (arm and vmStyle.hideArms) or clothingPart
            local tint = not hide and (gun and vmStyle.gun or arm and vmStyle.arms)
            if tint or hide then
                desiredParts[part] = true
                if not vmParts[part] then vmParts[part] = {color = part.Color, material = part.Material, transparency = part.LocalTransparencyModifier, texture = part:IsA("MeshPart") and part.TextureID or nil} end
                local saved = vmParts[part]
                if tint then
                    part.Color = gun and vmStyle.gunColor or vmStyle.armColor
                    part.Material = Enum.Material[gun and vmStyle.gunMaterial or vmStyle.armMaterial]
                    if part:IsA("MeshPart") then pcall(function() part.TextureID = "" end) end
                    local surface = part:FindFirstChildOfClass("SurfaceAppearance")
                    if surface then vmSurfaces[surface] = part; pcall(function() surface.Parent = nil end) end
                    for detached, parent in pairs(vmSurfaces) do if parent == part then desiredSurfaces[detached] = true end end
                else
                    part.Color, part.Material = saved.color, saved.material
                    if saved.texture ~= nil and part:IsA("MeshPart") then pcall(function() part.TextureID = saved.texture end) end
                end
                local tintTransparency = gun and vmStyle.gunTransparency or vmStyle.armTransparency
                part.LocalTransparencyModifier = hide and 1 or (1 - (1 - saved.transparency) * (1 - tintTransparency))
            end
        end
    end
    for part, saved in pairs(vmParts) do if not desiredParts[part] then restoreVmPart(part, saved) end end
    for surface, parent in pairs(vmSurfaces) do
        if not desiredSurfaces[surface] then
            pcall(function() if parent.Parent then surface.Parent = parent end end)
            vmSurfaces[surface] = nil
        end
    end
end, "viewmodel appearance")

-- Backtrack local-character chams: direct body meshes and ItemType clothing
-- meshes only. Saved values are restored independently on respawn/disable.
do
    local selfChams = {enabled = false, removeClothing = false, material = "ForceField", color = Color3.fromRGB(255, 98, 127), transparency = 0.5, parts = {}, surfaces = {}}
    state.selfChams = selfChams
    function selfChams.restorePart(part, saved)
        pcall(function()
            if part.Parent then
                for property, value in pairs(saved.original) do
                    if part[property] == saved.applied[property] then part[property] = value end
                end
            end
        end)
        selfChams.parts[part] = nil
    end
    function selfChams.restoreSurface(surface, parent)
        pcall(function() if surface.Parent == nil and parent.Parent then surface.Parent = parent end end)
        selfChams.surfaces[surface] = nil
    end
    function selfChams.clear()
        for part, saved in pairs(selfChams.parts) do selfChams.restorePart(part, saved) end
        for surface, parent in pairs(selfChams.surfaces) do selfChams.restoreSurface(surface, parent) end
    end
    function selfChams.update(character)
        if not selfChams.enabled or not character or not character.Parent then selfChams.clear(); return end
        local eligible, desiredSurfaces = {}, {}
        local function apply(part, clothing)
            if not part:IsA("MeshPart") or part.Name == "FaceHitBox" or part.Name == "HeadTopHitBox" then return end
            eligible[part] = true
            pcall(function()
                local saved = selfChams.parts[part]
                if not saved then saved = {original = {}, applied = {}}; selfChams.parts[part] = saved end
                local values = {Material = Enum.Material[selfChams.material] or Enum.Material.ForceField, Color = selfChams.color, LocalTransparencyModifier = clothing and selfChams.removeClothing and 1 or selfChams.transparency}
                for property, value in pairs(values) do
                    local current = part[property]
                    if saved.applied[property] == nil or current ~= saved.applied[property] then saved.original[property] = current end
                    part[property], saved.applied[property] = value, value
                end
                local surface = part:FindFirstChildOfClass("SurfaceAppearance")
                if surface then selfChams.surfaces[surface] = part; surface.Parent = nil end
                for detached, parent in pairs(selfChams.surfaces) do if parent == part then desiredSurfaces[detached] = true end end
            end)
        end
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("MeshPart") then apply(child, false)
            elseif child:IsA("Model") and child:GetAttribute("ItemType") then
                for _, part in ipairs(child:GetChildren()) do apply(part, true) end
            end
        end
        for part, saved in pairs(selfChams.parts) do if not eligible[part] then selfChams.restorePart(part, saved) end end
        for surface, parent in pairs(selfChams.surfaces) do if not desiredSurfaces[surface] then selfChams.restoreSurface(surface, parent) end end
    end
    deltaVisuals:Toggle({Name = "Self chams (local)", Flag = "self_chams", Callback = function(v) selfChams.enabled = v; if not v then selfChams.clear() end end})
    deltaVisuals:Toggle({Name = "Self chams hide equipped clothing", Flag = "self_remove_clothing", Callback = function(v) selfChams.removeClothing = v end})
    deltaVisuals:Dropdown({Name = "Self chams material", Flag = "self_chams_material", Content = {"ForceField", "Glass", "Neon", "SmoothPlastic"}, Default = "ForceField", Callback = function(v) selfChams.material = v end})
    deltaVisuals:Label({Message = "Self chams color"}):ColorPicker({Flag = "self_chams_color", Default = selfChams.color, Callback = function(v) selfChams.color = v end})
    deltaVisuals:Slider({Name = "Self chams transparency", Flag = "self_chams_transparency", Min = 0, Max = 99, Default = 50, Ending = "%", Callback = function(v) selfChams.transparency = v / 100 end})
    Library:Connection(RunService.Heartbeat, function()
        if not selfChams.enabled or os.clock() - (selfChams.last or 0) < 0.2 then return end
        selfChams.last = os.clock(); selfChams.update(Client.Character)
    end, "self material chams")
end

-- Both muzzle features inspect the same camera tree. Reuse a short-lived
-- snapshot so enabling both does not traverse it twice in the same tick.
state.muzzleSnapshot = {camera = nil, at = 0, objects = nil}
function state.getMuzzleSnapshot(camera, now)
    local cache = state.muzzleSnapshot
    if cache.camera ~= camera or not cache.objects or now - cache.at >= 0.09 or now < cache.at then
        cache.camera, cache.at, cache.objects = camera, now, camera:GetDescendants()
    end
    return cache.objects
end

-- Suppress matching viewmodel muzzle effects without destroying instances.
local muzzleHidden = false
local muzzleOriginal = setmetatable({}, {__mode = "k"})
local function restoreMuzzle()
    for effect, enabled in pairs(muzzleOriginal) do
        pcall(function() if effect.Parent then effect.Enabled = enabled end end)
        muzzleOriginal[effect] = nil
    end
end
deltaVisuals:Toggle({Name = "Remove muzzle flash", Flag = "vm_no_muzzle", Callback = function(v)
    muzzleHidden = v
    if not v then restoreMuzzle(); state.muzzleSnapshot.objects = nil; state.muzzleSnapshot.camera = nil end
end})
local lastMuzzleScan = 0
Library:Connection(RunService.Heartbeat, function()
    if not muzzleHidden or os.clock() - lastMuzzleScan < 0.1 then return end
    lastMuzzleScan = os.clock()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    for _, effect in ipairs(state.getMuzzleSnapshot(camera, os.clock())) do
        if effect:IsA("ParticleEmitter") or effect:IsA("Light") or effect:IsA("Beam") then
            local name = effect.Name:lower()
            local parent = effect.Parent and effect.Parent.Name:lower() or ""
            if name:find("flash", 1, true) or name:find("muzzle", 1, true) or name:find("smoke", 1, true) or name:find("spark", 1, true) or parent:find("muzzle", 1, true) or parent:find("aimpart", 1, true) then
                if muzzleOriginal[effect] == nil then muzzleOriginal[effect] = effect.Enabled end
                effect.Enabled = false
                if effect:IsA("ParticleEmitter") then effect:Clear() end
            end
        end
    end
end, "muzzle flash suppression")

-- Pin.Reta custom muzzle tint. Only muzzle-associated objects are changed;
-- their properties are restored independently of the no-flash option.
local muzzleTint = {enabled = false, color = Color3.fromRGB(255, 100, 0), saved = setmetatable({}, {__mode = "k"}), lastScan = 0}
local function restoreMuzzleTint()
    for object, saved in pairs(muzzleTint.saved) do
        pcall(function()
            if object.Parent then
                object.Color = saved.color
                if saved.light then object.Brightness, object.Range = saved.brightness, saved.range end
            end
        end)
        muzzleTint.saved[object] = nil
    end
end
deltaVisuals:Toggle({Name = "Custom muzzle color", Flag = "vm_muzzle_color_enabled", Callback = function(v) muzzleTint.enabled = v; if not v then restoreMuzzleTint(); state.muzzleSnapshot.objects = nil; state.muzzleSnapshot.camera = nil end end})
deltaVisuals:Label({Message = "Muzzle color"}):ColorPicker({Flag = "vm_muzzle_color", Default = muzzleTint.color, Callback = function(v) muzzleTint.color = v end})
Library:Connection(RunService.Heartbeat, function()
    if not muzzleTint.enabled or os.clock() - muzzleTint.lastScan < 0.1 then return end
    muzzleTint.lastScan = os.clock()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    for _, object in ipairs(state.getMuzzleSnapshot(camera, os.clock())) do
        local name = object.Name:lower()
        local parentName = object.Parent and object.Parent.Name:lower() or ""
        local muzzle = name:find("flash", 1, true) or name:find("muzzle", 1, true) or name:find("smoke", 1, true) or parentName:find("muzzle", 1, true) or parentName:find("aimpart", 1, true)
        if muzzle and (object:IsA("Light") or object:IsA("ParticleEmitter") or object:IsA("BasePart")) then
            if not muzzleTint.saved[object] then
                muzzleTint.saved[object] = {color = object.Color, light = object:IsA("Light"), brightness = object:IsA("Light") and object.Brightness or nil, range = object:IsA("Light") and object.Range or nil}
            end
            if object:IsA("ParticleEmitter") then object.Color = ColorSequence.new(muzzleTint.color)
            else
                object.Color = muzzleTint.color
                if object:IsA("Light") then object.Brightness, object.Range = 25, 25 end
            end
        end
    end
end, "custom muzzle tint")

-- Backtrack's local GUI removals, restricted to the original named paths.
-- Capture baselines and restore only properties still owned by this feature.
do
    local Lighting = game:GetService("Lighting")
    local removals = {enabled = false, selected = {}, hideUi = false, hideElements = {}, saved = setmetatable({}, {__mode = "k"})}
    state.uiRemovals = removals
    function removals.update()
        local wanted = {}
        local function set(object, property, value)
            if not object then return end
            local bucket = removals.saved[object]
            if not bucket then bucket = {}; removals.saved[object] = bucket end
            local saved = bucket[property]
            local ok, current = pcall(function() return object[property] end)
            if not ok then return end
            if not saved then saved = {original = current}; bucket[property] = saved
            elseif current ~= saved.applied then saved.original = current end
            local applied = pcall(function() object[property] = value end)
            if applied then saved.applied = value; wanted[object] = wanted[object] or {}; wanted[object][property] = true end
        end
        local function child(parent, name) return parent and parent:FindFirstChild(name) end
        local function chosen(name) return removals.enabled and table.find(removals.selected, name) ~= nil end
        local gui = Client:FindFirstChildOfClass("PlayerGui")
        local main = child(gui, "MainGui")
        local noInset = child(gui, "NoInsetGui")
        local effects = child(child(noInset, "MainFrame"), "ScreenEffects")
        local backpack = child(child(main, "MainFrame"), "BackpackFrame")
        if chosen("Visor") then for _, name in ipairs({"HelmetMask", "Visor", "Mask"}) do set(child(effects, name), "Visible", false) end end
        if chosen("Parallax") then set(child(child(effects, "Parallax"), "Parallax"), "Visible", false) end
        if chosen("Flashbang") then set(child(child(effects, "Flashbang"), "ImageLabel"), "Visible", false) end
        if chosen("Gas Mask") then set(child(child(child(effects, "Mask"), "GP5"), "GasMask"), "Volume", 0) end
        if chosen("Inventory Blur") then set(child(Lighting, "InventoryBlur"), "Enabled", false) end
        if backpack then for _, frame in ipairs(backpack:GetChildren()) do
            if frame:IsA("Frame") then
                if chosen("Inventory Background") then set(frame, "BackgroundTransparency", 1) end
                if chosen("Inventory Decoration") then set(child(frame, "Decor"), "Visible", false) end
            end
        end end
        if removals.hideUi then
            if table.find(removals.hideElements, "MainGui") then set(main, "Enabled", false) end
            if table.find(removals.hideElements, "ServerInfo") then set(child(gui, "ServerInfo"), "Enabled", false) end
        end
        for object, bucket in pairs(removals.saved) do
            for property, saved in pairs(bucket) do
                if not (wanted[object] and wanted[object][property]) then
                    pcall(function() if object.Parent and object[property] == saved.applied then object[property] = saved.original end end)
                    bucket[property] = nil
                end
            end
            if not next(bucket) then removals.saved[object] = nil end
        end
    end
    function removals.clear() removals.enabled, removals.hideUi = false, false; removals.update() end
    deltaVisuals:Toggle({Name = "Enable interface removals", Flag = "ui_removals_enabled", Callback = function(v) removals.enabled = v; removals.update() end})
    deltaVisuals:MultiBox({Name = "Remove UI effects", Flag = "ui_removals", Content = {"Flashbang", "Gas Mask", "Parallax", "Visor", "Inventory Background", "Inventory Blur", "Inventory Decoration"}, Default = {"Visor"}, Callback = function(v) removals.selected = v; removals.update() end})
    deltaVisuals:Toggle({Name = "Hide game UI", Flag = "hide_game_ui", Callback = function(v) removals.hideUi = v; removals.update() end})
    deltaVisuals:MultiBox({Name = "Game UI elements", Flag = "hide_game_elements", Content = {"MainGui", "ServerInfo"}, Default = {}, Callback = function(v) removals.hideElements = v; removals.update() end})
    Library:Connection(RunService.Heartbeat, function()
        if not removals.enabled and not removals.hideUi then return end
        if os.clock() - (removals.last or 0) < 0.3 then return end
        removals.last = os.clock(); removals.update()
    end, "game UI removals")
end

-- Backtrack whiz volume override on the replicated SFX/Whiz templates.
do
    local whiz = {enabled = false, volume = 0.5, saved = setmetatable({}, {__mode = "k"})}
    state.whiz = whiz
    function whiz.clear()
        for sound, saved in pairs(whiz.saved) do
            pcall(function() if sound.Parent and sound.Volume == saved.applied then sound.Volume = saved.original end end)
            whiz.saved[sound] = nil
        end
    end
    function whiz.update()
        if not whiz.enabled then whiz.clear(); return end
        local sfx = ReplicatedStorage:FindFirstChild("SFX")
        local folder = sfx and sfx:FindFirstChild("Whiz")
        local seen = {}
        if folder then for _, sound in ipairs(folder:GetChildren()) do
            if sound:IsA("Sound") then
                seen[sound] = true
                local saved = whiz.saved[sound]
                if not saved then saved = {original = sound.Volume}; whiz.saved[sound] = saved
                elseif sound.Volume ~= saved.applied then saved.original = sound.Volume end
                sound.Volume, saved.applied = whiz.volume, whiz.volume
            end
        end end
        for sound, saved in pairs(whiz.saved) do
            if not seen[sound] then
                pcall(function() if sound.Parent and sound.Volume == saved.applied then sound.Volume = saved.original end end)
                whiz.saved[sound] = nil
            end
        end
    end
    deltaVisuals:Toggle({Name = "Override bullet whiz volume", Flag = "whiz_override", Callback = function(v) whiz.enabled = v; whiz.update() end})
    deltaVisuals:Slider({Name = "Bullet whiz volume", Flag = "whiz_volume", Min = 0, Max = 2, Decimal = 0.1, Default = 0.5, Callback = function(v) whiz.volume = v; whiz.update() end})
    Library:Connection(RunService.Heartbeat, function()
        if not whiz.enabled or os.clock() - (whiz.last or 0) < 0.5 then return end
        whiz.last = os.clock(); whiz.update()
    end, "bullet whiz volume")
end

-- Reversible world settings. Only capture values when an option first takes
-- control, so changing a slider does not corrupt the original snapshot.
local Lighting = game:GetService("Lighting")
local worldState = {time = false, hour = Lighting.ClockTime, ambient = false,
    indoor = Color3.fromRGB(90, 90, 90), outdoor = Color3.fromRGB(150, 150, 150),
    fog = false, shadows = false, foliage = false, grass = false, potato = false}
local worldOriginal = {}
local foliageOriginal = setmetatable({}, {__mode = "k"})
local grassOriginal
local function setLightingOverride(property, enabled, value)
    if enabled then
        if worldOriginal[property] == nil then worldOriginal[property] = Lighting[property] end
        Lighting[property] = value
    elseif worldOriginal[property] ~= nil then
        Lighting[property] = worldOriginal[property]
        worldOriginal[property] = nil
    end
end
local function restoreFoliage()
    for part, original in pairs(foliageOriginal) do
        pcall(function() if part.Parent then part.LocalTransparencyModifier = original end end)
        foliageOriginal[part] = nil
    end
end
local function applyWorldSettings()
    setLightingOverride("ClockTime", worldState.time, worldState.hour)
    setLightingOverride("Ambient", worldState.ambient, worldState.indoor)
    setLightingOverride("OutdoorAmbient", worldState.ambient, worldState.outdoor)
    setLightingOverride("FogEnd", worldState.fog or worldState.potato, 1000000)
    setLightingOverride("GlobalShadows", worldState.shadows or worldState.potato, false)
end
local world = Misc:Section({Name = "World", Side = "Right", Fill = true})
world = state.organizeSection(Misc, world, {
    {name = "Terrain and foliage", side = "Right", patterns = {"terrain_", "terrain ", "foliage", "world_trees", "trees", "world_grass"}},
    {name = "Atmosphere and bloom", side = "Right", patterns = {"lighting_extra_", "atmosphere", "bloom", "glare", "haze", "fog density", "fog offset"}},
})
world:Toggle({Name = "Override time", Flag = "world_time", Callback = function(v) worldState.time = v; applyWorldSettings() end})
world:Slider({Name = "Time of day", Flag = "world_hour", Min = 0, Max = 24, Decimal = 0.1, Default = Lighting.ClockTime, Callback = function(v) worldState.hour = v end})
world:Toggle({Name = "Override ambient", Flag = "world_ambient", Callback = function(v) worldState.ambient = v; applyWorldSettings() end})
world:Label({Message = "Indoor ambient"}):ColorPicker({Flag = "world_indoor", Default = worldState.indoor, Callback = function(v) worldState.indoor = v end})
world:Label({Message = "Outdoor ambient"}):ColorPicker({Flag = "world_outdoor", Default = worldState.outdoor, Callback = function(v) worldState.outdoor = v end})
-- Tomboy sky presets. Restore only properties that still match our last write.
do
    local presets = {
        ["Default"] = {
            SkyboxLf = "rbxassetid://148943339", SkyboxBk = "rbxassetid://148943390",
            SkyboxDn = "rbxassetid://148943362", SkyboxFt = "rbxassetid://148943404",
            SkyboxRt = "rbxassetid://148943379", SkyboxUp = "rbxassetid://148943410"
        },
        ["Nebula"] = {
            SkyboxLf = "rbxassetid://159454286", SkyboxBk = "rbxassetid://159454299",
            SkyboxDn = "rbxassetid://159454296", SkyboxFt = "rbxassetid://159454293",
            SkyboxRt = "rbxassetid://159454300", SkyboxUp = "rbxassetid://159454288"
        },
        ["Blue Nebula"] = {
            SkyboxBk = "rbxassetid://79187608916257",  SkyboxDn = "rbxassetid://79187608916257",
            SkyboxFt = "rbxassetid://135345543970829", SkyboxLf = "rbxassetid://130684897818024",
            SkyboxRt = "rbxassetid://134117814265945", SkyboxUp = "rbxassetid://128019898265074"
        },
        ["Setting Hills"] = {
            SkyboxLf = "rbxassetid://264909758", SkyboxBk = "rbxassetid://264908339",
            SkyboxDn = "rbxassetid://264907909", SkyboxFt = "rbxassetid://264909420",
            SkyboxRt = "rbxassetid://264908886", SkyboxUp = "rbxassetid://264907379"
        },
        ["Blue Aurora"] = {
            SkyboxBk = "rbxassetid://12064107", SkyboxDn = "rbxassetid://12064152",
            SkyboxFt = "rbxassetid://12064121", SkyboxLf = "rbxassetid://12063984",
            SkyboxRt = "rbxassetid://12064115", SkyboxUp = "rbxassetid://12064131"
        },
        ["Red Aurora"] = {
            SkyboxBk = "rbxassetid://401664839", SkyboxDn = "rbxassetid://401664862",
            SkyboxFt = "rbxassetid://401664960", SkyboxLf = "rbxassetid://401664881",
            SkyboxRt = "rbxassetid://401664901", SkyboxUp = "rbxassetid://401664936"
        },
        ["Pink Vision"] = {
            SkyboxBk = "rbxassetid://6593929026", SkyboxDn = "rbxassetid://6593930140",
            SkyboxFt = "rbxassetid://6593931249", SkyboxLf = "rbxassetid://6593932587",
            SkyboxRt = "rbxassetid://6593933789", SkyboxUp = "rbxassetid://6593935319"
        },
        ["Twilight"] = {
            SkyboxBk = "rbxassetid://570557514", SkyboxDn = "rbxassetid://570557775",
            SkyboxFt = "rbxassetid://570557559", SkyboxLf = "rbxassetid://570557620",
            SkyboxRt = "rbxassetid://570557672", SkyboxUp = "rbxassetid://570557727"
        },
        ["Distopia"] = {
            SkyboxBk = "rbxassetid://2240134413", SkyboxDn = "rbxassetid://2240136039",
            SkyboxFt = "rbxassetid://2240130790", SkyboxLf = "rbxassetid://2240133550",
            SkyboxRt = "rbxassetid://2240132643", SkyboxUp = "rbxassetid://2240135222"
        },
        ["Peaceful"] = {
            SkyboxBk = "rbxassetid://73252679982122",  SkyboxDn = "rbxassetid://101074061181553",
            SkyboxFt = "rbxassetid://112572775732134", SkyboxLf = "rbxassetid://126931573973019",
            SkyboxRt = "rbxassetid://135908172504233", SkyboxUp = "rbxassetid://124514468649717"
        },
    }
    local skybox = {selected = "None", current = nil, lastScan = 0}
    state.skybox = skybox
    function skybox.release()
        local entry = skybox.current
        if not entry then return end
        local sky = entry.object
        pcall(function()
            if entry.created then
                local owned = true
                for key, value in pairs(entry.applied) do if sky[key] ~= value then owned = false; break end end
                if owned and sky.Parent then sky:Destroy()
                elseif sky.Parent then
                    for key, value in pairs(entry.original) do
                        if sky[key] == entry.applied[key] then sky[key] = value end
                    end
                end
            elseif sky.Parent then
                for key, value in pairs(entry.original) do
                    if sky[key] == entry.applied[key] then sky[key] = value end
                end
            end
        end)
        skybox.current = nil
    end
    function skybox.update()
        local preset = presets[skybox.selected]
        if not preset then skybox.release(); return end
        local sky = Lighting:FindFirstChildOfClass("Sky")
        if skybox.current and skybox.current.object ~= sky then skybox.release() end
        if not sky then
            sky = Instance.new("Sky")
            sky.Name, sky.Parent = "OvertonightSky", Lighting
            skybox.current = {object = sky, created = true, original = {}, applied = {}}
        end
        if not skybox.current then skybox.current = {object = sky, created = false, original = {}, applied = {}} end
        local entry = skybox.current
        for key, value in pairs(preset) do
            local ok, current = pcall(function() return sky[key] end)
            if ok then
                if entry.original[key] == nil or (entry.applied[key] and current ~= entry.applied[key]) then entry.original[key] = current end
                local changed = pcall(function() sky[key] = value end)
                if changed then entry.applied[key] = value end
            end
        end
    end
    world:Dropdown({Name = "Skybox preset", Flag = "world_skybox", Content = {"None", "Default", "Nebula", "Blue Nebula", "Setting Hills", "Blue Aurora", "Red Aurora", "Pink Vision", "Twilight", "Distopia", "Peaceful"}, Default = "None", Callback = function(v) skybox.selected = v; skybox.update() end})
    Library:Connection(RunService.Heartbeat, function()
        if skybox.selected == "None" or os.clock() - skybox.lastScan < 1 then return end
        skybox.lastScan = os.clock(); skybox.update()
    end, "skybox preset")
end
-- Tomboy cloud visibility, applied only to the terrain's Clouds instance.
do
    local clouds = {enabled = false, current = nil, lastScan = 0}
    state.clouds = clouds
    function clouds.release()
        local entry = clouds.current
        if entry then
            pcall(function() if entry.object.Parent and entry.object.Enabled == false then entry.object.Enabled = entry.original end end)
            clouds.current = nil
        end
    end
    function clouds.update()
        local terrain = Workspace.Terrain
        local object = terrain and terrain:FindFirstChildOfClass("Clouds")
        if clouds.current and clouds.current.object ~= object then clouds.release() end
        if not clouds.enabled or not object then clouds.release(); return end
        pcall(function()
            if not clouds.current then clouds.current = {object = object, original = object.Enabled}
            elseif object.Enabled ~= false then clouds.current.original = object.Enabled end
            object.Enabled = false
        end)
    end
    world:Toggle({Name = "Hide clouds", Flag = "world_clouds", Callback = function(v) clouds.enabled = v; clouds.update() end})
    Library:Connection(RunService.Heartbeat, function()
        if not clouds.enabled or os.clock() - clouds.lastScan < 1 then return end
        clouds.lastScan = os.clock(); clouds.update()
    end, "cloud visibility")
end
-- Backtrack lighting options, scoped to existing Lighting effects and restored
-- independently of the simpler no-fog and potato-map controls.
do
    local extra = {saved = setmetatable({}, {__mode = "k"}), brightness = false, brightnessValue = 2,
        fog = false, density = 0, offset = 0, fogColors = false, color = Color3.new(1, 1, 1), decay = Color3.new(1, 1, 1),
        glare = false, glareValue = 0, haze = false, hazeValue = 0,
        bloom = false, intensity = 0.5, size = 56, threshold = 0.8}
    state.extraLighting = extra
    function extra.property(object, property, enabled, value)
        if not object then return end
        local bucket = extra.saved[object]
        local saved = bucket and bucket[property]
        if enabled then
            if not bucket then bucket = {}; extra.saved[object] = bucket end
            local current = object[property]
            if not saved then saved = {original = current}; bucket[property] = saved
            elseif current ~= saved.applied then saved.original = current end
            object[property] = value; saved.applied = value
        elseif saved then
            if object[property] == saved.applied then object[property] = saved.original end
            bucket[property] = nil
            if not next(bucket) then extra.saved[object] = nil end
        end
    end
    function extra.update()
        local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
        local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
        for object, bucket in pairs(extra.saved) do
            if object ~= Lighting and object ~= atmosphere and object ~= bloom then
                for property in pairs(bucket) do pcall(extra.property, object, property, false) end
            end
        end
        extra.property(Lighting, "Brightness", extra.brightness, extra.brightnessValue)
        extra.property(atmosphere, "Density", extra.fog, extra.density)
        extra.property(atmosphere, "Offset", extra.fog, extra.offset)
        extra.property(atmosphere, "Color", extra.fogColors, extra.color)
        extra.property(atmosphere, "Decay", extra.fogColors, extra.decay)
        extra.property(atmosphere, "Glare", extra.glare, extra.glareValue)
        extra.property(atmosphere, "Haze", extra.haze, extra.hazeValue)
        extra.property(bloom, "Intensity", extra.bloom, extra.intensity)
        extra.property(bloom, "Size", extra.bloom, extra.size)
        extra.property(bloom, "Threshold", extra.bloom, extra.threshold)
    end
    function extra.clear()
        for object, bucket in pairs(extra.saved) do for property in pairs(bucket) do pcall(extra.property, object, property, false) end end
    end
    for _, spec in ipairs({{"Brightness", "brightness"}, {"Atmosphere density and offset", "fog"}, {"Atmosphere colors", "fogColors"}, {"Atmosphere glare", "glare"}, {"Atmosphere haze", "haze"}, {"Bloom", "bloom"}}) do
        local label, key = spec[1], spec[2]
        world:Toggle({Name = "Override " .. label, Flag = "lighting_extra_" .. key, Callback = function(v) extra[key] = v; extra.update() end})
    end
    for _, spec in ipairs({{"Brightness", "brightnessValue", 0, 75, 2, 1}, {"Fog density", "density", 0, 1, 0, 0.01}, {"Fog offset", "offset", 0, 1, 0, 0.01}, {"Glare", "glareValue", 0, 10, 0, 0.1}, {"Haze", "hazeValue", 0, 10, 0, 0.1}, {"Bloom intensity", "intensity", 0, 10, 0.5, 0.1}, {"Bloom size", "size", 0, 100, 56, 0.1}, {"Bloom threshold", "threshold", -1, 1, 0.8, 0.1}}) do
        local label, key = spec[1], spec[2]
        world:Slider({Name = label, Flag = "lighting_extra_" .. key, Min = spec[3], Max = spec[4], Default = spec[5], Decimal = spec[6], Callback = function(v) extra[key] = v; extra.update() end})
    end
    for _, spec in ipairs({{"Atmosphere color", "color"}, {"Atmosphere decay", "decay"}}) do
        local label, key = spec[1], spec[2]
        world:Label({Message = label}):ColorPicker({Flag = "lighting_extra_" .. key, Default = extra[key], Callback = function(v) extra[key] = v; extra.update() end})
    end
    Library:Connection(RunService.Heartbeat, function()
        if os.clock() - (extra.lastUpdate or 0) < 0.25 then return end
        extra.lastUpdate = os.clock(); extra.update()
    end, "extra lighting overrides")
end
world:Toggle({Name = "No fog", Flag = "world_fog", Callback = function(v) worldState.fog = v; applyWorldSettings() end})
world:Toggle({Name = "No shadows", Flag = "world_shadows", Callback = function(v) worldState.shadows = v; applyWorldSettings() end})
world:Toggle({Name = "Hide foliage", Flag = "world_foliage", Callback = function(v) worldState.foliage = v; if not v and not worldState.trees then restoreFoliage() end end})
world:Toggle({Name = "Hide trees", Flag = "world_trees", Callback = function(v) worldState.trees = v; if not v and not worldState.foliage then restoreFoliage() end end})
-- Backtrack terrain material palette, scoped per material and reversible.
do
    local palette = {items = {}, saved = {}}
    state.terrainPalette = palette
    function palette.apply(name)
        local item, material = palette.items[name], Enum.Material[name]
        local terrain = Workspace.Terrain
        if not item or not material or not terrain then return end
        local ok, current = pcall(terrain.GetMaterialColor, terrain, material)
        if not ok then return end
        local saved = palette.saved[name]
        if item.enabled then
            if not saved then saved = {original = current}; palette.saved[name] = saved
            elseif saved.applied and current ~= saved.applied then saved.original = current end
            local changed = pcall(terrain.SetMaterialColor, terrain, material, item.color)
            if changed then saved.applied = item.color end
        elseif saved then
            if current == saved.applied then pcall(terrain.SetMaterialColor, terrain, material, saved.original) end
            palette.saved[name] = nil
        end
    end
    function palette.clear()
        for name in pairs(palette.saved) do palette.items[name].enabled = false; palette.apply(name) end
    end
    for _, name in ipairs({"Grass", "Ground", "LeafyGrass", "Rock", "Sand"}) do
        local material = Enum.Material[name]
        local ok, color = pcall(function() return Workspace.Terrain:GetMaterialColor(material) end)
        local item = {enabled = false, color = ok and color or Color3.new(1, 1, 1)}
        palette.items[name] = item
        world:Toggle({Name = name .. " terrain color", Flag = "terrain_override_" .. name, Callback = function(v) item.enabled = v; palette.apply(name) end})
        world:Label({Message = name .. " terrain"}):ColorPicker({Flag = "terrain_color_" .. name, Default = item.color, Callback = function(v) item.color = v; palette.apply(name) end})
    end
end
world:Toggle({Name = "Hide terrain grass", Flag = "world_grass", Callback = function(v)
    if v then
        if type(gethiddenproperty) ~= "function" or type(sethiddenproperty) ~= "function" then
            warn("[gamesense] Terrain grass requires gethiddenproperty and sethiddenproperty")
            Library.Flags.world_grass:Set(false); return
        end
        local ok, original = pcall(gethiddenproperty, Workspace.Terrain, "Decoration")
        if not ok then warn("[gamesense] Could not read terrain Decoration"); Library.Flags.world_grass:Set(false); return end
        grassOriginal = original
        local changed = pcall(sethiddenproperty, Workspace.Terrain, "Decoration", false)
        if not changed then grassOriginal = nil; warn("[gamesense] Could not set terrain Decoration"); Library.Flags.world_grass:Set(false); return end
    elseif grassOriginal ~= nil then
        pcall(sethiddenproperty, Workspace.Terrain, "Decoration", grassOriginal); grassOriginal = nil
    end
    worldState.grass = v
end})
-- Pin.Reta potato mode with bounded processing and reversible local properties.
-- Character/viewmodel parts are excluded so this does not fight chams.
local potato = {generation = 0, saved = {}, cleanupRunning = false, terrain = nil, effects = {}}
local function potatoRestore()
    worldState.potato = false
    potato.generation += 1
    applyWorldSettings()
    if potato.terrain then
        for key, value in pairs(potato.terrain) do pcall(function() Workspace.Terrain[key] = value end) end
        potato.terrain = nil
    end
    for effect, enabled in pairs(potato.effects) do pcall(function() if effect.Parent then effect.Enabled = enabled end end) end
    table.clear(potato.effects)
    local saved = potato.saved
    potato.saved = {}
    if next(saved) then
        potato.cleanupRunning = true
        task.spawn(function()
            local count = 0
            for object, previous in pairs(saved) do
                pcall(function()
                    if object.Parent then
                        if previous.part then object.Material, object.Reflectance, object.CastShadow = previous.material, previous.reflectance, previous.shadow
                        else object.Transparency = previous.transparency end
                    end
                end)
                count += 1
                if count % 50 == 0 then task.wait() end
            end
            potato.cleanupRunning = false
        end)
    end
end
local function applyPotatoObject(object)
    if not worldState.potato or potato.saved[object] then return end
    local camera = Workspace.CurrentCamera
    if camera and object:IsDescendantOf(camera) then return end
    for _, name in ipairs({"FakeLagGhost_ESP_IGNORE", "GamesenseTracer", "GamesenseHitEffect", "GamesenseTPPlatform", "FreecamGhost_ESP_IGNORE", "OvertonightFreecamFocus", "AiZones", "DroppedItems"}) do
        if object.Name == name or object:FindFirstAncestor(name) then return end
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Character and object:IsDescendantOf(player.Character) then return end
    end
    if object:IsA("BasePart") then
        potato.saved[object] = {part=true, material=object.Material, reflectance=object.Reflectance, shadow=object.CastShadow}
        object.Material, object.Reflectance, object.CastShadow = Enum.Material.SmoothPlastic, 0, false
    elseif object:IsA("Decal") or object:IsA("Texture") then
        potato.saved[object] = {transparency=object.Transparency}
        object.Transparency = 1
    end
end
world:Toggle({Name = "Potato map", Flag = "world_potato", Callback = function(v)
    if not v then potatoRestore(); return end
    potato.generation += 1
    local generation = potato.generation
    worldState.potato = true
    task.spawn(function()
        while potato.cleanupRunning and worldState.potato and potato.generation == generation do task.wait(0.05) end
        if not worldState.potato or potato.generation ~= generation then return end
        applyWorldSettings()
        local terrain = Workspace.Terrain
        potato.terrain = {WaterWaveSize = terrain.WaterWaveSize, WaterWaveSpeed = terrain.WaterWaveSpeed, WaterReflectance = terrain.WaterReflectance, WaterTransparency = terrain.WaterTransparency}
        terrain.WaterWaveSize, terrain.WaterWaveSpeed, terrain.WaterReflectance, terrain.WaterTransparency = 0, 0, 0, 0
        for _, effect in ipairs(Lighting:GetChildren()) do
            if effect:IsA("PostEffect") then potato.effects[effect] = effect.Enabled; effect.Enabled = false end
        end
        local count = 0
        for _, object in ipairs(Workspace:GetDescendants()) do
            if not worldState.potato or potato.generation ~= generation then return end
            pcall(applyPotatoObject, object)
            count += 1
            if count % 50 == 0 then task.wait() end
        end
    end)
end})
Library:Connection(Workspace.DescendantAdded, function(object)
    if worldState.potato and not potato.cleanupRunning then pcall(applyPotatoObject, object) end
end, "potato map additions")
local foliageTick = 0
Library:Connection(RunService.Heartbeat, function()
    applyWorldSettings()
    if (worldState.foliage or worldState.trees) and os.clock() - foliageTick >= 3 then
        foliageTick = os.clock()
        local zones = Workspace:FindFirstChild("SpawnerZones")
        local foliage = zones and zones:FindFirstChild("Foliage")
        local seen = {}
        if foliage then for _, item in ipairs(foliage:GetDescendants()) do
            if item:IsA("MeshPart") then
                seen[item] = true
                local isTree = item.Color == Color3.fromRGB(108, 88, 75)
                local hide = (isTree and worldState.trees) or (not isTree and worldState.foliage)
                if hide then
                    if foliageOriginal[item] == nil then foliageOriginal[item] = item.LocalTransparencyModifier end
                    item.LocalTransparencyModifier = 1
                elseif foliageOriginal[item] ~= nil then
                    item.LocalTransparencyModifier = foliageOriginal[item]
                    foliageOriginal[item] = nil
                end
            end
        end end
        for item, value in pairs(foliageOriginal) do
            if not seen[item] then pcall(function() if item.Parent then item.LocalTransparencyModifier = value end end); foliageOriginal[item] = nil end
        end
    end
end, "world settings")
local function restoreWorldSettings()
    potatoRestore()
    if state.skybox then state.skybox.selected = "None"; state.skybox.release() end
    if state.clouds then state.clouds.enabled = false; state.clouds.release() end
    worldState.time, worldState.ambient, worldState.fog, worldState.shadows = false, false, false, false
    applyWorldSettings(); restoreFoliage()
    if grassOriginal ~= nil and type(sethiddenproperty) == "function" then pcall(sethiddenproperty, Workspace.Terrain, "Decoration", grassOriginal); grassOriginal = nil end
end

-- Project Delta impact-sound replacement, based on Pin.Reta's MainGui listener.
local hitSounds = {
    ["never lose"] = "rbxassetid://6607204501", ["rust"] = "rbxassetid://4764109000",
    ["gamesense"] = "rbxassetid://4817809188", ["fatalety"] = "rbxassetid://94204395881101",
    ["fahhhh"] = "rbxassetid://134512042804789", ["csgo kill"] = "rbxassetid://7269900245",
    ["csgo headshot"] = "rbxassetid://6937353691", ["minecraft bow"] = "rbxassetid://1053296915",
    ["fortnite headshot"] = "rbxassetid://2513174484", ["arsenal headshot"] = "rbxassetid://8522515167",
    ["fallen headshot"] = "rbxassetid://988593556", ["mogged"] = "rbxassetid://130607335183129",
    ["moan"] = "rbxassetid://7606020137", ["mommy asmr"] = "rbxassetid://111500468013640",
}
local hitSoundNames = {"never lose", "rust", "gamesense", "fatalety", "fahhhh", "csgo kill", "csgo headshot", "minecraft bow", "fortnite headshot", "arsenal headshot", "fallen headshot", "mogged", "moan", "mommy asmr"}
local modifiedSounds = setmetatable({}, {__mode = "k"})
local function restoreHitSounds(category)
    for sound, original in pairs(modifiedSounds) do
        if not category or original.category == category then
            pcall(function()
                if sound.Parent then
                    if sound.SoundId == original.appliedId then sound.SoundId = original.id end
                    if sound.Volume == original.appliedVolume then sound.Volume = original.volume end
                    if sound.PlaybackSpeed == original.appliedSpeed then sound.PlaybackSpeed = original.speed end
                end
            end)
            modifiedSounds[sound] = nil
        end
    end
end
if Library then Library.OVXStage = "audio" end
local hitFeedback = Settings:Section({Name = "Audio and hit feedback", Side = "Right", Fill = true})
hitFeedback = state.organizeSection(Settings, hitFeedback, {})
-- Backtrack offers menu click audio via externally downloaded files. Keep
-- playback opt-in and accept only an explicit Roblox asset ID; no downloads.
do
    local click = {enabled = false, asset = "", volume = 0.3, last = 0}
    state.uiClickSound = click
    function click.parse(value)
        local text = tostring(value or "")
        local id = text:match("^%s*(%d+)%s*$") or text:match("^%s*rbxassetid://(%d+)%s*$")
        return id and ("rbxassetid://" .. id) or ""
    end
    function click.play(input, now)
        if not click.enabled or click.asset == "" or Library.UI.Faded or now - click.last < 0.05 then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        local window = Library.UI.MainUI
        if not window or not window.Parent or not window.Visible then return end
        local pos = UserInputService:GetMouseLocation()
        local at, size = window.AbsolutePosition, window.AbsoluteSize
        if pos.X < at.X or pos.Y < at.Y or pos.X > at.X + size.X or pos.Y > at.Y + size.Y then return end
        click.last = now
        if not click.sound or not click.sound.Parent then
            click.sound = Instance.new("Sound")
            click.sound.Name, click.sound.Parent = "OVXMenuClick", Library.UI.ScreenGUI
        end
        click.sound.SoundId, click.sound.Volume = click.asset, click.volume
        click.sound:Stop(); click.sound:Play()
    end
    hitFeedback:Toggle({Name = "Menu click sound", Flag = "ui_sound_enabled", Callback = function(v) click.enabled = v; if not v and click.sound then click.sound:Stop() end end})
    hitFeedback:TextBox({Name = "Click sound asset ID", Flag = "ui_sound_asset", Default = "", Max = 64, Placeholder = "Enter Roblox sound ID", Callback = function(v) click.asset = click.parse(v) end})
    hitFeedback:Slider({Name = "Click sound volume", Flag = "ui_sound_volume", Min = 0, Max = 10, Decimal = 0.1, Default = 0.3, Callback = function(v) click.volume = v end})
    Library:Connection(UserInputService.InputBegan, function(input) click.play(input, os.clock()) end, "menu click sound")
end
hitFeedback:Toggle({Name = "Custom hit sound", Flag = "hitsound_enabled", Callback = function(v) state.customHitsound = v; if not v then restoreHitSounds("legacy") end end})
hitFeedback:Dropdown({Name = "Sound", Flag = "hitsound_name", Content = hitSoundNames, Default = "never lose", Callback = function(v) state.hitsoundName = v end})
hitFeedback:Slider({Name = "Volume", Flag = "hitsound_volume", Min = 0, Max = 500, Default = 100, Ending = "%", Callback = function(v) state.hitsoundVolume = v / 100 end})
-- Gun replacement and volume adjustments are local and reversible. Match only
-- the sound names used by Project Delta rather than modifying unrelated audio.
local gunAudio = {enabled = false, name = "oof", replacementVolume = 1, replacementPitch = 1, gunVolume = 100, hitVolume = 100}
local gunAudioIds = { ["minecraft bow"] = "rbxassetid://3442683707", ["oof"] = "rbxassetid://3060494212", ["fart"] = "rbxassetid://3068648094", ["hee hee"] = "rbxassetid://3048623108", ["this is sparta"] = "rbxassetid://130781067", ["godzilla"] = "rbxassetid://130783046", ["roger that"] = "rbxassetid://135308704", ["fallen pkm"] = "rbxassetid://4803858563" }
local gunAudioNames = {"minecraft bow", "oof", "fart", "hee hee", "this is sparta", "godzilla", "roger that", "fallen pkm"}
-- Backtrack's custom_shoot_sound table uses Roblox asset IDs directly. Names
-- are prefixed to preserve existing Pin.Reta presets and saved configurations.
for _, preset in ipairs({
    {"AWP", "2753888131"}, {"Bonk", "140110603417819"}, {"Bow", "135482046225041"},
    {"Deagle", "18302188791"}, {"G3SG1", "18512294165"}, {"M4A1 Suppressed", "8922741062"},
    {"MK23-S", "6117082165"}, {"MSR", "2546411325"}, {"R8 Revolver", "18302097184"},
    {"SCAR 20", "91510933153450"}, {"SPAS-12", "6163224960"}, {"Scout", "2476571739"},
}) do
    local name = "Backtrack " .. preset[1]
    gunAudioIds[name] = "rbxassetid://" .. preset[2]
    table.insert(gunAudioNames, name)
end
local gunSoundNames = {FireSound=true, FireFarSound=true, FireSoundSupressed=true}
local markerAudioIds = { ["rbxassetid://4585382589"]=true, ["rbxassetid://4585351098"]=true, ["rbxassetid://4585382046"]=true, ["rbxassetid://4585364605"]=true, ["rbxassetid://9120454415"]=true, ["rbxassetid://4504226333"]=true, ["rbxassetid://6668102812"]=true, ["rbxassetid://9119166195"]=true, ["rbxassetid://4581728529"]=true }
local audioOriginal = setmetatable({}, {__mode = "k"})
state.audioScan = {generation = 0, running = false, pending = false}
local function restoreAudio()
    state.audioScan.generation += 1
    state.audioScan.running, state.audioScan.pending = false, false
    for sound, original in pairs(audioOriginal) do
        pcall(function() if sound.Parent then
            if sound.SoundId == original.appliedId then sound.SoundId = original.id end
            if sound.Volume == original.appliedVolume then sound.Volume = original.volume end
            if sound.PlaybackSpeed == original.appliedSpeed then sound.PlaybackSpeed = original.speed end
        end end)
        audioOriginal[sound] = nil
    end
end
local function applyAudio(sound)
    if not sound:IsA("Sound") or modifiedSounds[sound] then return end
    local original = audioOriginal[sound]
    local id = original and original.id or sound.SoundId
    local isGun, isHit = gunSoundNames[sound.Name], markerAudioIds[id]
    if not isGun and not isHit then return end
    local shouldModify = (isGun and (gunAudio.enabled or gunAudio.gunVolume ~= 100)) or (isHit and gunAudio.hitVolume ~= 100 and not state.customHitsound)
    if not shouldModify then
        if original then
            pcall(function()
                if sound.SoundId == original.appliedId then sound.SoundId = original.id end
                if sound.Volume == original.appliedVolume then sound.Volume = original.volume end
                if sound.PlaybackSpeed == original.appliedSpeed then sound.PlaybackSpeed = original.speed end
            end)
            audioOriginal[sound] = nil
        end
        return
    end
    if not original then original = {id = sound.SoundId, volume = sound.Volume, speed = sound.PlaybackSpeed}; audioOriginal[sound] = original end
    local idOut = isGun and gunAudio.enabled and (gunAudioIds[gunAudio.name] or gunAudioIds.oof) or original.id
    local volumeOut = isGun and gunAudio.enabled and gunAudio.replacementVolume or original.volume * (isGun and gunAudio.gunVolume or gunAudio.hitVolume) / 100
    local speedOut = isGun and gunAudio.enabled and gunAudio.replacementPitch or original.speed
    sound.SoundId, sound.Volume, sound.PlaybackSpeed = idOut, volumeOut, speedOut
    original.appliedId, original.appliedVolume, original.appliedSpeed = idOut, volumeOut, speedOut
end
local function refreshAudio(scan)
    for sound in pairs(audioOriginal) do if sound.Parent then applyAudio(sound) else audioOriginal[sound] = nil end end
    local active = gunAudio.enabled or gunAudio.gunVolume ~= 100 or gunAudio.hitVolume ~= 100
    local manager = state.audioScan
    if not active then manager.generation += 1; manager.running, manager.pending = false, false; return end
    if not scan then return end
    if manager.running then manager.pending = true; return end
    manager.running = true
    local generation = manager.generation
    task.spawn(function()
        repeat
            manager.pending = false
            local ok, objects = pcall(function() return game:GetDescendants() end)
            if ok then
                for index, sound in ipairs(objects) do
                    if generation ~= manager.generation then return end
                    pcall(function() if sound.Parent and sound:IsA("Sound") then applyAudio(sound) end end)
                    if index % 100 == 0 then task.wait() end
                end
            else warn("[Overtonight] Audio scan unavailable: " .. tostring(objects)); break end
        until generation ~= manager.generation or not manager.pending
        if generation == manager.generation then manager.running = false end
    end)
end
hitFeedback:Toggle({Name = "Custom gun sound", Flag = "gunsound_enabled", Callback = function(v) gunAudio.enabled = v; refreshAudio(v) end})
hitFeedback:Dropdown({Name = "Gun sound", Flag = "gunsound_name", Content = gunAudioNames, Default = "oof", Callback = function(v) gunAudio.name = v; refreshAudio(false) end})
hitFeedback:Slider({Name = "Custom gun volume", Flag = "gunsound_custom_volume", Min = 0, Max = 500, Default = 100, Ending = "%", Callback = function(v) gunAudio.replacementVolume = v / 100; refreshAudio(false) end})
hitFeedback:Slider({Name = "Custom gun pitch", Flag = "gunsound_custom_pitch", Min = 0.1, Max = 5, Decimal = 0.1, Default = 1, Callback = function(v) gunAudio.replacementPitch = v; refreshAudio(false) end})
hitFeedback:Slider({Name = "Gun volume", Flag = "gunsound_volume", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) gunAudio.gunVolume = v; refreshAudio(v ~= 100) end})
hitFeedback:Slider({Name = "Hitmarker volume", Flag = "hitmarker_volume", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) gunAudio.hitVolume = v; refreshAudio(v ~= 100) end})
Library:Connection(game.DescendantAdded, function(sound) if gunAudio.enabled or gunAudio.gunVolume ~= 100 or gunAudio.hitVolume ~= 100 then applyAudio(sound) end end, "local sound options")

-- Tomboy offers explicit tests for the currently selected hit and gun sounds.
-- Use one disposable preview at a time, without changing replacement toggles.
do
    local preview
    local function playPreview(id, volume, pitch, isMoan)
        if Library.OVXVersion == "V1" or not id then return end
        if preview then pcall(function() preview:Destroy() end); preview = nil end
        local ok, err = pcall(function()
            preview = Instance.new("Sound")
            preview.Name, preview.SoundId, preview.Volume, preview.PlaybackSpeed = "OVXAudioTest", id, volume, pitch
            preview.Parent = game:GetService("SoundService")
            preview:Play()
            if isMoan then preview.TimePosition = 2 end
            Debris:AddItem(preview, 5)
        end)
        if not ok then if preview then pcall(function() preview:Destroy() end); preview = nil end; warn("[OV-X] Audio test: " .. tostring(err)) end
    end
    local hit = hitFeedback:Button({Name = "Test selected hit sound", Callback = function()
        playPreview(hitSounds[state.hitsoundName], state.hitsoundVolume, 1, state.hitsoundName == "moan")
    end})
    local gun = hitFeedback:Button({Name = "Test selected gun sound", Callback = function()
        playPreview(gunAudioIds[gunAudio.name], gunAudio.replacementVolume, gunAudio.replacementPitch, false)
    end})
    if hit then hit.OVXFlag = "hitsound_test" end
    if gun then gun.OVXFlag = "gunsound_test" end
    Library:Connection(Library.UI.ScreenGUI.Destroying, function() if preview then pcall(function() preview:Destroy() end); preview = nil end end, "audio test cleanup")
end

-- Pin.Reta client-only skin inventory. These local folders do not grant
-- ownership on the server and are removed on disable if still empty.
local skinState = {enabled = false, method = "Source (nil)", created = {}, modified = {}, active = {}, painted = {}, wrapper = nil, library = nil, original = nil, lastPaint = 0, generation = 0, cleanupRunning = false}
local skinHook
-- Older revisions could leave observers active on a re-execution. Retire the
-- old managers even when the corresponding new toggles remain off.
do
    local env = getgenv()
    local oldHit, oldSkin = env.__gamesense_delta_hitlog_hook_v1, env.__gamesense_delta_skin_hook_v3
    if type(oldHit) == "table" then oldHit.enabled, oldHit.onProjectile = false, nil end
    if type(oldSkin) == "table" then oldSkin.enabled, oldSkin.change = false, nil end
end
-- Keep a reversible snapshot: UpdateSkin implementations can fail after
-- removing textures. Never leave a failed application as a flat white model.
local function snapshotSkinModel(model)
    local snapshot = {parts = {}, assets = {}, textured = false}
    for _, object in ipairs(model:GetDescendants()) do
        if object:IsA("BasePart") then
            local saved = {color = object.Color, material = object.Material, reflectance = object.Reflectance}
            if object:IsA("MeshPart") then saved.texture = object.TextureID; if saved.texture ~= "" then snapshot.textured = true end end
            snapshot.parts[object] = saved
        elseif object:IsA("SurfaceAppearance") or object:IsA("Decal") or object:IsA("Texture") or object:IsA("SpecialMesh") then
            local ok, copy = pcall(function() return object:Clone() end)
            if ok and copy then table.insert(snapshot.assets, {original = object, parent = object.Parent, copy = copy}) end
            if object:IsA("SurfaceAppearance") then
                if object.ColorMap ~= "" then snapshot.textured = true end
            elseif object:IsA("SpecialMesh") then
                if object.TextureId ~= "" then snapshot.textured = true end
            elseif object.Texture ~= "" then snapshot.textured = true end
        end
    end
    return snapshot
end
local function discardSkinSnapshot(snapshot)
    for _, asset in ipairs(snapshot.assets) do pcall(function() asset.copy:Destroy() end) end
end
-- A successful UpdateSkin return does not establish that any appearance
-- changed. Compare captured visual properties before accepting the result.
local function skinSnapshotChanged(before, after)
    for part, old in pairs(before.parts) do
        local new = after.parts[part]
        if not new or old.color ~= new.color or old.material ~= new.material or old.reflectance ~= new.reflectance or old.texture ~= new.texture then return true end
    end
    for part in pairs(after.parts) do if not before.parts[part] then return true end end
    local indexed = {}
    for _, asset in ipairs(after.assets) do indexed[asset.original] = asset.copy end
    for _, asset in ipairs(before.assets) do
        local newer = indexed[asset.original]
        if not newer then return true end
        local old = asset.copy
        local ok, changed = pcall(function()
            if old:IsA("SurfaceAppearance") then return old.ColorMap ~= newer.ColorMap or old.NormalMap ~= newer.NormalMap or old.MetalnessMap ~= newer.MetalnessMap or old.RoughnessMap ~= newer.RoughnessMap end
            if old:IsA("SpecialMesh") then return old.TextureId ~= newer.TextureId end
            return old.Texture ~= newer.Texture or old.Color3 ~= newer.Color3 or old.Transparency ~= newer.Transparency
        end)
        if ok and changed then return true end
        indexed[asset.original] = nil
    end
    return next(indexed) ~= nil
end
local function restoreSkinSnapshot(model, snapshot)
    local originals = {}
    for _, asset in ipairs(snapshot.assets) do originals[asset.original] = true end
    if model.Parent then
        for _, object in ipairs(model:GetDescendants()) do
            if (object:IsA("SurfaceAppearance") or object:IsA("Decal") or object:IsA("Texture") or object:IsA("SpecialMesh")) and not originals[object] then
                -- Only remove added visual assets on parts captured in the snapshot.
                if snapshot.parts[object.Parent] then pcall(function() object:Destroy() end) end
            end
        end
        for part, saved in pairs(snapshot.parts) do
            pcall(function()
                if part.Parent then
                    part.Color, part.Material, part.Reflectance = saved.color, saved.material, saved.reflectance
                    if saved.texture ~= nil then part.TextureID = saved.texture end
                end
            end)
        end
        for _, asset in ipairs(snapshot.assets) do
            pcall(function()
                if asset.parent and asset.parent.Parent then
                    if asset.original.Parent == asset.parent then
                        if asset.original:IsA("SurfaceAppearance") then
                            asset.original.ColorMap, asset.original.NormalMap = asset.copy.ColorMap, asset.copy.NormalMap
                            asset.original.MetalnessMap, asset.original.RoughnessMap = asset.copy.MetalnessMap, asset.copy.RoughnessMap
                        elseif asset.original:IsA("SpecialMesh") then asset.original.TextureId = asset.copy.TextureId
                        else
                            asset.original.Texture = asset.copy.Texture
                            asset.original.Color3, asset.original.Transparency = asset.copy.Color3, asset.copy.Transparency
                        end
                    else asset.copy:Clone().Parent = asset.parent end
                end
            end)
        end
    end
end
local function cleanupSkins()
    -- Release chams' cached texture first, so it cannot reapply an old skin
    -- after the skin snapshot has been restored.
    restoreVmParts()
    skinState.enabled = false
    skinState.generation += 1
    if skinHook then skinHook.enabled = false; skinHook.change = nil end
    for model, previous in pairs(skinState.painted) do
        pcall(restoreSkinSnapshot, model, previous.snapshot)
        discardSkinSnapshot(previous.snapshot)
        skinState.painted[model] = nil
    end
    for active, saved in pairs(skinState.active) do
        pcall(function() if active.Parent then active:SetAttribute("Skin", saved.value) end end)
        skinState.active[active] = nil
    end
    if skinState.library and skinState.wrapper then
        pcall(function() if skinState.library.UpdateSkin == skinState.wrapper then skinState.library.UpdateSkin = skinState.original end end)
    end
    skinState.library, skinState.wrapper, skinState.original = nil, nil, nil
    for object, previous in pairs(skinState.modified) do
        pcall(function() if object.Parent then object:SetAttribute("SpoofedSkin", previous.has and previous.value or nil) end end)
        skinState.modified[object] = nil
    end
    local created = skinState.created
    skinState.created = {}
    if #created > 0 then
        skinState.cleanupRunning = true
        task.spawn(function()
            for i = #created, 1, -1 do
                local object = created[i]
                pcall(function() if object.Parent and #object:GetChildren() == 0 then object:Destroy() end end)
                if i % 8 == 0 then task.wait() end
            end
            skinState.cleanupRunning = false
        end)
    end
end
local function installSkinHook()
    local env, key = getgenv(), "__gamesense_delta_skin_hook_v4"
    local legacy = env.__gamesense_delta_skin_hook_v3
    if type(legacy) == "table" then legacy.enabled, legacy.change = false, nil end
    if type(env[key]) == "table" and env[key].installed then return env[key] end
    if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(getnamecallmethod) ~= "function" or type(checkcaller) ~= "function" or type(setnamecallmethod) ~= "function" then
        return nil, "Client skin selection requires namecall hook APIs"
    end
    local manager = {enabled = false, change = nil, installed = false, remote = nil}
    local original
    local ok, old = pcall(function()
        return hookmetamethod(game, "__namecall", newcclosure(function(remote, ...)
            -- Never call a Roblox namecall here before the checkcaller guard:
            -- FindFirstChild inside __namecall recursively re-enters this hook.
            if not manager.enabled or not manager.change or checkcaller() then return original(remote, ...) end
            local method = getnamecallmethod()
            if (method == "InvokeServer" or method == "FireServer") and remote == manager.remote and manager.remote ~= nil then
                local handled, result = pcall(manager.change, ...)
                if handled and result then return true end
                -- The callback may perform nested namecalls before declining.
                setnamecallmethod(method)
            end
            return original(remote, ...)
        end))
    end)
    if not ok or type(old) ~= "function" then return nil, "Could not install skin hook: " .. tostring(old) end
    original, manager.installed = old, true
    env[key] = manager
    return manager
end
local function skinFolder(parent, name)
    local child = parent:FindFirstChild(name)
    if child then return child end
    child = Instance.new("Folder"); child.Name, child.Parent = name, parent
    table.insert(skinState.created, child)
    return child
end
local function getSkinInventory()
    local players = ReplicatedStorage:FindFirstChild("Players")
    local data = players and players:FindFirstChild(Client.Name)
    local status = data and data:FindFirstChild("Status")
    return data and data:FindFirstChild("Inventory"), status and status:FindFirstChild("Purchases"), data
end
-- A scan is deliberately spread across frames. Creating every folder inside
-- the toggle callback causes large UI rebuild spikes and can freeze the game.
local function populateSkins(generation)
    local function running() return skinState.enabled and skinState.generation == generation end
    local budget = 0
    local function yieldBudget()
        budget += 1
        if budget >= 4 then budget = 0; task.wait(0.03) end
        return running()
    end
    local _, purchases = getSkinInventory()
    if not purchases or not running() then return end
    local skins = skinFolder(purchases, "Skins")
    for _, folderName in ipairs({"skins", "skin packs", "Skin Packs", "Skins", "SkinPacks"}) do
        if not running() then return end
        local definitions = ReplicatedStorage:FindFirstChild(folderName)
        if definitions then for _, weapon in ipairs(definitions:GetChildren()) do
            if not running() then return end
            local weaponFolder = skinFolder(skins, weapon.Name)
            if not yieldBudget() then return end
            for _, skin in ipairs(weapon:GetChildren()) do
                if not running() then return end
                skinFolder(weaponFolder, skin.Name)
                if not yieldBudget() then return end
            end
        end end
    end
end
local function wrapSkinLibrary(generation)
    if skinState.library or not skinState.enabled or skinState.generation ~= generation then return end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local module = modules and modules:FindFirstChild("FunctionLibraryExtension")
    if not module then return end
    local ok, lib = pcall(require, module)
    if ok and skinState.enabled and skinState.generation == generation and type(lib) == "table" and type(lib.UpdateSkin) == "function" then
        skinState.library, skinState.original = lib, lib.UpdateSkin
    end
end
local function findSkinDefinition(weaponName, skinName)
    for _, folderName in ipairs({"skins", "skin packs", "Skin Packs", "Skins", "SkinPacks"}) do
        local folder = ReplicatedStorage:FindFirstChild(folderName)
        local weapon = folder and folder:FindFirstChild(weaponName)
        local skin = weapon and weapon:FindFirstChild(skinName)
        if skin then return skin end
    end
end
local function applySelectedSkin(model, reference, wanted)
    local previous = skinState.painted[model]
    if previous and previous.wanted == wanted then return true end
    if previous then
        restoreSkinSnapshot(model, previous.snapshot)
        discardSkinSnapshot(previous.snapshot)
        skinState.painted[model] = nil
    end
    if not wanted then return true end
    local snapshot = snapshotSkinModel(model)
    local skinReference = skinState.method == "Reference" and reference or nil
    local ok, err = pcall(skinState.original, skinState.library, skinReference, model, wanted)
    local after = snapshotSkinModel(model)
    local stripped = snapshot.textured and not after.textured
    local changed = skinSnapshotChanged(snapshot, after)
    discardSkinSnapshot(after)
    if not ok or stripped or not changed then
        restoreSkinSnapshot(model, snapshot)
        discardSkinSnapshot(snapshot)
        return false, not ok and tostring(err) or (stripped and "skin update removed model textures" or "skin update made no detectable appearance change")
    end
    skinState.painted[model] = {snapshot = snapshot, wanted = wanted}
    return true
end
hitFeedback:Dropdown({Name = "Skin update method", Flag = "skin_update_method", Content = {"Source (nil)", "Reference"}, Default = "Source (nil)", Callback = function(v)
    if skinState.method ~= v then
        -- Revert locally painted models before retrying with the new contract.
        for model, previous in pairs(skinState.painted) do
            pcall(restoreSkinSnapshot, model, previous.snapshot)
            discardSkinSnapshot(previous.snapshot)
            skinState.painted[model] = nil
        end
        skinState.method = v
    end
end})
hitFeedback:Toggle({Name = "Unlock skins (client only)", Flag = "unlock_skins", Callback = function(v)
    if not v then cleanupSkins(); return end
    local manager, err = installSkinHook()
    if not manager then warn("[gamesense] " .. err); Library.Flags.unlock_skins:Set(false); return end
    skinHook, skinState.enabled = manager, true
    skinState.generation += 1
    local generation = skinState.generation
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    manager.remote = remotes and remotes:FindFirstChild("ChangeSkin", true)
    manager.change = function(item, skin)
        if typeof(item) ~= "Instance" or type(skin) ~= "string" or skin == "" then return false end
        if not skinState.modified[item] then
            local before = item:GetAttribute("SpoofedSkin")
            skinState.modified[item] = {has = before ~= nil, value = before}
        end
        item:SetAttribute("SpoofedSkin", tostring(skin) == "Default" and "" or tostring(skin))
        return true
    end
    manager.enabled = true
    task.spawn(function()
        while skinState.cleanupRunning and skinState.enabled and skinState.generation == generation do task.wait(0.05) end
        if not skinState.enabled or skinState.generation ~= generation then return end
        local ok, err = pcall(wrapSkinLibrary, generation)
        if not ok then warn("[gamesense] skin library: " .. tostring(err)) end
        local firstScan = true
        while skinState.enabled and skinState.generation == generation do
            local scanOk, scanErr = pcall(populateSkins, generation)
            if not scanOk then warn("[gamesense] skin scan: " .. tostring(scanErr))
            elseif firstScan and skinState.enabled and skinState.generation == generation then
                local _, purchases = getSkinInventory()
                local text = not purchases and "Skin purchases data not replicated yet; retrying." or (#skinState.created > 0 and "Client skin scan complete. Reopen the skin menu." or "No new skin entries found. Check replicated skin data.")
                Library:Notify({Message = text, Delay = 5})
                if purchases then firstScan = false end
            end
            task.wait(10)
        end
    end)
end})
local lastSkinError
local skinRetryAfter = setmetatable({}, {__mode = "k"})
Library:Connection(RunService.Heartbeat, function()
    if not skinState.enabled then return end
    local now = os.clock()
    if now - skinState.lastPaint < 0.25 then return end
    skinState.lastPaint = now
    if skinHook then
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        skinHook.remote = remotes and remotes:FindFirstChild("ChangeSkin", true)
    end
    for model, previous in pairs(skinState.painted) do
        if not model.Parent then
            discardSkinSnapshot(previous.snapshot)
            skinState.painted[model] = nil
        end
    end
    local inventory, _, data = getSkinInventory()
    local holding = data and data:FindFirstChild("Holding")
    local active = holding and holding.Value
    if not (inventory and active and active:IsA("ObjectValue") and active.Value) then return end
    local item = active:GetAttribute("SpoofedSkin") ~= nil and active or nil
    if not item then
        for _, candidate in ipairs(inventory:GetChildren()) do
            if candidate:IsA("ObjectValue") and candidate.Value == active.Value and candidate:GetAttribute("SpoofedSkin") ~= nil then item = candidate; break end
        end
    end
    if not item then return end
    local forced = item:GetAttribute("SpoofedSkin")
    if forced == nil then return end
    local wanted = forced ~= "" and forced or nil
    local weaponName = active.Value.Name
    if not skinState.library then wrapSkinLibrary(skinState.generation) end
    local issue
    if wanted and not findSkinDefinition(weaponName, wanted) then
        issue = "Skin definition not replicated for " .. weaponName .. "/" .. wanted
    elseif wanted and not skinState.original then
        issue = "Project Delta UpdateSkin is unavailable"
    else
        -- Do not hand the live character weapon to UpdateSkin: it can mutate
        -- gameplay geometry used by bullet creation. Only paint the viewmodel.
        local containers = {}
        local camera = Workspace.CurrentCamera
        if camera then
            for _, child in ipairs(camera:GetChildren()) do
                if child.Name == "ViewModel" or child.Name == Client.Name or child:GetAttribute("Temp") then table.insert(containers, child) end
            end
        end
        local found = false
        for _, container in ipairs(containers) do
            local model = container:FindFirstChild(weaponName, true)
            if model and model:IsA("Model") then
                found = true
                if vmStyle.gun then
                    issue = "Disable gun chams to see weapon skins"
                elseif not skinRetryAfter[model] or skinRetryAfter[model].wanted ~= wanted or now >= skinRetryAfter[model].time then
                    local ok, err = applySelectedSkin(model, active, wanted)
                    if not ok then
                        skinRetryAfter[model] = {wanted = wanted, time = now + 5}
                        issue = "Skin not applied: " .. tostring(err)
                    else skinRetryAfter[model] = nil end
                else
                    issue = "Skin application failed; retrying slowly"
                end
            end
        end
        if not found then issue = "Equipped weapon model not found yet" end
    end
    if issue and issue ~= lastSkinError then
        lastSkinError = issue
        warn("[gamesense] " .. issue)
        Library:Notify({Message = issue, Delay = 6})
    elseif not issue then lastSkinError = nil end
end, "client skin display")

-- Backtrack uses distinct MainGui sound IDs for head, body and kills.
-- Replacement happens on the existing client sound; it never intercepts a hit remote.
do
    local styles = {head = {enabled = false, name = "never lose", volume = 1, pitch = 1}, body = {enabled = false, name = "never lose", volume = 1, pitch = 1}, kill = {enabled = false, name = "csgo kill", volume = 1, pitch = 1}}
    state.hitSoundStyles = styles
    local categories = { ["rbxassetid://4585351098"] = "head", ["rbxassetid://4585382589"] = "head", ["rbxassetid://4585382046"] = "body", ["rbxassetid://4585364605"] = "body", ["rbxassetid://9120454415"] = "kill" }
    function styles.apply(sound)
        if not sound:IsA("Sound") then return end
        local priorAudio = audioOriginal[sound]
        local id = priorAudio and priorAudio.id or sound.SoundId
        local category = categories[id]
        local style = category and styles[category]
        if not style then return end
        local useStyle = style.enabled
        if not useStyle and not (category ~= "kill" and state.customHitsound) then return end
        if priorAudio then
            sound.SoundId, sound.Volume, sound.PlaybackSpeed = priorAudio.id, priorAudio.volume, priorAudio.speed
            audioOriginal[sound] = nil
        end
        local name = useStyle and style.name or state.hitsoundName
        local volume = useStyle and style.volume or state.hitsoundVolume
        local speed = useStyle and style.pitch or sound.PlaybackSpeed
        local original = {id = id, volume = sound.Volume, speed = sound.PlaybackSpeed, category = useStyle and category or "legacy"}
        original.appliedId, original.appliedVolume, original.appliedSpeed = hitSounds[name] or hitSounds["never lose"], volume, speed
        modifiedSounds[sound] = original
        sound.SoundId, sound.Volume, sound.PlaybackSpeed = original.appliedId, volume, speed
        if name == "moan" then sound.TimePosition = 2 end
    end
    function styles.clearPreview()
        if styles.previewSound then pcall(function() styles.previewSound:Destroy() end); styles.previewSound = nil end
    end
    function styles.preview(category)
        local item = styles[category]
        if not item then return end
        styles.clearPreview()
        local ok, err = pcall(function()
            local sound = Instance.new("Sound")
            styles.previewSound = sound
            sound.Name, sound.SoundId, sound.Volume, sound.PlaybackSpeed = "OvertonightSoundPreview", hitSounds[item.name] or hitSounds["never lose"], item.volume, item.pitch
            sound.Parent = game:GetService("SoundService")
            sound:Play()
            if item.name == "moan" then sound.TimePosition = 2 end
            Debris:AddItem(sound, 15)
        end)
        if not ok then styles.clearPreview(); warn("[gamesense] sound preview: " .. tostring(err)) end
    end
    for _, spec in ipairs({{"Headshot", "head"}, {"Body", "body"}, {"Kill", "kill"}}) do
        local label, key = spec[1], spec[2]
        local item = styles[key]
        hitFeedback:Toggle({Name = label .. " sound override", Flag = "hitsound_" .. key .. "_enabled", Callback = function(v) item.enabled = v; if not v then restoreHitSounds(key) end end})
        hitFeedback:Dropdown({Name = label .. " sound", Flag = "hitsound_" .. key .. "_name", Content = hitSoundNames, Default = item.name, Callback = function(v) item.name = v end})
        hitFeedback:Slider({Name = label .. " sound volume", Flag = "hitsound_" .. key .. "_volume", Min = 0, Max = 500, Default = 100, Ending = "%", Callback = function(v) item.volume = v / 100 end})
        hitFeedback:Slider({Name = label .. " sound pitch", Flag = "hitsound_" .. key .. "_pitch", Min = 0.1, Max = 5, Decimal = 0.1, Default = 1, Callback = function(v) item.pitch = v end})
        hitFeedback:Button({Name = "Preview " .. label .. " sound", Callback = function() styles.preview(key) end})
    end
end

-- ProjectileInflict observations and recognized confirmation sounds, following
-- Pin.Reta. A timeout is "unconfirmed", not proof that the server rejected it.
local feedback = {logs = false, marker = false, font = 2, size = 14, y = 500,
    valid = Color3.fromRGB(150, 255, 150), invalid = Color3.fromRGB(255, 150, 150),
    pending = {}, active = {}, lastMarker = 0, stars = false, starCount = 100,
    vfxTextures = {"Classic"}, vfxColor = Color3.fromRGB(150, 255, 150), vfxLifetime = 1, vfxActive = {},
    impacts = false, impactColor = Color3.new(1, 1, 1), impactMaterial = "Neon", impactLifetime = 2, impactOpacity = 1, impactActive = {},
    markerStyle = "Cross", markerPosition = "Screen center", markerSize = 1, markerDuration = 0.25, markerColor = Color3.new(1, 1, 1), markerOutline = true, markerOutlineColor = Color3.new(0, 0, 0), markerOutlineOpacity = 1}
local hitLogHook
local hitLogHookKey = "__gamesense_delta_hitlog_hook_v2"
local confirmedSoundIds = { ["rbxassetid://9120454415"] = true, ["rbxassetid://4504226333"] = true, ["rbxassetid://6668102812"] = true, ["rbxassetid://9119166195"] = true, ["rbxassetid://4581728529"] = true }
local markerLines, markerOutline = {}, {}
if drawingSupported then for i = 1, 8 do
    markerOutline[i] = drawing("Line", {Visible = false, Color = Color3.new(0, 0, 0), Thickness = 4, ZIndex = 99})
    markerLines[i] = drawing("Line", {Visible = false, Color = Color3.new(1, 1, 1), Thickness = 2, ZIndex = 100})
end end
local function removeLog(log)
    for _, object in ipairs({log.object, log.bg, log.line}) do pcall(function() object:Remove() end) end
end
local function clearFeedback()
    for _, log in ipairs(feedback.active) do removeLog(log) end
    table.clear(feedback.active); table.clear(feedback.pending)
    for _, object in ipairs(feedback.impactActive) do pcall(function() object:Destroy() end) end
    table.clear(feedback.impactActive)
    for _, object in ipairs(feedback.vfxActive) do pcall(function() object:Destroy() end) end
    table.clear(feedback.vfxActive)
    if feedback.clearWorldMarkers then feedback.clearWorldMarkers() end
    for _, line in ipairs(markerLines) do line.Visible = false end
    for _, line in ipairs(markerOutline) do line.Visible = false end
    feedback.lastMarker, feedback.markerWorldPosition = 0, nil
end
local function addFeedback(entry, confirmed)
    if not drawingSupported or not feedback.logs then return end
    local object = drawing("Text", {Visible = true, Outline = true, Center = false, ZIndex = 102, Color = Color3.new(1, 1, 1)})
    local bg = drawing("Square", {Visible = true, Filled = true, Color = Color3.fromRGB(20, 20, 20), ZIndex = 100})
    local line = drawing("Square", {Visible = true, Filled = true, ZIndex = 101})
    object.Text = string.format("%s hit %s  |  %dm%s", entry.name, entry.part, entry.distance, confirmed and "" or "  (unconfirmed)")
    table.insert(feedback.active, 1, {object = object, bg = bg, line = line, time = os.clock(), confirmed = confirmed})
    if #feedback.active > 8 then removeLog(table.remove(feedback.active)) end
end
local function installHitLogHook()
    local env = getgenv()
    local legacy = env.__gamesense_delta_hitlog_hook_v1
    if type(legacy) == "table" then legacy.enabled, legacy.onProjectile = false, nil end
    local existing = env[hitLogHookKey]
    if type(existing) == "table" and existing.installed then return existing end
    if type(hookmetamethod) ~= "function" or type(newcclosure) ~= "function" or type(getnamecallmethod) ~= "function" or type(checkcaller) ~= "function" or type(setnamecallmethod) ~= "function" then return nil, "Hit feedback requires namecall hook APIs including setnamecallmethod" end
    local manager = {enabled = false, onProjectile = nil, installed = false, remotes = nil}
    local original
    local ok, old = pcall(function()
        return hookmetamethod(game, "__namecall", newcclosure(function(object, ...)
            if not manager.enabled or not manager.onProjectile or checkcaller() then return original(object, ...) end
            local method = getnamecallmethod()
            if method == "FireServer" and typeof(object) == "Instance" and object.Name == "ProjectileInflict" and manager.remotes and object.Parent == manager.remotes then
                local part, observer = select(1, ...), manager.onProjectile
                -- Never call Instance methods from the intercepted namecall stack.
                -- Keep observation best-effort and do not change the original args.
                pcall(task.defer, function()
                    if manager.enabled and manager.onProjectile == observer then pcall(observer, part) end
                end)
                setnamecallmethod(method)
            end
            return original(object, ...)
        end))
    end)
    if not ok or type(old) ~= "function" then return nil, "Could not install hit-log hook: " .. tostring(old) end
    original, manager.installed = old, true
    env[hitLogHookKey] = manager
    return manager
end
local function updateHitHook(flag, field, value)
    if value then
        local manager, err = installHitLogHook()
        if not manager then warn("[gamesense] " .. err); Library.Flags[flag]:Set(false); return end
        hitLogHook = manager
        manager.remotes = ReplicatedStorage:FindFirstChild("Remotes")
        manager.onProjectile = function(part)
            local camera = Workspace.CurrentCamera
            if typeof(part) ~= "Instance" or not part:IsA("BasePart") or not part.Parent or not camera then return end
            table.insert(feedback.pending, {name = part.Parent.Name, part = part.Name, distance = math.floor((part.Position - camera.CFrame.Position).Magnitude / 2.8), position = part.Position, time = os.clock()})
            if #feedback.pending > 30 then table.remove(feedback.pending, 1) end
        end
    end
    feedback[field] = value
    if hitLogHook then hitLogHook.enabled = feedback.logs or feedback.marker or feedback.stars or feedback.impacts end
    if not feedback.logs and not feedback.marker and not feedback.stars and not feedback.impacts then clearFeedback() end
end
Library:Connection(RunService.Heartbeat, function()
    if hitLogHook and hitLogHook.enabled then hitLogHook.remotes = ReplicatedStorage:FindFirstChild("Remotes") end
end, "hit feedback remote tracking")
hitFeedback:Toggle({Name = "Hit logs", Flag = "hitlogs", Callback = function(v) updateHitHook("hitlogs", "logs", v) end})
hitFeedback:Toggle({Name = "Hitmarker", Flag = "hitmarker", Callback = function(v) updateHitHook("hitmarker", "marker", v) end})
hitFeedback:Toggle({Name = "Hit stars", Flag = "hit_stars", Callback = function(v) updateHitHook("hit_stars", "stars", v) end})
-- Unlike Backtrack's target-position effect, this marker only represents an
-- observed hit with a matching client confirmation sound; it is not server proof.
hitFeedback:Toggle({Name = "Confirmed hit impact", Flag = "hit_impact", Callback = function(v) updateHitHook("hit_impact", "impacts", v) end})
hitFeedback:Dropdown({Name = "Hit impact material", Flag = "hit_impact_material", Content = {"ForceField", "Glass", "Neon", "SmoothPlastic"}, Default = "Neon", Callback = function(v) feedback.impactMaterial = v end})
hitFeedback:Label({Message = "Hit impact color"}):ColorPicker({Flag = "hit_impact_color", Default = feedback.impactColor, Callback = function(v) feedback.impactColor = v end})
hitFeedback:Slider({Name = "Hit impact lifetime", Flag = "hit_impact_lifetime", Min = 0.1, Max = 10, Decimal = 0.1, Default = 2, Callback = function(v) feedback.impactLifetime = v end})
hitFeedback:Slider({Name = "Hit impact opacity", Flag = "hit_impact_opacity", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) feedback.impactOpacity = v / 100 end})
hitFeedback:Dropdown({Name = "Hitmarker shape", Flag = "hitmarker_shape", Content = {"Cross", "Plus", "Box", "Diamond", "Arrow", "Heart"}, Default = "Cross", Callback = function(v) feedback.markerStyle = v end})
hitFeedback:Dropdown({Name = "Hitmarker position", Flag = "hitmarker_position", Content = {"Screen center", "Hit location"}, Default = "Screen center", Callback = function(v) feedback.markerPosition = v end})
hitFeedback:Slider({Name = "Hitmarker size", Flag = "hitmarker_size", Min = 0.5, Max = 3, Decimal = 0.1, Default = 1, Callback = function(v) feedback.markerSize = v end})
hitFeedback:Slider({Name = "Hitmarker lifetime", Flag = "hitmarker_lifetime", Min = 0.1, Max = 10, Decimal = 0.1, Default = 0.25, Callback = function(v) feedback.markerDuration = v end})
hitFeedback:Label({Message = "Hitmarker color"}):ColorPicker({Flag = "hitmarker_color", Default = feedback.markerColor, Callback = function(v) feedback.markerColor = v end})
function feedback.markerSegments(style, scale)
    if style == "Arrow" then return {{-1,-1,0,0}, {1,-1,0,0}, {-1,0,0,1}, {1,0,0,1}}, 11 * scale end
    if style == "Heart" then return {{0,-0.5,-0.5,-1}, {-0.5,-1,-1,-0.5}, {-1,-0.5,-1,0}, {-1,0,0,1}, {0,1,1,0}, {1,0,1,-0.5}, {1,-0.5,0.5,-1}, {0.5,-1,0,-0.5}}, 11 * scale end
    if style == "Box" then return {{-1,-1,1,-1}, {1,-1,1,1}, {1,1,-1,1}, {-1,1,-1,-1}}, 9 * scale end
    if style == "Diamond" then return {{0,-1,1,0}, {1,0,0,1}, {0,1,-1,0}, {-1,0,0,-1}}, 11 * scale end
    if style == "Plus" then return {{-1,0,-0.45,0}, {1,0,0.45,0}, {0,-1,0,-0.45}, {0,1,0,0.45}}, 11 * scale end
    return {{-1,-1,-0.45,-0.45}, {1,-1,0.45,-0.45}, {-1,1,-0.45,0.45}, {1,1,0.45,0.45}}, 11 * scale
end
-- Backtrack displays independent hit-position markers. Reuse at most six
-- Drawing pools and require the existing observed confirmation pathway.
feedback.worldMarkers = {}
function feedback.clearWorldMarkers()
    for _, marker in ipairs(feedback.worldMarkers) do
        for _, line in ipairs(marker.lines) do pcall(function() line:Remove() end) end
        for _, line in ipairs(marker.outlines) do pcall(function() line:Remove() end) end
    end
    table.clear(feedback.worldMarkers)
end
function feedback.addWorldMarker(position, now)
    if not drawingSupported or not feedback.marker or not feedback.worldMarkersEnabled or not position then return end
    local pool = feedback.worldMarkers
    local marker
    if #pool >= 6 then marker = table.remove(pool, 1) else
        marker = {lines = {}, outlines = {}}
        local ok = pcall(function()
            for i = 1, 8 do
                marker.outlines[i] = drawing("Line", {Visible = false, Thickness = 4, ZIndex = 99})
                marker.lines[i] = drawing("Line", {Visible = false, Thickness = 2, ZIndex = 100})
            end
        end)
        if not ok then
            for _, list in ipairs({marker.lines, marker.outlines}) do for _, line in ipairs(list) do pcall(function() line:Remove() end) end end
            return
        end
    end
    marker.position, marker.time, marker.lifetime = position, now, feedback.markerDuration
    table.insert(pool, marker)
end
function feedback.updateWorldMarkers(camera, now)
    if not feedback.marker or not feedback.worldMarkersEnabled then
        if #feedback.worldMarkers > 0 then feedback.clearWorldMarkers() end
        return
    end
    for _, marker in ipairs(feedback.worldMarkers) do
        local age = now - marker.time
        local opacity = math.clamp((marker.lifetime + 0.2 - age) / 0.2, 0, 1)
        local visible, center = false, nil
        if camera and age >= 0 and opacity > 0 then
            local point, onScreen = camera:WorldToViewportPoint(marker.position)
            visible = onScreen and point.Z > 0
            if visible then center = Vector2.new(point.X, point.Y) end
        end
        local segments, scale = feedback.markerSegments(feedback.markerStyle, feedback.markerSize)
        for i, line in ipairs(marker.lines) do
            local segment, outline = segments[i], marker.outlines[i]
            line.Visible = not not (visible and segment)
            outline.Visible = not not (visible and segment and feedback.markerOutline ~= false)
            if visible and segment then
                line.From = center + Vector2.new(segment[1] * scale, segment[2] * scale)
                line.To = center + Vector2.new(segment[3] * scale, segment[4] * scale)
                line.Color, line.Transparency = feedback.markerColor, opacity
                outline.From, outline.To, outline.Color = line.From, line.To, feedback.markerOutlineColor
                outline.Transparency = opacity * (feedback.markerOutlineOpacity or 1)
            end
        end
    end
end
hitFeedback:Toggle({Name = "Multiple hit-location markers", Flag = "hitmarker_world_multi", Callback = function(v)
    feedback.worldMarkersEnabled = v
    if not v then feedback.clearWorldMarkers() end
end})
hitFeedback:Label({Message = "Multiple markers use hit locations and observed confirmation sounds."})
hitFeedback:Toggle({Name = "Hitmarker outline", Flag = "hitmarker_outline", Default = true, Callback = function(v) feedback.markerOutline = v end})
hitFeedback:Label({Message = "Hitmarker outline color"}):ColorPicker({Flag = "hitmarker_outline_color", Default = feedback.markerOutlineColor, Callback = function(v) feedback.markerOutlineColor = v end})
hitFeedback:Slider({Name = "Hitmarker outline opacity", Flag = "hitmarker_outline_opacity", Min = 0, Max = 100, Default = 100, Ending = "%", Callback = function(v) feedback.markerOutlineOpacity = v / 100 end})
-- The original Backtrack particle textures are asset IDs, not downloaded code.
feedback.vfxAssets = {Classic = "rbxassetid://12555502283", Glow = "rbxassetid://15153511168", Shards = "rbxassetid://12130244331", Shine = "rbxassetid://10399834408", Star = "rbxassetid://14960943986"}
hitFeedback:MultiBox({Name = "Hit particle styles", Flag = "hit_vfx_styles", Content = {"Classic", "Glow", "Shards", "Shine", "Star"}, Default = {"Classic"}, Callback = function(v) feedback.vfxTextures = v end})
hitFeedback:Label({Message = "Hit particle color"}):ColorPicker({Flag = "hit_vfx_color", Default = feedback.vfxColor, Callback = function(v) feedback.vfxColor = v end})
hitFeedback:Slider({Name = "Hit particle lifetime", Flag = "hit_vfx_lifetime", Min = 0.1, Max = 3, Decimal = 0.1, Default = 1, Callback = function(v) feedback.vfxLifetime = v end})
function feedback.emitVfx(position)
    local textures = {}
    for _, name in ipairs(feedback.vfxTextures) do if feedback.vfxAssets[name] then table.insert(textures, feedback.vfxAssets[name]) end end
    if #textures == 0 then return end
    local anchor = Instance.new("Part")
    anchor.Name, anchor.Anchored, anchor.CanCollide, anchor.CanQuery, anchor.CanTouch = "GamesenseHitEffect", true, false, false, false
    anchor.Transparency, anchor.Size, anchor.CFrame = 1, Vector3.new(0.1, 0.1, 0.1), CFrame.new(position)
    anchor.Parent = Workspace
    table.insert(feedback.vfxActive, anchor)
    if #feedback.vfxActive > 100 then local old = table.remove(feedback.vfxActive, 1); pcall(function() old:Destroy() end) end
    local count = math.max(1, math.floor(feedback.starCount / #textures))
    for _, texture in ipairs(textures) do
        local emitter = Instance.new("ParticleEmitter")
        emitter.Texture = texture
        emitter.Lifetime, emitter.Speed = NumberRange.new(feedback.vfxLifetime * 0.4, feedback.vfxLifetime), NumberRange.new(5, 16)
        emitter.SpreadAngle, emitter.Rate = Vector2.new(180, 180), 0
        emitter.Color = ColorSequence.new(feedback.vfxColor)
        emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
        emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
        emitter.LightEmission, emitter.Parent = 1, anchor
        emitter:Emit(count)
    end
    local delay = feedback.vfxLifetime + 0.25
    Debris:AddItem(anchor, delay)
    task.delay(delay, function() local index = table.find(feedback.vfxActive, anchor); if index then table.remove(feedback.vfxActive, index) end end)
end
hitFeedback:Slider({Name = "Hit star count", Flag = "hit_star_count", Min = 10, Max = 200, Default = 100, Callback = function(v) feedback.starCount = v end})
hitFeedback:Label({Message = "Confirmed color"}):ColorPicker({Flag = "hit_valid_color", Default = feedback.valid, Callback = function(v) feedback.valid = v end})
hitFeedback:Label({Message = "Unconfirmed color"}):ColorPicker({Flag = "hit_invalid_color", Default = feedback.invalid, Callback = function(v) feedback.invalid = v end})
hitFeedback:Dropdown({Name = "Hit log font", Flag = "hit_font", Content = {"UI", "System", "Plex", "Monospace"}, Default = "Plex", Callback = function(v) feedback.font = ({UI=0, System=1, Plex=2, Monospace=3})[v] or 2 end})
hitFeedback:Slider({Name = "Hit log text size", Flag = "hit_size", Min = 10, Max = 30, Default = 14, Callback = function(v) feedback.size = v end})
hitFeedback:Slider({Name = "Hit log Y", Flag = "hit_y", Min = 0, Max = 1500, Default = 500, Callback = function(v) feedback.y = v end})
Library:Connection(game.DescendantAdded, function(object)
    if not (feedback.logs or feedback.marker or feedback.stars or feedback.impacts) or not object:IsA("Sound") or not confirmedSoundIds[(modifiedSounds[object] and modifiedSounds[object].id) or object.SoundId] then return end
    local entry = table.remove(feedback.pending, 1)
    if entry then
        addFeedback(entry, true); feedback.lastMarker, feedback.markerWorldPosition = os.clock(), entry.position
        feedback.addWorldMarker(entry.position, feedback.lastMarker)
        if feedback.impacts and entry.position then
            local marker = Instance.new("Part")
            marker.Name, marker.Anchored, marker.CanCollide, marker.CanTouch, marker.CanQuery = "OvertonightHitImpact", true, false, false, false
            marker.Size, marker.Position = Vector3.new(0.5, 0.5, 0.5), entry.position
            marker.Material, marker.Color, marker.Transparency = Enum.Material[feedback.impactMaterial] or Enum.Material.Neon, feedback.impactColor, 1 - feedback.impactOpacity
            marker.Parent = Workspace:FindFirstChild("NoCollision") or Workspace
            table.insert(feedback.impactActive, marker)
            if #feedback.impactActive > 100 then local old = table.remove(feedback.impactActive, 1); pcall(function() old:Destroy() end) end
            Debris:AddItem(marker, feedback.impactLifetime)
            task.delay(feedback.impactLifetime, function()
                local index = table.find(feedback.impactActive, marker)
                if index then table.remove(feedback.impactActive, index) end
            end)
        end
        if feedback.stars and entry.position then feedback.emitVfx(entry.position) end
    end
end, "Project Delta hit confirmation")
Library:Connection(RunService.RenderStepped, function()
    local now = os.clock()
    for i = #feedback.pending, 1, -1 do
        local entry = feedback.pending[i]
        if now - entry.time > 0.4 then table.remove(feedback.pending, i); addFeedback(entry, false) end
    end
    for i = #feedback.active, 1, -1 do
        local log = feedback.active[i]
        local age = now - log.time
        if age > 5 or not feedback.logs then removeLog(log); table.remove(feedback.active, i)
        else
            log.object.Size, log.object.Font = feedback.size, feedback.font
            local width, height = log.object.TextBounds.X + 18, feedback.size + 8
            local slide = math.clamp(age / 0.2, 0, 1)
            local alpha = math.clamp((5 - age) / 0.4, 0, 1)
            local x, y = 20 - width * (1 - slide), feedback.y + (i - 1) * (height + 4)
            log.bg.Position, log.bg.Size, log.bg.Transparency = Vector2.new(x, y), Vector2.new(width, height), alpha * 0.85
            log.line.Position, log.line.Size, log.line.Transparency = Vector2.new(x, y), Vector2.new(3, height), alpha
            log.line.Color = log.confirmed and feedback.valid or feedback.invalid
            log.object.Position, log.object.Transparency = Vector2.new(x + 8, y + 4), alpha
        end
    end
    local camera = Workspace.CurrentCamera
    feedback.updateWorldMarkers(camera, now)
    local age = now - feedback.lastMarker
    local showing = feedback.marker and not feedback.worldMarkersEnabled and camera and feedback.lastMarker > 0 and age < feedback.markerDuration
    local center = camera and camera.ViewportSize / 2
    if showing and feedback.markerPosition == "Hit location" and feedback.markerWorldPosition then
        local point, onScreen = camera:WorldToViewportPoint(feedback.markerWorldPosition)
        if onScreen and point.Z > 0 then center = Vector2.new(point.X, point.Y) else showing = false end
    end
    local segments, scale = feedback.markerSegments(feedback.markerStyle, feedback.markerSize * (1 + age * 4))
    for i, line in ipairs(markerLines) do
        local segment = segments[i]
        line.Visible = not not (showing and segment)
        markerOutline[i].Visible = not not (showing and segment and feedback.markerOutline ~= false)
        if showing and segment then
            line.From = center + Vector2.new(segment[1] * scale, segment[2] * scale)
            line.To = center + Vector2.new(segment[3] * scale, segment[4] * scale)
            line.Color = feedback.markerColor
            line.Transparency = math.clamp(1 - age / feedback.markerDuration, 0, 1)
            markerOutline[i].From, markerOutline[i].To = line.From, line.To
            markerOutline[i].Color = feedback.markerOutlineColor or Color3.new(0, 0, 0)
            markerOutline[i].Transparency = line.Transparency * (feedback.markerOutlineOpacity or 1)
        end
    end
end, "hit feedback rendering")

local watchedGuis = setmetatable({}, {__mode = "k"})
local function watchMainGui(gui)
    if gui.Name ~= "MainGui" or watchedGuis[gui] then return end
    watchedGuis[gui] = true
    Library:Connection(gui.ChildAdded, function(sound)
        state.hitSoundStyles.apply(sound)
    end, "Project Delta hit sound")
end
local playerGui = Client:FindFirstChildOfClass("PlayerGui")
if playerGui then
    local mainGui = playerGui:FindFirstChild("MainGui")
    if mainGui then watchMainGui(mainGui) end
    Library:Connection(playerGui.ChildAdded, watchMainGui, "Project Delta main GUI")
end

-- Backtrack's report, join/leave and world-event notifications. These are
-- opt-in and only use events/attributes the game already replicates.
do
    local activeLibrary = Library
    local options = {join = false, leave = false, joinKd = false, joinHours = false, reports = false, flare = false, drops = false, duration = 3, sound = false, volume = 1, flashing = false}
    local notifications = Misc:Section({Name = "Event notifications", Side = "Right", Fill = true})
    notifications:Toggle({Name = "Player joins", Flag = "notify_join", Callback = function(v) options.join = v end})
    notifications:Toggle({Name = "Show join K/D", Flag = "notify_join_kd", Callback = function(v) options.joinKd = v end})
    notifications:Toggle({Name = "Show join hours", Flag = "notify_join_hours", Callback = function(v) options.joinHours = v end})
    notifications:Toggle({Name = "Player leaves", Flag = "notify_leave", Callback = function(v) options.leave = v end})
    notifications:Toggle({Name = "Report count changes", Flag = "notify_reports", Callback = function(v) options.reports = v end})
    notifications:Toggle({Name = "Flare calls", Flag = "notify_flare", Callback = function(v) options.flare = v end})
    notifications:Toggle({Name = "Supply drops", Flag = "notify_drops", Callback = function(v) options.drops = v end})
    notifications:Slider({Name = "Notification duration", Flag = "notify_duration", Min = 1, Max = 10, Default = 3, Callback = function(v) options.duration = v end})
    notifications:Toggle({Name = "Notification sound", Flag = "notify_sound", Callback = function(v) options.sound = v end})
    notifications:Slider({Name = "Notification volume", Flag = "notify_volume", Min = 0, Max = 200, Default = 100, Ending = "%", Callback = function(v) options.volume = v / 100 end})
    notifications:Toggle({Name = "Flash notifications", Flag = "notify_flashing", Callback = function(v) options.flashing = v end})
    options.categories = {}
    for _, spec in ipairs({{"Join", "join"}, {"Leave", "leave"}, {"Reports", "reports"}, {"Flare", "flare"}, {"Drops", "drops"}}) do
        local label, key = spec[1], spec[2]
        local category = {sound = false, flashing = false, customDuration = false, duration = 3, customVolume = false, volume = 1}
        options.categories[key] = category
        notifications:Toggle({Name = label .. " sound", Flag = "notify_" .. key .. "_sound", Callback = function(v) category.sound = v end})
        notifications:Toggle({Name = label .. " flash", Flag = "notify_" .. key .. "_flash", Callback = function(v) category.flashing = v end})
        notifications:Toggle({Name = label .. " custom duration", Flag = "notify_" .. key .. "_duration_custom", Callback = function(v) category.customDuration = v end})
        notifications:Slider({Name = label .. " duration", Flag = "notify_" .. key .. "_duration", Min = 1, Max = 10, Decimal = 0.1, Default = 3, Callback = function(v) category.duration = v end})
        notifications:Toggle({Name = label .. " custom sound volume", Flag = "notify_" .. key .. "_volume_custom", Callback = function(v) category.customVolume = v end})
        notifications:Slider({Name = label .. " sound volume", Flag = "notify_" .. key .. "_volume", Min = 0, Max = 200, Default = 100, Ending = "%", Callback = function(v) category.volume = v / 100 end})
    end
    local function send(message, categoryName)
        local category = options.categories[categoryName] or {}
        if getgenv().Library == activeLibrary and activeLibrary.UI.ScreenGUI and activeLibrary.UI.ScreenGUI.Parent then
            activeLibrary:Notify({Message = message, Delay = category.customDuration and category.duration or options.duration, Flashing = options.flashing or category.flashing})
            if options.sound or category.sound then
                pcall(function()
                    local sound = Instance.new("Sound")
                    sound.Name, sound.SoundId, sound.Volume = "OvertonightNotification", hitSounds["gamesense"], category.customVolume and category.volume or options.volume
                    sound.Parent = game:GetService("SoundService")
                    sound:Play(); Debris:AddItem(sound, 5)
                end)
            end
        end
    end
    -- Backtrack exposes both ordinary and flashing notification previews.
    -- Test the global duration/sound without changing event subscriptions.
    local normalTest = notifications:Button({Name = "Test notification", Callback = function()
        if activeLibrary.OVXVersion == "V1" then return end
        send("This is a test notification", "test")
    end})
    local flashTest = notifications:Button({Name = "Test flashing notification", Callback = function()
        if activeLibrary.OVXVersion == "V1" then return end
        if getgenv().Library == activeLibrary and activeLibrary.UI.ScreenGUI and activeLibrary.UI.ScreenGUI.Parent then
            activeLibrary:Notify({Message = "This is a flashing test notification", Delay = options.duration, Flashing = true})
        end
    end})
    if normalTest then normalTest.OVXFlag = "notify_test" end
    if flashTest then flashTest.OVXFlag = "notify_test_flashing" end
    local function playerData(name)
        local players = ReplicatedStorage:FindFirstChild("Players")
        return players and players:FindFirstChild(name)
    end
    local function reportData()
        local data = playerData(Client.Name)
        local status = data and data:FindFirstChild("Status")
        local uac = status and status:FindFirstChild("UAC")
        return uac and uac:FindFirstChild("Reports")
    end
    notifications:Button({Name = "Show current reports", Callback = function()
        local reports = reportData()
        local count = reports and tonumber(reports:GetAttribute("1"))
        send(count and ("Replicated report count: " .. tostring(count)) or "Report count not replicated", "reports")
    end})
    Library:Connection(Players.PlayerAdded, function(player)
        if player == Client or not options.join then return end
        task.delay((options.joinKd or options.joinHours) and 1.5 or 0, function()
            if not options.join or not player.Parent then return end
            local extra, data = {}, playerData(player.Name)
            local status = data and data:FindFirstChild("Status")
            local journey = status and status:FindFirstChild("Journey")
            local stats = journey and journey:FindFirstChild("Statistics")
            if stats then
                local kills, deaths = tonumber(stats:GetAttribute("K_PVP")), tonumber(stats:GetAttribute("D_PVP"))
                local seconds = tonumber(stats:GetAttribute("TimePlayed"))
                if options.joinKd and kills and deaths then table.insert(extra, string.format("K/D %.2f", kills / math.max(1, deaths))) end
                if options.joinHours and seconds then table.insert(extra, string.format("%.2fh", seconds / 3600)) end
            end
            send(player.Name .. " joined" .. (#extra > 0 and (" (" .. table.concat(extra, " / ") .. ")") or ""), "join")
        end)
    end, "join notifications")
    Library:Connection(Players.PlayerRemoving, function(player)
        if player ~= Client and options.leave then send(player.Name .. " left", "leave") end
    end, "leave notifications")
    local lastReportsObject, lastReportCount, lastReportCheck = nil, nil, 0
    Library:Connection(RunService.Heartbeat, function()
        if os.clock() - lastReportCheck < 1 then return end
        lastReportCheck = os.clock()
        local reports = reportData()
        local count = reports and tonumber(reports:GetAttribute("1")) or nil
        if reports ~= lastReportsObject then lastReportsObject, lastReportCount = reports, count; return end
        if options.reports and count and lastReportCount and count > lastReportCount then
            send("Replicated report count increased: " .. tostring(count), "reports")
        end
        lastReportCount = count
    end, "report notifications")
    Library:Connection(Workspace.DescendantAdded, function(object)
        local parent = object.Parent
        if options.flare then
            local noCollision = Workspace:FindFirstChild("NoCollision")
            local effects = noCollision and noCollision:FindFirstChild("Effects")
            if parent == effects and effects then
                if object.Name == "FlareGun" then send("An EDF flare was fired", "flare")
                elseif object.Name == "SPSh44" then send("An SPSh44 flare was fired", "flare") end
            end
        end
        if options.drops and parent == Workspace:FindFirstChild("Containers") then
            if object.Name == "SupplyDropMilitary" then send("Military supply drop detected", "drops")
            elseif object.Name == "SupplyDropEDF" then send("EDF supply drop detected", "drops") end
        end
    end, "world event notifications")
end

-- Backtrack inventory ordering; one-shot, local-player folders only. Each
-- server move is verified against replicated slots before another is sent.
do
    local sorter = {busy = false, generation = 0}
    state.inventorySorter = sorter
    local ranks = {Keys=1, Weapons=2, Attachments=3, Ammo=4, Magazines=5, Armor=6, Clothing=7, Backpacks=8, Fabrics=9, Utility=10, Medical=11, Treasure=12, Trash=13, Rubles=14}
    function sorter.category(name, itemType, slotType, cost)
        if itemType == "Material" and name == "Rubles" then return "Rubles" end
        if itemType == "Key" or itemType == "Keycard" then return "Keys" end
        if itemType == "Ammo" then return "Ammo" end
        if itemType == "Magazine" then return "Magazines" end
        if (itemType == "RangedWeapon" and slotType ~= "FlareGun") or itemType == "Grenade" then return "Weapons" end
        if table.find({"Handle", "Stock", "Front", "Muzzle", "Sight", "Extra"}, itemType) then return "Attachments" end
        if (itemType == "Clothing" and table.find({"ClothingChestRig", "ClothingHeadware", "ClothingLegArmor"}, slotType)) or itemType == "Visor" then return "Armor" end
        if (itemType == "Clothing" and table.find({"ClothingMask", "ClothingShirt", "ClothingPants", "ClothingGloves"}, slotType)) or itemType == "Filter" then return "Clothing" end
        if itemType == "Clothing" and slotType == "ClothingBackpack" then return "Backpacks" end
        if itemType == "Barter" and string.find(name, "Fabric", 1, true) then return "Fabrics" end
        if itemType == "Medical" then return "Medical" end
        if itemType == "Equipment" or itemType == "Buildable" or itemType == "RepairKit" then return "Utility" end
        return cost > 1000 and "Treasure" or "Trash"
    end
    function sorter.plan(folder, capacity)
        local definitions = ReplicatedStorage:FindFirstChild("ItemsList")
        local records, occupied, prefix, maxSlot = {}, {}, nil, 0
        for _, item in ipairs(folder:GetChildren()) do
            local slot = item:GetAttribute("Slot")
            if slot ~= nil then
                if type(slot) ~= "string" then return nil, "Invalid slot" end
                local pre, number = slot:match("^([a-zA-Z]+)(%d+)$")
                number = tonumber(number)
                if not pre or not number or number < 1 or (prefix and prefix ~= pre) or occupied[slot] then return nil, "Mixed or duplicate slots" end
                prefix, maxSlot, occupied[slot] = pre, math.max(maxSlot, number), item
                local definition = definitions and definitions:FindFirstChild(item.Name)
                local props = definition and definition:FindFirstChild("ItemProperties")
                local function property(name)
                    if not props then return nil end
                    local value = props:GetAttribute(name)
                    local child = value == nil and props:FindFirstChild(name)
                    if child then pcall(function() value = child.Value end) end
                    return value
                end
                local cost = tonumber(property("Cost") or property("Price")) or 0
                local category = sorter.category(item.Name, property("ItemType") or "", property("SlotType") or "", cost)
                table.insert(records, {item=item, slot=slot, name=item.Name, category=category, cost=cost,
                    skin=tostring(item:GetAttribute("Skin") or ""), durability=tonumber(item:GetAttribute("Durability")) or 0,
                    ammo=tonumber(item:GetAttribute("LoadedAmmo")) or 0, amount=tonumber(item:GetAttribute("Amount")) or 1})
            end
        end
        if #records == 0 then return {}, nil end
        capacity = capacity or maxSlot
        if capacity < #records or maxSlot > capacity then return nil, "Invalid capacity" end
        table.sort(records, function(a, b)
            local ra, rb = ranks[a.category], ranks[b.category]
            if ra ~= rb then return ra < rb end
            if a.category == "Rubles" and a.amount ~= b.amount then return a.amount > b.amount end
            if a.category == "Treasure" and a.cost ~= b.cost then return a.cost > b.cost end
            local ka, kb = a.name .. "|" .. a.skin, b.name .. "|" .. b.skin
            if ka ~= kb then return ka < kb end
            if a.durability ~= b.durability then return a.durability > b.durability end
            if a.ammo ~= b.ammo then return a.ammo > b.ammo end
            if a.amount ~= b.amount then return a.amount > b.amount end
            return a.slot < b.slot
        end)
        local rubles = 0
        for _, record in ipairs(records) do if record.category == "Rubles" then rubles += 1 end end
        for i, record in ipairs(records) do
            local number = i <= #records - rubles and i or capacity - rubles + (i - (#records - rubles))
            record.destination = prefix .. number
        end
        return records, nil
    end
    function sorter.folder(folder, capacity, remote, generation)
        local records, err = sorter.plan(folder, capacity)
        if not records then return false, err end
        local expected, occupied = {}, {}
        for _, record in ipairs(records) do expected[record.item] = record.slot; occupied[record.slot] = record.item end
        for _, record in ipairs(records) do
            if sorter.generation ~= generation then return false, "Cancelled" end
            for item, slot in pairs(expected) do
                if item.Parent ~= folder or item:GetAttribute("Slot") ~= slot then return false, "Inventory changed; stopped" end
            end
            for _, child in ipairs(folder:GetChildren()) do
                if child:GetAttribute("Slot") ~= nil and not expected[child] then return false, "Inventory changed; stopped" end
            end
            local from, to = expected[record.item], record.destination
            if from ~= to then
                local swapped = occupied[to]
                local ok = pcall(function() remote:FireServer(from, to, folder, folder, nil) end)
                if not ok then return false, "Move request failed" end
                local deadline = os.clock() + 2
                repeat
                    task.wait(0.05)
                    if not folder.Parent then return false, "Inventory unavailable" end
                until (record.item.Parent == folder and record.item:GetAttribute("Slot") == to and (not swapped or (swapped.Parent == folder and swapped:GetAttribute("Slot") == from))) or os.clock() >= deadline
                if sorter.generation ~= generation then return false, "Cancelled" end
                if record.item.Parent ~= folder or record.item:GetAttribute("Slot") ~= to or (swapped and (swapped.Parent ~= folder or swapped:GetAttribute("Slot") ~= from)) then return false, "Move not confirmed; stopped" end
                occupied[to], occupied[from], expected[record.item] = record.item, swapped, to
                if swapped then expected[swapped] = from end
            end
        end
        return true
    end
    function sorter.run(kind)
        if sorter.busy then return end
        sorter.busy, sorter.generation = true, sorter.generation + 1
        local generation = sorter.generation
        task.spawn(function()
            local ok, message = pcall(function()
                local players = ReplicatedStorage:FindFirstChild("Players")
                local data = players and players:FindFirstChild(Client.Name)
                local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                local remote = remotes and remotes:FindFirstChild("InventoryMove")
                if not remote or not remote:IsA("RemoteEvent") then return "InventoryMove remote unavailable" end
                local folders = {}
                if kind == "Vault" then
                    local vault = data and data:FindFirstChild("VaultStorage")
                    local inventory = vault and vault:FindFirstChild("Inventory")
                    if inventory then table.insert(folders, inventory) end
                else
                    local inventory = data and data:FindFirstChild("Inventory")
                    if inventory then for _, item in ipairs(inventory:GetChildren()) do
                        local inner = item:FindFirstChild("Inventory")
                        if inner then table.insert(folders, inner) end
                    end end
                end
                if #folders == 0 then return kind .. " not replicated or empty" end
                for _, folder in ipairs(folders) do
                    local done, err = sorter.folder(folder, kind == "Vault" and 200 or nil, remote, generation)
                    if not done then return err end
                end
                return kind .. " sort requests confirmed by replicated slots"
            end)
            sorter.busy = false
            if sorter.generation == generation then
                local text = ok and message or ("Sort error: " .. tostring(message))
                Library:Notify({Message = text, Delay = 6})
            end
        end)
    end
    local section = Misc:Section({Name = "Inventory sorting", Side = "Left", Fill = true})
    section:Label({Message = "Moves items through the game remote; stops on unconfirmed changes"})
    section:Button({Name = "Sort inventory", Confirmation = true, Callback = function() sorter.run("Inventory") end})
    section:Button({Name = "Sort vault", Confirmation = true, Callback = function() sorter.run("Vault") end})
    section:Button({Name = "Cancel sorting", Callback = function() if sorter.busy then sorter.generation += 1 end end})
end

if Library then Library.OVXStage = "inventory" end
local inventorySection = Visuals:Section({Name = "Inventory viewer", Side = "Right", Fill = true})
inventorySection = state.organizeSection(Visuals, inventorySection, {})
inventorySection:Toggle({Name = "Show inventory viewer", Flag = "inventory_view", Callback = function(v) state.inventory = v end})
inventorySection:Dropdown({Name = "Inventory target", Flag = "inventory_target", Content = {"Auto target", "Selected player", "Nearest corpse"}, Default = "Auto target", Callback = function(v) state.inventoryTarget = v end})
inventorySection:Toggle({Name = "Include clothing contents", Flag = "inventory_full", Callback = function(v) state.inventoryFull = v end})
inventorySection:Toggle({Name = "Estimate value", Flag = "inventory_value", Callback = function(v) state.inventoryValue = v end})
-- Backtrack inventory sections classified by replicated Slot attributes.
do
    local filters = {selected = {"Hotbar", "Armor", "Miscellaneous", "Containers"}, attachments = false, sort = false, grouped = false, callsigns = false, stacks = false,
        itemColor = Color3.fromRGB(220, 220, 220), attachmentColor = Color3.fromRGB(220, 220, 220), sectionColor = Color3.fromRGB(153, 196, 39),
        stackColor = Color3.fromRGB(220, 220, 220), amountColor = Color3.fromRGB(220, 220, 220)}
    state.inventoryFilters = filters
    local armor = {ClothingHeadware=true, ClothingChestRig=true, ClothingGloves=true, ClothingMask=true, ClothingBackpack=true, ClothingLegArmor=true, ClothingPants=true, ClothingShirt=true}
    local misc = {EquipmentGPS=true, EquipmentCompass=true, EquipmentLighter=true, EquipmentMap=true}
    function filters.category(item)
        local slot = item:GetAttribute("Slot")
        if armor[slot] then return "Armor" end
        if misc[slot] then return "Miscellaneous" end
        if item:FindFirstChild("Inventory") then return "Containers" end
        return "Hotbar"
    end
    function filters.includes(category)
        return table.find(filters.selected, category) ~= nil
    end
    function filters.children(folder)
        local children = folder:GetChildren()
        if filters.sort then table.sort(children, function(a, b) return a.Name:lower() < b.Name:lower() end) end
        return children
    end
    -- Only merge leaf items within the same replicated container; items with
    -- attachments or nested inventories remain separate so details are not lost.
    function filters.stackRows(rows)
        if not filters.stacks then return rows end
        local result, scopes = {}, {}
        for _, row in ipairs(rows) do
            if row.stackable and row.scope then
                local scope = scopes[row.scope]
                if not scope then scope = {}; scopes[row.scope] = scope end
                local key = row.category .. "\0" .. row.rawName .. "\0" .. tostring(row.depth)
                local existing = scope[key]
                if existing then
                    existing.stackCount += 1
                    existing.totalAmount += row.amount
                    existing.text = string.rep("  ", existing.depth) .. "[" .. existing.stackCount .. "x] " .. existing.displayName .. (existing.totalAmount > 1 and (" (" .. existing.totalAmount .. "x)") or "")
                else
                    row.stackCount, row.totalAmount = 1, row.amount
                    scope[key] = row; table.insert(result, row)
                end
            else table.insert(result, row) end
        end
        return result
    end
    -- Escape replicated names before using RichText. Color only the distinct
    -- source roles; never interpret a player's item/callsign as markup.
    function filters.escapeText(value)
        return (tostring(value or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"):gsub("'", "&apos;"))
    end
    function filters.colorText(value, color)
        local function byte(v) return math.floor(math.clamp(v or 0, 0, 1) * 255 + 0.5) end
        return string.format('<font color="#%02X%02X%02X">%s</font>', byte(color.R), byte(color.G), byte(color.B), filters.escapeText(value))
    end
    function filters.renderText(row)
        if row.role ~= "item" or not row.displayName then return filters.escapeText(row.text) end
        local result = filters.escapeText(string.rep("  ", row.depth or 0))
        if row.stackCount and row.stackCount > 1 then result ..= filters.colorText("[" .. row.stackCount .. "x] ", filters.stackColor) end
        result ..= filters.colorText(row.displayName, filters.itemColor)
        local amount = row.totalAmount or row.amount or 1
        if amount > 1 then result ..= filters.colorText(" x" .. tostring(amount), filters.amountColor) end
        return result
    end
    function filters.displayName(name, properties)
        if filters.callsigns and properties then
            local callSign = properties:GetAttribute("CallSign")
            if type(callSign) == "string" and callSign ~= "" then return callSign end
        end
        return name
    end
    function filters.appendAttachments(rows, folder, depth, category, itemList)
        if not folder or depth > 32 then return end
        for _, attachment in ipairs(filters.children(folder)) do
            if attachment:IsA("ObjectValue") then
                local name = attachment.Value and attachment.Value.Name or attachment.Name
                local ref = itemList and itemList:FindFirstChild(name)
                local props = ref and ref:FindFirstChild("ItemProperties")
                local title = filters.displayName(name, props)
                table.insert(rows, {text = string.rep("  ", depth) .. "> " .. title, category = category, role = "attachment"})
                filters.appendAttachments(rows, attachment:FindFirstChild("Attachments"), depth + 1, category, itemList)
            end
        end
    end
    function filters.groupRows(rows)
        if not filters.grouped then return rows end
        local grouped = {}
        for _, category in ipairs({"Hotbar", "Armor", "Miscellaneous", "Containers"}) do
            local started = false
            for _, row in ipairs(rows) do
                if row.category == category then
                    if not started then table.insert(grouped, {text = category, role = "section"}); started = true end
                    table.insert(grouped, row)
                end
            end
        end
        return grouped
    end
    inventorySection:MultiBox({Name = "Inventory sections", Flag = "inventory_sections", Content = {"Hotbar", "Armor", "Miscellaneous", "Containers"}, Default = {"Hotbar", "Armor", "Miscellaneous", "Containers"}, Callback = function(v) filters.selected = v end})
    inventorySection:Toggle({Name = "Show item attachments", Flag = "inventory_attachments", Callback = function(v) filters.attachments = v end})
    inventorySection:Toggle({Name = "Sort inventory display", Flag = "inventory_sort_display", Callback = function(v) filters.sort = v end})
    inventorySection:Toggle({Name = "Group inventory sections", Flag = "inventory_group_sections", Callback = function(v) filters.grouped = v end})
    inventorySection:Toggle({Name = "Stack matching inventory items", Flag = "inventory_stacks", Callback = function(v) filters.stacks = v end})
    inventorySection:Toggle({Name = "Use item call signs", Flag = "inventory_callsigns", Callback = function(v) filters.callsigns = v end})
    for _, spec in ipairs({{"Item name", "itemColor"}, {"Attachment", "attachmentColor"}, {"Section title", "sectionColor"}, {"Stack", "stackColor"}, {"Amount", "amountColor"}}) do
        local key = spec[2]
        inventorySection:Label({Message = spec[1] .. " color"}):ColorPicker({Flag = "inventory_text_" .. key, Default = filters[key], Callback = function(v) filters[key] = v end})
    end
end
inventorySection:Slider({Name = "X position", Flag = "inventory_x", Min = 0, Max = 2000, Default = 200, Callback = function(v) state.inventoryX = v end})
inventorySection:Slider({Name = "Y position", Flag = "inventory_y", Min = 0, Max = 1200, Default = 200, Callback = function(v) state.inventoryY = v end})
inventorySection:Slider({Name = "Viewer scale", Flag = "inventory_scale", Min = 0.5, Max = 2, Decimal = 0.05, Default = 1, Callback = function(v) state.inventoryScale = v end})
inventorySection:Slider({Name = "Item spacing", Flag = "inventory_spacing", Min = 0.5, Max = 2, Decimal = 0.1, Default = 1, Callback = function(v) state.inventorySpacing = v end})
inventorySection:Slider({Name = "Refresh (ms)", Flag = "inventory_refresh", Min = 20, Max = 5000, Default = 500, Callback = function(v) state.inventoryDelay = v / 1000 end})
inventorySection:Label({Message = "Only replicated inventory is visible"})
-- Backtrack-inspired optional edge/center snapping for shared HUD panels.
-- Keep live pointer motion responsive; apply the snap only when dragging ends.
function state.snapHudPosition(x, y, width, height, viewportX, viewportY, threshold)
    local maxX, maxY = math.max(0, viewportX - width), math.max(0, viewportY - height)
    x, y = math.clamp(x, 0, maxX), math.clamp(y, 0, maxY)
    local function snap(value, maximum)
        local best, distance = value, (threshold or 12) + 1
        for _, anchor in ipairs({0, maximum / 2, maximum}) do
            local delta = math.abs(value - anchor)
            if delta <= (threshold or 12) and delta < distance then best, distance = anchor, delta end
        end
        return math.floor(best + 0.5)
    end
    return snap(x, maxX), snap(y, maxY)
end
-- Shared Gamesense-style HUD panels. Contents are scrollable and can be moved
-- without changing the main menu; only replicated information is shown.
local function createHudPanel(title, x, y, onMove)
    local frame = Instance.new("Frame")
    frame.Name, frame.Size, frame.Position = "GamesenseHUD", UDim2.fromOffset(290, 220), UDim2.fromOffset(x, y)
    frame.BackgroundColor3, frame.BorderColor3 = Color3.fromRGB(18, 18, 18), Color3.fromRGB(5, 5, 5)
    frame.Active, frame.Visible, frame.ZIndex, frame.Parent = true, false, 100, Library.UI.ScreenGUI
    local inner = Instance.new("Frame")
    inner.Size, inner.Position = UDim2.new(1, -2, 1, -2), UDim2.fromOffset(1, 1)
    inner.BackgroundColor3, inner.BorderColor3, inner.ZIndex, inner.Parent = Color3.fromRGB(27, 27, 27), Color3.fromRGB(55, 55, 55), 101, frame
    local accent = Instance.new("Frame")
    accent.Name = "PanelAccent"
    accent.Size, accent.Position, accent.BorderSizePixel = UDim2.new(1, -4, 0, 2), UDim2.fromOffset(2, 2), 0
    accent.BackgroundColor3, accent.ZIndex, accent.Parent = Library.Theme.Default.Accent, 102, inner
    Library:AddTheme(accent, {BackgroundColor3 = "Accent"})
    local header = Instance.new("TextButton")
    header.Size, header.Position = UDim2.new(1, -12, 0, 24), UDim2.fromOffset(6, 4)
    header.BackgroundTransparency, header.Text, header.TextColor3 = 1, title, Color3.fromRGB(220, 220, 220)
    header.FontFace, header.TextSize, header.TextXAlignment, header.ZIndex, header.Parent = Library.UI.NewFont, 13, Enum.TextXAlignment.Left, 103, inner
    local logo = Instance.new("ImageLabel")
    logo.Name, logo.Image = "OVXLogo", "rbxassetid://125798259157903"
    logo.Size, logo.Position = UDim2.fromOffset(17, 17), UDim2.new(1, -20, 0, 3)
    logo.BackgroundTransparency, logo.ZIndex, logo.Parent = 1, 104, header
    if Library.BindImage then Library:BindImage(logo, "rbxassetid://125798259157903") end
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size, scroll.Position = UDim2.new(1, -12, 1, -36), UDim2.fromOffset(6, 30)
    scroll.CanvasSize, scroll.AutomaticCanvasSize = UDim2.new(), Enum.AutomaticSize.Y
    scroll.BackgroundTransparency, scroll.BorderSizePixel, scroll.ScrollBarThickness = 1, 0, 4
    scroll.ScrollBarImageColor3, scroll.ZIndex, scroll.Parent = Color3.fromRGB(90, 90, 90), 102, inner
    local text = Instance.new("TextLabel")
    text.Size, text.AutomaticSize = UDim2.new(1, -8, 0, 0), Enum.AutomaticSize.Y
    text.BackgroundTransparency, text.TextColor3, text.TextSize = 1, Color3.fromRGB(205, 205, 205), 13
    text.FontFace, text.TextXAlignment, text.TextYAlignment = Library.UI.NewFont, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
    text.TextWrapped, text.RichText, text.Text, text.ZIndex, text.Parent = true, false, "", 103, scroll
    local dragging, start, origin, dragStart = false, nil, nil, 0
    Library:Connection(header.InputBegan, function(input)
        if state.hudDragEnabled and input.UserInputType == Enum.UserInputType.MouseButton1 then dragging, start, origin, dragStart = true, input.Position, frame.AbsolutePosition, os.clock() end
    end, title .. " drag start")
    Library:Connection(UserInputService.InputChanged, function(input)
        if dragging and state.hudDragEnabled and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - start
            local x, y = math.max(0, math.floor(origin.X + delta.X)), math.max(0, math.floor(origin.Y + delta.Y))
            if onMove(x, y) ~= false then frame.Position = UDim2.fromOffset(x, y) end
        end
    end, title .. " drag")
    Library:Connection(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if dragging and state.hudDragEnabled and state.hudSnap and os.clock() - dragStart >= 0.75 and Workspace.CurrentCamera then
                local size, position, viewport = frame.AbsoluteSize, frame.AbsolutePosition, Workspace.CurrentCamera.ViewportSize
                local x, y = state.snapHudPosition(position.X, position.Y, size.X, size.Y, viewport.X, viewport.Y, 12)
                if onMove(x, y) ~= false then frame.Position = UDim2.fromOffset(x, y) end
            end
            dragging = false
        end
    end, title .. " drag end")
    return frame, header, text, scroll
end
-- Backtrack's session-data panel adapted to the existing shared HUD. Values
-- are replicated lifetime statistics, not newly measured session-only kills.
;(function()
    local ok, err = pcall(function()
        local session = {enabled = false, fields = {"K/D", "Kills", "Deaths"}, x = 20, y = 70, last = -math.huge}
        state.sessionData = session
        local section = Misc:Section({Name = "Session data", Side = "Right", Fill = false})
        session.panel, session.header, session.text = createHudPanel("Session data", session.x, session.y, function(x, y) session.x, session.y = x, y end)
        session.panel.Size = UDim2.fromOffset(220, 155)
        function session.timeText(value)
            if type(value) ~= "number" or value ~= value or value < 0 or value >= math.huge then return "--" end
            local seconds = math.floor(value * 60) % 86400
            return string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)
        end
        function session.update(now)
            session.panel.Visible = session.enabled
            if not session.enabled or now - session.last < 1 then return end
            session.last = now
            session.panel.Position = UDim2.fromOffset(session.x, session.y)
            local selected = {}; for _, value in ipairs(session.fields or {}) do selected[value] = true end
            local values = {}
            if selected["Player count"] then values["Player count"] = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers) end
            if selected["Server time"] or selected.Weather then
                local weather = Lighting:FindFirstChild("WeatherStatus")
                local minutes = weather and weather:FindFirstChild("MinutesAfterMidnight")
                values["Server time"] = minutes and minutes:IsA("NumberValue") and session.timeText(minutes.Value) or "--"
                local value = weather and weather:GetAttribute("Weather")
                values.Weather = (type(value) == "string" and value ~= "") and value or "--"
            end
            if selected["K/D"] or selected.Kills or selected.Deaths then
                local data = ReplicatedStorage:FindFirstChild("Players")
                data = data and data:FindFirstChild(Client.Name)
                local status = data and data:FindFirstChild("Status")
                local journey = status and status:FindFirstChild("Journey")
                local statistics = journey and journey:FindFirstChild("Statistics")
                local function number(key)
                    local value = statistics and tonumber(statistics:GetAttribute(key))
                    if value and value == value and value >= 0 and value <= 1000000000 then return math.floor(value) end
                end
                local kills, deaths = number("K_PVP"), number("D_PVP")
                values.Kills, values.Deaths = kills and tostring(kills) or "--", deaths and tostring(deaths) or "--"
                values["K/D"] = kills and deaths and string.format("%.2f", kills / math.max(1, deaths)) or "--"
            end
            local lines = {}
            for _, name in ipairs({"Player count", "Server time", "Weather", "K/D", "Kills", "Deaths"}) do
                if selected[name] then table.insert(lines, name .. ": " .. (values[name] or "--")) end
            end
            session.text.Text = #lines > 0 and table.concat(lines, "\n") or "No fields selected"
        end
        section:Toggle({Name = "Show session data", Flag = "session_data", Callback = function(v) session.enabled = v; session.last = -math.huge; session.update(os.clock()) end})
        section:MultiBox({Name = "Session data fields", Flag = "session_fields", Content = {"Player count", "Server time", "Weather", "K/D", "Kills", "Deaths"}, Default = {"K/D", "Kills", "Deaths"}, Callback = function(v) session.fields = v; session.last = -math.huge end})
        section:Label({Message = "Kills and deaths are replicated lifetime totals, not session-only."})
        Library:Connection(RunService.Heartbeat, function() if session.enabled then session.update(os.clock()) end end, "session data HUD")
    end)
    if not ok then
        local session = state.sessionData
        if session and session.panel then pcall(function() session.panel:Destroy() end) end
        state.sessionData = nil
        warn("[OV-X] Session data setup: " .. tostring(err))
    end
end)()
-- Backtrack's look indicator uses a horizontal dot product; this is an
-- observation of replicated facing, not proof that someone is aiming at you.
do
    local look = {enabled = false, threshold = 85, x = 50, y = 200, textColor = Color3.fromRGB(255, 98, 127), outlineColor = Color3.new(0, 0, 0), last = 0}
    state.lookIndicator = look
    local section = Visuals:Section({Name = "Look indicator", Side = "Right", Fill = true})
    look.panel, look.header, look.text = createHudPanel("Players facing you", look.x, look.y, function(x, y) look.x, look.y = x, y end)
    look.panel.Size = UDim2.fromOffset(290, 145)
    pcall(function()
        look.panel.BackgroundTransparency = 1
        local inner = look.header.Parent
        inner.BackgroundTransparency = 1; inner.BorderSizePixel = 0
        local accent = inner:FindFirstChild("PanelAccent"); if accent then accent.Visible = false end
        local logo = look.header:FindFirstChild("OVXLogo"); if logo then logo.Visible = false end
        look.header.Text = ""; look.header.Size = UDim2.new(1, -12, 1, -8)
        look.text.Parent.Position = UDim2.fromOffset(6, 4)
        look.text.Parent.Size = UDim2.new(1, -12, 1, -8)
        look.text.Parent.ScrollBarThickness = 0
    end)
    look.text.TextStrokeTransparency = 0
    function look.measure(localPos, otherPos, facing)
        local difference = localPos - otherPos
        local distance = difference.Magnitude
        if distance < 1 or distance > 2000 then return nil end
        local horizontal = Vector3.new(difference.X, 0, difference.Z)
        local direction = Vector3.new(facing.X, 0, facing.Z)
        if horizontal.Magnitude < 0.001 or direction.Magnitude < 0.001 then return nil end
        local percentage = math.clamp(direction.Unit:Dot(horizontal.Unit) * 100, 0, 100)
        if percentage < look.threshold then return nil end
        return percentage, distance * 0.333
    end
    function look.update()
        look.panel.Visible = look.enabled
        if not look.enabled then return end
        look.panel.Position = UDim2.fromOffset(look.x, look.y)
        look.text.TextColor3, look.text.TextStrokeColor3 = look.textColor, look.outlineColor
        local char = Client.Character
        local localHead = char and char:FindFirstChild("Head")
        local rows = {}
        if localHead and localHead:IsA("BasePart") then
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= Client then
                    local character = player.Character
                    local head = character and character:FindFirstChild("Head")
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    if head and head:IsA("BasePart") and root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
                        local percent, distance = look.measure(localHead.Position, head.Position, root.CFrame.LookVector)
                        if percent then table.insert(rows, {name = player.Name, percent = percent, distance = distance}) end
                    end
                end
            end
        end
        table.sort(rows, function(a, b) return a.percent > b.percent end)
        local lines = {}
        for _, row in ipairs(rows) do table.insert(lines, string.format("[%dm] %s facing you [%d%%]", math.floor(row.distance + 0.5), row.name, math.floor(row.percent + 0.5))) end
        look.text.Text = #lines > 0 and table.concat(lines, "\n") or "No players currently facing you"
    end
    section:Toggle({Name = "Show look indicator", Flag = "look_indicator", Callback = function(v) look.enabled = v; look.update() end})
    section:Slider({Name = "Facing threshold", Flag = "look_threshold", Min = 75, Max = 100, Default = 85, Ending = "%", Callback = function(v) look.threshold = v end})
    section:Label({Message = "Text color"}):ColorPicker({Flag = "look_text_color", Default = look.textColor, Callback = function(v) look.textColor = v end})
    section:Label({Message = "Text outline"}):ColorPicker({Flag = "look_outline_color", Default = look.outlineColor, Callback = function(v) look.outlineColor = v end})
    section:Label({Message = "Based on replicated facing, not aim confirmation"})
    Library:Connection(RunService.Heartbeat, function()
        if not look.enabled or os.clock() - look.last < 0.2 then return end
        look.last = os.clock(); look.update()
    end, "look direction indicator")
end

local inventoryPanel, inventoryHeader, inventoryText, inventoryScroll = createHudPanel("Inventory", state.inventoryX, state.inventoryY, function(x, y) if state.inventoryDrag == false then return false end; state.inventoryX, state.inventoryY = x, y end)
-- Optional Pin.Reta appearance controls retain the Gamesense theme by default.
do
    local appearance = {custom = false, background = Color3.fromRGB(27, 27, 27), border = Color3.fromRGB(55, 55, 55), accent = Library.Theme.Default.Accent, glow = Library.Theme.Default.Accent, intensity = 0}
    state.inventoryAppearance = appearance
    local inner, accent = inventoryHeader.Parent, inventoryHeader.Parent:FindFirstChild("PanelAccent")
    local glow = Instance.new("UIStroke")
    glow.Color, glow.Transparency, glow.Thickness, glow.Parent = appearance.glow, 1, 1, inventoryPanel
    function appearance.apply()
        inner.BackgroundColor3 = appearance.custom and appearance.background or Color3.fromRGB(27, 27, 27)
        inner.BorderColor3 = appearance.custom and appearance.border or Color3.fromRGB(55, 55, 55)
        if accent then accent.BackgroundColor3 = appearance.custom and appearance.accent or Library.Theme.Default.Accent end
        glow.Color = appearance.glow
        glow.Thickness = math.max(1, appearance.intensity)
        glow.Transparency = appearance.intensity > 0 and 0.55 or 1
    end
    inventorySection:Toggle({Name = "Allow inventory dragging", Flag = "inventory_drag", Default = true, Callback = function(v) state.inventoryDrag = v end})
    inventorySection:Toggle({Name = "Custom inventory colors", Flag = "inventory_custom_colors", Callback = function(v) appearance.custom = v; appearance.apply() end})
    for _, spec in ipairs({{"Background", "background"}, {"Border", "border"}, {"Accent", "accent"}, {"Glow", "glow"}}) do
        local label, key = spec[1], spec[2]
        inventorySection:Label({Message = "Inventory " .. label .. " color"}):ColorPicker({Flag = "inventory_color_" .. key, Default = appearance[key], Callback = function(v) appearance[key] = v; appearance.apply() end})
    end
    inventorySection:Slider({Name = "Inventory glow intensity", Flag = "inventory_glow", Min = 0, Max = 10, Decimal = 0.1, Default = 0, Callback = function(v) appearance.intensity = v; appearance.apply() end})
end

state.inventoryScaleObject = Instance.new("UIScale")
state.inventoryScaleObject.Scale, state.inventoryScaleObject.Parent = state.inventoryScale, inventoryPanel
state.inventoryColumns, state.inventoryRows = 6, 4
inventorySection:Slider({Name = "Icons per row", Flag = "inventory_columns", Min = 2, Max = 8, Default = 6, Callback = function(v) state.inventoryColumns = v end})
inventorySection:Slider({Name = "Maximum icon rows", Flag = "inventory_rows", Min = 1, Max = 6, Default = 4, Callback = function(v) state.inventoryRows = v end})
local inventoryLayout = Instance.new("UIGridLayout")
inventoryLayout.SortOrder, inventoryLayout.CellSize, inventoryLayout.CellPadding, inventoryLayout.Parent = Enum.SortOrder.LayoutOrder, UDim2.fromOffset(40, 40), UDim2.fromOffset(3, 3), inventoryScroll
inventoryScroll.AutomaticCanvasSize, inventoryScroll.ScrollingEnabled, inventoryScroll.ScrollBarThickness = Enum.AutomaticSize.None, true, 4
inventoryScroll.ScrollingDirection = Enum.ScrollingDirection.Y
inventoryScroll.Size = UDim2.new(1, -12, 1, -58)
inventoryHeader.TextTruncate = Enum.TextTruncate.AtEnd
local inventoryHint = Instance.new("TextLabel")
inventoryHint.Name, inventoryHint.BackgroundTransparency = "InventoryItemHint", 1
inventoryHint.Position, inventoryHint.Size = UDim2.new(0, 8, 1, -20), UDim2.new(1, -16, 0, 16)
inventoryHint.Text, inventoryHint.TextSize, inventoryHint.FontFace = "Hover an item for its name", 12, Library.UI.NewFont
inventoryHint.TextColor3, inventoryHint.TextXAlignment, inventoryHint.TextTruncate = Color3.fromRGB(185, 185, 185), Enum.TextXAlignment.Left, Enum.TextTruncate.AtEnd
inventoryHint.ZIndex, inventoryHint.Parent = 103, inventoryScroll.Parent
inventoryText.Parent = inventoryScroll.Parent
inventoryText.Position = UDim2.fromOffset(8, 31)
local inventoryRows = {}
local function renderInventoryRows(items, message)
    inventoryText.Visible, inventoryText.LayoutOrder = #items == 0, 0
    inventoryText.Text = message or ""
    local shown = 0
    for _, item in ipairs(items) do
        if item.role ~= "section" then
        shown += 1
        local index = shown
        local row = inventoryRows[index]
        if not row then
            local frame = Instance.new("Frame")
            frame.Size, frame.BackgroundColor3, frame.BorderColor3 = UDim2.fromOffset(40, 40), Color3.fromRGB(35, 35, 35), Color3.fromRGB(55, 55, 55)
            frame.ZIndex, frame.Parent = 103, inventoryScroll
            local icon = Instance.new("ImageLabel")
            icon.Size, icon.Position, icon.BackgroundTransparency = UDim2.fromOffset(32, 32), UDim2.fromOffset(3, 3), 1
            icon.ScaleType, icon.ZIndex, icon.Parent = Enum.ScaleType.Fit, 104, frame
            local label = Instance.new("TextLabel")
            label.Position, label.Size, label.BackgroundTransparency = UDim2.fromOffset(2, 2), UDim2.new(1, -4, 1, -4), 1
            label.FontFace, label.TextSize, label.TextColor3 = Library.UI.NewFont, 13, Color3.fromRGB(220, 220, 220)
            label.TextXAlignment, label.TextWrapped, label.TextScaled, label.ZIndex, label.Parent = Enum.TextXAlignment.Center, true, true, 104, frame
            label.RichText = true
            local textLimit = Instance.new("UITextSizeConstraint")
            textLimit.MinTextSize, textLimit.MaxTextSize, textLimit.Parent = 8, 12, label
            local amount = Instance.new("TextLabel")
            amount.Size, amount.Position, amount.BackgroundTransparency = UDim2.new(1, -4, 0, 14), UDim2.new(0, 2, 1, -15), 1
            amount.TextXAlignment, amount.TextSize, amount.FontFace = Enum.TextXAlignment.Right, 12, Library.UI.NewFont
            amount.TextColor3, amount.TextStrokeTransparency, amount.ZIndex, amount.Parent = Color3.new(1, 1, 1), 0, 105, frame
            row = {frame = frame, icon = icon, label = label, amount = amount}
            Library:Connection(frame.MouseEnter, function() inventoryHint.Text = row.hint or "" end, "inventory item hover")
            Library:Connection(frame.MouseLeave, function() inventoryHint.Text = "Hover an item for its name" end, "inventory item hover end")
            inventoryRows[index] = row
        end
        row.frame.LayoutOrder, row.frame.Visible = index, true
        local colors = state.inventoryFilters
        row.icon.Image = item.icon or ""
        row.label.Visible = row.icon.Image == "" or not row.icon.IsLoaded
        row.label.Text = colors.renderText(item)
        row.hint = item.text or item.displayName or ""
        local amount = item.totalAmount or item.amount or 1
        row.amount.Text, row.amount.Visible = amount > 1 and ("x" .. tostring(amount)) or "", amount > 1 and not row.label.Visible
        row.label.TextColor3 = item.role == "section" and colors.sectionColor or (item.role == "attachment" and colors.attachmentColor or colors.itemColor)
        end
    end
    for index = shown + 1, #inventoryRows do inventoryRows[index].frame.Visible = false end
    local gridRows = math.ceil(shown / math.max(1, state.inventoryColumns))
    local padding = 3 * state.inventorySpacing
    local canvasHeight = gridRows > 0 and gridRows * 40 + (gridRows - 1) * padding or 0
    inventoryScroll.CanvasSize = UDim2.fromOffset(0, canvasHeight)
    -- CanvasPosition and CanvasSize are unscaled offsets; AbsoluteSize is
    -- screen-scaled when the inventory UIScale is not one.
    local visibleHeight = state.inventoryRows * (40 + padding)
    local maxY = math.max(0, canvasHeight - visibleHeight)
    if inventoryScroll.CanvasPosition.Y > maxY then inventoryScroll.CanvasPosition = Vector2.new(0, maxY) end
end

-- Pin.Reta targets the current aim target, falling back to the closest
-- on-screen player. Explicit player/corpse selection stays available.
local function nearestInventoryCharacter(camera, wantCorpse)
    local best, distance = nil, math.huge
    local function consider(character)
        local head = character and character:FindFirstChild("Head")
        if not head or not head:IsA("BasePart") then return end
        local point, visible = camera:WorldToViewportPoint(head.Position)
        if not visible or point.Z <= 0 then return end
        local d = (Vector2.new(point.X, point.Y) - camera.ViewportSize / 2).Magnitude
        if d < distance then best, distance = character, d end
    end
    if wantCorpse then
        local dropped = Workspace:FindFirstChild("DroppedItems")
        if dropped then for _, corpse in ipairs(dropped:GetChildren()) do
            if corpse:FindFirstChildOfClass("Humanoid") then consider(corpse) end
        end end
    else
        for _, player in ipairs(Players:GetPlayers()) do if player ~= Client then consider(player.Character) end end
    end
    return best
end
local lastInventoryUpdate, lastInventoryCharacter = 0, nil
Library:Connection(RunService.Heartbeat, function()
    inventoryPanel.Visible = state.inventory
    if not state.inventory or os.clock() - lastInventoryUpdate < (state.performance and state.performance.interval("inventory", state.inventoryDelay) or state.inventoryDelay) then return end
    lastInventoryUpdate = os.clock()
    inventoryPanel.Position = UDim2.fromOffset(state.inventoryX, state.inventoryY)
    state.inventoryScaleObject.Scale = state.inventoryScale
    inventoryLayout.CellPadding = UDim2.fromOffset(3 * state.inventorySpacing, 3 * state.inventorySpacing)
    inventoryLayout.FillDirectionMaxCells = state.inventoryColumns
    inventoryPanel.Size = UDim2.fromOffset(16 + state.inventoryColumns * (40 + 3 * state.inventorySpacing), 60 + state.inventoryRows * (40 + 3 * state.inventorySpacing))
    local camera = Workspace.CurrentCamera
    if not camera then inventoryHeader.Text = "Inventory"; renderInventoryRows({}, "Waiting for camera"); return end
    local character, player
    if state.inventoryTarget == "Selected player" then
        player = Players:FindFirstChild(playerList:Get() or "")
        character = player and player.Character
    elseif state.inventoryTarget == "Nearest corpse" then
        character = nearestInventoryCharacter(camera, true)
    else
        local target = targeting.currentTarget
        character = target and target.Parent
        player = character and Players:GetPlayerFromCharacter(character)
        if not player then character = nearestInventoryCharacter(camera, false); player = character and Players:GetPlayerFromCharacter(character) end
    end
    if character ~= lastInventoryCharacter then
        lastInventoryCharacter = character
        inventoryScroll.CanvasPosition = Vector2.new(0, 0)
        inventoryHint.Text = "Hover an item for its name"
    end
    if not character and not player then
        inventoryHeader.Text = "Inventory"
        renderInventoryRows({}, state.inventoryTarget == "Selected player" and "Select a player in the Players list." or "No target in view.")
        return
    end
    local replicatedPlayers = ReplicatedStorage:FindFirstChild("Players")
    local data = player and replicatedPlayers and replicatedPlayers:FindFirstChild(player.Name)
    local replicated = data and data:FindFirstChild("Inventory")
    local live = character and character:FindFirstChild("Inventory")
    local inventory = (live and #live:GetChildren() > 0 and live) or replicated or live
    local itemList = ReplicatedStorage:FindFirstChild("ItemsList")
    local items, value = {}, 0
    local function collect(item, depth, showItem, category)
        local name = item.Name
        local ref = itemList and itemList:FindFirstChild(name)
        if not ref and item:IsA("ObjectValue") and item.Value then
            local alternative = item.Value.Name
            local match = itemList and itemList:FindFirstChild(alternative)
            if match then name, ref = alternative, match end
        end
        local amount = tonumber(item:GetAttribute("Amount")) or 1
        local properties = ref and ref:FindFirstChild("ItemProperties")
        local iconObject = properties and properties:FindFirstChild("ItemIcon")
        local icon
        if iconObject then pcall(function()
            if iconObject:IsA("ImageLabel") or iconObject:IsA("ImageButton") then icon = iconObject.Image
            elseif iconObject:IsA("StringValue") then icon = iconObject.Value end
        end) end
        local filter = state.inventoryFilters
        local title = filter.displayName(name, properties)
        local nested, attachments = item:FindFirstChild("Inventory"), item:FindFirstChild("Attachments")
        if showItem then
            table.insert(items, {text = string.rep("  ", depth) .. title .. (amount > 1 and (" x" .. tostring(amount)) or ""), icon = icon, category = category, role = "item", rawName = name, displayName = title, depth = depth, amount = amount, scope = item.Parent, stackable = not nested and not attachments})
        end
        if showItem and filter.attachments then filter.appendAttachments(items, attachments, depth + 1, category, itemList) end
        if state.inventoryValue then
            local price = properties and tonumber(properties:GetAttribute("Price")) or 0
            local kind = properties and properties:GetAttribute("ItemType")
            if name == "Rubles" then value += amount
            elseif kind == "Ammo" then value += price * amount * 0.7
            elseif kind == "Extra" or kind == "Barter" then value += price * 0.4
            elseif kind == "Clothing" then value += price * 0.35
            elseif kind == "Medical" then value += price * 0.75
            else value += price end
        end
        if state.inventoryFull and depth < 32 then
            if nested then for _, child in ipairs(state.inventoryFilters.children(nested)) do collect(child, showItem and depth + 1 or depth, state.inventoryFilters.includes("Containers"), "Containers") end end
        end
    end
    if inventory then
        for _, item in ipairs(state.inventoryFilters.children(inventory)) do
            local category = state.inventoryFilters.category(item)
            collect(item, 0, state.inventoryFilters.includes(category), category)
        end
    elseif character then
        for _, item in ipairs(state.inventoryFilters.children(character)) do if item:IsA("Tool") then collect(item, 0, state.inventoryFilters.includes("Hotbar"), "Hotbar") end end
    end
    local title = player and player.Name or character.Name .. " corpse"
    if state.inventoryValue then title ..= " | est. " .. math.floor(value) end
    inventoryHeader.Text = "Inventory | " .. title
    renderInventoryRows(state.inventoryFilters.groupRows(state.inventoryFilters.stackRows(items)), inventory and "Inventory empty or sections hidden" or "Inventory not replicated")
end, "inventory viewer")

-- Search only data the game already replicates. Multiple comma-separated item
-- names are supported; this is not an authoritative server inventory query.
local finder = {enabled = false, query = "", selected = {}, x = 20, y = 60, delay = 1, last = 0}
local finderPanel, finderHeader, finderText = createHudPanel("Item finder", finder.x, finder.y, function(x, y) finder.x, finder.y = x, y end)
-- Walk item containers and attachments only, rather than matching arbitrary
-- metadata descendants. A bounded traversal avoids stalls in large inventories.
function finder.matches(inventory, queries, selected)
    local matches, seen, visited = {}, {}, 0
    local function walk(folder, depth)
        if not folder or depth > 8 or visited >= 1000 then return end
        for _, item in ipairs(folder:GetChildren()) do
            visited += 1
            if visited > 1000 then break end
            local name = item.Name
            if item:IsA("ObjectValue") and item.Value then name = item.Value.Name end
            local lowered = name:lower()
            local matched = selected[lowered] == true
            if not matched then for _, term in ipairs(queries) do if lowered:find(term, 1, true) then matched = true; break end end end
            if matched and not seen[lowered] then seen[lowered] = true; table.insert(matches, name) end
            walk(item:FindFirstChild("Inventory"), depth + 1)
            walk(item:FindFirstChild("Attachments"), depth + 1)
        end
    end
    walk(inventory, 0)
    table.sort(matches)
    return matches
end
-- Pin.Reta/Tomboy expose finder glow and allow hiding an empty panel.
do
    local effect = {enabled = false, size = 5, color = Color3.fromRGB(120, 110, 180)}
    local stroke = Instance.new("UIStroke")
    stroke.Color, stroke.Transparency, stroke.Thickness, stroke.Parent = effect.color, 1, effect.size, finderPanel
    function effect.update()
        stroke.Transparency, stroke.Thickness, stroke.Color = effect.enabled and 0.45 or 1, effect.size, effect.color
    end
    inventorySection:Toggle({Name = "Finder panel glow", Flag = "finder_glow", Callback = function(v) effect.enabled = v; effect.update() end})
    inventorySection:Slider({Name = "Finder glow size", Flag = "finder_glow_size", Min = 1, Max = 15, Default = 5, Callback = function(v) effect.size = v; effect.update() end})
    inventorySection:Label({Message = "Finder glow color"}):ColorPicker({Flag = "finder_glow_color", Default = effect.color, Callback = function(v) effect.color = v; effect.update() end})
    inventorySection:Toggle({Name = "Hide finder without matches", Flag = "finder_hide_empty", Callback = function(v) finder.hideEmpty = v; finder.last = 0 end})
    inventorySection:Slider({Name = "Finder scan interval", Flag = "finder_interval", Min = 0.25, Max = 5, Decimal = 0.25, Default = 1, Callback = function(v) finder.delay = v end})
end
inventorySection:Toggle({Name = "Replicated item finder", Flag = "finder_enabled", Callback = function(v) finder.enabled = v; finderPanel.Visible = v end})
inventorySection:TextBox({Name = "Item names (comma-separated)", Flag = "finder_query", Default = "", Max = 256, Placeholder = "e.g. Medkit, Scope", Callback = function(v) finder.query = v end})
-- Populate incrementally from the game's own item definitions to avoid a
-- large synchronous UI construction spike. Text search remains available.
;(function()
    local activeLibrary = Library
    local picker = inventorySection:MultiBox({Name = "Items to find", Flag = "finder_items", Content = {}, Default = {}, Dynamic = true, Callback = function(v) finder.selected = v end})
    local loading = false
    local function refresh()
        if loading then return end
        loading = true
        task.spawn(function()
            local ok, err = pcall(function()
                local list = ReplicatedStorage:FindFirstChild("ItemsList")
                if not list then warn("[Overtonight] ItemsList not replicated yet; refresh items later"); return end
                local entries = list:GetChildren()
                table.sort(entries, function(a, b) return a.Name:lower() < b.Name:lower() end)
                for index, item in ipairs(entries) do
                    if getgenv().Library ~= activeLibrary or not activeLibrary.UI.ScreenGUI or not activeLibrary.UI.ScreenGUI.Parent then return end
                    local props = item:FindFirstChild("ItemProperties")
                    if item.Name ~= "Lighter" and (not props or props:GetAttribute("ItemType") ~= "Melee") then picker:AddValue(item.Name) end
                    if index % 20 == 0 then task.wait() end
                end
            end)
            loading = false
            if not ok then warn("[Overtonight] Item list: " .. tostring(err)) end
        end)
    end
    inventorySection:Button({Name = "Refresh finder item list", Callback = refresh})
    refresh()
end)()
inventorySection:Slider({Name = "Finder X", Flag = "finder_x", Min = 0, Max = 3000, Default = 20, Callback = function(v) finder.x = v end})
inventorySection:Slider({Name = "Finder Y", Flag = "finder_y", Min = 0, Max = 2000, Default = 60, Callback = function(v) finder.y = v end})
Library:Connection(RunService.Heartbeat, function()
    if not finder.enabled or not finderText or os.clock() - finder.last < (state.performance and state.performance.interval("finder", finder.delay) or finder.delay) then return end
    finder.last = os.clock()
    local queries = {}
    for term in finder.query:lower():gmatch("[^,]+") do
        term = term:match("^%s*(.-)%s*$")
        if term ~= "" then table.insert(queries, term) end
    end
    local selected = {}
    for _, name in ipairs(finder.selected) do selected[name:lower()] = true end
    local rows = {}
    local dataPlayers = ReplicatedStorage:FindFirstChild("Players")
    if dataPlayers and (#queries > 0 or next(selected)) then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= Client then
                local data = dataPlayers:FindFirstChild(player.Name)
                local inv = data and data:FindFirstChild("Inventory")
                local matches = finder.matches(inv, queries, selected)
                if #matches > 0 then table.insert(rows, player.Name .. ": " .. table.concat(matches, ", ")) end
                if #rows >= 30 then break end
            end
        end
    end
    table.sort(rows)
    finderHeader.Text = "Item finder | replicated only"
    finderText.Text = #queries == 0 and not next(selected) and "Select items or enter item names" or (#rows == 0 and "No matches" or table.concat(rows, "\n"))
    finderPanel.Position, finderPanel.Visible = UDim2.fromOffset(finder.x, finder.y), not finder.hideEmpty or #rows > 0
end, "replicated inventory finder")

local style = Settings:Section({Name = "Style", Fill = true})
-- Backtrack-style optional menu-only blur and tween customization.
do
    local appearance = {blurEnabled = false, blurSize = 20, blur = nil}
    state.menuAppearance = appearance
    function appearance.update()
        if appearance.blurEnabled and not Library.UI.Faded then
            if not appearance.blur then
                local ok, effect = pcall(Instance.new, "BlurEffect")
                if not ok then return end
                effect.Name, effect.Size, effect.Parent = "OvertonightMenuBlur", appearance.blurSize, Lighting
                appearance.blur = effect
            end
            appearance.blur.Size = appearance.blurSize
            appearance.blur.Enabled = true
        elseif appearance.blur then appearance.blur.Enabled = false end
    end
    function appearance.clear()
        if appearance.blur then pcall(function() appearance.blur:Destroy() end); appearance.blur = nil end
        Library.UI.TweenStyle, Library.UI.TweenDirection = nil, nil
    end
    style:Toggle({Name = "Blur while menu open", Flag = "menu_blur", Callback = function(v) appearance.blurEnabled = v; appearance.update() end})
    style:Slider({Name = "Menu blur size", Flag = "menu_blur_size", Min = 0, Max = 56, Default = 20, Callback = function(v) appearance.blurSize = v; appearance.update() end})
    style:Dropdown({Name = "Menu tween style", Flag = "menu_tween_style", Content = {"Original", "Linear", "Quad", "Sine", "Circular", "Exponential"}, Default = "Original", Callback = function(v) Library.UI.TweenStyle = v ~= "Original" and Enum.EasingStyle[v] or nil end})
    style:Dropdown({Name = "Menu tween direction", Flag = "menu_tween_direction", Content = {"Original", "In", "Out", "InOut"}, Default = "Original", Callback = function(v) Library.UI.TweenDirection = v ~= "Original" and Enum.EasingDirection[v] or nil end})
    Library:Connection(RunService.RenderStepped, appearance.update, "menu blur")
end
-- Backtrack's pointer-design switch; the native cursor remains visible when off.
style:Toggle({Name = "Custom menu cursor", Flag = "menu_custom_cursor", Default = true, Callback = function(v) Library.OVXCustomCursor = v end})
style:Label({Message = "Menu key"}):Keybind({Default = Enum.KeyCode.Insert, UseMode = false, Callback = function(key) Library.UI.CloseBind = key end})
style:Label({Message = "Accent"}):ColorPicker({Flag = "theme_accent", Default = Library.Theme.Default.Accent, Callback = function(color) Library:UpdateColor("Accent", color) end})
style:Slider({Name = "Animation speed", Flag = "animation_speed", Min = 1, Max = 150, Default = 100, Callback = function(v) Library.UI.TweenSpeed = 0.8 - (v - 1) * 0.7 / 149 end})
style:Toggle({Name = "Allow HUD dragging", Flag = "hud_drag_enabled", Default = true, Callback = function(v) state.hudDragEnabled = v end})
style:Toggle({Name = "Snap HUD panels on release", Flag = "hud_snap", Callback = function(v) state.hudSnap = v end})
style:Toggle({Name = "Watermark", Flag = "watermark", Default = true, Callback = function(v) state.watermark = v; if Library.ToggleWatermark then Library:ToggleWatermark(v) end end})
style:TextBox({Name = "Watermark text", Flag = "watermark_text", Default = "Overtonight", Placeholder = "Enter watermark text", Callback = function(v) state.watermarkText = v end})
style:MultiBox({Name = "Watermark fields", Flag = "watermark_fields", Content = {"FPS", "Ping", "UID", "Game", "Date", "Time", "Version"}, Default = {"FPS", "Ping", "UID", "Game", "Date", "Time", "Version"}, Callback = function(v) state.watermarkFields = v end})
-- Source-inspired explicit server utilities: actions are button-driven only.
;(function()
    state.serverUtilities = {confirmUntil = 0}
    function state.serverUtilities.notify(message, flashing)
        pcall(function() Library:Notify({Message = message, Delay = 5, Flashing = flashing or false}) end)
    end
    function state.serverUtilities.copy(value, label)
        if type(setclipboard) ~= "function" then state.serverUtilities.notify("Clipboard unavailable in this executor", true); return false end
        local ok = pcall(setclipboard, value)
        state.serverUtilities.notify(ok and (label .. " copied") or ("Could not copy " .. label), not ok)
        return ok
    end
    function state.serverUtilities.joinScript()
        return "game:GetService(\"TeleportService\"):TeleportToPlaceInstance(" .. tostring(game.PlaceId) .. ", " .. string.format("%q", game.JobId) .. ", game:GetService(\"Players\").LocalPlayer)"
    end
    function state.serverUtilities.rejoin()
        if game.JobId == "" then state.serverUtilities.notify("This server has no joinable JobId", true); return end
        local now = os.clock()
        if now >= state.serverUtilities.confirmUntil then
            state.serverUtilities.confirmUntil = now + 5
            state.serverUtilities.notify("Press Rejoin again within 5 seconds to confirm")
            return
        end
        state.serverUtilities.confirmUntil = 0
        local ok, err = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Client) end)
        if not ok then state.serverUtilities.notify("Rejoin request failed: " .. tostring(err), true) end
    end
    style:Button({Name = "Copy JobId", Callback = function() state.serverUtilities.copy(game.JobId, "JobId") end})
    style:Button({Name = "Copy PlaceId", Callback = function() state.serverUtilities.copy(tostring(game.PlaceId), "PlaceId") end})
    style:Button({Name = "Copy join script", Callback = function() state.serverUtilities.copy(state.serverUtilities.joinScript(), "Join script") end})
    style:Button({Name = "Rejoin server (confirm twice)", Callback = state.serverUtilities.rejoin})
end)()
style:Button({Name = "Unload", Callback = function() Library:Unload() end})

if Library then Library.OVXStage = "interface organization" end
-- Backtrack provides configurable binds for individual features. Keep these
-- opt-in and drive the existing toggle callbacks rather than bypassing them.
;(function()
    local section = Settings:Section({Name = "Feature hotkeys", Side = "Right", Fill = true})
    section = state.organizeSection(Settings, section, {
        {name = "Combat hotkeys", side = "Right", patterns = {"feature_key_aim_", "feature_key_mode_aim_", "feature_key_silent_", "feature_key_mode_silent_", "feature_key_gun_", "feature_key_mode_gun_", "feature_key_auto_shoot", "feature_key_mode_auto_shoot", "feature_key_trigger", "feature_key_mode_trigger", "feature_key_instant_hit", "feature_key_mode_instant_hit", "feature_key_resolve", "feature_key_mode_resolve", "feature_key_lift", "feature_key_mode_lift", "feature_key_bullet", "feature_key_mode_bullet"}},
        {name = "Movement hotkeys", side = "Right", patterns = {"feature_key_fly", "feature_key_mode_fly", "feature_key_move_", "feature_key_mode_move_", "feature_key_bunnyhop", "feature_key_mode_bunnyhop", "feature_key_walk_water", "feature_key_mode_walk_water", "feature_key_no_fall", "feature_key_mode_no_fall", "feature_key_freecam", "feature_key_mode_freecam", "feature_key_third_person", "feature_key_mode_third_person", "feature_key_pickup", "feature_key_mode_pickup", "feature_key_transform_", "feature_key_mode_transform_", "feature_key_aa_", "feature_key_mode_aa_", "feature_key_fake_lag", "feature_key_mode_fake_lag"}},
    })
    local binds = {entries = {}, held = {}, pressed = {}, showPanel = false, activeOnly = false, hideEmpty = false, x = 20, y = 300, lastUpdate = 0}
    state.featureHotkeys = binds
    local choices = {"None", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z", "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12"}
    local actions = {
        {"Camera aim", "aim_enabled"}, {"Silent aim", "silent_aim"}, {"Auto shoot", "auto_shoot"}, {"Triggerbot", "triggerbot"},
        {"Manipulation", "aim_manipulation"}, {"Anti-aim", "aa_enabled"}, {"Fake lag", "fake_lag"},
        {"Position spoofer", "transform_position"}, {"Rotation spoofer", "transform_rotation"}, {"Speed", "move_speed"},
        {"Fly", "fly"}, {"Third person", "third_person"}, {"Free camera", "freecam"}, {"Player ESP", "esp"},
        {"NPC ESP", "npc_esp"}, {"Corpse ESP", "corpse_esp"}, {"Crosshair", "crosshair"}, {"Target info", "target_info"},
        {"Inventory viewer", "inventory_view"}, {"Bullet tracer", "bullet_tracer"},
        {"Wallbang", "aim_wallbang"}, {"Target line", "target_line"},
        {"Resolve position", "resolve_desync"}, {"Lift hitboxes", "lift_hitboxes"}, {"Instant hit", "instant_hit"}, {"Double tap", "gun_double_tap"},
        {"No recoil", "gun_no_recoil"}, {"No spread", "gun_no_spread"}, {"Rapid fire", "gun_rapid"}, {"Instant equip", "gun_instant_equip"},
        {"Bunnyhop", "bunnyhop"}, {"Jump height", "move_jump_height"}, {"Gravity", "move_gravity"}, {"Max slope", "move_slope"}, {"Walk on water", "walk_water"}, {"No fall damage", "no_fall"}, {"Pickup aura", "pickup_aura"},
        {"World ESP", "world_esp_master"}, {"Dropped item ESP", "world_esp_item"}, {"Vehicle ESP", "world_esp_vehicle"},
        {"Exit ESP", "world_esp_exit"}, {"Helicopter ESP", "world_esp_heli"}, {"Item finder", "finder_enabled"},
        {"Module auto shoot", "module_autoshoot"}, {"Packet auto shoot", "packet_autoshoot"}, {"TP kill", "tpkill"},
        {"Long jump", "long_jump"}, {"Multi use", "multi_use"}, {"Underground resolver", "ug_resolver"},
        {"Sky peek", "sky_peek"}, {"Target peek", "target_peek"}, {"Custom pitch", "custom_pitch"},
        {"Custom animation", "custom_animation"}, {"Viewmodel offset", "vm_enabled"}, {"Viewmodel highlight", "vm_highlight"},
        {"Self chams", "self_chams"}, {"Interface removals", "ui_removals_enabled"}, {"Hit sound", "hitsound_enabled"},
        {"Gun sound", "gunsound_enabled"}, {"Hit logs", "hitlogs"}, {"Hitmarker", "hitmarker"}, {"Hit stars", "hit_stars"},
        {"Confirmed hit impact", "hit_impact"}, {"Predicted shot impact", "shot_impact"}, {"Packet shot tracer", "packet_tracer"},
        {"Target status", "target_status"}, {"Zoom", "zoom"}, {"Override FOV", "fov_enabled"},
    }
    function binds.release(key)
        local held = binds.held[key]
        if not held then return end
        binds.held[key] = nil
        local flag = Library.Flags[held.flag]
        if held.changed and flag and flag.Get and flag.Set then
            pcall(function() if flag:Get() == true then flag:Set(false) end end)
        end
    end
    function binds.releaseAll()
        local keys = {}; for key in pairs(binds.held) do table.insert(keys, key) end
        for _, key in ipairs(keys) do binds.release(key) end
    end
    binds.mouseAliases = {MouseButton1 = "MB1", MouseButton2 = "MB2", MouseButton3 = "MB3", MouseButton4 = "MB4", MouseButton5 = "MB5", XButton1 = "MB4", XButton2 = "MB5", Button4 = "MB4", Button5 = "MB5"}
    function binds.inputKey(input)
        local name = input.KeyCode and input.KeyCode.Name
        if name and binds.mouseAliases[name] then return binds.mouseAliases[name] end
        if input.UserInputType == Enum.UserInputType.Keyboard then
            return input.KeyCode
        end
        local kind = input.UserInputType
        local name = type(kind) == "string" and kind or (kind and kind.Name)
        return binds.mouseAliases[name]
    end
    function binds.ensureAlways(entry)
        if entry.mode ~= "Always on" or entry.alwaysFailed then return end
        local flag = Library.Flags[entry.flag]
        if not flag or not flag.Get or not flag.Set then return end
        local ok, current = pcall(function() return flag:Get() end)
        if not ok or type(current) ~= "boolean" then return end
        if not current then
            local changed = pcall(function() flag:Set(true) end)
            local checked, result = pcall(function() return flag:Get() end)
            if not changed or not checked or result ~= true then entry.alwaysFailed = true end
        end
    end
    function binds.rebuildIndex()
        local index = {}
        for _, entry in ipairs(binds.entries) do
            if entry.key ~= "None" and not index[entry.key] then index[entry.key] = entry end
        end
        binds.keyIndex, binds.indexDirty = index, false
    end
    function binds.begin(input, processed)
        -- Keyboard binds also work with the menu open; mouse binds do not
        -- fire while interacting with the menu. Never fire while typing/capturing.
        if UserInputService:GetFocusedTextBox() or binds.capturing then return end
        if not Library.UI.Faded and input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local key = binds.inputKey(input)
        if not key or key == Library.UI.CloseBind or binds.pressed[key] then return end
        if binds.indexDirty or not binds.keyIndex then binds.rebuildIndex() end
        local name = type(key) == "string" and key or key.Name
        local entry = name and binds.keyIndex[name]
        if not entry or entry.mode == "Always on" then return end
        binds.pressed[key] = true
        local flag = Library.Flags[entry.flag]
        if not flag or not flag.Get or not flag.Set then return end
        local ok, current = pcall(function() return flag:Get() end)
        if not ok or type(current) ~= "boolean" then return end
        if entry.mode == "Hold" then
            binds.held[key] = {flag = entry.flag, changed = not current}
            if not current then pcall(function() flag:Set(true) end) end
        else pcall(function() flag:Set(not current) end) end
    end
    if Library.NewUI then
    for _, spec in ipairs(actions) do
        local entry = {label = spec[1], flag = spec[2], key = "None", mode = "Toggle"}
        table.insert(binds.entries, entry)
        section:Dropdown({Name = spec[1] .. " key", Flag = "feature_key_" .. entry.flag, Content = choices, Default = "None", Callback = function(v) binds.releaseAll(); entry.key = v; binds.indexDirty = true end})
        section:Dropdown({Name = spec[1] .. " key mode", Flag = "feature_key_mode_" .. entry.flag, Content = {"Toggle", "Hold", "Always on"}, Default = "Toggle", Callback = function(v) binds.releaseAll(); entry.mode, entry.alwaysFailed = v, false; binds.ensureAlways(entry) end})
    end
    else
        binds.byFlag = {}
        local popup = Library:CreateObject("Frame", {
            Name = "FeatureModePopup", Size = UDim2.fromOffset(100, 60), Visible = false,
            BorderSizePixel = 1, BorderColor3 = Color3.fromRGB(105, 61, 141),
            BackgroundColor3 = Color3.fromRGB(25, 19, 35), ZIndex = 10000, Parent = Library.UI.ScreenGUI,
        }, true)
        binds.popup = popup
        function binds.closePopup() popup.Visible = false; binds.popupEntry = nil end
        function binds.openPopup(entry, button)
            if binds.popupEntry == entry and popup.Visible then binds.closePopup(); return end
            binds.popupEntry = entry
            local viewport = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize
            local x, y = button.AbsolutePosition.X, button.AbsolutePosition.Y + button.AbsoluteSize.Y
            if viewport then x = math.clamp(x, 0, math.max(0, viewport.X - 100)); y = math.clamp(y, 0, math.max(0, viewport.Y - 60)) end
            popup.Position, popup.Visible = UDim2.fromOffset(x, y), true
        end
        for index, mode in ipairs({"Always on", "Hold", "Toggle"}) do
            local option = Library:CreateObject("TextButton", {
                Text = mode, Position = UDim2.fromOffset(0, (index - 1) * 20), Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(225, 215, 235),
                TextSize = 12, Font = Enum.Font.Code, ZIndex = 10001, Parent = popup,
            }, true)
            Library:Connection(option.MouseButton1Click, function()
                local entry = binds.popupEntry
                if entry then Library.Flags["feature_key_mode_" .. entry.flag]:Set(mode) end
                binds.closePopup()
            end, "feature key mode selection")
        end
        function binds.register(label, flag)
            if binds.byFlag[flag] then return end
            local control = Library.Flags[flag]
            if not control or not control.AttachFeatureBinding then return end
            local entry = {label = label, flag = flag, key = "None", mode = "Toggle"}
            binds.byFlag[flag] = entry; table.insert(binds.entries, entry)
            Library.Flags["feature_key_" .. flag] = {
                Get = function() return entry.key end,
                Set = function(_, value)
                    if type(value) ~= "string" then return end
                    if value ~= "None" and not binds.mouseAliases[value] and not value:match("^MB[1-5]$") then
                        local ok, key = pcall(function() return Enum.KeyCode[value] end)
                        if not ok or not key or value == "Unknown" then return end
                    end
                    value = binds.mouseAliases[value] or value
                    binds.releaseAll(); entry.key = value; binds.indexDirty = true
                    if entry.refresh then entry.refresh() end
                end,
            }
            Library.Flags["feature_key_mode_" .. flag] = {
                Get = function() return entry.mode end,
                Set = function(_, value)
                    if value ~= "Toggle" and value ~= "Hold" and value ~= "Always on" then return end
                    binds.releaseAll(); entry.mode, entry.alwaysFailed = value, false; binds.ensureAlways(entry)
                end,
            }
            control:AttachFeatureBinding(entry, binds)
        end
        for _, spec in ipairs(actions) do binds.register(spec[1], spec[2]) end
        Library:Connection(UserInputService.InputBegan, function(input)
            local entry = binds.capturing
            if not entry then return end
            local key = binds.inputKey(input)
            if not key then return end
            local name = type(key) == "string" and key or key.Name
            if name == "Escape" then name = "None" end
            if name == Library.UI.CloseBind.Name then name = "None" end
            binds.pressed[key] = true -- capture cannot also activate the new binding
            binds.capturing = nil
            Library.Flags["feature_key_" .. entry.flag]:Set(name)
            entry.refresh()
        end, "feature key capture input")
    end
    -- Pin.Reta's keybind list, restyled using the shared draggable HUD.
    local panel, header, text = createHudPanel("Feature hotkeys", binds.x, binds.y, function(x, y) binds.x, binds.y = x, y end)
    binds.panel = panel
    function binds.panelText()
        local lines = {}
        for _, entry in ipairs(binds.entries) do
            if entry.key ~= "None" or entry.mode == "Always on" then
                local flag, active = Library.Flags[entry.flag], false
                if flag and flag.Get then local ok, value = pcall(function() return flag:Get() end); active = ok and value == true end
                if not binds.activeOnly or active then
                    table.insert(lines, string.format("[%s] %s (%s) — %s", entry.key ~= "None" and entry.key or "always", entry.label, entry.mode, active and "on" or "off"))
                end
            end
        end
        return lines
    end
    function binds.updatePanel(now)
        if not binds.showPanel then panel.Visible = false; return end
        if now - binds.lastUpdate < 0.2 then return end
        binds.lastUpdate = now
        local lines = binds.panelText()
        panel.Position, panel.Visible = UDim2.fromOffset(binds.x, binds.y), not binds.hideEmpty or #lines > 0
        header.Text = "Feature hotkeys"
        text.Text = #lines > 0 and table.concat(lines, "\n") or "No matching hotkeys"
    end
    section:Toggle({Name = "Show feature hotkey HUD", Flag = "feature_hotkeys_hud", Callback = function(v) binds.showPanel = v; binds.lastUpdate = 0; if not v then panel.Visible = false end end})
    section:Toggle({Name = "Only show active hotkeys", Flag = "feature_hotkeys_active_only", Callback = function(v) binds.activeOnly = v; binds.lastUpdate = 0 end})
    section:Toggle({Name = "Hide empty hotkey HUD", Flag = "feature_hotkeys_hide_empty", Callback = function(v) binds.hideEmpty = v; binds.lastUpdate = 0 end})
    section:Label({Message = "Click a toggle key to bind; right-click for mode; Escape clears. Duplicate keys use the first action."})
    Library:Connection(UserInputService.InputBegan, binds.begin, "feature hotkeys")
    Library:Connection(UserInputService.InputEnded, function(input) local key = binds.inputKey(input); if key then binds.pressed[key] = nil; binds.release(key) end end, "feature hotkey release")
    Library:Connection(UserInputService.WindowFocusReleased, function() table.clear(binds.pressed); binds.releaseAll() end, "feature hotkey focus release")
    Library:Connection(RunService.Heartbeat, function()
        if UserInputService:GetFocusedTextBox() then binds.releaseAll() end
        if Library.UI.Faded and binds.closePopup then
            binds.closePopup()
            if binds.capturing then local entry = binds.capturing; binds.capturing = nil; entry.refresh() end
        end
        local now = os.clock()
        if now - (binds.lastAlways or 0) >= 0.5 then
            binds.lastAlways = now
            for _, entry in ipairs(binds.entries) do binds.ensureAlways(entry) end
        end
        binds.updatePanel(now)
    end, "feature hotkey menu release and HUD")
end)()

-- Explicit ownership for ESP appearance rows. Keep the original controls and
-- flags; only their presentation/order changes. No extra hotkeys are created.
;(function()
    if Library.NewUI then return end
    local changed, created, ordered = {}, {}, {}
    local ok, err = pcall(function()
    local componentOwners = {
        name = "esp_names", secondaryName = "esp_both_names", distance = "esp_distance",
        weapon = "esp_weapon", health = "esp_health", skeleton = "esp_skeleton",
        box = "esp_boxes", boxFill = "esp_box_fill", boxOutline = "esp_box_outline",
        chamsFill = "esp_chams", chamsOutline = "esp_chams",
        healthTop = "esp_health_bar", healthBottom = "esp_health_bar",
        flagKd = "esp_flagKd", flagVisible = "esp_flagVisible",
        flagDesync = "esp_flagDesync", flagTransparent = "esp_flagTransparent",
    }
    local explicit = {
        esp_box_alpha = "esp_boxes", esp_fill_alpha = "esp_box_fill",
        esp_health_thickness = "esp_health_bar", esp_health_damaged = "esp_health",
        esp_real_name = "esp_names", esp_desync_threshold = "esp_flagDesync",
        esp_box_gradient = "esp_boxes", esp_box_glow = "esp_boxes",
        esp_fill_gradient = "esp_box_fill", esp_high_kd_color = "esp_high_kd",
        esp_distance_unit = "esp_distance", esp_distance_suffix = "esp_distance",
        esp_health_position = "esp_health", esp_weapon_icon_pixelated = "esp_weapon_icon",
        esp_gradient_espBoxGradientTop = "esp_boxes", esp_gradient_espBoxGradientBottom = "esp_boxes",
        esp_gradient_espFillGradientTop = "esp_box_fill", esp_gradient_espFillGradientBottom = "esp_box_fill",
        npc_component_name = "npc_style_names", npc_component_secondaryName = "npc_style_names",
        npc_component_distance = "npc_style_distance", npc_component_weapon = "npc_style_weapon",
        npc_component_health = "npc_style_health", npc_component_box = "npc_style_espBox",
        npc_component_boxFill = "npc_style_espBoxFill", npc_component_skeleton = "npc_style_espSkeleton",
        npc_component_chamsFill = "npc_style_espChams", npc_component_chamsOutline = "npc_style_espChams",
        npc_opacity_name = "npc_style_names", npc_opacity_secondaryName = "npc_style_names",
        npc_opacity_distance = "npc_style_distance", npc_opacity_weapon = "npc_style_weapon",
        npc_opacity_health = "npc_style_health", npc_opacity_box = "npc_style_espBox",
        npc_opacity_boxFill = "npc_style_espBoxFill", npc_opacity_skeleton = "npc_style_espSkeleton",
    }
    local prefixes = {"esp_component_", "esp_opacity_", "esp_font_", "esp_text_outline_", "esp_outline_color_", "esp_outline_visible_color_", "esp_flag_outline_", "esp_flag_outline_color_"}
    local function ownerFor(flag)
        if explicit[flag] then return explicit[flag] end
        if flag:sub(1, 25) == "esp_box_gradient_opacity_" then return "esp_boxes" end
        if flag:sub(1, 26) == "esp_fill_gradient_opacity_" then return "esp_box_fill" end
        if flag:sub(1, 10) == "esp_chams_" then return "esp_chams" end
        if flag:sub(1, 16) == "esp_weapon_icon_" then return "esp_weapon_icon" end
        if flag:sub(1, 13) == "esp_box_glow_" then return "esp_boxes" end
        if flag:sub(1, 11) == "esp_health_" and flag ~= "esp_health_bar" then return "esp_health_bar" end
        -- Prefer longer prefixes so flag outline colors are not mistaken for toggles.
        for i = #prefixes, 1, -1 do
            local prefix = prefixes[i]
            if flag:sub(1, #prefix) == prefix then
                local owner = componentOwners[flag:sub(#prefix + 1)]
                if owner then return owner end
            end
        end
    end
    local controls = Library.OVXControls or {}
    local owners = {}
    for index, control in ipairs(controls) do
        local row = control.OVXRow
        local info = row and Library.OVXSections and Library.OVXSections[row.Parent]
        if info and (info.name == "Player ESP" or info.name == "NPC ESP") then
            table.insert(ordered, {row = row, order = row.LayoutOrder})
            row.LayoutOrder = index * 1000
            if type(control.OVXFlag) == "string" then owners[control.OVXFlag] = control end
        end
    end
    for _, child in ipairs(controls) do
        local flag = child.OVXFlag
        local ownerFlag = type(flag) == "string" and ownerFor(flag)
        local owner = ownerFlag and owners[ownerFlag]
        if owner and owner ~= child and owner.AttachFeatureOptions and owner.OVXRow and child.OVXRow
            and owner.OVXRow.Parent == child.OVXRow.Parent and child.SetVisible and not child.Hiding then
            if not owner.OVXGroup then
                table.insert(created, owner)
                owner:AttachFeatureOptions(#owner.ColorPickers * 22, state.featureHotkeys)
                owner.OVXGroup = {open = false, children = {}}
            end
            local group = owner.OVXGroup
            child.OVXOwner, child.OVXExplicitOwner = ownerFlag, true
            table.insert(changed, child)
            table.insert(group.children, child)
            child.OVXRow.LayoutOrder = owner.OVXRow.LayoutOrder + #group.children
            child:SetVisible(false)
        end
    end
    end)
    if not ok then
        Library.OVXEspGroupingFailed = true
        -- An optional layout failure must not prevent ESP/gameplay startup.
        for _, child in ipairs(changed) do
            child.OVXOwner, child.OVXExplicitOwner = nil, nil
            pcall(function() child:SetVisible(true) end)
        end
        for _, owner in ipairs(created) do
            if owner.OVXGear then pcall(function() owner.OVXGear:Destroy() end) end
            owner.OVXGear, owner.OVXGroup, owner.OVXSetGroupOpen = nil, nil, nil
        end
        for _, item in ipairs(ordered) do pcall(function() item.row.LayoutOrder = item.order end) end
        warn("[OV-X] ESP appearance grouping failed; showing normal controls: " .. tostring(err))
    end
end)()

-- Install the core organization before optional config, search, or tooltip setup.
-- Group only controls with an explicit feature prefix and the same section.
-- Unmatched controls remain visible rather than being hidden under the wrong master.
;(function()
    if Library.NewUI or not state.featureHotkeys then return end
    local prefixes = {
        npc_esp = {"npc_", "esp_body_npc_", "esp_body_chams_npc", "esp_body_chams_glowNpc"}, esp = {"esp_"}, crosshair = {"crosshair_"}, aim_enabled = {"aim_"},
        target_info = {"target_info_", "target_health_"}, target_status = {"target_status_"},
        target_line = {"target_line_"}, inventory_view = {"inventory_"}, finder_enabled = {"finder_"},
        bullet_tracer = {"tracer_", "bullet_tracer_"}, packet_tracer = {"packet_tracer_"}, shot_impact = {"shot_impact_"},
        bunnyhop = {"bunnyhop_"}, move_jump_height = {"move_jump_value"}, move_gravity = {"move_gravity_"}, move_slope = {"move_slope_"}, gun_rapid = {"gun_delay"},
        transform_position = {"transform_x", "transform_y", "transform_z"}, transform_rotation = {"transform_pitch", "transform_yaw", "transform_roll", "transform_spin_"},
        freecam = {"freecam_"}, third_person = {"third_person_"}, fly = {"fly_"}, move_speed = {"move_speed_", "walk_speed"},
        aim_manipulation = {"manipulation_", "aim_manipulation_", "trigger_manipulation"}, silent_aim = {"silent_"}, fake_lag = {"fake_lag_"},
        aa_enabled = {"aa_"}, auto_shoot = {"auto_shoot_"}, triggerbot = {"triggerbot_"},
        module_autoshoot = {"module_"}, packet_autoshoot = {"packet_"}, tpkill = {"tpkill_"},
        gun_double_tap = {"gun_double_tap_"}, pickup_aura = {"pickup_aura_"},
        long_jump = {"long_jump_"}, multi_use = {"multi_use_"}, ug_resolver = {"ug_"},
        sky_peek = {"sky_peek_"}, target_peek = {"target_peek_"}, custom_pitch = {"custom_pitch_"},
        custom_animation = {"custom_animation_"}, vm_enabled = {"vm_x", "vm_y", "vm_z"},
        vm_highlight = {"vm_highlight_"}, self_chams = {"self_"}, ui_removals_enabled = {"ui_removals_"},
        hitsound_enabled = {"hitsound_"}, gunsound_enabled = {"gunsound_"}, hitlogs = {"hitlogs_"},
        hitmarker = {"hitmarker_", "hit_marker_"}, hit_stars = {"hit_stars_", "hit_vfx_"}, hit_impact = {"hit_impact_"},
        world_esp_master = {"world_esp_range"}, zoom = {"zoom_"}, fov_enabled = {"fov_"},
    }
    local worldStyles = {corpse_esp = "corpse", world_esp_item = "item", world_esp_vehicle = "vehicle", world_esp_exit = "exit", world_esp_heli = "heli"}
    local masters = state.featureHotkeys.byFlag
    for flag in pairs(masters) do
        local control = Library.Flags[flag]
        if control and control.OVXGear and not (flag == "esp" and Library.OVXEspGroupingFailed) then
            local group = {open = false, children = {}}
            control.OVXGroup = group
            local patterns = prefixes[flag] or {}
            for _, child in ipairs(Library.OVXControls or {}) do
                local childFlag = child.OVXFlag
                if child ~= control and child.OVXRow and control.OVXRow and child.OVXRow.Parent == control.OVXRow.Parent
                    and type(childFlag) == "string" and not masters[childFlag] and not child.OVXGroup
                    and not (flag == "esp" and child.ConfigType == "toggle") and child.SetVisible and not child.Hiding then
                    local matches = false
                    for _, prefix in ipairs(patterns) do
                        if childFlag:sub(1, #prefix) == prefix then matches = true; break end
                    end
                    local style = worldStyles[flag]
                    if style and childFlag:sub(1, 6) == "world_" and childFlag:sub(-#style - 1) == "_" .. style then matches = true end
                    local owner
                    if childFlag:match("^aim_manipulation_") or childFlag == "trigger_manipulation" or childFlag:match("^manipulation_") then owner = "aim_manipulation"
                    end
                    if matches and (not owner or owner == flag) and not child.OVXOwner then
                        child.OVXOwner = flag
                        table.insert(group.children, child)
                        child:SetVisible(false)
                    end
                end
            end
            if #group.children == 0 then control.OVXGear.TextTransparency = 0.65 end
        end
    end
end)()
-- Two-page sections reuse the original rows and flags. Gear expansion and
-- search respect the current page; switching pages never changes a feature.
;(function()
    if Library.NewUI then return end
    local pages = {
        ["Targeting (hold right mouse)"] = {"Aim", "Silent aim", "Trigger", "TP kill", "Auto shoot", "Visuals"},
        ["Player ESP"] = {"General", "Style"},
        ["Movement"] = {"Movement", "Jump"},
        ["Weapon settings"] = {"Weapons", "Springs"},
        ["Inventory viewer"] = {"Contents", "Appearance", "Finder"},
        ["World ESP"] = {"General", "Corpses", "Items", "Vehicles", "Exits", "Helicopters"},
        ["Audio and hit feedback"] = {"Hit audio", "Gun audio", "Feedback", "UI audio"},
        ["Crosshair and camera"] = {"Crosshair", "Motion"},
    }
    local function classify(section, flag)
        if section == "Targeting (hold right mouse)" then
            if flag:match("^target_") or flag:match("^tracer_") or flag:match("^bullet_tracer") or flag:match("^packet_tracer") or flag:match("^shot_impact") then return 6 end
            if flag:match("^silent_") or flag == "instant_hit" or flag == "aim_wallbang" or flag:match("^aim_manipulation") or flag:match("^manipulation_") or flag == "trigger_manipulation" then return 2 end
            if flag:match("^triggerbot") then return 3 end
            if flag:match("^tpkill") then return 4 end
            if flag:match("^auto_shoot") or flag:match("^module_") or flag:match("^packet_") then return 5 end
        elseif section == "Player ESP" then
            if flag == "esp" then return 0 end -- master is available on both pages
            if flag:match("^esp_box") or flag:match("^esp_fill") or flag:match("^esp_gradient") or flag:match("^esp_chams") or flag:match("^esp_health_") or flag:match("^esp_body_") or flag:match("^esp_material_chams") then return 2 end
        elseif section == "Movement" then
            if flag:match("^bunnyhop") or flag:match("^long_jump") or flag:match("^move_jump") then return 2 end
        elseif section == "Weapon settings" then
            if flag:match("^gun_spring") or flag == "gun_no_recoil" or flag == "gun_no_bob" or flag == "gun_no_obstruction" then return 2 end
        elseif section == "World ESP" then
            if flag == "world_esp_master" or flag == "world_esp_range" then return 0 end
            if flag == "corpse_esp" or flag:find("corpse", 1, true) then return 2 end
            if flag == "world_esp_item" or flag:match("_item$") then return 3 end
            if flag == "world_esp_vehicle" or flag:match("_vehicle$") then return 4 end
            if flag == "world_esp_exit" or flag:match("_exit$") then return 5 end
            if flag == "world_esp_heli" or flag:match("_heli$") then return 6 end
        elseif section == "Audio and hit feedback" then
            if flag:match("^ui_sound_") then return 4 end
            if flag:match("^gunsound_") or flag == "hitmarker_volume" then return 2 end
            if flag:match("^hitmarker") or flag:match("^hit_marker") or flag:match("^hitlogs") or flag:match("^hit_") then return 3 end
        elseif section == "Inventory viewer" then
            if flag:match("^finder_") then return 3 end
            if flag == "inventory_view" then return 0 end
            if flag:match("^inventory_color") or flag:match("^inventory_scale") or flag:match("^inventory_spacing") or flag:match("^inventory_[xy]$") or flag:match("^inventory_drag") or flag:match("^inventory_custom") or flag:match("^inventory_.*color") then return 2 end
        elseif section == "Crosshair and camera" then
            if flag == "crosshair" then return 0 end
            if flag:match("^crosshair_animate") or flag:match("^crosshair_pulse") or flag:match("^crosshair_rainbow") or flag:match("^crosshair_source_resize") or flag:match("^crosshair_pin_") or flag:match("^crosshair_speed") or flag:match("^crosshair_rotation") then return 2 end
        end
        return 1
    end
    function Library:OVXPageAllows(control)
        local page = control.OVXPageState
        return not control.OVXVersionHidden and (not page or control.OVXPage == 0 or control.OVXPage == page.selected)
    end
    for holder, info in pairs(Library.OVXSections or {}) do
        local names = pages[info.name]
        if names then
            local page = {selected = 1, controls = {}, buttons = {}}
            info.page = page
            local columns = math.min(3, #names)
            local bar = Library:CreateObject("Frame", {
                Name = "SectionPages", LayoutOrder = -100, Size = UDim2.new(1, 0, 0, 19 * math.ceil(#names / columns)),
                BackgroundColor3 = Color3.fromRGB(15, 15, 15), BorderColor3 = Color3.fromRGB(55, 55, 55), BorderSizePixel = 1, ZIndex = 4, Parent = holder,
            })
            for index, name in ipairs(names) do
                local button = Library:CreateObject("TextButton", {
                    Name = "SectionPage", Position = UDim2.new(((index - 1) % columns) / columns, 0, 0, math.floor((index - 1) / columns) * 19),
                    Size = UDim2.new(1 / columns, -1, 0, 19), BackgroundColor3 = Color3.fromRGB(20, 20, 20),
                    BorderSizePixel = 0, TextColor3 = Color3.fromRGB(195, 195, 195), AutoButtonColor = false,
                    Text = string.upper(name), TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Font = Enum.Font.Code, ZIndex = 5, Parent = bar,
                })
                page.buttons[index] = button
                Library:Connection(button.MouseButton1Click, function() if not Library.UI.Faded then info.selectPage(index) end end, "section page")
            end
            for _, control in ipairs(Library.OVXControls or {}) do
                if control.OVXRow and control.OVXRow.Parent == holder then
                    control.OVXPage = classify(info.name, type(control.OVXFlag) == "string" and control.OVXFlag or "")
                    if info.name == "Inventory viewer" and tostring(control.GetName and control:GetName() or control.OVXName or ""):lower():find("finder", 1, true) then control.OVXPage = 3 end
                    control.OVXPageState = page
                    table.insert(page.controls, control)
                end
            end
            for _, control in ipairs(page.controls) do
                if control.OVXExplicitOwner then
                    local owner = Library.Flags[control.OVXOwner]
                    if owner and owner.OVXPageState == page then control.OVXPage = owner.OVXPage end
                end
            end
            function info.selectPage(index)
                if not page.buttons[index] then return end
                page.selected = index
                for _, popup in ipairs(Library.Popups) do if popup.Open then popup:Toggle(true) end end
                for _, picker in pairs({Library.UI.CurrentSelectedColorPicker, Library.UI.CurrentSelectedColorPickerExtra}) do
                    if picker and picker.Parent and picker.Parent:IsDescendantOf(holder) and picker.ColorPicker then
                        pcall(function() picker.ColorPicker:RemoveFrame() end)
                    end
                end
                for _, control in ipairs(page.controls) do
                    local row = control.OVXRow
                    row.Visible = Library:OVXPageAllows(control) and not control.Hiding
                end
                for i, button in ipairs(page.buttons) do
                    button.BackgroundColor3 = i == index and Color3.fromRGB(51, 35, 65) or Color3.fromRGB(20, 20, 20)
                    button.TextColor3 = i == index and Color3.fromRGB(240, 225, 255) or Color3.fromRGB(195, 195, 195)
                    button.BorderSizePixel = i == index and 1 or 0
                    button.BorderColor3 = Color3.fromRGB(145, 82, 205)
                end
                holder.CanvasPosition = Vector2.new(0, 0)
            end
            info.selectPage(1)
        end
    end
end)()

-- Feature tiers share the integrated payload. Restricted controls cannot be
-- activated through the normal toggle, hotkey, or config paths.
;(function()
    local v3 = {"npc_opacity_", "npc_component_", "vm_highlight_multiplier_", "esp_box_gradient_opacity_", "esp_fill_gradient_opacity_", "hitmarker_world_multi", "ug_limit_", "target_health_number_", "target_info_dual_name", "esp_health_curve", "target_info_style_", "target_info_weapon_icons", "crosshair_pin_", "manipulation", "tpkill", "packet_", "module_", "wallbang", "instant_hit", "desync", "fake_lag", "aa_", "transform_", "skin", "chams", "finder_", "landmine", "multi_use", "tracer", "shot_impact", "hit_vfx", "hit_stars", "hit_impact"}
    local v2 = {"hud_drag_", "hud_snap", "ui_sound_", "menu_custom_cursor", "notify_", "session_", "silent_", "auto_shoot", "triggerbot", "target_", "corpse", "world_", "inventory_", "fly", "freecam", "third_person", "pickup_", "gun_", "hitsound", "gunsound", "hitmarker", "hitlogs", "crosshair", "npc_", "esp_"}
    -- V1 is a deliberately small but usable core. Exact flags prevent broad
    -- prefixes from hiding essential ESP controls or exposing advanced effects.
    local basic = {
        aim_enabled=true, aim_show_fov=true, aim_fov_color=true, aim_use_fov=true, aim_fov=true,
        aim_visibility=true, aim_dead_check=true, aim_target_players=true, aim_target_friendlies=true,
        aim_target_sorting=true, aim_distance_check=true, aim_npcs=true, aim_part=true, aim_smoothing=true, aim_max_distance=true,
        esp=true, esp_names=true, esp_distance=true, esp_health=true, esp_weapon=true, esp_outline=true,
        esp_boxes=true, esp_box_alpha=true, esp_box_outline=true, esp_health_bar=true, esp_health_thickness=true,
        esp_skeleton=true, esp_color=true, esp_size=true, esp_range=true,
        npc_esp=true, npc_separate=true, npc_style_names=true, npc_style_distance=true, npc_style_health=true,
        npc_style_weapon=true, npc_style_outline=true, npc_style_espbox=true, npc_style_espboxoutline=true,
        npc_style_esphealthbar=true, npc_style_espskeleton=true, npc_style_color=true,
        move_speed=true, walk_speed=true, bunnyhop=true, bunnyhop_power=true,
        crosshair=true, crosshair_color=true, crosshair_outline=true, crosshair_dot=true,
        crosshair_gap=true, crosshair_radius=true, crosshair_thickness=true,
        watermark=true, watermark_text=true, watermark_fields=true, theme_accent=true, animation_speed=true,
        hud_drag_enabled=true, ovx_version=true,
        silent_aim=true, silent_chance=true, aim_manipulation=true, aim_manipulation_distance=true, trigger_manipulation=true,
    }
    local function level(control)
        local flag = type(control.OVXFlag) == "string" and control.OVXFlag:lower() or ""
        local info = control.OVXRow and Library.OVXSections and Library.OVXSections[control.OVXRow.Parent]
        local section = info and info.name or ""
        if section == "Landmine utility" or section == "Inventory sorting" then return 3 end
        if section == "Vehicle utility" or section == "Traders (local only)" then return 2 end
        if flag == "" or basic[flag] or section == "Players" or section == "Configurations" or section == "Feature version" then return 1 end
        for _, word in ipairs(v3) do if flag:find(word, 1, true) then return 3 end end
        for _, word in ipairs(v2) do if flag:find(word, 1, true) then return 2 end end
        return 2 -- Unclassified controls remain in V2/V3, not the minimal core.
    end
    function Library:OVXSelectVersion(version)
        local selected = ({V1=1, V2=2, V3=3})[version] or 3
        self.OVXVersion = "V" .. selected
        if self.OVXApplyManipulationVersion then self.OVXApplyManipulationVersion(self.OVXVersion) end
        self.OVXRestrictedFlags = {}
        local masters = state.featureHotkeys and state.featureHotkeys.byFlag or {}
        for _, control in ipairs(self.OVXControls or {}) do
            local restricted = level(control) > selected
            control.OVXVersionHidden = restricted
            if restricted and type(control.OVXFlag) == "string" then self.OVXRestrictedFlags[control.OVXFlag] = true end
            if control.ConfigType == "toggle" then
                -- Preserve default-on display/check options needed by core features;
                -- masters and default-off feature switches are actively disabled.
                local gate = restricted and (not control.OVXDefault or masters[control.OVXFlag] ~= nil)
                control.OVXVersionRestricted = gate
                if gate and control.Get and control.Set and control:Get() then control:Set(false) end
            end
            if control.OVXRow then
                control.OVXRow.Visible = not restricted and not control.Hiding and (not self.OVXPageAllows or self:OVXPageAllows(control))
            end
        end
        if self.OVXVersionSelector and self.OVXVersionSelector.Set and self.OVXVersionSelector:Get() ~= self.OVXVersion then
            self.OVXVersionSelector:Set(self.OVXVersion)
        end
    end
end)()

-- Switch tiers without restarting; restricted toggles stay off when returning.
;(function()
    local ok, err = pcall(function()
    local section = Settings:Section({Name = "Feature version", Side = "Left", Fill = false})
    local selector = section:Dropdown({Name = "Active version", Flag = "ovx_version", Content = {"V1", "V2", "V3"}, Default = "V3", Callback = function(value)
        if Library.OVXVersion and Library.OVXVersion ~= value then Library:OVXSelectVersion(value) end
    end})
    Library.OVXVersionSelector = selector
    if Library.OVXVersion then selector:Set(Library.OVXVersion) end
    section:Label({Message = "Switching down turns off restricted features; switching up leaves them off until re-enabled."})
    end)
    if not ok then warn("[OV-X] Version selector setup: " .. tostring(err)) end
end)()

;(function()
local ok, err = pcall(function()
local config = Configs:Section({Name = "Configurations", Fill = true})
config:TextBox({Name = "New config name", Flag = "config_name", Default = "default", Placeholder = "Enter a config name"})
local selectedConfig
local configList = config:Dropdown({Name = "Saved configs", Flag = "config_selection", Content = {}, Default = "Select config", Callback = function(v) selectedConfig = v end})
local function validConfigName(name)
    if type(name) ~= "string" or not name:match("^[%w_%-]+$") or #name > 40 then
        error("Config name must contain only letters, numbers, underscores or hyphens")
    end
    return name
end
local function pathForConfig(name) return "gamesense/Configs/" .. validConfigName(name) .. ".cfg" end
local function refreshConfigs(selectName)
    if type(listfiles) ~= "function" then error("Executor does not support listfiles") end
    local names, seen = {}, {}
    for _, path in ipairs(listfiles("gamesense/Configs")) do
        local name = path:gsub("\\", "/"):match("([^/]+)%.cfg$")
        if name and #name <= 40 and name:match("^[%w_%-]+$") and not seen[name] then
            seen[name] = true; table.insert(names, name)
        end
    end
    table.sort(names, function(a,b) return a:lower() < b:lower() end)
    selectedConfig = nil
    configList:SetValues(names)
    if selectName and seen[selectName] then configList:Set(selectName) end
end
local function runConfig(action)
    local ok, err = pcall(action)
    if not ok then
        warn("[gamesense] config: " .. tostring(err))
        if Library.Notify then pcall(function() Library:Notify({Message = "Config error: " .. tostring(err), Delay = 6}) end) end
    end
end
config:Button({Name = "Refresh saved configs", Callback = function() runConfig(function() refreshConfigs(selectedConfig) end) end})
config:Button({Name = "Save as name above", Callback = function() runConfig(function()
    local name = validConfigName(Library.Flags.config_name:Get())
    writefile(pathForConfig(name), Library:GetConfig())
    refreshConfigs(name)
end) end})
config:Button({Name = "Load selected config", Callback = function() runConfig(function()
    if not selectedConfig then error("Select a saved config first") end
    local name = selectedConfig
    Library:LoadConfig(readfile(pathForConfig(name)))
    configList:Set(name)
    selectedConfig = name
end) end})
config:Button({Name = "Delete selected config", Callback = function() runConfig(function()
    if not selectedConfig then error("Select a saved config first") end
    local path = pathForConfig(selectedConfig)
    if isfile(path) then delfile(path) end
    refreshConfigs()
end) end})
runConfig(function() refreshConfigs() end)
end)
if not ok then warn("[OV-X] Config setup: " .. tostring(err)) end
end)()

-- Save and restore properties touched by Project Delta visual options.
state.viewmodelJoints = setmetatable({}, {__mode = "k"})
state.hiddenScreenEffects = setmetatable({}, {__mode = "k"})
function state.restoreVisualProperties()
    for joint, original in pairs(state.viewmodelJoints) do
        if joint.Parent then joint.C0 = original end
        state.viewmodelJoints[joint] = nil
    end
    for effect, original in pairs(state.hiddenScreenEffects) do
        if effect.Parent then effect.Visible = original end
        state.hiddenScreenEffects[effect] = nil
    end
end
if Library then Library.OVXStage = "interface finalization" end
Library:Init()
-- Explanations remain available on hover without occupying permanent rows.
;(function()
    if Library.NewUI then return end
    local descriptions = {
        ["Requests streaming for missing characters; may increase bandwidth and memory."] = "esp_force_stream",
        ["Tomboy CreateBullet path; silent aim needed for redirection. Hits unverified."] = "module_autoshoot",
        ["Paused while triggerbot, mouse auto shoot or packet auto shoot is enabled."] = "module_autoshoot",
        ["Sends real projectile remotes; server acceptance and damage are unverified."] = "packet_autoshoot",
        ["Paused while triggerbot or mouse auto shoot is enabled."] = "packet_autoshoot",
        ["Target stats depend on replicated data; unknown values are shown as --."] = "target_info",
        ["Wallbang requires silent aim; server dependent"] = "aim_wallbang",
        ["Manipulation requires silent aim"] = "aim_manipulation",
        ["Packet tracer shows the requested path, not confirmed damage."] = "packet_tracer",
        ["Predicted target point only; not a confirmed hit"] = "shot_impact",
        ["Requires silent aim and visible target; sends mouse input"] = "auto_shoot",
        ["Moves your character; may be rejected or unsafe"] = "target_peek",
        ["Icons require asset IDs; dropped items can use replicated item icons"] = "world_esp_item",
        ["Only replicated inventory is visible"] = "inventory_view",
        ["Tomboy R7 sets every AmmoTypes RecoilStrength to 1; server effect unknown."] = "ammo_recoil_override",
        ["Experimental; not a universal bypass"] = "aa_enabled",
        ["Game UpdateTilt only; server acceptance is unknown"] = "custom_pitch",
        ["Only plays the chosen track; game/asset permissions apply"] = "custom_animation",
        ["Duplicates local CreateBullet calls; server acceptance is unknown"] = "gun_double_tap",
        ["Multi use sends extra Consume requests; server acceptance varies"] = "multi_use",
        ["Based on replicated facing, not aim confirmation"] = "look_indicator",
        ["Separate NPC range overrides infinite range for NPCs only."] = "npc_range_enabled",
        ["Requires separate NPC settings; gradients and effects use their own colors."] = "npc_component_enabled",
        ["NPC opacity needs separate settings; gradients and effects keep shared opacity."] = "npc_opacity_enabled",
        ["Local appearance only; does not spoof server pitch"] = "visualize_pitch",
    }
    local tip = Library:CreateObject("TextLabel", {
        Name = "FeatureTooltip", BackgroundColor3 = Color3.fromRGB(30, 24, 41), BorderColor3 = Color3.fromRGB(125, 74, 168),
        Size = UDim2.fromOffset(260, 42), Visible = false, TextWrapped = true, TextColor3 = Color3.fromRGB(225, 215, 237),
        TextSize = 12, Font = Enum.Font.Code, ZIndex = 15000, Parent = Library.UI.ScreenGUI,
    }, true)
    local byTarget, recent, token = {}, {}, 0
    for _, control in ipairs(Library.OVXControls or {}) do
        local row = control.OVXRow
        if row and control.ConfigType == "toggle" then recent[row.Parent] = control end
        if row and control.OVXIsLabel and control.OVXFlag == nil and control.GetName and control.SetVisible then
            local message = control:GetName()
            local target = descriptions[message] and Library.Flags[descriptions[message]] or recent[row.Parent]
            if target and target.OVXRow then
                byTarget[target] = byTarget[target] and (byTarget[target] .. "\n" .. message) or message
                control:SetVisible(false)
            end
        end
    end
    for control, message in pairs(byTarget) do
        Library:Connection(control.OVXRow.MouseEnter, function()
            token += 1; local expected = token
            task.delay(0.6, function()
                if token ~= expected or Library.UI.Faded or not control.OVXRow.Visible then return end
                local mouse = UserInputService:GetMouseLocation()
                local camera = Workspace.CurrentCamera
                local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
                tip.Text = message
                tip.Size = UDim2.fromOffset(260, math.clamp(28 + math.floor(#message / 38) * 14, 42, 120))
                tip.Position = UDim2.fromOffset(math.clamp(mouse.X + 14, 0, math.max(0, viewport.X - 260)), math.clamp(mouse.Y + 18, 0, math.max(0, viewport.Y - tip.Size.Y.Offset)))
                tip.Visible = true
            end)
        end, "feature description hover")
        Library:Connection(control.OVXRow.MouseLeave, function() token += 1; tip.Visible = false end, "feature description leave")
    end
    Library:Connection(RunService.RenderStepped, function() if Library.UI.Faded and tip.Visible then tip.Visible = false; token += 1 end end, "feature description visibility")
end)()
do local intro = getgenv().__OvertonightIntro; if intro then intro.stage("Interface ready; connecting features...", 0.75) end end
state.originalUnload = Library.Unload
Library.Unload = function(self)
    local intro = getgenv().__OvertonightIntro
    if intro then intro.destroy() end
    if state.featureHotkeys then state.featureHotkeys.releaseAll() end
    if self.ESPPreview then self.ESPPreview:Destroy() end
    if self.OVXRestoreCursor then self.OVXRestoreCursor(); self.OVXRestoreCursor = nil end
    state.aaEnabled, state.fakeLag = false, false
    state.transformSpoof.position, state.transformSpoof.rotation = false, false
    if state.menuAppearance then state.menuAppearance.clear() end
    if state.performance then state.performance.enabled = false; state.performance.restoreCap(true) end
    if state.aspectRatio then state.aspectRatio.enabled = false; state.aspectRatio.restore() end
    stopDesync()
    restoreResolvedRoots()
    clearFakeLagGhosts()
    stopTpKill()
    tpBar:Destroy()
    releaseTrigger()
    if targeting.autoShoot then targeting.autoShoot.enabled = false; targeting.autoShoot.reset() end
    if bulletHook then bulletHook.enabled = false; bulletHook.doubleTap = false; bulletHook.target = nil; bulletHook.origin = nil; bulletHook.aimOriginMode = nil; bulletHook.onBullet = nil end
    if targeting.wallbang.manager then targeting.wallbang.manager.enabled = false; targeting.wallbang.manager.target = nil end
    manipulation.enabled, manipulation.origin = false, nil
    if instantHitHook then instantHitHook.enabled = false; instantHitHook.target = nil; instantHitHook.origin = nil; instantHitHook.onFire = nil end
    tracer.enabled, tracer.packetEnabled = false, false; clearTracers()
    if state.shotImpact then state.shotImpact.enabled = false; state.shotImpact.clear() end
    cleanupGunFrameworks()
    if state.ammoRecoil then state.ammoRecoil.enabled = false; state.ammoRecoil.clear() end
    if state.packetAuto then state.packetAuto.setEnabled(false) end
    if state.moduleAuto then state.moduleAuto.setEnabled(false) end
    if state.streamRequests then state.streamRequests.setEnabled(false) end
    instantEquip = false; restoreEquipTracks()
    if state.rapidKnife then state.rapidKnife.clear() end
    if noSpreadHook then noSpreadHook.enabled, noSpreadHook.blockADS, noSpreadHook.noSprint, noSpreadHook.sprinting = false, false, false, nil end
    springState.recoil, springState.bob = false, false
    cleanupSprings()
    if state.weaponSpring then state.weaponSpring.sway, state.weaponSpring.lean = false, false; state.weaponSpring.clear() end
    clearWaterPlatform()
    if state.hitSoundStyles then state.hitSoundStyles.clearPreview() end
    restoreHitSounds()
    restoreAudio()
    cleanupSkins()
    if hitLogHook then hitLogHook.enabled = false; hitLogHook.onProjectile = nil end
    clearFeedback()
    for _, line in ipairs(markerLines) do pcall(function() line:Remove() end) end
    for _, line in ipairs(markerOutline) do pcall(function() line:Remove() end) end
    restoreWalkSpeed()
    state.restoreVisualProperties()
    if state.playerMaterial then state.playerMaterial.enabled = false; state.playerMaterial.clear() end
    if state.selfChams then state.selfChams.enabled = false; state.selfChams.clear() end
    if state.pitchVisual then state.pitchVisual.restore() end
    restoreWorldSettings()
    if state.extraLighting then state.extraLighting.clear() end
    if state.terrainPalette then state.terrainPalette.clear() end
    restoreVmParts()
    if state.viewmodelHighlight then state.viewmodelHighlight.clear() end
    restoreMuzzle()
    restoreMuzzleTint()
    state.muzzleSnapshot.objects, state.muzzleSnapshot.camera = nil, nil
    if state.uiRemovals then state.uiRemovals.clear() end
    if state.whiz then state.whiz.clear() end
    if state.traders then state.traders.clearReveal(); state.traders.restore(state.traders.moved) end
    if state.inventorySorter then state.inventorySorter.generation += 1; state.inventorySorter.busy = false end
    if state.landmineUtility then state.landmineUtility.generation += 1 end
    if state.uazUtility then state.uazUtility.generation += 1 end
    stopFreecam()
    restoreThirdPerson()
    restoreUnderground()
    if state.peek then state.peek.stop() end
    if state.extraMovement then state.extraMovement.clear() end
    if state.waterPhysics then state.waterPhysics.restore() end
    if state.drownHook then state.drownHook.enabled, state.drownHook.remote = false, nil end
    if state.pitchHook then state.pitchHook.enabled, state.pitchHook.remote = false, nil end
    if state.customAnimation then state.customAnimation.enabled = false; state.customAnimation.clear() end
    if state.multiUse then state.multiUse.enabled = false; state.multiUse.generation += 1; state.multiUse.client, state.multiUse.storage = nil, nil end
    if freecamDistance then pcall(function() freecamDistance:Remove() end) end
    if state.botEsp then state.botEsp.clear() end
    for player in pairs(overlay) do removePlayer(player) end
    for model, object in pairs(worldOverlay) do pcall(function() object:Remove() end); worldOverlay[model] = nil end
    if state.worldEsp then for model in pairs(state.worldEsp.icons) do state.worldEsp.clearIcon(model) end end
    inventoryPanel:Destroy()
    finderPanel:Destroy()
    if state.sessionData and state.sessionData.panel then state.sessionData.panel:Destroy(); state.sessionData = nil end
    if state.lookIndicator then state.lookIndicator.panel:Destroy() end
    if targetCircle then pcall(function() targetCircle:Remove() end) end
    if targeting.fovStyle then targeting.fovStyle.clear() end
    if targetLine then pcall(function() targetLine:Remove() end) end
    if targeting.lineStyle then targeting.lineStyle.clear() end
    if statusBg then pcall(function() statusBg:Remove(); statusFill:Remove() end) end
    if targeting.textStatus then targeting.textStatus.clear() end
    for _, circle in ipairs(fovGlow) do pcall(function() circle:Remove() end) end
    targetInfo:Destroy()
    for _, object in pairs(crosshair) do pcall(function() object:Remove() end) end
    for _, object in pairs(outlineLines) do pcall(function() object:Remove() end) end
    if state.crosshairGradient then state.crosshairGradient.clear() end
    local camera = Workspace.CurrentCamera
    if camera and initialFov then camera.FieldOfView = initialFov end
    return state.originalUnload(self)
end
Library:Connection(UserInputService.InputBegan, function(input, processed)
    if processed or UserInputService:GetFocusedTextBox() then return end
    if input.KeyCode == state.zoomKey then
        Library.Flags.zoom:Set(not state.zoom)
    end
end, "zoom hotkey")
state.visualTimers = {lastUpdate = 0, lastWatermark = 0, lastWorld = 0, crosshairAngle = 0}
Library:Connection(RunService.RenderStepped, function(dt)
    local camera = Workspace.CurrentCamera
    if not camera then return end
    if state.zoom or state.fovEnabled then camera.FieldOfView = state.zoom and state.zoomSize or state.fov end
    local humanoid = Client.Character and Client.Character:FindFirstChildOfClass("Humanoid")
    if humanoid and state.speedEnabled then
        if originalWalkSpeeds[humanoid] == nil then originalWalkSpeeds[humanoid] = humanoid.WalkSpeed end
        humanoid.WalkSpeed = state.walkSpeed
    end
    local playerGui = Client:FindFirstChildOfClass("PlayerGui")
    local noInsetGui = playerGui and playerGui:FindFirstChild("NoInsetGui")
    local mainFrame = noInsetGui and noInsetGui:FindFirstChild("MainFrame")
    local screenEffects = mainFrame and mainFrame:FindFirstChild("ScreenEffects")
    if state.screenEffects and screenEffects and screenEffects:IsA("GuiObject") then
        if state.hiddenScreenEffects[screenEffects] == nil then state.hiddenScreenEffects[screenEffects] = screenEffects.Visible end
        screenEffects.Visible = false
    else
        for effect, original in pairs(state.hiddenScreenEffects) do
            if effect.Parent then effect.Visible = original end
            state.hiddenScreenEffects[effect] = nil
        end
    end
    local viewmodel = camera:FindFirstChild("ViewModel")
    local vmRoot = viewmodel and viewmodel:FindFirstChild("HumanoidRootPart")
    if state.viewmodelEnabled and vmRoot then
        for _, name in ipairs({"LeftUpperArm", "RightUpperArm", "ItemRoot", "Motor6D"}) do
            local joint = vmRoot:FindFirstChild(name)
            if joint and joint:IsA("Motor6D") then
                if not state.viewmodelJoints[joint] then state.viewmodelJoints[joint] = joint.C0 end
                joint.C0 = state.viewmodelJoints[joint] + Vector3.new(state.viewmodelX, state.viewmodelY, state.viewmodelZ)
            end
        end
    else
        for joint, original in pairs(state.viewmodelJoints) do
            if joint.Parent then joint.C0 = original end
            state.viewmodelJoints[joint] = nil
        end
    end
end, "camera and viewmodel visuals")
Library:Connection(RunService.RenderStepped, function(dt)
    local camera = Workspace.CurrentCamera
    if not camera then
        if state.crosshairGradient then state.crosshairGradient.hide() end
        for _, object in pairs(crosshair) do object.Visible = false end
        for _, object in pairs(outlineLines) do object.Visible = false end
        return
    end
    if drawingSupported and not state.crosshair then
        state.visualTimers.crosshairAngle = (state.visualTimers.crosshairAngle + math.rad(state.crosshairSpeed) * dt) % (2 * math.pi)
        if state.crosshairDrawActive then
            if state.crosshairGradient then state.crosshairGradient.hide() end
            for _, object in pairs(crosshair) do object.Visible = false end
            for _, object in pairs(outlineLines) do object.Visible = false end
            state.crosshairDrawActive = false
        end
        return
    end
    local center = camera.ViewportSize / 2
    if drawingSupported then
        state.crosshairDrawActive = true
        if state.crosshair then center = state.crosshairCenter(camera) end
        local r = state.radius * (state.crosshairPulse and (0.85 + 0.15 * math.sin(os.clock() * 3)) or 1)
        local g = state.crosshairDivideGap and r / math.max(state.gap, 1) or state.gap
        local phase = state.crosshairSourceResize and state.crosshairResizePhase(dt) or (math.sin(os.clock() * (state.crosshairAnimationSpeed or 1)) + 1) / 2
        if state.crosshairAnimateLength then r = r + ((state.crosshairLengthValue or 19) - r) * phase end
        if state.crosshairAnimateGap then g = g + ((state.crosshairGapValue or 36) - g) * phase end
        local crosshairColor = state.crosshairRainbow and Color3.fromHSV((os.clock() * 0.15) % 1, 1, 1) or state.crosshairColor
        state.visualTimers.crosshairAngle = (state.visualTimers.crosshairAngle + math.rad(state.crosshairSpeed) * dt) % (2 * math.pi)
        local angle = state.visualTimers.crosshairAngle + math.rad(state.crosshairRotation or 0)
        local pinAlpha
        if state.crosshairGeometry == "Pin.Reta" and state.crosshairPinTiming then
            angle, pinAlpha = state.pinCrosshairAdvance(dt)
            angle += math.rad(state.crosshairRotation or 0)
        end
        local sine, cosine = math.sin(angle), math.cos(angle)
        local directions = {Vector2.new(sine, -cosine), Vector2.new(-sine, cosine), Vector2.new(-cosine, -sine), Vector2.new(cosine, sine)}
        local inner, outer = g, g + r
        if state.crosshairGeometry == "Pin.Reta" then
            local pinAngle = state.crosshairPinTiming and state.crosshairPinAngle or state.visualTimers.crosshairAngle
            local resize = state.crosshairPinTiming and state.crosshairPinResize or (not state.crosshairPinTiming and state.crosshairPulse)
            inner, outer = state.pinCrosshairDistances(state.radius, state.gap, pinAngle, state.crosshairDivideGap, resize)
        end
        for i, direction in ipairs(directions) do
            local line = crosshair[i]
            line.Visible = state.crosshair and not state.crosshairGradient.enabled
            line.From = center + direction * inner
            line.To = center + direction * outer
            line.Color, line.Thickness = crosshairColor, state.thickness
            state.crosshairGradient.update(i, line.From, line.To, state.thickness, state.crosshair and state.crosshairGradient.enabled)
            local outline = outlineLines[i]
            outline.Visible = state.crosshair and state.crosshairOutline and not (state.crosshairGradient.enabled and state.crosshairGradient.renderer == "UIGradient")
            outline.Color, outline.Transparency = state.crosshairGradient.outline, state.crosshairGradient.outlineOpacity
            outline.From, outline.To, outline.Thickness = line.From, line.To, state.thickness + 2
        end
        crosshair.dot.Visible = state.crosshair and state.dot
        crosshair.dot.Position, crosshair.dot.Color = center, crosshairColor
        crosshair.label.Visible = state.crosshair and state.crosshairText
        crosshair.label.Position = center + Vector2.new(0, state.crosshairTextOffset + g + r)
        crosshair.label.Text, crosshair.label.Color, crosshair.label.Font = state.crosshairTextValue, state.crosshairTextSeparate and state.crosshairLabelColor or crosshairColor, state.crosshairFont or 2
        crosshair.logo.Visible = not not (state.crosshair and state.crosshairLogo)
        crosshair.logo.Position = center + Vector2.new(0, g + r + 5)
        crosshair.logo.Color, crosshair.logo.Font = state.crosshairLogoColor, state.crosshairFont or 2
        crosshair.logo.Transparency = pinAlpha or math.clamp(0.5 + math.sin(os.clock() * math.max(0.1, state.crosshairSpeed / 10)) * (0.5 + (state.crosshairLogoFade or 0)), 0, 1)
    end
end, "crosshair drawing")
Library:Connection(RunService.RenderStepped, function()
    local camera = Workspace.CurrentCamera
    if not camera or not drawingSupported then
        if state.boxChams then for _, shapes in pairs(playerShapes) do pcall(state.boxChams.clear, shapes) end end
        return
    end
    local now = os.clock()
    if now - state.visualTimers.lastUpdate >= (state.performance and state.performance.interval("esp", state.refresh) or state.refresh) then
        state.visualTimers.lastUpdate = now
        for player, objects in pairs(overlay) do
            local ok, err = pcall(function()
            local shapes = playerShapes[player]
            local isNpc = type(player) == "table" and player.isNpc == true
            local espEnabled = (isNpc and state.npcs) or (not isNpc and state.esp)
            if not espEnabled then
                for _, object in pairs(objects) do if object.Visible then object.Visible = false end end
                if shapes and not shapes.suspended then
                    for _, key in ipairs({"box", "boxFill", "boxOutline", "healthBar", "healthBack", "healthOutline", "weaponIcon"}) do
                        if shapes[key] then shapes[key].Visible = false end
                    end
                    for _, key in ipairs({"lines", "healthSegments", "boxGradient", "fillGradient", "boxGlow"}) do
                        for _, object in ipairs(shapes[key] or {}) do object.Visible = false end
                    end
                    for _, group in ipairs(shapes.healthGlow or {}) do for _, object in ipairs(group) do object.Visible = false end end
                    if shapes.chams then shapes.chams.Enabled = false end
                    if state.boxChams then state.boxChams.clear(shapes) end
                    shapes.suspended = true
                end
                return
            end
            if shapes then shapes.suspended = false end
            if not shapes then
                shapes = {box = drawing("Square", {Visible = false, Filled = false, Thickness = 1, ZIndex = 3}),
                    boxFill = drawing("Square", {Visible = false, Filled = true, ZIndex = 1}),
                    boxOutline = drawing("Square", {Visible = false, Filled = false, Thickness = 3, Color = Color3.new(0, 0, 0), ZIndex = 2}),
                    healthBar = drawing("Line", {Visible = false, ZIndex = 3}),
                    healthBack = drawing("Line", {Visible = false, Color = Color3.new(0, 0, 0), ZIndex = 2}), lines = {}}
                playerShapes[player] = shapes
            end
            local character = player.Character
            local root = character and (character:FindFirstChild("HumanoidRootPart") or (isNpc and (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso") or character.PrimaryPart)))
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local shown = false
            local cfg = isNpc and state.botEsp.separate and state.botEsp.settings or state
            local botColor = isNpc and state.botEsp.separate and state.botEsp.color or nil
            if espEnabled and root and humanoid and humanoid.Health > 0 then
                local position, visible = camera:WorldToViewportPoint(root.Position)
                local distance = (camera.CFrame.Position - root.Position).Magnitude
                local inRange = state.infiniteRange or distance <= state.maxDistance
                if isNpc and state.botEsp.rangeEnabled then inRange = distance <= (state.botEsp.range or 1000) end
                if visible and position.Z > 0 and inRange then
                    objects.name.Text = state.espRealName and player.Name or player.DisplayName
                    local highKdMarked = playerHighKd(player, now)
                    if highKdMarked then objects.name.Text = "[high K/D] " .. objects.name.Text end
                    objects.name.Visible = cfg.names
                    objects.secondaryName.Text = state.espRealName and player.DisplayName or player.Name
                    objects.secondaryName.Visible = not not (state.espBothNames and (not cfg.names or player.Name ~= player.DisplayName))
                    local weaponName = state.espWeaponName(character, player, isNpc)
                    local dataPlayers = ReplicatedStorage:FindFirstChild("Players")
                    local dataPlayer = not isNpc and dataPlayers and dataPlayers:FindFirstChild(player.Name)
                    local status = dataPlayer and dataPlayer:FindFirstChild("Status")
                    objects.weapon.Text, objects.weapon.Visible = weaponName or "", cfg.weapon and weaponName ~= nil
                    objects.distance.Text, objects.distance.Visible = state.formatEspDistance(distance), cfg.distance
                    objects.health.Text, objects.health.Visible = tostring(math.floor(humanoid.Health)), cfg.health and (not state.espHealthDamagedOnly or humanoid.Health < humanoid.MaxHealth)
                    if (state.espVisibleOutline or state.espStyles.flagVisible.enabled or (cfg.espChams and state.chamsEffects.split)) and (shapes.visibilityCharacter ~= character or now - (shapes.visibilityTime or 0) >= 0.25) then
                        local targetPart = character:FindFirstChild("Head") or root
                        local ok, visibleResult = pcall(visibleTarget, camera, character, targetPart)
                        shapes.visibilityCharacter, shapes.visibilityTime = character, now
                        shapes.isVisible = ok and visibleResult or false
                    end
                    local visibleOutline = state.espVisibleOutline and shapes.isVisible
                    local journey = status and status:FindFirstChild("Journey")
                    local stats = journey and journey:FindFirstChild("Statistics")
                    local kills = stats and tonumber(stats:GetAttribute("Kills") or stats:GetAttribute("K_PVP"))
                    local deaths = stats and tonumber(stats:GetAttribute("Deaths") or stats:GetAttribute("D_PVP"))
                    objects.flagKd.Visible = not not (state.espStyles.flagKd.enabled and kills ~= nil and deaths ~= nil)
                    if objects.flagKd.Visible then objects.flagKd.Text = string.format("%.2f K/D", kills / math.max(1, deaths)) end
                    objects.flagVisible.Visible = not not (state.espStyles.flagVisible.enabled and shapes.isVisible)
                    objects.flagVisible.Text = "Visible"
                    local uac = status and status:FindFirstChild("UAC")
                    local verified = uac and uac:GetAttribute("LastVerifiedPos")
                    local delta = typeof(verified) == "Vector3" and (root.Position - verified).Magnitude or nil
                    objects.flagDesync.Visible = not not (state.espStyles.flagDesync.enabled and delta and delta >= (state.espDesyncThreshold or 3))
                    if objects.flagDesync.Visible then objects.flagDesync.Text = string.format("Position Δ %.1f", delta) end
                    local flagHead = character:FindFirstChild("Head")
                    objects.flagTransparent.Visible = not not (state.espStyles.flagTransparent.enabled and flagHead and flagHead:IsA("BasePart") and flagHead.Transparency >= 1)
                    objects.flagTransparent.Text = "Head transparent"
                    for key, obj in pairs(objects) do
                        if state.espTextCase and state.espTextCase ~= "Original" then obj.Text = state.formatEspCase(obj.Text) end
                        local style = state.espStyles[key]
                        obj.Color, obj.Transparency = botColor and state.botEsp.colorFor(key, botColor) or state.espColor(key), botColor and state.botEsp.opacityFor(key, style.opacity) or style.opacity
                        obj.Size, obj.Outline, obj.Font = state.fontSize, cfg.outline and style.outline, style.font ~= nil and style.font or state.espFont
                        -- Some Drawing implementations do not expose OutlineColor.
                        pcall(function() obj.OutlineColor = visibleOutline and style.visibleOutlineColor or style.outlineColor end)
                    end
                    shown = true
                    local head = character:FindFirstChild("Head")
                    local footPosition = root.Position - Vector3.new(0, 3, 0)
                    local topPosition = head and (head.Position + Vector3.new(0, 0.6, 0)) or (root.Position + Vector3.new(0, 3, 0))
                    local top, topVisible = camera:WorldToViewportPoint(topPosition)
                    local bottom, bottomVisible = camera:WorldToViewportPoint(footPosition)
                    local height = math.abs(bottom.Y - top.Y)
                    local boxValid = topVisible and bottomVisible and height > 0
                    local boxSize = Vector2.new(height * 0.55, height)
                    local boxPos = Vector2.new(position.X - height * 0.275, math.min(top.Y, bottom.Y))
                    if state.espBoxSizing == "Static" or state.espBoxSizing == "Dynamic" then
                        local projectedPos, projectedSize = state.espBoundingBox(camera, character, root)
                        boxValid = projectedPos ~= nil
                        if boxValid then boxPos, boxSize, height = projectedPos, projectedSize, projectedSize.Y end
                    end
                    local ratio = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
                    if state.healthOptions then ratio = state.healthOptions.ratio(shapes, character, ratio, now) end
                    objects.name.Position = Vector2.new(boxPos.X + boxSize.X / 2, boxPos.Y - state.fontSize - 2)
                    objects.secondaryName.Position = Vector2.new(boxPos.X + boxSize.X / 2, boxPos.Y - state.fontSize - 2 - (cfg.names and state.fontSize + 1 or 0))
                    objects.distance.Position = Vector2.new(boxPos.X + boxSize.X / 2, boxPos.Y + height + 2)
                    objects.weapon.Position = Vector2.new(boxPos.X + boxSize.X / 2, boxPos.Y + height + 2 + (cfg.distance and (state.fontSize + 1) or 0))
                    state.updateWeaponIcon(shapes, weaponName, boxValid, boxPos.X + boxSize.X / 2, boxPos.Y + height + 3 + (cfg.distance and (state.fontSize + 1) or 0) + (objects.weapon.Visible and (state.fontSize + 1) or 0))
                    objects.health.Center = not not (state.healthOptions and state.healthOptions.position == "Center")
                    objects.health.Position = state.healthOptions and state.healthOptions.position == "Center" and Vector2.new(boxPos.X - 5, boxPos.Y + height * (1 - ratio) - state.fontSize / 2) or Vector2.new(boxPos.X - 8 - objects.health.TextBounds.X, boxPos.Y + height * (1 - ratio) - state.fontSize / 2)
                    local flagOffset = 0
                    for _, key in ipairs({"flagKd", "flagVisible", "flagDesync", "flagTransparent"}) do
                        local flag = objects[key]
                        flag.Position = Vector2.new(boxPos.X + boxSize.X + 4, boxPos.Y + flagOffset)
                        if flag.Visible then flagOffset += state.fontSize + 1 end
                    end
                    if not boxValid then
                        objects.flagKd.Visible, objects.flagVisible.Visible, objects.flagDesync.Visible, objects.flagTransparent.Visible = false, false, false, false
                    end
                    if not boxValid then objects.name.Visible, objects.secondaryName.Visible, objects.distance.Visible, objects.weapon.Visible, objects.health.Visible = false, false, false, false, false end
                    shapes.box.Visible = cfg.espBox and boxValid
                    shapes.boxFill.Visible = cfg.espBoxFill and boxValid
                    shapes.boxOutline.Visible = cfg.espBox and (cfg.espBoxOutline or highKdMarked) and boxValid
                    shapes.boxOutline.Color = highKdMarked and highKd.color or (visibleOutline and state.espStyles.boxOutline.visibleOutlineColor or state.espStyles.boxOutline.outlineColor)
                    shapes.boxOutline.Transparency = state.espStyles.boxOutline.opacity
                    for _, square in ipairs({shapes.box, shapes.boxFill, shapes.boxOutline}) do square.Size, square.Position = boxSize, boxPos end
                    shapes.box.Color, shapes.box.Transparency = botColor and state.botEsp.colorFor("box", botColor) or state.espColor("box"), botColor and state.botEsp.opacityFor("box", state.espBoxAlpha) or state.espBoxAlpha
                    shapes.boxFill.Color, shapes.boxFill.Transparency = botColor and state.botEsp.colorFor("boxFill", botColor) or state.espColor("boxFill"), botColor and state.botEsp.opacityFor("boxFill", state.espFillAlpha) or state.espFillAlpha
                    state.updateEspBoxGradient(shapes, shapes.box.Visible and state.espBoxGradient, shapes.boxFill.Visible and state.espFillGradient, boxPos, boxSize)
                    state.updateEspBoxGlow(shapes, shapes.box.Visible and state.espBoxGlow, boxPos, boxSize)
                    if state.espBoxGradient then shapes.box.Visible = false end
                    if state.espFillGradient then shapes.boxFill.Visible = false end
                    shapes.healthBar.Visible, shapes.healthBack.Visible = cfg.espHealthBar and boxValid, cfg.espHealthBar and boxValid
                    if shapes.healthBar.Visible then
                        local x = boxPos.X - 5
                        shapes.healthBack.From, shapes.healthBack.To = Vector2.new(x, boxPos.Y), Vector2.new(x, boxPos.Y + height)
                        shapes.healthBack.Thickness = state.espHealthThickness + 2
                        if state.healthOptions then
                            shapes.healthBack.Visible = state.healthOptions.background
                            shapes.healthBack.Color = state.healthOptions.backgroundColor
                            state.healthOptions.updateOutline(shapes, true)
                        end
                        shapes.healthBar.From, shapes.healthBar.To = Vector2.new(x, boxPos.Y + height), Vector2.new(x, boxPos.Y + height * (1 - ratio))
                        shapes.healthBar.Color = state.espSeparateColors and state.espStyles.healthBottom.color:Lerp(state.espStyles.healthTop.color, ratio) or Color3.fromRGB(math.floor(255 * (1 - ratio)), math.floor(255 * ratio), 0)
                        shapes.healthBar.Thickness = state.espHealthThickness
                    end
                    if state.healthOptions and not (cfg.espHealthBar and boxValid) then state.healthOptions.updateOutline(shapes, false) end
                    state.updateHealthGlow(shapes, shapes.healthBar.Visible and state.espHealthGlow, ratio)
                    state.updateHealthGradient(shapes, shapes.healthBar.Visible and state.espHealthGradient, ratio)
                    if state.espHealthGradient then shapes.healthBar.Visible = false end
                    state.renderSkeleton(shapes, character, camera, cfg.espSkeleton, botColor and state.botEsp.colorFor("skeleton", botColor) or nil, botColor and state.botEsp.opacityFor("skeleton", state.espStyles.skeleton.opacity) or nil)

                end
            end
            if state.boxChams then state.boxChams.update(shapes, character, shown, isNpc) end
            if cfg.espChams and espEnabled and character and humanoid and humanoid.Health > 0 then
                if not shapes.chams then
                    shapes.chams = Instance.new("Highlight")
                    shapes.chams.Name = "GamesenseHighlight"
                    shapes.chams.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    shapes.chams.FillTransparency = 0.6
                    shapes.chams.Parent = Library.UI.ScreenGUI
                end
                shapes.chams.Adornee, shapes.chams.FillColor, shapes.chams.OutlineColor = character, botColor and state.botEsp.colorFor("chamsFill", botColor) or state.espColor("chamsFill"), botColor and state.botEsp.colorFor("chamsOutline", botColor) or state.espColor("chamsOutline")
                shapes.chams.OutlineTransparency = state.espChamsOutlineAlpha
                shapes.chams.DepthMode = cfg.espChamsVisible and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop
                shapes.chams.FillTransparency = state.espChamsAlpha
                if state.chamsEffects then
                    local teamColor = not isNpc and player.TeamColor and player.TeamColor.Color or nil
                    state.chamsEffects.apply(shapes.chams, humanoid.Health, humanoid.MaxHealth, now, shapes.isVisible, teamColor)
                end
                shapes.chams.Enabled = shown
            elseif shapes.chams then
                shapes.chams.Enabled = false
            end
            if not shown then
                for _, obj in pairs(objects) do obj.Visible = false end
                shapes.box.Visible, shapes.boxFill.Visible, shapes.boxOutline.Visible = false, false, false
                shapes.healthBar.Visible, shapes.healthBack.Visible = false, false
                if shapes.healthOutline then shapes.healthOutline.Visible = false end
                if shapes.weaponIcon then shapes.weaponIcon.Visible = false end
                state.updateHealthGlow(shapes, false, 0)
                state.updateHealthGradient(shapes, false, 0)
                state.updateEspBoxGradient(shapes, false, false, nil, nil)
                state.updateEspBoxGlow(shapes, false, nil, nil)
                for _, line in ipairs(shapes.lines) do line.Visible = false end
            end
            end)
            if not ok then
                for _, object in pairs(objects) do pcall(function() object.Visible = false end) end
                local shapes = playerShapes[player]
                if shapes then
                    if state.boxChams then pcall(state.boxChams.clear, shapes) end
                    for _, key in ipairs({"box", "boxFill", "boxOutline", "healthBar", "healthBack", "healthOutline", "weaponIcon"}) do
                        if shapes[key] then pcall(function() shapes[key].Visible = false end) end
                    end
                    for _, key in ipairs({"lines", "healthSegments", "boxGradient", "fillGradient", "boxGlow"}) do
                        for _, object in ipairs(shapes[key] or {}) do pcall(function() object.Visible = false end) end
                    end
                    if shapes.chams then pcall(function() shapes.chams.Enabled = false end) end
                    pcall(state.updateHealthGlow, shapes, false, 0)
                end
                local key = "ESP: " .. tostring(err)
                if not Library.Errors[key] then Library.Errors[key] = true; warn("[Overtonight] " .. key) end
            end
        end
    end
end, "player ESP drawing")
Library:Connection(RunService.RenderStepped, function()
    local camera = Workspace.CurrentCamera
    if not camera or not drawingSupported then
        if state.worldEsp then state.worldEsp.hideIcons() end
        for _, object in pairs(worldOverlay) do pcall(function() object.Visible = false end) end
        return
    end
    if state.worldEsp and state.worldEsp.enabled == false then
        for model, object in pairs(worldOverlay) do
            pcall(function() object:Remove() end)
            worldOverlay[model] = nil
            state.worldEsp.clearIcon(model)
        end
        for model in pairs(state.worldEsp.icons) do state.worldEsp.clearIcon(model) end
        return
    end
    local now = os.clock()
    if drawingSupported and now - state.visualTimers.lastWorld >= (state.performance and state.performance.interval("world", math.max(state.refresh, 0.2)) or math.max(state.refresh, 0.2)) then
        state.visualTimers.lastWorld = now
        local seen = {}
        local zones = Workspace:FindFirstChild("AiZones")
        local dropped = Workspace:FindFirstChild("DroppedItems")
        if dropped then for _, model in ipairs(dropped:GetChildren()) do
            if model:IsA("Model") then
                if state.corpses and model:FindFirstChildOfClass("Humanoid") then state.worldEsp.mark(model, "corpse", camera, seen)
                elseif state.worldEsp.styles.item.enabled and not model:FindFirstChildOfClass("Humanoid") and model:GetAttribute("Collectable") then state.worldEsp.mark(model, "item", camera, seen) end
            end
        end end
        local vehicles = state.worldEsp.styles.vehicle.enabled and Workspace:FindFirstChild("Vehicles")
        if vehicles then for _, object in ipairs(vehicles:GetChildren()) do state.worldEsp.mark(object, "vehicle", camera, seen) end end
        local noCollision = state.worldEsp.styles.exit.enabled and Workspace:FindFirstChild("NoCollision")
        local exits = noCollision and noCollision:FindFirstChild("ExitLocations")
        if exits then for _, object in ipairs(exits:GetChildren()) do state.worldEsp.mark(object, "exit", camera, seen) end end
        local airfield = state.worldEsp.styles.heli.enabled and zones and zones:FindFirstChild("HeliAirfield")
        if airfield then for _, object in ipairs(airfield:GetChildren()) do if object:IsA("Model") and object.Name == "MI24V" then state.worldEsp.mark(object, "heli", camera, seen) end end end
        for model, object in pairs(worldOverlay) do
            if not seen[model] then object:Remove(); worldOverlay[model] = nil; state.worldEsp.clearIcon(model) end
        end
    end
end, "world ESP drawing")
-- Backtrack's watermark counts frames over time. Use elapsed frame time so
-- an isolated slow or fast frame is not reported as the entire second's FPS.
state.watermarkFps = {frames = 0, elapsed = 0}
function state.watermarkFps.sample(dt, visible)
    local sample = state.watermarkFps
    if not visible then sample.frames, sample.elapsed = 0, 0; return end
    if type(dt) == "number" and dt > 0 then sample.frames, sample.elapsed = sample.frames + 1, sample.elapsed + dt end
end
function state.watermarkFps.consume()
    local sample = state.watermarkFps
    local fps = sample.elapsed > 0 and math.floor(sample.frames / sample.elapsed + 0.5) or nil
    sample.frames, sample.elapsed = 0, 0
    return fps
end
Library:Connection(RunService.RenderStepped, function(dt)
    local now = os.clock()
    state.watermarkFps.sample(dt, state.watermark)
    if state.watermark and now - state.visualTimers.lastWatermark >= 1 then
        state.visualTimers.lastWatermark = now
        local fps = state.watermarkFps.consume()
        local values = {FPS = fps and (fps .. " fps") or "fps unavailable", UID = "UID " .. Client.UserId,
            Game = "Project Delta", Date = os.date("%Y-%m-%d"), Time = os.date("%H:%M:%S"), Version = "OV-X startup fix 2"}
        if table.find(state.watermarkFields, "Ping") then
            local ok, ping = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
            values.Ping = ok and string.format("%d ms", math.floor(ping + 0.5)) or "ping unavailable"
        end
        local fields = {state.watermarkText}
        for _, name in ipairs(state.watermarkFields) do if values[name] then table.insert(fields, values[name]) end end
        Library:UpdateWatermark(table.concat(fields, " | "), state.watermarkText)
    end
end, "watermark update")
if not drawingSupported then
    warn("[Overtonight] Drawing API is unavailable; ESP, crosshair and target line cannot render in this executor")
    pcall(function() Library:Notify({Message = "Drawing API unavailable: ESP and target line disabled", Delay = 8}) end)
end

-- Feature loops installed. The welcome is scheduled when the interface is ready,
-- so an unrelated later feature error cannot suppress it.

end, function(err) return tostring(err) end)
Library.OVXBuildFinished = true
if Library.OVXLoadingStatus then pcall(function() Library.OVXLoadingStatus:Destroy() end); Library.OVXLoadingStatus = nil end
if startupOk then
    local intro = getgenv().__OvertonightIntro
    if intro and intro.ready then intro.ready() elseif Library.OVXReady then Library.OVXReady() end
else
    Library.OVXStartupError = tostring(startupError)
    local detail = "[OV-X] Initialization stopped in " .. tostring(Library.OVXStage) .. ": " .. tostring(startupError)
    warn(detail)
    local intro = getgenv().__OvertonightIntro
    if intro and intro.destroy then pcall(intro.destroy) end
    pcall(function()
        local notice = Instance.new("TextLabel")
        notice.Name = "OVXStartupError"
        notice.Size, notice.Position = UDim2.new(1, -110, 0, 70), UDim2.fromOffset(90, 55)
        notice.BackgroundColor3, notice.BorderColor3 = Color3.fromRGB(46, 22, 30), Color3.fromRGB(200, 80, 120)
        notice.TextColor3, notice.TextSize, notice.Font = Color3.fromRGB(255, 225, 232), 14, Enum.Font.Code
        notice.TextWrapped, notice.Text = true, detail .. "  Please send this message or the console error."
        notice.ZIndex, notice.Parent = 10000, Library.UI.MainUI
    end)
end
