local banner = [[
    ______ ____   ___    ______ __ __ ______ ____     ____ __  __
   / ____// __ \ /   |  / ____// //_// ____// __ \   / __ )\ \/ /
  / /    / /_/ // /| | / /    / ,<  / __/  / / / /  / __  | \  / 
 / /___ / _, _// ___ |/ /___ / /| |/ /___ / /_/ /  / /_/ /  / /  
 \____//_/ |_|/_/  |_|\____//_/ |_/_____//_____/  /_____/  /_/   

    ____   ______ _    __ ____ ______ ______   ___   ___
   / __ \ / ____/| |  / //  _// ____// ____/  |__ \ <  /
  / / / // __/   | | / / / / / /    / __/     __/ / / / 
 / /_/ // /___   | |/ /_/ / / /___ / /___    / __/ / /  
/_____//_____/   |___//___/ \____//_____/   /____//_/
       DO NOT CLOSE OR YOU ROBLOX WILL CLOSE!!!   
]]


print("\n" .. banner)

if rconsolecreate then
    rconsolecreate()
    task.wait(0.1)
    if rconsoleclear then rconsoleclear() end
    if rconsolename then rconsolename("Cracked by Device 21 - DO NOT CLOSE OR YOU ROBLOX WILL CLOSE!!!") end
    rconsoleprint(banner .. "\n")
elseif consolecreate then
    consolecreate()
    task.wait(0.1)
    consoleprint(banner .. "\n")
end

-- Recovered Luau source by ZeroVector (gc9 whitelist/auth system stripped)
local value3 = nil

repeat
    wait()
until game:IsLoaded()

local now = tick()

-- A prior failed run must not leave subsequent runs stuck in an endless wait.
-- The library below unloads an existing instance when it initializes.
local gc9Player = game:GetService("Players").LocalPlayer
local user = gc9Player.Name
local v5 = tostring(gc9Player.UserId)

-- whitelist / gc9 auth removed: no key, HWID, exploit-type gate, websocket handshake, or HTTP auth
-- gc9_key kept as the post-auth marker the original set ("slow"); a comms feature still references it
getgenv().gc9_key = getgenv().gc9_key or "slow"

if game.PlaceId == 863266079 then
    local next2 = next
    local result, value4 = getconnections(game:GetService("ScriptContext").Error)

    for item, hopperBin in next2, result, value4 do
        hopperBin:Disable()
    end

    value3 = nil
    if game:GetService("Workspace").CurrentCamera.Name == "MainMenu" then
        return game:GetService("Players").LocalPlayer:Kick("\nLoad in before executing.")
    end
end

getgenv().RealSize = 0
getgenv().LegitMode = false
getgenv().HighlightUnsafe = false
local ahStatusEvent = getgenv().ah_statusEvent

local function fire(...)
    if not ahStatusEvent then
        return
    end
    ahStatusEvent:Fire(...)
end

local items = {}
local HttpService = game:GetService("HttpService")

if not game:IsLoaded() then
    fire("Waiting for game to load")
    game.Loaded:Wait()
end

clonefunction(request)
ok3 = game.GameId
local localPlayer = game:GetService("Players").LocalPlayer
items.getRankInGroup = clonefunction(localPlayer.GetRankInGroup)
ok3 = getgenv().websiteKey
ok3 = getgenv().scriptKey
ok3 = game.JobId
ok3 = game.PlaceId
ok3 = localPlayer.UserId
jsonEncode = HttpService.JSONEncode
jsonDecode = HttpService.JSONDecode
findFirstChild = game.FindFirstChild
fire("All done", true)

local items2 = {
    ["1131354b3faa476e8cf67a829e7e64a41ecd461a3859adfe16af08354df80d2b"] = (function()
        local index = {}
        index.__index = index
        index.ClassName = "Signal"

        index.new = function()
            local object2 = setmetatable({}, index)
            object2._bindableEvent = Instance.new("BindableEvent")
            object2._argData = nil
            object2._argCount = nil
            return object2
        end

        index.isSignal = function(argument)
            local enabled2 = typeof(argument) == "table" and getmetatable(argument) == index
            return enabled2
        end

        index.Fire = function(object3, ...)
            object3._argData = {...}
            object3._argCount = select("#", ...)
            object3._bindableEvent:Fire()
            object3._argData = nil
            object3._argCount = nil
        end

        index.Connect = function(object4, callback2)
            if not object4._bindableEvent then
                return error("Signal has been destroyed")
            end

            if type(callback2) ~= "function" then
                error(("connect(%s)"):format(typeof(callback2)), 2)
            end

            return object4._bindableEvent.Event:Connect(function()
                if game.PlaceId ~= 3837841034 then
                    callback2(unpack(object4._argData, 1, object4._argCount))
                end
            end)
        end

        index.Wait = function(object5)
            object5._bindableEvent.Event:Wait()
            assert(object5._argData, "Missing arg data, likely due to :TweenSize/Position corrupting threadrefs.")
            return unpack(object5._argData, 1, object5._argCount)
        end

        index.Destroy = function(object6)
            if object6._bindableEvent then
                object6._bindableEvent:Destroy()
                object6._bindableEvent = nil
            end

            object6._argData = nil
            object6._argCount = nil
        end

        return index
    end)(),
}

items2["4d7f148d62e823289507e5c67c750b9ae0f8b93e49fbe590feb421847617de2f"] = (function()
    local n1131354b3faa476e8cf67a829e7e64a = items2["1131354b3faa476e8cf67a829e7e64a41ecd461a3859adfe16af08354df80d2b"]
    local items3 = {ClassName = "Maid"}

    items3.new = function()
        return setmetatable({_tasks = {}}, items3)
    end

    items3.isMaid = function(object7)
        local enabled3 = type(object7) == "table" and object7.ClassName == "Maid"
        return enabled3
    end

    items3.__index = function(object8, key3)
        if not items3[key3] then
            return object8._tasks[key3]
        end
        return items3[key3]
    end

    items3.__newindex = function(object9, key4, argument2)
        if items3[key4] ~= nil then
            error(("'%s' is reserved"):format(tostring(key4)), 2)
        end

        local tasks = object9._tasks
        local conn = tasks[key4]
        if conn == argument2 then
            return
        end
        tasks[key4] = argument2

        if conn then
            if type(conn) == "function" then
                conn()
            elseif typeof(conn) == "RBXScriptConnection" then
                conn:Disconnect()
            elseif typeof(conn) == "table" then
                conn:Remove()
            elseif n1131354b3faa476e8cf67a829e7e64a.isSignal(conn) then
                conn:Destroy()
            elseif typeof(conn) == "thread" then
                task.cancel(conn)
            elseif conn.Destroy then
                conn:Destroy()
            end
        end
    end

    items3.GiveTask = function(items4, enabled4)
        if not enabled4 then
            error("Task cannot be false or nil", 2)
        end

        local value5 = #items4._tasks + 1
        items4[value5] = enabled4
        return value5
    end

    items3.DoCleaning = function(object10)
        local tasks = object10._tasks

        for key5, task_ in pairs(tasks) do
            if typeof(task_) == "RBXScriptConnection" then
                tasks[key5] = nil
                task_:Disconnect()
            end
        end

        local key, value6 = next(tasks)
        local value7 = key
        local conn2 = value6

        while conn2 ~= nil do
            tasks[value7] = nil

            if type(conn2) == "function" then
                conn2()
            elseif typeof(conn2) == "RBXScriptConnection" then
                conn2:Disconnect()
            elseif n1131354b3faa476e8cf67a829e7e64a.isSignal(conn2) then
                conn2:Destroy()
            elseif typeof(conn2) == "table" then
                conn2:Remove()
            elseif typeof(conn2) == "thread" then
                task.cancel(conn2)
            elseif conn2.Destroy then
                conn2:Destroy()
            end

            local key2, value8 = next(tasks)
            value7 = key2
            conn2 = value8
        end
    end

    items3.Destroy = items3.DoCleaning
    return items3
end)()

items2["994cce94d8c7c390545164e0f4f18747359a151bc8bbe449db36b0efa3f0f4e6"] = (function()
    local items5 = {}
    local getvirtualinputmanager2 = getvirtualinputmanager
    local result2 = getvirtualinputmanager2 and getvirtualinputmanager()

    items5.Get = function(items6, ...)
        local value9 = nil
        local items7 = {}
        local next22 = next
        local items8 = {...}

        while true do
            local result3, value10 = next22(items8, value9)
            if result3 == nil then
                break
            end
            value9 = result3
            table.insert(items7, items6[value10])
        end

        return unpack(items7)
    end

    setmetatable(items5, {
        __index = function(argument3, name2)
            if name2 == "VirtualInputManager" and result2 then
                return result2
            end
            local service = game:GetService(name2)

            if name2 == "VirtualInputManager" then
                service.Name = "VirtualInputManager "
            end

            rawset(argument3, name2, service)
            return rawget(argument3, name2)
        end,
    })

    return items5
end)()

items2["033acf99ef958056f4fdb09f61b779b3a7cbab225ad1d01917ba377dace933c8"] = (function()
    local UserInputService = items2["994cce94d8c7c390545164e0f4f18747359a151bc8bbe449db36b0efa3f0f4e6"]:Get("UserInputService")
    local n4d7f148d62e823289507e5c67c750b9 = items2["4d7f148d62e823289507e5c67c750b9ae0f8b93e49fbe590feb421847617de2f"]
    local index = {}
    index.__index = index
    local viewportSize = workspace.CurrentCamera.ViewportSize
    local value11 = nil

    index.new = function()
        local object11 = setmetatable({}, index)
        object11._textSizes = {}
        object11._maid = n4d7f148d62e823289507e5c67c750b9.new()
        object11:_init()
        local textBox = nil
        local value12 = nil
        local position = nil
        local position2 = nil

        object11._maid:GiveTask(UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 and object11:MouseInFrame() then
                textBox = object11._textBox
                value12 = true
                position = input.Position
                position2 = textBox.Position
            end
        end))

        object11._maid:GiveTask(UserInputService.InputChanged:connect(function(inputObject)
            if value12 and inputObject.UserInputType.Name == "MouseMovement" and not object11._destroyed and value12 then
                local mouse2 = inputObject.Position - position
                local numberValue2 = position2.Y + mouse2.Y < -36 and -36 or position2.Y + mouse2.Y
                object11._textBox.Position = Vector2.new(position2.X + mouse2.X, numberValue2)
                value11.configVars.keybindVisualizerPos = tostring(object11._textBox.Position)
            end
        end))

        object11._maid:GiveTask(UserInputService.InputEnded:connect(function(inputObject2)
            if inputObject2.UserInputType.Name == "MouseButton1" then
                value12 = false
            end
        end))

        value11.OnLoad:Connect(function()
            if not value11.configVars.keybindVisualizerPos then
                return
            end
            object11._textBox.Position = Vector2.new(unpack(value11.configVars.keybindVisualizerPos:split(",")))
        end)

        return object11
    end

    index._getTextBounds = function(argument4, text, size)
        local text2 = Drawing.new("Text")
        text2.Text = text
        text2.Size = size
        local textBounds = text2.TextBounds
        text2:Remove()
        return textBounds.X
    end

    index._createDrawingInstance = function(argument5, argument6, object12)
        local value13 = nil
        local result4 = Drawing.new(argument6)

        if object12.Visible == nil then
            object12.Visible = true
        end

        local next23 = next

        while true do
            local result7, value14 = next23(object12, value13)
            if result7 == nil then
                break
            end
            value13 = result7
            result4[result7] = value14
        end

        return result4
    end

    index._init = function(object13)
        object13._textBox = object13:_createDrawingInstance("Text", {
            Size = 30,
            Position = viewportSize - Vector2.new(180, viewportSize.Y / 2),
            Color = Color3.new(255, 255, 255),
        })
    end

    index.GetLargest = function(object14)
        table.sort(object14._textSizes, function(object15, object16)
            local enabled5 = object16.magnitude < object15.magnitude
            return enabled5
        end)

        local value15 = object14._textSizes[1]
        local vector2 = value15 or Vector2.new(0, 30)
        return vector2
    end

    index.AddText = function(object17, argument7)
        if object17._destroyed then
            return
        end
        object17._largest = object17:GetLargest()
        local result8 = string.split(object17._textBox.Text, "\n")
        if table.find(result8, argument7) then
            return
        end
        local vector2 = Vector2.new(object17:_getTextBounds(argument7, 30), 30)
        table.insert(object17._textSizes, vector2)
        table.insert(result8, argument7)

        table.sort(result8, function(items9, items10)
            local enabled6 = #items9 < #items10
            return enabled6
        end)

        object17._textBox.Text = table.concat(result8, "\n")
        local textBox = object17._textBox
        textBox.Position = textBox.Position - Vector2.new(0, 30)
    end

    index.MouseInFrame = function(object18)
        local mouseLocation = UserInputService:GetMouseLocation()
        local position = object18._textBox.Position
        local mouse = position + object18._textBox.TextBounds
        local enabled7 = position.X <= mouseLocation.X and mouseLocation.X <= mouse.X and (position.Y <= mouseLocation.Y and mouseLocation.Y <= mouse.Y)
        return enabled7
    end

    index.RemoveText = function(object19, argument8)
        if object19._destroyed then
            return
        end
        local vector2 = Vector2.new(object19:_getTextBounds(argument8, 30), 30)
        table.remove(object19._textSizes, table.find(object19._textSizes, vector2))
        object19._largest = object19:GetLargest()
        local result9 = string.split(object19._textBox.Text, "\n")
        table.remove(result9, table.find(result9, argument8))
        object19._textBox.Text = table.concat(result9, "\n")
        local textBox = object19._textBox
        textBox.Position = textBox.Position + Vector2.new(0, 30)
    end

    index.UpdateColor = function(object20, color)
        if object20._destroyed then
            return
        end
        object20._textBox.Color = color
    end

    index.SetEnabled = function(object21, visible)
        if object21._destroyed then
            return
        end
        object21._textBox.Visible = visible
    end

    index.Remove = function(object22)
        object22._destroyed = true
        object22._maid:Destroy()
        object22._textBox:Remove()
    end

    index.init = function(argument9)
        value11 = argument9
    end

    return index
end)()

items2["440091b7051afb5de04e8074836c386e2e5cd7fa634c32d8daf533b6353c69fc"] = (function()
    return function(text7)
        return string.lower(text7):gsub("%s(.)", string.upper)
    end
end)()

items2["13esd7f6gh5df7gsdf8gdf6h7gf5h7fd8g8fdhgf67hjs68dh7fd6jh534534421"] = (function()
    local items11 = {}

    local function callback3()
        for item2, value16 in ipairs(items11) do
            if value16.Frame and value16.Frame.Parent then
                value16.Frame.Position = UDim2.new(0, 16, 0, 265 + (item2 - 1) * 35)
            end
        end
    end

    return function(text, argument10, argument11, enabled8)
        for item3, value17 in ipairs(items11) do
            if value17.TextLabel and value17.TextLabel.Text == text then
                return
            end
        end

        if not localPlayer.PlayerGui:FindFirstChild("RainbowOutlineGui") then
            return
        end
        local frame = Instance.new("Frame")
        frame.Name = "MessageFrame"
        frame.Size = UDim2.new(0, 300, 0, 30)
        frame.Position = UDim2.new(0, 16, 0, 265 + #items11 * 35)
        frame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
        local rainbowOutlineGui = localPlayer.PlayerGui:FindFirstChild("RainbowOutlineGui")
        local playerGui = rainbowOutlineGui or localPlayer.PlayerGui
        frame.Parent = playerGui
        frame.ZIndex = 2
        Instance.new("UICorner").Parent = frame
        local uiStroke = Instance.new("UIStroke")
        uiStroke.Parent = frame
        uiStroke.Thickness = 1.5
        local enabled9 = true

        task.spawn(function()
            while enabled9 and frame and frame.Parent do
                uiStroke.Color = library.chromaColor
                task.wait(0.01)
            end
        end)

        local textLabel = Instance.new("TextLabel")
        textLabel.Name = "MessageLabel"
        textLabel.Parent = frame
        textLabel.Size = UDim2.new(1, 0, 1, 0)
        textLabel.BackgroundTransparency = 1
        textLabel.Font = Enum.Font.SourceSansSemibold
        textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        textLabel.TextStrokeTransparency = 0
        textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        textLabel.TextSize = 18
        textLabel.RichText = true
        textLabel.Text = text
        textLabel.ZIndex = 3
        table.insert(items11, {Frame = frame, TextLabel = textLabel, GC9Message = enabled8})
        callback3()

        task.delay(argument10, function()
            if enabled8 then
                task.spawn(function()
                    while not library.flags.clearChat do
                        task.wait(0.1)
                    end

                    enabled9 = false
                    frame:Destroy()

                    for item4, value18 in ipairs(items11) do
                        if value18.Frame == frame then
                            table.remove(items11, item4)
                            break
                        end
                    end

                    callback3()
                end)
            else
                frame:TweenPosition(UDim2.new(0, 16, 0, 265), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, argument11, true)

                task.delay(argument11, function()
                    enabled9 = false
                    frame:Destroy()

                    for item5, value19 in ipairs(items11) do
                        if value19.Frame == frame then
                            table.remove(items11, item5)
                            break
                        end
                    end

                    callback3()
                end)
            end
        end)
    end
end)()

local n13esd7f6gh5df7gsdf8gdf6h7gf5h7f = items2["13esd7f6gh5df7gsdf8gdf6h7gf5h7fd8g8fdhgf67hjs68dh7fd6jh534534421"]

items2["1703a89252a94a3cb5cd02ad3d6ea64ff4744ee588da3340de8ca770740cc981"] = (function()
    local now2 = tick()
    local n1131354b3faa476e8cf67a829e7e64a = items2["1131354b3faa476e8cf67a829e7e64a41ecd461a3859adfe16af08354df80d2b"]
    local n033acf99ef958056f4fdb09f61b779b = items2["033acf99ef958056f4fdb09f61b779b3a7cbab225ad1d01917ba377dace933c8"]
    local CoreGui, players2, runService, textService, userInputService, contentProvider, httpService, tweenService, guiService = items2["994cce94d8c7c390545164e0f4f18747359a151bc8bbe449db36b0efa3f0f4e6"]:Get("CoreGui", "Players", "RunService", "TextService", "UserInputService", "ContentProvider", "HttpService", "TweenService", "GuiService", "TeleportService")
    local n440091b7051afb5de04e8074836c386 = items2["440091b7051afb5de04e8074836c386e2e5cd7fa634c32d8daf533b6353c69fc"]
    local n4d7f148d62e823289507e5c67c750b9 = items2["4d7f148d62e823289507e5c67c750b9ae0f8b93e49fbe590feb421847617de2f"]
    local n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2 = items2["13esd7f6gh5df7gsdf8gdf6h7gf5h7fd8g8fdhgf67hjs68dh7fd6jh534534421"]
    local localPlayer2 = players2.LocalPlayer

    if getgenv().library then
        getgenv().library:Unload()
    end

    if not isfolder("GC9") then
        makefolder("GC9")
    end

    if not isfolder("GC9/configs") then
        makefolder("GC9/configs")
    end

    if not isfile("GC9/configs/globalConf.bin") then
        writefile("GC9/configs/globalConf.bin", "true")
    end

    local enabled10 = readfile("GC9/configs/globalConf.bin") == "true"

    local library_ = {
        unloadMaid = n4d7f148d62e823289507e5c67c750b9.new(),
        tabs = {},
        draggable = true,
        flags = {},
        title = string.format("Gaming Chair 9 - cracked by device21 discord serv: https://discord.gg/Ae2JGJ474B"),
        open = false,
        popup = nil,
        instances = {},
        connections = {},
        options = {},
        notifications = {},
        configVars = {},
        tabSize = 0,
        theme = {},
    }

    local foldername = enabled10 and "GC9/configs/global" or string.format("GC9/configs/%s", tostring(localPlayer2.UserId))
    library_.foldername = foldername
    library_.fileext = ".json"
    library_.chromaColor = Color3.new()
    library_.originalTitle = library_.title

    library_.unloadMaid:GiveTask(task.spawn(function()
        local value20, value21, value22
        value22 = 1

        while true do
            if value22 == 1 then
                value20 = 0
                value22 = 2
            elseif value22 == 2 then
                value21 = value20 + 1

                if value21 <= 360 then
                    value22 = 3
                else
                    value22 = 1
                end
            elseif value22 == 3 then
                value20 = value21
                library_.chromaColor = Color3.fromHSV(value21 / 360, 1, 1)
                task.wait(0.03)
                value22 = 2
            end
        end
    end))

    getgenv().library = library_
    library_.OnLoad = n1131354b3faa476e8cf67a829e7e64a.new()
    library_.OnKeyPress = n1131354b3faa476e8cf67a829e7e64a.new()
    library_.OnKeyRelease = n1131354b3faa476e8cf67a829e7e64a.new()
    library_.OnFlagChanged = n1131354b3faa476e8cf67a829e7e64a.new()
    n033acf99ef958056f4fdb09f61b779b.init(library_)
    library_.unloadMaid:GiveTask(library_.OnLoad)
    library_.unloadMaid:GiveTask(library_.OnKeyPress)
    library_.unloadMaid:GiveTask(library_.OnKeyRelease)
    library_.unloadMaid:GiveTask(library_.OnFlagChanged)
    local metaBreakpoint = n033acf99ef958056f4fdb09f61b779b.new()
    local mouseMovement = Enum.UserInputType.MouseMovement
    local value23 = nil
    local value24 = nil
    local position = nil
    local position2 = nil
    local main = nil

    local items12 = {
        Enum.KeyCode.Unknown,
        Enum.KeyCode.W,
        Enum.KeyCode.A,
        Enum.KeyCode.S,
        Enum.KeyCode.D,
        Enum.KeyCode.Slash,
        Enum.KeyCode.Tab,
        Enum.KeyCode.Escape,
    }

    local items13 = {
        Enum.UserInputType.MouseButton1,
        Enum.UserInputType.MouseButton2,
        Enum.UserInputType.MouseButton3,
    }

    library_.unloadMaid:GiveTask(userInputService.InputBegan:Connect(function(input, gameProcessed)
        local userInputType = input.UserInputType
        if userInputType == mouseMovement then
            return
        end

        if userInputService:GetFocusedTextBox() then
            return
        end
        local keyCode = input.KeyCode

        library_.OnKeyPress:Fire({
            KeyCode = {Name = keyCode.Name, Value = keyCode.Value},
            UserInputType = {Name = userInputType.Name, Value = userInputType.Value},
            UserInputState = input.UserInputState,
            realKeyCode = keyCode,
            realInputType = userInputType,
        }, gameProcessed)
    end))

    library_.unloadMaid:GiveTask(userInputService.InputEnded:Connect(function(input)
        local userInputType = input.UserInputType
        if userInputType == mouseMovement then
            return
        end
        local keyCode = input.KeyCode

        library_.OnKeyRelease:Fire({
            KeyCode = {Name = keyCode.Name, Value = keyCode.Value},
            UserInputType = {Name = userInputType.Name, Value = userInputType.Value},
            UserInputState = input.UserInputState,
            realKeyCode = keyCode,
            realInputType = userInputType,
        })
    end))

    local function giveTask(main22, popup2)
        library_.unloadMaid:GiveTask(main22.InputChanged:connect(function(inputObject3)
            if inputObject3.UserInputType.Name == "MouseMovement" and popup2.tip then
                library_.tooltip.Text = popup2.tip
                library_.tooltip.Position = UDim2.new(0, inputObject3.Position.X + 26, 0, inputObject3.Position.Y + 36)
            end
        end))

        library_.unloadMaid:GiveTask(main22.InputEnded:connect(function(inputObject4)
            if inputObject4.UserInputType.Name == "MouseMovement" and popup2.tip then
                library_.tooltip.Position = UDim2.fromScale(10, 10)
            end
        end))
    end

    library_.round = function(mouse3, argument12)
        local numberValue3 = argument12 or 1
        local value25 = numberValue3
        if typeof(mouse3) == "Vector2" then
            return Vector2.new(library_.round(mouse3.X), library_.round(mouse3.Y))
        end

        if typeof(mouse3) == "Color3" then
            return library_.round(mouse3.r * 255), library_.round(mouse3.g * 255), library_.round(mouse3.b * 255)
        end
        return mouse3 - mouse3 % value25
    end

    library_.Create = function(object23, name3, argument13)
        local value26 = nil
        local items14 = argument13 or {}
        local value27 = items14
        if not name3 then
            return
        end
        local value28 = name3 == "Square" or name3 == "Line" or name3 == "Text" or name3 == "Quad" or name3 == "Circle" or name3 == "Triangle"
        local drawing = value28 and Drawing or Instance
        local result10 = drawing.new(name3)
        local next24 = next

        while true do
            local result11, value29 = next24(value27, value26)
            if result11 == nil then
                break
            end
            value26 = result11
            result10[result11] = value29
        end

        table.insert(object23.instances, {object = result10, method = value28})
        return result10
    end

    library_.AddConnection = function(object24, signal, key6, argument14)
        local key22 = type(key6) == "function" and key6 or argument14
        local key32 = key22
        local connection = signal:Connect(key32)
        object24.unloadMaid:GiveTask(connection)

        if key6 == key32 then
            table.insert(object24.connections, connection)
        else
            object24.connections[key6] = connection
        end

        return connection
    end

    library_.Unload = function(object25)
        local value30 = nil
        task.wait()
        metaBreakpoint:Remove()
        local next25 = next
        local options = object25.options

        while true do
            local result12, value31 = next25(options, value30)
            if result12 == nil then
                break
            end
            value30 = result12

            if value31.type == "toggle" and not string.find(string.lower(value31.flag), "panic") and value31.flag ~= "saveconfigauto" then
                pcall(value31.SetState, value31, false)
            end
        end

        library_.unloadMaid:Destroy()
    end

    local function isfile2(argument15)
        if not isfile(argument15) then
            return
        end
        local ok4, result5 = pcall(readfile, argument15)
        if not ok4 then
            return
        end
        local ok5, result6 = pcall(httpService.JSONDecode, httpService, result5)
        if not ok5 then
            return
        end
        return result6
    end

    local function callback4(items15)
        local gameName = library_.gameName
        local gameName2 = gameName or "Universal"

        if not items15[gameName2] then
            items15[gameName2] = {}
        end

        return items15[gameName2]
    end

    library_.LoadConfig = function(object26, loadedConfig)
        local value32 = nil
        if not table.find(object26:GetConfigs(), loadedConfig) then
            return
        end
        local isfile3 = isfile2(string.format("%s/%s.%s%s", object26.foldername, loadedConfig, "config", object26.fileext))
        if not isfile3 then
            print("no config", loadedConfig)
            return
        end
        local result13 = callback4(isfile3)
        library_.loadedConfig = loadedConfig
        library_.options.configList:SetValue(loadedConfig)
        local next26 = next
        local options = object26.options

        while true do
            local result14, value33 = next26(options, value32)
            if result14 == nil then
                break
            end
            value32 = result14

            if value33.hasInit and value33.type ~= "button" and value33.flag and not value33.skipflag then
                local value34 = result13[value33.flag]

                if typeof(value34) ~= "nil" then
                    if value33.type == "toggle" then
                        local spawn = task.spawn
                        local setState = value33.SetState
                        local enabled11 = value34 == 1
                        spawn(setState, value33, enabled11)
                    elseif value33.type == "color" then
                        task.spawn(value33.SetColor, value33, Color3.fromHex(value34))

                        if value33.trans then
                            task.spawn(value33.SetTrans, value33, result13[value33.flag .. "Transparency"])
                        end
                    elseif value33.type == "bind" then
                        task.spawn(value33.SetKeys, value33, value34)
                    else
                        task.spawn(value33.SetValue, value33, value34)
                    end
                end
            end
        end

        return true
    end

    library_.SaveConfig = function(object27, config)
        local value35 = nil
        local result15 = string.format("%s/%s.%s%s", object27.foldername, config, "config", object27.fileext)
        local isfile32 = isfile2(result15)
        local isfile4 = isfile32 or {}

        if isfile4.configVersion ~= "1" then
            local items16 = {}
            isfile4 = items16
            items16.configVersion = "1"
        end

        local result16 = callback4(isfile4)
        debug.profilebegin("Set config value")
        local next27 = next
        local options = object27.options

        while true do
            local result17, intConstrainedValue = next27(options, value35)
            if result17 == nil then
                break
            end
            value35 = result17

            if intConstrainedValue.type ~= "button" and intConstrainedValue.flag and not intConstrainedValue.skipflag and not intConstrainedValue.noSave then
                local enabled12 = intConstrainedValue.flag

                if intConstrainedValue.type == "toggle" then
                    local state = intConstrainedValue.state
                    local numberValue4 = state and 1 or 0
                    result16[enabled12] = numberValue4
                elseif intConstrainedValue.type == "color" then
                    result16[enabled12] = intConstrainedValue.color:ToHex()

                    if intConstrainedValue.trans then
                        result16[enabled12 .. "Transparency"] = intConstrainedValue.trans
                    end
                elseif intConstrainedValue.type == "bind" and intConstrainedValue.key ~= "none" then
                    local items17 = {}
                    local next3 = next
                    local keys = intConstrainedValue.keys

                    for item6, value36 in next3, keys, nil do
                        table.insert(items17, value36.Name)
                    end

                    value35 = result17
                    result16[enabled12] = items17
                elseif intConstrainedValue.type == "list" then
                    result16[enabled12] = intConstrainedValue.value
                elseif intConstrainedValue.type == "box" and intConstrainedValue.value ~= "nil" and intConstrainedValue.value ~= "" then
                    result16[enabled12] = intConstrainedValue.value
                else
                    result16[enabled12] = intConstrainedValue.value
                end
            end
        end

        debug.profileend()
        local configVars = library_.configVars
        configVars.config = config
        debug.profilebegin("writefile")
        writefile(object27.foldername .. "/" .. object27.fileext, httpService:JSONEncode(configVars))
        debug.profileend()
        debug.profilebegin("writefile")
        writefile(result15, httpService:JSONEncode(isfile4))
        debug.profileend()
    end

    library_.GetConfigs = function(object28)
        if not isfolder(object28.foldername) then
            makefolder(object28.foldername)
        end

        local items18 = {}
        local next28 = next
        local result18, value37 = listfiles(object28.foldername)

        for item7, value38 in next28, result18, value37 do
            local match = value38:match("\\(.+)")

            if value38:match("%.(.+)%.json") == "config" then
                table.insert(items18, match:match("(.-)%.config"))
            end
        end

        if not table.find(items18, "default") then
            table.insert(items18, "default")
        end

        return items18
    end

    library_.UpdateConfig = function(argument16)
        if not library_.hasInit then
            return
        end
        debug.profilebegin("Config Save")
        local saveConfig = library_.SaveConfig
        local loadedConfig = library_.loadedConfig
        local loadedConfig2 = loadedConfig or "default"
        saveConfig(library_, loadedConfig2)
        debug.profileend()
    end

    local function init(bodyPosition, argument17)
        bodyPosition.main = library_:Create("TextLabel", {
            LayoutOrder = bodyPosition.position,
            Position = UDim2.new(0, 6, 0, 0),
            Size = UDim2.new(1, -12, 0, 24),
            BackgroundTransparency = 1,
            TextSize = 15,
            Font = Enum.Font.Code,
            TextColor3 = Color3.new(1, 1, 1),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextWrapped = true,
            RichText = true,
            Parent = argument17,
        })

        setmetatable(bodyPosition, {
            __newindex = function(argument18, name4, value39)
                if name4 == "Text" then
                    bodyPosition.main.Text = tostring(value39)
                    local textSize = textService:GetTextSize(bodyPosition.main.ContentText, 15, Enum.Font.Code, Vector2.new(bodyPosition.main.AbsoluteSize.X, 9000000000))
                    bodyPosition.main.Size = UDim2.new(1, -12, 0, textSize.Y)
                end
            end,
        })

        bodyPosition.Text = bodyPosition.text
    end

    local function init2(object29, argument19)
        object29.main = library_:Create("Frame", {
            LayoutOrder = object29.position,
            Size = UDim2.new(1, 0, 0, 18),
            BackgroundTransparency = 1,
            Parent = argument19,
        })

        library_:Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(1, -24, 0, 1),
            BackgroundColor3 = Color3.fromRGB(60, 60, 60),
            BorderColor3 = Color3.new(),
            Parent = object29.main,
        })

        object29.title = library_:Create("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            BackgroundColor3 = Color3.fromRGB(30, 30, 30),
            BorderSizePixel = 0,
            TextColor3 = Color3.new(1, 1, 1),
            TextSize = 15,
            Font = Enum.Font.Code,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = object29.main,
        })

        giveTask(object29.main, object29)

        setmetatable(object29, {
            __newindex = function(argument20, name5, enabled13)
                if name5 == "Text" then
                    if enabled13 then
                        object29.title.Text = tostring(enabled13)
                        object29.title.Size = UDim2.new(0, textService:GetTextSize(object29.title.Text, 15, Enum.Font.Code, Vector2.new(9000000000, 9000000000)).X + 12, 0, 20)
                        object29.main.Size = UDim2.new(1, 0, 0, 18)
                    else
                        object29.title.Text = ""
                        object29.title.Size = UDim2.new()
                        object29.main.Size = UDim2.new(1, 0, 0, 6)
                    end
                end
            end,
        })

        object29.Text = object29.text
    end

    local function init3(object30, argument21)
        object30.hasInit = true
        object30.onStateChanged = n1131354b3faa476e8cf67a829e7e64a.new()

        object30.main = library_:Create("Frame", {
            LayoutOrder = object30.position,
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = argument21,
        })

        local tween, tween2

        if object30.style then
            tween = library_:Create("ImageLabel", {
                Position = UDim2.new(0, 6, 0, 4),
                Size = UDim2.new(0, 12, 0, 12),
                BackgroundTransparency = 1,
                Image = "rbxassetid://3570695787",
                ImageColor3 = Color3.new(),
                Parent = object30.main,
            })

            tween2 = library_:Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.new(1, -6, 1, -6),
                BackgroundTransparency = 1,
                Image = "rbxassetid://3570695787",
                ImageColor3 = library_.flags.menuAccentColor,
                Visible = object30.state,
                Parent = tween,
            })

            table.insert(library_.theme, tween2)
        else
            tween = library_:Create("Frame", {
                Position = UDim2.new(0, 6, 0, 4),
                Size = UDim2.new(0, 12, 0, 12),
                BackgroundColor3 = library_.flags.menuAccentColor,
                BorderColor3 = Color3.new(),
                Parent = object30.main,
            })

            local create = library_.Create
            local guiObj2 = {Size = UDim2.new(1, 0, 1, 0)}
            local state = object30.state
            local backgroundTransparency = state and 1 or 0
            guiObj2.BackgroundTransparency = backgroundTransparency
            guiObj2.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            guiObj2.BorderColor3 = Color3.new()
            guiObj2.Parent = tween
            tween2 = create(library_, "ImageLabel", guiObj2)
            table.insert(library_.theme, tween)
        end

        object30.interest = library_:Create("Frame", {
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 0, 20),
            BackgroundTransparency = 1,
            Parent = object30.main,
        })

        local create = library_.Create

        local textBox2 = {
            Position = UDim2.new(0, 24, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = object30.text,
        }

        local unsafe = object30.unsafe
        local color = unsafe and Color3.fromRGB(255, 255, 0)

        if not color then
            local state = object30.state
            color = state and Color3.fromRGB(210, 210, 210)
        end

        if not color then
            color = Color3.fromRGB(180, 180, 180)
        end

        textBox2.TextColor3 = color
        textBox2.TextSize = 15
        textBox2.Font = Enum.Font.Code
        textBox2.TextXAlignment = Enum.TextXAlignment.Left
        textBox2.Parent = object30.interest
        object30.title = create(library_, "TextLabel", textBox2)

        library_.unloadMaid:GiveTask(object30.interest.InputBegan:connect(function(inputObject5)
            if inputObject5.UserInputType.Name == "MouseButton1" then
                if object30.unsafe and getgenv().LegitMode then
                    return
                end
                local setState = object30.SetState
                local value40

                if object30.state then
                    value40 = false
                else
                    value40 = true
                end

                setState(object30, value40)
            end

            if inputObject5.UserInputType.Name == "MouseMovement" then
                if not library_.warning and not library_.slider then
                    if object30.style then
                        tween.ImageColor3 = library_.flags.menuAccentColor
                    else
                        tween.BorderColor3 = library_.flags.menuAccentColor
                        tween2.BorderColor3 = library_.flags.menuAccentColor
                    end
                end

                if object30.tip then
                    library_.tooltip.Text = object30.tip
                end
            end
        end))

        giveTask(object30.interest, object30)

        library_.unloadMaid:GiveTask(object30.interest.InputEnded:connect(function(inputObject6)
            if inputObject6.UserInputType.Name == "MouseMovement" then
                if object30.style then
                    local color2 = Color3.new()
                    tween.ImageColor3 = color2
                else
                    local color2 = Color3.new()
                    tween.BorderColor3 = color2
                    local color3 = Color3.new()
                    tween2.BorderColor3 = color3
                end
            end
        end))

        object30.SetState = function(object31, argument22, enabled14)
            if object30.unsafe and getgenv().LegitMode then
                return
            end
            local value41 = typeof(argument22) == "boolean" and argument22 or false
            local value42 = value41
            library_.flags[object31.flag] = value42
            object31.state = value42

            if object30.unsafe then
                object30.title.TextColor3 = Color3.fromRGB(255, 255, 0)
            else
                local title = object30.title
                local color2 = value42 and Color3.fromRGB(210, 210, 210) or Color3.fromRGB(160, 160, 160)
                title.TextColor3 = color2
            end

            if object30.style then
                tween2.Visible = value42
            else
                local backgroundTransparency = value42 and 1 or 0
                tween2.BackgroundTransparency = backgroundTransparency
            end

            if not enabled14 then
                task.spawn(object31.callback, value42)
            end

            object30.onStateChanged:Fire(value42)
            library_.OnFlagChanged:Fire(object31)
        end

        task.defer(function()
            object30:SetState(object30.state)
        end)

        setmetatable(object30, {
            __newindex = function(argument23, name6, value43)
                if name6 == "Text" then
                    object30.title.Text = tostring(value43)
                else
                    rawset(argument23, name6, value43)
                end
            end,
        })
    end

    local function init4(object32, argument24)
        object32.hasInit = true
        local sub = object32.sub

        local tween = sub and object32:getMain() or library_:Create("Frame", {
            LayoutOrder = object32.position,
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundTransparency = 1,
            Parent = argument24,
        })

        object32.main = tween

        object32.title = library_:Create("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -5),
            Size = UDim2.new(1, -12, 0, 18),
            BackgroundColor3 = Color3.fromRGB(50, 50, 50),
            BorderColor3 = Color3.new(),
            Text = object32.text,
            TextColor3 = Color3.new(1, 1, 1),
            TextSize = 15,
            Font = Enum.Font.Code,
            Parent = object32.main,
        })

        if object32.sub then
            if not object32.parent.subInit then
                object32.parent.subInit = true
                object32.parent.title.Size = UDim2.fromOffset(0, 18)

                object32.parent.listLayout = library_:Create("UIGridLayout", {
                    Parent = object32.parent.main,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    FillDirection = Enum.FillDirection.Vertical,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    CellSize = UDim2.new(1 / (#object32.main:GetChildren() - 1), -8, 0, 18),
                })
            end

            object32.parent.listLayout.CellSize = UDim2.new(1 / (#object32.parent.main:GetChildren() - 1), -8, 0, 18)
        end

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.fromRGB(60, 60, 60),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = object32.title,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.new(0, 1, 0, 1),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.new(),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = object32.title,
        })

        library_:Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(180, 180, 180)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(253, 253, 253)),
            }),
            Rotation = -90,
            Parent = object32.title,
        })

        library_.unloadMaid:GiveTask(object32.title.InputBegan:connect(function(inputObject7)
            if inputObject7.UserInputType.Name == "MouseButton1" then
                object32.callback()

                if library_ then
                    library_.flags[object32.flag] = true
                end

                if object32.tip then
                    library_.tooltip.Text = object32.tip
                end
            end

            if inputObject7.UserInputType.Name == "MouseMovement" then
                if not library_.warning and not library_.slider then
                    object32.title.BorderColor3 = library_.flags.menuAccentColor
                end

                if object32.tip then
                    library_.tooltip.Text = object32.tip
                end
            end
        end))

        giveTask(object32.title, object32)

        library_.unloadMaid:GiveTask(object32.title.InputEnded:connect(function(inputObject8)
            if inputObject8.UserInputType.Name == "MouseMovement" then
                object32.title.BorderColor3 = Color3.new()
            end
        end))
    end

    local function init5(object33, argument25)
        object33.hasInit = true
        local conn3 = nil
        local result19 = n4d7f148d62e823289507e5c67c750b9.new()

        library_.unloadMaid:GiveTask(function()
            result19:Destroy()
        end)

        if object33.sub then
            object33.main = object33:getMain()
        else
            local main2 = object33.main

            local tween = main2 or library_:Create("Frame", {
                LayoutOrder = object33.position,
                Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                Parent = argument25,
            })

            object33.main = tween

            object33.title = library_:Create("TextLabel", {
                Position = UDim2.new(0, 6, 0, 0),
                Size = UDim2.new(1, -12, 1, 0),
                BackgroundTransparency = 1,
                Text = object33.text,
                TextSize = 15,
                Font = Enum.Font.Code,
                TextColor3 = Color3.fromRGB(210, 210, 210),
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = object33.main,
            })
        end

        local create = library_.Create
        local sub = object33.sub
        local text8 = sub and "TextButton" or "TextLabel"
        local textBox3 = {}
        local udim2 = UDim2.new
        local subpos = object33.subpos
        local subpos2 = subpos or 0
        local value44 = -6 - subpos2
        local sub2 = object33.sub
        local numberValue5 = sub2 and 2 or 3
        textBox3.Position = udim2(1, value44, 0, numberValue5)
        textBox3.SizeConstraint = Enum.SizeConstraint.RelativeYY
        textBox3.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        textBox3.BorderSizePixel = 0
        textBox3.TextSize = 15
        textBox3.Font = Enum.Font.Code
        textBox3.TextColor3 = Color3.fromRGB(160, 160, 160)
        textBox3.TextXAlignment = Enum.TextXAlignment.Right
        textBox3.Parent = object33.main
        local button2 = create(library_, text8, textBox3)

        if object33.sub then
            button2.AutoButtonColor = false
        end

        local sub3 = object33.sub
        local main2 = sub3 and button2 or object33.main
        local result20 = n4d7f148d62e823289507e5c67c750b9.new()

        local function match3(object34)
            local value45 = object34

            if object34:match("Mouse") then
                value45 = object34:gsub("Button", ""):gsub("Mouse", "M")
            elseif object34:match("Shift") or object34:match("Alt") or object34:match("Control") then
                value45 = object34:gsub("Left", "L"):gsub("Right", "R")
            end

            return value45:gsub("Control", "CTRL"):upper()
        end

        local function typeof2(enabled15)
            local value46 = nil
            if not enabled15 then
                return {}
            end
            local items19 = {}
            local next29 = next

            while true do
                local result21, value47 = next29(enabled15, value46)
                if result21 == nil then
                    break
                end
                value46 = result21
                local insert = table.insert
                local name = typeof(value47) == "string" and value47 or value47.Name
                insert(items19, match3(name))
            end

            return items19
        end

        local enabled16 = false
        giveTask(main2, object33)

        library_.unloadMaid:GiveTask(main2.InputEnded:connect(function(inputObject9)
            if inputObject9.UserInputType.Name == "MouseButton1" and not enabled16 then
                enabled16 = true
                library_.disableKeyBind = true
                button2.Text = "[...]"
                button2.Size = UDim2.new(0, -textService:GetTextSize(button2.Text, 16, Enum.Font.Code, Vector2.new(9000000000, 9000000000)).X, 0, 16)
                button2.TextColor3 = library_.flags.menuAccentColor
                local items20 = {}
                local items21 = {}

                result20.keybindLoop = runService.Heartbeat:Connect(function()
                    local next210 = next
                    local keysPressed, value48 = userInputService:GetKeysPressed()

                    for item8, inputObject10 in next210, keysPressed, value48 do
                        local result22 = match3(inputObject10.KeyCode.Name)

                        if result22 == "BACKSPACE" then
                            result20.keybindLoop = nil
                            object33:SetKeys("none")
                            return
                        end

                        if not table.find(items20, result22) then
                            table.insert(items20, result22)
                            table.insert(items21, inputObject10.KeyCode)
                        end
                    end

                    local next32 = next
                    local mouseButtonsPressed, value49 = userInputService:GetMouseButtonsPressed()

                    for item9, inputObject11 in next32, mouseButtonsPressed, value49 do
                        local result23 = match3(inputObject11.UserInputType.Name)

                        if not object33.nomouse and table.find(items13, inputObject11.UserInputType) and not table.find(items20, result23) then
                            table.insert(items20, result23)
                            table.insert(items21, inputObject11.UserInputType)
                        end
                    end

                    button2.Text = "[" .. table.concat(items20, "+") .. "]"

                    if #items20 == 3 then
                        result20.keybindLoop = nil
                    end
                end)

                task.wait(0.05)

                result20.onInputEnded = userInputService.InputEnded:Connect(function(input)
                    if input.UserInputType ~= Enum.UserInputType.Keyboard and not input.UserInputType.Name:find("MouseButton") then
                        return
                    end
                    result20.keybindLoop = nil
                    result20.onInputEnded = nil
                    object33:SetKeys(items21)
                    library_.disableKeyBind = false
                    task.wait(0.2)
                    enabled16 = false
                end)
            end
        end))

        local function getKeysPressed()
            local numberValue6 = 0
            local next211 = next
            local keysPressed, value50 = userInputService:GetKeysPressed()

            for item10, inputObject12 in next211, keysPressed, value50 do
                if table.find(object33.keys, inputObject12.KeyCode) then
                    numberValue6 = numberValue6 + 1
                end
            end

            local next33 = next
            local mouseButtonsPressed, value51 = userInputService:GetMouseButtonsPressed()

            for item11, inputObject13 in next33, mouseButtonsPressed, value51 do
                if table.find(object33.keys, inputObject13.UserInputType) then
                    numberValue6 = numberValue6 + 1
                end
            end

            local enabled17 = numberValue6 == #object33.keys
            return enabled17
        end

        local enabled18 = false

        object33.SetKeys = function(object35, argument26)
            local value52 = nil
            local value53 = argument26

            if typeof(argument26) == "string" then
                value53 = {argument26}
            end

            local value54 = value53

            if not value53 then
                local items22 = {}
                value54 = items22
                local key = object33.key ~= "none" and object33.key or nil
                items22[1] = key
            end

            local value55 = value54
            local next212 = next

            while true do
                local result24, value56 = next212(value55, value52)
                if result24 == nil then
                    break
                end
                value52 = result24

                if typeof(value56) == "string" and value56 ~= "none" then
                    if value56:find("MouseButton") then
                        value55[result24] = Enum.UserInputType[value56]
                    else
                        value55[result24] = Enum.KeyCode[value56]
                    end
                end
            end

            button2.TextColor3 = Color3.fromRGB(160, 160, 160)

            if conn3 then
                conn3:Disconnect()
                conn3 = nil
                library_.flags[object33.flag] = false
                object33.callback(true, 0)
            end

            object35.keys = value55

            if object35.keys[1] ~= "Backspace" and #object35.keys ~= 0 then
                if object35.parentFlag and object35.key ~= "none" and library_.flags[object35.parentFlag] then
                    metaBreakpoint:AddText(object35.text)
                end

                local result25 = typeof2(object35.keys)
                button2.Text = "[" .. table.concat(result25, "+") .. "]"
                object35.key = table.concat(result25, "+")
            else
                object35.key = "none"
                button2.Text = "[NONE]"

                if #object35.keys ~= 0 then
                    metaBreakpoint:RemoveText(object35.text)
                end
            end

            button2.Size = UDim2.new(0, -textService:GetTextSize(button2.Text, 16, Enum.Font.Code, Vector2.new(9000000000, 9000000000)).X, 0, 16)

            if object35.key == "none" then
                result20.onKeyPress = nil
                result20.onKeyRelease = nil
            else
                result20.onKeyPress = library_.OnKeyPress:Connect(function()
                    if library_.disableKeyBind or #object33.keys == 0 or enabled18 then
                        return
                    end

                    if not getKeysPressed() then
                        return
                    end
                    enabled18 = true

                    if object33.mode == "toggle" then
                        local flags = library_.flags
                        local enabled19 = object33.flag
                        local value57

                        if library_.flags[object33.flag] then
                            value57 = false
                        else
                            value57 = true
                        end

                        flags[enabled19] = value57
                        object33.callback(library_.flags[object33.flag], 0)
                    else
                        library_.flags[object33.flag] = true

                        if conn3 then
                            conn3:Disconnect()
                            conn3 = nil
                            object33.callback(true, 0)
                        end

                        conn3 = library_:AddConnection(runService.Heartbeat, function(argument27)
                            if not userInputService:GetFocusedTextBox() then
                                object33.callback(nil, argument27)
                            end
                        end)
                    end
                end)

                result20.onKeyRelease = library_.OnKeyRelease:Connect(function()
                    if enabled18 and not getKeysPressed() then
                        enabled18 = false
                    end

                    if object33.mode ~= "hold" then
                        return
                    end

                    if object33.key == "none" then
                        return
                    end

                    if not getKeysPressed() and conn3 then
                        conn3:Disconnect()
                        conn3 = nil
                        library_.flags[object33.flag] = false
                        object33.callback(true, 0)
                    end
                end)
            end
        end

        object33:SetKeys()
    end

    local function init6(slider, parent)
        slider.hasInit = true

        if slider.sub then
            slider.main = slider:getMain()
        else
            local create = library_.Create
            local guiObj = {LayoutOrder = slider.position}
            local udim2 = UDim2.new
            local textpos = slider.textpos
            local numberValue7 = textpos and 24 or 40
            guiObj.Size = udim2(1, 0, 0, numberValue7)
            guiObj.BackgroundTransparency = 1
            guiObj.Parent = parent
            slider.main = create(library_, "Frame", guiObj)
        end

        local create = library_.Create
        local guiObj3 = {}
        local udim2 = UDim2.new
        local sub = slider.sub
        local numberValue8 = sub and 22

        if not numberValue8 then
            local textpos = slider.textpos
            numberValue8 = textpos and 4
        end

        if not numberValue8 then
            numberValue8 = 20
        end

        guiObj3.Position = udim2(0, 6, 0, numberValue8)
        guiObj3.Size = UDim2.new(1, -12, 0, 16)
        guiObj3.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        guiObj3.BorderColor3 = Color3.new()
        guiObj3.Parent = slider.main
        slider.slider = create(library_, "Frame", guiObj3)

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2454009026",
            ImageColor3 = Color3.new(),
            ImageTransparency = 0.8,
            Parent = slider.slider,
        })

        slider.fill = library_:Create("Frame", {
            BackgroundColor3 = library_.flags.menuAccentColor,
            BorderSizePixel = 0,
            Parent = slider.slider,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.fromRGB(60, 60, 60),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = slider.slider,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.new(0, 1, 0, 1),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.new(),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = slider.slider,
        })

        local create2 = library_.Create
        local textBox4 = {}
        local udim22 = UDim2.new
        local sub2 = slider.sub
        local numberValue9 = (sub2 or slider.textpos) and 0.5 or 0
        local sub3 = slider.sub
        local numberValue10 = (sub3 or slider.textpos) and 0 or 6
        textBox4.Position = udim22(numberValue9, numberValue10, 0, 0)
        local udim23 = UDim2.new
        local sub4 = slider.sub
        local numberValue11 = (sub4 or slider.textpos) and 14 or 18
        textBox4.Size = udim23(0, 0, 0, numberValue11)
        textBox4.BackgroundTransparency = 1
        local text9 = slider.text == "nil" and "" or slider.text .. ": "
        textBox4.Text = text9 .. slider.value .. slider.suffix
        local sub5 = slider.sub
        local textSize = (sub5 or slider.textpos) and 14 or 15
        textBox4.TextSize = textSize
        textBox4.Font = Enum.Font.Code
        textBox4.TextColor3 = Color3.fromRGB(210, 210, 210)
        local textXAlignment = Enum.TextXAlignment
        local sub6 = slider.sub
        local text10 = (sub6 or slider.textpos) and "Center" or "Left"
        textBox4.TextXAlignment = textXAlignment[text10]
        local sub7 = slider.sub
        local slider2 = (sub7 or slider.textpos) and slider.slider or slider.main
        textBox4.Parent = slider2
        slider.title = create2(library_, "TextBox", textBox4)
        table.insert(library_.theme, slider.fill)

        library_:Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(115, 115, 115)),
                ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
            }),
            Rotation = -90,
            Parent = slider.fill,
        })

        if slider.min >= 0 then
            slider.fill.Size = UDim2.new((slider.value - slider.min) / (slider.max - slider.min), 0, 1, 0)
        else
            slider.fill.Position = UDim2.new((0 - slider.min) / (slider.max - slider.min), 0, 0, 0)
            slider.fill.Size = UDim2.new(slider.value / (slider.max - slider.min), 0, 1, 0)
        end

        local value58 = nil

        library_.unloadMaid:GiveTask(slider.title.Focused:connect(function()
            if not value58 then
                slider.title:ReleaseFocus()
                local title = slider.title
                local text11 = slider.text == "nil" and "" or slider.text .. ": "
                title.Text = text11 .. slider.value .. slider.suffix
            end
        end))

        library_.unloadMaid:GiveTask(slider.title.FocusLost:connect(function()
            slider.slider.BorderColor3 = Color3.new()

            if value58 then
                if tonumber(slider.title.Text) then
                    slider:SetValue(tonumber(slider.title.Text))
                else
                    local title = slider.title
                    local text12 = slider.text == "nil" and "" or slider.text .. ": "
                    title.Text = text12 .. slider.value .. slider.suffix
                end
            end

            value58 = false
        end))

        local sub8 = slider.sub
        local slider3 = (sub8 or slider.textpos) and slider.slider or slider.main

        library_.unloadMaid:GiveTask(slider3.InputBegan:connect(function(inputObject14)
            if inputObject14.UserInputType.Name == "MouseButton1" then
                if not userInputService:IsKeyDown(Enum.KeyCode.LeftControl) and not userInputService:IsKeyDown(Enum.KeyCode.RightControl) then
                    library_.slider = slider
                    slider.slider.BorderColor3 = library_.flags.menuAccentColor
                    slider:SetValue(slider.min + (inputObject14.Position.X - slider.slider.AbsolutePosition.X) / slider.slider.AbsoluteSize.X * (slider.max - slider.min))
                else
                    value58 = true
                    slider.title:CaptureFocus()
                end
            end

            if inputObject14.UserInputType.Name == "MouseMovement" then
                if not library_.warning and not library_.slider then
                    slider.slider.BorderColor3 = library_.flags.menuAccentColor
                end

                if slider.tip then
                    library_.tooltip.Text = slider.tip
                end
            end
        end))

        giveTask(slider3, slider)

        library_.unloadMaid:GiveTask(slider3.InputEnded:connect(function(inputObject15)
            if inputObject15.UserInputType.Name == "MouseMovement" and slider ~= library_.slider then
                slider.slider.BorderColor3 = Color3.new()
            end
        end))

        if slider.parent then
            local parent2 = slider.slider.Parent

            slider.parent.onStateChanged:Connect(function(argument28)
                local slider4 = slider.slider
                local parent3 = argument28 and parent2 or nil
                slider4.Parent = parent3
            end)
        end

        local tweenInfo = TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        slider.SetValue = function(object36, argument29, enabled20)
            local value = argument29 or object36.value
            local value210 = value
            local result26 = library_.round(value210, slider.float)
            local value2 = math.clamp(result26, object36.min, object36.max)

            if object36.min >= 0 then
                tweenService:Create(slider.fill, tweenInfo, {
                    Size = UDim2.new((value2 - object36.min) / (object36.max - object36.min), 0, 1, 0),
                }):Play()
            else
                tweenService:Create(slider.fill, tweenInfo, {
                    Size = UDim2.new(value2 / (object36.max - object36.min), 0, 1, 0),
                    Position = UDim2.new((0 - object36.min) / (object36.max - object36.min), 0, 0, 0),
                }):Play()
            end

            library_.flags[object36.flag] = value2
            object36.value = value2
            local title = slider.title
            local text13 = slider.text == "nil" and "" or slider.text .. ": "
            local format = string.format
            local text14 = slider.float == 1 and "%d" or "%.02f"
            title.Text = text13 .. format(text14, slider.value) .. slider.suffix

            if not enabled20 then
                task.spawn(object36.callback, value2)
            end

            library_.OnFlagChanged:Fire(object36)
        end

        task.defer(function()
            if library_ then
                slider:SetValue(slider.value)
            end
        end)
    end

    local function init7(popup, parent)
        local value59 = nil
        popup.hasInit = true

        if popup.sub then
            popup.main = popup:getMain()
            popup.main.Size = UDim2.new(1, 0, 0, 48)
        else
            local create = library_.Create
            local guiObj4 = {LayoutOrder = popup.position}
            local udim2 = UDim2.new
            local numberValue12 = popup.text == "nil" and 30 or 48
            guiObj4.Size = udim2(1, 0, 0, numberValue12)
            guiObj4.BackgroundTransparency = 1
            guiObj4.Parent = parent
            popup.main = create(library_, "Frame", guiObj4)

            if popup.text ~= "nil" then
                library_:Create("TextLabel", {
                    Position = UDim2.new(0, 6, 0, 0),
                    Size = UDim2.new(1, -12, 0, 18),
                    BackgroundTransparency = 1,
                    Text = popup.text,
                    TextSize = 15,
                    Font = Enum.Font.Code,
                    TextColor3 = Color3.fromRGB(210, 210, 210),
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = popup.main,
                })
            end
        end

        if popup.playerOnly then
            library_.OnLoad:Connect(function()
                popup.values = {}
                local next213 = next
                local players, value60 = players2:GetPlayers()

                for item12, value61 in next213, players, value60 do
                    if value61 ~= localPlayer2 then
                        popup:AddValue(value61.Name)
                    end
                end

                library_.unloadMaid:GiveTask(players2.PlayerAdded:Connect(function(player)
                    popup:AddValue(player.Name)
                end))

                library_.unloadMaid:GiveTask(players2.PlayerRemoving:Connect(function(player)
                    popup:RemoveValue(player.Name)
                end))
            end)
        end

        local function insert2()
            local value62 = nil
            local items23 = {}

            if popup.playerOnly and popup.multiselect then
                local next214 = next
                local values = popup.values

                while true do
                    local result27 = next214(values, value62)
                    if result27 == nil then
                        break
                    end
                    value62 = result27

                    if popup.value[result27] then
                        table.insert(items23, tostring(result27))
                    end
                end
            else
                local next215 = next
                local values = popup.values

                while true do
                    local result28, value63 = next215(values, value62)
                    if result28 == nil then
                        break
                    end
                    value62 = result28

                    if popup.value[value63] then
                        table.insert(items23, tostring(value63))
                    end
                end
            end

            return table.concat(items23, ", ")
        end

        local create = library_.Create
        local textBox5 = {}
        local udim2 = UDim2.new
        local enabled21 = popup.text == "nil"

        if enabled21 then
            if popup.sub then
                enabled21 = false
            else
                enabled21 = true
            end
        end

        if enabled21 then
            enabled21 = 4
        end

        if not enabled21 then
            enabled21 = 22
        end

        textBox5.Position = udim2(0, 6, 0, enabled21)
        textBox5.Size = UDim2.new(1, -12, 0, 22)
        textBox5.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        textBox5.BorderColor3 = Color3.new()
        textBox5.Active = false
        textBox5.ClearTextOnFocus = false
        local value = typeof(popup.value) == "string" and popup.value or insert2()
        textBox5.Text = " " .. value
        textBox5.TextSize = 15
        textBox5.Font = Enum.Font.Code
        textBox5.TextColor3 = Color3.new(1, 1, 1)
        textBox5.TextXAlignment = Enum.TextXAlignment.Left
        textBox5.TextTruncate = Enum.TextTruncate.AtEnd
        textBox5.Parent = popup.main
        popup.listvalue = create(library_, "TextBox", textBox5)

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2454009026",
            ImageColor3 = Color3.new(),
            ImageTransparency = 0.8,
            Parent = popup.listvalue,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.fromRGB(60, 60, 60),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = popup.listvalue,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.new(0, 1, 0, 1),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.new(),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = popup.listvalue,
        })

        popup.arrow = library_:Create("ImageLabel", {
            Position = UDim2.new(1, -16, 0, 7),
            Size = UDim2.new(0, 8, 0, 8),
            Rotation = 90,
            BackgroundTransparency = 1,
            Image = "rbxassetid://4918373417",
            ImageColor3 = Color3.new(1, 1, 1),
            ScaleType = Enum.ScaleType.Fit,
            ImageTransparency = 0.4,
            Parent = popup.listvalue,
        })

        popup.holder = library_:Create("TextButton", {
            ZIndex = 4,
            BackgroundColor3 = Color3.fromRGB(40, 40, 40),
            BorderColor3 = Color3.new(),
            Text = "",
            TextColor3 = Color3.fromRGB(255, 255, 255),
            AutoButtonColor = false,
            Visible = false,
            Parent = library_.base,
        })

        popup.content = library_:Create("ScrollingFrame", {
            ZIndex = 4,
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100),
            ScrollBarThickness = 6,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            VerticalScrollBarInset = Enum.ScrollBarInset.Always,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Parent = popup.holder,
        })

        library_:Create("ImageLabel", {
            ZIndex = 4,
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.fromRGB(60, 60, 60),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = popup.holder,
        })

        library_:Create("ImageLabel", {
            ZIndex = 4,
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.new(0, 1, 0, 1),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.new(),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = popup.holder,
        })

        local tween = library_:Create("UIListLayout", {Padding = UDim.new(0, 2), Parent = popup.content})

        library_:Create("UIPadding", {
            PaddingTop = UDim.new(0, 4),
            PaddingLeft = UDim.new(0, 4),
            Parent = popup.content,
        })

        local numberValue13 = 0

        local function udim222(argument30)
            local holder = popup.holder
            local udim22 = UDim2.new
            local value64 = popup.listvalue.AbsoluteSize.X
            local value65 = argument30 or numberValue13
            local value66 = popup.max < value65 and -2 + popup.max * 22 or tween.AbsoluteContentSize.Y
            holder.Size = udim22(0, value64, 0, 8 + value66)
            popup.content.CanvasSize = UDim2.new(0, 0, 0, 8 + tween.AbsoluteContentSize.Y)
        end

        library_.unloadMaid:GiveTask(tween.Changed:Connect(function()
            udim222()
        end))

        local sub = popup.sub
        local listvalue = sub and popup.listvalue or popup.main
        local enabled22 = false

        library_.unloadMaid:GiveTask(popup.listvalue.Focused:Connect(function()
            enabled22 = true
        end))

        library_.unloadMaid:GiveTask(popup.listvalue.FocusLost:Connect(function()
            enabled22 = false
        end))

        library_.unloadMaid:GiveTask(popup.listvalue:GetPropertyChangedSignal("Text"):Connect(function()
            local value67 = nil
            if not enabled22 then
                return
            end
            local text = popup.listvalue.Text
            local text22 = text

            if text:sub(1, 1) ~= " " then
                local text2 = " " .. text
                text22 = text2
                popup.listvalue.Text = text2
                popup.listvalue.CursorPosition = 2
            end

            local lowerStr = string.lower(text22:sub(2))
            local numberValue14 = 0
            local next216 = next
            local labels = popup.labels

            while true do
                local result29, value68 = next216(labels, value67)
                if result29 == nil then
                    break
                end
                value67 = result29

                if string.find(string.lower(result29), lowerStr) then
                    numberValue14 = numberValue14 + 1
                    value68.Visible = true
                else
                    value68.Visible = false
                end
            end

            udim222(numberValue14)
        end))

        library_.unloadMaid:GiveTask(popup.listvalue.InputBegan:connect(function(inputObject16)
            if inputObject16.UserInputType.Name == "MouseButton1" then
                if library_.popup == popup then
                    library_.popup:Close()
                    return
                end

                if library_.popup then
                    library_.popup:Close()
                end

                popup.arrow.Rotation = -90
                popup.open = true
                popup.holder.Visible = true
                local absolutePosition = popup.main.AbsolutePosition
                local holder = popup.holder
                local udim22 = UDim2.new
                local value69 = absolutePosition.X + 6
                local value70 = absolutePosition.Y
                local enabled23 = popup.text == "nil"

                if enabled23 then
                    if popup.sub then
                        enabled23 = false
                    else
                        enabled23 = true
                    end
                end

                if enabled23 then
                    enabled23 = 66
                end

                if not enabled23 then
                    enabled23 = 84
                end

                holder.Position = udim22(0, value69, 0, value70 + enabled23)
                library_.popup = popup
                popup.listvalue.BorderColor3 = library_.flags.menuAccentColor
                popup.listvalue:CaptureFocus()
                local listvalue2 = popup.listvalue
                local len = string.len
                local value2 = typeof(popup.value) == "string" and popup.value or insert2() or popup.value
                listvalue2.CursorPosition = len(value2) + 2

                if popup.multiselect then
                    popup.listvalue.Text = " "
                end
            end

            if inputObject16.UserInputType.Name == "MouseMovement" and not library_.warning and not library_.slider then
                popup.listvalue.BorderColor3 = library_.flags.menuAccentColor
            end
        end))

        library_.unloadMaid:GiveTask(popup.listvalue.InputEnded:connect(function(inputObject17)
            if inputObject17.UserInputType.Name == "MouseMovement" and not popup.open then
                popup.listvalue.BorderColor3 = Color3.new()
            end
        end))

        library_.unloadMaid:GiveTask(listvalue.InputBegan:connect(function(inputObject18)
            if inputObject18.UserInputType.Name == "MouseMovement" and popup.tip then
                library_.tooltip.Text = popup.tip
            end
        end))

        giveTask(listvalue, popup)

        popup.AddValue = function(object37, key7, enabled24)
            if object37.labels[key7] then
                return
            end
            local enabled25 = enabled24

            if not enabled24 then
                local playerOnly = popup.playerOnly
                enabled25 = playerOnly and false
            end

            local enabled32 = enabled25
            numberValue13 = numberValue13 + 1

            if object37.multiselect then
                object37.values[key7] = enabled32
            elseif not table.find(object37.values, key7) then
                table.insert(object37.values, key7)
            end

            local create2 = library_.Create

            local textBox6 = {
                ZIndex = 4,
                Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                Text = key7,
                TextSize = 15,
                Font = Enum.Font.Code,
            }

            local multiselect = object37.multiselect
            local textTransparency = multiselect

            if multiselect then
                local value71 = object37.value[key7]
                textTransparency = value71 and 1 or 0
            end

            if not textTransparency then
                textTransparency = object37.value == key7 and 1
            end

            if not textTransparency then
                textTransparency = 0
            end

            textBox6.TextTransparency = textTransparency
            textBox6.TextColor3 = Color3.fromRGB(210, 210, 210)
            textBox6.TextXAlignment = Enum.TextXAlignment.Left
            textBox6.Parent = popup.content
            local textLabel = create2(library_, "TextLabel", textBox6)
            object37.labels[key7] = textLabel
            local create3 = library_.Create

            local items24 = {
                ZIndex = 4,
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 0.8,
                Text = " " .. key7,
                TextSize = 15,
                Font = Enum.Font.Code,
                TextColor3 = library_.flags.menuAccentColor,
                TextXAlignment = Enum.TextXAlignment.Left,
            }

            local multiselect2 = object37.multiselect
            local visible = multiselect2 and object37.value[key7] or object37.value == key7
            items24.Visible = visible
            items24.Parent = textLabel
            local textLabel2 = create3(library_, "TextLabel", items24)
            table.insert(library_.theme, textLabel2)

            library_.unloadMaid:GiveTask(textLabel.InputBegan:connect(function(inputObject19)
                if inputObject19.UserInputType.Name == "MouseButton1" then
                    if object37.multiselect then
                        local value2 = object37.value
                        local value72

                        if object37.value[key7] then
                            value72 = false
                        else
                            value72 = true
                        end

                        value2[key7] = value72
                        object37:SetValue(object37.value)
                        object37.listvalue.Text = " "
                        object37.listvalue.CursorPosition = 2
                        object37.listvalue:CaptureFocus()
                    else
                        object37:SetValue(key7)
                        object37:Close()
                    end
                end
            end))
        end

        local next217 = next
        local values = popup.values

        while true do
            local result30, value73 = next217(values, value59)
            if result30 == nil then
                break
            end
            value59 = result30
            local addValue = popup.AddValue
            local tostring2 = tostring
            local value74 = typeof(result30) == "number" and value73 or result30
            addValue(popup, tostring2(value74))
        end

        popup.RemoveValue = function(customEvent, key8)
            local value75 = customEvent.labels[key8]

            if value75 then
                value75:Destroy()
                customEvent.labels[key8] = nil
                numberValue13 = numberValue13 - 1

                if customEvent.multiselect then
                    customEvent.values[key8] = nil
                    customEvent:SetValue(customEvent.value)
                else
                    table.remove(customEvent.values, table.find(customEvent.values, key8))

                    if customEvent.value == key8 then
                        local setValue = customEvent.SetValue
                        local value76 = customEvent.values[1]
                        local text15 = value76 or ""
                        setValue(customEvent, text15)

                        if not customEvent.values[1] then
                            popup.listvalue.Text = ""
                        end
                    end
                end
            end
        end

        popup.SetValue = function(object38, argument31, enabled26)
            local value77 = nil
            local value78 = argument31

            if object38.multiselect and typeof(argument31) ~= "table" then
                local items25 = {}
                value78 = items25
                local next218 = next
                local values2 = object38.values

                while true do
                    local result31, value79 = next218(values2, value77)
                    if result31 == nil then
                        break
                    end
                    value77 = result31
                    items25[value79] = false
                end

                value77 = nil
            end

            if not value78 then
                return
            end
            local multiselect = object38.multiselect
            local enabled27 = multiselect and value78

            if not enabled27 then
                local values2 = object38.values
                local result32 = table.find(object38.values, value78)
                local numberValue15 = result32 or 1
                enabled27 = values2[numberValue15]
            end

            object38.value = enabled27

            if object38.playerOnly and not object38.multiselect then
                object38.value = players2:FindFirstChild(value78)
            end

            if not object38.value then
                return
            end
            library_.flags[object38.flag] = object38.value
            local listvalue2 = popup.listvalue
            local multiselect2 = object38.multiselect
            local text16 = multiselect2 and insert2() or tostring(object38.value)
            listvalue2.Text = " " .. text16
            local next219 = next
            local labels = object38.labels

            while true do
                local result33, textBox7 = next219(labels, value77)
                if result33 == nil then
                    break
                end
                value77 = result33
                local multiselect3 = object38.multiselect
                local visible = multiselect3 and object38.value[result33] or object38.value == result33
                local textTransparency = visible and 1 or 0
                textBox7.TextTransparency = textTransparency

                if textBox7:FindFirstChild("TextLabel") then
                    textBox7.TextLabel.Visible = visible
                end
            end

            if not enabled26 then
                object38.callback(object38.value)
            end
        end

        task.defer(function()
            if library_ and not popup.noload then
                popup:SetValue(popup.value)
            end
        end)

        popup.Close = function(intConstrainedValue2)
            local value80 = nil
            library_.popup = nil
            popup.arrow.Rotation = 90
            intConstrainedValue2.open = false
            popup.holder.Visible = false
            popup.listvalue.BorderColor3 = Color3.new()
            popup.listvalue:ReleaseFocus()
            local listvalue2 = popup.listvalue
            local multiselect = intConstrainedValue2.multiselect
            local text17 = multiselect and insert2() or tostring(intConstrainedValue2.value)
            listvalue2.Text = " " .. text17
            local next220 = next
            local labels = popup.labels

            while true do
                local result34, value81 = next220(labels, value80)
                if result34 == nil then
                    break
                end
                value80 = result34
                value81.Visible = true
            end
        end

        return popup
    end

    local function init8(object39, parent)
        object39.hasInit = true
        local create = library_.Create
        local guiObj5 = {LayoutOrder = object39.position}
        local udim2 = UDim2.new
        local numberValue16 = object39.text == "nil" and 28 or 44
        guiObj5.Size = udim2(1, 0, 0, numberValue16)
        guiObj5.BackgroundTransparency = 1
        guiObj5.Parent = parent
        object39.main = create(library_, "Frame", guiObj5)

        if object39.text ~= "nil" then
            object39.title = library_:Create("TextLabel", {
                Position = UDim2.new(0, 6, 0, 0),
                Size = UDim2.new(1, -12, 0, 18),
                BackgroundTransparency = 1,
                Text = object39.text,
                TextSize = 15,
                Font = Enum.Font.Code,
                TextColor3 = Color3.fromRGB(210, 210, 210),
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = object39.main,
            })
        end

        local create2 = library_.Create
        local guiObj22 = {}
        local udim22 = UDim2.new
        local numberValue17 = object39.text == "nil" and 4 or 20
        guiObj22.Position = udim22(0, 6, 0, numberValue17)
        guiObj22.Size = UDim2.new(1, -12, 0, 20)
        guiObj22.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
        guiObj22.BorderColor3 = Color3.new()
        guiObj22.Parent = object39.main
        object39.holder = create2(library_, "Frame", guiObj22)

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2454009026",
            ImageColor3 = Color3.new(),
            ImageTransparency = 0.8,
            Parent = object39.holder,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.fromRGB(60, 60, 60),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = object39.holder,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.new(0, 1, 0, 1),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.new(),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = object39.holder,
        })

        local tween = library_:Create("TextBox", {
            Position = UDim2.new(0, 4, 0, 0),
            Size = UDim2.new(1, -4, 1, 0),
            BackgroundTransparency = 1,
            Text = "  " .. object39.value,
            TextSize = 15,
            Font = Enum.Font.Code,
            TextColor3 = Color3.new(1, 1, 1),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            ClearTextOnFocus = false,
            Parent = object39.holder,
        })

        library_.unloadMaid:GiveTask(tween.FocusLost:connect(function(argument32)
            object39.holder.BorderColor3 = Color3.new()
            object39:SetValue(tween.Text, argument32)
        end))

        library_.unloadMaid:GiveTask(tween.Focused:connect(function()
            object39.holder.BorderColor3 = library_.flags.menuAccentColor
        end))

        library_.unloadMaid:GiveTask(tween.InputBegan:connect(function(inputObject20)
            if inputObject20.UserInputType.Name == "MouseMovement" then
                if not library_.warning and not library_.slider then
                    object39.holder.BorderColor3 = library_.flags.menuAccentColor
                end

                if object39.tip then
                    library_.tooltip.Text = object39.tip
                end
            end
        end))

        giveTask(tween, object39)

        library_.unloadMaid:GiveTask(tween.InputEnded:connect(function(inputObject21)
            if inputObject21.UserInputType.Name == "MouseMovement" and not tween:IsFocused() then
                object39.holder.BorderColor3 = Color3.new()
            end
        end))

        object39.SetValue = function(intConstrainedValue3, object40, argument33)
            local value82 = object40

            if object40:gsub("%s+", "") == "" then
                value82 = ""
            end

            library_.flags[intConstrainedValue3.flag] = tostring(value82)
            intConstrainedValue3.value = tostring(value82)
            tween.Text = intConstrainedValue3.value
            intConstrainedValue3.callback(value82, argument33)
            library_.OnFlagChanged:Fire(intConstrainedValue3)
        end

        task.defer(function()
            if library_ then
                object39:SetValue(object39.value)
            end
        end)
    end

    local function create5(object41)
        local create = library_.Create
        local button3 = {ZIndex = 4}
        local udim2 = UDim2.new
        local trans = object41.trans
        local numberValue18 = trans and 200 or 184
        button3.Size = udim2(0, numberValue18, 0, 264)
        button3.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        button3.BorderColor3 = Color3.new()
        button3.AutoButtonColor = false
        button3.Visible = false
        button3.Parent = library_.base
        object41.mainHolder = create(library_, "TextButton", button3)

        object41.rgbBox = library_:Create("Frame", {
            Position = UDim2.new(0, 6, 0, 214),
            Size = UDim2.new(0, object41.mainHolder.AbsoluteSize.X - 12, 0, 20),
            BackgroundColor3 = Color3.fromRGB(57, 57, 57),
            BorderColor3 = Color3.new(),
            ZIndex = 5,
            Parent = object41.mainHolder,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2454009026",
            ImageColor3 = Color3.new(),
            ImageTransparency = 0.8,
            ZIndex = 6,
            Parent = object41.rgbBox,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.fromRGB(60, 60, 60),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            ZIndex = 6,
            Parent = object41.rgbBox,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.new(0, 1, 0, 1),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.new(),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            ZIndex = 6,
            Parent = object41.rgbBox,
        })

        local result35, value83, value84 = library_.round(object41.color)
        local result36 = table.concat({result35, value83, value84}, ",")

        object41.rgbInput = library_:Create("TextBox", {
            Position = UDim2.new(0, 4, 0, 0),
            Size = UDim2.new(1, -4, 1, 0),
            BackgroundTransparency = 1,
            Text = result36,
            TextSize = 14,
            Font = Enum.Font.Code,
            TextColor3 = Color3.new(1, 1, 1),
            TextXAlignment = Enum.TextXAlignment.Center,
            TextWrapped = true,
            ClearTextOnFocus = false,
            ZIndex = 6,
            Parent = object41.rgbBox,
        })

        object41.hexBox = object41.rgbBox:Clone()
        object41.hexBox.Position = UDim2.new(0, 6, 0, 238)
        object41.hexBox.Parent = object41.mainHolder
        object41.hexInput = object41.hexBox.TextBox

        library_:Create("ImageLabel", {
            ZIndex = 4,
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.fromRGB(60, 60, 60),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = object41.mainHolder,
        })

        library_:Create("ImageLabel", {
            ZIndex = 4,
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.new(0, 1, 0, 1),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.new(),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = object41.mainHolder,
        })

        local color, value85, value86 = Color3.toHSV(object41.color)
        local numberValue19 = color == 0 and 1 or color
        local value87 = numberValue19
        local value88 = value85 + 0.005
        local value89 = value86 - 0.005
        local value90 = nil
        local value91 = nil
        local value92 = nil
        local tween = nil

        if object41.trans then
            tween = library_:Create("ImageLabel", {
                ZIndex = 5,
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Image = "rbxassetid://2454009026",
                ImageColor3 = Color3.fromHSV(value87, 1, 1),
                Rotation = 180,
                Parent = library_:Create("ImageLabel", {
                    ZIndex = 4,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -6, 0, 6),
                    Size = UDim2.new(0, 10, 1, -60),
                    BorderColor3 = Color3.new(),
                    Image = "rbxassetid://4632082392",
                    ScaleType = Enum.ScaleType.Tile,
                    TileSize = UDim2.new(0, 5, 0, 5),
                    Parent = object41.mainHolder,
                }),
            })

            object41.transSlider = library_:Create("Frame", {
                ZIndex = 5,
                Position = UDim2.new(0, 0, object41.trans, 0),
                Size = UDim2.new(1, 0, 0, 2),
                BackgroundColor3 = Color3.fromRGB(38, 41, 65),
                BorderColor3 = Color3.fromRGB(255, 255, 255),
                Parent = tween,
            })

            library_.unloadMaid:GiveTask(tween.InputBegan:connect(function(inputObject22)
                if inputObject22.UserInputType.Name == "MouseButton1" then
                    value92 = true
                    object41:SetTrans(1 - (inputObject22.Position.Y - tween.AbsolutePosition.Y) / tween.AbsoluteSize.Y)
                end
            end))

            library_.unloadMaid:GiveTask(tween.InputEnded:connect(function(inputObject23)
                if inputObject23.UserInputType.Name == "MouseButton1" then
                    value92 = false
                end
            end))
        end

        local create2 = library_.Create

        local guiObj6 = {
            ZIndex = 4,
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 6, 1, -54),
        }

        local udim22 = UDim2.new
        local trans2 = object41.trans
        local numberValue20 = trans2 and -28 or -12
        guiObj6.Size = udim22(1, numberValue20, 0, 10)
        guiObj6.BackgroundColor3 = Color3.new(1, 1, 1)
        guiObj6.BorderColor3 = Color3.new()
        guiObj6.Parent = object41.mainHolder
        local frame = create2(library_, "Frame", guiObj6)

        library_:Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 0, 255)),
                ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 0, 255)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
                ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 255, 0)),
                ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 255, 0)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
            }),
            Parent = frame,
        })

        local tween2 = library_:Create("Frame", {
            ZIndex = 4,
            Position = UDim2.new(1 - value87, 0, 0, 0),
            Size = UDim2.new(0, 2, 1, 0),
            BackgroundColor3 = Color3.fromRGB(38, 41, 65),
            BorderColor3 = Color3.fromRGB(255, 255, 255),
            Parent = frame,
        })

        library_.unloadMaid:GiveTask(frame.InputBegan:connect(function(inputObject24)
            if inputObject24.UserInputType.Name == "MouseButton1" then
                value90 = true
                local duration = math.clamp((inputObject24.Position.X - frame.AbsolutePosition.X) / (frame.AbsolutePosition.X + frame.AbsoluteSize.X - frame.AbsolutePosition.X), 0, 0.995)
                object41:SetColor(Color3.fromHSV(1 - duration, value88, value89))
            end
        end))

        library_.unloadMaid:GiveTask(frame.InputEnded:connect(function(inputObject25)
            if inputObject25.UserInputType.Name == "MouseButton1" then
                value90 = false
            end
        end))

        local create3 = library_.Create
        local guiObj23 = {ZIndex = 4, Position = UDim2.new(0, 6, 0, 6)}
        local udim23 = UDim2.new
        local trans3 = object41.trans
        local numberValue21 = trans3 and -28 or -12
        guiObj23.Size = udim23(1, numberValue21, 1, -74)
        guiObj23.BackgroundColor3 = Color3.fromHSV(value87, 1, 1)
        guiObj23.BorderColor3 = Color3.new()
        guiObj23.Image = "rbxassetid://4155801252"
        guiObj23.ClipsDescendants = true
        guiObj23.Parent = object41.mainHolder
        local imageLabel = create3(library_, "ImageLabel", guiObj23)

        local tween3 = library_:Create("Frame", {
            ZIndex = 4,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(value88, 0, 1 - value89, 0),
            Size = UDim2.new(0, 4, 0, 4),
            Rotation = 45,
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            Parent = imageLabel,
        })

        library_.unloadMaid:GiveTask(imageLabel.InputBegan:connect(function(inputObject26)
            if inputObject26.UserInputType.Name == "MouseButton1" then
                value91 = true
                local value93 = imageLabel.AbsolutePosition.Y + imageLabel.AbsoluteSize.Y - imageLabel.AbsolutePosition.Y
                local duration2 = math.clamp((inputObject26.Position.X - imageLabel.AbsolutePosition.X) / (imageLabel.AbsolutePosition.X + imageLabel.AbsoluteSize.X - imageLabel.AbsolutePosition.X), 0.005, 1)
                local duration22 = math.clamp((inputObject26.Position.Y - imageLabel.AbsolutePosition.Y) / value93, 0, 0.995)
                object41:SetColor(Color3.fromHSV(value87, duration2, 1 - duration22))
            end
        end))

        library_:AddConnection(userInputService.InputChanged, function(target)
            if not value91 and not value90 and not value92 then
                return
            end

            if target.UserInputType.Name == "MouseMovement" then
                if value91 then
                    local value94 = imageLabel.AbsolutePosition.Y + imageLabel.AbsoluteSize.Y - imageLabel.AbsolutePosition.Y
                    local duration3 = math.clamp((target.Position.X - imageLabel.AbsolutePosition.X) / (imageLabel.AbsolutePosition.X + imageLabel.AbsoluteSize.X - imageLabel.AbsolutePosition.X), 0.005, 1)
                    local duration23 = math.clamp((target.Position.Y - imageLabel.AbsolutePosition.Y) / value94, 0, 0.995)
                    object41:SetColor(Color3.fromHSV(value87, duration3, 1 - duration23))
                elseif value90 then
                    local duration4 = math.clamp((target.Position.X - frame.AbsolutePosition.X) / (frame.AbsolutePosition.X + frame.AbsoluteSize.X - frame.AbsolutePosition.X), 0, 0.995)
                    object41:SetColor(Color3.fromHSV(1 - duration4, value88, value89))
                elseif value92 then
                    object41:SetTrans(1 - (target.Position.Y - tween.AbsolutePosition.Y) / tween.AbsoluteSize.Y)
                end
            end
        end)

        library_.unloadMaid:GiveTask(imageLabel.InputEnded:connect(function(inputObject27)
            if inputObject27.UserInputType.Name == "MouseButton1" then
                value91 = false
            end
        end))

        object41.hexInput.Text = object41.color:ToHex()

        library_.unloadMaid:GiveTask(object41.rgbInput.FocusLost:connect(function()
            local color2 = Color3.fromRGB(unpack(object41.rgbInput.Text:split(",")))
            return object41:SetColor(color2)
        end))

        library_.unloadMaid:GiveTask(object41.hexInput.FocusLost:connect(function()
            local color2 = Color3.fromHex(object41.hexInput.Text)
            return object41:SetColor(color2)
        end))

        object41.updateVisuals = function(argument34, object42)
            local result37, value95, value96 = object42:ToHSV()
            value87 = result37
            value88 = value95
            value89 = value96
            local duration5 = math.clamp(value87, 0, 1)
            local duration24 = math.clamp(value88, 0, 1)
            local duration32 = math.clamp(value89, 0, 1)
            value87 = duration5
            value88 = duration24
            value89 = duration32
            local numberValue22 = value87 == 0 and 1 or value87
            value87 = numberValue22
            imageLabel.BackgroundColor3 = Color3.fromHSV(value87, 1, 1)

            if object41.trans then
                local color2 = Color3.fromHSV(value87, 1, 1)
                tween.ImageColor3 = color2
            end

            tween2.Position = UDim2.new(1 - value87, 0, 0, 0)
            tween3.Position = UDim2.new(value88, 0, 1 - value89, 0)
            local color2 = Color3.fromHSV(value87, value88, value89)
            local result38, value97, value98 = library_.round(color2)
            object41.hexInput.Text = color2:ToHex()
            object41.rgbInput.Text = table.concat({result38, value97, value98}, ",")
        end

        return object41
    end

    local function init9(popup, argument35)
        popup.hasInit = true

        if popup.sub then
            popup.main = popup:getMain()
        else
            popup.main = library_:Create("Frame", {
                LayoutOrder = popup.position,
                Size = UDim2.new(1, 0, 0, 20),
                BackgroundTransparency = 1,
                Parent = argument35,
            })

            popup.title = library_:Create("TextLabel", {
                Position = UDim2.new(0, 6, 0, 0),
                Size = UDim2.new(1, -12, 1, 0),
                BackgroundTransparency = 1,
                Text = popup.text,
                TextSize = 15,
                Font = Enum.Font.Code,
                TextColor3 = Color3.fromRGB(210, 210, 210),
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = popup.main,
            })
        end

        local create = library_.Create
        local sub = popup.sub
        local text18 = sub and "TextButton" or "Frame"
        local guiObj7 = {}
        local udim2 = UDim2.new
        local subpos = popup.subpos
        local subpos22 = subpos or 0
        guiObj7.Position = udim2(1, -subpos22 - 24, 0, 4)
        guiObj7.Size = UDim2.new(0, 18, 0, 12)
        guiObj7.SizeConstraint = Enum.SizeConstraint.RelativeYY
        guiObj7.BackgroundColor3 = popup.color
        guiObj7.BorderColor3 = Color3.new()
        guiObj7.Parent = popup.main
        popup.visualize = create(library_, text18, guiObj7)

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2454009026",
            ImageColor3 = Color3.new(),
            ImageTransparency = 0.6,
            Parent = popup.visualize,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.fromRGB(60, 60, 60),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = popup.visualize,
        })

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.new(0, 1, 0, 1),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.new(),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = popup.visualize,
        })

        local sub2 = popup.sub
        local visualize = sub2 and popup.visualize or popup.main

        if popup.sub then
            popup.visualize.Text = ""
            popup.visualize.AutoButtonColor = false
        end

        library_.unloadMaid:GiveTask(visualize.InputBegan:connect(function(inputObject28)
            if inputObject28.UserInputType.Name == "MouseButton1" then
                if not popup.mainHolder then
                    create5(popup)
                end

                if library_.popup == popup then
                    library_.popup:Close()
                    return
                end

                if library_.popup then
                    library_.popup:Close()
                end

                popup.open = true
                local absolutePosition = popup.main.AbsolutePosition
                local mainHolder = popup.mainHolder
                local udim22 = UDim2.new
                local value99 = absolutePosition.X + 36
                local trans = popup.trans
                local numberValue23 = trans and -16 or 0
                mainHolder.Position = udim22(0, value99 + numberValue23, 0, absolutePosition.Y + 56)
                popup.mainHolder.Visible = true
                library_.popup = popup
                popup.visualize.BorderColor3 = library_.flags.menuAccentColor
            end

            if inputObject28.UserInputType.Name == "MouseMovement" then
                if not library_.warning and not library_.slider then
                    popup.visualize.BorderColor3 = library_.flags.menuAccentColor
                end

                if popup.tip then
                    library_.tooltip.Text = popup.tip
                end
            end
        end))

        giveTask(visualize, popup)

        library_.unloadMaid:GiveTask(visualize.InputEnded:connect(function(inputObject29)
            if inputObject29.UserInputType.Name == "MouseMovement" and not popup.open then
                popup.visualize.BorderColor3 = Color3.new()
            end
        end))

        popup.SetColor = function(object43, argument36, enabled28, enabled29)
            local color = argument36 or Color3.new(1, 1, 1)
            local color22 = color

            if object43.mainHolder then
                object43:updateVisuals(color22)
            end

            popup.visualize.BackgroundColor3 = color22
            library_.flags[object43.flag] = color22
            object43.color = color22

            if not enabled28 then
                task.spawn(object43.callback, color22)
            end

            if not enabled29 then
                library_.OnFlagChanged:Fire(object43)
            end
        end

        if popup.trans then
            popup.SetTrans = function(object44, value100, argument37)
                local clamp = math.clamp
                local numberValue24 = tonumber(value100)
                local numberValue25 = numberValue24 or 0
                local result39 = clamp(numberValue25, 0, 1)

                if object44.transSlider then
                    object44.transSlider.Position = UDim2.new(0, 0, result39, 0)
                end

                object44.trans = result39
                library_.flags[object44.flag .. "Transparency"] = 1 - result39
                task.spawn(object44.calltrans, result39)
            end

            popup:SetTrans(popup.trans)
        end

        task.defer(function()
            if library_ then
                popup:SetColor(popup.color)
            end
        end)

        popup.Close = function(object45)
            library_.popup = nil
            object45.open = false
            object45.mainHolder.Visible = false
            popup.visualize.BorderColor3 = Color3.new()
        end
    end

    library_.AddTab = function(object46, value101, argument38)
        local faceAnimatorService = {canInit = true, columns = {}, title = tostring(value101)}
        local insert = table.insert
        local tabs = object46.tabs
        local value102 = argument38 or #object46.tabs + 1
        insert(tabs, value102, faceAnimatorService)

        faceAnimatorService.AddColumn = function(object47)
            local faceAnimatorService2 = {
                sections = {},
                position = #object47.columns,
                canInit = true,
                tab = object47,
            }

            table.insert(object47.columns, faceAnimatorService2)

            faceAnimatorService2.AddSection = function(object48, value103)
                local faceAnimatorService22 = {
                    title = tostring(value103),
                    options = {},
                    canInit = true,
                    column = object48,
                }

                table.insert(object48.sections, faceAnimatorService22)

                faceAnimatorService22.AddLabel = function(object49, argument39)
                    local items26 = {
                        text = argument39,
                        section = object49,
                        type = "label",
                        position = #object49.options,
                    }

                    table.insert(object49.options, items26)

                    if library_.hasInit and object49.hasInit then
                        init(items26, object49.content)
                    else
                        items26.Init = init
                    end

                    return items26
                end

                faceAnimatorService22.AddDivider = function(object50, argument40, argument41)
                    local items27 = {
                        text = argument40,
                        tip = argument41,
                        section = object50,
                        type = "divider",
                        position = #object50.options,
                    }

                    table.insert(object50.options, items27)

                    if library_.hasInit and object50.hasInit then
                        init2(items27, object50.content)
                    else
                        items27.Init = init2
                    end

                    return items27
                end

                faceAnimatorService22.AddToggle = function(section, argument42)
                    local items28 = typeof(argument42) == "table" and argument42 or {}
                    local bodyPosition2 = items28
                    bodyPosition2.section = section
                    bodyPosition2.text = tostring(bodyPosition2.text)
                    local state = typeof(bodyPosition2.state) == "boolean" and bodyPosition2.state or false
                    bodyPosition2.state = state
                    bodyPosition2.default = bodyPosition2.state
                    local callback = typeof(bodyPosition2.callback) == "function" and bodyPosition2.callback or function() end
                    bodyPosition2.callback = callback
                    bodyPosition2.type = "toggle"
                    bodyPosition2.position = #section.options
                    local flagprefix = library_.flagprefix
                    local flagprefix2 = flagprefix or ""
                    local enabled30 = bodyPosition2.flag
                    local text = enabled30 or bodyPosition2.text
                    bodyPosition2.flag = flagprefix2 .. n440091b7051afb5de04e8074836c386(text)
                    bodyPosition2.subcount = 0
                    local tip = bodyPosition2.tip
                    local tip2 = tip and tostring(bodyPosition2.tip)
                    bodyPosition2.tip = tip2
                    local style = bodyPosition2.style == 2
                    bodyPosition2.style = style
                    local unsafe = bodyPosition2.unsafe
                    local unsafe2 = unsafe or false
                    bodyPosition2.unsafe = unsafe2
                    library_.flags[bodyPosition2.flag] = bodyPosition2.state
                    table.insert(section.options, bodyPosition2)
                    library_.options[bodyPosition2.flag] = bodyPosition2

                    bodyPosition2.AddColor = function(object51, argument43)
                        local items29 = typeof(argument43) == "table" and argument43 or {}
                        local value104 = items29
                        items29.sub = true
                        value104.subpos = object51.subcount * 24

                        value104.getMain = function(argument44)
                            return bodyPosition2.main
                        end

                        object51.subcount = object51.subcount + 1
                        return faceAnimatorService22:AddColor(value104)
                    end

                    bodyPosition2.AddBind = function(object52, argument45)
                        local items30 = typeof(argument45) == "table" and argument45 or {}
                        local value105 = items30
                        items30.sub = true
                        value105.subpos = object52.subcount * 24

                        value105.getMain = function(argument46)
                            return bodyPosition2.main
                        end

                        object52.subcount = object52.subcount + 1
                        return faceAnimatorService22:AddBind(value105)
                    end

                    bodyPosition2.AddList = function(object53, argument47)
                        local items31 = typeof(argument47) == "table" and argument47 or {}
                        local value106 = items31
                        items31.sub = true

                        value106.getMain = function(argument48)
                            return bodyPosition2.main
                        end

                        object53.subcount = object53.subcount + 1
                        return faceAnimatorService22:AddList(value106)
                    end

                    bodyPosition2.AddSlider = function(object54, argument49)
                        local items32 = typeof(argument49) == "table" and argument49 or {}
                        local animationRigData = items32
                        items32.sub = true

                        animationRigData.getMain = function(argument50)
                            return bodyPosition2.main
                        end

                        object54.subcount = object54.subcount + 1
                        animationRigData.parent = bodyPosition2
                        return faceAnimatorService22:AddSlider(animationRigData)
                    end

                    if library_.hasInit and section.hasInit then
                        init3(bodyPosition2, section.content)
                    else
                        bodyPosition2.Init = init3
                    end

                    return bodyPosition2
                end

                faceAnimatorService22.AddButton = function(section, argument51)
                    local items33 = typeof(argument51) == "table" and argument51 or {}
                    local bodyPosition3 = items33
                    bodyPosition3.section = section
                    bodyPosition3.text = tostring(bodyPosition3.text)
                    local callback = typeof(bodyPosition3.callback) == "function" and bodyPosition3.callback or function() end
                    bodyPosition3.callback = callback
                    bodyPosition3.type = "button"
                    bodyPosition3.position = #section.options
                    local flagprefix = library_.flagprefix
                    local flagprefix22 = flagprefix or ""
                    local enabled31 = bodyPosition3.flag
                    local text = enabled31 or bodyPosition3.text
                    bodyPosition3.flag = flagprefix22 .. n440091b7051afb5de04e8074836c386(text)
                    bodyPosition3.subcount = 0
                    local tip = bodyPosition3.tip
                    local tip2 = tip and tostring(bodyPosition3.tip)
                    bodyPosition3.tip = tip2
                    table.insert(section.options, bodyPosition3)
                    library_.options[bodyPosition3.flag] = bodyPosition3

                    bodyPosition3.AddBind = function(object55, argument52)
                        local items34 = typeof(argument52) == "table" and argument52 or {}
                        local value107 = items34
                        items34.sub = true
                        value107.subpos = object55.subcount * 24

                        value107.getMain = function(argument53)
                            bodyPosition3.main.Size = UDim2.new(1, 0, 0, 40)
                            return bodyPosition3.main
                        end

                        object55.subcount = object55.subcount + 1
                        return faceAnimatorService22:AddBind(value107)
                    end

                    bodyPosition3.AddColor = function(object56, argument54)
                        local items35 = typeof(argument54) == "table" and argument54 or {}
                        local value108 = items35
                        items35.sub = true
                        value108.subpos = object56.subcount * 24

                        value108.getMain = function(argument55)
                            bodyPosition3.main.Size = UDim2.new(1, 0, 0, 40)
                            return bodyPosition3.main
                        end

                        object56.subcount = object56.subcount + 1
                        return faceAnimatorService22:AddColor(value108)
                    end

                    bodyPosition3.AddButton = function(object57, argument56)
                        local items36 = typeof(argument56) == "table" and argument56 or {}
                        local animationRigData2 = items36
                        items36.sub = true
                        animationRigData2.subpos = object57.subcount * 24

                        animationRigData2.getMain = function(argument57)
                            return bodyPosition3.main
                        end

                        object57.subcount = object57.subcount + 1
                        animationRigData2.parent = bodyPosition3
                        faceAnimatorService22:AddButton(animationRigData2)
                        return bodyPosition3
                    end

                    bodyPosition3.SetText = function(argument58, text2)
                        bodyPosition3.title.Text = text2
                    end

                    if library_.hasInit and section.hasInit then
                        init4(bodyPosition3, section.content)
                    else
                        bodyPosition3.Init = init4
                    end

                    return bodyPosition3
                end

                faceAnimatorService22.AddBind = function(section, argument59)
                    local items37 = typeof(argument59) == "table" and argument59 or {}
                    local bodyPosition4 = items37
                    items37.section = section
                    bodyPosition4.text = tostring(bodyPosition4.text)
                    local key = bodyPosition4.key
                    local name = key and bodyPosition4.key.Name or bodyPosition4.key or "none"
                    bodyPosition4.key = name
                    local nomouse = typeof(bodyPosition4.nomouse) == "boolean" and bodyPosition4.nomouse or false
                    bodyPosition4.nomouse = nomouse
                    local mode = typeof(bodyPosition4.mode) == "string" and ((bodyPosition4.mode == "toggle" or bodyPosition4.mode == "hold") and bodyPosition4.mode) or "toggle"
                    bodyPosition4.mode = mode
                    local callback = typeof(bodyPosition4.callback) == "function" and bodyPosition4.callback or function() end
                    bodyPosition4.callback = callback
                    bodyPosition4.type = "bind"
                    bodyPosition4.position = #section.options
                    local flagprefix = library_.flagprefix
                    local flagprefix23 = flagprefix or ""
                    local enabled33 = bodyPosition4.flag
                    local text = enabled33 or bodyPosition4.text
                    bodyPosition4.flag = flagprefix23 .. n440091b7051afb5de04e8074836c386(text)
                    local tip = bodyPosition4.tip
                    local tip2 = tip and tostring(bodyPosition4.tip)
                    bodyPosition4.tip = tip2
                    table.insert(section.options, bodyPosition4)
                    library_.options[bodyPosition4.flag] = bodyPosition4

                    if library_.hasInit and section.hasInit then
                        init5(bodyPosition4, section.content)
                    else
                        bodyPosition4.Init = init5
                    end

                    return bodyPosition4
                end

                faceAnimatorService22.AddSlider = function(section, argument60)
                    local items38 = typeof(argument60) == "table" and argument60 or {}
                    local bodyPosition5 = items38
                    bodyPosition5.section = section
                    bodyPosition5.text = tostring(bodyPosition5.text)
                    local min = typeof(bodyPosition5.min) == "number" and bodyPosition5.min or 0
                    bodyPosition5.min = min
                    local max = typeof(bodyPosition5.max) == "number" and bodyPosition5.max or 0
                    bodyPosition5.max = max
                    local value = bodyPosition5.min < 0 and 0

                    if not value then
                        local clamp = math.clamp
                        local min2 = typeof(bodyPosition5.value) == "number" and bodyPosition5.value or bodyPosition5.min
                        value = clamp(min2, bodyPosition5.min, bodyPosition5.max)
                    end

                    bodyPosition5.value = value
                    bodyPosition5.default = bodyPosition5.value
                    local callback = typeof(bodyPosition5.callback) == "function" and bodyPosition5.callback or function() end
                    bodyPosition5.callback = callback
                    local float = typeof(bodyPosition5.value) == "number" and bodyPosition5.float or 1
                    bodyPosition5.float = float
                    local suffix = bodyPosition5.suffix
                    local suffix2 = suffix and tostring(bodyPosition5.suffix) or ""
                    bodyPosition5.suffix = suffix2
                    local textpos = bodyPosition5.textpos == 2
                    bodyPosition5.textpos = textpos
                    bodyPosition5.type = "slider"
                    bodyPosition5.position = #section.options
                    local flagprefix = library_.flagprefix
                    local flagprefix24 = flagprefix or ""
                    local enabled34 = bodyPosition5.flag
                    local text = enabled34 or bodyPosition5.text
                    bodyPosition5.flag = flagprefix24 .. n440091b7051afb5de04e8074836c386(text)
                    bodyPosition5.subcount = 0
                    local tip = bodyPosition5.tip
                    local tip2 = tip and tostring(bodyPosition5.tip)
                    bodyPosition5.tip = tip2
                    library_.flags[bodyPosition5.flag] = bodyPosition5.value
                    table.insert(section.options, bodyPosition5)
                    library_.options[bodyPosition5.flag] = bodyPosition5

                    bodyPosition5.AddColor = function(object58, argument61)
                        local items39 = typeof(argument61) == "table" and argument61 or {}
                        local value109 = items39
                        items39.sub = true
                        value109.subpos = object58.subcount * 24

                        value109.getMain = function(argument62)
                            return bodyPosition5.main
                        end

                        object58.subcount = object58.subcount + 1
                        return faceAnimatorService22:AddColor(value109)
                    end

                    bodyPosition5.AddBind = function(object59, argument63)
                        local items40 = typeof(argument63) == "table" and argument63 or {}
                        local value110 = items40
                        items40.sub = true
                        value110.subpos = object59.subcount * 24

                        value110.getMain = function(argument64)
                            return bodyPosition5.main
                        end

                        object59.subcount = object59.subcount + 1
                        return faceAnimatorService22:AddBind(value110)
                    end

                    if library_.hasInit and section.hasInit then
                        init6(bodyPosition5, section.content)
                    else
                        bodyPosition5.Init = init6
                    end

                    return bodyPosition5
                end

                faceAnimatorService22.AddList = function(section, argument65)
                    local value111 = nil
                    local items41 = typeof(argument65) == "table" and argument65 or {}
                    local bodyPosition6 = items41
                    bodyPosition6.section = section
                    bodyPosition6.text = tostring(bodyPosition6.text)
                    local values = typeof(bodyPosition6.values) == "table" and bodyPosition6.values or {}
                    bodyPosition6.values = values
                    local callback = typeof(bodyPosition6.callback) == "function" and bodyPosition6.callback or function() end
                    bodyPosition6.callback = callback
                    local multiselect = typeof(bodyPosition6.multiselect) == "boolean" and bodyPosition6.multiselect or false
                    bodyPosition6.multiselect = multiselect
                    local multiselect2 = bodyPosition6.multiselect
                    local value = multiselect2 and (typeof(bodyPosition6.value) == "table" and bodyPosition6.value or {})

                    if not value then
                        local tostring22 = tostring
                        local value2 = bodyPosition6.value
                        local value310 = value2 or bodyPosition6.values[1] or ""
                        value = tostring22(value310)
                    end

                    bodyPosition6.value = value

                    if bodyPosition6.multiselect then
                        local next221 = next
                        local values2 = bodyPosition6.values

                        while true do
                            local result40, value112 = next221(values2, value111)
                            if result40 == nil then
                                break
                            end
                            value111 = result40
                            bodyPosition6.value[value112] = false
                        end
                    end

                    local max = bodyPosition6.max
                    local max2 = max or 8
                    bodyPosition6.max = max2
                    bodyPosition6.open = false
                    bodyPosition6.type = "list"
                    bodyPosition6.position = #section.options
                    bodyPosition6.labels = {}
                    local flagprefix = library_.flagprefix
                    local flagprefix25 = flagprefix or ""
                    local enabled35 = bodyPosition6.flag
                    local text = enabled35 or bodyPosition6.text
                    bodyPosition6.flag = flagprefix25 .. n440091b7051afb5de04e8074836c386(text)
                    bodyPosition6.subcount = 0
                    local tip = bodyPosition6.tip
                    local tip2 = tip and tostring(bodyPosition6.tip)
                    bodyPosition6.tip = tip2
                    library_.flags[bodyPosition6.flag] = bodyPosition6.value
                    table.insert(section.options, bodyPosition6)
                    library_.options[bodyPosition6.flag] = bodyPosition6

                    bodyPosition6.AddValue = function(object60, key9, argument66)
                        if object60.multiselect then
                            object60.values[key9] = argument66
                        else
                            table.insert(object60.values, key9)
                        end
                    end

                    bodyPosition6.AddColor = function(object61, argument67)
                        local items42 = typeof(argument67) == "table" and argument67 or {}
                        local value113 = items42
                        items42.sub = true
                        value113.subpos = object61.subcount * 24

                        value113.getMain = function(argument68)
                            return bodyPosition6.main
                        end

                        object61.subcount = object61.subcount + 1
                        return faceAnimatorService22:AddColor(value113)
                    end

                    bodyPosition6.AddBind = function(object62, argument69)
                        local items43 = typeof(argument69) == "table" and argument69 or {}
                        local value114 = items43
                        items43.sub = true
                        value114.subpos = object62.subcount * 24

                        value114.getMain = function(argument70)
                            return bodyPosition6.main
                        end

                        object62.subcount = object62.subcount + 1
                        return faceAnimatorService22:AddBind(value114)
                    end

                    if library_.hasInit and section.hasInit then
                        init7(bodyPosition6, section.content)
                    else
                        bodyPosition6.Init = init7
                    end

                    return bodyPosition6
                end

                faceAnimatorService22.AddBox = function(section, argument71)
                    local items44 = typeof(argument71) == "table" and argument71 or {}
                    local bodyPosition7 = items44
                    items44.section = section
                    bodyPosition7.text = tostring(bodyPosition7.text)
                    local tostring23 = tostring
                    local value = bodyPosition7.value
                    local value211 = value or ""
                    bodyPosition7.value = tostring23(value211)
                    local callback = typeof(bodyPosition7.callback) == "function" and bodyPosition7.callback or function() end
                    bodyPosition7.callback = callback
                    bodyPosition7.type = "box"
                    bodyPosition7.position = #section.options
                    local flagprefix = library_.flagprefix
                    local flagprefix26 = flagprefix or ""
                    local enabled36 = bodyPosition7.flag
                    local text = enabled36 or bodyPosition7.text
                    bodyPosition7.flag = flagprefix26 .. n440091b7051afb5de04e8074836c386(text)
                    local tip = bodyPosition7.tip
                    local tip2 = tip and tostring(bodyPosition7.tip)
                    bodyPosition7.tip = tip2
                    library_.flags[bodyPosition7.flag] = bodyPosition7.value
                    table.insert(section.options, bodyPosition7)
                    library_.options[bodyPosition7.flag] = bodyPosition7

                    if library_.hasInit and section.hasInit then
                        init8(bodyPosition7, section.content)
                    else
                        bodyPosition7.Init = init8
                    end

                    return bodyPosition7
                end

                faceAnimatorService22.AddColor = function(section, argument72)
                    local items45 = typeof(argument72) == "table" and argument72 or {}
                    local bodyPosition8 = items45
                    bodyPosition8.section = section
                    bodyPosition8.text = tostring(bodyPosition8.text)
                    local color = typeof(bodyPosition8.color) == "table" and Color3.new(bodyPosition8.color[1], bodyPosition8.color[2], bodyPosition8.color[3]) or bodyPosition8.color or Color3.new(1, 1, 1)
                    bodyPosition8.color = color
                    local callback = typeof(bodyPosition8.callback) == "function" and bodyPosition8.callback or function() end
                    bodyPosition8.callback = callback
                    local calltrans = typeof(bodyPosition8.calltrans) == "function" and bodyPosition8.calltrans or bodyPosition8.calltrans == 1 and bodyPosition8.callback or function() end
                    bodyPosition8.calltrans = calltrans
                    bodyPosition8.open = false
                    bodyPosition8.default = bodyPosition8.color
                    bodyPosition8.trans = tonumber(bodyPosition8.trans)
                    bodyPosition8.subcount = 1
                    bodyPosition8.type = "color"
                    bodyPosition8.position = #section.options
                    local flagprefix = library_.flagprefix
                    local flagprefix27 = flagprefix or ""
                    local enabled37 = bodyPosition8.flag
                    local text = enabled37 or bodyPosition8.text
                    bodyPosition8.flag = flagprefix27 .. n440091b7051afb5de04e8074836c386(text)
                    local tip = bodyPosition8.tip
                    local tip2 = tip and tostring(bodyPosition8.tip)
                    bodyPosition8.tip = tip2
                    library_.flags[bodyPosition8.flag] = bodyPosition8.color
                    table.insert(section.options, bodyPosition8)
                    library_.options[bodyPosition8.flag] = bodyPosition8

                    bodyPosition8.AddColor = function(object63, argument73)
                        local items46 = typeof(argument73) == "table" and argument73 or {}
                        local value115 = items46
                        items46.sub = true
                        value115.subpos = object63.subcount * 24

                        value115.getMain = function(argument74)
                            return bodyPosition8.main
                        end

                        object63.subcount = object63.subcount + 1
                        return faceAnimatorService22:AddColor(value115)
                    end

                    if bodyPosition8.trans then
                        library_.flags[bodyPosition8.flag .. "Transparency"] = bodyPosition8.trans
                    end

                    if library_.hasInit and section.hasInit then
                        init9(bodyPosition8, section.content)
                    else
                        bodyPosition8.Init = init9
                    end

                    return bodyPosition8
                end

                faceAnimatorService22.SetTitle = function(object64, value116)
                    object64.title = tostring(value116)

                    if object64.titleText then
                        object64.titleText.Text = tostring(value116)
                    end
                end

                faceAnimatorService22.Init = function(object65)
                    local value117 = nil
                    if object65.hasInit then
                        return
                    end
                    object65.hasInit = true

                    object65.main = library_:Create("Frame", {
                        BackgroundColor3 = Color3.fromRGB(30, 30, 30),
                        BorderColor3 = Color3.new(),
                        Parent = faceAnimatorService2.main,
                    })

                    object65.content = library_:Create("Frame", {
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundColor3 = Color3.fromRGB(30, 30, 30),
                        BorderColor3 = Color3.fromRGB(60, 60, 60),
                        BorderMode = Enum.BorderMode.Inset,
                        Parent = object65.main,
                    })

                    library_:Create("ImageLabel", {
                        Size = UDim2.new(1, -2, 1, -2),
                        Position = UDim2.new(0, 1, 0, 1),
                        BackgroundTransparency = 1,
                        Image = "rbxassetid://2592362371",
                        ImageColor3 = Color3.new(),
                        ScaleType = Enum.ScaleType.Slice,
                        SliceCenter = Rect.new(2, 2, 62, 62),
                        Parent = object65.main,
                    })

                    table.insert(library_.theme, library_:Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 1),
                        BackgroundColor3 = library_.flags.menuAccentColor,
                        BorderSizePixel = 0,
                        BorderMode = Enum.BorderMode.Inset,
                        Parent = object65.main,
                    }))

                    local tween = library_:Create("UIListLayout", {
                        HorizontalAlignment = Enum.HorizontalAlignment.Center,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0, 2),
                        Parent = object65.content,
                    })

                    library_:Create("UIPadding", {PaddingTop = UDim.new(0, 12), Parent = object65.content})

                    object65.titleText = library_:Create("TextLabel", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 12, 0, 0),
                        Size = UDim2.new(0, textService:GetTextSize(object65.title, 15, Enum.Font.Code, Vector2.new(9000000000, 9000000000)).X + 10, 0, 3),
                        BackgroundColor3 = Color3.fromRGB(30, 30, 30),
                        BorderSizePixel = 0,
                        Text = object65.title,
                        TextSize = 15,
                        Font = Enum.Font.Code,
                        TextColor3 = Color3.new(1, 1, 1),
                        Parent = object65.main,
                    })

                    library_.unloadMaid:GiveTask(tween.Changed:connect(function()
                        object65.main.Size = UDim2.new(1, 0, 0, tween.AbsoluteContentSize.Y + 16)
                    end))

                    local next222 = next
                    local options = object65.options

                    while true do
                        local result41, faceAnimatorService23 = next222(options, value117)
                        if result41 == nil then
                            break
                        end
                        value117 = result41
                        faceAnimatorService23:Init(object65.content)
                    end
                end

                if library_.hasInit and object48.hasInit then
                    faceAnimatorService22:Init()
                end

                return faceAnimatorService22
            end

            faceAnimatorService2.Init = function(bodyPosition9)
                local value118 = nil
                if bodyPosition9.hasInit then
                    return
                end
                bodyPosition9.hasInit = true

                bodyPosition9.main = library_:Create("ScrollingFrame", {
                    ZIndex = 2,
                    Position = UDim2.new(0, 6 + bodyPosition9.position * 239, 0, 2),
                    Size = UDim2.new(0, 233, 1, -4),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ScrollBarImageColor3 = Color3.fromRGB(),
                    ScrollBarThickness = 4,
                    VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
                    ScrollingDirection = Enum.ScrollingDirection.Y,
                    Visible = true,
                })

                local tween = library_:Create("UIListLayout", {
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 12),
                    Parent = bodyPosition9.main,
                })

                library_:Create("UIPadding", {
                    PaddingTop = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 2),
                    PaddingRight = UDim.new(0, 2),
                    Parent = bodyPosition9.main,
                })

                library_.unloadMaid:GiveTask(tween.Changed:connect(function()
                    bodyPosition9.main.CanvasSize = UDim2.new(0, 0, 0, tween.AbsoluteContentSize.Y + 14)
                end))

                local next223 = next
                local sections = bodyPosition9.sections

                while true do
                    local result42, faceAnimatorService3 = next223(sections, value118)
                    if result42 == nil then
                        break
                    end
                    value118 = result42

                    if faceAnimatorService3.canInit and #faceAnimatorService3.options > 0 then
                        faceAnimatorService3:Init()
                    end
                end
            end

            if library_.hasInit and object47.hasInit then
                faceAnimatorService2:Init()
            end

            return faceAnimatorService2
        end

        faceAnimatorService.Init = function(object66)
            local value119 = nil
            if object66.hasInit then
                return
            end
            object66.hasInit = true
            local value120 = textService:GetTextSize(object66.title, 18, Enum.Font.Code, Vector2.new(9000000000, 9000000000)).X + 10

            object66.button = library_:Create("TextLabel", {
                Position = UDim2.new(0, library_.tabSize, 0, 22),
                Size = UDim2.new(0, value120, 0, 30),
                BackgroundTransparency = 1,
                Text = object66.title,
                TextColor3 = Color3.new(1, 1, 1),
                TextSize = 15,
                Font = Enum.Font.Code,
                TextWrapped = true,
                ClipsDescendants = true,
                Parent = library_.main,
            })

            library_.tabSize = library_.tabSize + value120

            library_.unloadMaid:GiveTask(object66.button.InputBegan:connect(function(inputObject30)
                if inputObject30.UserInputType.Name == "MouseButton1" then
                    library_:selectTab(object66)
                end
            end))

            local next224 = next
            local columns = object66.columns

            while true do
                local result43, faceAnimatorService4 = next224(columns, value119)
                if result43 == nil then
                    break
                end
                value119 = result43

                if faceAnimatorService4.canInit then
                    faceAnimatorService4:Init()
                end
            end
        end

        if object46.hasInit then
            faceAnimatorService:Init()
        end

        return faceAnimatorService
    end

    library_.AddWarning = function(argument75, argument76)
        local items47 = typeof(argument76) == "table" and argument76 or {}
        local webStreamClient = items47
        webStreamClient.text = tostring(webStreamClient.text)
        local type_ = webStreamClient.type == "confirm" and "confirm" or ""
        webStreamClient.type = type_
        local value121 = nil

        webStreamClient.Show = function(argument77)
            library_.warning = webStreamClient

            if webStreamClient.main and webStreamClient.type == "" then
                webStreamClient.main:Destroy()
                webStreamClient.main = nil
            end

            if library_.popup then
                library_.popup:Close()
            end

            if not webStreamClient.main then
                local tween = library_:Create("TextButton", {
                    ZIndex = 2,
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundTransparency = 0.3,
                    BackgroundColor3 = Color3.new(),
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = library_.main,
                })

                webStreamClient.main = tween

                local tween2 = library_:Create("TextLabel", {
                    ZIndex = 2,
                    Position = UDim2.new(0, 20, 0.5, -60),
                    Size = UDim2.new(1, -40, 0, 40),
                    BackgroundTransparency = 1,
                    TextSize = 16,
                    Font = Enum.Font.Code,
                    TextColor3 = Color3.new(1, 1, 1),
                    TextWrapped = true,
                    RichText = true,
                    Parent = webStreamClient.main,
                })

                webStreamClient.message = tween2

                if webStreamClient.type == "confirm" then
                    local tween3 = library_:Create("TextLabel", {
                        ZIndex = 2,
                        Position = UDim2.new(0.5, -105, 0.5, -10),
                        Size = UDim2.new(0, 100, 0, 20),
                        BackgroundColor3 = Color3.fromRGB(40, 40, 40),
                        BorderColor3 = Color3.new(),
                        Text = "Yes",
                        TextSize = 16,
                        Font = Enum.Font.Code,
                        TextColor3 = Color3.new(1, 1, 1),
                        Parent = webStreamClient.main,
                    })

                    library_:Create("ImageLabel", {
                        ZIndex = 2,
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Image = "rbxassetid://2454009026",
                        ImageColor3 = Color3.new(),
                        ImageTransparency = 0.8,
                        Parent = tween3,
                    })

                    library_:Create("ImageLabel", {
                        ZIndex = 2,
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Image = "rbxassetid://2592362371",
                        ImageColor3 = Color3.fromRGB(60, 60, 60),
                        ScaleType = Enum.ScaleType.Slice,
                        SliceCenter = Rect.new(2, 2, 62, 62),
                        Parent = tween3,
                    })

                    local tween4 = library_:Create("TextLabel", {
                        ZIndex = 2,
                        Position = UDim2.new(0.5, 5, 0.5, -10),
                        Size = UDim2.new(0, 100, 0, 20),
                        BackgroundColor3 = Color3.fromRGB(40, 40, 40),
                        BorderColor3 = Color3.new(),
                        Text = "No",
                        TextSize = 16,
                        Font = Enum.Font.Code,
                        TextColor3 = Color3.new(1, 1, 1),
                        Parent = webStreamClient.main,
                    })

                    library_:Create("ImageLabel", {
                        ZIndex = 2,
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Image = "rbxassetid://2454009026",
                        ImageColor3 = Color3.new(),
                        ImageTransparency = 0.8,
                        Parent = tween4,
                    })

                    library_:Create("ImageLabel", {
                        ZIndex = 2,
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Image = "rbxassetid://2592362371",
                        ImageColor3 = Color3.fromRGB(60, 60, 60),
                        ScaleType = Enum.ScaleType.Slice,
                        SliceCenter = Rect.new(2, 2, 62, 62),
                        Parent = tween4,
                    })

                    library_.unloadMaid:GiveTask(tween3.InputBegan:connect(function(inputObject31)
                        if inputObject31.UserInputType.Name == "MouseButton1" then
                            value121 = true
                        end
                    end))

                    library_.unloadMaid:GiveTask(tween4.InputBegan:connect(function(inputObject32)
                        if inputObject32.UserInputType.Name == "MouseButton1" then
                            value121 = false
                        end
                    end))
                else
                    local tween3 = library_:Create("TextLabel", {
                        ZIndex = 2,
                        Position = UDim2.new(0.5, -50, 0.5, -10),
                        Size = UDim2.new(0, 100, 0, 20),
                        BackgroundColor3 = Color3.fromRGB(30, 30, 30),
                        BorderColor3 = Color3.new(),
                        Text = "OK",
                        TextSize = 16,
                        Font = Enum.Font.Code,
                        TextColor3 = Color3.new(1, 1, 1),
                        Parent = webStreamClient.main,
                    })

                    library_.unloadMaid:GiveTask(tween3.InputEnded:connect(function(inputObject33)
                        if inputObject33.UserInputType.Name == "MouseButton1" then
                            value121 = true
                        end
                    end))
                end
            end

            webStreamClient.main.Visible = true
            webStreamClient.message.Text = webStreamClient.text

            repeat
                task.wait()
            until value121 ~= nil

            library_.warning = nil
            local value122 = value121
            webStreamClient:Close()
            return value122
        end

        webStreamClient.Close = function(argument78)
            value121 = nil
            if not webStreamClient.main then
                return
            end
            webStreamClient.main.Visible = false
        end

        return webStreamClient
    end

    library_.Close = function(object67)
        local open

        if object67.open then
            open = false
        else
            open = true
        end

        object67.open = open

        if object67.main then
            if object67.popup then
                object67.popup:Close()
            end

            object67.base.Enabled = object67.open
        end

        library_.tooltip.Position = UDim2.fromScale(10, 10)
    end

    library_.Init = function(object68, enabled38)
        local value123 = nil
        if object68.hasInit then
            return
        end
        object68.hasInit = true
        local create = library_.Create
        local items48 = {IgnoreGuiInset = true, AutoLocalize = false}
        local enabled

        if enabled38 then
            enabled = false
        else
            enabled = true
        end

        items48.Enabled = enabled
        object68.base = create(library_, "ScreenGui", items48)
        object68.dummyBox = library_:Create("TextBox", {Visible = false, Parent = object68.base})
        object68.dummyModal = library_:Create("TextButton", {Visible = false, Modal = true, Parent = object68.base})
        object68.unloadMaid:GiveTask(object68.base)
        object68.base.Parent = CoreGui

        object68.main = object68:Create("ImageButton", {
            AutoButtonColor = false,
            Position = UDim2.new(0, 100, 0, 46),
            Size = UDim2.new(0, 500, 0, 600),
            BackgroundColor3 = Color3.fromRGB(20, 20, 20),
            BorderColor3 = Color3.new(),
            ScaleType = Enum.ScaleType.Tile,
            Visible = true,
            Parent = object68.base,
        })

        local tween = object68:Create("Frame", {
            Size = UDim2.new(1, 0, 0, 50),
            BackgroundColor3 = Color3.fromRGB(30, 30, 30),
            BorderColor3 = Color3.new(),
            Parent = object68.main,
        })

        object68.titleLabel = object68:Create("TextLabel", {
            Position = UDim2.new(0, 6, 0, -1),
            Size = UDim2.new(0, 0, 0, 20),
            BackgroundTransparency = 1,
            Text = tostring(object68.title),
            Font = Enum.Font.Code,
            TextSize = 18,
            TextColor3 = Color3.new(1, 1, 1),
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = object68.main,
        })

        table.insert(library_.theme, object68:Create("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            Position = UDim2.new(0, 0, 0, 24),
            BackgroundColor3 = library_.flags.menuAccentColor,
            BorderSizePixel = 0,
            Parent = object68.main,
        }))

        library_:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2454009026",
            ImageColor3 = Color3.new(),
            ImageTransparency = 0.4,
            Parent = tween,
        })

        object68.tabHighlight = object68:Create("Frame", {
            BackgroundColor3 = library_.flags.menuAccentColor,
            BorderSizePixel = 0,
            Parent = object68.main,
        })

        table.insert(library_.theme, object68.tabHighlight)

        object68.columnHolder = object68:Create("Frame", {
            Position = UDim2.new(0, 5, 0, 55),
            Size = UDim2.new(1, -10, 1, -60),
            BackgroundTransparency = 1,
            Parent = object68.main,
        })

        object68.tooltip = object68:Create("TextLabel", {
            ZIndex = 2,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            TextSize = 15,
            Size = UDim2.fromOffset(0, 0),
            Position = UDim2.fromScale(10, 10),
            Font = Enum.Font.Code,
            TextColor3 = Color3.new(1, 1, 1),
            Visible = true,
            Active = false,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = object68.base,
            AutomaticSize = Enum.AutomaticSize.XY,
        })

        object68:Create("UISizeConstraint", {
            Parent = object68.tooltip,
            MaxSize = Vector2.new(400, 1000),
            MinSize = Vector2.new(0, 0),
        })

        object68:Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 0),
            Size = UDim2.new(1, 10, 1, 0),
            Active = false,
            Style = Enum.FrameStyle.RobloxRound,
            Parent = object68.tooltip,
        })

        object68:Create("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.fromRGB(60, 60, 60),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = object68.main,
        })

        object68:Create("ImageLabel", {
            Size = UDim2.new(1, -2, 1, -2),
            Position = UDim2.new(0, 1, 0, 1),
            BackgroundTransparency = 1,
            Image = "rbxassetid://2592362371",
            ImageColor3 = Color3.new(),
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(2, 2, 62, 62),
            Parent = object68.main,
        })

        library_.unloadMaid:GiveTask(tween.InputBegan:connect(function(inputObject34)
            if inputObject34.UserInputType.Name == "MouseButton1" then
                main = object68.main
                value23 = true
                position = inputObject34.Position
                position2 = main.Position

                if library_.popup then
                    library_.popup:Close()
                end
            end
        end))

        library_.unloadMaid:GiveTask(tween.InputChanged:connect(function(inputObject35)
            if value23 and inputObject35.UserInputType.Name == "MouseMovement" then
                value24 = inputObject35
            end
        end))

        library_.unloadMaid:GiveTask(tween.InputEnded:connect(function(inputObject36)
            if inputObject36.UserInputType.Name == "MouseButton1" then
                value23 = false
            end
        end))

        local textSize = textService:GetTextSize(object68.titleLabel.Text, 18, Enum.Font.Code, Vector2.new(1000, 0))

        local tween2 = library_:Create("ImageLabel", {
            Position = UDim2.new(0, textSize.X + 10, 0.5, -8),
            Size = UDim2.new(0, 16, 0, 16),
            BackgroundTransparency = 1,
            Image = "rbxasset://textures/ui/Settings/ShareGame/icons.png",
            ImageRectSize = Vector2.new(16, 16),
            ImageRectOffset = Vector2.new(6, 106),
            ClipsDescendants = true,
            Parent = object68.titleLabel,
        })

        local tween3 = library_:Create("TextBox", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(tween2.AbsolutePosition.X - 80, 5),
            Size = UDim2.fromOffset(50, 15),
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = object68.titleLabel,
            Text = "",
            PlaceholderText = "Type something to search...",
            Visible = false,
        })

        local tween4 = library_:Create("ScrollingFrame", {
            BackgroundTransparency = 1,
            Visible = false,
            Size = UDim2.fromScale(1, 1),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Parent = library_.columnHolder,
            BorderSizePixel = 0,
            ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100),
            ScrollBarThickness = 6,
            CanvasSize = UDim2.new(),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            VerticalScrollBarInset = Enum.ScrollBarInset.Always,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
        })

        library_:Create("UIListLayout", {Parent = tween4})
        local highlights = {}
        local highlights2 = {}

        local function clear2()
            local value124 = nil
            local next225 = next

            while true do
                local result44, value125 = next225(highlights, value124)
                if result44 == nil then
                    break
                end
                value124 = result44
                value125.main.Parent = value125.originalParent
            end

            local value126 = nil
            local next34 = next

            while true do
                local result45, value127 = next34(highlights2, value126)
                if result45 == nil then
                    break
                end
                value126 = result45
                value127.title.Text = value127.text
                value127.main.Parent = value127.originalParent
            end

            table.clear(highlights)
            table.clear(highlights2)
        end

        local find = string.find
        local lower = string.lower

        library_.unloadMaid:GiveTask(tween3:GetPropertyChangedSignal("Text"):Connect(function()
            local value128 = nil
            local result46 = string.lower(tween3.Text):gsub("%s", "")
            local next226 = next
            local options = library_.options

            while true do
                local result47, value129 = next226(options, value128)
                if result47 == nil then
                    break
                end
                value128 = result47

                if not value129.originalParent then
                    value129.originalParent = value129.main.Parent
                end
            end

            local value130 = nil
            clear2()
            local next35 = next
            local columns = library_.currentTab.columns

            while true do
                local result48, value131 = next35(columns, value130)
                if result48 == nil then
                    break
                end
                value130 = result48
                local main2 = value131.main
                local visible = result46 == "" and true or false
                main2.Visible = visible
            end

            local value132 = nil
            if result46 == "" then
                return
            end
            local visible = false
            local next4 = next
            local options2 = library_.options

            while true do
                local result49, value133 = next4(options2, value132)
                if result49 == nil then
                    break
                end
                value132 = result49
                local main2 = value133.main

                if (value133.text == "Enable" or value133.parentFlag) and (value133.type == "toggle" or value133.type == "bind") then
                    local parentFlag = value133.parentFlag
                    local title = parentFlag and "Bind" or value133.section.title
                    value133.title.Text = string.format("%s [%s]", value133.text, title)
                    table.insert(highlights2, value133)
                end

                if not find(lower(value133.text), result46) and not find(lower(value133.flag), result46) then
                    main2.Parent = value133.originalParent
                else
                    visible = true
                    main2.Parent = tween4
                    table.insert(highlights, value133)
                end
            end

            tween4.Visible = visible
        end))

        library_.unloadMaid:GiveTask(tween2.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end
            tween3.Visible = true
            tween3:CaptureFocus()
        end))

        library_.unloadMaid:GiveTask(tween3.FocusLost:Connect(function()
            if tween3.Text:gsub("%s", "") ~= "" then
                return
            end
            tween3.Visible = false
        end))

        local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        object68.selectTab = function(object69, currentTab)
            local value134 = nil
            if object69.currentTab == currentTab then
                return
            end

            if library_.popup then
                library_.popup:Close()
            end

            clear2()
            tween3.Visible = false
            tween3.Text = ""

            if object69.currentTab then
                object69.currentTab.button.TextColor3 = Color3.fromRGB(255, 255, 255)
                local next227 = next
                local columns = object69.currentTab.columns

                while true do
                    local result50, value135 = next227(columns, value134)
                    if result50 == nil then
                        break
                    end
                    value134 = result50
                    value135.main.Parent = nil
                    value135.main.Visible = true
                end

                value134 = nil
            end

            local main2 = object69.main
            local udim2 = UDim2.new
            local numberValue26 = #currentTab.columns < 2 and 2 or #currentTab.columns
            main2.Size = udim2(0, 16 + numberValue26 * 239, 0, 600)
            object69.currentTab = currentTab
            currentTab.button.TextColor3 = library_.flags.menuAccentColor

            tweenService:Create(object69.tabHighlight, tweenInfo, {
                Position = UDim2.new(0, currentTab.button.Position.X.Offset, 0, 50),
                Size = UDim2.new(0, currentTab.button.AbsoluteSize.X, 0, -1),
            }):Play()

            local next228 = next
            local columns = currentTab.columns

            while true do
                local result51, value136 = next228(columns, value134)
                if result51 == nil then
                    break
                end
                value134 = result51
                value136.main.Parent = object69.columnHolder
            end
        end

        task.spawn(function()
            local value137 = nil

            while library_ do
                local configs = object68:GetConfigs()
                local next229 = next

                while true do
                    local result52, value138 = next229(configs, value137)
                    if result52 == nil then
                        break
                    end
                    value137 = result52

                    if value138 ~= "nil" and not table.find(object68.options.configList.values, value138) then
                        object68.options.configList:AddValue(value138)
                    end
                end

                local value139 = nil
                local next36 = next
                local values = object68.options.configList.values

                while true do
                    local result53, value140 = next36(values, value139)
                    if result53 == nil then
                        break
                    end
                    value139 = result53

                    if value140 ~= "nil" and not table.find(configs, value140) then
                        object68.options.configList:RemoveValue(value140)
                    end
                end

                value137 = nil
                task.wait(1)
            end
        end)

        local next230 = next
        local tabs = object68.tabs

        while true do
            local result54, faceAnimatorService5 = next230(tabs, value123)
            if result54 == nil then
                break
            end
            value123 = result54

            if faceAnimatorService5.canInit then
                faceAnimatorService5:Init()
            end
        end

        object68:AddConnection(userInputService.InputEnded, function(inputObject37)
            if inputObject37.UserInputType.Name == "MouseButton1" and object68.slider then
                object68.slider.slider.BorderColor3 = Color3.new()
                object68.slider = nil
            end
        end)

        object68:AddConnection(userInputService.InputChanged, function(inputObject38)
            if object68.open then
                if inputObject38 == value24 and value23 and library_.draggable then
                    local mouse22 = inputObject38.Position - position
                    local numberValue27 = position2.Y.Offset + mouse22.Y < -36 and -36 or position2.Y.Offset + mouse22.Y
                    main:TweenPosition(UDim2.new(position2.X.Scale, position2.X.Offset + mouse22.X, position2.Y.Scale, numberValue27), "Out", "Quint", 0.1, true)
                end

                if object68.slider and inputObject38.UserInputType.Name == "MouseMovement" then
                    object68.slider:SetValue(object68.slider.min + (inputObject38.Position.X - object68.slider.slider.AbsolutePosition.X) / object68.slider.slider.AbsoluteSize.X * (object68.slider.max - object68.slider.min))
                end
            end
        end)

        local isfile33 = isfile2(library_.foldername .. "/" .. library_.fileext)

        if isfile33 then
            library_.configVars = isfile33
            library_:LoadConfig(isfile33.config)

            library_.OnLoad:Connect(function()
                local configList = library_.options.configList
                local setValue = configList.SetValue
                local loadedConfig = library_.loadedConfig
                local loadedConfig22 = loadedConfig or "default"
                setValue(configList, loadedConfig22)
            end)
        else
            print("[Script] [Config Loader] An error has occured", isfile33)
        end

        object68:selectTab(object68.tabs[1])

        if enabled38 then
            object68.open = false
        else
            object68:Close()
        end

        library_.OnLoad:Fire()
        library_.OnLoad:Destroy()
        library_.OnLoad = nil
    end

    library_.SetTitle = function(object70, text)
        if not object70.titleLabel then
            return
        end
        object70.titleLabel.Text = text
    end

    local result55 = library_:AddWarning({type = "confirm"})
    local result56 = library_:AddWarning()

    library_.ShowConfirm = function(argument79, text)
        result55.text = text
        return result55:Show()
    end

    library_.ShowMessage = function(argument80, text)
        result56.text = text
        return result56:Show()
    end

    local function gsub2(text19)
        local result57, value141, value142 = library_.round(library_.flags.menuAccentColor)
        local configName = text19 == "create" and library_.flags.configName or library_.flags.configList
        if configName:gsub("%s", "") ~= "" then
            return library_:ShowConfirm(string.format("Are you sure you want to %s config <font color='rgb(%s, %s, %s)'>%s</font>", text19, result57, value141, value142, configName))
        end
        library_:ShowMessage(string.format("Can not %s a config with no name !", text19))
        return false
    end

    local function format2(argument81)
        for index2 = 6463, 6472 do
            if pcall(function()
                request({
                    Url = ("http://127.0.0.1:%s/rpc?v=1"):format(index2),
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "application/json",
                        Origin = "https://discord.com",
                    },
                    Body = ("{\"cmd\":\"INVITE_BROWSER\",\"args\":{\"code\":\"%s\"},\"nonce\":\"%s\"}"):format(argument81, string.lower(httpService:GenerateGUID(false))),
                })
            end) then
                print("found port", index2)
                break
            end

            continue
        end
    end

    local result58 = n4d7f148d62e823289507e5c67c750b9.new()

    library_.unloadMaid:GiveTask(function()
        result58:Destroy()
    end)

    local Settings = library_:AddTab("Settings", 100)
    local result59 = Settings:AddColumn()
    local result60 = Settings:AddColumn()
    local Main = result59:AddSection("Main")
    local Configs = result59:AddSection("Configs")
    local Menu = result60:AddSection("Menu")
    local Credits = result60:AddSection("Credits")
    local Discord = result60:AddSection("Discord")
    local items49 = {}

    local items50 = {
        Floral = 5553946656,
        Flowers = 6071575925,
        Circles = 6071579801,
        Hearts = 6073763717,
    }

    task.spawn(function()
        local value143 = nil
        local next231 = next

        while true do
            local result61, value144 = next231(items50, value143)
            if result61 == nil then
                break
            end
            value143 = result61
            table.insert(items49, "rbxassetid://" .. value144)
        end

        contentProvider:PreloadAsync(items49)
    end)

    local numberValue28 = 0

    local function gsub22()
        local result62 = library_.flags.customBackground:gsub("%s", "")
        if result62 == "" then
            return
        end

        if not isfolder("GC9/CustomBackgrounds") then
            makefolder("GC9/CustomBackgrounds")
        end

        local result63 = string.format("GC9/CustomBackgrounds/%s.bin", crypt.hash(result62))

        if not isfile(result63) then
            local ok4, result5 = pcall(request, {Url = result62})
            if not ok4 then
                return library_:ShowMessage("The url you have specified for the custom background is invalid.")
            end

            if not result5.Success then
                return library_:ShowMessage(string.format("Request failed %d", result5.StatusCode))
            end
            local result64 = result5.Headers["Content-Type"]:lower()
            if result64 ~= "image/png" and result64 ~= "image/jpeg" then
                return library_:ShowMessage("Only PNG and JPEG are supported")
            end
            writefile(result63, result5.Body)
        end

        library_.main.Image = getsynasset(result63)
        local menuBackgroundColor = library_.flags.menuBackgroundColor
        local value145 = menuBackgroundColor.G * 255
        local value146 = menuBackgroundColor.B * 255

        if menuBackgroundColor.R * 255 <= 100 and value145 <= 100 and value146 <= 100 and tick() - numberValue28 > 1 then
            numberValue28 = tick()
            n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2("Your menu accent color is dark custom background may not show.", 5, 1)
        end
    end

    Main:AddBox({
        text = "Custom Background",
        tip = "Put a valid image link here",
        callback = gsub22,
    })

    library_.OnLoad:Connect(function()
        if library_.flags.customBackground:gsub("%s", "") == "" then
            return
        end
        task.defer(gsub22)
    end)

    local items51 = {}
    local next232 = next
    local enumItems, value147 = Enum.ScaleType:GetEnumItems()

    for item13, value148 in next232, enumItems, value147 do
        table.insert(items51, value148.Name)
    end

    Main:AddList({
        text = "Background Scale Type",
        values = items51,
        callback = function()
            library_.main.ScaleType = Enum.ScaleType[library_.flags.backgroundScaleType]
        end,
    })

    Main:AddButton({
        text = "Unload Menu",
        nomouse = true,
        callback = function()
            library_:Unload()
        end,
    })

    Main:AddBind({
        text = "Panic Key",
        nomouse = true,
        callback = library_.options.unloadMenu.callback,
    })

    Menu:AddBind({
        text = "Open / Close",
        flag = "UI Toggle",
        nomouse = true,
        key = "LeftAlt",
        callback = function()
            library_:Close()
        end,
    })

    Menu:AddColor({
        text = "Accent Color",
        flag = "Menu Accent Color",
        color = Color3.fromRGB(18, 127, 253),
        callback = function(textColor3)
            local value149 = nil

            if library_.currentTab then
                library_.currentTab.button.TextColor3 = textColor3
            end

            local next233 = next
            local theme = library_.theme

            while true do
                local result65, value150 = next233(theme, value149)
                if result65 == nil then
                    break
                end
                value149 = result65
                local text20 = value150.ClassName == "TextLabel" and "TextColor3" or value150.ClassName == "ImageLabel" and "ImageColor3" or "BackgroundColor3"
                value150[text20] = textColor3
            end
        end,
    })

    Menu:AddToggle({
        text = "Rainbow Accent Color",
        callback = function(enabled39)
            if not enabled39 then
                if result58.AccentColorRainbow then
                    task.cancel(result58.AccentColorRainbow)
                    result58.AccentColorRainbow = nil
                end

                return
            end

            result58.AccentColorRainbow = task.spawn(function()
                local value151 = nil

                while task.wait() do
                    if library_.currentTab and library_.currentTab.button then
                        library_.currentTab.button.TextColor3 = library_.chromaColor
                    end

                    local next234 = next
                    local theme = library_.theme

                    while true do
                        local result66, value152 = next234(theme, value151)
                        if result66 == nil then
                            break
                        end
                        value151 = result66
                        local text21 = value152.ClassName == "TextLabel" and "TextColor3" or value152.ClassName == "ImageLabel" and "ImageColor3" or "BackgroundColor3"
                        value152[text21] = library_.chromaColor
                    end

                    value151 = nil
                end
            end)
        end,
    })

    Menu:AddToggle({
        text = "Keybind Visualizer",
        state = true,
        callback = function(argument82)
            return metaBreakpoint:SetEnabled(argument82)
        end,
    }):AddColor({
        text = "Keybind Visualizer Color",
        callback = function(argument83)
            return metaBreakpoint:UpdateColor(argument83)
        end,
    })

    Menu:AddToggle({
        text = "Rainbow Keybind Visualizer",
        callback = function(enabled40)
            if not enabled40 then
                return result58.rainbowKeybindVisualizer
            end

            result58.rainbowKeybindVisualizer = task.spawn(function()
                while task.wait() do
                    metaBreakpoint:UpdateColor(library_.chromaColor)
                end
            end)
        end,
    })

    local function createInstance()
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "RainbowOutlineGui"
        screenGui.Parent = game:GetService("Players").LocalPlayer.PlayerGui
        local frame = Instance.new("Frame")
        frame.Name = "RainbowFrame"
        frame.Parent = screenGui
        frame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
        frame.Size = UDim2.new(0, 300, 0, 30)
        frame.Position = UDim2.new(0, 16, 0, 265)
        frame.ZIndex = 4
        Instance.new("UICorner").Parent = frame
        local uiStroke = Instance.new("UIStroke")
        uiStroke.Parent = frame
        uiStroke.Thickness = 1.5
        local textLabel = Instance.new("TextLabel")
        textLabel.Name = "RainbowLabel"
        textLabel.Parent = frame
        textLabel.BackgroundTransparency = 1
        textLabel.Size = UDim2.new(1, 0, 1, 0)
        textLabel.Position = UDim2.new(0, 0, 0, 0)
        textLabel.Font = Enum.Font.SourceSansSemibold
        textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        textLabel.TextSize = 18
        textLabel.TextStrokeTransparency = 0
        textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        textLabel.Text = "Gaming Chair 9 - cracked by device21 https://discord.gg/Ae2JGJ474B <font color=\"rgb(192, 192, 192)\">   |   </font>" .. ("USER:   " .. user) .. "<font color=\"rgb(192, 192, 192)\">   |   </font>UID:   " .. v5
        textLabel.ZIndex = 5
        textLabel.RichText = true
        _G.uiStroke = uiStroke
    end

    Menu:AddToggle({
        text = "Watermark",
        callback = function(enabled41)
            local Players = game:GetService("Players")
            local RunService = game:GetService("RunService")

            if not enabled41 then
                result58.Watermark1 = nil
                local rainbowOutlineGui = Players.LocalPlayer.PlayerGui:FindFirstChild("RainbowOutlineGui")

                if rainbowOutlineGui then
                    rainbowOutlineGui:Destroy()
                end

                if _G.uiStrokeConnection then
                    _G.uiStrokeConnection:Disconnect()
                    _G.uiStrokeConnection = nil
                end

                return
            end

            result58.Watermark1 = RunService.Heartbeat:Connect((function(players3, callback5)
                return function()
                    if not players3.LocalPlayer.PlayerGui:FindFirstChild("RainbowOutlineGui") then
                        callback5()
                    end
                end
            end)(Players, createInstance))

            _G.uiStrokeConnection = RunService.RenderStepped:Connect((function(object71)
                return function()
                    if _G.uiStroke then
                        _G.uiStroke.Color = object71.chromaColor
                    end
                end
            end)(library_))
        end,
    })

    Menu:AddToggle({
        text = "Legit Mode",
        flag = "Prevent Unsafe Toggling",
        tip = "Prevents toggling of unsafe features",
        callback = function(legitMode)
            getgenv().LegitMode = legitMode
        end,
    })

    Menu:AddList({
        text = "Background",
        flag = "UI Background",
        values = {"Floral", "Flowers", "Circles", "Hearts"},
        callback = function(key10)
            if items50[key10] then
                library_.main.Image = "rbxassetid://" .. items50[key10]
            end
        end,
    }):AddColor({
        flag = "Menu Background Color",
        color = Color3.new(),
        trans = 1,
        callback = function(imageColor3)
            library_.main.ImageColor3 = imageColor3
        end,
        calltrans = function(numberValue29)
            library_.main.ImageTransparency = 1 - numberValue29
        end,
    })

    Menu:AddSlider({
        text = "Tile Size",
        value = 90,
        min = 50,
        max = 500,
        callback = function(argument84)
            library_.main.TileSize = UDim2.new(0, argument84, 0, argument84)
        end,
    })

    Configs:AddBox({text = "Config Name", skipflag = true})

    local function match4()
        local items52 = {}
        local configs, value153 = listfiles("GC9/configs")
        local value154 = value153
        local next235 = next
        local value155 = configs

        while true do
            local result67, value156 = next235(value155, value154)
            if result67 == nil then
                break
            end
            value154 = result67

            if isfolder(value156) then
                local next37 = next
                local result68, value157 = listfiles(value156)

                for item14, value158 in next37, result68, value157 do
                    local match = value158:match("(%w+).config.json")

                    if match then
                        local match2 = value156:match("configs\\(%w+)")
                        local result69 = string.format("%s - %s", match2, match)
                        table.insert(items52, result69)
                    end
                end

                value154 = result67
            end
        end

        return items52
    end

    local function removeValue()
        local value159 = nil
        local next236 = next
        local values = library_.options.loadFromList.values

        while true do
            local result70, value160 = next236(values, value159)
            if result70 == nil then
                break
            end
            value159 = result70
            library_.options.loadFromList:RemoveValue(value160)
        end

        local next38 = next
        local result71, value161 = match4()

        for item15, value162 in next38, result71, value161 do
            library_.options.loadFromList:AddValue(value162)
        end
    end

    Configs:AddList({
        text = "Configs",
        skipflag = true,
        value = "",
        flag = "Config List",
        values = library_:GetConfigs(),
    })

    Configs:AddButton({
        text = "Create",
        callback = function()
            if gsub2("create") then
                library_.options.configList:AddValue(library_.flags.configName)
                library_.options.configList:SetValue(library_.flags.configName)
                library_:SaveConfig(library_.flags.configName)
                library_:LoadConfig(library_.flags.configName)
                removeValue()
            end
        end,
    })

    local value163 = nil
    local addButton = Configs.AddButton
    local items53 = {}
    local text = enabled10 and "Switch To Local Config" or "Switch to Global Config"
    items53.text = text

    items53.callback = function()
        local value164

        if enabled10 then
            value164 = false
        else
            value164 = true
        end

        enabled10 = value164
        writefile("GC9/configs/globalConf.bin", tostring(enabled10))
        local value165 = value163
        local setText = value165.SetText
        local value166 = enabled10
        local text23 = value166 and "Switch To Local Config" or "Switch to Global Config"
        setText(value165, text23)
        library_:ShowMessage("Note: Switching from Local to Global requires script relaunch.")
    end

    value163 = addButton(Configs, items53)

    Configs:AddButton({
        text = "Save",
        callback = function()
            if gsub2("save") then
                library_:SaveConfig(library_.flags.configList)
            end
        end,
    }):AddButton({
        text = "Load",
        callback = function()
            if gsub2("load") then
                library_:UpdateConfig()
                library_:LoadConfig(library_.flags.configList)
            end
        end,
    }):AddButton({
        text = "Delete",
        callback = function()
            if gsub2("delete") then
                local configList = library_.flags.configList
                local text24 = library_.foldername .. "/" .. configList .. ".config" .. library_.fileext

                if table.find(library_:GetConfigs(), configList) and isfile(text24) then
                    library_.options.configList:RemoveValue(configList)
                    delfile(text24)
                end
            end
        end,
    })

    Configs:AddList({
        text = "Load From",
        flag = "Load From List",
        values = match4(),
    })

    Configs:AddButton({
        text = "Load From",
        callback = function()
            if not gsub2("load from") then
                return
            end

            if enabled10 then
                return library_:ShowMessage("You can not load a config from another user if you are in global config mode.")
            end
            local match, value167 = library_.flags.loadFromList:match("(%w+) %p (.+)")
            local result72 = string.format("%s.config.json", value167)
            if isfile(library_.foldername .. "/" .. result72) and not library_:ShowConfirm("There is already a config with this name in your config folder. Would you like to delete it? Pressing no will cancel the operation") then
                return
            end
            local result73 = readfile(string.format("GC9/configs/%s/%s", match, result72))
            writefile(string.format("%s/%s", library_.foldername, result72), result73)
            library_:LoadConfig(value167)
        end,
    })

    Configs:AddToggle({
        text = "Automatically Save Config",
        state = true,
        flag = "saveConfigAuto",
        callback = function(enabled42)
            if not enabled42 then
                result58.saveConfigAuto = nil
                library_:UpdateConfig()
                return
            end

            result58.saveConfigAuto = task.spawn(function()
                while true do
                    task.wait(60)
                    library_:UpdateConfig()
                end
            end)
        end,
    })

    local function onNativeClose()
        if not library_.flags.saveconfigauto then
            return
        end
        library_:UpdateConfig()
    end

    library_.unloadMaid:GiveTask(guiService.NativeClose:Connect(onNativeClose))
    library_.unloadMaid:GiveTask(guiService.MenuOpened:Connect(onNativeClose))

    library_.unloadMaid:GiveTask(localPlayer2.OnTeleport:Connect(function(argument85)
        if argument85 ~= Enum.TeleportState.Started and argument85 ~= Enum.TeleportState.RequestedFromServer then
            return
        end
        onNativeClose()
    end))

    Credits:AddLabel("owner ~ cracked")
    Credits:AddLabel("owner ~ .by device21")

    Discord:AddButton({
        text = "Join Discord",
        callback = function()
            return format2("Ae2JGJ474B")
        end,
    })

    Discord:AddButton({
        text = "Copy Discord Invite",
        callback = function()
            return setclipboard("https://discord.gg/Ae2JGJ474B")
        end,
    })

    warn(string.format("[Script] [Library] Loaded in %.02f seconds", tick() - now2))

    library_.OnFlagChanged:Connect(function(object72)
        local value168 = library_.options[string.lower(object72.flag) .. "Bind"]
        if not value168 or not value168.key or value168.key == "none" then
            return
        end

        if library_.flags[object72.flag] then
            metaBreakpoint:AddText(object72.text)
        else
            metaBreakpoint:RemoveText(object72.text)
        end
    end)

    return library_
end)()

items2["9cb70a2854a5995c42972a2e611898569dc41217a6fd4214156e8261045bac0f"] = (function()
    local n1703a89252a94a3cb5cd02ad3d6ea64 = items2["1703a89252a94a3cb5cd02ad3d6ea64ff4744ee588da3340de8ca770740cc981"]
    local n1131354b3faa476e8cf67a829e7e64a = items2["1131354b3faa476e8cf67a829e7e64a41ecd461a3859adfe16af08354df80d2b"]
    local Players, value169, httpService2, collectionService = items2["994cce94d8c7c390545164e0f4f18747359a151bc8bbe449db36b0efa3f0f4e6"]:Get("Players", "UserInputService", "HttpService", "CollectionService")
    local localPlayer2 = Players.LocalPlayer
    local result74 = n1131354b3faa476e8cf67a829e7e64a.new()
    local result75 = n1131354b3faa476e8cf67a829e7e64a.new()
    local result76 = n1131354b3faa476e8cf67a829e7e64a.new()
    local result77 = clonefunction(math.floor)
    local result78 = clonefunction(game.IsDescendantOf)
    local result79 = clonefunction(game.FindFirstChildWhichIsA)
    local result80 = clonefunction(game.FindFirstChild)
    local highlights22 = clonefunction(game.IsA)
    local result81 = clonefunction(value169.GetMouseLocation)
    local result82 = clonefunction(Players.GetPlayers)
    local result83 = clonefunction(Instance.new("Camera").WorldToViewportPoint)

    local highlights3 = {
        onPlayerAdded = result74,
        onCharacterAdded = result75,
        onLocalCharacterAdded = result76,
        countTable = function(argument86, argument87)
            local value170 = nil
            local numberValue30 = 0
            local next237 = next

            while true do
                local result84 = next237(argument87, value170)
                if result84 == nil then
                    break
                end
                value170 = result84
                numberValue30 = numberValue30 + 1
            end

            return numberValue30
        end,
        roundVector = function(argument88, mouse4)
            return Vector3.new(mouse4.X, 0, mouse4.Z)
        end,
        getCharacter = function(object73, argument89)
            local humanoid2 = object73:getPlayerData(argument89)
            if not humanoid2.alive then
                return
            end
            local maxHealth = humanoid2.maxHealth
            local health = humanoid2.health
            return humanoid2.character, maxHealth, health / maxHealth * 100, result77(health), humanoid2.rootPart
        end,
        isTeamMate = function(object74, argument90)
            local result85 = object74:getPlayerData(argument90)
            local result86 = object74:getPlayerData()
            local team = result85.team
            local team2 = result86.team
            if team == nil or team2 == nil then
                return false
            end
            local enabled43 = team == team2
            return enabled43
        end,
        getRootPart = function(object75, argument91)
            local result87 = object75:getPlayerData(argument91)
            local rootPart = result87 and result87.rootPart
            return rootPart
        end,
        renderOverload = function(argument92, argument93) end,
    }

    local function hasLineOfSight(argument94, lineForce, argument95, argument96)
        local value171 = argument94
        local numberValue31 = 0

        while true do
            local value172 = numberValue31 + lineForce.Magnitude
            numberValue31 = value172
            local hit = workspace:Raycast(value171, lineForce, argument95)

            if hit then
                if result78(hit.Instance, argument96) then
                    break
                end

                if hit and hit.Instance.CanCollide then
                    return true
                end
            elseif value172 > 2000 then
                return false
            end

            value171 = value171 + lineForce
        end

        return false
    end

    highlights3.getClosestCharacter = function(argument97, enabled44, enabled45, name7)
        local raycastParams, audioFilter, value173, head, currentCamera, useFOV, useFOV22, huge, value174, playerESPMaxDistance, infinity3, useFOV2, realSize, values, next238, value175, value176, value177, value178, value179
        local value180, value181, head2, value182, mouse5, value183, vector2, value184, visibilityCheck, visibilityCheck2, value185
        value185 = 1

        while true do
            if value185 <= 19 then
                if value185 == 1 then
                    raycastParams = enabled44

                    if enabled44 then
                        value185 = 3
                    else
                        value185 = 2
                    end
                elseif value185 == 2 then
                    raycastParams = RaycastParams.new()
                    value185 = 3
                elseif value185 == 3 then
                    audioFilter = raycastParams
                    audioFilter.FilterDescendantsInstances = {}
                    value173 = highlights3:getCharacter(localPlayer2)
                    head = value173

                    if value173 then
                        value185 = 4
                    else
                        value185 = 5
                    end
                elseif value185 == 4 then
                    head = result80(value173, "Head")
                    value185 = 5
                elseif value185 == 5 then
                    if head then
                        value185 = 6
                    else
                        value185 = 39
                    end
                elseif value185 == 6 then
                    if audioFilter.FilterType == Enum.RaycastFilterType.Blacklist then
                        value185 = 7
                    else
                        value185 = 8
                    end
                elseif value185 == 7 then
                    table.insert(audioFilter.FilterDescendantsInstances, head.Parent)
                    value185 = 8
                elseif value185 == 8 then
                    currentCamera = workspace.CurrentCamera

                    if currentCamera then
                        value185 = 9
                    else
                        value185 = 38
                    end
                elseif value185 == 9 then
                    useFOV = n1703a89252a94a3cb5cd02ad3d6ea64.flags.useFOV
                    useFOV22 = useFOV

                    if useFOV then
                        value185 = 10
                    else
                        value185 = 11
                    end
                elseif value185 == 10 then
                    useFOV22 = result81(value169)
                    value185 = 11
                elseif value185 == 11 then
                    huge = math.huge
                    value174 = {}
                    playerESPMaxDistance = enabled45

                    if enabled45 then
                        value185 = 13
                    else
                        value185 = 12
                    end
                elseif value185 == 12 then
                    playerESPMaxDistance = n1703a89252a94a3cb5cd02ad3d6ea64.flags.playerESP_MaxDistance
                    value185 = 13
                elseif value185 == 13 then
                    if playerESPMaxDistance then
                        value185 = 15
                    else
                        value185 = 14
                    end
                elseif value185 == 14 then
                    playerESPMaxDistance = math.huge
                    value185 = 15
                elseif value185 == 15 then
                    infinity3 = playerESPMaxDistance
                    useFOV2 = n1703a89252a94a3cb5cd02ad3d6ea64.flags.useFOV
                    realSize = useFOV2

                    if useFOV2 then
                        value185 = 16
                    else
                        value185 = 17
                    end
                elseif value185 == 16 then
                    realSize = getgenv().RealSize
                    value185 = 17
                elseif value185 == 17 then
                    if realSize then
                        value185 = 19
                    else
                        value185 = 18
                    end
                elseif value185 == 18 then
                    realSize = math.huge
                    value185 = 19
                elseif value185 == 19 then
                    values = n1703a89252a94a3cb5cd02ad3d6ea64.options.aimbotWhitelistedPlayers.values
                    next238 = next
                    value175, value176 = result82(Players)
                    value177 = value176
                    value185 = 20
                end
            elseif value185 == 20 then
                value178, value179 = next238(value175, value177)

                if value178 == nil then
                    value185 = 37
                else
                    value185 = 21
                end
            elseif value185 == 21 then
                value177 = value178

                if value179 ~= localPlayer2 and not table.find(values, value179.Name) then
                    value185 = 22
                else
                    value185 = 20
                end
            elseif value185 == 22 then
                value180, value181 = highlights3:getCharacter(value179)

                if value180 and value181 > 0 and not result79(value180, "ForceField") and (not n1703a89252a94a3cb5cd02ad3d6ea64.flags.checkTeam or not highlights3:isTeamMate(value179)) then
                    value185 = 23
                else
                    value185 = 20
                end
            elseif value185 == 23 then
                head2 = value180

                if value180 then
                    value185 = 24
                else
                    value185 = 25
                end
            elseif value185 == 24 then
                head2 = result80(value180, "Head")
                value185 = 25
            elseif value185 == 25 then
                if head2 then
                    value185 = 26
                else
                    value185 = 20
                end
            elseif value185 == 26 then
                value182 = (head.Position - head2.Position).Magnitude / 3.5461

                if infinity3 < value182 then
                    value185 = 20
                else
                    value185 = 27
                end
            elseif value185 == 27 then
                if name7 == "Closest To Character" then
                    value185 = 31
                else
                    value185 = 28
                end
            elseif value185 == 28 then
                if name7 == "Closest To Mouse" and useFOV22 then
                    value185 = 29
                else
                    value185 = 20
                end
            elseif value185 == 29 then
                mouse5, value183 = result83(currentCamera, head2.Position)
                vector2 = Vector2.new(mouse5.X, mouse5.Y)

                if realSize >= (vector2 - useFOV22).Magnitude and value183 then
                    value185 = 30
                else
                    value185 = 20
                end
            elseif value185 == 30 then
                value184 = (vector2 - useFOV22).Magnitude / 3.5461
                value185 = 32
            elseif value185 == 31 then
                value184 = value182
                value185 = 32
            elseif value185 == 32 then
                if huge < value184 then
                    value185 = 20
                else
                    value185 = 33
                end
            elseif value185 == 33 then
                visibilityCheck = n1703a89252a94a3cb5cd02ad3d6ea64.flags.visibilityCheck
                visibilityCheck2 = visibilityCheck

                if visibilityCheck then
                    value185 = 34
                else
                    value185 = 35
                end
            elseif value185 == 34 then
                visibilityCheck2 = hasLineOfSight(head.Position, (head2.Position - head.Position).Unit * 100, audioFilter, head2.Parent)
                value185 = 35
            elseif value185 == 35 then
                if visibilityCheck2 then
                    value185 = 20
                else
                    value185 = 36
                end
            elseif value185 == 36 then
                value174 = {Player = value179, Character = value180, Health = value181}
                huge = value184
                value185 = 20
            elseif value185 == 37 then
                return value174, huge
            elseif value185 == 38 then
                return
            elseif value185 == 39 then
                return
            end
        end
    end

    highlights3.getClosestCharacterWithEntityList = function(argument98, argument99, enabled46, enabled47)
        local value186, raycastParams, audioFilter2, value187, value188, maxDistance, huge, value189, head, currentCamera, useFOV, useFOV23, huge2, value190, values, useFOV2, realSize, next239, value191, value192
        local humanoid, head2, magnitude, mouse6, value193, visibilityCheck, visibilityCheck22, value194
        value194 = 1

        while true do
            if value194 <= 17 then
                if value194 == 1 then
                    value186 = nil
                    raycastParams = enabled46

                    if enabled46 then
                        value194 = 3
                    else
                        value194 = 2
                    end
                elseif value194 == 2 then
                    raycastParams = RaycastParams.new()
                    value194 = 3
                elseif value194 == 3 then
                    audioFilter2 = raycastParams
                    audioFilter2.FilterDescendantsInstances = {}
                    value187 = enabled47

                    if enabled47 then
                        value194 = 5
                    else
                        value194 = 4
                    end
                elseif value194 == 4 then
                    value187 = {}
                    value194 = 5
                elseif value194 == 5 then
                    value188 = value187
                    maxDistance = value187.maxDistance
                    huge = maxDistance

                    if maxDistance then
                        value194 = 7
                    else
                        value194 = 6
                    end
                elseif value194 == 6 then
                    huge = math.huge
                    value194 = 7
                elseif value194 == 7 then
                    value188.maxDistance = huge
                    value189 = highlights3:getCharacter(localPlayer2)
                    head = value189

                    if value189 then
                        value194 = 8
                    else
                        value194 = 9
                    end
                elseif value194 == 8 then
                    head = result80(value189, "Head")
                    value194 = 9
                elseif value194 == 9 then
                    if head then
                        value194 = 10
                    else
                        value194 = 35
                    end
                elseif value194 == 10 then
                    if audioFilter2.FilterType == Enum.RaycastFilterType.Blacklist then
                        value194 = 11
                    else
                        value194 = 12
                    end
                elseif value194 == 11 then
                    table.insert(audioFilter2.FilterDescendantsInstances, head.Parent)
                    value194 = 12
                elseif value194 == 12 then
                    currentCamera = workspace.CurrentCamera

                    if currentCamera then
                        value194 = 13
                    else
                        value194 = 34
                    end
                elseif value194 == 13 then
                    useFOV = n1703a89252a94a3cb5cd02ad3d6ea64.flags.useFOV
                    useFOV23 = useFOV

                    if useFOV then
                        value194 = 14
                    else
                        value194 = 15
                    end
                elseif value194 == 14 then
                    useFOV23 = result81(value169)
                    value194 = 15
                elseif value194 == 15 then
                    huge2 = math.huge
                    value190 = {}
                    values = n1703a89252a94a3cb5cd02ad3d6ea64.options.aimbotWhitelistedPlayers.values
                    useFOV2 = n1703a89252a94a3cb5cd02ad3d6ea64.flags.useFOV
                    realSize = useFOV2

                    if useFOV2 then
                        value194 = 16
                    else
                        value194 = 17
                    end
                elseif value194 == 16 then
                    realSize = getgenv().RealSize
                    value194 = 17
                elseif value194 == 17 then
                    if realSize then
                        value194 = 19
                    else
                        value194 = 18
                    end
                end
            elseif value194 == 18 then
                realSize = math.huge
                value194 = 19
            elseif value194 == 19 then
                next239 = next
                value194 = 20
            elseif value194 == 20 then
                value191, value192 = next239(argument99, value186)

                if value191 == nil then
                    value194 = 33
                else
                    value194 = 21
                end
            elseif value194 == 21 then
                value186 = value191

                if value192 ~= value189 and not table.find(values, value192.Name) then
                    value194 = 22
                else
                    value194 = 20
                end
            elseif value194 == 22 then
                humanoid = result79(value192, "Humanoid")

                if humanoid and humanoid.Health > 0 and value192 and not result79(value192, "ForceField") then
                    value194 = 23
                else
                    value194 = 20
                end
            elseif value194 == 23 then
                head2 = value192

                if value192 then
                    value194 = 24
                else
                    value194 = 25
                end
            elseif value194 == 24 then
                head2 = result80(value192, "Head")
                value194 = 25
            elseif value194 == 25 then
                if head2 then
                    value194 = 26
                else
                    value194 = 20
                end
            elseif value194 == 26 then
                magnitude = (head.Position - head2.Position).Magnitude

                if huge2 >= magnitude and value188.maxDistance >= magnitude then
                    value194 = 27
                else
                    value194 = 20
                end
            elseif value194 == 27 then
                if useFOV23 then
                    value194 = 28
                else
                    value194 = 29
                end
            elseif value194 == 28 then
                mouse6, value193 = result83(currentCamera, head2.Position)

                if realSize >= (Vector2.new(mouse6.X, mouse6.Y) - useFOV23).Magnitude and value193 then
                    value194 = 29
                else
                    value194 = 20
                end
            elseif value194 == 29 then
                visibilityCheck = n1703a89252a94a3cb5cd02ad3d6ea64.flags.visibilityCheck
                visibilityCheck22 = visibilityCheck

                if visibilityCheck then
                    value194 = 30
                else
                    value194 = 31
                end
            elseif value194 == 30 then
                visibilityCheck22 = hasLineOfSight(head.Position, (head2.Position - head.Position).Unit * 100, audioFilter2, head2.Parent)
                value194 = 31
            elseif value194 == 31 then
                if visibilityCheck22 then
                    value194 = 20
                else
                    value194 = 32
                end
            elseif value194 == 32 then
                value190 = {Player = value192, Character = value192, Health = humanoid.Health}
                huge2 = magnitude
                value194 = 20
            elseif value194 == 33 then
                return value190, huge2
            elseif value194 == 34 then
                return
            elseif value194 == 35 then
                return
            end
        end
    end

    panic = function()
        n1703a89252a94a3cb5cd02ad3d6ea64:Unload()
    end

    local highlights4 = {}

    local function connect2(player2)
        local humanoid3 = highlights4[player2]
        if not humanoid3 then
            return
        end
        local character = player2.Character
        if not character then
            return
        end
        local enabled48 = true
        table.clear(humanoid3.parts)

        highlights3.listenToChildAdded(character, function(humanoid)
            if humanoid.Name == "Humanoid" then
                humanoid3.humanoid = humanoid
            elseif humanoid.Name == "HumanoidRootPart" then
                humanoid3.rootPart = humanoid
            elseif humanoid.Name == "Head" then
                humanoid3.head = humanoid
            end
        end)

        if player2 == localPlayer2 then
            highlights3.listenToDescendantAdded(character, function(object76)
                if highlights22(object76, "BasePart") then
                    table.insert(humanoid3.parts, object76)
                    local connection = nil

                    connection = object76:GetPropertyChangedSignal("Parent"):Connect(function()
                        if object76.Parent then
                            return
                        end
                        connection:Disconnect()
                        table.remove(humanoid3.parts, table.find(humanoid3.parts, object76))
                    end)
                end
            end)
        end

        local function callback6()
            humanoid3.primaryPart = character.PrimaryPart
            local value195

            if humanoid3.primaryPart then
                value195 = false
            else
                value195 = true
            end

            local alive

            if value195 then
                alive = false
            else
                alive = true
            end

            humanoid3.alive = alive
        end

        local humanoid = character:WaitForChild("Humanoid", 30)
        humanoid3.humanoid = humanoid
        if not humanoid3.humanoid then
            return warn("[Utility] [onCharacterAdded] Player is missing humanoid " .. player2:GetFullName())
        end

        if not player2.Parent or not character.Parent then
            return
        end
        character:GetPropertyChangedSignal("PrimaryPart"):Connect(callback6)

        if character.PrimaryPart then
            callback6()
        end

        humanoid3.character = character
        humanoid3.alive = true
        humanoid3.health = humanoid3.humanoid.Health
        humanoid3.maxHealth = humanoid3.humanoid.MaxHealth

        humanoid.Destroying:Connect(function()
            humanoid3.alive = false
            enabled48 = false
        end)

        humanoid.Died:Connect(function()
            humanoid3.alive = false
            enabled48 = false
        end)

        humanoid3.humanoid:GetPropertyChangedSignal("Health"):Connect(function()
            humanoid3.health = humanoid.Health
        end)

        humanoid3.humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(function()
            humanoid3.maxHealth = humanoid.MaxHealth
        end)

        local function onOnLoad()
            if not enabled48 then
                return
            end
            highlights3.onCharacterAdded:Fire(humanoid3)

            if player2 == localPlayer2 then
                highlights3.onLocalCharacterAdded:Fire(humanoid3)
            end
        end

        if n1703a89252a94a3cb5cd02ad3d6ea64.OnLoad then
            n1703a89252a94a3cb5cd02ad3d6ea64.OnLoad:Connect(onOnLoad)
        else
            onOnLoad()
        end
    end

    local function onPlayerAdded2(player)
        local items54 = {player = player, team = player.Team, parts = {}}
        highlights4[player] = items54

        local function onOnLoad2()
            highlights3.onPlayerAdded:Fire(player)
        end

        task.spawn(connect2, player)

        player.CharacterAdded:Connect(function()
            connect2(player)
        end)

        player:GetPropertyChangedSignal("Team"):Connect(function()
            items54.team = player.Team
        end)

        if n1703a89252a94a3cb5cd02ad3d6ea64.OnLoad then
            n1703a89252a94a3cb5cd02ad3d6ea64.OnLoad:Connect(onOnLoad2)
        else
            onOnLoad2()
        end
    end

    highlights3.getPlayerData = function(argument100, argument101)
        local LocalPlayer2 = argument101 or localPlayer2
        local value196 = highlights4[LocalPlayer2]
        local items55 = value196 or {}
        return items55
    end

    highlights3.listenToChildAdded = function(instance, object77, enabled49)
        local enabled210 = enabled49

        if not enabled49 then
            local items56 = {}
            enabled210 = items56
            items56.listenToDestroying = false
        end

        local enabled310 = enabled210
        local new = typeof(object77) == "table" and object77.new or object77
        local assert2 = assert
        local enabled50 = typeof(instance) == "Instance"
        assert2(enabled50, "listenToChildAdded folder #1 listener has to be an instance")
        local assert3 = assert
        local enabled51 = typeof(new) == "function"
        assert3(enabled51, "listenToChildAdded #2 listener has to be a function")

        local function connect3(instance2)
            local result88 = new(instance2)

            if enabled310.listenToDestroying then
                instance2.Destroying:Connect(function()
                    local remove2 = typeof(object77) == "table" and function()
                        local destroy = object77.Destroy
                        local remove = destroy or object77.Remove
                        remove(result88)
                    end or result88

                    if typeof(remove2) == "function" then
                        remove2(instance2)
                    else
                        warn("[Utility] removeListener is not definded possible memory leak for", instance)
                    end
                end)
            end
        end

        debug.profilebegin(string.format("Utility.listenToChildAdded(%s)", instance:GetFullName()))
        local next240 = next
        local children, value197 = instance:GetChildren()

        for item16, value198 in next240, children, value197 do
            task.spawn(connect3, value198)
        end

        debug.profileend()
        return instance.ChildAdded:Connect(new)
    end

    highlights3.listenToChildRemoving = function(object78, object79)
        local new = typeof(object79) == "table" and object79.new or object79
        local assert22 = assert
        local enabled52 = typeof(object78) == "Instance"
        assert22(enabled52, "listenToChildRemoving folder #1 listener has to be an instance")
        local assert32 = assert
        local enabled53 = typeof(new) == "function"
        assert32(enabled53, "listenToChildRemoving #2 listener has to be a function")
        return object78.ChildRemoved:Connect(new)
    end

    highlights3.listenToDescendantAdded = function(instance3, object80, enabled54)
        local enabled211 = enabled54

        if not enabled54 then
            local items57 = {}
            enabled211 = items57
            items57.listenToDestroying = false
        end

        local enabled311 = enabled211
        local new = typeof(object80) == "table" and object80.new or object80
        local assert23 = assert
        local enabled55 = typeof(instance3) == "Instance"
        assert23(enabled55, "listenToDescendantAdded folder #1 listener has to be an instance")
        local assert33 = assert
        local enabled56 = typeof(new) == "function"
        assert33(enabled56, "listenToDescendantAdded #2 listener has to be a function")

        local function onDescendantAdded(descendant)
            local result89 = new(descendant)

            if enabled311.listenToDestroying then
                descendant.Destroying:Connect(function()
                    local remove3 = typeof(object80) == "table"

                    if remove3 then
                        local destroy = object80.Destroy
                        remove3 = destroy or object80.Remove
                    end

                    if not remove3 then
                        remove3 = result89
                    end

                    if typeof(remove3) == "function" then
                        remove3(descendant)
                    else
                        warn("[Utility] removeListener is not definded possible memory leak for", instance3)
                    end
                end)
            end
        end

        debug.profilebegin(string.format("Utility.listenToDescendantAdded(%s)", instance3:GetFullName()))
        local next241 = next
        local descendants, value199 = instance3:GetDescendants()

        for item17, value200 in next241, descendants, value199 do
            task.spawn(onDescendantAdded, value200)
        end

        debug.profileend()
        return instance3.DescendantAdded:Connect(onDescendantAdded)
    end

    highlights3.listenToDescendantRemoving = function(object81, object82)
        local new = typeof(object82) == "table" and object82.new or object82
        local assert24 = assert
        local enabled57 = typeof(object81) == "Instance"
        assert24(enabled57, "listenToDescendantRemoving folder #1 listener has to be an instance")
        local assert34 = assert
        local enabled58 = typeof(new) == "function"
        assert34(enabled58, "listenToDescendantRemoving #2 listener has to be a function")
        return object81.DescendantRemoving:Connect(new)
    end

    highlights3.listenToTagAdded = function(argument102, callback7)
        local next242 = next
        local tagged, value201 = collectionService:GetTagged(argument102)

        for item18, value202 in next242, tagged, value201 do
            task.spawn(callback7, value202)
        end

        return collectionService:GetInstanceAddedSignal(argument102):Connect(callback7)
    end

    highlights3.getFunctionHash = function(argument103)
        if typeof(argument103) ~= "function" then
            return error("getFunctionHash(f) #1 has to be a function")
        end
        local result90 = getconstants(argument103)
        local result91 = getprotos(argument103)
        local json = httpService2:JSONEncode({result90, result91})
        return crypt.hash(json)
    end

    local function onPlayerRemoving(player)
        highlights4[player] = nil
    end

    local next243 = next
    local players, value203 = Players:GetPlayers()

    for item19, value204 in next243, players, value203 do
        task.spawn(onPlayerAdded2, value204)
    end

    Players.PlayerAdded:Connect(onPlayerAdded2)
    Players.PlayerRemoving:Connect(onPlayerRemoving)

    highlights3.find = function(argument104, callback8)
        local value205 = nil
        local next244 = next

        while true do
            local result92, value206 = next244(argument104, value205)
            if result92 == nil then
                break
            end
            value205 = result92
            if callback8(value206, result92) then
                return value206, result92
            end
        end

        return nil
    end

    highlights3.map = function(argument105, callback9)
        local value207 = nil
        local items58 = {}
        local next245 = next

        while true do
            local result93, value208 = next245(argument105, value207)
            if result93 == nil then
                break
            end
            value207 = result93
            local result94 = callback9(value208, result93)

            if result94 then
                table.insert(items58, result94)
            end
        end

        return items58
    end

    return highlights3
end)()

items2["9504c96d496b9bceaf05ec78caa6802370360a6d8d2aa4c967e2b3fad2fe4641"] = (function()
    local n4d7f148d62e823289507e5c67c750b9 = items2["4d7f148d62e823289507e5c67c750b9ae0f8b93e49fbe590feb421847617de2f"]
    local n994cce94d8c7c390545164e0f4f1874 = items2["994cce94d8c7c390545164e0f4f18747359a151bc8bbe449db36b0efa3f0f4e6"]
    local n1703a89252a94a3cb5cd02ad3d6ea64 = items2["1703a89252a94a3cb5cd02ad3d6ea64ff4744ee588da3340de8ca770740cc981"]
    local RunService = n994cce94d8c7c390545164e0f4f1874:Get("RunService")
    local masterVolume = UserSettings().GameSettings.MasterVolume
    local numberValue32 = 0

    UserSettings().GameSettings:GetPropertyChangedSignal("MasterVolume"):Connect(function()
        local masterVolume2 = UserSettings().GameSettings.MasterVolume

        if numberValue32 <= 0 then
            masterVolume = masterVolume2
        end
    end)

    local index = {}
    index.__index = index
    local folder = Instance.new("Folder")
    n1703a89252a94a3cb5cd02ad3d6ea64 = gethui
    local gethui3 = gethui
    local hui = gethui3 and gethui() or n994cce94d8c7c390545164e0f4f1874:Get("CoreGui")
    folder.Parent = hui

    if not isfolder("GC9/sounds") then
        makefolder("GC9/sounds")
    end

    index.new = function(argument106)
        local currentTween = setmetatable({}, index)
        local items59 = argument106 or {}
        local value209 = items59
        value209.forcedAudio = items59.forcedAudio
        currentTween._options = value209
        currentTween._sound = Instance.new("Sound")
        local sound = currentTween._sound
        local volume = value209.volume
        local volume2 = volume or 1
        sound.Volume = volume2
        local sound2 = currentTween._sound
        local looped = value209.looped
        local looped2 = looped or false
        sound2.Looped = looped2
        currentTween._sound.Parent = folder
        currentTween._maid = n4d7f148d62e823289507e5c67c750b9.new()

        if value209.soundId then
            currentTween._sound.SoundId = value209.soundId
        else
            local url = value209.url
        end

        if value209.autoPlay then
            currentTween:Play()
        end

        currentTween._maid:GiveTask(currentTween._sound.Ended:Connect(function()
            numberValue32 = numberValue32 - 1
            currentTween._maid.loop = nil
            if not currentTween._options.forcedAudio then
                return
            end
            UserSettings().GameSettings.MasterVolume = masterVolume
        end))

        return currentTween
    end

    index.GetSound = function(object83)
        return object83._sound
    end

    index.Play = function(object84)
        numberValue32 = numberValue32 + 1

        if object84._options.forcedAudio then
            object84._maid.loop = RunService.Heartbeat:Connect(function()
                UserSettings().GameSettings.MasterVolume = 10
            end)
        end

        object84._sound:Play()
    end

    index.Stop = function(object85)
        numberValue32 = numberValue32 - 1
        object85._maid.loop = nil
        UserSettings().GameSettings.MasterVolume = masterVolume
        object85._sound:Stop()
    end

    return index
end)()

items2.a3e29534c54ea992e4901bd5905bcd2eaf0da968e55f3206813e3acc65092050 = (function()
    return "{\"1359573625\":\"DeepWoken\",\"6648893133\":\"Breaking Point 2\",\"4483381587\":\"Baseplate\"}"
end)()

items2.a5aab7a81f59849e7c2e50d0ecd43092d80b0aaa025889a2d0219df4023d863d = (function()
    local ContextActionService, httpService3 = items2["994cce94d8c7c390545164e0f4f18747359a151bc8bbe449db36b0efa3f0f4e6"]:Get("ContextActionService", "HttpService")
    local index = {}
    index.__index = index

    index.new = function()
        local items60 = {
            forwardValue = 0,
            backwardValue = 0,
            leftValue = 0,
            rightValue = 0,
        }

        setmetatable(items60, index)
        items60:init()
        return items60
    end

    index.init = function(object86)
        ContextActionService:BindAction(httpService3:GenerateGUID(false), function(argument107, argument108, argument109)
            local forwardValue = argument108 == Enum.UserInputState.Begin and -1 or 0
            object86.forwardValue = forwardValue
            return Enum.ContextActionResult.Pass
        end, false, Enum.KeyCode.W)

        ContextActionService:BindAction(httpService3:GenerateGUID(false), function(argument110, argument111, argument112)
            local backwardValue = argument111 == Enum.UserInputState.Begin and 1 or 0
            object86.backwardValue = backwardValue
            return Enum.ContextActionResult.Pass
        end, false, Enum.KeyCode.S)

        ContextActionService:BindAction(httpService3:GenerateGUID(false), function(argument113, argument114, argument115)
            local leftValue = argument114 == Enum.UserInputState.Begin and -1 or 0
            object86.leftValue = leftValue
            return Enum.ContextActionResult.Pass
        end, false, Enum.KeyCode.A)

        ContextActionService:BindAction(httpService3:GenerateGUID(false), function(argument116, argument117, argument118)
            local rightValue = argument117 == Enum.UserInputState.Begin and 1 or 0
            object86.rightValue = rightValue
            return Enum.ContextActionResult.Pass
        end, false, Enum.KeyCode.D)
    end

    index.GetMoveVector = function(object87)
        return Vector3.new(object87.leftValue + object87.rightValue, 0, object87.forwardValue + object87.backwardValue)
    end

    return index.new()
end)()

items2["7c9714eaa13891b0bf7915d3b5cda22448de203a05b2dee268b670959ff8efe1"] = (function()
    local index = {}
    index.__index = index

    local assetDeliveryProxy = {
        Port = "7963",
        Password = "",
        SetPort = function(assetDeliveryProxy2, port)
            assetDeliveryProxy2.Port = port
        end,
        SetPassword = function(object88, password)
            object88.Password = password
        end,
    }

    local HttpService2 = game:GetService("HttpService")
    local request2 = request

    local function callback10(text25, username2, ...)
        local text26 = "http://localhost:" .. assetDeliveryProxy.Port .. "/" .. text25 .. "?Account=" .. username2

        for item20, value212 in pairs({...}) do
            text26 = text26 .. "&" .. value212
        end

        if assetDeliveryProxy.Password and #assetDeliveryProxy.Password >= 6 then
            text26 = text26 .. "&Password=" .. assetDeliveryProxy.Password
        end

        local result95 = request2({Method = "GET", Url = text26})
        if result95.StatusCode == 200 then
            return result95.Body
        end
        return false
    end

    local function callback11(text27, text28, argument119, ...)
        local text29 = "http://localhost:" .. assetDeliveryProxy.Port .. "/" .. text27 .. "?Account=" .. text28

        for item21, value213 in pairs({...}) do
            text29 = "&" .. text29 .. value213
        end

        if assetDeliveryProxy.Password and #assetDeliveryProxy.Password >= 6 then
            text29 = text29 .. "&Password=" .. assetDeliveryProxy.Password
        end

        local result96 = request2({Method = "POST", Url = text29, Body = argument119})
        if result96.StatusCode == 200 then
            return result96.Body
        end
        return false
    end

    index.new = function(username, argument120)
        local textSource = {}
        setmetatable(textSource, index)
        local GetCSRFToken = argument120 or callback10("GetCSRFToken", username)
        if not GetCSRFToken or GetCSRFToken == "Invalid Account" then
            return false
        end
        textSource.Username = username
        return textSource
    end

    index.GetCSRFToken = function(textSource2)
        return callback10("GetCSRFToken", textSource2.Username)
    end

    index.BlockUser = function(textSource3, userId)
        if typeof(userId) == "string" then
            return callback10("BlockUser", textSource3.Username, "UserId=" .. userId)
        end

        if typeof(userId) == "Instance" and userId:IsA("Player") then
            return textSource3:BlockUser(tostring(userId.UserId))
        end

        if typeof(userId) == "number" then
            return textSource3:BlockUser(tostring(userId))
        end
    end

    index.UnblockUser = function(textSource4, userId)
        if typeof(userId) == "string" then
            return callback10("UnblockUser", textSource4.Username, "UserId=" .. userId)
        end

        if typeof(userId) == "Instance" and userId:IsA("Player") then
            return textSource4:BlockUser(tostring(userId.UserId))
        end

        if typeof(userId) == "number" then
            return textSource4:BlockUser(tostring(userId))
        end
    end

    index.GetBlockedList = function(textSource5)
        return callback10("GetBlockedList", textSource5.Username)
    end

    index.UnblockEveryone = function(textSource6)
        return callback10("UnblockEveryone", textSource6.Username)
    end

    index.GetAlias = function(textSource7)
        return callback10("GetAlias", textSource7.Username)
    end

    index.GetDescription = function(textSource8)
        return callback10("GetDescription", textSource8.Username)
    end

    index.SetAlias = function(textSource9, argument121)
        return callback11("SetAlias", textSource9.Username, argument121)
    end

    index.SetDescription = function(textSource10, argument122)
        return callback11("SetDescription", textSource10.Username, argument122)
    end

    index.AppendDescription = function(textSource11, argument123)
        return callback11("AppendDescription", textSource11.Username, argument123)
    end

    index.GetField = function(textSource12, argument124)
        return callback10("GetField", textSource12.Username, "Field=" .. HttpService2:UrlEncode(argument124))
    end

    index.SetField = function(textSource13, argument125, value214)
        return callback10("SetField", textSource13.Username, "Field=" .. HttpService2:UrlEncode(argument125), "Value=" .. HttpService2:UrlEncode(tostring(value214)))
    end

    index.RemoveField = function(textSource14, argument126)
        return callback10("RemoveField", textSource14.Username, "Field=" .. HttpService2:UrlEncode(argument126))
    end

    index.SetServer = function(textSource15, placeId, jobId)
        return callback10("SetServer", textSource15.Username, "PlaceId=" .. placeId, "JobId=" .. jobId)
    end

    index.SetRecommendedServer = function(textSource16, placeId)
        return callback10("SetServer", textSource16.Username, "PlaceId=" .. placeId)
    end

    index.ImportCookie = function(argument127, cookie)
        return callback10("ImportCookie", "Cookie=" .. cookie)
    end

    index.GetCookie = function(textSource17)
        return callback10("GetCookie", textSource17.Username)
    end

    index.LaunchAccount = function(textSource18, placeId, jobId, argument128, argument129)
        local username = textSource18.Username
        local text30 = "PlaceId=" .. placeId
        local text31 = jobId and "JobId=" .. jobId
        local text32 = argument128 and "FollowUser=true"
        local text33 = argument129 and "JoinVIP=true"
        return callback10("LaunchAccount", username, text30, text31, text32, text33)
    end

    return index, assetDeliveryProxy
end)()

print("ok2")

items2.f1f475b5c3b4b14a174922964057fc8810955a390da10f669347f69062faa5ae = (function()
    local HttpService2 = items2["994cce94d8c7c390545164e0f4f18747359a151bc8bbe449db36b0efa3f0f4e6"]:Get("HttpService")
    local index = {}
    index.__index = index

    index.new = function(url)
        local object89 = setmetatable({}, index)
        object89._url = url
        return object89
    end

    index.Send = function(object90, argument130, enabled59)
        local value215 = argument130

        if typeof(value215) == "string" then
            value215 = {content = value215}
        end

        local function request22()
            request({
                Url = object90._url,
                Method = "POST",
                Headers = {["Content-Type"] = "application/json"},
                Body = items.jsonEncode(HttpService2, value215),
            })
        end

        if enabled59 then
            pcall(request22)
        else
            task.spawn(request22)
        end
    end

    return index
end)()

items2["0ba0bfea44d06894aff3f290e6bea37c2898b4ef7a13374f47b1ff040bc352ef"] = (function()
    return function(text34)
        return string.gsub(text34, "..", function(value216)
            return string.char(tonumber(value216, 16))
        end)
    end
end)()

print("ok4")

items2.eae9c687aef93e970b60014156f3fb7370d92bf90fdcca844a55da79bf23dc2c = (function()
    local typeof22 = typeof
    local typeof3 = typeof22 or type
    type = typeof3

    local items61 = {
        boolean = true,
        userdata = true,
        table = true,
        ["function"] = true,
        number = true,
        ["nil"] = true,
    }

    local function callback12(argument131)
        local value217 = nil
        local numberValue33 = 0
        local next246 = next

        while true do
            local result97 = next246(argument131, value217)
            if result97 == nil then
                break
            end
            value217 = result97
            numberValue33 = numberValue33 + 1
        end

        return numberValue33
    end

    local function rawget2(value218, name8)
        if name8 ~= "table" and name8 ~= "userdata" then
            return tostring(value218)
        end
        local getrawmetatable2 = getrawmetatable
        local getrawmetatable3 = getrawmetatable2 or getmetatable
        local rawmetatable3 = getrawmetatable3(value218)
        if not rawmetatable3 then
            return tostring(value218)
        end
        local value = rawget(rawmetatable3, "__tostring")
        rawset(rawmetatable3, "__tostring", nil)
        local text35 = tostring(value218)
        rawset(rawmetatable3, "__tostring", value)
        return text35
    end

    local function getFullName(instance4)
        local kind = type(instance4)
        if items61[kind] then
            return rawget2(instance4, kind)
        end

        if kind == "string" then
            return "\"" .. instance4 .. "\""
        end

        if kind == "Instance" then
            return instance4:GetFullName()
        end
        return kind .. ".new(" .. tostring(instance4) .. ")"
    end

    local prettyPrint

    prettyPrint = function(key11, argument132, argument133, argument134)
        local value219 = nil
        local text36 = ""
        local result98 = callback12(key11)
        local numberValue34 = 1
        local enabled60 = result98 > 0
        local items62 = argument133 or {}
        local value220 = items62
        local numberValue35 = argument132 or 1
        local value221 = numberValue35
        local rep = argument134 or string.rep
        local rep2 = rep

        local function prettyPrint2(key12, enabled61)
            local fullName = enabled61 and value221 <= value220[key12][2] and prettyPrint(key12, value221 + 1, value220, rep2) or getFullName(key12)
            return fullName
        end

        value220[key11] = {key11, 0}
        local next247 = next

        while true do
            local result99, value222 = next247(key11, value219)
            if result99 == nil then
                break
            end
            value219 = result99
            local enabled62 = type(result99) == "table"
            local enabled63 = type(value222) == "table"
            local value223

            if value220[result99] then
                value223 = false
            else
                value223 = true
            end

            if value223 then
                value223 = enabled62
            end

            if value223 then
                local items63 = {}
                value223 = items63
                items63[1] = result99
                items63[2] = value221
            end

            if not value223 then
                value223 = value220[result99]
            end

            local value224

            if value220[value222] then
                value224 = false
            else
                value224 = true
            end

            if value224 then
                value224 = enabled63
            end

            if value224 then
                local items64 = {}
                value224 = items64
                items64[1] = value222
                items64[2] = value221
            end

            if not value224 then
                value224 = value220[value222]
            end

            value220[result99] = value223
            value220[value222] = value224
            local result100 = rep2("  ", value221)
            local result101 = prettyPrint2(result99, enabled62)
            local result102 = prettyPrint2(value222, enabled63)
            local text37 = numberValue34 < result98 and "," or ""
            text36 = text36 .. result100 .. "[" .. result101 .. "] = " .. result102 .. text37 .. "\n"
            numberValue34 = numberValue34 + 1
        end

        local text38 = enabled60 and "\n" or ""
        local text39 = "{" .. text38
        local text40 = enabled60 and rep2("  ", value221 - 1) or ""
        return text39 .. text36 .. text40 .. "}"
    end

    if debugMode then
        getgenv().prettyPrint = prettyPrint
    end

    return prettyPrint
end)()

ok3 = {
    uuid = "test",
    createdAt = 0,
    flags = {},
    roles = {"AnimeAdventuresScript"},
    username = "test",
}

local value225 = _G
local value226 = value225 or {}
_G = value226
local now2 = tick()
-- Always show the menu at startup, even if a previous script set silentLaunch.
local value228 = false

local function callback13() end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

print("ok5")
local n1703a89252a94a3cb5cd02ad3d6ea64 = items2["1703a89252a94a3cb5cd02ad3d6ea64ff4744ee588da3340de8ca770740cc981"]
ok3 = items2["440091b7051afb5de04e8074836c386e2e5cd7fa634c32d8daf533b6353c69fc"]
ok3 = items2["9cb70a2854a5995c42972a2e611898569dc41217a6fd4214156e8261045bac0f"]
ok3 = items2.eae9c687aef93e970b60014156f3fb7370d92bf90fdcca844a55da79bf23dc2c
local Players, httpService4
Players, ok3, ok3, ok3, httpService4 = items2["994cce94d8c7c390545164e0f4f18747359a151bc8bbe449db36b0efa3f0f4e6"]:Get("Players", "TeleportService", "ScriptContext", "MemStorageService", "HttpService", "ReplicatedStorage")
local localPlayer2 = Players.LocalPlayer
local enabled64 = false
getgenv().debugMode = true

getgenv().originalFunctions = {
    fireServer = Instance.new("RemoteEvent").FireServer,
    invokeServer = Instance.new("RemoteFunction").InvokeServer,
    getRankInGroup = localPlayer2.GetRankInGroup,
    index = getrawmetatable(game).__index,
    jsonEncode = httpService4.JSONEncode,
    jsonDecode = httpService4.JSONDecode,
    findFirstChild = game.FindFirstChild,
}

localPlayer2.OnTeleport:Connect(function(argument135)
    if enabled64 or argument135 ~= Enum.TeleportState.InProgress then
        return
    end
    enabled64 = true
end)

local value229 = httpService4:JSONDecode(items2.a3e29534c54ea992e4901bd5905bcd2eaf0da968e55f3206813e3acc65092050)[tostring(game.GameId)]

if value229 or game.PlaceId == 6032399813 or game.PlaceId == 4111023553 then
    local result103 = n1703a89252a94a3cb5cd02ad3d6ea64:AddTab(value229)
    n1703a89252a94a3cb5cd02ad3d6ea64.columns = {result103:AddColumn(), result103:AddColumn()}
    n1703a89252a94a3cb5cd02ad3d6ea64.gameName = value229
    n1703a89252a94a3cb5cd02ad3d6ea64.window = result103
end

debug.info(1, "s")
local text41 = typeof(ah_metadata) == "table" and rawget(ah_metadata, "version") or ""
if typeof(text41) ~= "string" then
    return SX_CRASH()
end

-- Skip the recovered splash screen: it can hide the game UI if startup fails.
if false then
    local TweenService = game:GetService("TweenService")
    local RunService = game:GetService("RunService")
    local playerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    local items65 = {}

    local function callback14()
        for item22, value230 in ipairs(items65) do
            if value230.Parent == playerGui then
                value230.Enabled = true
            end
        end

        items65 = {}
    end;

    (function()
        for item23, child in ipairs(playerGui:GetChildren()) do
            if child:IsA("ScreenGui") and child.Enabled then
                table.insert(items65, child)
                child.Enabled = false
            end
        end
    end)()

    local screenGui = Instance.new("ScreenGui")
    screenGui.Parent = playerGui
    screenGui.IgnoreGuiInset = true
    screenGui.ResetOnSpawn = false
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.new(0, 0, 0)
    frame.ZIndex = 10000
    frame.Parent = screenGui
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(0, 800, 0, 150)
    textLabel.Position = UDim2.new(0.5, 0, 0.5, -50)
    textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
    textLabel.BackgroundTransparency = 1
    textLabel.Font = Enum.Font.GothamBold
    textLabel.Text = "Gaming Chair 9 - by device21 https://discord.gg/Ae2JGJ474B"
    textLabel.TextSize = 100
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.ZIndex = 10001
    textLabel.Parent = screenGui

    task.spawn(function()
        while true do
            local tween = TweenService:Create(textLabel, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {TextTransparency = 1})
            tween:Play()
            tween.Completed:Wait()
            local tween2 = TweenService:Create(textLabel, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {TextTransparency = 0})
            tween2:Play()
            tween2.Completed:Wait()
        end
    end)

    local textLabel2 = Instance.new("TextLabel")
    textLabel2.Size = UDim2.new(0, 800, 0, 40)
    textLabel2.Position = UDim2.new(0.5, 0, 0.5, 20)
    textLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
    textLabel2.BackgroundTransparency = 1
    textLabel2.Font = Enum.Font.Gotham
    textLabel2.Text = ""
    textLabel2.TextSize = 30
    textLabel2.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel2.ZIndex = 10001
    textLabel2.Parent = screenGui
    local frame2 = Instance.new("Frame")
    frame2.Size = UDim2.new(0, 120, 0, 120)
    frame2.Position = UDim2.new(0.5, 0, 0.65, 0)
    frame2.AnchorPoint = Vector2.new(0.5, 0.5)
    frame2.BackgroundTransparency = 1
    frame2.ZIndex = 10001
    frame2.Parent = screenGui
    local frame3 = Instance.new("Frame")
    frame3.Size = UDim2.new(1, 0, 1, 0)
    frame3.AnchorPoint = Vector2.new(0.5, 0.5)
    frame3.Position = UDim2.new(0.5, 0, 0.5, 0)
    frame3.BackgroundColor3 = Color3.fromRGB(75, 0, 130)
    frame3.ZIndex = 10001
    frame3.Parent = frame2
    local frame4 = Instance.new("Frame")
    frame4.Size = UDim2.new(0.5, 0, 0.5, 0)
    frame4.AnchorPoint = Vector2.new(0.5, 0.5)
    frame4.Position = UDim2.new(0.5, 0, 0.5, 0)
    frame4.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame4.ZIndex = 10001
    frame4.Parent = frame3
    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(1, 0)
    uiCorner.Parent = frame3
    local uiCorner2 = Instance.new("UICorner")
    uiCorner2.CornerRadius = UDim.new(1, 0)
    uiCorner2.Parent = frame4
    local uiGradient = Instance.new("UIGradient", frame3)
    uiGradient.Rotation = 0

    uiGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(128, 0, 128)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 0, 75)),
    })

    task.spawn(function()
        while RunService.Heartbeat:Wait() do
            uiGradient.Rotation = uiGradient.Rotation + 2

            if uiGradient.Rotation >= 360 then
                uiGradient.Rotation = 0
            end
        end
    end)

    local function format3()
        return string.format("%.2f", math.random() * 0.3)
    end

    local items66 = {
        "[Script] [Game] Took " .. format3() .. "s to load",
        "[Anti Cheat Bypass] Hooking game functions ...",
        "[Script] [Keybinds] Took " .. format3() .. "s to load",
        "[Script] [Full] Took " .. format3() .. "s to load",
        "[Script] [Library] Took " .. format3() .. "s to init",
        "Script loaded in " .. format3() .. "s",
    }

    task.spawn(function()
        for item24, value231 in ipairs(items66) do
            textLabel2.Text = value231
            task.wait(1)
        end
    end)

    task.wait(7)

    for index3 = 0, 1, 0.05 do
        frame.BackgroundTransparency = index3
        textLabel.TextTransparency = index3
        textLabel2.TextTransparency = index3
        frame3.BackgroundTransparency = index3
        frame4.BackgroundTransparency = index3
        task.wait(0.05)
    end

    textLabel.Text = "UID " .. v5
    textLabel.TextTransparency = 1
    textLabel2:Destroy()
    frame2:Destroy()
    local tween = TweenService:Create(textLabel, TweenInfo.new(2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {TextTransparency = 0})
    tween:Play()
    tween.Completed:Wait()
    task.wait(2)
    local tween2 = TweenService:Create(textLabel, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {TextTransparency = 1})
    tween2:Play()
    tween2.Completed:Wait()
    screenGui:Destroy()
    callback14()
end

local now3 = tick()
tick()

if game.PlaceId == 863266079 or game.PlaceId == 10077968348 then
    (function()
        local n1703a89252a94a3cb5cd02ad3d6ea642 = items2["1703a89252a94a3cb5cd02ad3d6ea64ff4744ee588da3340de8ca770740cc981"]
        local n9cb70a2854a5995c42972a2e6118985 = items2["9cb70a2854a5995c42972a2e611898569dc41217a6fd4214156e8261045bac0f"]
        local n4d7f148d62e823289507e5c67c750b9 = items2["4d7f148d62e823289507e5c67c750b9ae0f8b93e49fbe590feb421847617de2f"]
        local a5aab7a81f59849e7c2e50d0ecd43092 = items2.a5aab7a81f59849e7c2e50d0ecd43092d80b0aaa025889a2d0219df4023d863d
        a5aab7a81f59849e7c2e50d0ecd43092 = items2["0ba0bfea44d06894aff3f290e6bea37c2898b4ef7a13374f47b1ff040bc352ef"]
        a5aab7a81f59849e7c2e50d0ecd43092 = items2["440091b7051afb5de04e8074836c386e2e5cd7fa634c32d8daf533b6353c69fc"]
        a5aab7a81f59849e7c2e50d0ecd43092 = items2["1131354b3faa476e8cf67a829e7e64a41ecd461a3859adfe16af08354df80d2b"]
        local n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2 = items2["13esd7f6gh5df7gsdf8gdf6h7gf5h7fd8g8fdhgf67hjs68dh7fd6jh534534421"]
        local ReplicatedFirst, value232, players4, runService2, lighting, userInputService2, tweenService2, httpService5
        ReplicatedFirst, value232, players4, runService2, a5aab7a81f59849e7c2e50d0ecd43092, lighting, userInputService2, a5aab7a81f59849e7c2e50d0ecd43092, a5aab7a81f59849e7c2e50d0ecd43092, a5aab7a81f59849e7c2e50d0ecd43092, tweenService2, httpService5 = items2["994cce94d8c7c390545164e0f4f18747359a151bc8bbe449db36b0efa3f0f4e6"]:Get("ReplicatedFirst", "ReplicatedStorage", "Players", "RunService", "CollectionService", "Lighting", "UserInputService", "VirtualInputManager", "TeleportService", "MemStorageService", "TweenService", "HttpService", "Stats", "NetworkClient", "GuiService")
        game:GetService("UserService")
        local currentCamera = game.Workspace.CurrentCamera

        task.spawn(function()
            local next248, value233, value234, value235, value236, hopperBin2, next39, value237, value238, value239, value240, hopperBin22, value241
            value241 = 1

            while true do
                if value241 == 1 then
                    next248 = next
                    value233, value234 = getconnections(game:GetService("ScriptContext").Error)
                    value235 = value234
                    value241 = 2
                elseif value241 == 2 then
                    value236, hopperBin2 = next248(value233, value235)

                    if value236 == nil then
                        value241 = 4
                    else
                        value241 = 3
                    end
                elseif value241 == 3 then
                    value235 = value236
                    hopperBin2:Disable()
                    value241 = 2
                elseif value241 == 4 then
                    if task.wait(1) then
                        value241 = 5
                    else
                        value241 = 8
                    end
                elseif value241 == 5 then
                    next39 = next
                    value237, value238 = getconnections(game:GetService("ScriptContext").Error)
                    value239 = value238
                    value241 = 6
                elseif value241 == 6 then
                    value240, hopperBin22 = next39(value237, value239)

                    if value240 == nil then
                        value241 = 4
                    else
                        value241 = 7
                    end
                elseif value241 == 7 then
                    value239 = value240
                    hopperBin22:Disable()
                    value241 = 6
                elseif value241 == 8 then
                    return
                end
            end
        end)

        local Framework = require(ReplicatedFirst:WaitForChild("Framework"))
        Framework:WaitForLoaded()

        local teleportService = {
            Main = {
                Original = "Nothing",
                LastState = "Nothing",
                OriginalLastState = "Nothing",
                NoFallPackets = 0,
                StrafeRunPackets = 1,
                FakeWalkspeed = 16,
                FakeRunspeed = 24,
                OldWalking = 16,
                OldRunning = 24,
                ShoveCalls = 0,
                OldOutfits = {},
                GroundPart = Instance.new("Part"),
            },
            HookGun = nil,
            esp_lib = {},
            playerCache = {},
            highlightCache = {},
            corpseCache = {},
            vehicleCache = {},
            crashSiteCache = {},
            zombieCache = {},
            Functions = {},
            PlayerESPSettings = {
                Enabled = false,
                Names = false,
                Boxes = false,
                HealthBar = false,
                HealthText = false,
                HealthBarBoost = false,
                LowHealthColor = Color3.fromRGB(255, 0, 0),
                HighHealthColor = Color3.fromRGB(0, 255, 0),
                Weapons = false,
                PrimaryWeapon = false,
                SecondaryWeapon = false,
                Distance = false,
                Highlight = false,
                MaxDistance = 1000,
            },
            GeneralESPSettings = {
                MaxHPVisibility = 100,
                TextCasing = "Default",
                Metric = "Meters",
            },
            CorpseESPSettings = {
                Enabled = false,
                Distance = false,
                Names = false,
                MaxDistance = 500,
            },
            VehicleESPSettings = {
                Enabled = false,
                Distance = false,
                Names = false,
                MaxDistance = 500,
            },
            CrashSiteESPSettings = {
                Enabled = false,
                Distance = false,
                Names = false,
                MaxDistance = 500,
            },
            ZombieESPSettings = {
                Enabled = false,
                Weapons = false,
                Distance = false,
                Names = false,
                MaxDistance = 500,
            },
            RequireFix = function(argument136, roles2)
                if typeof(roles2) ~= "Instance" or not roles2:IsA("ModuleScript") then
                    return nil
                end
                local ok4, result5 = pcall(require, roles2)
                if ok4 and result5 then
                    return result5
                end

                if Framework.Libraries and Framework.Libraries[roles2.Name] then
                    return Framework.Libraries[roles2.Name]
                end

                if Framework.Configs and Framework.Configs[roles2.Name] then
                    return Framework.Configs[roles2.Name]
                end
                return nil
            end,
        }

        local enabled65 = false
        local enabled66 = false
        local localPlayer3 = players4.LocalPlayer
        localPlayer3:GetMouse()
        a5aab7a81f59849e7c2e50d0ecd43092 = game.IsA
        a5aab7a81f59849e7c2e50d0ecd43092 = game.FindFirstChild
        a5aab7a81f59849e7c2e50d0ecd43092 = game.FindFirstChildWhichIsA
        a5aab7a81f59849e7c2e50d0ecd43092 = game.IsDescendantOf
        local result104 = n4d7f148d62e823289507e5c67c750b9.new()
        Mannequin = value232.Assets.Mannequin
        LootBins = Workspace.Map.Shared.LootBins
        Randoms = Workspace.Map.Shared.Randoms
        RandomsMap = Workspace.Map.Client.RandomEvents
        Vehicles = Workspace.Vehicles.Spawned
        Characters = Workspace.Characters
        Corpses = Workspace.Corpses
        Zombies = Workspace.Zombies
        Loot = Workspace.Loot
        local result105 = teleportService:RequireFix(value232.Client.Abstracts.ItemInitializers.Consumable)
        Consumable = result105
        local result106 = teleportService:RequireFix(value232.Client.Abstracts.ItemInitializers.Firearm)
        Firearm = result106
        local result107 = teleportService:RequireFix(value232.Client.Abstracts.Animators.Character)
        CharacterAnimator = result107

        repeat
            task.wait()
        until Framework.Classes.Players.get()

        local result108 = Framework.Classes.Players.get()
        PlayerClass = result108
        CharacterClass = PlayerClass.Character
        CharacterConfig = Framework.Configs.Character
        teleportService.OldWalking = CharacterConfig.MoveSpeeds.Walking
        teleportService.OldRunning = CharacterConfig.MoveSpeeds.Running
        setreadonly(CharacterConfig.MoveSpeeds, false)
        Globals = Framework.Configs.Globals
        Creator = Framework.Configs.CreatorData
        World = Framework.Libraries.World
        Network = Framework.Libraries.Network
        Cameras = Framework.Libraries.Cameras
        Bullets = Framework.Libraries.Bullets
        GLighting = Framework.Libraries.Lighting
        Interface = Framework.Libraries.Interface
        Resources = Framework.Libraries.Resources
        Raycasting = Framework.Libraries.Raycasting
        Keybinds = Framework.Libraries.Keybinds
        Discovery = Framework.Libraries.Discovery
        Maids = Framework.Classes.Maids
        CharacterM = Framework.Classes.Characters
        Animators = Framework.Classes.Animators
        VehicleController = Framework.Classes.VehicleControler
        local Hotbar_ = Interface:Get("Hotbar")
        Hotbar = Hotbar_
        local Fade_ = Interface:Get("Fade")
        Fade = Fade_
        local camera = Cameras:GetCamera("Character")
        CharacterCamera = camera
        local result109 = getupvalue(Network.Add, 1)
        Events = result109
        local result110 = getupvalue(Bullets.Fire, 1)
        GetSpreadAngle = result110
        local result111 = getupvalue(Bullets.Fire, 3)
        GetSpreadVector = result111
        local result112 = getupvalue(Bullets.Fire, 4)
        CastLocalBullet = result112
        local result113 = getupvalue(Bullets.Fire, 6)
        GetFireImpulse = result113
        local result114 = getupvalue(Bullets.Fire, 7)
        PlayShootSound = result114
        local result115 = getupvalue(Firearm, 7)
        AnimatedReload = result115
        local result116 = getupvalue(CastLocalBullet, 2)
        Effects = result116
        local result117 = getupvalue(CastLocalBullet, 3)
        Sounds = result117
        local result118 = getupvalue(CastLocalBullet, 6)
        ImpactEffects = result118
        local result119 = getupvalue(CastLocalBullet, 10)
        TryRicochet = result119
        local result120 = getupvalue(Animators.find, 1)
        AnimatorInstances = result120
        local result121 = getupvalue(World.GetInteractable, 2)
        interactables = result121

        if type(Events) == "function" then
            local result122 = getupvalue(Network.Add, 2)
            Events = result122
        end

        local value242 = nil
        local value243 = nil

        for item25, value244 in pairs(getgc(true)) do
            if type(value244) == "table" and rawget(value244, "Rate") == 0.05 then
                local action = value244.Action
                value242 = action
                value243 = getupvalue(action, 11)
            end
        end

        BoxMath = function(target2)
            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.calculateBox == "Dynamic" then
                local value245 = target2.Position - target2.CFrame.UpVector * 2.8
                local mouse7, value246 = currentCamera:WorldToViewportPoint(target2.Position + target2.CFrame.UpVector * 3)
                local mouse23, value247 = currentCamera:WorldToViewportPoint(value245)
                local result123 = math.max(math.floor(math.abs(mouse7.X - mouse23.X)), 2)
                local result124 = math.max(math.floor(math.abs(mouse23.Y - mouse7.Y)), 4)
                local vector2 = Vector2.new(math.max(result123, result124 / 2), result124)
                local vector22 = Vector2.new(math.floor(mouse7.X + mouse23.X) / 2 - vector2.X / 2, math.min(mouse7.Y, mouse23.Y))
                local value248 = value246 or value247
                return vector22, vector2, value248
            end

            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.calculateBox ~= "Static" then
                return
            end
            local value249 = target2.Position - target2.CFrame.UpVector * 2.8
            local mouse8, value250 = currentCamera:WorldToViewportPoint(target2.Position + target2.CFrame.UpVector * 2)
            local mouse24, value251 = currentCamera:WorldToViewportPoint(value249)
            local result125 = math.abs(mouse24.Y - mouse8.Y)
            local vector2 = Vector2.new(result125 / 2.5, result125)
            local vector22 = Vector2.new(math.floor((mouse8.X + mouse24.X) / 2 - vector2.X / 2), math.min(mouse8.Y, mouse24.Y))
            local value252 = value250 or value251
            return vector22, vector2, value252
        end

        teleportService.esp_lib.add_text = function(argument137, key13)
            if teleportService.playerCache[key13] then
                return
            end
            teleportService.playerCache[key13] = {}
            if teleportService.playerCache[key13].text then
                return
            end
            local text = Drawing.new("Text")
            text.Size = 14
            text.Center = true
            text.Outline = true
            text.Color = Color3.fromRGB(255, 255, 255)
            text.Visible = true
            local square = Drawing.new("Square")
            square.Thickness = 1
            square.Transparency = 1
            square.Filled = false
            square.Color = Color3.fromRGB(255, 255, 255)
            square.Visible = true
            square.ZIndex = 2
            local square2 = Drawing.new("Square")
            square2.Thickness = 2
            square2.Transparency = 1
            square2.Filled = false
            square2.Color = Color3.fromRGB(0, 0, 0)
            square2.Visible = true
            square2.ZIndex = 1
            local text2 = Drawing.new("Text")
            text2.Size = 14
            text2.Center = true
            text2.Outline = true
            text2.Color = Color3.fromRGB(255, 255, 255)
            text2.Visible = true
            local text3 = Drawing.new("Text")
            text3.Size = 10
            text3.Center = false
            text3.Outline = true
            text3.Color = Color3.fromRGB(255, 255, 255)
            text3.Visible = true
            local text4 = Drawing.new("Text")
            text4.Size = 10
            text4.Center = false
            text4.Outline = true
            text4.Color = Color3.fromRGB(255, 255, 255)
            text4.Visible = true
            local text5 = Drawing.new("Text")
            text5.Size = 14
            text5.Center = true
            text5.Outline = true
            text5.Color = Color3.fromRGB(255, 255, 255)
            text5.Visible = true
            local square3 = Drawing.new("Square")
            square3.Thickness = 1
            square3.Filled = true
            square3.Visible = true
            square3.Color = Color3.fromRGB(0, 0, 0)
            square3.ZIndex = 1
            local square4 = Drawing.new("Square")
            square4.Thickness = 1
            square4.Filled = true
            square4.Visible = true
            square4.Color = Color3.fromRGB(255, 165, 0)
            square4.ZIndex = 3
            local square5 = Drawing.new("Square")
            square5.Thickness = 1
            square5.Filled = true
            square5.Visible = true
            square5.Color = Color3.fromRGB(0, 255, 0)
            square5.ZIndex = 2
            local square6 = Drawing.new("Square")
            square6.Thickness = 0.05
            square6.Filled = false
            square6.Visible = true
            square6.Color = Color3.fromRGB(0, 0, 0)
            square6.ZIndex = 10
            local text6 = Drawing.new("Text")
            text6.Size = 10
            text6.Center = true
            text6.Outline = true
            text6.Color = Color3.fromRGB(255, 255, 255)
            text6.Visible = true
            local result126 = n4d7f148d62e823289507e5c67c750b9.new()

            teleportService.playerCache[key13] = {
                text = text,
                box = square,
                boxOutline = square2,
                weapon = text2,
                primaryWeapon = text3,
                secondaryWeapon = text4,
                distance = text5,
                health = square3,
                healthStim = square4,
                healthFill = square5,
                healthOutline = square6,
                healthText = text6,
                Maid = result126,
            }

            local connection = runService2.Heartbeat:Connect((function(key14, object91)
                return function()
                    if (not key14 or not key14.Parent) then
                        if (object91.playerCache[key14]) then
                            if object91.playerCache[key14].text then
                                object91.playerCache[key14].text:Remove()
                            end

                            if object91.playerCache[key14].box then
                                object91.playerCache[key14].box:Remove()
                            end

                            if object91.playerCache[key14].boxOutline then
                                object91.playerCache[key14].boxOutline:Remove()
                            end

                            if object91.playerCache[key14].weapon then
                                object91.playerCache[key14].weapon:Remove()
                            end

                            if object91.playerCache[key14].primaryWeapon then
                                object91.playerCache[key14].primaryWeapon:Remove()
                            end

                            if object91.playerCache[key14].secondaryWeapon then
                                object91.playerCache[key14].secondaryWeapon:Remove()
                            end

                            if object91.playerCache[key14].distance then
                                object91.playerCache[key14].distance:Remove()
                            end

                            if object91.playerCache[key14].health then
                                object91.playerCache[key14].health:Remove()
                            end

                            if object91.playerCache[key14].healthStim then
                                object91.playerCache[key14].healthStim:Remove()
                            end

                            if object91.playerCache[key14].healthFill then
                                object91.playerCache[key14].healthFill:Remove()
                            end

                            if object91.playerCache[key14].healthOutline then
                                object91.playerCache[key14].healthOutline:Remove()
                            end

                            if object91.playerCache[key14].healthText then
                                object91.playerCache[key14].healthText:Remove()
                            end

                            object91.playerCache[key14] = nil
                        end
                    end
                end
            end)(key13, teleportService))

            if teleportService.playerCache[key13].Maid then
                teleportService.playerCache[key13].Maid:GiveTask(connection)
            end
        end

        teleportService.esp_lib.add_highlight = function(argument138, player3)
            if teleportService.highlightCache[player3] then
                return
            end
            teleportService.highlightCache[player3] = {}
            if teleportService.highlightCache[player3].highlight then
                return
            end
            local highlight = Instance.new("Highlight")
            highlight.Enabled = true
            highlight.FillColor = Color3.fromRGB(255, 255, 255)
            highlight.FillTransparency = 0
            highlight.OutlineColor = Color3.fromRGB(0, 0, 0)
            highlight.OutlineTransparency = 0

            if player3.Character then
                highlight.Parent = player3.Character
            end

            local result127 = n4d7f148d62e823289507e5c67c750b9.new()
            teleportService.highlightCache[player3] = {highlight = highlight, Maid = result127}

            local connection = player3.CharacterAdded:Connect((function(object92)
                return function(parent4)
                    object92.Parent = parent4
                end
            end)(highlight))

            local connection2 = runService2.Heartbeat:Connect((function(key15, object93)
                return function()
                    if (not key15 or not key15.Parent) then
                        if (object93.highlightCache[key15]) then
                            if object93.highlightCache[key15].highlight then
                                object93.highlightCache[key15].highlight:Destroy()
                            end

                            if object93.highlightCache[key15].Maid and type(object93.highlightCache[key15].Maid.DoCleaning) == "function" then
                                object93.highlightCache[key15].Maid:DoCleaning()
                            end

                            object93.highlightCache[key15] = nil
                        end
                    end
                end
            end)(player3, teleportService))

            if teleportService.highlightCache[player3].Maid then
                teleportService.highlightCache[player3].Maid:GiveTask(connection)
                teleportService.highlightCache[player3].Maid:GiveTask(connection2)
            end
        end

        teleportService.esp_lib.add_text_item = function(argument139, items67, key16, text, color, enabled67, text2)
            if not items67[key16] then
                items67[key16] = {}
            end

            if items67[key16].text then
                return
            end
            local text3 = Drawing.new("Text")
            text3.Size = 14
            text3.Center = true
            text3.Outline = true
            text3.Color = color
            text3.Visible = true
            text3.Text = text
            local value253 = nil

            if enabled67 then
                local text4 = Drawing.new("Text")
                value253 = text4
                text4.Size = 14
                text4.Center = true
                text4.Outline = true
                text4.Color = color
                text4.Visible = true
                text4.Text = text2
            end

            local text4 = Drawing.new("Text")
            text4.Size = 14
            text4.Center = true
            text4.Outline = true
            text4.Color = color
            text4.Visible = true
            local result128 = n4d7f148d62e823289507e5c67c750b9.new()

            items67[key16] = {
                text = text3,
                extra = value253,
                distance = text4,
                Maid = result128,
            }

            result128:GiveTask(runService2.Heartbeat:Connect((function(key17, items68)
                return function()
                    if (not key17) then
                        if (items68[key17]) then
                            local value254 = items68[key17]

                            if (value254.text) then
                                value254.text:Remove()
                            end

                            if (value254.extra) then
                                value254.extra:Remove()
                            end

                            if (value254.distance) then
                                value254.distance:Remove()
                            end

                            if (value254.Maid) then
                                value254.Maid:DoCleaning()
                            end

                            items68[key17] = nil
                        end
                    end
                end
            end)(key16, items67)))
        end

        Corpses.ChildAdded:Connect(function(child)
            if child.Name ~= "Zombie" and not teleportService.corpseCache[child] then
                teleportService.esp_lib:add_text_item(teleportService.corpseCache, child, "Corpse of " .. child.Name, Color3.fromRGB(105, 105, 105))
            end
        end)

        local next249 = next
        local children, value255 = Corpses:GetChildren()

        for item26, value256 in next249, children, value255 do
            if value256.Name ~= "Zombie" and not teleportService.corpseCache[value256] then
                teleportService.esp_lib:add_text_item(teleportService.corpseCache, value256, "Corpse of " .. value256.Name, Color3.fromRGB(105, 105, 105))
            end
        end

        Vehicles.ChildAdded:Connect(function(child)
            if not teleportService.vehicleCache[child] then
                teleportService.esp_lib:add_text_item(teleportService.vehicleCache, child, child.Name, Color3.fromRGB(255, 255, 255))
            end
        end)

        local next310 = next
        local children2, value257 = Vehicles:GetChildren()

        for item27, value258 in next310, children2, value257 do
            if not teleportService.vehicleCache[value258] then
                teleportService.esp_lib:add_text_item(teleportService.vehicleCache, value258, value258.Name, Color3.fromRGB(255, 255, 255))
            end
        end

        RandomsMap.ChildAdded:Connect(function(child)
            if string.find(child.Name, "Crashsite") and not teleportService.crashSiteCache[child] then
                teleportService.esp_lib:add_text_item(teleportService.crashSiteCache, child, "Crash Site", Color3.fromRGB(255, 255, 255))
            end
        end)

        local next42 = next
        local children3, value259 = RandomsMap:GetChildren()

        for item28, value260 in next42, children3, value259 do
            if string.find(value260.Name, "Crashsite") and not teleportService.crashSiteCache[value260] then
                teleportService.esp_lib:add_text_item(teleportService.crashSiteCache, value260, "Crash Site", Color3.fromRGB(255, 255, 255))
            end
        end

        local function upper2(text42, name9)
            if name9 == "UpperCase" then
                return string.upper(text42)
            end

            if name9 == "LowerCase" then
                return string.lower(text42)
            end
            return text42
        end

        local function callback15(parabolaAdornment, parabolaAdornment2, numberValue36)
            local value261 = numberValue36 * numberValue36 * (3 - 2 * numberValue36)
            return Color3.new((1 - value261) * parabolaAdornment.R + value261 * parabolaAdornment2.R, (1 - value261) * parabolaAdornment.G + value261 * parabolaAdornment2.G, (1 - value261) * parabolaAdornment.B + value261 * parabolaAdornment2.B)
        end

        runService2.RenderStepped:Connect((function(players5, argument140, object94, object95, object96, callback16, callback17)
            return function()
                for item29, player4 in pairs(players5:GetPlayers()) do
                    if (player4 == argument140) then
                        continue
                    end

                    if (not object94.playerCache[player4] and object94.PlayerESPSettings.Enabled) then
                        object94.esp_lib:add_text(player4)
                    end

                    if (object94.PlayerESPSettings.Highlight and object94.PlayerESPSettings.Enabled) then
                        if (not object94.highlightCache[player4] or not object94.highlightCache[player4].highlight) then
                            object94.esp_lib:add_highlight(player4)
                        end

                        local highlight2 = (object94.highlightCache[player4] and object94.highlightCache[player4].highlight)

                        if (highlight2) then
                            highlight2.FillColor = object95.flags.playerHighlightFillColor
                            highlight2.FillTransparency = 1 - object94.PlayerESPSettings.HighlightFillTransparency
                            highlight2.OutlineColor = object95.flags.playerHighlightOutlineColor
                            highlight2.OutlineTransparency = 1 - object94.PlayerESPSettings.HighlightOutlineTransparency
                            highlight2.Enabled = true
                        end
                    elseif (object94.highlightCache[player4] and object94.highlightCache[player4].highlight) then
                        object94.highlightCache[player4].highlight.Enabled = false
                    end
                end

                for key18, player5 in pairs(object94.highlightCache) do
                    local character3 = key18.Character

                    if character3 and character3:FindFirstChild("HumanoidRootPart") then
                        local humanoidRootPart3 = character3.HumanoidRootPart
                        local result129, value262 = object96:WorldToViewportPoint((humanoidRootPart3.CFrame * CFrame.new(0, 3, 0)).Position)
                        local value263 = ((object94.GeneralESPSettings.Metric == "Meters" and (humanoidRootPart3.Position - object96.CFrame.Position).Magnitude / 3.5461) or (humanoidRootPart3.Position - object96.CFrame.Position).Magnitude)
                        local value264 = (key18.Stats.Health.Value or 0)
                        local numberValue37 = 100

                        if (value263 > object94.PlayerESPSettings.MaxDistance or not object94.PlayerESPSettings.Enabled) then
                            player5.highlight.Enabled = false
                        end

                        if (value264 <= 0) then
                            player5.highlight.Enabled = false
                        end
                    end
                end

                for key19, player6 in pairs(object94.playerCache) do
                    local character4 = key19.Character

                    if character4 and character4:FindFirstChild("HumanoidRootPart") then
                        local humanoidRootPart4 = character4.HumanoidRootPart
                        local mouse9, mouse25, value265 = BoxMath(humanoidRootPart4)
                        local result130, value266 = object96:WorldToViewportPoint((humanoidRootPart4.CFrame * CFrame.new(0, 3, 0)).Position)
                        local value267 = ((object94.GeneralESPSettings.Metric == "Meters" and (humanoidRootPart4.Position - object96.CFrame.Position).Magnitude / 3.5461) or (humanoidRootPart4.Position - object96.CFrame.Position).Magnitude)
                        local value268 = (key19.Stats.Health.Value or 0)
                        local numberValue38 = 100

                        if (value267 > object94.PlayerESPSettings.MaxDistance or not object94.PlayerESPSettings.Enabled) then
                            value265 = false
                        end

                        if (object94.PlayerESPSettings.Names and player6.text) then
                            player6.text.Text = ((object95.flags.useDisplayNames and callback16(key19.DisplayName, object94.GeneralESPSettings.TextCasing)) or callback16(key19.Name, object94.GeneralESPSettings.TextCasing))
                            player6.text.Position = Vector2.new(mouse9.X + mouse25.X / 2, mouse9.Y - 15)
                            player6.text.Color = object95.flags.playerNamesColor
                            player6.text.Visible = value265
                        elseif (player6.text) then
                            player6.text.Visible = false
                        end

                        if (object94.PlayerESPSettings.Boxes and player6.box) then
                            player6.box.Size = mouse25
                            player6.box.Position = mouse9
                            player6.box.Color = object95.flags.playerBoxesColor
                            player6.box.Visible = value265
                            player6.boxOutline.Size = mouse25
                            player6.boxOutline.Position = mouse9
                            player6.boxOutline.Visible = value265
                        elseif (player6.box and player6.boxOutline) then
                            player6.box.Visible = false
                            player6.boxOutline.Visible = false
                        end

                        if (object94.PlayerESPSettings.Weapons and player6.weapon) then
                            local model2 = character4.Equipped:FindFirstChildOfClass("Model")
                            local name10 = ((model2 and model2.Name) or "Hands")
                            player6.weapon.Text = callback16(name10, object94.GeneralESPSettings.TextCasing)
                            player6.weapon.Position = Vector2.new(mouse9.X + mouse25.X / 2, mouse9.Y + mouse25.Y + 2)
                            player6.weapon.Color = object95.flags.playerWeaponsColor
                            player6.weapon.Visible = value265
                        elseif (player6.weapon) then
                            player6.weapon.Visible = false
                        end

                        if (object94.PlayerESPSettings.PrimaryWeapon and player6.primaryWeapon and key19:FindFirstChild("Stats") and object95.flags.weaponFlagMode) then
                            local value269 = (key19.Stats:FindFirstChild("Primary") and key19.Stats.Primary.Value)
                            local value311 = (value269 ~= "" and value269 or "None")
                            player6.primaryWeapon.Text = callback16(value311, object94.GeneralESPSettings.TextCasing)
                            player6.primaryWeapon.Position = Vector2.new(mouse9.X + mouse25.X + 7.5, mouse9.Y - 2)
                            player6.primaryWeapon.Color = object95.flags.playerPrimaryWeaponColor
                            player6.primaryWeapon.Visible = value265
                        elseif (player6.primaryWeapon) then
                            player6.primaryWeapon.Visible = false
                        end

                        if (object94.PlayerESPSettings.SecondaryWeapon and player6.secondaryWeapon and key19:FindFirstChild("Stats") and object95.flags.weaponFlagMode) then
                            local value270 = (key19.Stats:FindFirstChild("Secondary") and key19.Stats.Secondary.Value)
                            local value312 = (value270 ~= "" and value270 or "None")
                            player6.secondaryWeapon.Text = callback16(value312, object94.GeneralESPSettings.TextCasing)
                            player6.secondaryWeapon.Position = Vector2.new(mouse9.X + mouse25.X + 7.5, mouse9.Y + 6.5)
                            player6.secondaryWeapon.Color = object95.flags.playerSecondaryWeaponColor
                            player6.secondaryWeapon.Visible = value265
                        elseif (player6.secondaryWeapon) then
                            player6.secondaryWeapon.Visible = false
                        end

                        if (object94.PlayerESPSettings.Distance and player6.distance) then
                            local value271 = ((object94.GeneralESPSettings.Metric == "Meters" and string.format("[%.1f meters]", value267)) or string.format("[%.1f studs]", value267))
                            player6.distance.Text = callback16(value271, object94.GeneralESPSettings.TextCasing)
                            player6.distance.Position = ((object94.PlayerESPSettings.Weapons and Vector2.new(mouse9.X + mouse25.X / 2, mouse9.Y + mouse25.Y + 15)) or Vector2.new(mouse9.X + mouse25.X / 2, mouse9.Y + mouse25.Y + 2))
                            player6.distance.Color = object95.flags.playerDistanceColor
                            player6.distance.Visible = value265
                        elseif (player6.distance) then
                            player6.distance.Visible = false
                        end

                        if (object94.PlayerESPSettings.HealthBar and player6.health and player6.healthFill and player6.healthOutline and player6.healthText) then
                            local value272 = ((object94.PlayerESPSettings.HealthBarBoost and ((key19.Stats.HealthBonus.Value or 0))) or 0)
                            local value273 = ((object94.PlayerESPSettings.HealthBarBoost and (value268 + value272)) or value268)
                            local value274 = value273 / 100
                            local value275 = value272 / 100
                            local value276 = mouse25.Y * value274
                            local value277 = mouse25.Y * value275
                            local result131 = math.min(value268, 100)
                            local value278 = (result131 / 100) * mouse25.Y
                            player6.health.Size = Vector2.new(4.4, mouse25.Y)
                            player6.health.Position = Vector2.new(mouse9.X - 7.5, mouse9.Y)
                            player6.health.Visible = value265

                            if (player6.healthFill) then
                                player6.healthFill.Size = Vector2.new(4.4, value278)
                                player6.healthFill.Position = Vector2.new(mouse9.X - 7.5, mouse9.Y + mouse25.Y - value278)
                                player6.healthFill.Color = callback17(object94.PlayerESPSettings.LowHealthColor, object94.PlayerESPSettings.HighHealthColor, math.clamp(result131 / 100, 0, 0.9))
                                player6.healthFill.Visible = value265
                            end

                            if (player6.healthOutline) then
                                player6.healthOutline.Size = Vector2.new(4.4, mouse25.Y)
                                player6.healthOutline.Position = Vector2.new(mouse9.X - 7.5, mouse9.Y)
                                player6.healthOutline.Visible = value265
                            end

                            if (player6.healthStim and value272 > 0.1) then
                                local value279 = (value272 / 100) * mouse25.Y

                                if value268 > 100 then
                                    player6.healthStim.Size = Vector2.new(4.4, value279)
                                    player6.healthStim.Position = Vector2.new(mouse9.X - 7.5, mouse9.Y + mouse25.Y - value278 - value279)
                                else
                                    player6.healthStim.Size = Vector2.new(4.4, value279)
                                    player6.healthStim.Position = Vector2.new(mouse9.X - 7.5, mouse9.Y + mouse25.Y - value279)
                                end

                                player6.healthStim.Visible = value265
                            elseif (player6.healthStim) then
                                player6.healthStim.Visible = false
                            end

                            if (player6.healthText and object94.PlayerESPSettings.HealthText) then
                                if value268 <= object94.GeneralESPSettings.MaxHPVisibility then
                                    player6.healthText.Text = string.format("%.1f", value273) .. "%"
                                    player6.healthText.Position = Vector2.new(player6.healthFill.Position.X - 12, player6.healthFill.Position.Y - 2)
                                    player6.healthText.Color = ((value272 <= 0.1 and callback17(object94.PlayerESPSettings.LowHealthColor, object94.PlayerESPSettings.HighHealthColor, math.clamp(result131 / 100, 0, 0.9))) or Color3.fromRGB(255, 165, 0))
                                    player6.healthText.Visible = value265
                                elseif (player6.healthText) then
                                    player6.healthText.Visible = false
                                end
                            elseif (player6.healthText) then
                                player6.healthText.Visible = false
                            end
                        else
                            player6.health.Visible = false
                            player6.healthStim.Visible = false
                            player6.healthOutline.Visible = false
                            player6.healthFill.Visible = false
                            player6.healthText.Visible = false
                        end

                        if (value268 <= 0) then
                            for item30, value280 in pairs(player6) do
                                value280.Visible = false
                            end
                        end
                    end
                end

                for key20, value281 in pairs(object94.corpseCache) do
                    if (key20) then
                        local primaryPart2 = key20.PrimaryPart

                        if (primaryPart2) then
                            local mouse10, value282 = object96:WorldToViewportPoint(primaryPart2.Position)
                            local value283 = ((object94.GeneralESPSettings.Metric == "Meters" and (primaryPart2.Position - object96.CFrame.Position).Magnitude / 3.5461) or (primaryPart2.Position - object96.CFrame.Position).Magnitude)

                            if (value283 > object94.CorpseESPSettings.MaxDistance or not object94.CorpseESPSettings.Enabled) then
                                value282 = false
                            end

                            if (object94.CorpseESPSettings.Enabled and object94.CorpseESPSettings.Names and value281.text) then
                                value281.text.Position = Vector2.new(mouse10.X, mouse10.Y - 12)
                                value281.text.Color = object95.flags.corpseNamesColor
                                value281.text.Visible = value282
                            elseif (value281.text) then
                                value281.text.Visible = false
                            end

                            if (object94.CorpseESPSettings.Enabled and object94.CorpseESPSettings.Distance and value281.distance) then
                                value281.distance.Text = (object94.GeneralESPSettings.Metric == "Meters" and string.format("[%.1f meters]", value283) or string.format("[%.1f studs]", value283))
                                value281.distance.Position = ((object94.CorpseESPSettings.Names and Vector2.new(mouse10.X, mouse10.Y)) or Vector2.new(mouse10.X, mouse10.Y - 12))
                                value281.distance.Color = object95.flags.corpseDistanceColor
                                value281.distance.Visible = value282
                            elseif (value281.distance) then
                                value281.distance.Visible = false
                            end
                        else
                            if (value281.text) then
                                value281.text.Visible = false
                            end

                            if (value281.distance) then
                                value281.distance.Visible = false
                            end
                        end
                    end
                end

                for key21, value284 in pairs(object94.vehicleCache) do
                    if (key21) then
                        local primaryPart3 = key21.PrimaryPart

                        if (primaryPart3) then
                            local mouse11, value285 = object96:WorldToViewportPoint(primaryPart3.Position)
                            local value286 = ((object94.GeneralESPSettings.Metric == "Meters" and (primaryPart3.Position - object96.CFrame.Position).Magnitude / 3.5461) or (primaryPart3.Position - object96.CFrame.Position).Magnitude)

                            if (value286 > object94.VehicleESPSettings.MaxDistance or not object94.VehicleESPSettings.Enabled) then
                                value285 = false
                            end

                            if (object94.VehicleESPSettings.Enabled and object94.VehicleESPSettings.Names and value284.text) then
                                value284.text.Position = Vector2.new(mouse11.X, mouse11.Y - 12)
                                value284.text.Color = object95.flags.vehicleNamesColor
                                value284.text.Visible = value285
                            elseif (value284.text) then
                                value284.text.Visible = false
                            end

                            if (object94.VehicleESPSettings.Enabled and object94.VehicleESPSettings.Distance and value284.distance) then
                                value284.distance.Text = (object94.GeneralESPSettings.Metric == "Meters" and string.format("[%.1f meters]", value286) or string.format("[%.1f studs]", value286))
                                value284.distance.Position = ((object94.VehicleESPSettings.Names and Vector2.new(mouse11.X, mouse11.Y)) or Vector2.new(mouse11.X, mouse11.Y - 12))
                                value284.distance.Color = object95.flags.vehicleDistanceColor
                                value284.distance.Visible = value285
                            elseif (value284.distance) then
                                value284.distance.Visible = false
                            end
                        else
                            if (value284.text) then
                                value284.text.Visible = false
                            end

                            if (value284.distance) then
                                value284.distance.Visible = false
                            end
                        end
                    end
                end

                for key23, value287 in pairs(object94.crashSiteCache) do
                    if (key23) then
                        local primaryPart4 = key23.PrimaryPart

                        if (primaryPart4) then
                            local mouse12, value288 = object96:WorldToViewportPoint(primaryPart4.Position)
                            local value289 = ((object94.GeneralESPSettings.Metric == "Meters" and (primaryPart4.Position - object96.CFrame.Position).Magnitude / 3.5461) or (primaryPart4.Position - object96.CFrame.Position).Magnitude)

                            if (value289 > object94.CrashSiteESPSettings.MaxDistance or not object94.CrashSiteESPSettings.Enabled) then
                                value288 = false
                            end

                            if (object94.CrashSiteESPSettings.Enabled and object94.CrashSiteESPSettings.Names and value287.text) then
                                value287.text.Position = Vector2.new(mouse12.X, mouse12.Y - 12)
                                value287.text.Color = object95.flags.crashSiteNamesColor
                                value287.text.Visible = value288
                            elseif (value287.text) then
                                value287.text.Visible = false
                            end

                            if (object94.CrashSiteESPSettings.Enabled and object94.CrashSiteESPSettings.Distance and value287.distance) then
                                value287.distance.Text = (object94.GeneralESPSettings.Metric == "Meters" and string.format("[%.1f meters]", value289) or string.format("[%.1f studs]", value289))
                                value287.distance.Position = ((object94.CrashSiteESPSettings.Names and Vector2.new(mouse12.X, mouse12.Y)) or Vector2.new(mouse12.X, mouse12.Y - 12))
                                value287.distance.Color = object95.flags.crashSiteDistanceColor
                                value287.distance.Visible = value288
                            elseif (value287.distance) then
                                value287.distance.Visible = false
                            end
                        else
                            if (value287.text) then
                                value287.text.Visible = false
                            end

                            if (value287.distance) then
                                value287.distance.Visible = false
                            end
                        end
                    else
                        if (value287.text) then
                            value287.text.Visible = false
                        end

                        if (value287.distance) then
                            value287.distance.Visible = false
                        end
                    end
                end
            end
        end)(players4, localPlayer3, teleportService, n1703a89252a94a3cb5cd02ad3d6ea642, currentCamera, upper2, callback15))

        a5aab7a81f59849e7c2e50d0ecd43092 = {
            {"ATVCrashsiteRenegade01", false},
            {"BankTruckRobbery01", false},
            {"BeachedAluminumBoat01", false},
            {"BeechcraftGemBroker01", false},
            {"C-123ProviderMilitary01", true},
            {"C-123ProviderMilitary02", true},
            {"CampSovietBandit01", true},
            {"ConstructionWorksite01", false},
            {"CrashEasterBus01", true},
            {"CrashPrisonBus01", false},
            {"EasterNestEvent01", true},
            {"FuddCampsite01", false},
            {"FuneralProcession01", false},
            {"GraveFresh01", false},
            {"GraveNumberOne1", false},
            {"LifePreserverMilitary01", true},
            {"LifePreserverSoviet01", true},
            {"LifePreserverSpecOps01", true},
            {"LongswordStone01", true},
            {"MilitaryBlockade01", true},
            {"MilitaryConvoy01", true},
            {"ParamedicScene01", false},
            {"PartyTrailerDisco01", true},
            {"PartyTrailerTechnoGold", true},
            {"PartyTrailerTechnoGoldDeagleMod1", true},
            {"PirateTreasure01", true},
            {"PoliceBlockade01", false},
            {"PoolsClosed01", false},
            {"PopupCampsite01", false},
            {"PopupFishing01", false},
            {"PopupFishing02", false},
            {"RandomCrashCessna01", false},
            {"SeahawkCrashsite04", true},
            {"SeahawkCrashsite05", true},
            {"SeahawkCrashsite06", true},
            {"SeahawkCrashsite07", true},
            {"SeahawkCrashsiteRogue01", true},
            {"SedanHaul01", false},
            {"SpecialForcesCrash01", true},
            {"StashFood01", false},
            {"StashFood02", false},
            {"StashFood03", false},
            {"StashGeneral01", false},
            {"StashGeneral02", false},
            {"StashGeneral03", false},
            {"StashMedical01", false},
            {"StashMedical02", false},
            {"StashMedical03", false},
            {"StashWeaponHigh01", false},
            {"StashWeaponHigh02", false},
            {"StashWeaponHigh03", false},
            {"StashWeaponMid01", false},
            {"StashWeaponMid02", false},
            {"StashWeaponMid03", false},
            {"StrandedStation01", false},
            {"StrandedStationKeyboard01", false},
            {"ValentinesBachelor01", false},
        }

        a5aab7a81f59849e7c2e50d0ecd43092 = {
            {"Containers", false},
            {"Accessories", true},
            {"Ammo", false},
            {"Attachments", false},
            {"Backpacks", false},
            {"Belts", true},
            {"Clothing", true},
            {"Consumables", true},
            {"Firearms", false},
            {"Hats", true},
            {"Medical", false},
            {"Melees", false},
            {"Miscellaneous", false},
            {"Utility", false},
            {"VehicleParts", false},
            {"Vests", true},
        }

        a5aab7a81f59849e7c2e50d0ecd43092 = {
            {"Presets.Behavior Boss Level 01", true},
            {"Presets.Behavior Boss Level 02", true},
            {"Presets.Behavior Boss Level 03", true},
            {"Presets.Behavior Common Level 01", false},
            {"Presets.Behavior Common Level 02", false},
            {"Presets.Behavior Common Level 03", false},
            {"Presets.Behavior Common Thrall Level 01", false},
            {"Presets.Behavior MiniBoss Level 01", false},
            {"Presets.Behavior MiniBoss Level 02", false},
            {"Presets.Skin Tone Dark", false},
            {"Presets.Skin Tone Dark Servant", false},
            {"Presets.Skin Tone Light", false},
            {"Presets.Skin Tone LightMid", false},
            {"Presets.Skin Tone LightMidDark", false},
            {"Presets.Skin Tone Mid", false},
            {"Presets.Skin Tone MidDark", false},
            {"Presets.Skin Tone Servant", false},
        }

        local items69 = {
            "Chat Message Send",
            "Ping Return",
            "Bullet Impact Interaction",
            "Crouch Audio Mute",
            "Zombie Pushback Force Request",
            "Camera CFrame Report",
            "Movestate Sync Request",
            "Update Character Position",
            "Map Icon History Sync",
            "Playerlist Staff Icon Get",
            "Request Physics State Sync",
            "Inventory Sync Request",
            "Wardrobe Resync Request",
            "Door Interact ",
            "Sorry Mate, Wrong Path :/",
        }

        a5aab7a81f59849e7c2e50d0ecd43092 = {
            [110] = "Contractor",
            [120] = "Moderator",
            [125] = "Senior Moderator",
            [130] = "Administrator",
            [160] = "Chief Administrator",
            [200] = "Developer",
            [255] = "Host",
        }

        local items70 = {}

        for item31, value290 in pairs({
            "Character Humanoid Update",
            "Character Root Update",
            "Get Player Stance Speed",
            "Get Player Stance Speed",
            "Force Charcter Save",
            "Update Character State",
            "Sync Near Chunk Loot",
            "Zombie State Resync Attempt",
            "Update Character Position",
            "Resync Character Physics",
            "Resync Leaderboard",
            "Sync Debug Info",
            "Statistic Report",
            "Animator State Desync Check",
        }) do
            items70[value290] = true
        end

        InEnemyTeam = function(object97)
            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.checkTeam then
                return true
            end

            if SquadData and SquadData.Members and table.find(SquadData.Members, object97.Name) then
                return false
            end
            return true
        end

        SolveTrajectory = function(numberValue39, mouse13, argument141, argument142)
            local noVelocityY = n1703a89252a94a3cb5cd02ad3d6ea642.flags.noVelocityY
            local vector = noVelocityY and Vector3.new(mouse13.X, 0, mouse13.Z) or mouse13
            return numberValue39 + vector * argument141 + Vector3.new(0, math.abs(argument142), 0) * argument141 * argument141
        end

        local function isHitCharacter(argument143)
            if Raycasting:IsHitCharacter(argument143) then
                return true, "Character"
            end

            if Raycasting:IsHitZombie(argument143) then
                return true, "Zombie"
            end

            if Raycasting:IsHitVehicle(argument143) then
                return true, "Vehicle"
            end

            if not World:GetInteractable(argument143) then
                return false, "World"
            end
            return true, "Interactable"
        end

        local function send(callback18, callback19, breakpoint, argument144, argument145, ...)
            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.instantReload then
                return callback18(breakpoint, argument144, argument145, ...)
            end
            local breakpoint2 = callback19(breakpoint, argument144, argument145)

            if breakpoint2 then
                Network:Send("Character Reload Firearm Initiated", breakpoint.Id, breakpoint2.Id)

                if breakpoint.FireConfig.InternalMag then
                    for index4 = 1, breakpoint.FireConfig.InternalMagSize do
                        Network:Send("Character Reload Firearm Committed", breakpoint.Id, breakpoint2.Id)
                    end
                else
                    Network:Send("Character Reload Firearm Committed", breakpoint.Id, breakpoint2.Id)
                end

                Network:Send("Character Reload Firearm Clear", breakpoint.Id, breakpoint2.Id)
            end

            return true
        end

        teleportService.findUpvalue = function(argument146, argument147, argument148)
            if type(argument147) ~= "function" then
                print("Debug Error:")
                error("TargetFunction is not a valid function")
            end

            local next250 = next
            local result132, value291 = debug.getupvalues(argument147)

            for item32, value292 in next250, result132, value291 do
                if type(value292) == "function" and debug.getinfo(value292).name == argument148 then
                    return value292
                end
            end

            return nil
        end

        teleportService.findUpvalues = function(argument149, argument150, items71)
            if type(argument150) ~= "function" then
                error("TargetFunction must be a function")
            end

            local items72 = {}
            local numberValue40 = 1

            while true do
                local ok4, result5, result6 = pcall(debug.getupvalue, argument150, numberValue40)
                if not ok4 or not result5 then
                    break
                end

                if items71[result5] or table.find(items71, result5) then
                    items72[result5] = result6
                end

                numberValue40 = numberValue40 + 1
            end

            return items72
        end

        teleportService.hookAndTostringSpoof = function(argument151, items73, key24, callback20)
            local value293 = items73[key24]

            if not value293 then
                error(string.format("Method '%s' not found in the given object.", key24))
            end

            items73[key24] = setmetatable({}, {
                __call = function(argument152, ...)
                    return callback20(...)
                end,
                __tostring = function()
                    return tostring(value293)
                end,
            })

            return value293
        end

        teleportService.upvalueSafeHook = function(argument153, argument154, callback21)
            if type(argument154) ~= "function" then
                error("TargetFunction is not a valid function")
            end

            local items74 = {}
            local numberValue41 = 1

            while true do
                local ok4, result5, result6 = pcall(debug.getupvalue, argument154, numberValue41)
                if not ok4 or not result5 then
                    break
                end
                table.insert(items74, {Name = result5, Index = numberValue41, Value = result6})
                numberValue41 = numberValue41 + 1
            end

            local function argument155(...)
                return callback21(...)
            end

            for item33, styleDerive in ipairs(items74) do
                pcall(debug.setupvalue, argument155, styleDerive.Index, styleDerive.Value)
            end

            pcall(debug.setupvalue, argument154, 1, argument155)
            return argument154
        end

        teleportService.environmentHook = function(argument156, argument157, callback22)
            if type(argument157) ~= "function" then
                error("TargetFunction is not a valid function")
            end

            local env = getfenv(argument157)

            local object98 = setmetatable({}, {
                __index = function(argument158, name11)
                    if name11 == "OldFunction" then
                        return argument157
                    end
                    return env[name11]
                end,
                __newindex = function(argument159, key25, argument160)
                    env[key25] = argument160
                end,
            })

            setfenv(argument157, object98)

            return function(...)
                return callback22(...)
            end
        end

        teleportService.ModVehicle = function(argument161)
            local value294 = nil
            local vehicle = argument161

            if typeof(argument161) ~= "Instance" then
                if not CharacterClass or not CharacterClass.Vehicle then
                    return
                end
                vehicle = CharacterClass.Vehicle
            end

            if not Framework or not Framework.Classes then
                return
            end

            if not Framework.Classes.VehicleControler then
                return
            end
            local tween5 = Framework.Classes.VehicleControler.get(vehicle)
            if not tween5 then
                return
            end
            local result133 = teleportService:RequireFix(tween5.Instance.Config)

            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleModsEnabled then
                local physics = tween5.Config.Physics
                local driveSpeed = result133.Physics.DriveSpeed
                local driveSpeedEnabled = n1703a89252a94a3cb5cd02ad3d6ea642.flags.driveSpeedEnabled
                local vehicleDriveSpeed = driveSpeedEnabled and n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleDriveSpeed or 1
                physics.DriveSpeed = driveSpeed * vehicleDriveSpeed
                local physics2 = tween5.Config.Physics
                local reverseSpeed = result133.Physics.ReverseSpeed
                local reverseSpeedEnabled = n1703a89252a94a3cb5cd02ad3d6ea642.flags.reverseSpeedEnabled
                local vehicleReverseSpeed = reverseSpeedEnabled and n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleReverseSpeed or 1
                physics2.ReverseSpeed = reverseSpeed * vehicleReverseSpeed
                local physics3 = tween5.Config.Physics
                local steerResponce = result133.Physics.SteerResponce
                local steeringResponseEnabled = n1703a89252a94a3cb5cd02ad3d6ea642.flags.steeringResponseEnabled
                local vehicleSteerResponse = steeringResponseEnabled and n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleSteerResponse or 1
                physics3.SteerResponce = steerResponce * vehicleSteerResponse
                tween5.SteerSolver.Speed = tween5.Config.Physics.SteerResponce
                local physics4 = tween5.Config.Physics
                local throttleResponce = result133.Physics.ThrottleResponce
                local throttleReponseEnabled = n1703a89252a94a3cb5cd02ad3d6ea642.flags.throttleReponseEnabled
                local vehicleThrottleResponse = throttleReponseEnabled and n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleThrottleResponse or 1
                physics4.ThrottleResponce = throttleResponce * vehicleThrottleResponse
                tween5.ThrottleSolver.Speed = tween5.Config.Physics.ThrottleResponce
                local physics5 = tween5.Config.Physics
                local fullSteeringUntil = result133.Physics.FullSteeringUntil
                local fullSteeringEnabled = n1703a89252a94a3cb5cd02ad3d6ea642.flags.fullSteeringEnabled
                local vehicleFullSteering = fullSteeringEnabled and n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleFullSteering or 1
                physics5.FullSteeringUntil = fullSteeringUntil * vehicleFullSteering
                local physics6 = tween5.Config.Physics
                local noSteeringAfter = result133.Physics.NoSteeringAfter
                local noSteeringEnabled = n1703a89252a94a3cb5cd02ad3d6ea642.flags.noSteeringEnabled
                local vehicleNoSteering = noSteeringEnabled and n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleNoSteering or 1
                physics6.NoSteeringAfter = noSteeringAfter * vehicleNoSteering
                local physics7 = tween5.Config.Physics
                local fakeRepairedVehicle = n1703a89252a94a3cb5cd02ad3d6ea642.flags.fakeRepairedVehicle
                local boatMode = fakeRepairedVehicle or result133.Physics.BoatMode
                physics7.BoatMode = boatMode

                if tween5.Config.Physics.FloorRaycastCount then
                    local physics8 = tween5.Config.Physics
                    local floorRaycastCount = result133.Physics.FloorRaycastCount
                    local floorRayCountEnabled = n1703a89252a94a3cb5cd02ad3d6ea642.flags.floorRayCountEnabled
                    local vehicleFloorRaycount = floorRayCountEnabled and n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleFloorRaycount or 1
                    physics8.FloorRaycastCount = floorRaycastCount * vehicleFloorRaycount
                end

                local next251 = next
                local materialGrip = tween5.Config.Physics.MaterialGrip

                while true do
                    local result134, part = next251(materialGrip, value294)
                    if result134 == nil then
                        break
                    end
                    value294 = result134
                    local frictionEnabled = n1703a89252a94a3cb5cd02ad3d6ea642.flags.frictionEnabled
                    local vehicleFrictionValue = frictionEnabled and n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleFrictionValue or result133.Physics.MaterialGrip[result134].Friction
                    part.Friction = vehicleFrictionValue
                end

                local value295 = nil
                local next311 = next
                local wheels = tween5.Config.Physics.Wheels

                while true do
                    local result135, part2 = next311(wheels, value295)
                    if result135 == nil then
                        break
                    end
                    value295 = result135
                    local frictionEnabled = n1703a89252a94a3cb5cd02ad3d6ea642.flags.frictionEnabled
                    local vehicleFrictionValue = frictionEnabled and n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleFrictionValue or result133.Physics.Wheels[result135].Friction
                    part2.Friction = vehicleFrictionValue
                end
            else
                tween5.Config.Physics.DriveSpeed = result133.Physics.DriveSpeed
                tween5.Config.Physics.ReverseSpeed = result133.Physics.ReverseSpeed
                tween5.Config.Physics.SteerResponce = result133.Physics.SteerResponce
                tween5.SteerSolver.Speed = tween5.Config.Physics.SteerResponce
                tween5.Config.Physics.ThrottleResponce = result133.Physics.ThrottleResponce
                tween5.ThrottleSolver.Speed = tween5.Config.Physics.ThrottleResponce
                tween5.Config.Physics.FullSteeringUntil = result133.Physics.FullSteeringUntil
                tween5.Config.Physics.NoSteeringAfter = result133.Physics.NoSteeringAfter
                tween5.Config.Physics.BoatMode = result133.Physics.BoatMode

                if tween5.Config.Physics.FloorRaycastCount then
                    tween5.Config.Physics.FloorRaycastCount = result133.Physics.FloorRaycastCount
                end

                local next252 = next
                local materialGrip = tween5.Config.Physics.MaterialGrip

                while true do
                    local result136, part3 = next252(materialGrip, value294)
                    if result136 == nil then
                        break
                    end
                    value294 = result136
                    part3.Friction = result133.Physics.MaterialGrip[result136].Friction
                end

                local value296 = nil
                local next312 = next
                local wheels = tween5.Config.Physics.Wheels

                while true do
                    local result137, part4 = next312(wheels, value296)
                    if result137 == nil then
                        break
                    end
                    value296 = result137
                    part4.Friction = result133.Physics.Wheels[result137].Friction
                end
            end
        end

        teleportService.Teleport = function(argument162, cFrame, enabled68, argument163, enabled69, enabled70)
            if not PlayerClass or not CharacterClass or not CharacterClass.RootPart then
                return
            end
            local rootPart = CharacterClass.RootPart

            if enabled69 then
                rootPart.CanCollide = false
            end

            if enabled70 then
                local children4 = CharacterClass:GetChildren()

                for item34, part5 in pairs(children4) do
                    if part5:IsA("BasePart") then
                        part5.Anchored = false
                    end
                end
            end

            if enabled68 then
                local tweenInfo = TweenInfo.new
                local numberValue42 = argument163 or 1
                local result138 = tweenInfo(numberValue42, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
                local tween = tweenService2:Create(rootPart, result138, {CFrame = cFrame})
                tween:Play()
                tween.Completed:Wait()
            else
                rootPart.CFrame = cFrame
            end

            if enabled69 then
                rootPart.CanCollide = true
            end
        end

        teleportService.isVisible = function(argument164, numberValue43, argument165, argument166, object99)
            local raycastParams = argument166 or RaycastParams.new()
            local rayParams2 = raycastParams
            local filterDescendantsInstances = raycastParams.FilterDescendantsInstances
            local filterDescendantsInstances2 = filterDescendantsInstances or {}
            rayParams2.FilterDescendantsInstances = filterDescendantsInstances2
            table.insert(rayParams2.FilterDescendantsInstances, object99)
            local hit = workspace:Raycast(numberValue43, (argument165 - numberValue43).Unit * (argument165 - numberValue43).Magnitude, rayParams2)
            if hit and hit.Instance and not object99:IsAncestorOf(hit.Instance) then
                return false
            end
            return true
        end

        teleportService.GetNearestEnemiesToCharacter = function(object100, numberValue44, enabled71, enabled72, enabled73)
            local playerClass = PlayerClass
            local character = playerClass and PlayerClass.Character
            if not character then
                return
            end
            local items75 = {}
            local result139, value297, value298 = pairs(players4:GetPlayers())
            local value299 = value298
            local value300 = result139
            local value301 = value297

            while true do
                local result140, player7 = value300(value301, value299)
                if result140 == nil then
                    break
                end
                value299 = result140

                if player7:FindFirstChild("Stats") then
                    local health = player7.Stats.Health
                    local value302 = health and player7.Stats.Health.Value or 0

                    if player7 ~= localPlayer3 and value302 > 0 then
                        local character2 = player7.Character

                        if character2 then
                            local primaryPart = character2.PrimaryPart

                            if primaryPart then
                                local items76 = {
                                    Head = character2:FindFirstChild("Head"),
                                    UpperTorso = character2:FindFirstChild("UpperTorso"),
                                    LowerTorso = character2:FindFirstChild("LowerTorso"),
                                    LeftUpperArm = character2:FindFirstChild("LeftUpperArm"),
                                    RightUpperArm = character2:FindFirstChild("RightUpperArm"),
                                    LeftUpperLeg = character2:FindFirstChild("LeftUpperLeg"),
                                    RightUpperLeg = character2:FindFirstChild("RightUpperLeg"),
                                }

                                if (character.RootPart.Position - primaryPart.Position).Magnitude < numberValue44 then
                                    local value303

                                    if enabled73 then
                                        value303 = false
                                    else
                                        value303 = true
                                    end

                                    if enabled73 then
                                        for item35, value304 in pairs(items76) do
                                            if value304 and object100:isVisible(character.RootPart.Position, value304.Position, nil, primaryPart.Parent) then
                                                value303 = true
                                                break
                                            end
                                        end

                                        value299 = result140
                                    end

                                    if value303 then
                                        if enabled71 then
                                            table.insert(items75, primaryPart)
                                        else
                                            table.insert(items75, character2)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end

            if enabled72 then
                for item36, child in pairs(Zombies.Mobs:GetChildren()) do
                    local primaryPart = child.PrimaryPart

                    if primaryPart and (character.RootPart.Position - primaryPart.Position).Magnitude < numberValue44 then
                        if enabled71 then
                            table.insert(items75, primaryPart)
                        else
                            table.insert(items75, child)
                        end
                    end
                end
            end

            return items75
        end

        teleportService.DeepCopy = function(argument167, argument168)
            local value305 = nil
            local value306

            if type(argument168) == "table" then
                local items77 = {}
                value306 = items77
                local next253 = next

                while true do
                    local result141, value307 = next253(argument168, value305)
                    if result141 == nil then
                        break
                    end
                    value305 = result141
                    items77[teleportService:DeepCopy(result141)] = teleportService:DeepCopy(value307)
                end

                setmetatable(items77, teleportService:DeepCopy(getmetatable(argument168)))
            else
                value306 = argument168
            end

            return value306
        end

        teleportService.GetPing = function(argument169)
            local ping = Network:GetPing()
            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.dbgPingSpoof and n1703a89252a94a3cb5cd02ad3d6ea642.flags.dbgPingSpoofValue then
                local value308 = n1703a89252a94a3cb5cd02ad3d6ea642.flags.dbgPingSpoofValue + Random.new():NextNumber(-0.05, 0.05)
                return math.max(value308, 0)
            end

            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.acDisabler or n1703a89252a94a3cb5cd02ad3d6ea642.flags.acDisablerMode ~= "Partial" then
                return ping
            end
            local value309 = 4 + Random.new():NextNumber(0.25, 0.75)
            return math.max(value309 - ping, 0)
        end

        local items78 = {}
        local now4 = tick()

        task.defer(function()
            local value313 = nil

            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.detectSpectators then
                local next254 = next

                while true do
                    local result142 = next254(items78, value313)
                    if result142 == nil then
                        break
                    end
                    value313 = result142
                    n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2(result142.Name .. " is currently in Spectate.", 10, 0.5)
                end
            end
        end)

        if game.PlaceId ~= 10077968348 then
            runService2.Heartbeat:Connect(function(deltaTime)
                if tick() - now4 < 0.1 then
                    return
                end
                now4 = tick()
                local next255 = next
                local players, value314 = players4:GetPlayers()

                for item37, player8 in next255, players, value314 do
                    if player8 ~= localPlayer3 and player8:FindFirstChild("Stats") and player8.Parent == players4 then
                        if not player8.Character and player8.Stats.Health.Value > 0 then
                            if not items78[player8] then
                                items78[player8] = true

                                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.detectSpectators then
                                    n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2(player8.Name .. " has went into spectate.", 10, 0.5)
                                end
                            end
                        elseif items78[player8] then
                            items78[player8] = nil

                            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.detectSpectators then
                                n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2(player8.Name .. " has exited spectate.", 10, 0.5)
                            end
                        end
                    end
                end
            end)
        end

        if CharacterClass and CharacterClass.Vehicle then
            local tween6 = VehicleController.get(CharacterClass.Vehicle)
            tween6.Config = teleportService:DeepCopy(teleportService:RequireFix(tween6.Instance.Config))
        end

        HookCharacter = function(argument170)
            CharacterClass = argument170

            if teleportService.HookGun then
                teleportService.HookGun:Disconnect()
                teleportService.HookGun = nil
            end

            teleportService.HookGun = CharacterClass.EquipmentChanged:Connect((function(object101, callback23)
                return function(name12, inputAction)
                    if (name12 ~= "Equipped") then
                        return
                    end

                    if (inputAction.Type ~= "Firearm") then
                        return
                    end
                    local onReload = inputAction.OnReload
                    local onUse = inputAction.OnUse

                    if (onReload and type(onReload) == "function") then
                        local result143 = object101:findUpvalue(onReload, "findReloadAmmo")

                        onReload = object101:hookAndTostringSpoof(inputAction, "OnReload", function(...)
                            return callback23(onReload, result143, ...)
                        end)
                    end
                end
            end)(teleportService, send))

            local hasPerk = CharacterClass.HasPerk

            CharacterClass.HasPerk = clonefunction(function(argument171, name13, ...)
                local items79 = {hasPerk(argument171, name13, ...)}
                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.alwaysMapCompass and (name13 == "Compass" or name13 == "Map") then
                    return true, items79[2]
                end
                return table.unpack(items79)
            end)

            local value315 = nil

            value315 = hookfunction(CharacterClass.Unequip, (function(object102)
                return function(argument172, ...)
                    if (object102.firemodeConnection) then
                        object102.firemodeConnection:Disconnect()
                        object102.firemodeConnection = nil
                    end

                    return value315(argument172, ...)
                end
            end)(teleportService))

            local value316 = nil

            value316 = hookfunction(CharacterClass.Animator.RawStepFunction, newcclosure(clonefunction(function(...)
                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.noFootstepSounds then
                    CharacterClass.RootPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                end

                return value316(...)
            end)))

            local value317 = nil

            value317 = hookfunction(CharacterClass.Actions.Jump, newcclosure(clonefunction(function(object103, ...)
                local items80 = {...}

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.noJumpDebounce then
                    object103.JumpDebounce = 0
                end

                return value317(object103, ...)
            end)))

            local toolAction = CharacterClass.Actions.ToolAction

            CharacterClass.Actions.ToolAction = clonefunction(function(object104, ...)
                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.fireModes then
                    if not object104.EquippedItem then
                        return toolAction(object104, ...)
                    end
                    local fireModes = object104.EquippedItem.FireModes
                    if not fireModes then
                        return toolAction(object104, ...)
                    end

                    for item38, value318 in ipairs({"Semiautomatic", "Automatic", "Burst"}) do
                        if not table.find(fireModes, value318) then
                            setreadonly(fireModes, false)
                            table.insert(fireModes, value318)
                            setreadonly(fireModes, true)
                        end
                    end
                end

                return toolAction(object104, ...)
            end)
        end

        if PlayerClass.Character then
            HookCharacter(CharacterClass)
        end

        PlayerClass.CharacterAdded:Connect(function(character)
            HookCharacter(character)
        end)

        Interface:GetVisibilityChangedSignal("Map"):Connect(function(argument173)
            if argument173 and n1703a89252a94a3cb5cd02ad3d6ea642.flags.mapEsp then
                Interface:Get("Map"):EnableGodview()
                local next256 = next
                local children4, value319 = Interface:Get("Map").Gui.ClipBin.DragBin:GetChildren()

                for item39, value320 in next256, children4, value319 do
                    if value320.Name == "SquadMarker" and value320.MarkerCenter.Tooltip.TextLabel.Text == localPlayer3.Name and value320.Visible then
                        value320.Visible = false
                    end
                end
            else
                Interface:Get("Map"):DisableGodview()
            end
        end)

        teleportService.Functions.AntiFlip = function(enabled74)
            if not enabled74 then
                result104.AntiFlip = nil
                return
            end

            result104.AntiFlip = runService2.Heartbeat:Connect(function()
                if CharacterClass and CharacterClass.Vehicle then
                    local primaryPart = CharacterClass.Vehicle.PrimaryPart
                    local result144, value321, value322 = primaryPart.CFrame:ToOrientation()
                    local result145 = math.deg(result144)
                    local result146 = math.deg(value322)

                    if math.abs(result145) > 75 or math.abs(result146) > 30 then
                        local assemblyAngularVelocity = primaryPart.AssemblyAngularVelocity
                        primaryPart.AssemblyAngularVelocity = Vector3.new(math.rad(math.clamp(math.deg(assemblyAngularVelocity.X), -75, 75)), assemblyAngularVelocity.Y, math.rad(math.clamp(math.deg(assemblyAngularVelocity.Z), -30, 30)))
                        primaryPart.CFrame = CFrame.new(primaryPart.Position) * CFrame.Angles(math.rad(math.clamp(result145, -75, 75)), value321, math.rad(math.clamp(result146, -30, 30)))
                    end
                end
            end)
        end

        teleportService.Functions.ZombieCircle = function(enabled75)
            if not enabled75 then
                result104.ZombieCircle = nil
                return
            end

            result104.ZombieCircle = runService2.Heartbeat:Connect(function()
                if CharacterClass then
                    local items81 = {}
                    local position = CharacterClass.RootPart.Position
                    local next257 = next
                    local children4, value323 = Zombies.Mobs:GetChildren()

                    for item40, value324 in next257, children4, value323 do
                        if value324:FindFirstChild("HumanoidRootPart") and AnimatorInstances[value324] and not AnimatorInstances[value324].Sleeping then
                            value324.HumanoidRootPart.Anchored = false
                            table.insert(items81, value324)
                        end
                    end

                    local value325 = 360 / #items81
                    local value326 = 360 / #items81 - value325

                    while true do
                        local value327 = value326 + value325
                        local value328

                        if value325 <= 0 then
                            if value327 < 360 then
                                break
                            end
                            value328 = value327
                            value326 = value327
                        else
                            if value327 > 360 then
                                break
                            end
                            value328 = value327
                            value326 = value327
                        end

                        local result147 = math.rad((value328 + tick() * n1703a89252a94a3cb5cd02ad3d6ea642.flags.zombieCircleSpeed) % 360)
                        local value329 = position.X + math.cos(result147) * n1703a89252a94a3cb5cd02ad3d6ea642.flags.zombieCircleRadius
                        local value330 = position.Z + math.sin(result147) * n1703a89252a94a3cb5cd02ad3d6ea642.flags.zombieCircleRadius
                        local model3 = items81[math.ceil(#items81 * (value328 / 360))]
                        if not model3 then
                            break
                        end
                        model3.PrimaryPart.CFrame = CFrame.new(value329, position.Y, value330)
                    end
                end
            end)
        end

        teleportService.Functions.AntiZombie = function(enabled76)
            if not enabled76 then
                result104.AntiZombie = nil
                local next258 = next
                local children4, value331 = Zombies.Mobs:GetChildren()

                for item41, value332 in next258, children4, value331 do
                    if value332:FindFirstChild("HumanoidRootPart") then
                        value332.HumanoidRootPart.Anchored = false
                    end
                end

                return
            end

            local now5 = tick()

            result104.AntiZombie = runService2.Heartbeat:Connect(function()
                if tick() - now5 > 0.1 then
                    now5 = tick()
                    local next259 = next
                    local children4, value333 = Zombies.Mobs:GetChildren()

                    for item42, value334 in next259, children4, value333 do
                        if value334:FindFirstChild("HumanoidRootPart") then
                            if AnimatorInstances[value334] and not AnimatorInstances[value334].Sleeping then
                                value334.HumanoidRootPart.Anchored = true
                            else
                                value334.HumanoidRootPart.Anchored = false
                            end
                        end
                    end
                end
            end)
        end

        teleportService.Functions.AutoOpenDoor = function(enabled77)
            if not enabled77 then
                result104.AutoOpenDoor = nil
                return
            end
            local numberValue45 = 0

            result104.AutoOpenDoor = runService2.Heartbeat:Connect(function()
                local value335 = nil
                local character = localPlayer3.Character
                local primaryPart = character and localPlayer3.Character.PrimaryPart
                if not primaryPart or tick() - numberValue45 <= 0.5 then
                    return
                end
                numberValue45 = tick()
                local next260 = next
                local interactables2 = Interactables

                while true do
                    local result148, tween7 = next260(interactables2, value335)
                    if result148 == nil then
                        break
                    end
                    value335 = result148

                    if tween7.Type == "Door" and tween7.State == "Closed" and (primaryPart.Position - tween7.Instance.PrimaryPart.Position).Magnitude <= 25 then
                        tween7:Interact()
                    end
                end
            end)
        end

        teleportService.Functions.ClothingUnlocker = function(enabled78)
            if not enabled78 then
                Events["Purchases Update"]({
                    Gamepasses = {HairColors = false},
                    Outfits = teleportService.Main.OldOutfits,
                })

                return
            end

            Events["Purchases Update"]({
                Gamepasses = {HairColors = true},
                Outfits = Creator.Outfits,
            })
        end

        local value336 = nil
        local value337 = nil

        value336 = hookmetamethod(game, "__index", function(value338, name14)
            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.enlargeHeads and tostring(value338) == "Head" and name14 == "Size" then
                return Vector3.one * 1.15
            end

            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.enlargeHeads and tostring(value338) == "Head" and name14 == "Transparency" then
                return 0
            end
            return value336(value338, name14)
        end)

        value337 = hookmetamethod(game, "__newindex", function(argument174, name15, numberValue46)
            local value339 = numberValue46

            if argument174 == currentCamera and name15 == "CFrame" and n1703a89252a94a3cb5cd02ad3d6ea642.flags.aspectRatio then
                value339 = numberValue46 * CFrame.new(0, 0, 0, 1, 0, 0, 0, n1703a89252a94a3cb5cd02ad3d6ea642.flags.aspectRatioValue, 0, 0, 0, 1)
            end

            return value337(argument174, name15, value339)
        end)

        local value340 = nil

        value340 = teleportService:hookAndTostringSpoof(Network, "Send", function(...)
            local value341 = nil
            local items82 = {select(3, ...)}
            if ((select(2, ...)) == "Inventory Container Group Disconnect" or (select(2, ...)) == "Ammo Movement Cancel") and n1703a89252a94a3cb5cd02ad3d6ea642.flags.noInventoryDisconnect and not checkcaller() then
                return
            end

            if (select(2, ...)) == "Character Jumped" and (n1703a89252a94a3cb5cd02ad3d6ea642.flags.noSprintPenalty or n1703a89252a94a3cb5cd02ad3d6ea642.flags.partialSpoofCharacterStats) then
                return
            end

            if (select(2, ...)) == "Bullet Impact" and n1703a89252a94a3cb5cd02ad3d6ea642.flags.killAll and not checkcaller() then
                items82[4] = (0 / 0)
                local next261 = next
                local children4, value342 = Characters:GetChildren()

                for item43, desc in next261, children4, value342 do
                    if desc:FindFirstChild("Head") then
                        table.insert(FireAt, desc.Head.CFrame.p)
                    end
                end

                if #FireAt > 0 then
                    value341 = nil
                    items82[6] = table.unpack(FireAt)
                else
                    value341 = nil
                end
            end

            if (select(2, ...)) == "Vehicle Bumper Impact" then
                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.oneTapVehicle then
                    items82[3] = 75
                end

                local nearestEnemiesToCharacter = teleportService:GetNearestEnemiesToCharacter(n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleKillAuraDistance, false, true)

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.vehicleKillAura and nearestEnemiesToCharacter and #nearestEnemiesToCharacter > 0 and not checkcaller() then
                    local next262 = next

                    while true do
                        local result149, value343 = next262(nearestEnemiesToCharacter, value341)
                        if result149 == nil then
                            break
                        end
                        value341 = result149
                        items82[4] = value343
                        items82[5] = "Flesh"
                    end

                    value341 = nil
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.noVehicleImpact and items82[5] ~= "Flesh" and not checkcaller() then
                    return
                end
            end

            if ((select(2, ...)) == "Character Shove" or (select(2, ...)) == "Melee Shove") and n1703a89252a94a3cb5cd02ad3d6ea642.flags.shoveAura and not checkcaller() then
                teleportService.Main.ShoveCalls = 2
            end

            if teleportService.Main.ShoveCalls > 0 and n1703a89252a94a3cb5cd02ad3d6ea642.flags.shoveAura and not checkcaller() then
                local nearestEnemiesToCharacter = teleportService:GetNearestEnemiesToCharacter(n1703a89252a94a3cb5cd02ad3d6ea642.flags.shoveAuraDistance, true, true)

                if nearestEnemiesToCharacter and #nearestEnemiesToCharacter > 0 then
                    if (select(2, ...)) == "Character Shove" then
                        local main = teleportService.Main
                        main.ShoveCalls = main.ShoveCalls - 1
                        local key, value344 = next(nearestEnemiesToCharacter, nil)

                        if key ~= nil then
                            items82[2] = value344.CFrame.p
                        end

                        value341 = nil
                    elseif (select(2, ...)) == "Melee Shove" then
                        local main = teleportService.Main
                        main.ShoveCalls = main.ShoveCalls - 1
                        local key, value345 = next(nearestEnemiesToCharacter, nil)

                        if key ~= nil then
                            items82[2] = value345
                            items82[3] = "Flesh"
                        end

                        value341 = nil
                    end
                end
            end

            if (select(2, ...)) == "Character State Report" then
                teleportService.Main.Original = items82[4]
                local infiniteJump = n1703a89252a94a3cb5cd02ad3d6ea642.flags.infiniteJump
                local fakeInvis = infiniteJump or n1703a89252a94a3cb5cd02ad3d6ea642.flags.fakeInvis or n1703a89252a94a3cb5cd02ad3d6ea642.flags.noFall
                local jesus = n1703a89252a94a3cb5cd02ad3d6ea642.flags.jesus
                local groundPart = jesus and CharacterClass.GroundPart
                local enabled79 = groundPart and groundPart.Name == "Water"

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.spoofLookDirection and CharacterClass.RootPart then
                    items82[3] = CharacterClass.RootPart.CFrame.LookVector
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.fakeInvis then
                    items82[3] = -Vector3.yAxis
                end

                if (enabled79 or fakeInvis) and teleportService.Main.Original == "Falling" then
                    items82[4] = "Climbing"
                    teleportService.Main.NoFallPackets = 2
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.noFall and teleportService.Main.NoFallPackets > 0 then
                    local main = teleportService.Main
                    main.NoFallPackets = main.NoFallPackets - 1
                    items82[4] = "Climbing"
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.strafeRun and (teleportService.Main.Original == "Walking" or teleportService.Main.Original == "Swimming") and CharacterClass.Humanoid and CharacterClass.Humanoid.MoveDirection.Magnitude > 0 then
                    local value346

                    if teleportService.Main.Original == "Walking" then
                        value346 = "Running"
                    else
                        value346 = false
                    end

                    if not value346 then
                        value346 = "SprintSwimming"
                    end

                    items82[4] = value346
                    CharacterConfig.MoveSpeeds.Walking = CharacterConfig.MoveSpeeds.Running
                    teleportService.Main.StrafeRunPackets = 1
                end

                if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.strafeRun and teleportService.Main.StrafeRunPackets and teleportService.Main.StrafeRunPackets > 0 then
                    local main = teleportService.Main
                    main.StrafeRunPackets = main.StrafeRunPackets - 1
                    CharacterConfig.MoveSpeeds.Walking = teleportService.Main.OldWalking
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.noSprintPenalty and (teleportService.Main.Original == "Running" or teleportService.Main.Original == "SprintSwimming") then
                    items82[4] = "Falling"
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.csChanger then
                    items82[4] = n1703a89252a94a3cb5cd02ad3d6ea642.flags.cState
                end

                teleportService.Main.LastState = items82[4]
                teleportService.Main.OriginalLastState = teleportService.Main.Original
            end

            if (select(2, ...)) == "Camera Report" and n1703a89252a94a3cb5cd02ad3d6ea642.flags.spoofLookDirection and CharacterClass.RootPart then
                items82[1] = CFrame.lookAt(items82[1].Position, items82[1].Position + CharacterClass.RootPart.CFrame.LookVector)
            end

            if (select(2, ...)) == "Inventory Pickup Item" and PlayerClass and CharacterClass and n1703a89252a94a3cb5cd02ad3d6ea642.flags.tapHoldContainers and not checkcaller() then
                local breakpoint3 = CharacterClass.Inventory:FindItem(items82[1])

                if breakpoint3 then
                    if breakpoint3.EquipSlot ~= nil and CharacterClass.Inventory.Equipment[breakpoint3.EquipSlot] == nil then
                        value340((...), "Inventory Equip Item", breakpoint3.Id)
                        return
                    end

                    if breakpoint3.Type == "Utility" and breakpoint3.CanSlotAsUtility and #CharacterClass.Inventory.Utilities < Globals.UtilitySlotLimit then
                        local enabled80 = false
                        local next263 = next
                        local utilities = CharacterClass.Inventory.Utilities

                        while true do
                            local result150, value347 = next263(utilities, value341)
                            if result150 == nil then
                                break
                            end
                            value341 = result150
                            if value347.UtilityType == breakpoint3.UtilityType then
                                enabled80 = true
                                break
                            end
                        end

                        value341 = nil
                        if not enabled80 then
                            value340((...), "Inventory Slot Utility", breakpoint3.Id)
                            return
                        end
                    end

                    local next264 = next
                    local containers = CharacterClass.Inventory.Containers

                    while true do
                        local result151, breakpoint22 = next264(containers, value341)
                        if result151 == nil then
                            break
                        end
                        value341 = result151

                        if breakpoint22.IsCarried then
                            local hasSpace, value348 = breakpoint22:HasSpace(breakpoint3.GridSize)
                            if not hasSpace then
                                continue
                            end
                            value340((...), "Inventory Move Item", breakpoint3.Id, breakpoint22.Id, value348, breakpoint3.Rotated)
                            return
                        end
                    end
                end
            end

            if not table.find(items69, Name) then
                for item44, value349 in pairs(items82) do
                    if items70[value349] then
                        return Instance.new("BindableEvent").Event:Wait()
                    end
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.logNetwork then
                    local value350 = nil
                    local items83 = {}
                    local text43 = ""
                    local next265 = next

                    while true do
                        local result152, value351 = next265(items82, value350)
                        if result152 == nil then
                            break
                        end
                        value350 = result152
                        table.insert(items83, typeof(value351))
                        text43 = text43 .. "[" .. tostring(value351) .. "], "
                    end

                    if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.sendIgnoreList[(select(2, ...))] then
                        print("==================================================================")
                        print("NETWORK LOG FOR -- // " .. tostring((select(2, ...))) .. " // -- ", table.concat(items83, ", "))
                        print(text43)
                    end
                end

                return value340((...), (select(2, ...)), unpack(items82))
            end

            local env = getfenv(2)
            local task_ = env.task

            env.task = {
                wait = newcclosure(function()
                    env.task = task_
                end),
            }
        end)

        local value352 = nil

        value352 = teleportService:hookAndTostringSpoof(Network, "Fetch", function(...)
            local items84 = {select(3, ...)}

            for item45, value353 in pairs(items84) do
                if items70[value353] then
                    return Instance.new("BindableEvent").Event:Wait()
                end
            end

            if not table.find(items69, (select(2, ...))) then
                if (select(2, ...)) == "Vehicle Report Input" and n1703a89252a94a3cb5cd02ad3d6ea642.flags.infiniteFuel then
                    return true
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.logFetch then
                    print("==================================================================")
                    print("FETCH LOG FOR -- // " .. (select(2, ...)) .. " // --")
                    print(select(3, ...))
                end

                return value352((...), (select(2, ...)), unpack(items84))
            end

            print("bypassed", (select(2, ...)))
        end)

        setupvalue(value242, 11, function(...)
            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.instantSearch then
                return value243(...)
            end
            local items85 = {value243(...)}

            if items85[4] then
                items85[4] = 0
            end

            return unpack(items85)
        end)

        local getSpreadAngle = GetSpreadAngle

        GetSpreadAngle = (function(object105, callback24)
            return function(skateboardPlatform, ...)
                local lastState = object105.Main.LastState
                local moveState = skateboardPlatform.MoveState

                if (moveState ~= lastState) then
                    skateboardPlatform.MoveState = lastState
                    local result153 = callback24(skateboardPlatform, ...)
                    skateboardPlatform.MoveState = moveState
                    return result153
                end

                return callback24(skateboardPlatform, ...)
            end
        end)(teleportService, getSpreadAngle)

        local value354 = nil

        value354 = teleportService:hookAndTostringSpoof(Bullets, "Fire", function(argument175, object106, argument176, object107, numberValue47, argument177)
            local value355 = nil
            local unit = argument177

            if not teleportService.ShotId then
                teleportService.ShotId = debug.getupvalue(value354, 2)
            end

            teleportService.ShotId = (teleportService.ShotId + 1) % 69420
            local shotId = teleportService.ShotId

            if enabled65 then
                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.triggerBot and enabled65 then
                    local nearestEnemiesToCharacter = teleportService:GetNearestEnemiesToCharacter(n1703a89252a94a3cb5cd02ad3d6ea642.flags.rageBotMaxDistance, false, false)

                    if nearestEnemiesToCharacter and #nearestEnemiesToCharacter > 0 then
                        local desc2 = nearestEnemiesToCharacter[1]

                        if desc2 and desc2:FindFirstChild("Head") then
                            local position = desc2.Head.Position
                            local pos2 = position

                            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.instantHit or not n1703a89252a94a3cb5cd02ad3d6ea642.flags.noPrediction then
                                pos2 = SolveTrajectory(position, desc2.Head.AssemblyLinearVelocity, (position - numberValue47).Magnitude / object107.FireConfig.MuzzleVelocity, Globals.ProjectileGravity)
                            end

                            unit = (pos2 - numberValue47).Unit
                        end
                    end
                end
            elseif n1703a89252a94a3cb5cd02ad3d6ea642.flags.silentAim and math.random(100) <= n1703a89252a94a3cb5cd02ad3d6ea642.flags.magicBulletHitChance then
                local player9 = n9cb70a2854a5995c42972a2e6118985:getClosestCharacter(nil, n1703a89252a94a3cb5cd02ad3d6ea642.flags.maxDistanceSilentAim, n1703a89252a94a3cb5cd02ad3d6ea642.flags.targetTypeSilentAim)
                local character = player9 and player9.Character

                if character then
                    local items86 = {}
                    local next266 = next

                    local items87 = {
                        "Head",
                        "UpperTorso",
                        "LowerTorso",
                        "LeftLowerArm",
                        "RightLowerArm",
                        "LeftUpperArm",
                        "RightUpperArm",
                        "LeftHand",
                        "RightHand",
                        "LeftUpperLeg",
                        "RightUpperLeg",
                        "LeftLowerLeg",
                        "RightLowerLeg",
                        "LeftFoot",
                        "RightFoot",
                    }

                    while true do
                        local result154, value356 = next266(items87, value355)
                        if result154 == nil then
                            break
                        end
                        value355 = result154

                        if character:FindFirstChild(value356) and n1703a89252a94a3cb5cd02ad3d6ea642.flags.silentAimAimPart[value356] then
                            table.insert(items86, character[value356])
                        end
                    end

                    value355 = nil

                    if #items86 > 0 then
                        local part6 = items86[math.random(#items86)]
                        local position = part6.Position
                        local pos22 = position

                        if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.instantHit or not n1703a89252a94a3cb5cd02ad3d6ea642.flags.noPrediction then
                            pos22 = SolveTrajectory(position, part6.AssemblyLinearVelocity, (position - numberValue47).Magnitude / object107.FireConfig.MuzzleVelocity, Globals.ProjectileGravity)
                        end

                        unit = (pos22 - numberValue47).Unit
                    end
                end
            end

            local serverTimeNow = workspace:GetServerTimeNow()
            local result155 = Random.new(serverTimeNow * 10000)
            local value357 = result155
            local suppressedByDefault = object107.SuppressedByDefault

            if object107.Attachments then
                local next267 = next
                local attachments = object107.Attachments

                while true do
                    local result156, value358 = next267(attachments, value355)
                    if result156 == nil then
                        break
                    end
                    value355 = result156
                    if value358.SuppressesFirearm then
                        suppressedByDefault = true
                        break
                    end
                end
            end

            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.alwaysSuppressed then
                suppressedByDefault = true
            end

            local result157 = GetSpreadAngle(object106, argument176, object107)
            local result158 = GetSpreadVector(result155, unit, result157)
            local value359 = result158
            local result159 = math.max(object107.FireConfig.PelletCount, 1)

            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.noSpread and result159 == 1 then
                local value360 = unit + (unit - result158) * ((100 - n1703a89252a94a3cb5cd02ad3d6ea642.flags.spreadValue) / 100)
                unit = value360
                value359 = GetSpreadVector(Random.new(serverTimeNow * 10000), value360, result157)
            end

            if result159 > 1 then
                value357 = Random.new(serverTimeNow * 10000)
            end

            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.superLaggyBullet then
                unit = Vector3.zero
            end

            for index5 = 1, result159 do
                local result160 = coroutine.wrap(CastLocalBullet)
                local value361 = result159 > 1 and GetSpreadVector(value357, unit, result157) or value359
                result160(shotId, serverTimeNow, index5, object106, object107, numberValue47, value361, suppressedByDefault)
            end

            Network:Send("Bullet Fired", shotId, serverTimeNow, object107.Id, numberValue47, unit)
            PlayShootSound(object107.Name, numberValue47, suppressedByDefault, true)

            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.noRecoil then
                object106.Animator:RunAction("FireImpulse", GetFireImpulse(object106.Animator, object107))
            end

            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.autoReload then
                if object107.FireConfig.InternalMag and object107.WorkingAmount and object107.WorkingAmount < 1 then
                    object107:OnReload(object106)
                elseif object107.Attachments and object107.Attachments.Ammo and object107.Attachments.Ammo.WorkingAmount < 1 then
                    object107:OnReload(object106)
                end
            end

            return serverTimeNow
        end)

        local value362 = nil

        value362 = hookfunction(CastLocalBullet, newcclosure(clonefunction(function(argument178, argument179, argument180, tween8, breakpoint4, numberValue48, argument181, argument182, ...)
            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.superLaggyBullet then
                return
            end

            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.instantHit then
                return value362(argument178, argument179, argument180, tween8, breakpoint4, numberValue48, argument181, argument182, ...)
            end
            local items88 = {tween8.Instance, workspace.Sounds, workspace.Effects}
            local value363 = argument181 * breakpoint4.FireConfig.MuzzleVelocity * Globals.MuzzleVelocityMod
            local value364 = numberValue48
            local numberValue49 = 0
            local numberValue50 = 0
            local value365, ray, value366, value367, value368

            while true do
                value365 = numberValue50 + 0.016666666666666666
                numberValue50 = value365
                ray = Ray.new(value364, numberValue48 + value363 * value365 + Vector3.new(0, Globals.ProjectileGravity, 0) * value365 ^ 2 - value364)
                value366, value367, value368 = Raycasting:BulletCast(ray, true, items88, false, true)
                local value369 = numberValue49 + (value364 - value367).Magnitude
                numberValue49 = value369
                value364 = value367
                if value366 then
                    break
                end

                if Globals.ShotMaxDistance < value369 then
                    return
                end
            end

            ImpactEffects(breakpoint4, value366, value367, value368, numberValue48, argument181, true)
            task.spawn(TryRicochet, breakpoint4.Name, argument181, value366, value367, value368)

            if isHitCharacter(value366) then
                task.delay(value365, function()
                    Network:Send("Bullet Impact", argument178, breakpoint4.Id, argument179, argument180, value366, value367, {
                        value366.CFrame:PointToObjectSpace(ray.Origin),
                        value366.CFrame:VectorToObjectSpace(ray.Direction),
                        value366.CFrame:PointToObjectSpace(value367),
                    })
                end)
            end
        end)))

        local result161 = teleportService:findUpvalue(CharacterAnimator, "animateMuzzleFlash")
        local value370 = nil

        value370 = hookfunction(result161, (function(object108)
            return function(...)
                if (object108.flags.noMuzzleFlash) then
                    return
                end
                return value370(...)
            end
        end)(n1703a89252a94a3cb5cd02ad3d6ea642))

        local value371 = nil

        value371 = hookfunction(CharacterCamera.Flinch, newcclosure(clonefunction(function(argument183, ...)
            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.noFlinch then
                return value371(argument183, ...)
            end
        end)))

        local value372 = nil

        value372 = teleportService:hookAndTostringSpoof(CharacterClass.Animator, "RunAction", (function(object109)
            return function(argument184, name16, ...)
                if (object109.flags.antiDebuff) and (name16 == "Fall Impact") then
                    return
                end
                return value372(argument184, name16, ...)
            end
        end)(n1703a89252a94a3cb5cd02ad3d6ea642))

        local value373 = nil

        value373 = hookfunction(Animators.PlayAnimation, newcclosure(clonefunction(function(object110, name17, ...)
            if name17 == "Actions.Fall Impact" and n1703a89252a94a3cb5cd02ad3d6ea642.flags.antiDebuff then
                return
            end

            if not tostring(name17):match("Melees") or not n1703a89252a94a3cb5cd02ad3d6ea642.flags.fastMelee then
                return value373(object110, name17, ...)
            end
            local result162 = value373(object110, name17, ...)

            if result162 then
                object110:SetAnimationSpeed(name17, n1703a89252a94a3cb5cd02ad3d6ea642.flags.meleeSpeed)
            end

            return result162
        end)))

        local value374 = nil

        value374 = hookfunction(Raycasting.CharacterGroundCast, newcclosure(clonefunction(function(argument185, argument186, argument187, ...)
            if PlayerClass and CharacterClass and CharacterClass.RootPart and argument186 == PlayerClass.Character.RootPart.CFrame and n1703a89252a94a3cb5cd02ad3d6ea642.flags.fireAnywhere then
                return teleportService.Main.GroundPart, CFrame.new(), Vector3.new(0, 1, 0)
            end
            return value374(argument185, argument186, argument187, ...)
        end)))

        teleportService:hookAndTostringSpoof(Discovery, "IsDiscovered", function()
            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.clothingUnlocker then
                return
            end
            return 0
        end)

        local value375 = nil

        value375 = hookfunction(Events["Purchases Update"], clonefunction(function(object111)
            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.clothingUnlocker then
                teleportService.Main.OldOutfits = object111.Outfits
                object111.Outfits = Creator.Outfits
                object111.Gamepasses.HairColors = true
            end

            return value375(object111)
        end))

        local takeVehicleOwnership = Events["Take Vehicle Ownership"]

        Events["Take Vehicle Ownership"] = function(object112, ...)
            local result163 = takeVehicleOwnership(object112, ...)
            VehicleController.get(object112).Config = teleportService:DeepCopy(teleportService:RequireFix(object112.Config))
            teleportService.ModVehicle(object112)
            return result163
        end

        local deathActionLogger = Events["Death Action Logger"]

        Events["Death Action Logger"] = function(name18, items89, ...)
            local value376 = nil

            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.clipFarm and name18 == "Death" and typeof(items89) == "table" then
                items89[1].Text = localPlayer3.Name
                local next268 = next

                while true do
                    local result164, value377 = next268(items89, value376)
                    if result164 == nil then
                        break
                    end
                    value376 = result164

                    if string.find(value377.Text, "with") and string.find(value377.Text, "at") then
                        value377.Text = "with " .. Interface:Get("Weapon").Gui.Frame.Weapon.Text .. " at 9827 studs"
                    end
                end
            end

            return deathActionLogger(name18, items89, ...)
        end

        local characterDead = Events["Character Dead"]

        Events["Character Dead"] = function(...)
            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.instantRespawn then
                return characterDead(...)
            end

            if PlayerClass.Character then
                PlayerClass.Character.Health:Set(0)
                PlayerClass:UnloadCharacter()
                Interface:Get("Unlock"):ClearQueue()
                Interface:Hide("GameMenu", "Compass", "Map", "Hotbar", "Controls", "Weapon", "Reticle")
                Cameras:SetCurrent("Default")
                Interface:Get("Unlock"):ClearQueue()
                Interface:Show("Chat", "PlayerList")
                Fade:SetText("")
                Fade:Fade(0, 0)

                task.delay(0.25, function()
                    Network:Send("Set Last Loadout")

                    PlayerClass.CharacterAdded:Once(function()
                        Fade:Fade(1, 0.1)
                    end)

                    Network:Send("Spawn In Character")
                end)
            end

            return true
        end

        local result165 = teleportService:findUpvalue(Events["Squad Update"], function(argument188)
            local value378 = nil
            if typeof(argument188) ~= "table" then
                return
            end
            local numberValue51 = 0
            local next269 = next

            while true do
                local result166 = next269(argument188, value378)
                if result166 == nil then
                    break
                end
                value378 = result166
                if result166 ~= "Members" then
                    return
                end
                numberValue51 = numberValue51 + 1
            end

            if numberValue51 > 1 then
                return
            end
            return true
        end)

        local function getPlayers()
            local items90 = {Owner = players4.LocalPlayer, Members = {}}
            local next270 = next
            local players, value379 = players4:GetPlayers()

            for item46, value380 in next270, players, value379 do
                items90.Members[value380.Name] = {Status = "Member"}
            end

            Events["Squad Update"](items90)
        end

        local value381 = nil

        value381 = teleportService:hookAndTostringSpoof(Events, "Squad Update", function(object113)
            local value382 = object113

            if not checkcaller() then
                result165 = object113
                local members = object113 and object113.Members or {}
                teleportService.TeamMates = members

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.playerStats then
                    local items91 = {Owner = players4.LocalPlayer, Members = {}}
                    value382 = items91
                    local next271 = next
                    local players, value383 = players4:GetPlayers()

                    for item47, value384 in next271, players, value383 do
                        items91.Members[value384.Name] = {Status = "Member"}
                    end
                end
            end

            return value381(value382)
        end)

        local members = result165 and result165.Members or {}
        teleportService.TeamMates = members

        players4.PlayerAdded:Connect((function(object114, callback25)
            return function(argument189)
                if (object114.flags.playerStats) then
                    callback25()
                end
            end
        end)(n1703a89252a94a3cb5cd02ad3d6ea642, getPlayers))

        players4.PlayerRemoving:Connect((function(object115, callback26)
            return function(argument190)
                if (object115.flags.playerStats) then
                    callback26()
                end
            end
        end)(n1703a89252a94a3cb5cd02ad3d6ea642, getPlayers))

        teleportService.Functions.fly = function(argument191) end

        teleportService.Functions.GravityHack = function(enabled81)
            if not enabled81 then
                Workspace.Gravity = 120
                return
            end
            Workspace.Gravity = n1703a89252a94a3cb5cd02ad3d6ea642.flags.gravityHackValue
        end

        teleportService.Functions.SlowFall = function(enabled82)
            if not enabled82 then
                result104.SlowFall = nil
                return
            end

            result104.SlowFall = runService2.RenderStepped:Connect(function()
                if PlayerClass and PlayerClass.Character and PlayerClass.Character.RootPart and CharacterClass.RootPart.Velocity.Y < 0 then
                    CharacterClass.RootPart.Velocity = Vector3.new(CharacterClass.RootPart.Velocity.X, CharacterClass.RootPart.Velocity.Y * n1703a89252a94a3cb5cd02ad3d6ea642.flags.slowFallSpeed, CharacterClass.RootPart.Velocity.Z)
                end
            end)
        end

        teleportService.Functions.infiniteJump = function(enabled83)
            if not enabled83 then
                return
            end
            local character, humanoidRootPart

            repeat
                character = localPlayer3.Character
                humanoidRootPart = character and localPlayer3.Character:FindFirstChild("HumanoidRootPart")

                if humanoidRootPart and userInputService2:IsKeyDown(Enum.KeyCode.Space) then
                    humanoidRootPart.Velocity = Vector3.new(humanoidRootPart.Velocity.X, n1703a89252a94a3cb5cd02ad3d6ea642.flags.infiniteJumpHeight, humanoidRootPart.Velocity.Z)
                end

                task.wait(0.1)
            until not n1703a89252a94a3cb5cd02ad3d6ea642.flags.infiniteJump
        end

        teleportService.Functions.FlyBypass = function(enabled84)
            if not enabled84 then
                if not PlayerClass or not CharacterClass then
                    return
                end
                CharacterClass.Climbing = false
                return
            end

            if not PlayerClass or not CharacterClass then
                return
            end
            CharacterClass.Climbing = true
        end

        teleportService.Functions.ScuffVelocity = function(enabled85)
            if not enabled85 then
                result104.ScuffVelocity = nil
                return
            end

            result104.ScuffVelocity = runService2.RenderStepped:Connect(function()
                if not CharacterClass or not CharacterClass.RootPart then
                    return
                end
                CharacterClass.RootPart.AssemblyLinearVelocity = CharacterClass.RootPart.AssemblyLinearVelocity + Vector3.new(math.random(-5, 5), math.random(-5, 5), math.random(-5, 5))
            end)
        end

        teleportService.Functions.DynamicAntiAim = function(enabled86)
            if not enabled86 then
                result104.DynamicAntiAim = nil
                return
            end

            result104.DynamicAntiAim = runService2.RenderStepped:Connect(function()
                if not PlayerClass or not PlayerClass.Character or not CharacterClass.RootPart then
                    return
                end
                local rad = math.rad
                local result167 = math.cos(tick() * n1703a89252a94a3cb5cd02ad3d6ea642.flags.antiAimSpeed)
                local antiAimYawRange = n1703a89252a94a3cb5cd02ad3d6ea642.flags.antiAimYawRange
                local antiAimYawRange2 = antiAimYawRange or 0
                local value385 = result167 * antiAimYawRange2
                local numberValue52 = value385 or 0
                local result168 = rad(numberValue52)
                CharacterClass.RootPart.CFrame = CFrame.new(CharacterClass.RootPart.Position) * CFrame.Angles(0, result168, 0)
            end)
        end

        teleportService.Functions.FakeDead = function(enabled87)
            if not enabled87 then
                result104.FakeDead = nil
                local result169 = workspace:FindFirstChild(localPlayer3.Name .. "_DeadClone")

                if result169 then
                    result169:Destroy()
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.freezeMode then
                    local character = localPlayer3.Character
                    local humanoidRootPart = character and localPlayer3.Character:FindFirstChild("HumanoidRootPart")

                    if humanoidRootPart then
                        humanoidRootPart.Anchored = false
                    end
                end

                local next272 = next
                local descendants, value386 = localPlayer3.Character:GetDescendants()

                for item48, value387 in next272, descendants, value386 do
                    if value387:IsA("BasePart") and value387:FindFirstChild("OriginalTransparency") then
                        value387.Transparency = value387.OriginalTransparency.Value
                        value387.OriginalTransparency:Destroy()
                    elseif value387:IsA("Decal") and value387:FindFirstChild("OriginalTransparency") then
                        value387.Transparency = value387.OriginalTransparency.Value
                        value387.OriginalTransparency:Destroy()
                    end
                end

                return
            end

            local character = localPlayer3.Character
            local humanoidRootPart = character and localPlayer3.Character:FindFirstChild("HumanoidRootPart")
            if not humanoidRootPart then
                return
            end
            local clone = nil

            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.wowAClone then
                clone = localPlayer3.Character:Clone()
                clone.Name = localPlayer3.Name .. "_DeadClone"
                clone.Parent = workspace
                local next273 = next
                local descendants, value388 = clone:GetDescendants()

                for item49, part7 in next273, descendants, value388 do
                    if not part7:IsA("Script") and not part7:IsA("LocalScript") then
                        if part7:IsA("BasePart") then
                            part7.CanCollide = false
                        end
                    else
                        part7:Destroy()
                    end
                end
            end

            local next274 = next
            local descendants, value389 = localPlayer3.Character:GetDescendants()

            for item50, value390 in next274, descendants, value389 do
                if value390:IsA("BasePart") then
                    if not value390:FindFirstChild("OriginalTransparency") then
                        local numberValue = Instance.new("NumberValue")
                        numberValue.Name = "OriginalTransparency"
                        numberValue.Value = value390.Transparency
                        numberValue.Parent = value390
                    end

                    value390.Transparency = 1
                elseif value390:IsA("Decal") then
                    if not value390:FindFirstChild("OriginalTransparency") then
                        local numberValue = Instance.new("NumberValue")
                        numberValue.Name = "OriginalTransparency"
                        numberValue.Value = value390.Transparency
                        numberValue.Parent = value390
                    end

                    value390.Transparency = 1
                end
            end

            local cFrame = humanoidRootPart.CFrame * CFrame.new(0, -n1703a89252a94a3cb5cd02ad3d6ea642.flags.fakeDeadDistance, 0)
            humanoidRootPart.CFrame = cFrame
            local now5 = os.clock()

            result104.FakeDead = runService2.Heartbeat:Connect(function(deltaTime)
                cFrame = CFrame.new(humanoidRootPart.Position.X, cFrame.Position.Y, humanoidRootPart.Position.Z) * CFrame.Angles(math.rad(-90), 0, 0)
                humanoidRootPart.CFrame = cFrame

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.wowAClone and clone then
                    local humanoidRootPart2 = clone:FindFirstChild("HumanoidRootPart")

                    if humanoidRootPart2 then
                        humanoidRootPart2.CFrame = cFrame
                    end
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.freezeMode then
                    if os.clock() - now5 >= 0.45 then
                        humanoidRootPart.Anchored = true
                        now5 = os.clock()
                    end
                else
                    humanoidRootPart.Anchored = false
                end
            end)
        end

        teleportService.Functions.SpamInvite = function(enabled88)
            if not enabled88 then
                result104.SpamInvite = nil
                return
            end

            result104.SpamInvite = task.spawn(function()
                local next275, players, value391, value392, value393, value394, value395
                value395 = 1

                while true do
                    if value395 == 1 then
                        if task.wait(0.5) then
                            value395 = 2
                        else
                            value395 = 6
                        end
                    elseif value395 == 2 then
                        next275 = next
                        players, value391 = players4:GetPlayers()
                        value392 = value391
                        value395 = 3
                    elseif value395 == 3 then
                        value393, value394 = next275(players, value392)

                        if value393 == nil then
                            value395 = 1
                        else
                            value395 = 4
                        end
                    elseif value395 == 4 then
                        value392 = value393

                        if value394 == localPlayer3 then
                            value395 = 3
                        else
                            value395 = 5
                        end
                    elseif value395 == 5 then
                        Network:Send("Invite To Squad", value394)
                        Network:Send("Kick From Squad", value394)
                        value395 = 3
                    elseif value395 == 6 then
                        return
                    end
                end
            end)
        end

        teleportService.Functions.HeadBig = function(enabled89)
            if not enabled89 then
                result104.HeadBig = nil
                local next276 = next
                local players, value396 = players4:GetPlayers()

                for item51, player10 in next276, players, value396 do
                    if player10 ~= localPlayer3 and player10.Character then
                        local head = player10.Character.Head
                        head.Size = Mannequin.Head.Size
                        head.Transparency = Mannequin.Head.Transparency
                        head.CanCollide = Mannequin.Head.CanCollide
                    end
                end

                return
            end

            result104.HeadBig = runService2.Heartbeat:Connect(function()
                local next277 = next
                local players, value397 = players4:GetPlayers()

                for item52, player11 in next277, players, value397 do
                    if player11 ~= localPlayer3 and player11.Character then
                        local head = player11.Character:FindFirstChild("Head")

                        if head then
                            head.Size = Mannequin.Head.Size * n1703a89252a94a3cb5cd02ad3d6ea642.flags.headSize
                            head.Transparency = n1703a89252a94a3cb5cd02ad3d6ea642.flags.hitboxTransparency
                            head.CanCollide = false
                        end
                    end
                end
            end)
        end

        local items92 = {
            "SkyboxBk",
            "SkyboxDn",
            "SkyboxFt",
            "SkyboxLf",
            "SkyboxRt",
            "SkyboxUp",
        }

        local sky2 = (function()
            local sky = lighting:FindFirstChildOfClass("Sky")
            if not sky then
                return {}
            end
            local items93 = {}

            for item53, value398 in ipairs(items92) do
                items93[value398] = sky[value398]
            end

            return items93
        end)()

        table.foreach(sky2, warn)
        local value399 = nil
        local atmosphere = nil

        task.spawn(function()
            atmosphere = lighting:WaitForChild("Atmosphere", math.huge)
        end)

        warn("[Anti Cheat Bypass] Hooking game functions ...")

        value399 = hookmetamethod(game, "__newindex", function(argument192, name19, argument193)
            local color = argument193

            if argument192 == lighting and name19 == "Ambient" and n1703a89252a94a3cb5cd02ad3d6ea642.flags.fullBright then
                local value400 = n1703a89252a94a3cb5cd02ad3d6ea642.flags.fullBrightValue * 20
                color = Color3.fromRGB(value400, value400, value400)
            elseif argument192 == atmosphere and name19 == "Density" and n1703a89252a94a3cb5cd02ad3d6ea642.flags.noFog then
                color = 0
            end

            return value399(argument192, name19, color)
        end)

        a5aab7a81f59849e7c2e50d0ecd43092 = game:GetService("RunService").Stepped

        teleportService.Functions.NoFog = function(enabled90)
            if not enabled90 then
                result104.NoFog1 = nil
                result104.NoFog2 = nil
                lighting.FogEnd = 150
                local atmosphere2 = lighting:FindFirstChild("Atmosphere")
                if not atmosphere2 or not atmosphere2.Density then
                    return
                end
                atmosphere2.Density = 0.33
                return
            end

            lighting.FogEnd = 1

            result104.NoFog1 = lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
                lighting.FogEnd = 1000000
            end)

            local atmosphere2 = lighting:FindFirstChild("Atmosphere")
            if not atmosphere2 or not atmosphere2.Density then
                return
            end
            atmosphere2.Density = 0

            result104.NoFog2 = atmosphere2:GetPropertyChangedSignal("Density"):Connect(function()
                atmosphere2.Density = 0
            end)
        end

        teleportService.Functions.GlobalShadows = function(enabled91)
            local globalShadows

            if enabled91 then
                globalShadows = false
            else
                globalShadows = true
            end

            lighting.GlobalShadows = globalShadows
        end

        teleportService.Functions.FullBright = function(enabled92)
            if not enabled92 then
                result104.FullBright = nil
                return
            end

            result104.FullBright = runService2.RenderStepped:Connect(function()
                local fullBrightValue = n1703a89252a94a3cb5cd02ad3d6ea642.flags.fullBrightValue
                lighting.Ambient = Color3.fromRGB(fullBrightValue, fullBrightValue, fullBrightValue)
            end)

            lighting.Ambient = Color3.fromRGB(n1703a89252a94a3cb5cd02ad3d6ea642.flags.fullBrightValue, n1703a89252a94a3cb5cd02ad3d6ea642.flags.fullBrightValue, n1703a89252a94a3cb5cd02ad3d6ea642.flags.fullBrightValue)
        end

        teleportService.Functions.AmbientChanger = function(enabled93)
            if not enabled93 then
                result104.AmbientChanger = nil
                return
            end

            result104.AmbientChanger = lighting:GetPropertyChangedSignal("Ambient"):Connect(function()
                lighting.Ambient = n1703a89252a94a3cb5cd02ad3d6ea642.flags.lightingColor
            end)

            lighting.Ambient = n1703a89252a94a3cb5cd02ad3d6ea642.flags.lightingColor
        end

        teleportService.Functions.TimeOfDayChanger = function(enabled94)
            if not enabled94 then
                result104.TimeOfDayChanger = nil
                return
            end

            result104.TimeOfDayChanger = lighting:GetPropertyChangedSignal("TimeOfDay"):Connect(function()
                lighting.TimeOfDay = n1703a89252a94a3cb5cd02ad3d6ea642.flags.timeOfDay
            end)

            lighting.TimeOfDay = n1703a89252a94a3cb5cd02ad3d6ea642.flags.timeOfDay
        end

        teleportService.Functions.Skybox = function(enabled95)
            if enabled95 then
                return
            end
            local sky = lighting:FindFirstChildOfClass("Sky")
            if not sky then
                return
            end

            if not sky2.SkyboxBk then
                return n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2("No skybox was set by the developers, cannot revert. Please use Default setting.", 5, 1)
            end
            sky.SkyboxBk = sky2.SkyboxBk
            sky.SkyboxDn = sky2.SkyboxDn
            sky.SkyboxFt = sky2.SkyboxFt
            sky.SkyboxLf = sky2.SkyboxLf
            sky.SkyboxRt = sky2.SkyboxRt
            sky.SkyboxUp = sky2.SkyboxUp
        end

        local items94 = {}
        local items95 = {}

        local items96 = {
            Default = Enum.Material.Plastic,
            ForceField = Enum.Material.ForceField,
            Neon = Enum.Material.Neon,
            Smooth = Enum.Material.SmoothPlastic,
        }

        teleportService.Functions.ChamLocalCharacter = function(enabled96)
            if not enabled96 then
                result104.ChamLocalCharacter = nil

                for key26, part8 in pairs(items94) do
                    if key26 and key26.Parent then
                        key26.Color = part8.Color
                        key26.Material = part8.Material
                    end
                end

                items94 = {}
                return
            end

            if not localPlayer3.Character then
                return
            end

            if next(items94) == nil then
                for item54, child in pairs(localPlayer3.Character:GetChildren()) do
                    if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" and not child.Parent:IsA("Folder") then
                        items94[child] = {Color = child.Color, Material = child.Material}
                    end
                end
            end

            result104.ChamLocalCharacter = runService2.Heartbeat:Connect((function(player12, items97)
                return function()
                    if (not player12.Character) then
                        return
                    end

                    for item55, part9 in pairs(player12.Character:GetChildren()) do
                        if (part9:IsA("BasePart") and part9.Name ~= "HumanoidRootPart" and not part9.Parent:IsA("Folder")) then
                            part9.Color = (ChamsCharacterColor or Color3.fromRGB(255, 255, 255))
                            part9.Material = (items97[SelectedMaterial] or items97.ForceField)
                        end
                    end
                end
            end)(localPlayer3, items96))
        end

        teleportService.Functions.ChamGun = function(enabled97)
            if not enabled97 then
                result104.ChamGun = nil

                for key27, part10 in pairs(items95) do
                    if key27 and key27.Parent then
                        key27.Color = part10.Color
                        key27.Material = part10.Material
                    end
                end

                items95 = {}
                return
            end

            if not localPlayer3.Character then
                return
            end
            local model = nil

            result104.ChamGun = runService2.Heartbeat:Connect((function(player13, items98)
                return function()
                    if (player13.Character and player13.Character:FindFirstChild("Equipped") and player13.Character.Equipped:FindFirstChildOfClass("Model")) then
                        model = player13.Character.Equipped:FindFirstChildOfClass("Model")
                    end

                    if (not player13.Character or not model) then
                        return
                    end

                    for item56, part11 in pairs(model:GetDescendants()) do
                        if (part11:IsA("BasePart")) then
                            part11.Color = (ChamsGunColor or Color3.fromRGB(255, 255, 255))
                            part11.Material = (items98[SelectedGunMaterial] or items98.ForceField)
                        end
                    end
                end
            end)(localPlayer3, items96))
        end

        local circle = Drawing.new("Circle")
        circle.Transparency = 1
        circle.Visible = false
        circle.Color = Color3.fromRGB(255, 255, 255)
        circle.Radius = 100
        circle.Thickness = 1
        circle.ZIndex = 69
        local circle2 = Drawing.new("Circle")
        circle2.Transparency = 1
        circle2.Visible = false
        circle2.Color = Color3.fromRGB(0, 0, 0)
        circle2.Radius = 100
        circle2.Thickness = 1
        circle2.ZIndex = 68
        local line = Drawing.new("Line")
        line.Visible = false
        line.Transparency = 1
        line.Thickness = 1
        line.Color = Color3.fromRGB(255, 255, 255)

        TriggerBot = function(enabled98)
            if not enabled98 then
                result104.triggerBot = nil
                return
            end

            result104.triggerBot = runService2.RenderStepped:Connect(function()
                local nearestEnemiesToCharacter = teleportService:GetNearestEnemiesToCharacter(n1703a89252a94a3cb5cd02ad3d6ea642.flags.rageBotMaxDistance, true, false, n1703a89252a94a3cb5cd02ad3d6ea642.flags.resolveAngles)

                if nearestEnemiesToCharacter and #nearestEnemiesToCharacter > 0 then
                    enabled65 = true
                else
                    enabled65 = false
                end

                if enabled65 and PlayerClass and CharacterClass and CharacterClass.Actions then
                    enabled66 = true
                    PlayerClass.Character.Actions.UseItem(PlayerClass.Character, "Begin")
                elseif enabled66 and not userInputService2:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and PlayerClass and CharacterClass and CharacterClass.Actions then
                    PlayerClass.Character.Actions.UseItem(PlayerClass.Character, "End")
                end
            end)
        end

        local function callback27(name20)
            return function(argument194)
                local value401 = argument194
                if not circle then
                    warn("Circle is nil. Cannot update properties.")
                    return
                end

                if name20 == "NumSides" and argument194 == 50 then
                    value401 = 500
                elseif name20 == "Filled" and n1703a89252a94a3cb5cd02ad3d6ea642.flags.circleTransparency == 1 then
                    n1703a89252a94a3cb5cd02ad3d6ea642.flags.circleTransparency = 0.9
                    circle.Transparency = 0.9
                end

                if circle[name20] == nil then
                    warn("Invalid property: " .. tostring(name20))
                else
                    circle[name20] = value401
                end
            end
        end

        runService2.RenderStepped:Connect((function(hapticEffect)
            return function()
                if (hapticEffect and hapticEffect.Radius) then
                    getgenv().RealSize = hapticEffect.Radius
                end
            end
        end)(circle))

        local Aimbot = n1703a89252a94a3cb5cd02ad3d6ea642:AddTab("Aimbot")
        local result170 = Aimbot:AddColumn()
        local result171 = Aimbot:AddColumn()
        local Aimbot2 = result170:AddSection("Aimbot")
        local result172 = result170:AddSection("Silent Aim")
        local result173 = result170:AddSection("Rage Bot")
        local result174 = result171:AddSection("Circle Settings")
        local result175 = result171:AddSection("Snapline Settings")
        local result176 = result171:AddSection("Aimbot Whitelist")

        result174:AddToggle({
            text = "Show Circle",
            state = true,
            callback = function(visible)
                circle.Visible = visible

                if not visible then
                    circle2.Visible = false
                    result104.updateCirclePosition = nil
                    return
                end

                result104.updateCirclePosition = runService2.Heartbeat:Connect(function()
                    if circle then
                        circle.Position = userInputService2:GetMouseLocation()
                    end
                end)
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 0, 0),
            trans = 1,
            flag = "Circle Color",
            calltrans = function(argument195)
                callback27("Transparency")(argument195)
            end,
            callback = function(argument196)
                callback27("Color")(argument196)
            end,
        })

        result174:AddToggle({
            text = "Circle Outline",
            state = true,
            callback = function(enabled99)
                if not enabled99 then
                    circle2.Visible = false
                    result104.updateCircleOutlinePosition = nil
                    return
                end

                circle2.Visible = true

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.circleOutline then
                    circle2.Visible = true
                end

                result104.updateCircleOutlinePosition = runService2.Heartbeat:Connect(function()
                    if circle then
                        circle2.Position = userInputService2:GetMouseLocation()
                        circle2.Radius = circle.Radius
                        circle2.Thickness = circle.Thickness + 1
                        circle2.Transparency = circle.Transparency

                        if circle2 and circle then
                            circle2.NumSides = circle.NumSides
                        end
                    end
                end)
            end,
        })

        result174:AddToggle({
            text = "Rainbow Circle",
            callback = function(enabled100)
                if not enabled100 then
                    result104.toggleRainbowCircle = nil
                    return
                end
                local circleColor = n1703a89252a94a3cb5cd02ad3d6ea642.options.circleColor

                result104.toggleRainbowCircle = runService2.RenderStepped:Connect(function()
                    circleColor:SetColor(n1703a89252a94a3cb5cd02ad3d6ea642.chromaColor)
                end)
            end,
        })

        result174:AddToggle({text = "Fill Circle", callback = callback27("Filled")})

        result174:AddToggle({
            text = "Dynamic Circle",
            callback = function(enabled101)
                if not enabled101 then
                    result104.dynamicCircle = nil
                    circle.Radius = n1703a89252a94a3cb5cd02ad3d6ea642.flags.aimbotFOV
                    circle2.Radius = n1703a89252a94a3cb5cd02ad3d6ea642.flags.aimbotFOV
                    return
                end

                result104.dynamicCircle = runService2.RenderStepped:Connect(function()
                    if circle then
                        circle.Radius = n1703a89252a94a3cb5cd02ad3d6ea642.flags.aimbotFOV * (1 / math.tan(math.rad(currentCamera.FieldOfView / 2)))
                    end

                    if circle2 then
                        circle2.Radius = n1703a89252a94a3cb5cd02ad3d6ea642.flags.aimbotFOV * (1 / math.tan(math.rad(currentCamera.FieldOfView / 2)))
                    end
                end)
            end,
        })

        result174:AddSlider({
            text = "Circle Shape",
            value = 50,
            min = 4,
            max = 50,
            float = 2,
            callback = callback27("NumSides"),
        })

        result174:AddSlider({
            text = "Circle Thickness",
            value = 1,
            min = 1,
            max = 50,
            callback = callback27("Thickness"),
        })

        result175:AddToggle({
            text = "Show Snapline",
            callback = function(visible)
                line.Visible = visible
                if not visible then
                    result104.updateSnaplinePosition = nil
                    return
                end

                result104.updateSnaplinePosition = runService2.Heartbeat:Connect(function()
                    local player14 = n9cb70a2854a5995c42972a2e6118985:getClosestCharacter(nil, n1703a89252a94a3cb5cd02ad3d6ea642.flags.maxDistanceSilentAim, n1703a89252a94a3cb5cd02ad3d6ea642.flags.targetTypeSilentAim)
                    local character = player14 and player14.Character
                    local character22 = character
                    if not character then
                        line.Visible = false
                        return
                    end
                    local character32 = character
                    local result177 = character.FindFirstChild(character32, "Head")
                    local humanoidRootPart = character22:FindFirstChild("HumanoidRootPart")
                    local position = result177 and result177.CFrame.Position
                    local currentCamera2 = workspace.CurrentCamera

                    if currentCamera2 and position and humanoidRootPart then
                        local distance2

                        if teleportService.GeneralESPSettings.Metric == "Meters" then
                            distance2 = (humanoidRootPart.Position - currentCamera2.CFrame.Position).Magnitude / 3.5461
                        else
                            distance2 = false
                        end

                        if not distance2 then
                            distance2 = (humanoidRootPart.Position - currentCamera2.CFrame.Position).Magnitude
                        end

                        if teleportService.PlayerESPSettings.MaxDistance < distance2 then
                            line.Visible = false
                            return
                        end
                        local mouse14, value402 = currentCamera2:WorldToViewportPoint(position)
                        if not value402 then
                            line.Visible = false
                            return
                        end
                        line.Visible = true
                        line.From = userInputService2:GetMouseLocation()
                        line.To = Vector2.new(mouse14.X, mouse14.Y)
                        return
                    end

                    line.Visible = false
                end)
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 0, 0),
            trans = 1,
            flag = "Snapline Color",
            callback = function(color)
                line.Color = color
            end,
        })

        result175:AddToggle({
            text = "Rainbow Snapline",
            callback = function(enabled102)
                if not enabled102 then
                    result104.toggleRainbowSnapline = nil
                    return
                end
                local snaplineColor = n1703a89252a94a3cb5cd02ad3d6ea642.options.snaplineColor

                result104.toggleRainbowSnapline = runService2.RenderStepped:Connect(function()
                    snaplineColor:SetColor(n1703a89252a94a3cb5cd02ad3d6ea642.chromaColor)
                end)
            end,
        })

        Aimbot2:AddToggle({text = "Enabled", flag = "Aimbot Disabled"}):AddBind({
            text = "Lock Key",
            flag = "Toggle Aimbot",
            mode = "hold",
            callback = function(argument197)
                if not argument197 and n1703a89252a94a3cb5cd02ad3d6ea642.flags.aimbotDisabled then
                    result104.aimbot = runService2.RenderStepped:Connect(function()
                        if not n1703a89252a94a3cb5cd02ad3d6ea642 then
                            result104.aimbot = nil
                            return
                        end
                        local player15 = n9cb70a2854a5995c42972a2e6118985:getClosestCharacter(nil, n1703a89252a94a3cb5cd02ad3d6ea642.flags.maxDistanceAimbot, n1703a89252a94a3cb5cd02ad3d6ea642.flags.targetTypeAimbot)
                        local character = player15 and player15.Character
                        local player = player15 and player15.Player
                        if not character then
                            return
                        end

                        if not player then
                            return
                        end
                        local head = character:FindFirstChild("Head")
                        local position = head and head.CFrame.Position
                        local currentCamera2 = workspace.CurrentCamera
                        if not currentCamera2 then
                            return
                        end
                        local aimbotAimPart = n1703a89252a94a3cb5cd02ad3d6ea642.flags.aimbotAimPart

                        if aimbotAimPart == "Torso" then
                            position = position - Vector3.new(0, 1.5, 0)
                        elseif aimbotAimPart == "Leg" then
                            position = position - Vector3.new(0, 3, 0)
                        end

                        local mouse15, value403 = currentCamera2:WorldToViewportPoint(position)
                        if not value403 then
                            return
                        end
                        local value404 = Vector2.new(mouse15.X, mouse15.Y) - userInputService2:GetMouseLocation()
                        local test = _G.test
                        local test2 = test or 10
                        local mouse26 = value404 / test2
                        mousemoverel(mouse26.X, mouse26.Y)
                    end)

                    return
                end

                result104.aimbot = nil
            end,
        })

        Aimbot2:AddSlider({
            text = "Field Of View",
            flag = "Aimbot F O V",
            min = 1,
            value = 180,
            max = 800,
            callback = callback27("Radius"),
        })

        Aimbot2:AddSlider({
            text = "Aimbot Smoothness",
            flag = "Aimbot Smoothness",
            min = 0,
            max = 10,
            value = 1,
            float = 0.5,
            callback = function(test)
                _G.test = test
            end,
        })

        Aimbot2:AddSlider({
            text = "Max Distance",
            flag = "Max Distance Aimbot",
            min = 1,
            max = Globals.ShotMaxDistance,
            value = 100,
            float = 10,
        })

        Aimbot2:AddList({
            text = "Target Type",
            flag = "Target Type Aimbot",
            values = {"Closest To Mouse", "Closest To Character"},
            value = "Closest To Mouse",
        })

        Aimbot2:AddList({
            text = "Aim Bone",
            flag = "Aimbot Aim Part",
            values = {"Head", "Torso", "Leg"},
            value = "Head",
        })

        Aimbot2:AddToggle({
            text = "Use Field Of View",
            flag = "use F O V",
            state = true,
        })

        Aimbot2:AddToggle({text = "Visibility Check"})
        Aimbot2:AddToggle({text = "Check Team"})
        result172:AddToggle({text = "Silent Aim", flag = "Silent Aim"})

        if v4 == "Private" or v4 == "Dev" or v4 == "RealDev" then
            result172:AddToggle({text = "Wallbang", unsafe = true})
        end

        result172:AddToggle({text = "No Prediction"})
        result172:AddToggle({text = "No Velocity Y"})

        result172:AddList({
            text = "Target Type",
            flag = "Target Type Silent Aim",
            values = {"Closest To Mouse", "Closest To Character"},
            value = "Closest To Mouse",
        })

        result172:AddList({
            text = "Aim Bone",
            flag = "Silent Aim Aim Part",
            tip = "Part to use for Silent Aim",
            multiselect = true,
            values = {
                "Head",
                "UpperTorso",
                "LowerTorso",
                "LeftLowerArm",
                "RightLowerArm",
                "LeftUpperArm",
                "RightUpperArm",
                "LeftHand",
                "RightHand",
                "LeftUpperLeg",
                "RightUpperLeg",
                "LeftLowerLeg",
                "RightLowerLeg",
                "LeftFoot",
                "RightFoot",
            },
            value = "Head",
        })

        result172:AddSlider({
            text = "Hit Chance",
            min = 0,
            max = 100,
            value = 100,
            suffix = "%",
            flag = "Magic Bullet Hit Chance",
        })

        result172:AddSlider({
            text = "Max Distance",
            flag = "Max Distance Silent Aim",
            min = 1,
            max = Globals.ShotMaxDistance,
            value = 500,
            float = 10,
        })

        result173:AddToggle({
            text = "Enabled",
            flag = "Trigger Bot",
            callback = TriggerBot,
        })

        result173:AddToggle({text = "Resolve Angles"})

        result173:AddSlider({
            text = "Max Distance",
            flag = "Rage Bot Max Distance",
            min = 1,
            max = Globals.ShotMaxDistance,
            value = 100,
            float = 10,
        })

        result176:AddDivider("Add Player")

        result176:AddList({
            text = "Players",
            flag = "Aimbot Whitelist Players",
            playerOnly = true,
            noSave = true,
        })

        result176:AddButton({text = "Add Player", callback = addPlayer})
        result176:AddDivider("Remove Player")

        result176:AddList({
            text = "Whitelisted Players",
            flag = "Aimbot Whitelisted Players",
        })

        result176:AddButton({text = "Remove Player", callback = removePlayer})
        result176:AddDivider("Advanced Whitelist")

        result176:AddBox({
            text = "Player UserId",
            flag = "Aimbot Whitelist Player Box",
        })

        result176:AddButton({
            text = "Add Player By User Id",
            callback = function()
                addPlayer(tonumber(n1703a89252a94a3cb5cd02ad3d6ea642.flags.aimbotWhitelistPlayerBox), true)
            end,
        })

        local items99 = {}
        local items100 = {}
        local numberValue53 = 10
        local thickness = 1
        local numberValue54 = 0
        local numberValue55 = 0

        for index6 = 1, 4 do
            local line2 = Drawing.new("Line")
            line2.Thickness = 1
            line2.Color = Color3.fromRGB(255, 0, 0)
            line2.Visible = false
            line2.ZIndex = 2
            items99[index6] = line2
            local line3 = Drawing.new("Line")
            line3.Thickness = 2
            line3.Color = Color3.fromRGB(0, 0, 0)
            line3.Visible = false
            line3.ZIndex = 1
            items100[index6] = line3
        end

        UpdateCrosshairVisibility = function(visible)
            for item57, value405 in ipairs(items99) do
                value405.Visible = visible
            end

            for item58, value406 in ipairs(items100) do
                value406.Visible = visible
            end
        end

        UpdateCrosshairPosition = function()
            local vector2

            if n1703a89252a94a3cb5cd02ad3d6ea642.flags.crosshairPositioning == "Center of Screen" then
                local currentCamera2 = workspace.CurrentCamera
                if not currentCamera2 then
                    return
                end
                vector2 = Vector2.new(currentCamera2.ViewportSize.X / 2, currentCamera2.ViewportSize.Y / 2)
            else
                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.crosshairPositioning ~= "Mouse Position" then
                    return
                end
                vector2 = userInputService2:GetMouseLocation()
            end

            local items101 = {
                Vector2.new(0, -1),
                Vector2.new(1, 0),
                Vector2.new(0, 1),
                Vector2.new(-1, 0),
            }

            for item59, stateMachineTransitionDefinition in ipairs(items99) do
                local result178 = math.rad(numberValue55 + numberValue54)
                local mouse16 = items101[item59]
                local value407 = mouse16.X * math.cos(result178) - mouse16.Y * math.sin(result178)
                local value408 = mouse16.X * math.sin(result178) + mouse16.Y * math.cos(result178)
                local vector22 = Vector2.new(value407, value408)
                local stateMachineTransitionDefinition2 = items100[item59]
                local value409 = vector22 * (numberValue53 + 1)
                local value410 = vector22 * numberValue53
                stateMachineTransitionDefinition.From = vector2
                stateMachineTransitionDefinition.To = vector2 + value410
                stateMachineTransitionDefinition.Thickness = thickness
                local crosshairColor = n1703a89252a94a3cb5cd02ad3d6ea642.flags.crosshairColor
                local color = crosshairColor or Color3.fromRGB(255, 0, 0)
                stateMachineTransitionDefinition.Color = color

                if stateMachineTransitionDefinition2 then
                    stateMachineTransitionDefinition2.From = vector2
                    stateMachineTransitionDefinition2.To = vector2 + value409
                    stateMachineTransitionDefinition2.Thickness = thickness + 2
                end
            end
        end

        UpdateCrosshair = function(enabled103)
            if not enabled103 then
                result104.crosshairUpdater = nil
                UpdateCrosshairVisibility(false)
                numberValue55 = numberValue54
                return
            end

            UpdateCrosshairVisibility(true)

            result104.crosshairUpdater = runService2.RenderStepped:Connect((function(object116)
                return function()
                    if (object116.flags.enableCrosshair) then
                        UpdateCrosshairPosition()

                        if (object116.flags.crosshairSpin) then
                            numberValue55 = (numberValue55 + 2) % 360
                        else
                            numberValue55 = numberValue54
                        end
                    else
                        UpdateCrosshairVisibility(false)
                    end
                end
            end)(n1703a89252a94a3cb5cd02ad3d6ea642))
        end

        local items102 = {}
        local vector2 = Vector2.new(currentCamera.ViewportSize.X * 0.11, currentCamera.ViewportSize.Y * 0.01)

        ClearInventoryLabels = function()
            for item60, instance5 in pairs(items102) do
                instance5:Remove()
            end

            items102 = {}
        end

        CreateInventoryLabel = function(text, color, argument198)
            local text2 = Drawing.new("Text")
            text2.Text = text
            text2.Position = vector2 + Vector2.new(0, argument198)
            text2.Color = color
            text2.Size = 16
            text2.Center = false
            text2.Outline = true
            text2.Visible = true
            table.insert(items102, text2)
            return text2
        end

        UpdateInventoryInfo = function()
            ClearInventoryLabels()
            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.mainInventory then
                return
            end
            local player16 = n9cb70a2854a5995c42972a2e6118985:getClosestCharacter(nil, n1703a89252a94a3cb5cd02ad3d6ea642.flags.maxDistanceSilentAim, n1703a89252a94a3cb5cd02ad3d6ea642.flags.targetTypeSilentAim)
            local character = player16 and player16.Character
            local player = player16 and player16.Player
            local numberValue56 = 0

            if character and player and player.Stats then
                local name = player.Name

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.showInventory then
                    CreateInventoryLabel(name .. "'s Inventory", Color3.fromRGB(255, 255, 255), 0)
                    numberValue56 = 20
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.showStats then
                    local value = player.Stats.Health.Value
                    local healthBonus = player.Stats:FindFirstChild("HealthBonus")
                    local value2100 = healthBonus and player.Stats.HealthBonus.Value or 0
                    local value411 = 100 + value2100
                    local value412 = value + value2100
                    local enabled104 = value2100 > 0.1
                    CreateInventoryLabel("Stats:", Color3.fromRGB(120, 119, 255), numberValue56)
                    local value413 = numberValue56 + 20
                    CreateInventoryLabel("   Health -> " .. string.format("%.1f", value412) .. " / " .. string.format("%.1f", value411), Color3.fromRGB(105, 255, 105), value413)
                    local value414 = value413 + 20
                    CreateInventoryLabel("   Stimmed -> " .. tostring(enabled104), Color3.fromRGB(105, 255, 105), value414)
                    numberValue56 = value414 + 20
                end

                local equipment = character:FindFirstChild("Equipment")
                local primary = player.Stats:FindFirstChild("Primary")
                local value = primary and player.Stats.Primary.Value
                local secondary = player.Stats:FindFirstChild("Secondary")
                local value2 = secondary and player.Stats.Secondary.Value
                local equipped = character:FindFirstChild("Equipped")
                local value415 = equipped and character.Equipped:GetChildren()[1]

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.showWeapons and equipment then
                    CreateInventoryLabel("Weapons:", Color3.fromRGB(120, 119, 255), numberValue56)
                    local value416 = numberValue56 + 20
                    numberValue56 = value416

                    if value then
                        local enabled105 = value415 and value415.Name == value
                        local createInventoryLabel = CreateInventoryLabel
                        local text44 = "   -> " .. value
                        local color = enabled105 and Color3.fromRGB(220, 20, 60) or Color3.fromRGB(105, 105, 105)
                        createInventoryLabel(text44, color, value416)
                        numberValue56 = value416 + 20
                    end

                    if value2 then
                        local enabled106 = value415 and value415.Name == value2
                        local createInventoryLabel2 = CreateInventoryLabel
                        local text45 = "   -> " .. value2
                        local color = enabled106 and Color3.fromRGB(220, 20, 60) or Color3.fromRGB(105, 105, 105)
                        createInventoryLabel2(text45, color, numberValue56)
                        numberValue56 = numberValue56 + 20
                    end
                end

                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.showEquipment and equipment then
                    CreateInventoryLabel("Equipment:", Color3.fromRGB(120, 119, 255), numberValue56)
                    local value417 = numberValue56 + 20

                    for item61, child in pairs(equipment:GetChildren()) do
                        if child.Name ~= value and child.Name ~= value2 then
                            CreateInventoryLabel("   -> " .. child.Name, Color3.fromRGB(105, 105, 105), value417)
                            value417 = value417 + 20
                        end
                    end
                end
            else
                CreateInventoryLabel("No Inventory", Color3.new(1, 1, 1), 0)
            end
        end

        local numberValue57 = 0

        runService2.RenderStepped:Connect(function(argument199)
            numberValue57 = numberValue57 + argument199

            if (numberValue57 >= 0.25) then
                UpdateInventoryInfo()
                numberValue57 = 0
            end
        end)

        teleportService.Functions.ShitTalk = function(enabled107)
            if not enabled107 then
                result104.ShitTalk = nil
                return
            end

            local items103 = {
                Subjects = {
                    "GC9",
                    "You",
                    "Your cheats",
                    "Your skills",
                    "Your aim",
                    "Your movement",
                    "GC9 users",
                },
                Actions = {
                    "dominate",
                    "destroy",
                    "outclass",
                    "embarrass",
                    "humiliate",
                    "crush",
                    "obliterate",
                    "mock",
                    "shatter",
                },
                Descriptions = {
                    "the leaderboard",
                    "the competition",
                    "everyone",
                    "your team",
                    "every other cheat",
                    "your ego",
                },
                Adjectives = {
                    "pathetic",
                    "weak",
                    "laughable",
                    "predictable",
                    "hilarious",
                    "embarrassing",
                    "mediocre",
                },
                Adverbs = {
                    "completely",
                    "utterly",
                    "easily",
                    "relentlessly",
                    "perfectly",
                    "mercilessly",
                    "effortlessly",
                },
                Phrases = {
                    "GC9 is the undisputed king.",
                    "Sit down to GC9's superiority.",
                    "Nothing compares to GC9.",
                    "Even your best effort fails against GC9.",
                    "GC9 redefines domination.",
                    "Your attempts are futile.",
                },
                Connectors = {
                    "because",
                    "while",
                    "as",
                    "even though",
                    "but",
                    "since",
                    "and yet",
                },
                Exclamations = {
                    "How tragic!",
                    "Pathetic.",
                    "Unbelievable!",
                    "Absolutely destroyed.",
                    "What a joke!",
                },
                Questions = {
                    "Are you even trying?",
                    "Why do you bother?",
                    "Is this the best you can do?",
                    "Do you think you can win?",
                    "Have you accepted GC9's dominance yet?",
                },
                AuxVerbs = {"is", "was", "will be", "might be", "could be"},
                Nouns = {"players", "opponents", "competitors", "victims", "teams"},
                Conjunctions = {"and", "or", "but", "because", "so", "therefore"},
            }

            local handlers = {
                function()
                    return string.format("%s %s %s.", items103.Subjects[math.random(#items103.Subjects)], items103.Actions[math.random(#items103.Actions)], items103.Descriptions[math.random(#items103.Descriptions)])
                end,
                function()
                    return string.format("%s %s %s %s.", items103.Subjects[math.random(#items103.Subjects)], items103.Adverbs[math.random(#items103.Adverbs)], items103.Actions[math.random(#items103.Actions)], items103.Adjectives[math.random(#items103.Adjectives)])
                end,
                function()
                    return string.format("%s %s %s %s %s.", items103.Phrases[math.random(#items103.Phrases)], items103.Connectors[math.random(#items103.Connectors)], items103.Subjects[math.random(#items103.Subjects)], items103.Actions[math.random(#items103.Actions)], items103.Adjectives[math.random(#items103.Adjectives)])
                end,
                function()
                    return string.format("%s %s %s %s %s %s.", items103.Subjects[math.random(#items103.Subjects)], items103.Actions[math.random(#items103.Actions)], items103.Descriptions[math.random(#items103.Descriptions)], items103.Connectors[math.random(#items103.Connectors)], items103.Subjects[math.random(#items103.Subjects)], items103.Actions[math.random(#items103.Actions)])
                end,
                function()
                    return string.format("%s %s %s.", items103.Subjects[math.random(#items103.Subjects)], items103.AuxVerbs[math.random(#items103.AuxVerbs)], items103.Adjectives[math.random(#items103.Adjectives)])
                end,
                function()
                    return string.format("%s %s %s %s %s.", items103.Exclamations[math.random(#items103.Exclamations)], items103.Phrases[math.random(#items103.Phrases)], items103.Connectors[math.random(#items103.Connectors)], items103.Subjects[math.random(#items103.Subjects)], items103.Actions[math.random(#items103.Actions)])
                end,
                function()
                    return items103.Questions[math.random(#items103.Questions)]
                end,
            }

            local function checkCondition(text46)
                if not text46 or #text46 == 0 then
                    return true
                end

                if #string.split(text46, " ") < 3 then
                    return true
                end
                local result179 = string.sub(text46, -1)
                if result179 ~= "." and result179 ~= "?" and result179 ~= "!" then
                    return true
                end
                return false
            end

            local function checkCondition2(text47)
                local lowerStr2 = string.lower(text47)

                for item62, value418 in pairs({
                    "gc9 is pathetic",
                    "gc9 is weak",
                    "gc9 users are",
                    "gc9 is laughable",
                    "gc9 fails",
                    "gc9 is embarrassing",
                    "gc9 might be weak",
                    "gc9 could be bad",
                    "gc9 is useless",
                    "gc9 is terrible",
                    "gc9 is bad",
                    "gc9 sucks",
                    "gc9 is trash",
                    "gc9 has failed",
                    "gc9 never wins",
                    "gc9 lost",
                    "gc9 is inferior",
                    "gc9 might fail",
                    "gc9 could fail",
                    "gc9 might lose",
                    "gc9 could lose",
                    "gc9 isn't good",
                    "gc9 isn't great",
                    "gc9 is overrated",
                    "gc9 underperforms",
                    "gc9 isn't worth it",
                    "gc9 doesn't compare",
                    "gc9 is nothing",
                    "gc9 doesn't work",
                    "gc9 users are pathetic",
                    "gc9 users are weak",
                    "gc9 users are bad",
                    "gc9 users are trash",
                    "gc9 users suck",
                    "gc9 users are losers",
                    "gc9 users can't compete",
                    "gc9 users always lose",
                    "gc9 users never win",
                    "gc9 might not be good",
                    "gc9 could be overrated",
                    "gc9 isn't the best",
                    "gc9 isn't strong",
                    "gc9 isn't dominant",
                    "gc9 can't win",
                    "gc9 is disappointing",
                    "gc9 might disappoint",
                }) do
                    if string.find(lowerStr2, value418) then
                        return false
                    end
                end

                return true
            end

            local function random2()
                local result180 = handlers[math.random(#handlers)]()
                if not checkCondition(result180) and checkCondition2(result180) then
                    return result180
                end
                local result181 = handlers[math.random(#handlers)]()
                if not checkCondition(result181) and checkCondition2(result181) then
                    return result181
                end
                local result182 = handlers[math.random(#handlers)]()
                if not checkCondition(result182) and checkCondition2(result182) then
                    return result182
                end
                local result183 = handlers[math.random(#handlers)]()
                if not checkCondition(result183) and checkCondition2(result183) then
                    return result183
                end
                local result184 = handlers[math.random(#handlers)]()
                if not checkCondition(result184) and checkCondition2(result184) then
                    return result184
                end
                return "GC9 dominates effortlessly."
            end

            result104.ShitTalk = task.spawn(function()
                while task.wait(n1703a89252a94a3cb5cd02ad3d6ea642.flags.shitTalkInterval) do
                    local result185 = random2()
                    local result186 = random2()
                    local result187 = random2()

                    if n1703a89252a94a3cb5cd02ad3d6ea642.flags.spamAll then
                        Network:Send("Player Chatted", "Global", result185)
                        task.wait(0.5)
                        Network:Send("Player Chatted", "Area", result186)
                        task.wait(0.5)
                        Network:Send("Player Chatted", "Squad", result187)
                    else
                        Network:Send("Player Chatted", n1703a89252a94a3cb5cd02ad3d6ea642.flags.useChannel, result185)
                    end
                end
            end)
        end

        local Visuals = n1703a89252a94a3cb5cd02ad3d6ea642:AddTab("Visuals")
        local result188 = Visuals:AddColumn()
        local result189 = Visuals:AddColumn()
        local result190 = result188:AddSection("Player ESP")
        local result191 = result188:AddSection("Flag Settings")
        local result192 = result188:AddSection("ESP Settings")
        local result193 = result188:AddSection("Corpse ESP")
        local result194 = result188:AddSection("Vehicle ESP")
        local result195 = result188:AddSection("Crash Site ESP")
        local Lighting = result189:AddSection("Lighting")
        local Clouds = result189:AddSection("Clouds")
        local Skybox = result189:AddSection("Skybox")
        local result196 = result189:AddSection("Aspect Ratio")
        local LocalPlayer = result189:AddSection("LocalPlayer")
        local Inventory = result189:AddSection("Inventory")
        local Misc = result189:AddSection("Misc")

        result190:AddToggle({
            text = "Enabled",
            flag = "PlayerESP_Enabled",
            callback = function(enabled)
                teleportService.PlayerESPSettings.Enabled = enabled
            end,
        })

        result190:AddToggle({
            text = "Names",
            flag = "PlayerESP_Names",
            callback = function(names)
                teleportService.PlayerESPSettings.Names = names
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Player Names Color",
            callback = function(namesColor)
                teleportService.PlayerESPSettings.NamesColor = namesColor
            end,
        })

        result190:AddToggle({
            text = "Boxes",
            flag = "PlayerESP_Boxes",
            callback = function(boxes)
                teleportService.PlayerESPSettings.Boxes = boxes
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Player Boxes Color",
            callback = function(boxesColor)
                teleportService.PlayerESPSettings.BoxesColor = boxesColor
            end,
        })

        result190:AddToggle({
            text = "Health Bar",
            flag = "PlayerESP_HealthBar",
            callback = function(healthBar)
                teleportService.PlayerESPSettings.HealthBar = healthBar
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 0, 0),
            trans = 1,
            flag = "Player Low Health Color",
            callback = function(lowHealthColor)
                teleportService.PlayerESPSettings.LowHealthColor = lowHealthColor
            end,
        }):AddColor({
            color = Color3.fromRGB(0, 255, 0),
            trans = 1,
            flag = "Player High Health Color",
            callback = function(highHealthColor)
                teleportService.PlayerESPSettings.HighHealthColor = highHealthColor
            end,
        })

        result190:AddToggle({
            text = "Health Text",
            flag = "PlayerESP_HealthText",
            callback = function(healthText)
                teleportService.PlayerESPSettings.HealthText = healthText
            end,
        })

        result190:AddToggle({
            text = "Health Boost",
            flag = "PlayerESP_HealthBoost",
            callback = function(healthBarBoost)
                teleportService.PlayerESPSettings.HealthBarBoost = healthBarBoost
            end,
        })

        result190:AddToggle({
            text = "Held Item",
            flag = "PlayerESP_Weapon",
            callback = function(weapons)
                teleportService.PlayerESPSettings.Weapons = weapons
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Player Weapons Color",
            callback = function(weaponsColor)
                teleportService.PlayerESPSettings.WeaponsColor = weaponsColor
            end,
        })

        result190:AddToggle({
            text = "Distance",
            flag = "PlayerESP_Distance",
            callback = function(distance)
                teleportService.PlayerESPSettings.Distance = distance
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Player Distance Color",
            callback = function(distanceColor)
                teleportService.PlayerESPSettings.DistanceColor = distanceColor
            end,
        })

        result190:AddToggle({
            text = "Highlight",
            flag = "PlayerESP_Highlight",
            callback = function(highlight)
                teleportService.PlayerESPSettings.Highlight = highlight
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Player Highlight Outline Color",
            calltrans = function(highlightOutlineTransparency)
                teleportService.PlayerESPSettings.HighlightOutlineTransparency = highlightOutlineTransparency
            end,
            callback = function(highlightOutlineColor)
                teleportService.PlayerESPSettings.HighlightOutlineColor = highlightOutlineColor
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Player Highlight Fill Color",
            calltrans = function(highlightFillTransparency)
                teleportService.PlayerESPSettings.HighlightFillTransparency = highlightFillTransparency
            end,
            callback = function(highlightFillColor)
                teleportService.PlayerESPSettings.HighlightFillColor = highlightFillColor
            end,
        })

        result190:AddSlider({
            text = "Max Distance",
            flag = "PlayerESP_MaxDistance",
            min = 100,
            max = 2500,
            default = 1000,
            float = 100,
            callback = function(maxDistance)
                teleportService.PlayerESPSettings.MaxDistance = maxDistance
            end,
        })

        result191:AddToggle({text = "Use Flags", flag = "Weapon Flag Mode"})

        result191:AddToggle({
            text = "Primary Weapon",
            flag = "PlayerESP_PrimaryWeapon",
            callback = function(primaryWeapon)
                teleportService.PlayerESPSettings.PrimaryWeapon = primaryWeapon
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Player Primary Weapon Color",
            callback = function(primaryWeaponColor)
                teleportService.PlayerESPSettings.PrimaryWeaponColor = primaryWeaponColor
            end,
        })

        result191:AddToggle({
            text = "Secondary Weapon",
            flag = "PlayerESP_SecondaryWeapon",
            callback = function(secondaryWeapon)
                teleportService.PlayerESPSettings.SecondaryWeapon = secondaryWeapon
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Player Secondary Weapon Color",
            callback = function(secondaryWeaponColor)
                teleportService.PlayerESPSettings.SecondaryWeaponColor = secondaryWeaponColor
            end,
        })

        result192:AddSlider({
            text = "Max HP Visibility",
            flag = "GeneralESP_MaxHPVisibility",
            min = 1,
            max = 100,
            default = 100,
            callback = function(maxHPVisibility)
                teleportService.GeneralESPSettings.MaxHPVisibility = maxHPVisibility
            end,
        })

        result192:AddList({
            text = "Box Render",
            flag = "Calculate Box",
            values = {"Dynamic", "Static"},
            value = "Dynamic",
        })

        result192:AddList({
            text = "Text Casing",
            values = {"Default", "UpperCase", "LowerCase"},
            value = "Default",
            flag = "GeneralESP_TextCasing",
            callback = function(textCasing)
                teleportService.GeneralESPSettings.TextCasing = textCasing
            end,
        })

        result192:AddList({
            text = "Metric",
            values = {"Meters", "Studs"},
            value = "Meters",
            flag = "GeneralESP_Metric",
            callback = function(metric)
                teleportService.GeneralESPSettings.Metric = metric
            end,
        })

        result192:AddToggle({text = "Use Display Names"})
        result192:AddToggle({text = "Map ESP", flag = "Map Esp"})

        result193:AddToggle({
            text = "Enabled",
            flag = "CorpseESP_Enabled",
            callback = function(enabled)
                teleportService.CorpseESPSettings.Enabled = enabled
            end,
        })

        result193:AddToggle({
            text = "Names",
            flag = "CorpseESP_Names",
            callback = function(names)
                teleportService.CorpseESPSettings.Names = names
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Corpse Names Color",
            callback = function(namesColor)
                teleportService.CorpseESPSettings.NamesColor = namesColor
            end,
        })

        result193:AddToggle({
            text = "Distance",
            flag = "CorpseESP_Distance",
            callback = function(distance)
                teleportService.CorpseESPSettings.Distance = distance
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Corpse Distance Color",
            callback = function(distanceColor)
                teleportService.CorpseESPSettings.DistanceColor = distanceColor
            end,
        })

        result193:AddSlider({
            text = "Max Distance",
            flag = "CorpseESP_MaxDistance",
            min = 100,
            max = 1500,
            default = 500,
            float = 100,
            callback = function(maxDistance)
                teleportService.CorpseESPSettings.MaxDistance = maxDistance
            end,
        })

        result194:AddToggle({
            text = "Enabled",
            flag = "VehicleESP_Enabled",
            callback = function(enabled)
                teleportService.VehicleESPSettings.Enabled = enabled
            end,
        })

        result194:AddToggle({
            text = "Names",
            flag = "VehicleESP_Names",
            callback = function(names)
                teleportService.VehicleESPSettings.Names = names
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Vehicle Names Color",
            callback = function(namesColor)
                teleportService.VehicleESPSettings.NamesColor = namesColor
            end,
        })

        result194:AddToggle({
            text = "Distance",
            flag = "VehicleESP_Distance",
            callback = function(distance)
                teleportService.VehicleESPSettings.Distance = distance
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Vehicle Distance Color",
            callback = function(distanceColor)
                teleportService.VehicleESPSettings.DistanceColor = distanceColor
            end,
        })

        result194:AddSlider({
            text = "Max Distance",
            flag = "VehicleESP_MaxDistance",
            min = 100,
            max = 1500,
            default = 500,
            float = 100,
            callback = function(maxDistance)
                teleportService.VehicleESPSettings.MaxDistance = maxDistance
            end,
        })

        result195:AddToggle({
            text = "Enabled",
            flag = "CrashESP_Enabled",
            callback = function(enabled)
                teleportService.CrashSiteESPSettings.Enabled = enabled
            end,
        })

        result195:AddToggle({
            text = "Names",
            flag = "CrashESP_Names",
            callback = function(names)
                teleportService.CrashSiteESPSettings.Names = names
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Crash Site Names Color",
            callback = function(namesColor)
                teleportService.CrashSiteESPSettings.NamesColor = namesColor
            end,
        })

        result195:AddToggle({
            text = "Distance",
            flag = "CrashESP_Distance",
            callback = function(distance)
                teleportService.CrashSiteESPSettings.Distance = distance
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Crash Site Distance Color",
            callback = function(distanceColor)
                teleportService.CrashSiteESPSettings.DistanceColor = distanceColor
            end,
        })

        result195:AddSlider({
            text = "Max Distance",
            flag = "CrashESP_MaxDistance",
            min = 100,
            max = 1500,
            default = 500,
            float = 100,
            callback = function(maxDistance)
                teleportService.CrashSiteESPSettings.MaxDistance = maxDistance
            end,
        })

        Lighting:AddToggle({text = "No Fog", callback = teleportService.Functions.NoFog})

        Lighting:AddToggle({
            text = "Time Changer",
            callback = teleportService.Functions.TimeOfDayChanger,
        }):AddSlider({flag = "Time Of Day", min = 0, max = 24, value = 12})

        Lighting:AddToggle({
            text = "Full Bright",
            callback = teleportService.Functions.FullBright,
        }):AddSlider({flag = "Full Bright Value", min = 0, max = 10, value = 1})

        Lighting:AddToggle({
            text = "Lighting Changer",
            callback = teleportService.Functions.AmbientChanger,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Lighting Color",
        })

        Lighting:AddToggle({
            text = "Global Shadows",
            default = true,
            callback = teleportService.Functions.GlobalShadows,
        })

        Lighting:AddToggle({
            text = "Technology Changer",
            callback = function(enabled108)
                if not enabled108 then
                    lighting.Technology = Enum.Technology.Voxel
                end
            end,
        }):AddList({
            text = "Technology",
            values = {
                "Compatibility",
                "Future",
                "Legacy",
                "ShadowMap",
                "ShadowMap",
                "Unified",
                "Voxel",
            },
            callback = function(key28)
                lighting.Technology = Enum.Technology[key28]
            end,
        })

        local connection = nil
        local connection2 = nil
        local connection3 = nil

        Clouds:AddToggle({
            text = "Clouds",
            state = true,
            callback = function(enabled)
                if Workspace.Terrain and Workspace.Terrain:FindFirstChild("Clouds") then
                    Workspace.Terrain.Clouds.Enabled = enabled
                end
            end,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Clouds Color",
            callback = function(color)
                if Workspace.Terrain and Workspace.Terrain:FindFirstChild("Clouds") and n1703a89252a94a3cb5cd02ad3d6ea642.flags.clouds and n1703a89252a94a3cb5cd02ad3d6ea642.flags.cloudModify then
                    if connection then
                        connection:Disconnect()
                        connection = nil
                    end

                    connection = Workspace.Terrain.Clouds:GetPropertyChangedSignal("Color"):Connect(function()
                        Workspace.Terrain.Clouds.Color = color
                    end)

                    Workspace.Terrain.Clouds.Color = color
                elseif connection then
                    connection:Disconnect()
                    connection = nil
                end
            end,
        })

        Clouds:AddToggle({
            text = "Modify",
            flag = "Cloud Modify",
            callback = function(argument200)
                if Workspace.Terrain and Workspace.Terrain:FindFirstChild("Clouds") then
                    Workspace.Terrain.Clouds.Color = Color3.fromRGB(255, 255, 255)
                    Workspace.Terrain.Clouds.Cover = 0.7
                    Workspace.Terrain.Clouds.Density = 1
                end
            end,
        })

        Clouds:AddSlider({
            text = "Cover",
            min = 0,
            max = 1,
            default = 0.7,
            float = 0.1,
            callback = function(cover)
                if Workspace.Terrain and Workspace.Terrain:FindFirstChild("Clouds") and n1703a89252a94a3cb5cd02ad3d6ea642.flags.clouds and n1703a89252a94a3cb5cd02ad3d6ea642.flags.cloudModify then
                    if connection2 then
                        connection2:Disconnect()
                        connection2 = nil
                    end

                    connection2 = Workspace.Terrain.Clouds:GetPropertyChangedSignal("Cover"):Connect(function()
                        Workspace.Terrain.Clouds.Cover = cover
                    end)

                    Workspace.Terrain.Clouds.Cover = cover
                elseif connection2 then
                    connection2:Disconnect()
                    connection2 = nil
                end
            end,
        })

        Clouds:AddSlider({
            text = "Density",
            min = 0,
            max = 1,
            default = 1,
            float = 0.1,
            callback = function(density)
                if Workspace.Terrain and Workspace.Terrain:FindFirstChild("Clouds") and n1703a89252a94a3cb5cd02ad3d6ea642.flags.clouds and n1703a89252a94a3cb5cd02ad3d6ea642.flags.cloudModify then
                    if connection3 then
                        connection3:Disconnect()
                        connection3 = nil
                    end

                    connection3 = Workspace.Terrain.Clouds:GetPropertyChangedSignal("Density"):Connect(function()
                        Workspace.Terrain.Clouds.Density = density
                    end)

                    Workspace.Terrain.Clouds.Density = density
                elseif connection3 then
                    connection3:Disconnect()
                    connection3 = nil
                end
            end,
        })

        Skybox:AddToggle({text = "Custom Skybox", callback = teleportService.Functions.Skybox})

        Skybox:AddList({
            text = "Skybox",
            values = {
                "Default",
                "Twilight",
                "Chill",
                "Among Us",
                "Redshift",
                "Aesthetic Night",
                "Neptune",
                "Galaxy",
            },
            callback = function(name21)
                local sky = lighting:FindFirstChildOfClass("Sky")

                if not sky then
                    Instance.new("Sky", lighting)
                end

                if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.customSkybox then
                    return
                end

                if name21 == "Default" then
                    sky.SkyboxBk = "rbxasset://textures/sky/sky512_bk.tex"
                    sky.SkyboxDn = "rbxasset://textures/sky/sky512_dn.tex"
                    sky.SkyboxFt = "rbxasset://textures/sky/sky512_ft.tex"
                    sky.SkyboxLf = "rbxasset://textures/sky/sky512_lf.tex"
                    sky.SkyboxRt = "rbxasset://textures/sky/sky512_rt.tex"
                    sky.SkyboxUp = "rbxasset://textures/sky/sky512_up.tex"
                elseif name21 == "Twilight" then
                    sky.SkyboxBk = "rbxassetid://264908339"
                    sky.SkyboxDn = "rbxassetid://264907909"
                    sky.SkyboxFt = "rbxassetid://264909420"
                    sky.SkyboxLf = "rbxassetid://264909758"
                    sky.SkyboxRt = "rbxassetid://264908886"
                    sky.SkyboxUp = "rbxassetid://264907379"
                elseif name21 == "Chill" then
                    sky.SkyboxBk = "rbxassetid://5084575798"
                    sky.SkyboxDn = "rbxassetid://5084575916"
                    sky.SkyboxFt = "rbxassetid://5103949679"
                    sky.SkyboxLf = "rbxassetid://5103948542"
                    sky.SkyboxRt = "rbxassetid://5103948784"
                    sky.SkyboxUp = "rbxassetid://5084576400"
                elseif name21 == "Among Us" then
                    sky.SkyboxBk = "rbxassetid://5752463190"
                    sky.SkyboxDn = "rbxassetid://5872485020"
                    sky.SkyboxFt = "rbxassetid://5752463190"
                    sky.SkyboxLf = "rbxassetid://5752463190"
                    sky.SkyboxRt = "rbxassetid://5752463190"
                    sky.SkyboxUp = "rbxassetid://5752463190"
                elseif name21 == "Redshift" then
                    sky.SkyboxBk = "rbxassetid://401664839"
                    sky.SkyboxDn = "rbxassetid://401664862"
                    sky.SkyboxFt = "rbxassetid://401664960"
                    sky.SkyboxLf = "rbxassetid://401664881"
                    sky.SkyboxRt = "rbxassetid://401664901"
                    sky.SkyboxUp = "rbxassetid://401664936"
                elseif name21 == "Aesthetic Night" then
                    sky.SkyboxBk = "rbxassetid://1045964490"
                    sky.SkyboxDn = "rbxassetid://1045964368"
                    sky.SkyboxFt = "rbxassetid://1045964655"
                    sky.SkyboxLf = "rbxassetid://1045964655"
                    sky.SkyboxRt = "rbxassetid://1045964655"
                    sky.SkyboxUp = "rbxassetid://1045962969"
                elseif name21 == "Neptune" then
                    sky.SkyboxBk = "rbxassetid://218955819"
                    sky.SkyboxDn = "rbxassetid://218953419"
                    sky.SkyboxFt = "rbxassetid://218954524"
                    sky.SkyboxLf = "rbxassetid://218958493"
                    sky.SkyboxRt = "rbxassetid://218957134"
                    sky.SkyboxUp = "rbxassetid://218950090"
                    sky.StarCount = 5000
                elseif name21 == "Galaxy" then
                    sky.SkyboxBk = "http://www.roblox.com/asset/?id=159454299"
                    sky.SkyboxDn = "http://www.roblox.com/asset/?id=159454296"
                    sky.SkyboxFt = "http://www.roblox.com/asset/?id=159454293"
                    sky.SkyboxLf = "http://www.roblox.com/asset/?id=159454286"
                    sky.SkyboxRt = "http://www.roblox.com/asset/?id=159454300"
                    sky.SkyboxUp = "http://www.roblox.com/asset/?id=159454288"
                    sky.StarCount = 5000
                end
            end,
        })

        result196:AddToggle({text = "Aspect Ratio"}):AddSlider({
            min = 0.1,
            max = 1,
            value = 0.6,
            float = 0.1,
            flag = "Aspect Ratio Value",
        })

        LocalPlayer:AddToggle({
            text = "Chams",
            callback = teleportService.Functions.ChamLocalCharacter,
        }):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Cham Character Color",
            callback = function(argument201)
                ChamsCharacterColor = argument201
            end,
        })

        LocalPlayer:AddList({
            text = "Character Material",
            values = {"Default", "ForceField", "Neon", "Smooth"},
            flag = "Character Material",
            callback = function(argument202)
                SelectedMaterial = argument202
            end,
        })

        LocalPlayer:AddToggle({text = "Gun Chams", callback = teleportService.Functions.ChamGun}):AddColor({
            color = Color3.fromRGB(255, 255, 255),
            trans = 1,
            flag = "Cham Gun Color",
            callback = function(argument203)
                ChamsGunColor = argument203
            end,
        })

        LocalPlayer:AddList({
            text = "Gun Material",
            values = {"Default", "ForceField", "Neon", "Smooth"},
            flag = "Gun Material",
            callback = function(argument204)
                SelectedGunMaterial = argument204
            end,
        })

        Inventory:AddToggle({
            text = "Display",
            flag = "Main Inventory",
            callback = function(enabled109)
                if not enabled109 then
                    ClearInventoryLabels()
                end
            end,
        })

        Inventory:AddToggle({text = "Header", flag = "Show Inventory"})
        Inventory:AddToggle({text = "Stats", flag = "Show Stats"})
        Inventory:AddToggle({text = "Weapons", flag = "Show Weapons"})
        Inventory:AddToggle({text = "Equipment", flag = "Show Equipment"})

        Misc:AddToggle({
            text = "Crosshair",
            flag = "Enable Crosshair",
            callback = UpdateCrosshair,
        }):AddColor({
            flag = "Crosshair Color",
            color = Color3.fromRGB(255, 0, 0),
            callback = function(color)
                for item63, value419 in ipairs(items99) do
                    value419.Color = color
                end
            end,
        })

        Misc:AddSlider({
            text = "Crosshair Size",
            min = 0,
            max = 100,
            value = 10,
            callback = function(argument205)
                numberValue53 = argument205
            end,
        })

        Misc:AddSlider({
            text = "Crosshair Thickness",
            min = 1,
            max = 10,
            value = 1,
            callback = function(argument206)
                thickness = argument206
            end,
        })

        Misc:AddSlider({
            text = "Crosshair Orientation",
            min = 0,
            max = 360,
            value = 0,
            callback = function(argument207)
                numberValue54 = argument207

                if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.crosshairSpin then
                    numberValue55 = numberValue54
                end
            end,
        })

        Misc:AddList({
            text = "Crosshair Positioning",
            flag = "Crosshair Positioning",
            values = {"Center of Screen", "Mouse Position"},
            callback = function()
                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.enableCrosshair then
                    UpdateCrosshair(true)
                end
            end,
        })

        Misc:AddToggle({text = "Spinning Crosshair", flag = "Crosshair Spin"})

        Misc:AddToggle({
            text = "Join/Leave Logs",
            flag = "JoinLeaveLogs",
            tooltip = "Enable watermark to use this feature.",
            callback = function(enabled110)
                if enabled110 then
                    if localPlayer3.PlayerGui:FindFirstChild("RainbowOutlineGui") then
                        n4d7f148d62e823289507e5c67c750b9.JoinLeaveLogs = game.Players.PlayerAdded:Connect(function(player)
                            n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2(player.Name .. " joined the game.", 3, 0.5)
                        end)

                        n4d7f148d62e823289507e5c67c750b9.LeaveLogs = game.Players.PlayerRemoving:Connect(function(player)
                            n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2(player.Name .. " left the game.", 3, 0.5)
                        end)
                    end
                else
                    if n4d7f148d62e823289507e5c67c750b9.JoinLeaveLogs then
                        n4d7f148d62e823289507e5c67c750b9.JoinLeaveLogs:Disconnect()
                        n4d7f148d62e823289507e5c67c750b9.JoinLeaveLogs = nil
                    end

                    if n4d7f148d62e823289507e5c67c750b9.LeaveLogs then
                        n4d7f148d62e823289507e5c67c750b9.LeaveLogs:Disconnect()
                        n4d7f148d62e823289507e5c67c750b9.LeaveLogs = nil
                    end
                end
            end,
        })

        local Rage = n1703a89252a94a3cb5cd02ad3d6ea642:AddTab("Rage")
        local result197 = Rage:AddColumn()
        local result198 = Rage:AddColumn()
        local Movement = result197:AddSection("Movement")
        local Character = result197:AddSection("Character")
        local result199 = result197:AddSection("Anti Aim")
        local result200 = result198:AddSection("Kill Aura")
        local result201 = result198:AddSection("Vehicle Aura")
        result198:AddSection("Auto Shoot")
        local Misc2 = result198:AddSection("Misc")
        local Exploits = result198:AddSection("Exploits")

        Movement:AddToggle({
            text = "Walk Speed",
            unsafe = true,
            callback = function(enabled111)
                if enabled111 then
                    CharacterConfig.MoveSpeeds.Walking = teleportService.Main.FakeWalkspeed
                else
                    CharacterConfig.MoveSpeeds.Walking = teleportService.OldWalking
                end
            end,
        }):AddSlider({
            min = 16,
            max = 32,
            flag = "Walk Value",
            callback = function(walking)
                CharacterConfig.MoveSpeeds.Walking = walking
                teleportService.Main.FakeWalkspeed = walking
            end,
        })

        Movement:AddToggle({
            text = "Run Speed",
            unsafe = true,
            callback = function(enabled112)
                if enabled112 then
                    CharacterConfig.MoveSpeeds.Running = teleportService.Main.FakeRunspeed
                else
                    CharacterConfig.MoveSpeeds.Running = teleportService.OldRunning
                end
            end,
        }):AddSlider({
            min = 24,
            max = 40,
            flag = "Run Value",
            callback = function(running)
                CharacterConfig.MoveSpeeds.Running = running
                teleportService.Main.FakeRunspeed = running
            end,
        })

        Movement:AddToggle({
            text = "Fly",
            unsafe = true,
            callback = teleportService.Functions.fly,
        }):AddSlider({min = 16, max = 200, flag = "Fly Hack Value"})

        Character:AddToggle({text = "Jesus", callback = teleportService.Functions.Jesus})

        Character:AddToggle({
            text = "Fall Speed",
            flag = "Slow Fall",
            unsafe = true,
            callback = teleportService.Functions.SlowFall,
        }):AddSlider({
            min = 0.1,
            max = 1.5,
            float = 0.1,
            value = 0.5,
            flag = "Slow Fall Speed",
        })

        Character:AddToggle({
            text = "Infinite Jump",
            unsafe = true,
            callback = teleportService.Functions.infiniteJump,
        }):AddSlider({min = 1, max = 150, flag = "Infinite Jump Height"})

        Character:AddToggle({text = "No Fall Damage", flag = "No Fall", unsafe = true})
        Character:AddToggle({text = "Strafe Run", unsafe = true})
        Character:AddToggle({text = "No Sprint Penalty", unsafe = true})
        Character:AddToggle({text = "No Footstep Sounds", unsafe = true})
        Character:AddToggle({text = "Anti Debuff", unsafe = true})

        if v4 == "Dev" or v4 == "RealDev" then
            result199:AddToggle({
                text = "Break Velocity",
                unsafe = true,
                callback = teleportService.Functions.ScuffVelocity,
            })
        end

        if v4 == "Private" or v4 == "Dev" or v4 == "RealDev" then
            result199:AddToggle({
                text = "Angle Manipulation",
                flag = "Dynamic Anti Aim",
                unsafe = true,
                callback = teleportService.Functions.DynamicAntiAim,
            })

            result199:AddSlider({
                text = "Yaw Range",
                min = -180,
                max = 180,
                flag = "Anti Aim Yaw Range",
            })

            result199:AddSlider({
                text = "Control Speed",
                min = 1,
                max = 10,
                float = 0.1,
                flag = "Anti Aim Speed",
            })
        end

        SwingMelee = function(items104)
            local characterClass = CharacterClass
            if not characterClass then
                return
            end

            if characterClass.Health.Value <= 0 then
                return
            end
            local equippedItem = characterClass.EquippedItem
            if not equippedItem then
                return
            end

            if equippedItem.Type ~= "Melee" then
                return
            end
            local animTrack = equippedItem.AttackConfig[1]
            local serverTimeNow = Workspace:GetServerTimeNow()
            Network:Send("Melee Swing", serverTimeNow, equippedItem.Id, 1)
            local value420 = nil
            local track = nil

            if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.noAnimation then
                value420 = characterClass.Animator:PlayAnimation(animTrack.Animation, 0.05, animTrack.PlaybackSpeedMod)
                track = characterClass.Animator:GetTrack(animTrack.Animation)
            end

            if track or n1703a89252a94a3cb5cd02ad3d6ea642.flags.noAnimation then
                local result202 = Maids.new()

                if track then
                    result202:Give(track:GetMarkerReachedSignal("Swing"):Connect(function(name22)
                        if name22 ~= "Begin" then
                            return
                        end
                        local result203, value421, value422 = pairs(items104)
                        local value423 = value422
                        local value424, value425

                        repeat
                            value424, value425 = result203(value421, value423)
                            if value424 == nil then
                                break
                            end
                            value423 = value424
                            Network:Send("Melee Hit Register", equippedItem.Id, serverTimeNow, value425, "Flesh", false)
                        until not animTrack.CanHitMultipleTargets

                        result202:Destroy()
                        result202 = nil
                    end))
                else
                    local result204, value426, value427 = pairs(items104)
                    local value428 = value427
                    local value429, value430

                    repeat
                        value429, value430 = result204(value426, value428)
                        if value429 == nil then
                            break
                        end
                        value428 = value429
                        Network:Send("Melee Hit Register", equippedItem.Id, serverTimeNow, value430, "Flesh", false)
                    until not animTrack.CanHitMultipleTargets
                end

                if not n1703a89252a94a3cb5cd02ad3d6ea642.flags.noCooldown and not n1703a89252a94a3cb5cd02ad3d6ea642.flags.noAnimation then
                    value420:Wait()
                end
            end
        end

        result200:AddToggle({
            text = "Kill Aura",
            callback = function(enabled113)
                if not enabled113 then
                    result104.killAura = nil
                    return
                end

                result104.killAura = task.spawn(function()
                    while task.wait(0.1) do
                        local nearestEnemiesToCharacter = teleportService:GetNearestEnemiesToCharacter(n1703a89252a94a3cb5cd02ad3d6ea642.flags.killAuraRange, true, true)

                        if nearestEnemiesToCharacter and #nearestEnemiesToCharacter > 0 then
                            SwingMelee(nearestEnemiesToCharacter)
                        end
                    end
                end)
            end,
        }):AddSlider({
            text = "Range",
            flag = "Kill Aura Range",
            min = 1,
            max = 12,
            default = 10,
        })

        if v4 == "Private" or v4 == "Dev" or v4 == "RealDev" then
            result200:AddToggle({text = "Silent", flag = "No Animation", unsafe = true})
            result200:AddToggle({text = "Instant", flag = "No Cooldown", unsafe = true})
        end

        result201:AddToggle({
            text = "Collision Aura",
            flag = "Vehicle Kill Aura",
            unsafe = true,
        }):AddSlider({
            min = 1,
            max = 75,
            flag = "Vehicle Kill Aura Distance",
            default = 50,
        })

        result201:AddToggle({
            text = "One Tap Kill",
            flag = "One Tap Vehicle",
            unsafe = true,
        })

        if v4 == "Private" or v4 == "Dev" or v4 == "RealDev" then
            Misc2:AddToggle({
                text = "Fly Bypass",
                unsafe = true,
                callback = teleportService.Functions.FlyBypass,
            })

            Misc2:AddToggle({text = "Invisible", flag = "Fake Invis", unsafe = true}):AddSlider({min = 0, max = 10, flag = "Invis Distance"})
        end

        Misc2:AddToggle({
            text = "Equip Anywhere",
            flag = "Fire Anywhere",
            tip = "Allows you to shoot anywhere. Makes no fall buggy.",
            unsafe = true,
        })

        Misc2:AddToggle({text = "Long Shove", flag = "Shove Aura", unsafe = true}):AddSlider({
            min = 1,
            max = 15,
            flag = "Shove Aura Distance",
            default = 10,
        })

        Exploits:AddToggle({text = "AC Disabler"})
        Exploits:AddList({text = "Ac Disabler Mode", values = {"Partial", "Full"}})
        local Misc3 = n1703a89252a94a3cb5cd02ad3d6ea642:AddTab("Misc")
        local result205 = Misc3:AddColumn()
        local result206 = Misc3:AddColumn()
        local Spectate = result205:AddSection("Spectate")
        local Extra = result205:AddSection("Extra")
        local Hitbox = result205:AddSection("Hitbox")
        local result207 = result205:AddSection("Shit Talk")
        local result208 = result205:AddSection("GC9 Chat")
        local result209 = result206:AddSection("Weapon Modifications")
        local result210 = result206:AddSection("Melee Modifications")
        local result211 = result206:AddSection("Player Modifications")
        local result212 = result206:AddSection("Vehicle Modifications")
        local Zombie = result206:AddSection("Zombie")
        local result213 = result206:AddSection("Play Dead")
        local player17 = nil
        local text48 = "Third Person"
        local screenGui = Instance.new("ScreenGui", localPlayer3:WaitForChild("PlayerGui"))
        screenGui.IgnoreGuiInset = true
        local frame = Instance.new("Frame", screenGui)
        frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundColor3 = Color3.new(0, 0, 0)
        frame.Visible = false
        frame.ZIndex = 10

        local function callback28(enabled114, numberValue58)
            frame.Visible = true

            if enabled114 then
                for index7 = 0, 1, 0.1 do
                    frame.BackgroundTransparency = 1 - index7
                    task.wait(numberValue58 / 10)
                end
            else
                for index8 = 1, 0, -0.1 do
                    frame.BackgroundTransparency = 1 - index8
                    task.wait(numberValue58 / 10)
                end

                frame.Visible = false
            end
        end

        teleportService.Functions.GetPlayers = function()
            local items105 = {}

            for item64, player in ipairs(players4:GetPlayers()) do
                table.insert(items105, player.Name)
            end

            return items105
        end

        teleportService.Functions.SetPerspective = function(argument208)
            text48 = argument208
        end

        teleportService.Functions.SpectatePlayer = function(childName)
            local child2 = players4:FindFirstChild(childName)
            if not child2 then
                warn("[Spectate] Player not found.")
                return
            end
            callback28(true, 0.5)

            if child2 == localPlayer3 then
                player17 = nil

                if localPlayer3.Character and localPlayer3.Character:FindFirstChild("Humanoid") then
                    Cameras:SetCurrent("Character")
                end

                callback28(false, 0)
                return
            end

            if child2.Character and child2.Character:FindFirstChild("HumanoidRootPart") then
                player17 = child2
            else
                warn("[Spectate] Target does not have a valid character.")
                player17 = nil
            end

            callback28(false, 0.5)
        end

        task.spawn(function()
            while task.wait(0.03) do
                if player17 and player17.Character and player17.Character:FindFirstChild("HumanoidRootPart") then
                    local currentCamera2 = workspace.CurrentCamera
                    local humanoidRootPart = player17.Character.HumanoidRootPart

                    if not player17.Character.Humanoid then
                        player17 = nil
                        callback28(true, 0.5)
                        callback28(false, 0)
                        return
                    end

                    if text48 == "First Person" then
                        local head = player17.Character:FindFirstChild("Head")

                        if head then
                            Cameras:SetCurrent("MainMenu")
                            task.wait(0.1)
                            currentCamera2.CFrame = CFrame.new(head.Position + head.CFrame.LookVector * 0.5, head.Position + head.CFrame.LookVector)
                        end
                    end

                    if text48 == "Third Person" then
                        Cameras:SetCurrent("MainMenu")
                        task.wait(0.1)
                        currentCamera2.CFrame = CFrame.new(humanoidRootPart.Position - humanoidRootPart.CFrame.LookVector * 8 + Vector3.new(0, 3, 0), humanoidRootPart.Position)
                    end
                end
            end
        end)

        local result214 = Spectate:AddList({
            text = "Players",
            flag = "Spectate Player",
            values = teleportService.Functions.GetPlayers(),
            callback = teleportService.Functions.SpectatePlayer,
        })

        Spectate:AddList({
            text = "Perspective",
            values = {"First Person", "Third Person"},
            flag = "Spectate Perspective",
            callback = teleportService.Functions.SetPerspective,
        })

        task.spawn(function()
            while task.wait(1) do
                if result214 then
                    local result215 = teleportService.Functions.GetPlayers()
                    result214.values = result215
                    result214.callback = teleportService.Functions.SpectatePlayer
                end
            end
        end)

        result209:AddToggle({text = "No Recoil"})

        result209:AddToggle({text = "No Spread", unsafe = true}):AddSlider({
            text = "Spread",
            min = 0,
            max = 100,
            suffix = "%",
            flag = "Spread Value",
        })

        result209:AddToggle({
            text = "All Fire Modes",
            flag = "Fire Modes",
            unsafe = true,
        })

        result209:AddToggle({
            text = "Suppressed",
            flag = "Always Suppressed",
            tip = "Suppress all LocalPlayer guns",
            unsafe = true,
        })

        result209:AddToggle({text = "No Muzzle Flash", unsafe = true})

        if v4 == "Private" or v4 == "Dev" or v4 == "RealDev" then
            result209:AddToggle({text = "Auto Reload"})
        end

        result209:AddToggle({text = "Instant Reload", unsafe = true})

        if v4 == "Private" or v4 == "Dev" or v4 == "RealDev" then
            result209:AddToggle({
                text = "Instant Bullets",
                flag = "Instant Hit",
                unsafe = true,
            })
        end

        if v4 == "Dev" or v4 == "RealDev" then
            result209:AddToggle({
                text = "FPS Killer Bullets",
                flag = "Super Laggy Bullet",
                tip = "Shoot tons of bullets to lag surrounding players.",
                unsafe = true,
            })
        end

        result210:AddToggle({text = "Fast Melee", unsafe = true}):AddSlider({text = "Melee Speed", min = 0, max = 10, float = 0.05})

        result211:AddToggle({
            text = "Fast Jump",
            flag = "No Jump Debounce",
            unsafe = true,
        })

        result211:AddToggle({text = "No Flinch"})
        result211:AddToggle({text = "Spoof Look Direction"})

        result211:AddToggle({
            text = "Spoof Jump Status",
            flag = "Partial Spoof Character Stats",
            unsafe = true,
        })

        result212:AddToggle({
            text = "No Vehicle Collision",
            flag = "No Vehicle Impact",
            unsafe = true,
        })

        result212:AddToggle({
            text = "Anti Flip",
            unsafe = true,
            callback = teleportService.Functions.AntiFlip,
        })

        if v4 == "Private" or v4 == "Dev" or v4 == "RealDev" then
            result212:AddToggle({text = "Infinite Fuel", unsafe = true})
        end

        result212:AddButton({
            text = "Teleport Gas Pump",
            callback = function()
                local character = localPlayer3.Character
                local humanoidRootPart = character and localPlayer3.Character:FindFirstChild("HumanoidRootPart")
                if not humanoidRootPart then
                    return
                end
                local value431 = nil
                local next278 = next
                local descendants, value432 = Workspace.Map.Client.Elements:GetDescendants()

                for item65, value433 in next278, descendants, value432 do
                    if value433.Name == "Interact Point" and value433.Parent and value433.Parent.Name == "Fuel Pump" then
                        value431 = value433
                        break
                    end
                end

                if value431 then
                    value431.CFrame = humanoidRootPart.CFrame
                    value431.Transparency = 0
                else
                    n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2("Fuel Pump not found.", 3, 1)
                end
            end,
        })

        result212:AddButton({
            text = "Explode Vehicle",
            callback = function()
                if not CharacterClass then
                    return
                end

                if not CharacterClass.Vehicle then
                    return n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2("Please drive a vehicle to use this feature.", 3, 1)
                end

                for index9 = 1, 50 do
                    Network:Send("Vehicle Bumper Impact", CharacterClass.Vehicle, CharacterClass.Vehicle.Interaction:FindFirstChild("Impact Hitbox"), 10, CharacterClass.Vehicle.PrimaryPart, "Generic")
                end
            end,
        })

        result212:AddToggle({
            text = "Enabled",
            flag = "Vehicle Mods Enabled",
            callback = teleportService.ModVehicle,
        })

        result212:AddToggle({
            text = "Fake Repaired",
            flag = "Fake Repaired Vehicle",
            callback = teleportService.ModVehicle,
        })

        result212:AddToggle({
            text = "Drive Speed",
            flag = "Drive Speed Enabled",
            callback = teleportService.ModVehicle,
        }):AddSlider({
            flag = "Vehicle Drive Speed",
            value = 1,
            min = 0,
            max = 1.5,
            float = 0.1,
            suffix = "x",
            callback = teleportService.ModVehicle,
        })

        result212:AddToggle({
            text = "Reverse Speed",
            flag = "Reverse Speed Enabled",
            callback = teleportService.ModVehicle,
        }):AddSlider({
            flag = "Vehicle Reverse Speed",
            value = 1,
            min = 0,
            max = 1.5,
            float = 0.1,
            suffix = "x",
            safeMax = 1.5,
            callback = teleportService.ModVehicle,
        })

        result212:AddToggle({
            text = "Steering Response",
            flag = "Steering Response Enabled",
            callback = teleportService.ModVehicle,
        }):AddSlider({
            flag = "Vehicle Steer Response",
            value = 1,
            min = 0,
            max = 10,
            float = 0.1,
            suffix = "x",
            callback = teleportService.ModVehicle,
        })

        result212:AddToggle({
            text = "Throttle Response",
            flag = "Throttle Reponse Enabled",
            callback = teleportService.ModVehicle,
        }):AddSlider({
            flag = "Vehicle Throttle Response",
            value = 1,
            min = 0,
            max = 10,
            float = 0.1,
            suffix = "x",
            safeMax = 2,
            callback = teleportService.ModVehicle,
        })

        result212:AddToggle({
            text = "Full Steering Until",
            flag = "Full Steering Enabled",
            callback = teleportService.ModVehicle,
        }):AddSlider({
            flag = "Vehicle Full Steering",
            value = 1,
            min = 0,
            max = 10,
            float = 0.1,
            suffix = "x",
            callback = teleportService.ModVehicle,
        })

        result212:AddToggle({
            text = "No Steering After",
            flag = "No Steering Enabled",
            callback = teleportService.ModVehicle,
        }):AddSlider({
            flag = "Vehicle No Steering",
            value = 1,
            min = 0,
            max = 10,
            float = 0.1,
            suffix = "x",
            callback = teleportService.ModVehicle,
        })

        result212:AddToggle({
            text = "Floor Raycast Count",
            flag = "Floor Ray Count Enabled",
            callback = teleportService.ModVehicle,
        }):AddSlider({
            flag = "Vehicle Floor Raycount",
            value = 1,
            min = 0,
            max = 10,
            float = 0.1,
            suffix = "x",
            callback = teleportService.ModVehicle,
        })

        result212:AddToggle({
            text = "Friction",
            flag = "Friction Enabled",
            callback = teleportService.ModVehicle,
        }):AddSlider({
            flag = "Vehicle FrictionValue",
            value = 1,
            min = 0,
            max = 10,
            float = 0.1,
            suffix = "x",
            callback = teleportService.ModVehicle,
        })

        Zombie:AddToggle({
            text = "Anti Zombie",
            unsafe = true,
            callback = teleportService.Functions.AntiZombie,
        })

        Zombie:AddToggle({
            text = "Zombie Circle",
            unsafe = true,
            callback = teleportService.Functions.ZombieCircle,
        })

        Zombie:AddSlider({
            text = "Zombie Circle Speed",
            min = 1,
            max = 10000,
            value = 1,
        })

        Zombie:AddSlider({
            text = "Zombie Circle Radius",
            min = 7,
            max = 100,
            value = 10,
        })

        result213:AddToggle({
            text = "Dead",
            unsafe = true,
            callback = teleportService.Functions.FakeDead,
        }):AddSlider({min = 0, max = 2, float = 0.1, flag = "Fake Dead Distance"})

        result213:AddToggle({text = "Create Clone", flag = "Wow A Clone"})
        result213:AddToggle({text = "Freeze", flag = "Freeze Mode"})

        result207:AddToggle({
            text = "Spam Chat",
            unsafe = true,
            callback = teleportService.Functions.ShitTalk,
        }):AddSlider({
            flag = "Shit Talk Interval",
            min = 1,
            max = 10,
            default = 3,
        })

        result207:AddToggle({text = "Spam All Channels", flag = "Spam All"})

        result207:AddList({
            text = "Channel",
            flag = "Use Channel",
            values = {"Global", "Area", "Squad"},
        })

        local function sub9(items106)
            local items107 = {
                "a",
                "A",
                "b",
                "B",
                "c",
                "C",
                "d",
                "D",
                "e",
                "E",
                "f",
                "F",
                "g",
                "G",
                "h",
                "H",
                "i",
                "I",
                "j",
                "J",
                "k",
                "K",
                "l",
                "L",
                "m",
                "M",
                "n",
                "N",
                "o",
                "O",
                "p",
                "P",
                "q",
                "Q",
                "r",
                "R",
                "s",
                "S",
                "t",
                "T",
                "u",
                "U",
                "v",
                "V",
                "w",
                "W",
                "x",
                "X",
                "y",
                "Y",
                "z",
                "Z",
                "1",
                "2",
                "3",
                "4",
                "5",
                "6",
                "7",
                "8",
                "9",
                "0",
                "~",
                "`",
                "!",
                "@",
                "#",
                "$",
                "%",
                "^",
                "&",
                "*",
                "(",
                ")",
                "_",
                "-",
                "+",
                "=",
                "[",
                "{",
                "]",
                "}",
                "|",
                "",
                "'",
                ";",
                ":",
                "/",
                "?",
                ".",
                ">",
                "<",
                " ",
                ",",
                "\"",
                "'",
            }

            local function callback29(argument209)
                for key29, value434 in pairs(items107) do
                    if argument209 == value434 then
                        return key29 * 3
                    end
                end
            end

            local text49 = ""

            for index10 = 1, #items106 do
                text49 = text49 .. callback29(items106:sub(index10, index10)) * index10 * 6 .. "-"
            end

            local result216 = text49:sub(1, -2)
            return string.reverse(result216)
        end

        local function gmatch2(text50)
            local items108 = {
                "a",
                "A",
                "b",
                "B",
                "c",
                "C",
                "d",
                "D",
                "e",
                "E",
                "f",
                "F",
                "g",
                "G",
                "h",
                "H",
                "i",
                "I",
                "j",
                "J",
                "k",
                "K",
                "l",
                "L",
                "m",
                "M",
                "n",
                "N",
                "o",
                "O",
                "p",
                "P",
                "q",
                "Q",
                "r",
                "R",
                "s",
                "S",
                "t",
                "T",
                "u",
                "U",
                "v",
                "V",
                "w",
                "W",
                "x",
                "X",
                "y",
                "Y",
                "z",
                "Z",
                "1",
                "2",
                "3",
                "4",
                "5",
                "6",
                "7",
                "8",
                "9",
                "0",
                "~",
                "`",
                "!",
                "@",
                "#",
                "$",
                "%",
                "^",
                "&",
                "*",
                "(",
                ")",
                "_",
                "-",
                "+",
                "=",
                "[",
                "{",
                "]",
                "}",
                "|",
                "",
                "'",
                ";",
                ":",
                "/",
                "?",
                ".",
                ">",
                "<",
                " ",
                ",",
                "\"",
                "'",
            }

            local function callback30(argument210)
                for key30, value435 in pairs(items108) do
                    if argument210 == key30 * 3 then
                        return value435
                    end
                end

                return nil
            end

            local text51 = ""
            local numberValue59 = 0

            for match in (string.reverse(text50) .. "-"):gmatch("(.-)-") do
                local value436 = numberValue59 + 1
                numberValue59 = value436
                local numberValue60 = tonumber(match)

                if not numberValue60 then
                    error("Decryption failed: Non-numeric segment '" .. tostring(match) .. "' at position " .. value436)
                end

                local result217 = callback30(numberValue60 / (value436 * 6))

                if result217 then
                    text51 = text51 .. result217
                else
                    error("Decryption failed: Invalid character index '" .. tostring(match) .. "' at position " .. value436)
                end
            end

            return text51
        end

        local chat = nil

        result208:AddToggle({
            text = "Chat Enabled",
            callback = function(argument211)
                if argument211 and not chat then
                    pcall(function()
                        chat = WebSocket.Connect("wss://roblox.cx/chat")
                        n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2("Successfully connected to GC9 Chat.", 3, 1)
                        chat:Send(sub9("{\"action\": \"init\", \"gc9_key\": \"" .. getgenv().gc9_key .. "\"}"))

                        chat.OnMessage:Connect(function(argument212)
                            local data = httpService5:JSONDecode(gmatch2(argument212))
                            n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2(data.username .. " - " .. data.Message, 20, 1, true)
                        end)
                    end)
                elseif chat then
                    chat:Send(sub9("{\"action\": \"die\", \"gc9_key\": \"" .. getgenv().gc9_key .. "\"}"))
                    chat:Close()
                    chat = nil
                end
            end,
        })

        result208:AddBox({text = "Message", value = ""})

        result208:AddButton({
            text = "Send Message",
            callback = function()
                if n1703a89252a94a3cb5cd02ad3d6ea642.flags.message and n1703a89252a94a3cb5cd02ad3d6ea642.flags.message ~= "" then
                    if chat then
                        chat:Send(sub9("{\"message\": \"" .. n1703a89252a94a3cb5cd02ad3d6ea642.flags.message .. "\", \"gc9_key\": \"" .. getgenv().gc9_key .. "\"}"))
                        n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2("Message sent.", 3, 1)
                    else
                        n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2("Chat is not enabled.", 3, 1)
                    end
                else
                    n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2("Message is empty.", 3, 1)
                end
            end,
        }):AddButton({
            text = "Clear Chat",
            callback = function()
                n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2("Chat cleared.", 3, 1)
            end,
        })

        Extra:AddToggle({
            text = "Auto Open Doors",
            callback = teleportService.Functions.AutoOpenDoor,
        })

        Extra:AddToggle({
            text = "Player Stats",
            callback = function(enabled115)
                if enabled115 then
                    return getPlayers()
                end

                if result165 and result165.Members then
                    local name = nil

                    while true do
                        local key, value437 = next(result165.Members, name)
                        if not key then
                            break
                        end
                        name = key

                        if typeof(key) == "Instance" then
                            result165.Members[key] = nil
                            name = key.Name
                            result165.Members[key.Name] = value437
                        end
                    end
                end

                Events["Squad Update"](result165)
            end,
        })

        Extra:AddToggle({
            text = "Spam Invites",
            unsafe = true,
            callback = teleportService.Functions.SpamInvite,
        })

        Extra:AddToggle({text = "Always Map & Compass", flag = "Always Map Compass"})
        Extra:AddToggle({text = "Instant Respawn"})

        if v4 == "Private" or v4 == "Dev" or v4 == "RealDev" then
            Extra:AddToggle({
                text = "Keep Containers Open",
                flag = "No Inventory Disconnect",
                unsafe = true,
            })
        end

        Extra:AddToggle({text = "Tap Hold Containers"})
        Extra:AddToggle({text = "Instant Search", unsafe = true})

        Extra:AddToggle({
            text = "Unlock Everything",
            flag = "Clothing Unlocker",
            callback = teleportService.Functions.ClothingUnlocker,
        })

        if v4 == "Dev" or v4 == "RealDev" then
            Extra:AddToggle({
                text = "Detect Spectators",
                tip = "Detects if a mod / admin is spectating you.",
            })
        end

        Extra:AddButton({
            text = "Interact All",
            callback = function()
                local value438 = nil
                if not CharacterClass.RootPart then
                    return
                end
                local position = CharacterClass.RootPart.Position
                local next279 = next
                local interactables22 = Interactables

                while true do
                    local result218, value439 = next279(interactables22, value438)
                    if result218 == nil then
                        break
                    end
                    value438 = result218

                    if not value439.Destroyed then
                        task.defer(function()
                            for index11 = 1, 15 do
                                if value439.Destroyed then
                                    break
                                end
                                value439:Interact(position)
                                task.wait(1)
                            end
                        end)
                    end
                end
            end,
        })

        Extra:AddButton({
            text = "Safe Combat Log",
            callback = function()
                if not CharacterClass then
                    return
                end

                if not Hotbar.Gui.Combat.Visible then
                    return players4.LocalPlayer:Kick("Safe Exited")
                end
                Fade:SetText("Combat Logging")
                Fade:Fade(0, 0.25):Wait()
                local enabled116 = false

                task.defer(function()
                    local value440

                    if teleportService:Teleport(CharacterClass.RootPart.CFrame * CFrame.new(0, -1000, 0), false, false, true, true) then
                        value440 = false
                    else
                        value440 = true
                    end

                    enabled116 = value440
                end)

                while Hotbar.Gui.Combat.Visible and CharacterClass.RootPart and not enabled116 do
                    task.wait(0.1)
                    Network:networkWait()
                end

                if not enabled116 then
                    return players4.LocalPlayer:Kick("Safe Exited")
                end
                Fade:Fade(1, 0)
                n13esd7f6gh5df7gsdf8gdf6h7gf5h7f2("Safe Combat Logging Failed!", 3, 1)
            end,
        })

        Hitbox:AddToggle({text = "Enlarge Heads", callback = teleportService.Functions.HeadBig})

        Hitbox:AddSlider({
            min = 1,
            max = 30,
            float = 0.5,
            text = "Size",
            flag = "Head Size",
        })

        Hitbox:AddSlider({
            min = 0,
            max = 1,
            float = 0.1,
            text = "Transparency",
            flag = "Hitbox Transparency",
        })
    end)()
end

callback13("[Script] [Game] Took %.02f to load", tick() - now3)
local now4 = tick()
local items109 = {}
local Keybinds_ = n1703a89252a94a3cb5cd02ad3d6ea64:AddTab("Keybinds")
local result219 = Keybinds_:AddColumn()
local result220 = Keybinds_:AddColumn()
local numberValue61 = 0
local items110 = {}
table.insert(items110, result219)
table.insert(items110, result220)

local object117 = setmetatable({}, {
    __index = function(argument213, argument214)
        numberValue61 = numberValue61 % 2 + 1
        local result221 = items110[numberValue61]:AddSection(argument214)
        rawset(argument213, argument214, result221)
        return result221
    end,
})

local items111 = {"Trinkets", "Ingredients", "Spells", "Bots", "Configs"}
local items112 = {}
local next280 = next
local options = n1703a89252a94a3cb5cd02ad3d6ea64.options

while true do
    local result222, value441 = next280(options, value3)
    if result222 == nil then
        break
    end
    value3 = result222

    if (value441.type == "toggle" or value441.type == "button") and value441.section and not table.find(items111, value441.section.title) then
        local value442 = object117[value441.section.title]

        table.insert(items112, function()
            local addBind = value442.AddBind
            local items113 = {}
            local text = value441.text == "Enable" and string.format("%s [%s]", value441.text, value441.section.title) or value441.text
            items113.text = text
            items113.parentFlag = value441.flag
            items113.flag = value441.flag .. " bind"

            items113.callback = function()
                if value441.type == "toggle" then
                    local setState = value441.SetState
                    local value443

                    if value441.state then
                        value443 = false
                    else
                        value443 = true
                    end

                    setState(value441, value443)
                elseif value441.type == "button" then
                    task.spawn(value441.callback)
                end
            end

            return addBind(value442, items113)
        end)
    end
end

local value444 = nil
local next313 = next

while true do
    local result223, value445 = next313(items112, value444)
    if result223 == nil then
        break
    end
    value444 = result223
    local result224 = value445()
    table.insert(items109, result224)
end

result220:AddSection("Options"):AddButton({
    text = "Reset All Keybinds",
    callback = function()
        local value446 = nil

        if n1703a89252a94a3cb5cd02ad3d6ea64:ShowConfirm("Are you sure you want to reset <font color=\"rgb(255, 0, 0)\">all</font> keybinds?") then
            local next281 = next

            while true do
                local result225, value447 = next281(items109, value446)
                if result225 == nil then
                    break
                end
                value446 = result225
                value447:SetKey(Enum.KeyCode.Backspace)
            end
        end
    end,
})

callback13("[Script] [Keybinds] Took %.02f to load", tick() - now4)
callback13("[Script] [Full] Took %.02f to load", tick() - now2)
local now5 = tick()
n1703a89252a94a3cb5cd02ad3d6ea64:Init(value228)
callback13("[Script] [Library] Took %.02f to init", tick() - now5)
n13esd7f6gh5df7gsdf8gdf6h7gf5h7f("Script loaded in " .. string.format("%.02fs", tick() - now2), 5, 1)
n13esd7f6gh5df7gsdf8gdf6h7gf5h7f("Menu opened. Press Left Alt to toggle it.", 5, 1)
