 --[[
    7/28/2026
    Fallen.lua

    Authors:
        @oxyhax

    Dependencies:
        Targeting
        Library
        Util
        Visuals
        Draw

    TODO:
        Peek Assist
]]
task.wait(15);

if not LPH_OBFUSCATED then
	local DevApiKey = ""
	local ScriptId = ""
	local Key = ""

	LPH_ENCNUM = function(toEncrypt, ...)
		assert(type(toEncrypt) == "number" and #{...} == 0, "LPH_ENCNUM only accepts a single double or integer as an argument.")
		return toEncrypt
	end
	LPH_NUMENC = LPH_ENCNUM

	LPH_ENCSTR = function(toEncrypt, ...)
		assert(type(toEncrypt) == "string" and #{...} == 0, "LPH_ENCSTR only accepts a single string as an argument.")
		return toEncrypt
	end
	LPH_STRENC = LPH_ENCSTR

	LPH_ENCFUNC = function(toEncrypt, encKey, decKey, ...)
		assert(type(toEncrypt) == "function" and type(encKey) == "string" and #{...} == 0, "LPH_ENCFUNC accepts a function, constant string, and string variable as arguments.")
		return toEncrypt
	end
	LPH_FUNCENC = LPH_ENCFUNC

	LPH_JIT = function(f, ...)
		assert(type(f) == "function" and #{...} == 0, "LPH_JIT only accepts a single function as an argument.")
		return f
	end
	LPH_JIT_MAX = LPH_JIT

	LPH_NO_VIRTUALIZE = function(f, ...)
		assert(type(f) == "function" and #{...} == 0, "LPH_NO_VIRTUALIZE only accepts a single function as an argument.")
		return f
	end

	LPH_NO_UPVALUES = function(f, ...)
		assert(type(setfenv) == "function", "LPH_NO_UPVALUES can only be used on Lua versions with getfenv & setfenv")
		assert(type(f) == "function" and #{...} == 0, "LPH_NO_UPVALUES only accepts a single function as an argument.")
		return f
	end

	LPH_CRASH = function(...)
		assert(#{...} == 0, "LPH_CRASH does not accept any arguments.")
		error("LPH_CRASH called")
	end

	LP_BLACKLIST = function(s, ...)
		assert(#{...} == 0, "LP_BLACKLIST only accepts 1 argument.")
		assert(type(s) == "string", "LP_BLACKLIST requires 1 string argument.")
		error("LP_BLACKLIST called: " .. s)
	end

	LP_VMIFY = function(f, ...)
		assert(type(f) == "function" and #{...} == 0, "LP_VMIFY only accepts a single function as an argument.")
		return f
	end

	LP_INIT = function(f, ...)
		assert(type(f) == "function" and #{...} == 0, "LP_INIT only accepts a single function as an argument.")
		task.spawn(f)
	end

	LP_DISCORD = "unknown"
	LP_DISCORD_ID = 0
	LP_KEYNOTE = ""
	LP_EXECUTIONS = 1
	LP_SCRIPT_EXECUTIONS = 1
	LP_FINGERPRINT = gethwid and gethwid() or "unknown"
	LP_TIMELEFT = 0
	LP_PREMIUM = true
	LP_SCRIPT_NAME = "Development Stub"
	LP_SCRIPT_VERSION = 1
	LP_SESSION_ID = "unknown"
	LP_SESSION_COUNT = 1

	LP_SECURE_REQUEST = (http and http.request) or request

	-- LP_DASHBOARD = loadstring(game:HttpGet("https://sdk.luaprot.net/dashboard-library.lua"))()
	-- LP_DASHBOARD.ScriptId = ScriptId
	-- LP_DASHBOARD.Key = Key
	-- LP_DASHBOARD.DevApiKey = DevApiKey

	LP_SAVE_VALUE = function(key, value, overwrite)
		assert(type(key) == "string", "LP_SAVE_VALUE requires a string as first argument.")
		assert(type(value) ~= "string" and type(value) ~= "number" and type(value) ~= "boolean", "LP_SAVE_VALUE requires a string, number or boolean as second argument.")
	end

	LP_GET_VALUE = function(key)
		assert(type(key) == "string", "LP_GET_VALUE requires a string key.")
	end

	LP_DELETE_VALUE = function(key)
		assert(type(key) == "string", "LP_DELETE_VALUE requires a string key.")
	end
end

local NewRandom; do
    local Ok, New = pcall(function() return Random.new; end);
    if not (Ok and type(New) == 'function') and getrenv then
        Ok, New = pcall(function() return getrenv().Random.new; end);
    end;
    if Ok and type(New) == 'function' then NewRandom = New; end;
end;
local Random = math.random;

local Fallen = {};

do --// rconsole loading
   	rconsolecreate("Coincide V3");
    -- rconsoleprint([[
    --                            (
    --    )     (     )     (    (_)    (     (     )     (
    --   (_)   (_)   (_)   (_)   |~|   (_)   (_)   (_)   (_)
    --   |~|   |~|   |~|   |~|   |:|   |~|   |~|   |~|   |~|
    --   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|
    --   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|
    --   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|
    --   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|
    --   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|
    --   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|
    --   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|   |:|
    --   |:|   |:|   |:|   |:|  <+++>  |:|   |:|   |:|   |:|
    --  <+++> <+++> <+++> <+++>  }~{  <+++> <+++> <+++> <+++>
    --   }~{   }~{   }~{   }~{   {+}   }~{   }~{   }~{   }~{
    --   {+}   {+}   {+}   {+}   {+}   {+}   {+}   {+}   {+}
    --    {}    {}     {}   {}   {+}  {}    {}     {}    {}
    --    `{}   `{}    `{}   {}  {+} {}   {}`    {}`   {}`
    --        `{}   `{}   `{}  {}{+}{}  {}`   {}`   {}`
    --            `'{}{}{}{}{}{}{}{}+{}{}{}{}{}{}{}{}'`
    --                `{}{}{}{}__/_\__{}{}{}{}`
    --                         \/   \/
    --                         /\___/\
    --                         ~~\_/~~
    --                           {+}
    --                           {+}
    --                        __<+++>__
    --                    ___{}{}\O/{}{}___
    --                 __<+++++++++++++++++>__
    --                {}{}{}{}{}{/O\}{}{}{}{}{}
    --                `"""""""""""""""""""""""`

    --    ]])
end;

repeat task.wait() until game:IsLoaded();
do --// Environment
    do --// Bypass
        local players = game:GetService("Players")

        local Client = players.LocalPlayer

        local print = function(...)
            local output = ""
            for _, v in {...} do
                local t = typeof(v)
                local result

                if t == 'table' or t == 'userdata' then
                    local mt = getrawmetatable(v)
                    if mt and mt.__tostring then
                        result = '.__tostring ' .. t
                    end
                end

                if not result then
                    result = tostring(v)
                end

                if t == 'function' then
                    local name = debug.getinfo(v).name
                    if name and name ~= '' then
                        result = string.format('%s | (name: %s)', result, name)
                    end
                end

                output ..= result .. ' '
            end
            task.spawn(function()
                rconsoleprint(string.format('%s\n', output))
            end)
        end

        local warn = function(...)
            local output = ""
            for _, v in {...} do
                local t = typeof(v)
                local result

                if t == 'table' or t == 'userdata' then
                    local mt = getrawmetatable(v)
                    if mt and mt.__tostring then
                        result = '.__tostring ' .. t
                    end
                end

                if not result then
                    result = tostring(v)
                end

                if t == 'function' then
                    local name = debug.getinfo(v).name
                    if name and name ~= '' then
                        result = string.format('%s | (name: %s)', result, name)
                    end
                end

                output ..= result .. ' '
            end
            task.spawn(function()
                rconsolewarn(string.format('%s\n', output))
            end)
        end

        local success, err = pcall(function()
            local bypassed = false
            local checked = 0
            for _, tbl in getgc(true) do
                checked += 1

                if checked % 1000 == 0 then
                    task.wait()
                end

                if type(tbl) ~= "table" then
                    continue
                end

                if getrawmetatable(tbl) then
                    continue
                end

                local banIndex, bantable = false, false
                for _, value in tbl do
                    if type(value) == "number" and (typeof(value) == "number") then
                        banIndex = value
                    end
                    if rawequal(value, tbl) then
                        bantable = value
                    end
                end

                if banIndex and bantable then
                    print('found ban table', banIndex, bantable, rawlen(bantable))
                    setrawmetatable(bantable, {
                        __newindex = function(self, index, value)
                            -- print('newindex', index, value)
                            if type(value) == "table" and index == banIndex then
                                local whitelisted = false

                                local id1 = rawget(value, 1)
                                local id2 = rawget(value, 2)
                                local id4 = rawget(value, 4)

                                local len = rawlen(value)

                                if id1 then
                                    if type(id1) == "table" and len == 2 and rawlen(id1) == 1 and (not rawget(id1, "n")) then
                                        local inside_val = rawget(id1, 1)
                                        local outside_val = rawget(value, 2)

                                        if inside_val and outside_val and tonumber(inside_val) and tonumber(outside_val) then
                                            whitelisted = true
                                        end
                                    elseif type(id1) == "number" and rawequal(id1, 2) then
                                        if len == 1 then
                                            whitelisted = true
                                        elseif len == 4 and rawequal(id4, false) then
                                            whitelisted = true
                                        end
                                    elseif type(id1) == "string" and type(id2) == "number" and rawequal(id2, 7) then
                                        whitelisted = true
                                    end
                                end

                                if not whitelisted then
                                    warn("ban attempt:", value)
                                    for i, v in next, value do
                                        warn(i, v)
                                        if type(v) == "table" then
                                            for ii, vv in next, v do
                                                warn("  ", ii, vv)
                                            end
                                        end
                                    end
							-- Client:Kick("ban attempt")
                                    return
                                end

                                print("whitelisted:", value)
                                for i, v in next, value do
                                    print(i, v)
                                    if type(v) == "table" then
                                        for ii, vv in next, v do
                                            print("  ", ii, vv)
                                        end
                                    end
                                end
                            end

                            return rawset(self, index, value)
                        end,
                    })
                    bypassed = true
                end
            end

            if not bypassed then
                return Client:Kick("unable to load bypass")
            end

            -- Client:Kick("bypass loaded successfully")
        end)

        if not success then
            Client:Kick(err)
        end

        getgenv().bypassloaded = true


        -- Client:Kick()
        -- game:GetService('GuiService'):ClearError()
    end;

    do --// Globals
        Game = game;
        Enum = Enum;

        Tick = tick;

        FindFirstChild = Game.FindFirstChild;
        FindFirstChildWhichIsA = Game.FindFirstChildWhichIsA;
        FindFirstChildOfClass = Game.FindFirstChildOfClass;
        GetAttribute = Game.GetAttribute;
        SetAttribute = Game.SetAttribute;
        GetDescendants = Game.GetDescendants;
        GetChildren = Game.GetChildren;
        WaitForChild = Game.WaitForChild;
        GetService = Game.GetService;
        Destroy = Game.Destroy;
        Clone = Game.Clone;
        IsA = Game.IsA;
        IsDescendantOf = Game.IsDescendantOf;

        Request = request;
        HookFunction = hookfunction;
        RestoreFunction = restorefunction;
        HookMetaMethod = hookmetamethod;
        GetNamecallMethod = getnamecallmethod;
        CheckCaller = checkcaller;
        IsRBXActive = isrbxactive;
        NewCClosure = newcclosure;
        SetReadOnly = setreadonly;

        WorkspaceRaycast = Workspace.Raycast;
		Camera = Workspace.CurrentCamera;
        WorldToViewportPoint = Camera.WorldToViewportPoint;

        GetCustomAsset = getcustomasset;

        SetHiddenProperty = sethiddenproperty;
        SetThreadIdentity = setthreadidentity;

        IsFile = isfile;
        ListFiles = listfiles;
        ReadFile = readfile;
        WriteFile = writefile;
        LoadFile = loadfile;
        DelFile = delfile;

        IsFolder = isfolder;
        MakeFolder = makefolder;

        Decode = crypt.base64.decode;
        SetMetaTable = setmetatable;
        SetRawMetaTable = setrawmetatable;
        LoadString = loadstring;

        GetInfo = debug.getinfo;
        GetUpValue = debug.getupvalue;
        SetUpValue = debug.setupvalue;
        GetStack = debug.getstack;
        SetStack = debug.setstack;

        MouseMoveRel = mousemoverel;

        Date = os.date;
        Clock = os.clock;

        NewNumberSequence = NumberSequence.new;
        NewColorSequence = ColorSequence.new;
        NewNumberRange = NumberRange.new;
        NewRayParams = RaycastParams.new;

        NewNumberKeypoint = NumberSequenceKeypoint.new;
        NewColorSequenceKeypoint = ColorSequenceKeypoint.new;

        NewTweenInfo = TweenInfo.new;
        NewInstance = Instance.new;
        NewDrawing = Drawing.new;
        NewVector3 = Vector3.new;
        NewVector2 = Vector2.new;
        NewCFrame = CFrame.new;

        NewUDim2 = UDim2.new;

        NewUDim = UDim.new;
        NewRGB = Color3.fromRGB;
        NewColor3 = Color3.new;
        NewFont = Font.new;
        NewRect = Rect.new;

        Angles = CFrame.Angles;

        ToHSV = NewRGB().ToHSV;
        ToHex = NewRGB().ToHex;

        FromHSV = Color3.fromHSV;
        FromHex = Color3.fromHex;

        EmptyVector3 = NewVector3(0, 0, 0);
        UpVector3_3 = NewVector3(0, 3, 0);
        DownVector3_3_2 = NewVector3(0, 3.2, 0);
        EmptyVector2 = NewVector2(0, 0);
        CenterVector2 = NewVector2(0.5, 0.5);
        EmptyCFrame = NewCFrame();

        EmptyUDim2 = NewUDim2(0, 0, 0, 0);
        TextLineUDim2 = NewUDim2(0, 0, 0, 11);
        EmptyUDim = NewUDim(0, 0);
        -- EmptyFunction = function() end;

        PointToObjectSpace = EmptyCFrame.PointToObjectSpace;
        Dot = EmptyVector3.Dot;

        Format = string.format;
        Lower = string.lower;
        Split = string.split;
        Match = string.match;
        GSub = string.gsub;
        Sub = string.sub;
        StringFind = string.find;

        Cancel = task.cancel;
        Spawn = task.spawn;
        Delay = task.delay;
        Wait = task.wait;

        Remove = table.remove;
        Unpack = table.unpack;
        Concat = table.concat;
        Clear = table.clear;
        Sort = table.sort;
        Find = table.find;
        Insert = table.insert;

        Type = type;
        RawGet = rawget;
        ToString = tostring;
        ToNumber = tonumber;

        Round = math.round;
        Clamp = math.clamp;
        Atan2 = math.atan2;
        Deg = math.deg;
        Ceil = math.ceil;
        Acos = math.acos;
        Sin = math.sin;
        Cos = math.cos;
        Abs = math.abs;
        Tan = math.tan;
        Rad = math.rad;
        Sqrt = math.sqrt;
        Pi = math.pi;

        Floor = math.floor;
        Min = math.min;
        Max = math.max;

        Infinite = 1 / 0;
        ToRad = Pi / 180;

        TwoPi = Pi * 2;
    end;
    do --// Services & Local
        Cache = {};
        SetMetaTable(Cache, {
            __index = function(self, Service)
                local svc = GetService(game, Service);
                svc = cloneref(svc);
                rawset(self, Service, svc);
                return svc;
            end;
        });
        Client = Cache.Players.LocalPlayer;
        Camera = Cache.Workspace.CurrentCamera;
        Mouse = Client:GetMouse();
    end;
    do --// Game
        Modules            = Cache.ReplicatedStorage:FindFirstChild('Modules');
        RaycastUtil        = Modules and require(Modules.RaycastUtil);
        ToolInfo           = Modules and require(Modules.ToolInfo);
        BenchInfo          = Modules and require(Modules.BenchInfo);
        WeldModule         = Modules and require(Modules.WeldModule)
        ToolInfoCopy       = {};
        BenchInfoCopy      = {};
        Items              = Modules and require(Modules.Items);
        Settings           = Modules and require(Modules.SettingsModule);
        Sound              = Modules and require(Modules.SoundModule);
        VFX                = Modules and require(Modules.VFXModule);
        Nodes              = Cache.Workspace:FindFirstChild('Nodes')
        Trees              = Cache.Workspace:FindFirstChild('Trees')
        Drops              = Cache.Workspace:FindFirstChild('Drops')
        Animals            = Cache.Workspace:FindFirstChild("Animals")
        Bases              = Cache.Workspace:FindFirstChild('Bases')
        Plants             = Cache.Workspace:FindFirstChild('Plants')
        SpawnAreas         = Cache.Workspace:FindFirstChild('SpawnAreas')
        Monuments          = Cache.Workspace:FindFirstChild('Monuments')
        Arenas             = Cache.Workspace:FindFirstChild('Arenas')
        RayParts           = Cache.Workspace:FindFirstChild('RayParts')
        WorldVFX           = Cache.Workspace:FindFirstChild("VFX");
        VMs                = Cache.Workspace:FindFirstChild('VFX'):FindFirstChild('VMs');
        GameVFX            = WorldVFX and WorldVFX:FindFirstChild("Fallen");
        CombatServerRemote = Cache.ReplicatedStorage:FindFirstChild("CombatServerRemote");
        if not GameVFX then
            GameVFX = Instance.new("Folder");
            GameVFX.Name = "Fallen";
            GameVFX.Parent = WorldVFX or Cache.Workspace;
        end;
    end;
end;
task.wait(40);

do --// Modules
    local BaseUrl = 'https://raw.githubusercontent.com/vornecc-pixel/NHAC-V2---SOURCE-CODE-SKID/refs/heads/arena/84e134e2-nhac-v2-source-code-skid/Libraries/';
    local function __(ModuleName)
        local Success, Body = pcall(function()
            return game:HttpGet(BaseUrl .. ModuleName .. '.lua');
        end);
        if not Success or type(Body) ~= 'string' or Body == '' then
            error('Failed to fetch module: ' .. ModuleName);
        end;
        local Chunk, CompileError = LoadString(Body);
        assert(Chunk, 'Failed to compile module ' .. ModuleName .. ': ' .. tostring(CompileError));
        return Chunk();
    end;
    Utils        = __('Util');
    Targeting    = __('Targeting');
    Visuals      = __('Visuals');
    Uid          = __('UidBackend');
    Library      = __('Library');
    Draw         = __('Draw');
    if Library and Draw and Draw.Fonts and Draw.Fonts.SmallestPixel then
        Library.Fonts = Library.Fonts or {};
        Library.Fonts.title = Draw.Fonts.SmallestPixel;
    end;
    Flags        = Library.Flags;
    if Library then
        Library.LuaApi = Library.LuaApi or {};
        Library.LuaApi.Targeting = Targeting;
    end;

    do --// Hooks
        Hooks = {};
        Hooks.Cache = {};
        Hooks.__index = Hooks;
        Hooks.Create = LPH_NO_VIRTUALIZE(function(self, ...)
            local Arguments = { ... };
            local Function, NewFunction;
            if type(Arguments[1]) == 'table' then
                Function = Arguments[1][Arguments[2]];
                NewFunction = Arguments[3];
            else
                Function = Arguments[1];
                NewFunction = Arguments[2];
            end;
            if not Function or not NewFunction then return end;
            local Hook = SetRawMetaTable({
                Hooked = false;
                Original = Function;
                Replaced = NewFunction;
                Parent = Arguments[1];
                FunctionName = Arguments[2];
            }, Hooks);
            self.Cache[Function] = Hook;
            return Hook;
        end);
        Hooks.Hook = LPH_NO_VIRTUALIZE(function(self)
            if self.Hooked then return end;
            local og = self.Original;
            local old;
            if type(self.FunctionName) == 'string' then
                old = self.Original;
                local Parent = self.Parent;
                Parent[self.FunctionName] = function(...)
                    return self.Replaced(old, ...);
                end;
                self.OverWriten = true;
            else
                old = HookFunction(og, function(...)
                    return self.Replaced(old, ...);
                end);
                self.Hooked = true;
            end;
            self.Old = old;
            return old;
        end);
        Hooks.Unhook = LPH_NO_VIRTUALIZE(function(self)
            if not self.Hooked and not self.OverWriten then return end;
            if self.OverWriten then
                self.Parent[self.FunctionName] = self.Original;
                self.OverWriten = false;
            else
                RestoreFunction(self.Original);
            end;
            self.Hooked = false;
            self.OverWriten = false;
        end);
    end;
end;
rconsoleprint("Libraries loaded\n");
do --// Fallen
    Fallen.__index = Fallen;
    Fallen.Moderators = {};
    Fallen.LastPredictionSpot = nil;
    Fallen.CrosshairRotation = 0;
    Fallen.Modifications = {};
    Fallen.DesyncParts = {};
    Fallen.DesyncedPositions = {};
    Fallen.StackFuncs = {};
    Fallen.DesyncResolverState = {
        State = {};
        Resolved = {};
    };
    Fallen.WallbangOrigin = function()
        return (Targeting and Targeting.OriginIsWallbang) and true or false;
    end;
    Fallen.ThirdPersonActive = function()
        return Flags['ThirdPerson'] == true;
    end;
    Fallen.UpdateHitbox = function()
        local Thick = Flags['ThickBullet'];
        local Resolver = Flags['UndergroundResolver'];
        local ThickVec = Thick and Vector3.new(Flags['BulletSize'], Flags['BulletSize'], Flags['BulletSize']) or nil;
        local UGSize = tonumber(Flags['UndergroundHitboxSize']) or 6;
        local UGVec = Vector3.new(UGSize, UGSize, UGSize);
        local DefaultVec = Vector3.new(1.1978397369384766, 1.2024002075195312, 1.1979007720947266);
        for _, v in pairs(Cache.Players:GetPlayers()) do
            if v ~= Client then
                local Char = v.Character;
                local head = Char and Char:FindFirstChild("Head");
                if head and Char:FindFirstChildOfClass("Humanoid") then
                    if Resolver and Fallen.IsUnderground and Fallen.IsUnderground(Char) then
                        head.Size = UGVec
                        head.Transparency = 0.99
                        head.CanCollide = false
                        head.CanQuery = true
                        pcall(function() head.CollisionGroup = "PlayersTop" end)
                    elseif Thick then
                        head.Size = ThickVec
                        head.Transparency = 0.99
                        head.CanCollide = false
                        head.CanQuery = true
                    else
                        head.Size = DefaultVec
                        head.Transparency = 0
                        head.CanCollide = true
                        head.CanQuery = true
                    end;
                end;
            end;
        end;
    end;
    Fallen.MakeCrosshair = function(self, Parent, ZIndex)
        local Container = NewInstance('Frame');
        Container.Name = 'crosshair';
        Container.AnchorPoint = NewVector2(0.5, 0.5);
        Container.Position = NewUDim2(0.5, 0, 0.5, 0);
        Container.Size = NewUDim2(0, 0, 0, 0);
        Container.BackgroundTransparency = 1;
        if ZIndex then Container.ZIndex = ZIndex; end;
        Container.Parent = Parent;
        local Objects, Gradients, Strokes = {}, {}, {};
        for Index = 1, 4 do
            local Line = NewInstance('Frame');
            Line.AnchorPoint = NewVector2(0.5, 0.5);
            Line.BackgroundColor3 = NewColor3(1, 1, 1);
            Line.BorderSizePixel = 0;
            Line.Size = NewUDim2(0, 1, 0, 20);
            Line.Position = NewUDim2(0.5, 0, 0.5, 0);
            if ZIndex then Line.ZIndex = ZIndex; end;
            Line.Parent = Container;
            local Stroke = NewInstance('UIStroke');
            Stroke.Color = NewColor3(0, 0, 0);
            Stroke.Thickness = 1;
            Stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
            Stroke.Parent = Line;
            local Gradient = NewInstance('UIGradient');
            Gradient.Rotation = 0;
            Gradient.Parent = Line;
            Objects[Index] = Line;
            Gradients[Index] = Gradient;
            Strokes[Index] = Stroke;
        end;
        return { Container = Container; Objects = Objects; Gradients = Gradients; Strokes = Strokes };
    end;
    Fallen.StupidCrosshair = function(self, Set, Position, Scale, Spin, Opts)
        if not Set then return; end;
        Scale = Scale or 1;
        Opts = Opts or false;
        local Objects = Set.Objects;
        local Length = ((Opts and Opts.Length) or ToNumber(Flags['CrosshairLength']) or 19) * Scale;
        local Width = ((Opts and Opts.Width) or ToNumber(Flags['CrosshairWidth']) or 3) * Scale;
        local Gap = ((Opts and Opts.Gap) or ToNumber(Flags['CrosshairGap']) or 20) * Scale;
        local Sides = (Opts and Opts.Sides) or ToNumber(Flags['CrosshairSides']) or 4;
        local T1 = (Opts and Opts.T1) or ToNumber(Flags['CrosshairTransparency1']) or 0;
        local T2 = (Opts and Opts.T2) or ToNumber(Flags['CrosshairTransparency2']) or 0;
        local Fade = (Opts and Opts.Fade) or 1;
        local Color, Alpha;
        if Opts and Opts.Color then
            Color = Opts.Color;
            Alpha = Opts.Alpha or 0;
        else
            local Entry = Flags['CrosshairColor'];
            if type(Entry) == 'table' then
                Color = Entry.Color or NewColor3(1, 1, 1);
                Alpha = ToNumber(Entry.Transparency) or 0;
            elseif typeof(Entry) == 'Color3' then
                Color, Alpha = Entry, 0;
            else
                Color, Alpha = NewColor3(1, 1, 1), 0;
            end;
        end;
        local FA = 1 - Fade * (1 - Alpha);
        local FT1 = 1 - Fade * (1 - T1);
        local FT2 = 1 - Fade * (1 - T2);
        for Index = 1, 4 do
            local Object = Objects[Index];
            if Index <= Sides then
                local Angle = Rad(-90 + ((Index - 1) * (360 / Sides)));
                local Direction = NewVector2(Cos(Angle), Sin(Angle));
                local Offset = Direction * (Gap + (Length / 2));
                Object.Visible = true;
                Object.Size = NewUDim2(0, Length, 0, Width);
                Object.Position = NewUDim2(0.5, Offset.X, 0.5, Offset.Y);
                Object.Rotation = Deg(Angle);
                Object.AnchorPoint = NewVector2(0.5, 0.5);
                Object.BackgroundColor3 = Color;
                Object.BackgroundTransparency = FA;
                local Stroke = Set.Strokes[Index];
                if Stroke then Stroke.Transparency = FA; end;
                local Gradient = Set.Gradients[Index];
                if Gradient then
                    Gradient.Transparency = NewNumberSequence({
                        NewNumberKeypoint(0, FT2),
                        NewNumberKeypoint(1, FT1),
                    });
                end;
            else
                Object.Visible = false;
            end;
        end;
        Set.Container.Rotation = (Opts and Opts.Spin) or (Flags['RotateCrosshair'] and Spin) or 0;
        if Position then
            Set.Container.Position = Position;
        end;
    end;
    Fallen.WeaponTextureMap = function(self)
        local M = Fallen.TextureMap;
        if M then return M; end;
        M = {};
        local VMs = Cache.ReplicatedStorage:FindFirstChild('VMs');
        if VMs then
            for _, Weapon in next, VMs:GetChildren() do
                for _, Skin in next, Weapon:GetChildren() do
                    local Folder = Skin:FindFirstChild('Weapon');
                    if Folder then
                        for _, Part in next, Folder:GetDescendants() do
                            local Id;
                            if Part:IsA('MeshPart') and Part.TextureID ~= '' then Id = Part.TextureID;
                            elseif (Part:IsA('Decal') or Part:IsA('Texture')) and Part.Texture ~= '' then Id = Part.Texture; end;
                            if Id then M[Id] = Weapon.Name; end;
                        end;
                    end;
                end;
            end;
        end;
        Fallen.TextureMap = M;
        return M;
    end;
    Fallen.MatchWeapon = function(self, Root)
        if not Root then return nil; end;
        local M = Fallen:WeaponTextureMap();
        local Counts, Best, High = {};
        for _, Part in next, Root:GetDescendants() do
            local Id;
            if Part:IsA('MeshPart') and Part.TextureID ~= '' then Id = Part.TextureID;
            elseif (Part:IsA('Decal') or Part:IsA('Texture')) and Part.Texture ~= '' then Id = Part.Texture; end;
            local Name = Id and M[Id];
            if Name then
                Counts[Name] = (Counts[Name] or 0) + 1;
                if not High or Counts[Name] > High then Best, High = Name, Counts[Name]; end;
            end;
        end;
        return Best;
    end;

    do --// Modifications
        local Modifications = Fallen.Modifications;

        for Name, Cfg in next, (ToolInfo or {}) do
            if type(Cfg) == 'table' then
                local Store = {};
                pcall(function()
                    if Cfg.Recoil and Cfg.Recoil.VM then
                        Store.VMStart = Cfg.Recoil.VM.StartTime;
                        Store.VMEnd = Cfg.Recoil.VM.EndTime;
                    end;
                    if Cfg.Recoil and Cfg.Recoil.Camera then
                        Store.RecoilStart = Cfg.Recoil.Camera.RecoilStart;
                        Store.RecoilFinish = Cfg.Recoil.Camera.RecoilFinish;
                        if Cfg.Recoil.Camera.Shake then
                            Store.ShakeX = Cfg.Recoil.Camera.Shake.X;
                            Store.ShakeY = Cfg.Recoil.Camera.Shake.Y;
                        end;
                    end;
                    if Cfg.Spread then
                        Store.Spread = {};
                        for _, Cat in next, { 'Aiming', 'Shooting', 'Hip' } do
                            local Src = Cfg.Spread[Cat];
                            if type(Src) == 'table' then
                                Store.Spread[Cat] = { Idle = Src.Idle, ShootingExtra = Src.ShootingExtra, Moving = Src.Moving, Hide = Src.Hide };
                            end;
                        end;
                    end;
                    if Cfg.Shake then
                        Store.Shake = {
                            Strength = Cfg.Shake.Strength,
                            Speed = Cfg.Shake.Speed,
                            Angles = Cfg.Shake.Angles,
                            SnapBack = Cfg.Shake.SnapBack,
                            DelayTime = Cfg.Shake.DelayTime,
                        };
                    end;
                    if Cfg.Bullet then
                        Store.Speed = Cfg.Bullet.Speed;
                        Store.Gravity = Cfg.Bullet.Gravity;
                    end;
                    if type(Cfg.ThrowInfo) == 'table' then
                        Store.ThrowAnimSpeed = Cfg.ThrowInfo.AnimSpeed or 1;
                    end;
                    do
                        local TI = (type(Cfg.ThrowInfo) == 'table' and Cfg.ThrowInfo) or (type(Cfg.Weapon) == 'table' and type(Cfg.Weapon.ThrowInfo) == 'table' and Cfg.Weapon.ThrowInfo);
                        if TI and TI.GravityMult ~= nil then Store.ThrowGravityMult = TI.GravityMult; end;
                    end;
                    if Cfg.Weapon then
                        if Cfg.Weapon.IsBow ~= nil then Store.IsBow = Cfg.Weapon.IsBow; end;
                        if Cfg.Weapon.Sway ~= nil then Store.Sway = Cfg.Weapon.Sway; end;
                        if Cfg.Weapon.SwayMultiplier ~= nil then Store.SwayMult = Cfg.Weapon.SwayMultiplier; end;
                        if Cfg.Weapon.RPM ~= nil then Store.RPM = Cfg.Weapon.RPM; end;
                        if Cfg.Weapon.EquipAnimSpeed ~= nil then Store.EquipSpeed = Cfg.Weapon.EquipAnimSpeed; end;
                        if Cfg.Weapon.Auto ~= nil then Store.Auto = Cfg.Weapon.Auto; end;
                        if Cfg.Weapon.Burst ~= nil then Store.Burst = Cfg.Weapon.Burst; end;
                        if Cfg.Weapon.BurstRPM ~= nil then Store.BurstRPM = Cfg.Weapon.BurstRPM; end;
                        if Cfg.Weapon.Cooldown ~= nil then Store.Cooldown = Cfg.Weapon.Cooldown; end;
                        if Cfg.Weapon.SwingAnimSpeed ~= nil then Store.SwingAnimSpeed = Cfg.Weapon.SwingAnimSpeed; end;
                        if Cfg.Weapon.BoltAnimSpeed ~= nil then Store.BoltAnimSpeed = Cfg.Weapon.BoltAnimSpeed; end;
                        if Cfg.Weapon.Range ~= nil then Store.Range = Cfg.Weapon.Range; end;
                        if Cfg.Weapon.RangeMult ~= nil then Store.RangeMult = Cfg.Weapon.RangeMult; end;
                        if type(Cfg.Weapon.AimDownSpeed) == 'table' then
                            Store.AimIn = Cfg.Weapon.AimDownSpeed.In;
                            Store.AimOut = Cfg.Weapon.AimDownSpeed.Out;
                        end;
                        if Cfg.Weapon.Spread ~= nil then Store.WeaponSpread = Cfg.Weapon.Spread; end;
                        if Cfg.Weapon.HipSpread ~= nil then Store.WeaponHipSpread = Cfg.Weapon.HipSpread; end;
                        if Cfg.Weapon.AimSpread ~= nil then Store.WeaponAimSpread = Cfg.Weapon.AimSpread; end;
                    end;
                    if type(Cfg.Melee) == 'table' and Cfg.Melee.MaxRange ~= nil then
                        Store.MeleeRange = Cfg.Melee.MaxRange;
                    end;
                end);
                ToolInfoCopy[Name] = Store;
            end;
        end;

        function Modifications:ApplyVMRecoil(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and Cfg.Recoil and Cfg.Recoil.VM then
                        local Store = ToolInfoCopy[Name];
                        if Value then
                            Cfg.Recoil.VM.StartTime = 0;
                            Cfg.Recoil.VM.EndTime = 0;
                        elseif Store then
                            Cfg.Recoil.VM.StartTime = Store.VMStart;
                            Cfg.Recoil.VM.EndTime = Store.VMEnd;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyInstantBullet(Value)
        end;

        function Modifications:ApplyBowPullback(Value)
            local Cfg = ToolInfo and ToolInfo['Wooden Bow'];
            local Store = ToolInfoCopy['Wooden Bow'];
            if Cfg and Cfg.Weapon and Store and Store.IsBow ~= nil then
                if Value then
                    Cfg.Weapon.IsBow = false;
                else
                    Cfg.Weapon.IsBow = Store.IsBow;
                end;
            end;
        end;

        local OldSlow = {};
        function Modifications:ApplyGunSlow(Value)
            if Value then
                if type(getgc) == 'function' then
                    for _, Tbl in next, getgc(true) do
                        if type(Tbl) == 'table' and rawget(Tbl, 'SReduction') ~= nil then
                            if OldSlow[Tbl] == nil then OldSlow[Tbl] = Tbl.SReduction; end;
                            Tbl.SReduction = 1;
                        end;
                    end;
                end;
            else
                for Tbl, Old in next, OldSlow do
                    if type(Tbl) == 'table' then pcall(function() Tbl.SReduction = Old; end); end;
                end;
                table.clear(OldSlow);
            end;
        end;

        function Modifications:ApplyRecoil(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and Cfg.Recoil and Cfg.Recoil.Camera then
                        local Store = ToolInfoCopy[Name];
                        local Camera = Cfg.Recoil.Camera;
                        if Value and Store and Store.RecoilStart then
                            if Camera.Shake then
                                Camera.Shake.X = { 0, 0 };
                                Camera.Shake.Y = { 0, 0 };
                            end;
                            Camera.RecoilStart = function(_)
                                local A, B = Store.RecoilStart(_);
                                local Scale = (ToNumber(Flags['RecoilValue']) or 100) / 100;
                                return A * Scale, B * Scale;
                            end;
                            Camera.RecoilFinish = function(_)
                                local A, B = Store.RecoilFinish(_);
                                local Scale = (ToNumber(Flags['RecoilValue']) or 100) / 100;
                                return A * Scale, B * Scale;
                            end;
                        elseif Store then
                            if Camera.Shake and Store.ShakeX then
                                Camera.Shake.X = Store.ShakeX;
                                Camera.Shake.Y = Store.ShakeY;
                            end;
                            if Store.RecoilStart then
                                Camera.RecoilStart = Store.RecoilStart;
                                Camera.RecoilFinish = Store.RecoilFinish;
                            end;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplySpread(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.Weapon) == 'table' then
                        local Store = ToolInfoCopy[Name];
                        if not Store then return; end;
                        if Cfg.Weapon.Spread ~= nil and Store.WeaponSpread ~= nil then
                            Cfg.Weapon.Spread = Value and 0 or Store.WeaponSpread;
                        end;
                        if Cfg.Weapon.HipSpread ~= nil and Store.WeaponHipSpread ~= nil then
                            Cfg.Weapon.HipSpread = Value and 0 or Store.WeaponHipSpread;
                        end;
                        if Cfg.Weapon.AimSpread ~= nil and Store.WeaponAimSpread ~= nil then
                            Cfg.Weapon.AimSpread = Value and 0 or Store.WeaponAimSpread;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyShake(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.Shake) == 'table' then
                        local Old = ToolInfoCopy[Name] and ToolInfoCopy[Name].Shake;
                        if Value then
                            Cfg.Shake.Strength = Vector3.zero;
                            Cfg.Shake.Speed = 0;
                            Cfg.Shake.Angles = { 0, 0 };
                            Cfg.Shake.SnapBack = true;
                            Cfg.Shake.DelayTime = 0;
                        elseif Old then
                            Cfg.Shake.Strength = Old.Strength;
                            Cfg.Shake.Speed = Old.Speed;
                            Cfg.Shake.Angles = Old.Angles;
                            Cfg.Shake.SnapBack = Old.SnapBack;
                            Cfg.Shake.DelayTime = Old.DelayTime;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplySway(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.Weapon) == 'table' then
                        local Store = ToolInfoCopy[Name];
                        if Store then
                            if Store.Sway ~= nil then
                                Cfg.Weapon.Sway = Value and 0 or Store.Sway;
                            end;
                            if Store.SwayMult ~= nil then
                                Cfg.Weapon.SwayMultiplier = Value and 0 or Store.SwayMult;
                            end;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyRPM(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.Weapon) == 'table' and Cfg.Weapon.RPM ~= nil then
                        local Store = ToolInfoCopy[Name];
                        if Store and Store.RPM then
                            Cfg.Weapon.RPM = Value and (Store.RPM * (ToNumber(Flags['RPMMult']) or 1)) or Store.RPM;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyEquip(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.Weapon) == 'table' and Cfg.Weapon.EquipAnimSpeed ~= nil then
                        local Store = ToolInfoCopy[Name];
                        if Store and Store.EquipSpeed ~= nil then
                            Cfg.Weapon.EquipAnimSpeed = Value and 6 or Store.EquipSpeed;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyAuto(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.Weapon) == 'table' and Cfg.Weapon.RPM ~= nil then
                        local Store = ToolInfoCopy[Name];
                        if Store and Store.Auto ~= nil then
                            Cfg.Weapon.Auto = Value and true or Store.Auto;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyDoubleTap(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.Weapon) == 'table' then
                        local Store = ToolInfoCopy[Name];
                        if Store then
                            if Store.Burst ~= nil then
                                Cfg.Weapon.Burst = (Value and Name ~= 'Wooden Bow') and 2 or Store.Burst;
                            end;
                            if Store.BurstRPM ~= nil then
                                Cfg.Weapon.BurstRPM = (Value and Name ~= 'Wooden Bow') and 10000 or Store.BurstRPM;
                            end;
                        end;
                    end;
                end);
            end;
        end;

        local MELEE_SPEEDS = { --// thank you claude ai.
            ['Stone Hatchet'] = 1.65, ['Iron Shard Hatchet'] = 1.3, ['Steel Axe'] = 1.3, ['Chainsaw'] = 1.6,
            ['Stone Pickaxe'] = 1.65, ['Iron Shard Pickaxe'] = 1.3, ['Bone Tool'] = 1.3, ['Candy Cane'] = 1.3,
            ['Carrot Blade'] = 1.3, ['Steel Pickaxe'] = 1.3, ['Mining Drill'] = 1.6, ['Wooden Spear'] = 1.3,
            ['Stone Spear'] = 1.3, ['Halloween Scythe'] = 1.3, ['Boulder'] = 1.34, ['Steel Shovel'] = 1.3,
            ['Salvaged Shovel'] = 1.3, ['ez shovel'] = 1.3, ['Saw Bat'] = 1.3, ['Machete'] = 1.3, ['Hammer'] = 1.3,
        };
        function Modifications:ApplyFastHit(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    local cap = MELEE_SPEEDS[Name];
                    if cap and type(Cfg) == 'table' and type(Cfg.Weapon) == 'table' and Cfg.Weapon.Cooldown ~= nil then
                        local Store = ToolInfoCopy[Name];
                        if Store and Store.Cooldown ~= nil then
                            Cfg.Weapon.Cooldown = Value and (Store.Cooldown / cap) or Store.Cooldown;
                            if Store.SwingAnimSpeed ~= nil then
                                Cfg.Weapon.SwingAnimSpeed = Value and (Store.SwingAnimSpeed * cap) or Store.SwingAnimSpeed;
                            end;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyRechamber(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.Weapon) == 'table' and Cfg.Weapon.BoltAnimSpeed ~= nil then
                        local Store = ToolInfoCopy[Name];
                        if Store and Store.BoltAnimSpeed ~= nil then
                            Cfg.Weapon.BoltAnimSpeed = Value and 25 or Store.BoltAnimSpeed;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyInstantThrow(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.ThrowInfo) == 'table' then
                        local Store = ToolInfoCopy[Name];
                        if Store and Store.ThrowAnimSpeed ~= nil then
                            Cfg.ThrowInfo.AnimSpeed = Value and 50 or Store.ThrowAnimSpeed;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyThrowMods(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    local TI = (type(Cfg.ThrowInfo) == 'table' and Cfg.ThrowInfo) or (type(Cfg.Weapon) == 'table' and type(Cfg.Weapon.ThrowInfo) == 'table' and Cfg.Weapon.ThrowInfo);
                    if TI and TI.GravityMult ~= nil then
                        local Store = ToolInfoCopy[Name];
                        if Store and Store.ThrowGravityMult ~= nil then
                            TI.GravityMult = Value and 0 or Store.ThrowGravityMult;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyExtendRange(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.Melee) == 'table' and Cfg.Melee.MaxRange ~= nil then
                        local Store = ToolInfoCopy[Name];
                        if Store and Store.MeleeRange ~= nil then
                            Cfg.Melee.MaxRange = Value and 10 or Store.MeleeRange;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyExtendMaxRange(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.Weapon) == 'table' then
                        local Store = ToolInfoCopy[Name];
                        if Store then
                            if Store.Range ~= nil then
                                Cfg.Weapon.Range = Value and (Store.Range * 10) or Store.Range;
                            end;
                            if Store.RangeMult ~= nil then
                                Cfg.Weapon.RangeMult = Value and (Store.RangeMult * 10) or Store.RangeMult;
                            end;
                        end;
                    end;
                end);
            end;
        end;

        function Modifications:ApplyAim(Value)
            for Name, Cfg in next, (ToolInfo or {}) do
                pcall(function()
                    if type(Cfg) == 'table' and type(Cfg.Weapon) == 'table' and type(Cfg.Weapon.AimDownSpeed) == 'table' then
                        local Store = ToolInfoCopy[Name];
                        if Store and Store.AimIn ~= nil then
                            Cfg.Weapon.AimDownSpeed.In = Value and 0 or Store.AimIn;
                            Cfg.Weapon.AimDownSpeed.Out = Value and 0 or Store.AimOut;
                        end;
                    end;
                end);
            end;
        end;
    end;
end;
rconsoleprint("Game functions loaded\n");
do --// Camera
    local UserInputService = Cache.UserInputService;

    local GameplaySettings;
    do
        local Players = Cache.ReplicatedStorage and Cache.ReplicatedStorage:FindFirstChild('Players');
        local PlayerData = Players and Players:FindFirstChild(Client.Name);
        local SettingsFolder = PlayerData and PlayerData:FindFirstChild('Settings');
        GameplaySettings = SettingsFolder and SettingsFolder:FindFirstChild('GameplaySettings');
    end;
    local function DefaultFOV()
        return (GameplaySettings and GameplaySettings:GetAttribute('DefaultFOV')) or 70;
    end;

    function CurrentVM()
        local VFX = Cache.Workspace:FindFirstChild('VFX');
        local Folder = VFX and VFX:FindFirstChild('VMs');
        return Folder and Folder:GetChildren()[1];
    end;

    Fallen.ModdedFOV = (Camera and Camera.FieldOfView) or DefaultFOV();

    Fallen.UpdateFOV = LPH_NO_VIRTUALIZE(function()
        local Target;
        if Flags['Zoom'] then
            Target = ToNumber(Flags['ZoomValue']) or 30;
        elseif Flags['CustomFOV'] then
            Target = ToNumber(Flags['FOVValue']) or 70;
        else
            Target = DefaultFOV();
        end;
        local Current = Fallen.ModdedFOV or Target;
        local ZoomSpeed = ToNumber(Flags['ZoomSpeed']);
        local Speed = (Flags['Zoom'] and ZoomSpeed and ZoomSpeed > 0) and ZoomSpeed or 0.15;
        local NV = Current + (Target - Current) * Speed;
        if math.abs(Target - NV) < 0.1 then NV = Target; end;
        Fallen.ModdedFOV = NV;
    end);

    Fallen.UpdateRatio = LPH_NO_VIRTUALIZE(function(Cam)
        if not Flags['AspectRatio'] then return; end;
        local Viewport = Cam.ViewportSize;
        if Viewport.X <= 0 or Viewport.Y <= 0 then return; end;
        local Width = (ToNumber(Flags['AspectRatioWidth']) or Viewport.X) / Viewport.X;
        local Height = (ToNumber(Flags['AspectRatioHeight']) or Viewport.Y) / Viewport.Y;
        if Width <= 0 or Height <= 0 then return; end;
        if math.abs(Width - 1) < 0.001 and math.abs(Height - 1) < 0.001 then return; end;
        Cam.CFrame = Cam.CFrame * NewCFrame(
            (1 - Width) * 0.5, 0, 0,
            Width, 0, 0,
            0, Height, 0,
            0, 0, 1
        );
    end);

    Fallen.HideViewmodel = LPH_NO_VIRTUALIZE(function(Viewmodel, Hidden)
        if not (Viewmodel and Viewmodel:IsA('Model')) then return; end;
        for _, Part in next, Viewmodel:GetDescendants() do
            if Part:IsA('Part') or Part:IsA('MeshPart') then
                if Hidden then
                    if Part.Transparency ~= 1 then
                        Part:SetAttribute('OriginalTransparency', Part.Transparency);
                    end;
                    Part.Transparency = 1;
                else
                    local Orig = Part:GetAttribute('OriginalTransparency');
                    if Orig ~= nil then Part.Transparency = Orig; end;
                end;
            end;
        end;
    end);

    Fallen.Origin = function()
        if Fallen.DebugCameraActive then
            if Fallen.FreecamOrigin then return Fallen.FreecamOrigin.Position; end;
            local Char = Client.Character;
            local Head = Char and (Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart'));
            if Head then return Head.Position; end;
        end;
        return nil;
    end;

    local DebugOrigin, DebugType, DebugSubject, DebugRoot;
    local LastThirdPerson, LastHideVM = false, false;
    local TPParts, TPPartsChar, TPPartsNext = {}, nil, 0;
    local TPZoomMin, TPZoomMax;

    Cache.RunService:BindToRenderStep('fovshit', Enum.RenderPriority.Camera.Value + 1, LPH_NO_VIRTUALIZE(function(DeltaTime)
        local NeedFOV = Flags['Zoom'] or Flags['CustomFOV'] or (Fallen.ModdedFOV and math.abs(Fallen.ModdedFOV - DefaultFOV()) > 0.5);
        local IsThirdPerson = Fallen.ThirdPersonActive();
        local DebugBind = Flags['DebugCameraBind'];
        local DebugEnabled = Flags['DebugCamera'] == true and DebugBind and (type(DebugBind) ~= 'table' or DebugBind.Toggled == true);
        local HideVM = IsThirdPerson and Flags['HideViewmodel'] == true;
        local TPChanged = IsThirdPerson ~= LastThirdPerson or HideVM ~= LastHideVM;

        local NeedRatio = Flags['AspectRatio'] == true;

        if not (NeedFOV or IsThirdPerson or DebugEnabled or DebugOrigin or TPChanged or NeedRatio) then
            return;
        end;

        local Cam = Cache.Workspace.CurrentCamera or Camera;
        if not Cam then return; end;

        if NeedFOV then
            Fallen.UpdateFOV();
            if Cam.FieldOfView ~= Fallen.ModdedFOV then
                Cam.FieldOfView = Fallen.ModdedFOV;
            end;
        end;

        if NeedRatio then
            Fallen.UpdateRatio(Cam);
        end;

        if TPChanged then
            LastThirdPerson = IsThirdPerson;
            LastHideVM = HideVM;
            local Viewmodel = CurrentVM();
            if Viewmodel then
                Fallen.HideViewmodel(Viewmodel, HideVM);
            end;
            if not IsThirdPerson then
                if TPZoomMin then
                    Client.CameraMinZoomDistance = TPZoomMin;
                    Client.CameraMaxZoomDistance = TPZoomMax;
                    TPZoomMin, TPZoomMax = nil, nil;
                end;
                Client.CameraMode = Enum.CameraMode.LockFirstPerson;
            end;
        end;

        local Character, Root;
        if DebugEnabled or IsThirdPerson then
            Character = Client.Character;
            Root = Character and Character:FindFirstChild('HumanoidRootPart');
        end;

        if DebugEnabled and Root then
            if not DebugOrigin then
                DebugOrigin = Cam.CFrame;
                DebugType = Cam.CameraType;
                DebugSubject = Cam.CameraSubject;
                DebugRoot = Root;
                Fallen.DebugCameraActive = true;
                Fallen.FreecamOrigin = Root.CFrame;
                local Position = Cam.CFrame.Position;
                Cam.CameraType = Enum.CameraType.Scriptable;
                Cam.CFrame = NewCFrame(Position, Position + Cam.CFrame.LookVector);
                Root.Anchored = true;
            elseif DebugRoot ~= Root then
                if DebugRoot and DebugRoot.Parent then DebugRoot.Anchored = false; end;
                DebugRoot = Root;
                Root.Anchored = true;
            end;
            local MouseDelta = UserInputService:GetMouseDelta();
            local CF = Cam.CFrame;
            CF = CF * Angles(-Rad(MouseDelta.Y), 0, 0);
            CF = Angles(0, -Rad(MouseDelta.X), 0) * (CF - CF.Position) + CF.Position;
            Cam.CFrame = Cam.CFrame:Lerp(NewCFrame(CF.Position, CF.Position + CF.LookVector), 0.3);
            local Speed = (ToNumber(Flags['DebugCameraSpeed']) or 1) * 0.5;
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then Speed = Speed * 0.25; end;
            local Move = NewVector3(
                (UserInputService:IsKeyDown(Enum.KeyCode.D) and 1 or 0) + (UserInputService:IsKeyDown(Enum.KeyCode.A) and -1 or 0),
                0,
                (UserInputService:IsKeyDown(Enum.KeyCode.S) and 1 or 0) + (UserInputService:IsKeyDown(Enum.KeyCode.W) and -1 or 0)
            );
            if Move.Magnitude > 0 then
                Cam.CFrame = Cam.CFrame * NewCFrame(Move.Unit * Speed);
            end;
            local Vertical = (UserInputService:IsKeyDown(Enum.KeyCode.Space) and 1 or 0) + (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) and -1 or 0);
            if Vertical ~= 0 then
                Cam.CFrame = Cam.CFrame + NewVector3(0, Vertical * Speed, 0);
            end;
            return;
        elseif DebugOrigin then
            Fallen.DebugCameraActive = false;
            Fallen.FreecamOrigin = nil;
            if DebugRoot and DebugRoot.Parent then DebugRoot.Anchored = false; end;
            Cam.CameraType = DebugType or Enum.CameraType.Custom;
            Cam.CameraSubject = DebugSubject;
            if DebugOrigin then Cam.CFrame = DebugOrigin; end;
            DebugOrigin, DebugType, DebugSubject, DebugRoot = nil, nil, nil, nil;
        end;

        if IsThirdPerson and Character then
            local Now = Tick();
            if TPPartsChar ~= Character or Now >= TPPartsNext then
                TPPartsChar = Character;
                TPPartsNext = Now + 0.5;
                TPParts = {};
                for _, Part in next, Character:GetDescendants() do
                    if Part:IsA('BasePart') then TPParts[#TPParts + 1] = Part; end;
                end;
            end;
            for I = 1, #TPParts do
                local Part = TPParts[I];
                if Part.Parent and Part.LocalTransparencyModifier ~= 0 then
                    Part.LocalTransparencyModifier = 0;
                end;
            end;
            if not TPZoomMin then
                TPZoomMin = Client.CameraMinZoomDistance;
                TPZoomMax = Client.CameraMaxZoomDistance;
            end;
            local Distance = ToNumber(Flags['ThirdPersonDistance']) or 5;
            Client.CameraMaxZoomDistance = Distance;
            Client.CameraMinZoomDistance = Distance;
            Client.CameraMode = Enum.CameraMode.Classic;
        end;
    end));

    Fallen.ManipFake = Fallen.ManipFake or {};

    local DESYNC_RPM_MIN = 340;
    local DESYNC_RPM_MAX = 560;
    local DESYNC_MAX_REACH = 9.5;

    Fallen.DesyncMaxReach = DESYNC_MAX_REACH;

    local DESYNC_BLOCKED_WEAPONS = {
        ['Wooden Bow'] = true,
        ['Crossbow'] = true,
        ['Salvaged Shotgun'] = true,
        ['Salvaged Double Barrel'] = true,
        ['Salvaged Break Action'] = true,
        ['Salvaged Pump Action'] = true,
        ['Military AA12'] = true,
        ['Military Barrett'] = true,
        ['Salvaged Sniper'] = true,
        ['Salvaged Pipe Rifle'] = true,
    };

    Fallen.ExtendedDesyncAllowed = function(GunName, WeaponCfg)
        if not GunName or DESYNC_BLOCKED_WEAPONS[GunName] then return false; end;
        local Store = ToolInfoCopy and ToolInfoCopy[GunName];
        local Weapon = type(WeaponCfg) == 'table' and rawget(WeaponCfg, 'Weapon');
        if type(Weapon) ~= 'table' then Weapon = nil; end;
        if (Store and Store.IsBow) or (Weapon and Weapon.IsBow) then return false; end;
        if (Store and Store.BoltAnimSpeed ~= nil) or (Weapon and Weapon.BoltAnimSpeed ~= nil) then return false; end;
        if Weapon and Weapon.BoltFed == true then return false; end;
        local RPM = Store and ToNumber(Store.RPM);
        if not RPM and Weapon then RPM = ToNumber(Weapon.RPM); end;
        if not RPM then return false; end;
        return RPM >= DESYNC_RPM_MIN and RPM <= DESYNC_RPM_MAX;
    end;

    local EquippedCache = {};

    Fallen.EquippedWeaponName = function()
        local Char = Client.Character;
        if not Char then return nil; end;
        local VC = Char:FindFirstChild('ViewmodelController');
        local Slot = VC and VC:GetAttribute('Equipped');
        if EquippedCache.Char == Char and EquippedCache.Slot == Slot and EquippedCache.Name then
            return EquippedCache.Name;
        end;
        local Name;
        if ToolInfo then
            for _, Model in next, Char:GetChildren() do
                if Model:IsA('Model') and Model.PrimaryPart and ToolInfo[Model.Name] then
                    Name = Model.Name;
                    break;
                end;
            end;
        end;
        if Name then
            EquippedCache.Char, EquippedCache.Slot, EquippedCache.Name = Char, Slot, Name;
        end;
        return Name;
    end;

    Fallen.ManipRange = function()
        local Range = ToNumber(Flags['OriginShiftRange']) or 6;
        if Range <= DESYNC_MAX_REACH then return Range; end;
        local Name = Fallen.EquippedWeaponName();
        if Fallen.ExtendedDesyncAllowed(Name, Name and ToolInfo and ToolInfo[Name]) then return Range; end;
        return DESYNC_MAX_REACH;
    end;

    Cache.RunService:BindToRenderStep('camerareset', Enum.RenderPriority.First.Value, LPH_NO_VIRTUALIZE(function()
        local Fake = Fallen.ManipFake;
        if not (Fake and Fake.Active and Fake.Real) then return; end;
        Fake.Active = false;
        local Char = Client.Character;
        local Root = Char and Char:FindFirstChild('HumanoidRootPart');
        if Root then Root.CFrame = Fake.Real; end;
    end));

    Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
        local Fake = Fallen.ManipFake;
        if not Fake then return; end;
        local Char = Client.Character;
        local Root = Char and Char:FindFirstChild('HumanoidRootPart');
        if not Root then
            Fake.Active = false;
            return;
        end;
        if Fake.Pos and Fake.Until and Tick() < Fake.Until then
            if not Fake.Active then Fake.Real = Root.CFrame; end;
            Root.CFrame = Fake.Pos;
            Fake.Active = true;
        elseif Fake.Active then
            Fake.Active = false;
            Fake.Pos = nil;
            Fake.Until = nil;
        end;
    end));
end;

do --// UI
    Library:Dock({Text = 'Coincide V3 | Fallen Survival ' .. os.date('%B %d, %Y')});
    local Window = Library:Window({size = UDim2.fromOffset(600, 500)});
    do --// Tabs
        do --// Combat
            local Self = Window:Tab('Combat');
            local Main = Self:Subtab('Main');
            local Mods = Self:Subtab('Modifications');
            do --// Main
                local Section = Main:Section('Aimbot', 'Left') do
                    Section:Toggle({
                        Name = 'Aim Assist',
                        Flag = 'AimAssist'
                    }):Keybind({Name = 'Aim Assist', Flag = 'AimAssistBind'});
                    local Settings = Section:Settings('AimAssist') do
                        Settings:Toggle({
                            Name = 'Prediction',
                            Flag = 'AimAssistPrediction',
                        });
                        Settings:Dropdown({
                            Name = 'Hitpart',
                            Flag = 'AimAssistHitpart',
                            Items = {
                                'Head',
                                'HumanoidRootPart',
                                'Torso',
                                'Closest',
                                'Random',
                            },
                        });
                        Settings:Dropdown({
                            Name = 'Conditions',
                            Flag = 'AimAssistConditions',
                            Items = {
                                'Wall', -- skip if not visible
                                'Team', -- skip if on team
                                'Friend', -- skip if friended or whitelisted
                                'Moderator', -- skip if mod
                            },
                            Multi = true,
                        });
                        Settings:Toggle({
                            Name = 'AI',
                            Flag = 'AimAssistAI',
                        });
                        local Method = Settings:Dropdown({
                            Name = 'Method',
                            Flag = 'AimAssistMethod',
                            Items = {
                                'Memory', -- 'Legitbot'
                                'pSilent', -- 'Ragebot'
                            },
                        });
                        local Settings = Method:Settings('Memory') do
                            Settings:Dropdown({
                                Name = 'Aim Method',
                                Flag = 'AimAssistAimMethod',
                                Items = {
                                    'Mouse',
                                    'Camera',
                                },
                            });
                            Settings:Dropdown({
                                Name = 'Smooth Method',
                                Flag = 'AimAssistSmoothMethod',
                                Items = {
                                    'Linear',
                                    'Exponential',
                                    'EaseInOut',
                                    'WeightedAverage',
                                },
                            });
                            Settings:Toggle({
                                Name = 'Humanizer',
                                Flag = 'AimAssistHumanizer',
                            });
                            Settings:Slider({
                                Name = 'Smoothness',
                                Flag = 'AimAssistSmoothness',
                                Max = 1,
                                Min = 0,
                                Suffix = 's',
                                Step = 0.1,
                            });
                        end;
                        local Settings = Method:Settings('pSilent') do
                            Settings:Slider({
                                Name = 'Spread',
                                Flag = 'SilentSpread',
                                Min = 0,
                                Max = 100,
                                Step = 1,
                                Suffix = '%',
                            });
                            -- Settings:Slider({
                            --     Name = 'Point Randomization',
                            --     Flag = 'SilentPointRandomization',
                            --     Min = 0,
                            --     Max = 10,
                            --     Step = 1,
                            --     Suffix = 'st',
                            -- });
                            local OriginShift = Settings:Toggle({
                                Name = 'Origin Shift',
                                Flag = 'OriginShift',
                                Tooltip = 'Shoot around obstacles',
                            });
                            OriginShift:Colorpicker({
                                Name = 'Origin Shift Color',
                                Flag = 'OriginShiftColor',
                                Default = NewRGB(255, 80, 80),
                            });
                            local SettingsOld = Settings:Settings('OriginShift') do
                                SettingsOld:Slider({
                                    Name = 'Range',
                                    Flag = 'OriginShiftRange',
                                    Max = 15,
                                    Min = 1,
                                    Default = 6,
                                    Step = 0.1,
                                });
                                SettingsOld:Dropdown({
                                    Name = 'Priority',
                                    Flag = 'OriginShiftPriority',
                                    Items = { 'No Delay', 'Highest', 'High', 'Medium', 'Low', 'Lowest' },
                                    Default = 'Medium',
                                });
                            end;
                            local Section = Settings;
                            Section:Toggle({
                                Name = 'Autoshoot',
                                Flag = 'Autoshoot',
                                Tooltip = 'Automatically shoot your targeted player',
                            }):Keybind({ Name = 'Autoshoot', Flag = 'AutoshootBind' });
                            Section:Toggle({
                                Name = 'Ragebot',
                                Flag = 'Ragebot',
                                Tooltip = 'Automatically shoot any targets within a 360° range'
                            }):Keybind({ Name = 'Ragebot', Flag = 'RagebotBind', Callback = function(active) Fallen.RagebotActive = active; end });
                            local Settings = Section:Settings('Ragebot') do
                                Settings:Toggle({
                                    Name = 'Enemy Only',
                                    Flag = 'PriorityOnlyRagebot',
                                });
                                Settings:Toggle({
                                    Name = 'Auto Equip',
                                    Flag = 'AutoEquip',
                                    Tooltip = 'Automatically equip best weapon',
                                }):Keybind({ Name = 'Auto Equip', Flag = 'AutoEquipBind' });
                                Settings:Dropdown({
                                    Name = 'Conditions',
                                    Flag = 'Conditions',
                                    Items = {
                                        'Visible',
                                        'Cross Shift',
                                        'Target Shift',
                                        'Origin Shift',
                                        'Wallbang',
                                    },
                                    Multi = true,
                                });
                                Settings:Dropdown({
                                    Name = 'Scanning Priority',
                                    Flag = 'ScanningPriority',
                                    Items = {
                                        'No Delay',
                                        'Highest',
                                        'High',
                                        'Medium',
                                        'Low',
                                        'Lowest',
                                    },
                                });
                                Settings:Slider({
                                    Name = 'Scan Points',
                                    Flag = 'ScanPoints',
                                    Min = 0,
                                    Max = 64,
                                    Default = 16,
                                    Step = 1,
                                });
                                Settings:Toggle({
                                    Name = 'Max Distance',
                                    Flag = 'MaxDistance',
                                });
                                local Settings = Settings:Settings('MaxDistance') do
                                    Settings:Slider({
                                        Name = 'Max Distance',
                                        Flag = 'MaxDistanceSlider',
                                        Min = 50,
                                        Max = 1000,
                                    });
                                    Settings:Toggle({
                                        Name = 'Follow Weapons Max',
                                        Flag = 'FollowWeaponsMax',
                                    });
                                end;
                            end;
                            Section:Toggle({
                                Name = 'Include Melee',
                                Flag = 'IncludeMelee',
                                -- Callback = function(v) Fallen.Modifications:ApplyThrowMods(v); end,
                            });
                            -- Section:Toggle({
                            --     Name = 'Autoshoot',
                            --     Flag = 'Autoshoot',
                            --     Tooltip = 'Automatically fire at your current target'
                            -- }):Keybind({ Name = 'Autoshoot', Flag = 'AutoshootBind', Callback = function(active) Fallen.AutoshootActive = active; end });
                            -- Section:Toggle({
                            --     Name = 'Bullet TP',
                            --     Flag = 'BulletTP',
                            -- }):Keybind({ Name = 'Bullet TP', Flag = 'BulletTPBind' });
                            local TargetShift = Section:Toggle({
                                Name = 'Target Shift',
                                Flag = 'TargetShift',
                                Tooltip = 'Shoot your targets before they peek'
                            });
                            TargetShift:Keybind({ Name = 'Target Shift', Flag = 'TargetShiftBind' });
                            TargetShift:Colorpicker({
                                Name = 'Target Shift Color',
                                Flag = 'TargetShiftColor',
                                Default = NewRGB(255, 200, 69),
                            });
                            local Settings = Section:Settings('TargetShift') do
                                -- Settings:Toggle({
                                --     Name = 'Multiscan',
                                --     Flag = 'TargetShiftMultiscan',
                                -- });
                                Settings:Slider({
                                    Name = 'Range',
                                    Flag = 'TargetShiftRange',
                                    Min = 1,
                                    Max = 9.5,
                                    Default = 5,
                                    Step = 0.1,
                                });
                                Settings:Dropdown({
                                    Name = 'Priority',
                                    Flag = 'TargetShiftPriority',
                                    Items = { 'No Delay', 'Highest', 'High', 'Medium', 'Low', 'Lowest' },
                                    Default = 'Medium',
                                });
                                -- Settings:Slider({
                                --     Name = 'Path Clearance',
                                --     Flag = 'ScanClearance',
                                --     Min = 0,
                                --     Max = 4,
                                --     Default = 0.4,
                                --     Decimals = 2,
                                -- });
                                -- Settings:Toggle({
                                --     Name = 'Game Filter',
                                --     Flag = 'GameScanFilter',
                                --     -- Tooltip = "Scan with the game's own View/HitIgnore raycast filters",
                                -- });
                            end;
                            local Wallbang = Section:Toggle({
                                Name = 'Wallbang',
                                Flag = 'Wallbang',
                                Tooltip = 'Shoot outside an object'
                            });
                            Wallbang:Keybind({ Name = 'Wallbang', Flag = 'WallbangBind' });
                            Wallbang:Colorpicker({Name = 'Wallbang Color', Flag = 'WallbangColor'});
                            local WallbangSettings = Section:Settings('Wallbang') do
                                WallbangSettings:Dropdown({
                                    Name = 'Priority',
                                    Flag = 'WallbangPriority',
                                    Items = { 'No Delay', 'Highest', 'High', 'Medium', 'Low', 'Lowest' },
                                    Default = 'Medium',
                                });
                            end;
                            Section:Dropdown({
                                Name = 'Targeting Method',
                                Flag = 'TargetingMethod',
                                Items = {
                                    'Smart',          -- target visible parts, prefer higher dmg parts, also in v2
                                    'Basic'           -- this jut returns normal hitpart
                                },
                            });
                        end;
                    end;
                end;
                local Section = Main:Section('Visuals', 'Right') do
                    local FOV = Section:Toggle({
                        Name = 'FOV Circle',
                        Flag = 'FOVCircle',
                    });
                    FOV:Colorpicker({
                        Name = 'Gradient 1',
                        Flag = 'FOVCircleGradient1',
                    });
                    FOV:Colorpicker({
                        Name = 'Gradient 2',
                        Flag = 'FOVCircleGradient2',
                    });
                    local Settings = Section:Settings('FOVCircle') do
                        local Glow = Settings:Toggle({
                            Name = 'Glow',
                            Flag = 'FOVCircleGlow',
                        });
                        local GlowSettings = Glow:Settings() do
                            GlowSettings:Slider({
                                Name = 'Glow Amount',
                                Flag = 'FOVCircleGlowSize',
                                Min = 0,
                                Max = 15,
                                Default = 10,
                                Suffix = 'px',
                            });
                        end;
                        Settings:Toggle({
                            Name = 'Rotate',
                            Flag = 'FOVCircleRotate',
                        });
                        Settings:Toggle({
                            Name = 'Fill',
                            Flag = 'FOVCircleFill',
                        });
                        Settings:Slider({
                            Name = 'Radius',
                            Flag = 'FOVCircleRadius',
                            Max = 360,
                            Min = 1,
                            Suffix = '°',
                        });
                        Settings:Dropdown({
                            Name = 'Position',
                            Flag = 'FOVCirclePosition',
                            Items = {
                                'Mouse',
                                'Target',
                                'Barrel',
                                'Center',
                            },
                        });
                    end;
                    Section:Toggle({
                        Name = 'Snapline',
                        Flag = 'Snapline',
                    });
                    local Settings = Section:Settings('Snapline') do
                        Settings:Dropdown({
                            Name = 'Position',
                            Flag = 'SnaplinePosition',
                            Items = {
                                'Mouse',
                                'Barrel',
                                'Center',
                            },
                        });
                    end;
                    Section:Toggle({
                        Name = 'Inventory Viewer', -- no idea how im gonna design these... might copy v1 but just update to currentc oding style + looks
                        Flag = 'FullInventoryViewer',
                    });
                    local Settings = Section:Settings('FullInventoryViewer') do
                        Settings:Dropdown({
                            Name = 'Style',
                            Flag = 'InventoryViewerStyle',
                            Default = 'Text',
                            Items = {
                                'Text',
                                'Icon',
                            },
                        });
                    end;
                    local ReloadBar = Section:Toggle({
                        Name = 'Reload Bar',
                        Flag = 'ReloadBar',
                    });
                    ReloadBar:Colorpicker({
                        Name = 'Reload Bar Color',
                        Flag = 'ReloadBarColor',
                        Default = NewRGB(152, 188, 255),
                    });
                    local Settings = Section:Settings('ReloadBar') do
                        Settings:Dropdown({
                            Name = 'Orientation',
                            Flag = 'ReloadBarOrientation',
                            Default = 'Vertical',
                            Items = {
                                'Vertical',
                                'Horizontal',
                            },
                        });
                    end;
                    Section:Toggle({ -- copy dls.pink
                        Name = 'Indicator',
                        Flag = 'TargetIndicator',
                    });
                    local Settings = Section:Settings('TargetIndicator') do
                        Settings:Dropdown({
                            Name = 'Position',
                            Flag = 'TargetIndicatorPosition',
                            Items = {
                                'Mouse',
                                'Target',
                                'Barrel',
                                'Center',
                            },
                        });
                        Settings:Dropdown({
                            Name = 'Displays',
                            Flag = 'TargetIndicatorDisplays',
                            Multi = true,
                            Items = {
                                'Target Name',
                                'Target Status',
                                'Health',
                                'Remaining Ammo', -- local plr.
                                'Ragebot Status',
                            },
                        });
                    end;
                    local Crosshair = Section:Toggle({
                        Name = 'Crosshair',
                        Flag = 'Crosshair',
                    });
                    Crosshair:Colorpicker({
                        Name = 'Crosshair Color',
                        Flag = 'CrosshairColor',
                    });
                    local Settings = Section:Settings('Crosshair') do
                        Settings:Toggle({
                            Name = 'Spin',
                            Flag = 'RotateCrosshair',
                            Default = true,
                        });
                        local SpinSettings = Settings:Settings('RotateCrosshair') do
                            SpinSettings:Slider({
                                Name = 'Speed',
                                Flag = 'CrosshairSpinSpeed',
                                Min = 0, Max = 10, Step = 0.1, Default = 0.5,
                            });
                        end;
                        Settings:Dropdown({
                            Name = 'Position',
                            Flag = 'CrosshairPosition',
                            Default = 'Center',
                            Items = {
                                'Mouse',
                                'Target',
                                'Barrel',
                                'Center',
                            },
                        });
                        Settings:Dropdown({
                            Name = 'Sides',
                            Flag = 'CrosshairSides',
                            Default = '4',
                            Items = { '2', '3', '4' },
                        });
                        Settings:Slider({
                            Name = 'Width',
                            Flag = 'CrosshairWidth',
                            Min = 1, Max = 3, Step = 1, Default = 3,
                        });
                        Settings:Slider({
                            Name = 'Length',
                            Flag = 'CrosshairLength',
                            Min = 5, Max = 40, Step = 1, Default = 19,
                        });
                        Settings:Slider({
                            Name = 'Gap',
                            Flag = 'CrosshairGap',
                            Min = 1, Max = 40, Step = 1, Default = 20,
                        });
                        Settings:Slider({
                            Name = 'Transparency 1',
                            Flag = 'CrosshairTransparency1',
                            Min = 0, Max = 1, Step = 0.05, Default = 0,
                        });
                        Settings:Slider({
                            Name = 'Transparency 2',
                            Flag = 'CrosshairTransparency2',
                            Min = 0, Max = 1, Step = 0.05, Default = 0,
                        });
                        Settings:Slider({
                            Name = 'Tween Speed',
                            Flag = 'CrosshairTweenSpeed',
                            Min = 0, Max = 1, Step = 0.01, Default = 0.05,
                        });
                        local CrosshairPreview = Settings:Preview({ Name = 'Preview', Ratio = 0.6 });
                        if CrosshairPreview and CrosshairPreview.Container then
                            Fallen.CrosshairPreviewContainer = CrosshairPreview.Container;
                            Fallen.CrosshairPreviewSet = Fallen:MakeCrosshair(CrosshairPreview.Container, 30);
                        end;
                    end;
                end;
                local Section = Main:Section('Hit', 'Right') do
                    Section:Toggle({
                        Name = 'Bullet Tracers',
                        Flag = 'BulletTracers',
                    }):Colorpicker({
                        Name = 'Tracer Color',
                        Flag = 'TracerColor',
                    });
                    local Settings = Section:Settings('BulletTracers') do
                        local Mode = Settings:Dropdown({
                            Name = 'Mode',
                            Flag = 'TracerMode',
                            Items = {
                                'Curved',
                                'Straight',
                            },
                        });
                        local CurveSettings = Mode:Settings('Curved') do
                            CurveSettings:Dropdown({
                                Name = 'Curve Mode',
                                Flag = 'CurvedMode',
                                Items = {
                                    'To Target',
                                    'Follow Drop',
                                },
                            });
                        end;
                        Settings:Dropdown({
                            Name = 'Tracer',
                            Flag = 'TracerStyle',
                            Items = {
                                'Flat',
                                'Lightning',
                                'Liquid',
                                'Helix',
                                'Line',
                            },
                        });
                        Settings:Slider({
                            Name = 'Lifetime',
                            Flag = 'TracerLifetime',
                            Min = 0,
                            Max = 10,
                            Step = 0.5,
                            Suffix = 's',
                        });
                        Settings:Toggle({
                            Name = 'Show others',
                            Flag = 'ShowOthers',
                            Tooltip = 'Show other players tracers',
                        });
                    end;
                    -- Section:Toggle({
                    --     Name = 'Debug Impacts',
                    --     Flag = 'DebugImpacts',
                    -- });
                    Section:Toggle({
                        Name = 'Impact Points',
                        Flag = 'ImpactPoints'
                    }):Colorpicker({
                        Name = 'Impact Point',
                        Flag = 'ImpactPointsColor',
                    });
                    local ImpactSets = Section:Settings('ImpactPoints') do
                        ImpactSets:Slider({
                            Name = 'Lifetime',
                            Flag = 'ImpactLifetime',
                            Min = 0,
                            Max = 3,
                            Step = 1,
                            Suffix = 's',
                        });
                        ImpactSets:Slider({
                            Name = 'Size',
                            Flag = 'ImpactSize',
                            Min = 1,
                            Max = 10,
                            Step = 0.1,
                        });
                    end;
                    Section:Toggle({
                        Name = 'Hit Effects',
                        Flag = 'HitEffects',
                    }):Colorpicker({
                        Name = 'Hit Effects',
                        Flag = 'HitEffectsColor',
                    });
                    local Settings = Section:Settings('HitEffects'); do
                        Settings:Dropdown({
                            Name = 'Effect',
                            Flag = 'EffectType',
                            Items = {
                                'Sparks',   -- NH5 / studio names
                                'Dots',     -- NH3 / studio names
                                'Catalyst', -- NH4 / studio names
                                'Mist',     -- NH2 / studio names
                                'Chiral',   -- NH1 / studio names
                            },
                        });
                        Settings:Slider({
                            Name = 'Lifetime',
                            Flag = 'EffectLifetime',
                            Min = 0,
                            Max = 3,
                            Step = 0.5,
                            Suffix = 's',
                        });
                    end;
                    Section:Toggle({
                        Name = 'Hitpart Visualizer',
                        Flag = 'HitpartVisualizer',
                    }):Colorpicker({
                        Name = 'Color',
                        Flag = 'HitpartVisualizerColor',
                        Default = Color3.fromRGB(152, 188, 255),
                    });
                    Section:Toggle({
                        Name = 'Kill Effect',
                        Flag = 'KillEffect',
                    }):Colorpicker({
                        Name = 'Color',
                        Flag = 'KillEffectColor',
                        Default = Color3.fromRGB(152, 188, 255),
                    });
                    local Settings = Section:Settings('KillEffect') do
                        Settings:Dropdown({
                            Name = 'Effect',
                            Flag = 'KillEffectType',
                            Items = {
                                'Particles',
                                'Sparkles',
                                'Sparks',
                            },
                            Default = 'Particles',
                        });
                        Settings:Slider({
                            Name = 'Lifetime',
                            Flag = 'KillEffectLifetime',
                            Min = 0.1,
                            Max = 5,
                            Step = 0.1,
                            Default = 1.5,
                            Suffix = 's',
                        });
                        Settings:Slider({
                            Name = 'Speed',
                            Flag = 'KillEffectSpeed',
                            Min = 0,
                            Max = 5,
                            Step = 0.1,
                            Default = 1,
                            Suffix = 'x',
                        });
                    end;
                    Section:Toggle({
                        Name = 'Hit Chams',
                        Flag = 'HitChams',
                    }):Colorpicker({
                        Name = 'Color',
                        Flag = 'HitChamsColor',
                        Default = Color3.fromRGB(152, 188, 255),
                    });
                    local Settings = Section:Settings('HitChams') do
                        Settings:Dropdown({
                            Name = 'Material',
                            Flag = 'HitChamsMaterial',
                            Default = 'ForceField',
                            Items = {
                                'Particles',
                                'ForceField',
                                'Neon',
                                'Glass',
                                'Plastic',
                                'Outline',
                            },
                        });
                        Settings:Slider({
                            Name = 'Lifetime',
                            Flag = 'HitChamsLifetime',
                            Min = 0.1,
                            Max = 5,
                            Step = 0.1,
                            Default = 1.5,
                            Suffix = 's',
                        });
                        Settings:Toggle({
                            Name = 'Only On Last Hit',
                            Flag = 'HitChamsOnlyLast',
                        });
                        Settings:Toggle({
                            Name = 'Players Only',
                            Flag = 'HitChamsPlayersOnly',
                            Default = true,
                        });
                    end;
                    Section:Toggle({
                        Name = 'Hitmarkers',
                        Flag = 'Hitmarkers',
                    }):Colorpicker({
                        Name = 'Hitmarker Color',
                        Flag = 'HitmarkerColor',
                    });
                    local Settings = Section:Settings('Hitmarkers'); do
                        Settings:Dropdown({
                            Name = 'Position',
                            Flag = 'HitmarkerPosition',
                            Default = 'Center',
                            Items = {
                                'Barrel',
                                'Target',
                                'Center',
                            },
                        });
                        Settings:Slider({
                            Name = 'Lifetime',
                            Flag = 'HitmarkerLifetime',
                            Min = 0,
                            Max = 3,
                            Step = 0.5,
                            Default = 1,
                            Suffix = 's',
                        });
                        Settings:Slider({
                            Name = 'Size',
                            Flag = 'HitmarkerSize',
                            Min = 10,
                            Max = 120,
                            Step = 1,
                            Default = 40,
                            Suffix = 'px',
                        });
                    end;
                    Section:Toggle({
                        Name = 'Damage Numbers',
                        Flag = 'DamageNumbers',
                    }):Colorpicker({
                        Name = 'Damage Color',
                        Flag = 'DamageNumbersColor',
                    });
                    local Settings = Section:Settings('DamageNumbers') do
                        Settings:Dropdown({
                            Name = 'Position',
                            Flag = 'DamageNumbersPosition',
                            Default = 'Target',
                            Items = {
                                'Target',
                                'Barrel',
                                'Center',
                            },
                        });
                        Settings:Slider({
                            Name = 'Lifetime',
                            Flag = 'DamageNumbersLifetime',
                            Min = 0.5,
                            Max = 5,
                            Step = 0.5,
                            Default = 1.5,
                            Suffix = 's',
                        });
                    end;
                    Section:Toggle({
                        Name = 'Hit Sounds',
                        Flag = 'HitSounds',
                    });
                    local Settings = Section:Settings('HitSounds') do
                        Settings:Slider({
                            Name = 'Volume',
                            Flag = 'HitVolume',
                            Min = 0.5,
                            Max = 5,
                            Step = 0.5,
                            Suffix = 'x',
                        });
                        local HitSoundNames = (Utils and Utils.Sound and Utils.Sound:GetHitSoundNames()) or { '' };
                        Settings:Dropdown({
                            Name = 'Sound',
                            Flag = 'HitSound',
                            Items = HitSoundNames,
                            Default = HitSoundNames[1],
                        });
                    end;
                    Section:Toggle({
                        Name = 'Shoot Sounds',
                        Flag = 'ShootSounds',
                    });
                    local Settings = Section:Settings('ShootSounds') do
                        Settings:Slider({
                            Name = 'Volume',
                            Flag = 'ShootVolume',
                            Min = 0.5,
                            Max = 5,
                            Step = 0.5,
                            Suffix = 'x',
                        });
                        local ShootSoundNames = (Utils and Utils.Sound and Utils.Sound:GetShootSoundNames()) or { '' };
                        Settings:Dropdown({
                            Name = 'Sound',
                            Flag = 'ShootSound',
                            Items = ShootSoundNames,
                            Default = ShootSoundNames[1],
                        });
                    end;
                    -- Section:Toggle({
                    --     Name = 'Mute Others',
                    --     Flag = 'MuteOthers',
                    -- });
                end;
                local Section = Main:Section('Misc', 'Left') do
                    -- Section:Toggle({
                    --     Name = 'Pitch Resolver',
                    --     Flag = 'PitchResolver',
                    -- });
                    -- Section:Toggle({
                    --     Name = 'Underground Resovler',
                    --     Flag = 'UndergroundResolver',
                    -- });
                    -- local UGSettings = Section:Settings('UndergroundResolver') do
                    --     UGSettings:Slider({
                    --         Name = 'Hitbox Size',
                    --         Flag = 'UndergroundHitboxSize',
                    --         Max = 30,
                    --         Min = 1,
                    --         Default = 6,
                    --         Step = 0.5,
                    --         Suffix = ' studs',
                    --         Callback = function() Fallen.UpdateHitbox() end,
                    --     });
                    -- end;
                    Section:Toggle({
                        Name = 'Evil Desync Resolver',
                        Flag = 'DesyncResolver',
                    });
                    Section:Toggle({
                        Name = 'Knifebot',
                        Flag = 'Knifebot',
                    }):Colorpicker({Name = 'Color', Flag = 'KnifebotColor'})
                    Section:Toggle({
                        Name = 'Fling',
                        Flag = 'Fling',
                    }):Keybind({ Name = 'Fling', Flag = 'FlingBind', Callback = function(active) Fallen.FlingActive = active; end });
                    -- local TeleportPeek = Section:Toggle({
                    --     Name = 'Smart Peak',
                    --     Flag = 'TeleportPeek2',
                    -- });
                    -- local TeleportPeekSettings = Section:Settings('TeleportPeek2') do
                    --     TeleportPeekSettings:Slider({
                    --         Name = 'Distance',
                    --         Flag = 'TeleportPeekDistance2',
                    --         Min = 1,
                    --         Max = 30,
                    --         Default = 5,
                    --         Step = 0.1,
                    --     });
                        -- TeleportPeekSettings:Slider({
                        --     Name = 'Steps',
                        --     Flag = 'TeleportPeekSteps',
                        --     Min = 1,
                        --     Max = 30,
                        --     Default = 5,
                        --     Step = 1,
                        -- });
                    -- end;
                end;
            end;
            do --// Modifications
                local Section = Mods:Section('Gun', 'Left') do
                    Section:Toggle({
                        Name = 'Modify Recoil',
                        Flag = 'ModifyRecoil',
                        Callback = function(v) Fallen.Modifications:ApplyRecoil(v); end,
                    });
                    local Settings = Section:Settings('ModifyRecoil') do
                        Settings:Slider({
                            Flag = 'RecoilValue',
                            Max = 100,
                            Min = 0,
                            Suffix = '%',
                            Callback = function() if Flags['ModifyRecoil'] then Fallen.Modifications:ApplyRecoil(true); end; end,
                        });
                        Settings:Toggle({
                            Name = 'Remove Recoil Animation',
                            Flag = 'RemoveRecoilAnimation',
                            Callback = function(v) Fallen.Modifications:ApplyVMRecoil(v); end,
                        });
                    end;
                    Section:Toggle({
                        Name = 'Remove Spread',
                        Flag = 'RemoveSpread',
                        Callback = function(v) Fallen.Modifications:ApplySpread(v); end,
                    });
                    Section:Toggle({
                        Name = 'RapidFire',
                        Flag = 'Rapidfire',
                        Callback = function(v) Fallen.Modifications:ApplyRPM(v); end,
                    });
                    local Settings = Section:Settings('Rapidfire') do
                        Settings:Slider({
                            Flag = 'RPMMult',
                            Max = 2,
                            Min = 1,
                            Step = 0.1,
                            Suffix = 'x',
                            Callback = function() if Flags['Rapidfire'] then Fallen.Modifications:ApplyRPM(true); end; end,
                        });
                    end;
                    Section:Toggle({
                        Name = 'Remove Shake',
                        Flag = 'RemoveShake',
                        Callback = function(v) Fallen.Modifications:ApplyShake(v); end,
                    });
                    Section:Toggle({
                        Name = 'Remove Bobbing',
                        Flag = 'RemoveBobbing',
                    });
                    Section:Toggle({
                        Name = 'Remove Sway',
                        Flag = 'RemoveSway',
                        Callback = function(v) Fallen.Modifications:ApplySway(v); end,
                    });
                    Section:Toggle({
                        Name = 'Remove Shoot Restrictions',
                        Flag = 'RemoveShootRestrictions',
                    });
                    Section:Toggle({
                        Name = 'Remove Raycast Restrictions',
                        Flag = 'RemoveRaycastRestrictions',
                    });
                    Section:Toggle({
                        Name = 'Remove Weight',
                        Flag = 'RemoveGunSlow',
                        Callback = function(v) Fallen.Modifications:ApplyGunSlow(v); end,
                    });
                    Section:Toggle({
                        Name = 'Remove Rechamber',
                        Flag = 'RemoveRechamber',
                    });
                    -- Section:Toggle({
                    --     Name = 'Remove Bow Pullback',
                    --     Flag = 'RemoveBowPullback',
                    --     Tooltip = 'Dont ADS while using',
                    --     Callback = function(v) Fallen.Modifications:ApplyBowPullback(v); end,
                    -- });
                    Section:Toggle({
                        Name = 'Instant Eoka',
                        Flag = 'InstantEoka',
                    });
                    Section:Toggle({
                        Name = 'Instant Bullet',
                        Flag = 'InstantBullet',
                        Callback = function(v) Fallen.Modifications:ApplyInstantBullet(v); end,
                    });
                    Section:Toggle({
                        Name = 'Instant Equip',
                        Flag = 'InstantEquip',
                        Callback = function(v) Fallen.Modifications:ApplyEquip(v); end,
                    });
                    Section:Toggle({
                        Name = 'Instant Aim',
                        Flag = 'InstantAim',
                        Callback = function(v) Fallen.Modifications:ApplyAim(v); end,
                    })
                    Section:Toggle({
                        Name = 'Force Automatic',
                        Flag = 'ForceAutomatic',
                        Callback = function(v) Fallen.Modifications:ApplyAuto(v); end,
                    });
                    -- Section:Toggle({
                    --     Name = 'Shoot While Driving / Flying',
                    --     Flag = 'ShootWhileDriving',
                    -- });
                end;
                local Section = Mods:Section('Melee', 'Right') do
                    -- Section:Toggle({
                    --     Name = 'Instant Throw',
                    --     Flag = 'InstantThrow',
                    --     Callback = function(v) Fallen.Modifications:ApplyInstantThrow(v); end,
                    -- });
                    Section:Toggle({
                        Name = 'Extend Range',
                        Flag = 'ExtendRange',
                        Callback = function(v) Fallen.Modifications:ApplyExtendRange(v); end,
                    });
                    Section:Toggle({
                        Name = 'Fast Hit',
                        Flag = 'FastHit',
                        Callback = function(v) Fallen.Modifications:ApplyFastHit(v); end,
                    });
                    -- Section:Toggle({
                    --     Name = 'Magic Melee',
                    --     Flag = 'MagicMelee',
                    -- }):Keybind({Name = 'Magic Melee', Flag = 'MagicMeleeBind'});
                    Section:Toggle({
                        Name = 'Perfect Farm',
                        Flag = 'PerfectFarm',
                    });
                    -- Section:Toggle({
                    --     Name = 'Throw At Target',
                    --     Flag = 'ThrowThroughWalls',
                    --     Tooltip = 'Rewrites the thrown grenade origin onto the enemy nearest your crosshair (through walls).',
                    -- }):Keybind({ Name = 'Throw At Target', Flag = 'ThrowThroughWalls' });
                end;
                local Section = Mods:Section('Misc', 'Right') do
                    Section:Toggle({
                        Name = 'Double Tap',
                        Flag = 'DoubleTap',
                        Callback = function(v) Fallen.Modifications:ApplyDoubleTap(v); end,
                    }):Keybind({ Name = 'Double Tap', Flag = 'DoubleTapBind' })

                    -- Section:Toggle({
                    --     Name = 'Chargeshot',
                    --     Flag = 'Chargeshot',
                    -- }):Keybind({Name = 'Chargeshot', Flag = 'ChargeshotBind'});
                    -- Section:Toggle({
                    --     Name = 'Hitbox Expander',
                    --     Flag = 'ThickBullet',
                    --     Tooltip = 'May invalid',
                    --     Callback = function()
                    --         Fallen.UpdateHitbox()
                    --     end;
                    -- });
                    -- local Settings = Section:Settings('ThickBullet') do
                    --     Settings:Slider({
                    --         Name = 'Size',
                    --         Flag = 'BulletSize',
                    --         Max = 3,
                    --         Min = 1,
                    --         Suffix = 'x',
                    --         Step = 0.5,
                    --         Callback = function()
                    --             Fallen.UpdateHitbox()
                    --         end;
                    --     });
                    -- end;
                    Section:Toggle({
                        Name = 'Teleport To Bullet',
                        Flag = 'TeleportToBullet',
                    }):Keybind({Name = 'Teleport To Bullet', Flag = 'TeleportToBulletBind', Callback = function(active) Fallen.TPTBActive = active; end});
                    -- Section:Toggle({
                    --     Name = 'BTR To Bullet',
                    --     Flag = 'BTRToBullet',
                    -- });

                    --[[
                    Section:Toggle({
                        Name = 'DDoS On Shot',
                        Flag = 'DDoSOnShot',
                    }):Keybind({Name = 'DDoS On Shot', Flag = 'DDoSOnShotBind'});
                    Section:Toggle({
                        Name = 'Extend Max Range',
                        Flag = 'ExtendMaxRange',
                        Callback = function(v) Fallen.Modifications:ApplyExtendMaxRange(v); end,
                    });
                    ]]
                    Section:Toggle({
                        Name = 'Reload Exploit',
                        Flag = 'ReloadExploit',
                    });
                    Section:Toggle({
                        Name = 'Heal Exploit',
                        Flag = 'HealExploit',
                    });
                    Section:Toggle({
                        Name = 'Force Headshot',
                        Flag = 'ForceHeadshot',
                    });
                    -- Section:Toggle({
                    --     Name = 'Force Hitpart',
                    --     Flag = 'ForceHitpart',
                    --     Tooltip = 'Always aim a specific body part',
                    -- });
                    --[[
                    local ForceHitpartSettings = Section:Settings('ForceHitpart') do
                        ForceHitpartSettings:Dropdown({
                            Name = 'Hitpart',
                            Flag = 'ForceHitpartPart',
                            Default = 'Head',
                            Items = {
                                'Head', 'UpperTorso', 'LowerTorso', 'HumanoidRootPart',
                                'LeftUpperArm', 'LeftLowerArm', 'LeftHand',
                                'RightUpperArm', 'RightLowerArm', 'RightHand',
                                'LeftUpperLeg', 'LeftLowerLeg', 'LeftFoot',
                                'RightUpperLeg', 'RightLowerLeg', 'RightFoot',
                            },
                        });
                    end;
                    Section:Toggle({
                        Name = 'Mounted Magic',
                        Flag = 'MountedMagic',
                        Tooltip = 'Magic bullet while using a flycopter',
                    });
                    ]]
                end;
            end;
        end;
        do --// Visuals
            local Self   = Window:Tab('Visuals');
            local ESP    = Self:Subtab('ESP');
            local Misc   = Self:Subtab('Misc');
            local World  = Self:Subtab('Environment');
            local Client = Self:Subtab('Client');
            do --// ESP
                local Section = ESP:Section({'Players', 'AI'}, 'Left');
                local function CreateESP(Self, P)
                    Self:Toggle({
                        Name = 'Enabled';
                        Flag = P .. 'ESPEnabled';
                    }):Keybind({ Name = 'ESP', Flag = P .. 'ESPBind' });

                    local Settings = Self:Settings(P .. 'ESPEnabled') do
                        local Self = Settings;

                        Self:Slider({
                            Name = 'Max Distance';
                            Flag = P .. 'MaxDistance';
                            Min = 50;
                            Max = 5000;
                            Step = 10;
                            Default = 1500;
                            Suffix = 'm';
                        });
                        Self:Toggle({
                            Name = 'Change color off target status';
                            Flag = 'TargetStatusColor';
                            Default = true;
                            Tooltip = 'Recolor ESP when a target is manipulated / resolved. Disable to keep your normal ESP colors.';
                        });
                        Self:Toggle({
                            Name = 'Box';
                            Flag = P .. 'BoundingBox';
                        });
                        local BoxSettings = Self:Settings(P .. 'BoundingBox') do
                            local Self = BoxSettings;
                            Self:Dropdown({
                                Name = 'Style';
                                Flag = P .. 'BoxStyle';
                                Default = 'Corner';
                                Items = { 'Box', 'Corner' };
                            });
                            Self:Colorpicker({
                                Name = 'Box Color';
                                Flag = P .. 'BoxColor';
                                Default = Color3.fromRGB(255, 255, 255);
                            });
                            Self:Colorpicker({
                                Name = 'Outline Color';
                                Flag = P .. 'BoxOutlineColor';
                                Default = Color3.fromRGB(0, 0, 0);
                            });
                        end;

                        Self:Toggle({
                            Name = 'Health Bar';
                            Flag = P .. 'HealthBar';
                        });
                        local HealthSettings = Self:Settings(P .. 'HealthBar') do
                            local Self = HealthSettings;
                            Self:Colorpicker({
                                Name = 'Low';
                                Flag = P .. 'HealthLow';
                                Default = Color3.fromRGB(94, 126, 232);
                            });
                            Self:Colorpicker({
                                Name = 'Mid';
                                Flag = P .. 'HealthMid';
                                Default = Color3.fromRGB(174, 190, 243);
                            });
                            Self:Colorpicker({
                                Name = 'High';
                                Flag = P .. 'HealthHigh';
                                Default = Color3.fromRGB(255, 255, 255);
                            });
                            Self:Toggle({
                                Name = 'Health Text';
                                Flag = P .. 'HealthText';
                                Default = true;
                            });
                        end;

                        Self:Toggle({
                            Name = 'Name';
                            Flag = P .. 'Name';
                        }):Colorpicker({
                            Name = 'Name Color';
                            Flag = P .. 'NameColor';
                            Default = Color3.fromRGB(255, 255, 255);
                        });
                        local NameSettings = Self:Settings(P .. 'Name') do
                            local Self = NameSettings;
                            Self:Toggle({
                                Name = 'Use Display Name';
                                Flag = P .. 'UseDisplayName';
                                Default = true;
                            });
                            if P == '' then
                                Self:Toggle({
                                    Name = 'Display Clan';
                                    Flag = 'DisplayClan';
                                    Default = false;
                                });
                            end;
                        end;

                        Self:Toggle({
                            Name = 'Distance';
                            Flag = P .. 'Distance';
                        }):Colorpicker({
                            Name = 'Distance Color';
                            Flag = P .. 'DistanceColor';
                            Default = Color3.fromRGB(255, 255, 255);
                        });

                        Self:Toggle({
                            Name = 'Weapon';
                            Flag = P .. 'Weapon';
                        }):Colorpicker({
                            Name = 'Weapon Color';
                            Flag = P .. 'WeaponColor';
                            Default = Color3.fromRGB(255, 255, 255);
                        });

                        Self:Toggle({
                            Name = 'Weapon Image';
                            Flag = P .. 'WeaponImage';
                        }):Colorpicker({
                            Name = 'Weapon Image Color';
                            Flag = P .. 'WeaponImageColor';
                            Default = Color3.fromRGB(255, 255, 255);
                        });

                        Self:Toggle({
                            Name = 'Skeleton';
                            Flag = P .. 'Skeleton';
                        }):Colorpicker({
                            Name = 'Skeleton Color';
                            Flag = P .. 'SkeletonColor';
                            Default = Color3.fromRGB(255, 255, 255);
                        });
                        local SkeletonSettings = Self:Settings(P .. 'Skeleton') do
                            local Self = SkeletonSettings;
                            Self:Slider({
                                Name = 'Thickness';
                                Flag = P .. 'SkeletonThickness';
                                Min = 1;
                                Max = 5;
                                Step = 1;
                                Default = 1;
                            });
                        end;

                        Self:Toggle({
                            Name = 'Chams';
                            Flag = P .. 'Chams';
                        });
                        local ChamsSettings = Self:Settings(P .. 'Chams') do
                            local Self = ChamsSettings;
                            local ChamsMethod = Self:Dropdown({
                                Name = 'Method';
                                Flag = P .. 'ChamsMethod';
                                Default = 'Highlight';
                                Items = { 'Highlight', 'Adornment' };
                            });

                            local HighlightSettings = ChamsMethod:Settings('Highlight') do
                                local Self = HighlightSettings;
                                Self:Colorpicker({
                                    Name = 'Visible';
                                    Flag = P .. 'ChamsVisibleColor';
                                    Default = Color3.fromRGB(53, 69, 122);
                                });
                                Self:Colorpicker({
                                    Name = 'Hidden';
                                    Flag = P .. 'ChamsHiddenColor';
                                    Default = Color3.fromRGB(53, 69, 122);
                                });
                                Self:Colorpicker({
                                    Name = 'Outline';
                                    Flag = P .. 'ChamsOutlineColor';
                                    Default = Color3.fromRGB(0, 0, 0);
                                });
                                Self:Toggle({
                                    Name = 'Visible Textured';
                                    Flag = P .. 'ChamsVisibleTextured';
                                    Default = true;
                                });
                                Self:Slider({
                                    Name = 'Visible Quality';
                                    Flag = P .. 'ChamsVisibleQuality';
                                    Min = 1;
                                    Max = 10;
                                    Step = 0.1;
                                    Default = 4.8;
                                });
                                Self:Toggle({
                                    Name = 'Hidden Textured';
                                    Flag = P .. 'ChamsHiddenTextured';
                                    Default = true;
                                });
                                Self:Slider({
                                    Name = 'Hidden Quality';
                                    Flag = P .. 'ChamsHiddenQuality';
                                    Min = 1;
                                    Max = 10;
                                    Step = 0.1;
                                    Default = 4.8;
                                });
                                Self:Toggle({
                                    Name = 'Glow';
                                    Flag = P .. 'Glow';
                                });
                                local GlowSettings = Self:Settings(P .. 'Glow') do
                                    local Self = GlowSettings;
                                    Self:Dropdown({
                                        Name = 'Style';
                                        Flag = P .. 'GlowStyle';
                                        Default = 'Particle';
                                        Items = { 'Particle', 'Neon' };
                                    });
                                    Self:Colorpicker({
                                        Name = 'Glow Color';
                                        Flag = P .. 'GlowColor';
                                        Default = Color3.fromRGB(94, 126, 232);
                                    });
                                end;
                            end;

                            local AdornmentSettings = ChamsMethod:Settings('Adornment') do
                                local Self = AdornmentSettings;
                                Self:Colorpicker({
                                    Name = 'Color';
                                    Flag = P .. 'ChamsColor';
                                    Default = Color3.fromRGB(53, 69, 122);
                                });
                                Self:Toggle({
                                    Name = 'Glow';
                                    Flag = P .. 'ChamsAdornGlow';
                                });
                                local AdornGlow = Self:Settings(P .. 'ChamsAdornGlow') do
                                    local Self = AdornGlow;
                                    Self:Colorpicker({
                                        Name = 'Glow Color';
                                        Flag = P .. 'ChamsAdornGlowColor';
                                        Default = Color3.fromRGB(94, 126, 232);
                                    });
                                end;
                            end;
                        end;

                        -- Self:Toggle({
                        --     Name = 'Model Sandboxing';
                        --     Flag = P .. 'ModelSandboxing';
                        -- });
                        -- local ModelSandbox = Self:Settings(P .. 'ModelSandboxing') do
                        --     local Self = ModelSandbox;
                        --     Self:Dropdown({
                        --         Name = 'Material';
                        --         Flag = P .. 'ModelMaterial';
                        --         Default = 'Neon';
                        --         Items = { 'None', 'Neon', 'Forcefield', 'Glass' };
                        --     });
                        --     Self:Slider({
                        --         Name = 'Reflectance';
                        --         Flag = P .. 'ModelReflectance';
                        --         Min = 0;
                        --         Max = 1;
                        --         Step = 0.001;
                        --         Default = 0;
                        --     });
                        --     Self:Slider({
                        --         Name = 'Reflectance Multiplier';
                        --         Flag = P .. 'ModelReflectanceMul';
                        --         Min = 0;
                        --         Max = 100;
                        --         Step = 1;
                        --         Default = 1;
                        --     });
                        --     Self:Colorpicker({
                        --         Name = 'Model Color';
                        --         Flag = P .. 'ModelColor';
                        --         Default = Color3.fromRGB(94, 126, 232);
                        --     });
                        -- end;

                        -- Self:Toggle({
                        --     Name = 'Armor Sandboxing';
                        --     Flag = P .. 'ArmorSandboxing';
                        -- });
                        -- local ArmorSandbox = Self:Settings(P .. 'ArmorSandboxing') do
                        --     local Self = ArmorSandbox;
                        --     Self:Dropdown({
                        --         Name = 'Material';
                        --         Flag = P .. 'ArmorMaterial';
                        --         Default = 'Forcefield';
                        --         Items = { 'None', 'Neon', 'Forcefield', 'Glass' };
                        --     });
                        --     Self:Slider({
                        --         Name = 'Reflectance';
                        --         Flag = P .. 'ArmorReflectance';
                        --         Min = 0;
                        --         Max = 1;
                        --         Step = 0.001;
                        --         Default = 0;
                        --     });
                        --     Self:Slider({
                        --         Name = 'Reflectance Multiplier';
                        --         Flag = P .. 'ArmorReflectanceMul';
                        --         Min = 0;
                        --         Max = 100;
                        --         Step = 1;
                        --         Default = 1;
                        --     });
                        --     Self:Colorpicker({
                        --         Name = 'Armor Color';
                        --         Flag = P .. 'ArmorColor';
                        --         Default = Color3.fromRGB(94, 126, 232);
                        --     });
                        -- end;
                        -- Self:Toggle({
                        --     Name = 'Show Through Walls',
                        --     Flag = P .. 'ModelShowThroughWalls',
                        -- });

                        Self:Toggle({
                            Name = 'Sound',
                            Flag = P .. 'Sound',
                        }):Colorpicker({
                            Name = 'Sound Color';
                            Flag = P .. 'SoundColor';
                            Default = Color3.fromRGB(255, 255, 255);
                        });

                        Self:Toggle({
                            Name = 'Flags';
                            Flag = P .. 'Flags';
                        });
                        local FlagsSettings = Self:Settings(P .. 'Flags') do
                            local Self = FlagsSettings;
                            Self:Dropdown({
                                Name = 'Flags';
                                Flag = P .. 'FlagList';
                                Multi = true;
                                Default = { 'Status', 'Visible' };
                                Items = { 'Status', 'Visible', 'Reloading', 'Aiming', 'Healing', 'Origin Shift', 'Target Shift', 'Cross Shift', 'Resolved' };
                            });
                            Self:Colorpicker({
                                Name = 'Status Color';
                                Flag = P .. 'FlagStatusColor';
                                Default = Color3.fromRGB(240, 0, 0);
                            });
                            Self:Colorpicker({
                                Name = 'Reloading Color';
                                Flag = P .. 'ReloadingColor';
                                Default = Color3.fromRGB(255, 170, 40);
                            });
                            Self:Colorpicker({
                                Name = 'Aiming Color';
                                Flag = P .. 'AimingColor';
                                Default = Color3.fromRGB(120, 200, 255);
                            });
                            Self:Colorpicker({
                                Name = 'Healing Color';
                                Flag = P .. 'HealingColor';
                                Default = Color3.fromRGB(80, 230, 120);
                            });
                            Self:Colorpicker({
                                Name = 'Origin Shift Color';
                                Flag = P .. 'OriginShiftFlagColor';
                                Default = Color3.fromRGB(255, 123, 8);
                            });
                            Self:Colorpicker({
                                Name = 'Target Shift Color';
                                Flag = P .. 'TargetShiftFlagColor';
                                Default = Color3.fromRGB(112, 255, 247);
                            });
                            Self:Colorpicker({
                                Name = 'Resolved Color';
                                Flag = P .. 'ResolvedFlagColor';
                                Default = Color3.fromRGB(190, 120, 255);
                            });
                        end;
                    end;
                end;
                CreateESP(Section.Players, '');
                CreateESP(Section.AI, 'AI');
            end;
            do --// Misc
                local Master  = Misc:Section('Master', 'Left');
                local Items   = Misc:Section('Items', 'Left');
                local World   = Misc:Section('World', 'Left');
                local Ores    = Misc:Section('Ores', 'Right');
                local Animals = Misc:Section('Animals', 'Right');

                Master:Toggle({
                    Name = 'Enabled',
                    Flag = 'MiscEnabled',
                }):Keybind({ Name = 'Misc ESP', Flag = 'MiscEnabledBind' });
                Master:Toggle({ Name = 'FOV Based', Flag = 'FOVBased' });
                local FOVSettings = Master:Settings('FOVBased') do
                    FOVSettings:Slider({
                        Name = 'Radius',
                        Flag = 'FOVBasedRadius',
                        Min = 5,
                        Max = 360,
                        Default = 20,
                        Step = 1,
                        Suffix = '°',
                    });
                end;

                local function AddMisc(Sec, Name, Flag, DefColor, MaxD, DefD)
                    Sec:Toggle({
                        Name = Name,
                        Flag = Flag .. 'Enabled',
                    }):Colorpicker({
                        Name = Name .. ' Color',
                        Flag = Flag .. 'Color',
                        Default = DefColor,
                    });
                    local S = Sec:Settings(Flag .. 'Enabled') do
                        S:Slider({
                            Name = 'Distance',
                            Flag = Flag .. 'MaxDistance',
                            Min = 1,
                            Max = MaxD,
                            Default = DefD,
                            Step = 1,
                            Suffix = ' m',
                        });
                        if Name == 'Drops' then
                            local Filter = S:Dropdown({
                                Name = 'Filter',
                                Flag = Flag .. 'Filter',
                                Multi = true,
                                Items = {
                                    'Weapons',
                                    'Armor',
                                    'Components',
                                    'Resources',
                                    'Misc',
                                },
                            });
                            local Settings = S:Settings(Filter.Weapons) do
                                Settings:Toggle({
                                    Name = 'Show attachments',
                                    Flag = Flag .. 'ShowAttachments',
                                });
                                Settings:Toggle({
                                    Name = 'Show Durability',
                                    Flag = Flag .. 'ShowDurability',
                                });
                            end;
                        end;
                    end;
                end;

                AddMisc(Items, 'Drops', 'Drops', Color3.fromRGB(255, 255, 255), 2000, 1000);
                AddMisc(Items, 'Wool', 'Wool', Color3.fromRGB(240, 240, 240), 1000, 500);

                AddMisc(World, 'Airdrop', 'Airdrop', Color3.fromRGB(255, 215, 0), 3000, 1500);
                AddMisc(World, 'Flycopter', 'Salvaged Flycopter', Color3.fromRGB(255, 170, 0), 3000, 1500);
                AddMisc(World, 'Body Bag', 'Body Bag', Color3.fromRGB(120, 120, 120), 3000, 1500);
                AddMisc(World, 'Auto Turret', 'Auto Turret', Color3.fromRGB(255, 60, 60), 3000, 1500);
                AddMisc(World, 'Shotgun Turret', 'Shotgun Turret', Color3.fromRGB(255, 100, 100), 3000, 1500);

                AddMisc(Ores, 'Stone', 'Stone', Color3.fromRGB(150, 150, 150), 3000, 1000);
                AddMisc(Ores, 'Metal', 'Metal', Color3.fromRGB(180, 180, 200), 3000, 1000);
                AddMisc(Ores, 'Sulfur', 'Phosphate', Color3.fromRGB(255, 220, 0), 3000, 1000);

                AddMisc(Animals, 'Wolf', 'Wolf', Color3.fromRGB(200, 200, 200), 2000, 1000);
                AddMisc(Animals, 'Bear', 'Bear', Color3.fromRGB(120, 70, 40), 2000, 1000);
                AddMisc(Animals, 'Deer', 'Deer', Color3.fromRGB(170, 120, 80), 2000, 1000);
                AddMisc(Animals, 'Boar', 'Boar', Color3.fromRGB(90, 60, 40), 2000, 1000);
            end;
            do --// World
                local Lighting = game:GetService('Lighting');
                local Terrain = Cache.Workspace:FindFirstChildOfClass('Terrain');
                local Clouds = Terrain and Terrain:FindFirstChild('Clouds');
                local Atmosphere = Lighting:FindFirstChildOfClass('Atmosphere');
                local Bloom = Lighting:FindFirstChildOfClass('BloomEffect') or Instance.new('BloomEffect', Lighting);
                local SunRays = Lighting:FindFirstChildOfClass('SunRaysEffect') or Instance.new('SunRaysEffect', Lighting);

                local DefaultAmbient = Lighting.Ambient;
                local DefaultOutdoorAmbient = Lighting.OutdoorAmbient;
                local DefaultBrightness = Lighting.Brightness;
                local DefaultClockTime = Lighting.ClockTime;
                local DefaultFogStart = Lighting.FogStart;
                local DefaultFogEnd = Lighting.FogEnd;
                local OldDensity = (Clouds and Clouds.Density) or 0.5;
                local OldCover = (Clouds and Clouds.Cover) or 0.5;
                local OldCloudColor = (Clouds and Clouds.Color) or Color3.fromRGB(255, 255, 255);
                local OldFogDensity = (Atmosphere and Atmosphere.Density) or 0.3;
                local OldFogColor = (Atmosphere and Atmosphere.Color) or Color3.fromRGB(255, 255, 255);
                local OldFogHaze = (Atmosphere and Atmosphere.Haze) or 0;
                local OldFogGlare = (Atmosphere and Atmosphere.Glare) or 0;

                local SkyboxName = 'skyboxzzzz';
                local Skyboxes = {
                    ['Starry Sky'] = {
                        CelestialBodiesShown = true,
                        MoonAngularSize = 11,
                        MoonTextureId = 'http://www.roblox.com/asset/?id=6444320592',
                        SkyboxBk = 'http://www.roblox.com/asset/?id=6444884337',
                        SkyboxDn = 'http://www.roblox.com/asset/?id=6444884785',
                        SkyboxFt = 'http://www.roblox.com/asset/?id=6444884337',
                        SkyboxLf = 'http://www.roblox.com/asset/?id=6444884337',
                        SkyboxRt = 'http://www.roblox.com/asset/?id=6444884337',
                        SkyboxUp = 'http://www.roblox.com/asset/?id=6412503613',
                        SkyboxOrientation = NewVector3(0, 0, 0),
                        StarCount = 3000,
                        SunAngularSize = 11,
                        SunTextureId = 'http://www.roblox.com/asset/?id=6196665106',
                    },
                    ['Sunset'] = {
                        CelestialBodiesShown = true,
                        MoonAngularSize = 0,
                        MoonTextureId = '',
                        SkyboxBk = 'http://www.roblox.com/asset/?id=17901353811',
                        SkyboxDn = 'http://www.roblox.com/asset/?id=17901366771',
                        SkyboxFt = 'http://www.roblox.com/asset/?id=17901356262',
                        SkyboxLf = 'http://www.roblox.com/asset/?id=17901359687',
                        SkyboxRt = 'http://www.roblox.com/asset/?id=17901362326',
                        SkyboxUp = 'http://www.roblox.com/asset/?id=17901365106',
                        SkyboxOrientation = NewVector3(0, 0, 0),
                        StarCount = 3000,
                        SunAngularSize = 5,
                        SunTextureId = 'rbxasset://sky/sun.jpg',
                    },
                    ['Space Sky'] = {
                        CelestialBodiesShown = false,
                        MoonAngularSize = 11,
                        MoonTextureId = 'rbxasset://sky/moon.jpg',
                        SkyboxBk = 'http://www.roblox.com/asset/?id=16262356578',
                        SkyboxDn = 'http://www.roblox.com/asset/?id=16262358026',
                        SkyboxFt = 'http://www.roblox.com/asset/?id=16262360469',
                        SkyboxLf = 'http://www.roblox.com/asset/?id=16262362003',
                        SkyboxRt = 'http://www.roblox.com/asset/?id=16262363873',
                        SkyboxUp = 'http://www.roblox.com/asset/?id=16262366016',
                        SkyboxOrientation = NewVector3(0, 0, 0),
                        StarCount = 3000,
                        SunAngularSize = 21,
                        SunTextureId = 'rbxasset://sky/sun.jpg',
                    },
                    ['Lucid Dreams'] = {
                        CelestialBodiesShown = false,
                        MoonAngularSize = 11,
                        MoonTextureId = 'rbxasset://sky/moon.jpg',
                        SkyboxBk = 'rbxassetid://8508098796',
                        SkyboxDn = 'rbxassetid://8508103588',
                        SkyboxFt = 'rbxassetid://8508104949',
                        SkyboxLf = 'rbxassetid://8508107681',
                        SkyboxRt = 'rbxassetid://8508111092',
                        SkyboxUp = 'rbxassetid://8508112781',
                        SkyboxOrientation = NewVector3(0, 0, 0),
                        StarCount = 3000,
                        SunAngularSize = 21,
                        SunTextureId = 'rbxasset://sky/sun.jpg',
                    },
                    ['Planets'] = {
                        CelestialBodiesShown = true,
                        MoonAngularSize = 11,
                        MoonTextureId = 'rbxasset://sky/moon.jpg',
                        SkyboxBk = 'rbxassetid://15983968922',
                        SkyboxDn = 'rbxassetid://15983966825',
                        SkyboxFt = 'rbxassetid://15983965025',
                        SkyboxLf = 'rbxassetid://15983967420',
                        SkyboxRt = 'rbxassetid://15983966246',
                        SkyboxUp = 'rbxassetid://15983964246',
                        SkyboxOrientation = NewVector3(0, 0, 0),
                        StarCount = 3000,
                        SunAngularSize = 21,
                        SunTextureId = 'rbxasset://sky/sun.jpg',
                    },
                };
                local SkyboxProperties = {
                    'CelestialBodiesShown', 'MoonAngularSize', 'MoonTextureId',
                    'SkyboxBk', 'SkyboxDn', 'SkyboxFt', 'SkyboxLf', 'SkyboxRt', 'SkyboxUp',
                    'SkyboxOrientation', 'StarCount', 'SunAngularSize', 'SunTextureId',
                };
                local SkyboxKeys = {};
                for K in next, Skyboxes do SkyboxKeys[#SkyboxKeys + 1] = K; end;
                table.sort(SkyboxKeys);
                local SkyboxBase = NewVector3();
                local SkyboxDrift = NewVector3();
                local SkyboxOriginal, SkyboxCreated;
                local function CurrentSkybox()
                    local Sky = Lighting:FindFirstChild(SkyboxName);
                    if Sky and Sky:IsA('Sky') then return Sky; end;
                    return Lighting:FindFirstChildOfClass('Sky');
                end;
                local function CaptureSkybox(Sky)
                    if SkyboxOriginal then return; end;
                    local Snapshot = { Name = Sky.Name };
                    for _, Property in next, SkyboxProperties do
                        local Ok, Value = pcall(function() return Sky[Property]; end);
                        if Ok then Snapshot[Property] = Value; end;
                    end;
                    SkyboxOriginal = Snapshot;
                end;
                local function ApplySkybox(Name)
                    local Preset = Skyboxes[Name];
                    if not Preset then return; end;
                    local Sky = CurrentSkybox();
                    if Sky then
                        CaptureSkybox(Sky);
                    else
                        Sky = Instance.new('Sky');
                        SkyboxCreated = true;
                        Sky.Parent = Lighting;
                    end;
                    Sky.Name = SkyboxName;
                    for _, Property in next, SkyboxProperties do
                        local Value = Preset[Property];
                        if Value ~= nil then
                            pcall(function() Sky[Property] = Value; end);
                        end;
                    end;
                    SkyboxBase = Preset.SkyboxOrientation or NewVector3();
                    SkyboxDrift = NewVector3();
                end;
                local function RestoreSkybox()
                    local Sky = CurrentSkybox();
                    SkyboxDrift = NewVector3();
                    SkyboxBase = NewVector3();
                    if SkyboxCreated then
                        if Sky then Sky:Destroy(); end;
                        SkyboxCreated = nil;
                        SkyboxOriginal = nil;
                        return;
                    end;
                    if not (Sky and SkyboxOriginal) then return; end;
                    for _, Property in next, SkyboxProperties do
                        local Value = SkyboxOriginal[Property];
                        if Value ~= nil then
                            pcall(function() Sky[Property] = Value; end);
                        end;
                    end;
                    Sky.Name = SkyboxOriginal.Name;
                    SkyboxOriginal = nil;
                end;

                local Light = World:Section('Lighting', 'Left');
                local Atmo = World:Section('Atmosphere', 'Right');
                local Other = World:Section('Other', 'Right')

                local FB = Light:Toggle({ Name = 'Fullbright', Flag = 'Fullbright', Callback = function()
                    if not Flags['Fullbright'] then Lighting.Brightness = DefaultBrightness; end;
                end });
                FB:Settings():Slider({ Name = 'Brightness', Flag = 'Brightness', Min = 0, Max = 10, Default = 2, Step = 0.1 });

                Light:Toggle({ Name = 'Ambient', Flag = 'AmbienceEnabled', Callback = function()
                    if not Flags['AmbienceEnabled'] then Lighting.Ambient = DefaultAmbient; Lighting.OutdoorAmbient = DefaultOutdoorAmbient; end;
                end }):Colorpicker({ Name = 'Color', Flag = 'AmbienceColor' });

                local TimeT = Light:Toggle({ Name = 'Time Changer', Flag = 'TimeChanger', Callback = function()
                    if not Flags['TimeChanger'] then Lighting.ClockTime = DefaultClockTime; end;
                end });
                TimeT:Settings():Slider({ Name = 'Clock Time', Flag = 'Time', Min = 0, Max = 24, Default = 12, Step = 0.1 });

                local SunT = Light:Toggle({ Name = 'Sun Rays', Flag = 'SunRaysEnabled' });
                do
                    local S = SunT:Settings();
                    S:Slider({ Name = 'Intensity', Flag = 'SunIntensity', Min = 0, Max = 5, Default = 0.25, Step = 0.1 });
                    S:Slider({ Name = 'Spread', Flag = 'SunSpread', Min = 0, Max = 1, Default = 1, Step = 0.1 });
                end;

                local BloomT = Light:Toggle({ Name = 'Bloom', Flag = 'BloomEnabled' });
                do
                    local S = BloomT:Settings();
                    S:Slider({ Name = 'Intensity', Flag = 'BloomIntensity', Min = 0, Max = 1, Default = 1, Step = 0.1 });
                    S:Slider({ Name = 'Size', Flag = 'BloomSize', Min = 0, Max = 1000, Default = 1000, Step = 0.1 });
                    S:Slider({ Name = 'Threshold', Flag = 'BloomThreshold', Min = 0, Max = 2, Default = 0.36, Step = 0.1 });
                end;

                Atmo:Toggle({ Name = 'No Fog', Flag = 'NoFog', Callback = function()
                    if not Flags['NoFog'] then
                        Lighting.FogStart = DefaultFogStart;
                        Lighting.FogEnd = DefaultFogEnd;
                        if Atmosphere then
                            Atmosphere.Density = OldFogDensity;
                            Atmosphere.Haze = OldFogHaze;
                            Atmosphere.Glare = OldFogGlare;
                        end;
                    end;
                end });

                local FDT = Atmo:Toggle({ Name = 'Fog Density', Flag = 'ChangeFogDensity' });
                FDT:Settings():Slider({ Name = 'Density', Flag = 'FogDensity', Min = 0, Max = 1, Default = 0.5, Step = 0.1 });
                local FHT = Atmo:Toggle({ Name = 'Fog Haze', Flag = 'ChangeFogHaze' });
                FHT:Settings():Slider({ Name = 'Haze', Flag = 'FogHaze', Min = 0, Max = 1, Default = 0.5, Step = 0.1 });
                local FGT = Atmo:Toggle({ Name = 'Fog Glare', Flag = 'ChangeFogGlare' });
                FGT:Settings():Slider({ Name = 'Glare', Flag = 'FogGlare', Min = 0, Max = 1, Default = 0.5, Step = 0.1 });
                Atmo:Toggle({ Name = 'Fog Color', Flag = 'ChangeFogColor' }):Colorpicker({ Name = 'Color', Flag = 'FogColor' });

                local CDT = Atmo:Toggle({ Name = 'Cloud Density', Flag = 'ChangeCloudDensity' });
                CDT:Settings():Slider({ Name = 'Density', Flag = 'CloudDensity', Min = 0, Max = 1, Default = 0.5, Step = 0.1 });
                local CVT = Atmo:Toggle({ Name = 'Cloud Cover', Flag = 'ChangeCloudCover' });
                CVT:Settings():Slider({ Name = 'Cover', Flag = 'CloudCover', Min = 0, Max = 1, Default = 0.5, Step = 0.1 });
                Atmo:Toggle({ Name = 'Cloud Color', Flag = 'ChangeCloudColor' }):Colorpicker({ Name = 'Color', Flag = 'CloudColor' });

                local SkyT = Atmo:Toggle({ Name = 'Skybox', Flag = 'UseSkybox', Callback = function()
                    if Flags['UseSkybox'] then
                        ApplySkybox(Flags['SkyboxPreset'] or 'Starry Sky');
                    else
                        RestoreSkybox();
                    end;
                end });
                local SkySettings = SkyT:Settings() do
                    SkySettings:Dropdown({ Name = 'Preset', Flag = 'SkyboxPreset', Items = SkyboxKeys, Default = 'Starry Sky', Callback = function()
                        if Flags['UseSkybox'] then ApplySkybox(Flags['SkyboxPreset'] or 'Starry Sky'); end;
                    end });
                    local AnimateT = SkySettings:Toggle({ Name = 'Animate', Flag = 'SkyboxAnimate', Callback = function()
                        if not Flags['SkyboxAnimate'] then
                            SkyboxDrift = NewVector3();
                            local Sky = Flags['UseSkybox'] and CurrentSkybox();
                            if Sky then pcall(function() Sky.SkyboxOrientation = SkyboxBase; end); end;
                        end;
                    end });
                    local AnimateSettings = AnimateT:Settings() do
                        AnimateSettings:Slider({ Name = 'X Speed', Flag = 'SkyboxSpeedX', Min = -180, Max = 180, Default = 0, Step = 0.1 });
                        AnimateSettings:Slider({ Name = 'Y Speed', Flag = 'SkyboxSpeedY', Min = -180, Max = 180, Default = 10, Step = 0.1 });
                        AnimateSettings:Slider({ Name = 'Z Speed', Flag = 'SkyboxSpeedZ', Min = -180, Max = 180, Default = 0, Step = 0.1 });
                    end;
                end;

                Other:Toggle({
                    Name = 'Remove Grass',
                    Flag = 'RemoveGrass',
                    Callback = function(v)
                        sethiddenproperty(Workspace.Terrain, "Decoration", not v);
                    end,
                });

                Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function(Dt)
                    if not (Flags['UseSkybox'] and Flags['SkyboxAnimate']) then return; end;
                    local Sky = CurrentSkybox();
                    if not Sky then return; end;
                    local X = ToNumber(Flags['SkyboxSpeedX']) or 0;
                    local Y = ToNumber(Flags['SkyboxSpeedY']) or 0;
                    local Z = ToNumber(Flags['SkyboxSpeedZ']) or 0;
                    SkyboxDrift = NewVector3(
                        (SkyboxDrift.X + X * Dt) % 360,
                        (SkyboxDrift.Y + Y * Dt) % 360,
                        (SkyboxDrift.Z + Z * Dt) % 360
                    );
                    pcall(function() Sky.SkyboxOrientation = SkyboxBase + SkyboxDrift; end);
                end));

                local LightingActive = false;
                Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
                    local CloudsOn = Flags['ChangeCloudDensity'] or Flags['ChangeCloudCover'] or Flags['ChangeCloudColor'];
                    local FogOn = Flags['NoFog'] or Flags['ChangeFogDensity'] or Flags['ChangeFogColor']
                        or Flags['ChangeFogHaze'] or Flags['ChangeFogGlare'];
                    local EffectsOn = Flags['Fullbright'] or Flags['AmbienceEnabled'] or Flags['TimeChanger']
                        or Flags['SunRaysEnabled'] or Flags['BloomEnabled'];
                    local AnyOn = (CloudsOn or FogOn or EffectsOn) and true or false;
                    if not (AnyOn or LightingActive) then return; end;
                    LightingActive = AnyOn;

                    if Clouds then
                        local Density = (Flags['ChangeCloudDensity'] and Flags['CloudDensity']) or OldDensity;
                        if Clouds.Density ~= Density then Clouds.Density = Density; end;
                        local Cover = (Flags['ChangeCloudCover'] and Flags['CloudCover']) or OldCover;
                        if Clouds.Cover ~= Cover then Clouds.Cover = Cover; end;
                        local CC = Flags['CloudColor'];
                        local CloudColor = (Flags['ChangeCloudColor'] and type(CC) == 'table' and CC.Color) or OldCloudColor;
                        if Clouds.Color ~= CloudColor then Clouds.Color = CloudColor; end;
                    end;
                    if Atmosphere then
                        if Flags['NoFog'] then
                            if Lighting.FogStart ~= 999999 then Lighting.FogStart = 999999; end;
                            if Lighting.FogEnd ~= 999999 then Lighting.FogEnd = 999999; end;
                            if Atmosphere.Density ~= 0 then Atmosphere.Density = 0; end;
                            if Atmosphere.Offset ~= 0 then Atmosphere.Offset = 0; end;
                            if Atmosphere.Glare ~= 0 then Atmosphere.Glare = 0; end;
                            if Atmosphere.Haze ~= 0 then Atmosphere.Haze = 0; end;
                        else
                            local Density = (Flags['ChangeFogDensity'] and Flags['FogDensity']) or OldFogDensity;
                            if Atmosphere.Density ~= Density then Atmosphere.Density = Density; end;
                            local FC = Flags['FogColor'];
                            local FogColor = (Flags['ChangeFogColor'] and type(FC) == 'table' and FC.Color) or OldFogColor;
                            if Atmosphere.Color ~= FogColor then Atmosphere.Color = FogColor; end;
                            local Haze = (Flags['ChangeFogHaze'] and Flags['FogHaze']) or OldFogHaze;
                            if Atmosphere.Haze ~= Haze then Atmosphere.Haze = Haze; end;
                            local Glare = (Flags['ChangeFogGlare'] and Flags['FogGlare']) or OldFogGlare;
                            if Atmosphere.Glare ~= Glare then Atmosphere.Glare = Glare; end;
                        end;
                    end;
                    if Flags['Fullbright'] then
                        local Brightness = Flags['Brightness'] or 2;
                        if Lighting.Brightness ~= Brightness then Lighting.Brightness = Brightness; end;
                    end;
                    if Flags['AmbienceEnabled'] then
                        local Col = Flags['AmbienceColor'];
                        if type(Col) == 'table' then Col = Col.Color; end;
                        if typeof(Col) == 'Color3' then
                            if Lighting.Ambient ~= Col then Lighting.Ambient = Col; end;
                            if Lighting.OutdoorAmbient ~= Col then Lighting.OutdoorAmbient = Col; end;
                        end;
                    end;
                    if Flags['TimeChanger'] then
                        local ClockTime = Flags['Time'] or 12;
                        if Lighting.ClockTime ~= ClockTime then Lighting.ClockTime = ClockTime; end;
                    end;
                    local SunOn = Flags['SunRaysEnabled'] == true;
                    if SunRays.Enabled ~= SunOn then SunRays.Enabled = SunOn; end;
                    if SunOn then
                        local Intensity = Flags['SunIntensity'] or 0.25;
                        if SunRays.Intensity ~= Intensity then SunRays.Intensity = Intensity; end;
                        local Spread = Flags['SunSpread'] or 1;
                        if SunRays.Spread ~= Spread then SunRays.Spread = Spread; end;
                    end;
                    local BloomOn = Flags['BloomEnabled'] == true;
                    if Bloom.Enabled ~= BloomOn then Bloom.Enabled = BloomOn; end;
                    if BloomOn then
                        local Intensity = Flags['BloomIntensity'] or 0.5;
                        if Bloom.Intensity ~= Intensity then Bloom.Intensity = Intensity; end;
                        local Size = Flags['BloomSize'] or 24;
                        if Bloom.Size ~= Size then Bloom.Size = Size; end;
                        local Threshold = Flags['BloomThreshold'] or 1;
                        if Bloom.Threshold ~= Threshold then Bloom.Threshold = Threshold; end;
                    end;
                end));
            end;
            do --// Client
                local Section = Client:Section('Camera', 'LK');
                Section:Toggle({
                    Name = 'Third Person',
                    Flag = 'ThirdPerson',
                }):Keybind({
                    Name = 'Third Person',
                    Flag = 'ThirdPersonBind',
                });
                local Settings = Section:Settings('ThirdPerson') do
                    -- Settings:Toggle({
                    --     Name = 'Hide Viewmodel',
                    --     Flag = 'HideViewmodel',
                    -- });
                    Settings:Slider({
                        Name = 'Distance',
                        Flag = 'ThirdPersonDistance',
                        Max = 30,
                        Min = 1,
                        Decimals = 1,
                        Default = 1,
                    });
                    -- Settings:Toggle({
                    --     Name = 'Local Info',
                    --     Flag = 'LocalInfo',
                    -- });
                    -- local LocalSettings = Settings:Settings('LocalInfo') do
                    --     LocalSettings:Dropdown({
                    --         Name = 'Options',
                    --         Flag = 'LocalInfoOptions',
                    --         Multi = true,
                    --         Items = {
                    --             'Held Item',
                    --             'Hotbar',
                    --             'Health',
                    --             'Ammo',
                    --             -- 'Total Ammo'
                    --             'Status', -- ug, fakeangles, fakepos, packet choking, fakelag, flying, fakeduck, etc.
                    --             'Max Range',
                    --             'Visible to',
                    --             'Armorbar'
                    --         },
                    --     });
                    --     LocalSettings:Colorpicker({
                    --         Name = 'Held Item Color';
                    --         Flag = 'HeldItemColor';
                    --         Default = Color3.fromRGB(255, 255, 255);
                    --     });
                    --     LocalSettings:Colorpicker({
                    --         Name = 'Hotbar Color';
                    --         Flag = 'HotbarColor';
                    --         Default = Color3.fromRGB(255, 255, 255);
                    --     });
                    --     LocalSettings:Colorpicker({
                    --         Name = 'Health Color';
                    --         Flag = 'HealthColor';
                    --         Default = Color3.fromRGB(255, 255, 255);
                    --     });
                    --     LocalSettings:Colorpicker({
                    --         Name = 'Ammo Color';
                    --         Flag = 'AmmoColor';
                    --         Default = Color3.fromRGB(255, 255, 255);
                    --     });
                    --     LocalSettings:Colorpicker({
                    --         Name = 'Status Color';
                    --         Flag = 'StatusColor';
                    --         Default = Color3.fromRGB(255, 255, 255);
                    --     });
                    --     LocalSettings:Colorpicker({
                    --         Name = 'Max Range Color';
                    --         Flag = 'MaxRangeColor';
                    --         Default = Color3.fromRGB(255, 255, 255);
                    --     });
                    --     LocalSettings:Colorpicker({
                    --         Name = 'Visible To Color';
                    --         Flag = 'VisibleToColor';
                    --         Default = Color3.fromRGB(255, 255, 255);
                    --     });
                    --     LocalSettings:Colorpicker({
                    --         Name = 'Armorbar Color';
                    --         Flag = 'ArmorbarColor';
                    --         Default = Color3.fromRGB(255, 255, 255);
                    --     });
                    -- end;
                end;
                Section:Toggle({
                    Name = 'Modify FOV',
                    Flag = 'CustomFOV',
                    Callback = Fallen.UpdateFOV
                });
                local Settings = Section:Settings('CustomFOV') do
                    Settings:Slider({
                        Name = 'FOV',
                        Flag = 'FOVValue',
                        Max = 120,
                        Min = 60,
                        Decimals = 1,
                        Suffix = '°',
                        Callback = Fallen.UpdateFOV
                    });
                end;
                Section:Toggle({
                    Name = 'Zoom',
                    Flag = 'Zoom',
                    Callback = Fallen.UpdateFOV,
                }):Keybind({
                    Name = 'Zoom',
                    Flag = 'ZoomBind',
                    Callback = Fallen.UpdateFOV,
                });
                local Settings = Section:Settings('Zoom') do
                    Settings:Slider({
                        Name = 'Zoom Value',
                        Flag = 'ZoomValue',
                        Max = 120,
                        Min = 10,
                        Decimals = 1,
                        Suffix = '°',
                        Callback = Fallen.UpdateFOV,
                    });
                    Settings:Slider({
                        Name = 'Zoom Speed',
                        Flag = 'ZoomSpeed',
                        Max = 1,
                        Min = 0,
                        Step = 0.1,
                        Default = 0.1,
                    });
                end;
                Section:Toggle({
                    Name = 'Debug Camera',
                    Flag = 'DebugCamera',
                }):Keybind({
                    Name = 'Debug Camera',
                    Flag = 'DebugCameraBind',
                });
                local Settings = Section:Settings('DebugCamera') do
                    Settings:Slider({
                        Name = 'Debug Camera Speed',
                        Flag = 'DebugCameraSpeed',
                        Max = 20,
                        Min = 0,
                        Decimals = 1,
                        Default = 1,
                    });
                end;
                local ARViewport = (Cache.Workspace.CurrentCamera or Camera).ViewportSize;
                local ARMaxWidth = math.max(math.floor(ARViewport.X), 100);
                local ARMaxHeight = math.max(math.floor(ARViewport.Y), 100);
                -- Section:Toggle({
                --     Name = 'Aspect Ratio',
                --     Flag = 'AspectRatio',
                -- });
                -- local ARSettings = Section:Settings('AspectRatio') do
                --     ARSettings:Slider({
                --         Name = 'Width',
                --         Flag = 'AspectRatioWidth',
                --         Max = ARMaxWidth,
                --         Min = 100,
                --         Step = 10,
                --         Default = ARMaxWidth,
                --     });
                --     ARSettings:Slider({
                --         Name = 'Height',
                --         Flag = 'AspectRatioHeight',
                --         Max = ARMaxHeight,
                --         Min = 100,
                --         Step = 10,
                --         Default = ARMaxHeight,
                --     });
                -- end;
                Section:Toggle({
                    Name = 'Sandbox Player',
                    Flag = 'SandboxPlayer',
                }):Colorpicker({ Name = 'Color', Flag = 'SandboxPlayerColor' });
                local SandboxSettings = Section:Settings('SandboxPlayer') do
                    local Material = SandboxSettings:Dropdown({
                        Name = 'Material',
                        Flag = 'SandboxPlayerMaterial',
                        Items = {
                            'Forcefield',
                            'Neon',
                            'Glass',
                        },
                    });
                    local GlassSettings = Material:Settings('Glass') do
                        GlassSettings:Toggle({ Name = 'Reflectance', Flag = 'SandboxPlayerReflectance' });
                        local ReflectanceSettings = GlassSettings:Settings('SandboxPlayerReflectance') do
                            ReflectanceSettings:Slider({ Flag = 'SandboxPlayerReflectanceAmount', Max = 1, Min = 0, Step = 0.01, Default = 0 });
                        end;
                    end;
                end;
                local Section = Client:Section({'Viewmodel', 'Skins'}, 'Right');

                do --// Viewmodel
                    local Self = Section.Viewmodel;
                    local function CreateVMOption(name)
                        Self:Toggle({
                            Name = name,
                            Flag = 'VM'..name..'Enabled',
                        }):Colorpicker({ Name = 'Color', Flag = 'VM'..name..'Color' });
                        local Settings = Self:Settings('VM'..name..'Enabled') do
                            local Self = Settings;
                            if name ~= 'Arms' then
                                local Material = Self:Dropdown({
                                    Name = 'Material',
                                    Flag = 'VM'..name..'Material',
                                    Default = name == 'Arms' and 'Forcefield' or 'None',
                                    Items = { 'None', 'Forcefield', 'Neon', 'Glass', 'Plastic' },
                                });
                                local GlassSettings = Material:Settings('Glass') do
                                    GlassSettings:Toggle({ Name = 'Reflectance', Flag = 'VM'..name..'Reflectance' });
                                    local ReflectanceSettings = GlassSettings:Settings('VM'..name..'Reflectance') do
                                        ReflectanceSettings:Slider({ Flag = 'VM'..name..'ReflectanceAmount', Max = 1, Min = 0, Step = 0.01, Default = 0 });
                                    end;
                                end;
                            end;
                            Self:Dropdown({
                                Name = 'Textures',
                                Flag = 'VM'..name..'ForcefieldTexture',
                                Default = 'Scanning',
                                Items = { 'Web', 'Swirl', 'Checkers', 'CandyCane', 'Dots', 'Scanning', 'Bubbles', 'Player FF Texture', 'Shield Forcefield', 'Water', 'America', 'Rainbow', 'Akatsuki', 'None' },
                            });
                            Self:Toggle({ Name = 'Shading', Flag = 'VM'..name..'Shading' }):Colorpicker({ Name = 'Shading', Flag = 'VM'..name..'ShadingColor' });
                            local Settings = Self:Settings('VM'..name..'Shading') do
                                local Self = Settings;
                                Self:Slider({ Flag = 'VM'..name..'ShadingAmount', Max = 10, Min = 1, Step = 0.1, Default = 4.8 });
                            end;
                            Self:Toggle({ Name = 'Texture', Flag = 'VM'..name..'Texture' });
                            local Settings = Self:Settings('VM'..name..'Texture') do
                                local Self = Settings;
                                Self:Dropdown({
                                    Name = 'Texture',
                                    Flag = 'VM'..name..'TextureOption',
                                    Items = { 'Galaxy', 'Universe', 'Damascus', 'Israel' },
                                });
                                Self:Slider({ Flag = 'VM'..name..'TextureSpeed', Max = 1, Min = 0, Step = 0.01, Default = 1 });
                            end;
                        end;
                    end;
                    CreateVMOption('Arms');
                    CreateVMOption('Gloves');
                    CreateVMOption('Item');
                    CreateVMOption('Shirt');
                    Self:Toggle({ Name = 'Positon', Flag = 'VMPosition' });
                    local Settings = Self:Settings('VMPosition') do
                        local Self = Settings;
                        Self:Slider({ Name = 'X', Flag = 'PosX', Max = 5, Min = -5, Step = 0.1, Default = 0 });
                        Self:Slider({ Name = 'Y', Flag = 'PosY', Max = 5, Min = -5, Step = 0.1, Default = 0 });
                        Self:Slider({ Name = 'Z', Flag = 'PosZ', Max = 5, Min = -5, Step = 0.1, Default = 0 });
                        Self:Slider({ Name = 'Roll', Flag = 'PosRoll', Max = 360, Min = -360, Step = 1, Default = 0 });
                    end;

                    local VMShaders = {
                        Galaxy = 'rbxassetid://13726625670',
                        Universe = 'rbxassetid://16666870788',
                        Damascus = 'rbxassetid://17672592862',
                        Israel = 'rbxassetid://964998527',
                    };
                    local VMForcefieldTextures = {
                        Web = 'rbxassetid://301464986',
                        Swirl = 'rbxassetid://8133639623',
                        Checkers = 'rbxassetid://5790215150',
                        CandyCane = 'rbxassetid://6853532738',
                        Dots = 'rbxassetid://5830615971',
                        Scanning = 'rbxassetid://5843010904',
                        Bubbles = 'rbxassetid://1461576423',
                        ['Player FF Texture'] = 'rbxassetid://4494641460',
                        ['Shield Forcefield'] = 'rbxassetid://361073795',
                        Water = 'rbxasset://textures/water/normal_21.dds',
                        America = 'rbxassetid://936775406',
                        Rainbow = 'rbxassetid://252684207',
                        Akatsuki = 'rbxassetid://10913193650',
                        None = '',
                    };
                    local VMShader = VMForcefieldTextures.Scanning;
                    local VMWhite = Color3.new(1, 1, 1);
                    local VMTexFaces = { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right, Enum.NormalId.Top, Enum.NormalId.Bottom };
                    local VMScrollers = setmetatable({}, { __mode = 'k' });
                    local function ApplyVMScroll(Part, Cat, Image, Color)
                        for _, Face in next, VMTexFaces do
                            local T = Part:FindFirstChild('VMTex' .. Face.Name);
                            if not T then
                                T = Instance.new('Texture');
                                T.Name = 'VMTex' .. Face.Name;
                                T.Face = Face;
                                T.StudsPerTileU = 2;
                                T.StudsPerTileV = 2;
                                T.Parent = Part;
                            end;
                            if T.Texture ~= Image then T.Texture = Image; end;
                            T.Color3 = Color;
                            VMScrollers[T] = Cat;
                        end;
                    end;
                    local function ClearVMScroll(Part)
                        for _, Face in next, VMTexFaces do
                            local T = Part:FindFirstChild('VMTex' .. Face.Name);
                            if T then VMScrollers[T] = nil; T:Destroy(); end;
                        end;
                    end;
                    local function ApplyVMPart(Part, Cat)
                        local C = Flags['VM' .. Cat .. 'Color'];
                        local MatName = Flags['VM' .. Cat .. 'Material'];
                        if MatName == 'Forcefield' then MatName = 'ForceField'; end;
                        if MatName and MatName ~= 'None' then Part.Material = Enum.Material[MatName]; end;
                        Part.Color = (type(C) == 'table' and C.Color) or VMWhite;
                        Part.Transparency = (type(C) == 'table' and C.Transparency) or 0;
                        if MatName == 'Glass' and Flags['VM' .. Cat .. 'Reflectance'] then
                            Part.Reflectance = tonumber(Flags['VM' .. Cat .. 'ReflectanceAmount']) or 0;
                        else
                            Part.Reflectance = 0;
                        end;
                        if Cat == 'Arms' then
                            local SA = Part:FindFirstChildOfClass('SurfaceAppearance');
                            if SA then SA:Destroy(); end;
                        end;
                        if Part:IsA('MeshPart') then
                            if Flags['VM' .. Cat .. 'Texture'] and VMShaders[Flags['VM' .. Cat .. 'TextureOption']] then
                                Part.TextureID = '';
                                ApplyVMScroll(Part, Cat, VMShaders[Flags['VM' .. Cat .. 'TextureOption']], (type(C) == 'table' and C.Color) or VMWhite);
                            else
                                ClearVMScroll(Part);
                                if MatName == 'ForceField' then
                                    Part.TextureID = VMForcefieldTextures[Flags['VM' .. Cat .. 'ForcefieldTexture']] or VMShader;
                                elseif Part.Material == Enum.Material.SmoothPlastic or Part.Material == Enum.Material.Plastic or Part.Material == Enum.Material.Glass or Part.Material == Enum.Material.Neon then
                                    Part.TextureID = '';
                                end;
                            end;
                        end;
                        local Shade = Part:FindFirstChild('VMShade');
                        if Flags['VM' .. Cat .. 'Shading'] then
                            if not Shade then
                                Shade = Instance.new('Highlight');
                                Shade.Name = 'VMShade';
                                Shade.Adornee = Part;
                                Shade.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
                                Shade.OutlineTransparency = 1;
                                Shade.Parent = Part;
                            end;
                            local ShadeC = Flags['VM' .. Cat .. 'ShadingColor'];
                            Shade.FillColor = (type(ShadeC) == 'table' and ShadeC.Color) or VMWhite;
                            Shade.FillTransparency = -(tonumber(Flags['VM' .. Cat .. 'ShadingAmount']) or 4.8);
                        elseif Shade then
                            Shade:Destroy();
                        end;
                    end;
                    local function VMApply(Viewmodel)
                        if not (Viewmodel and Viewmodel:IsA('Model')) then return; end;
                        local Arms = Viewmodel:FindFirstChild('Arms');
                        if Arms then
                            for _, Part in next, Arms:GetDescendants() do
                                if Part:IsA('MeshPart') or Part:IsA('Part') then
                                    local PName = Part.Name;
                                    local Cat;
                                    if Flags['VMShirtEnabled'] and (PName == 'Sleeve' or PName == 'Armor') then Cat = 'Shirt';
                                    elseif Flags['VMGlovesEnabled'] and (PName == 'Glove' or PName == 'Wrap') then Cat = 'Gloves';
                                    elseif Flags['VMArmsEnabled'] and (PName == 'RightArm' or PName == 'LeftArm') then Cat = 'Arms'; end;
                                    if Cat and Part.Transparency < 1 then
                                        ApplyVMPart(Part, Cat);
                                    end;
                                end;
                            end;
                        end;
                        if Flags['VMItemEnabled'] then
                            local Weapon = Viewmodel:FindFirstChild('Weapon');
                            if Weapon then
                                for _, Part in next, Weapon:GetDescendants() do
                                    if Part:IsA('MeshPart') and Part.Transparency < 1 then
                                        ApplyVMPart(Part, 'Item');
                                    end;
                                end;
                            end;
                        end;
                    end;
                    do
                        local VMLast = 0;
                        Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
                            if not (Flags['VMArmsEnabled'] or Flags['VMShirtEnabled'] or Flags['VMGlovesEnabled'] or Flags['VMItemEnabled']) then return; end;
                            local Now = Tick();
                            if Now - VMLast < 0.2 then return; end;
                            VMLast = Now;
                            local VFXFolder = WorldVFX or Cache.Workspace:FindFirstChild('VFX');
                            if VFXFolder ~= WorldVFX then WorldVFX = VFXFolder; end;
                            local Folder = VFXFolder and (VMs or VFXFolder:FindFirstChild('VMs'));
                            if Folder ~= VMs then VMs = Folder; end;
                            if not Folder then return; end;
                            for _, VM in next, Folder:GetChildren() do
                                if VM:IsA('Model') then VMApply(VM); end;
                            end;
                        end));
                        local TexAccum = 0;
                        Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function(Dt)
                            if next(VMScrollers) == nil then return; end;
                            TexAccum = TexAccum + Dt;
                            if TexAccum < 0.05 then return; end;
                            local Step = TexAccum;
                            TexAccum = 0;
                            for T, Cat in next, VMScrollers do
                                if T.Parent then
                                    T.OffsetStudsV = (T.OffsetStudsV + Step * (tonumber(Flags['VM' .. Cat .. 'TextureSpeed']) or 1)) % 2;
                                else
                                    VMScrollers[T] = nil;
                                end;
                            end;
                        end));
                    end;

                    do --// Viewmodel Position
                        local OrigLocal = setmetatable({}, { __mode = 'k' });
                        local VMTables = {};
                        local VMOffsetVec = NewVector3();

                        local function GetGC()
                            table.clear(VMTables);
                            if type(getgc) ~= 'function' then return; end;
                            for _, Tbl in next, getgc(true) do
                                if type(Tbl) == 'table' and rawget(Tbl, 'Global') ~= nil then
                                    for Key, Val in next, Tbl do
                                        if type(Key) == 'string' and Key:sub(1, 5) == 'Local' and typeof(Val) == 'CFrame' then
                                            VMTables[#VMTables + 1] = Tbl;
                                            break;
                                        end;
                                    end;
                                end;
                            end;
                        end;

                        local WallbangOrigin = Fallen.WallbangOrigin;

                        local function ApplyVMOffset()
                            if Flags['VMPosition'] and not WallbangOrigin() then
                                local X = ToNumber(Flags['PosX']) or 0;
                                local Y = ToNumber(Flags['PosY']) or 0;
                                local Z = ToNumber(Flags['PosZ']) or 0;
                                local Skibidi = NewCFrame(X, Y, Z);
                                local Roll = math.rad(ToNumber(Flags['PosRoll']) or 0);
                                if Roll ~= 0 then Skibidi = Skibidi * CFrame.Angles(0, 0, Roll); end;
                                VMOffsetVec = NewVector3(X, Y, Z);
                                Fallen.VMAppliedOffset = VMOffsetVec;
                                for _, Tbl in next, VMTables do
                                    if not OrigLocal[Tbl] then OrigLocal[Tbl] = {}; end;
                                    for Key, Val in next, Tbl do
                                        if type(Key) == 'string' and Key:sub(1, 5) == 'Local' and typeof(Val) == 'CFrame' then
                                            if not OrigLocal[Tbl][Key] then OrigLocal[Tbl][Key] = Val; end;
                                            Tbl[Key] = OrigLocal[Tbl][Key] * Skibidi;
                                        end;
                                    end;
                                end;
                            else
                                VMOffsetVec = NewVector3();
                                Fallen.VMAppliedOffset = nil;
                                for Tbl, Originals in next, OrigLocal do
                                    for Key, Orig in next, Originals do
                                        if rawget(Tbl, Key) ~= nil then Tbl[Key] = Orig; end;
                                    end;
                                end;
                            end;
                        end;

                        local function CurrentVM()
                            local VFX = Cache.Workspace:FindFirstChild('VFX');
                            local Folder = VFX and VFX:FindFirstChild('VMs');
                            return Folder and Folder:GetChildren()[1];
                        end;

                        if type(getgc) == 'function' then
                            GetGC();
                            local LastOn, LastWB, LastX, LastY, LastZ, LastRoll;
                            Cache.RunService:BindToRenderStep('vmapply', Enum.RenderPriority.Camera.Value + 3, LPH_NO_VIRTUALIZE(function()
                                local On = Flags['VMPosition'] and true or false;
                                local WB = WallbangOrigin();
                                local X = ToNumber(Flags['PosX']) or 0;
                                local Y = ToNumber(Flags['PosY']) or 0;
                                local Z = ToNumber(Flags['PosZ']) or 0;
                                local Roll = ToNumber(Flags['PosRoll']) or 0;
                                local Changed = On ~= LastOn or WB ~= LastWB or X ~= LastX or Y ~= LastY or Z ~= LastZ or Roll ~= LastRoll;
                                if not Changed then return end;
                                LastOn, LastWB, LastX, LastY, LastZ, LastRoll = On, WB, X, Y, Z, Roll;
                                ApplyVMOffset();
                            end));
                        end;
                    end;
                end;

                do --// Skins
                    local Self = Section.Skins;
                    local SkinnableWeapons = {};
                    local SkinTypes = {};
                    local VMsFolder = Cache.ReplicatedStorage:FindFirstChild('VMs');
                    if VMsFolder then
                        for _, Item in next, VMsFolder:GetChildren() do
                            if Item:IsA('Folder') then
                                local SkinNames = {};
                                for _, Skin in next, Item:GetChildren() do
                                    if Skin:IsA('Model') then
                                        SkinNames[#SkinNames + 1] = Skin.Name;
                                    end;
                                end;
                                if #SkinNames > 1 then
                                    table.sort(SkinNames);
                                    SkinnableWeapons[#SkinnableWeapons + 1] = Item.Name;
                                    SkinTypes[Item.Name] = SkinNames;
                                end;
                            end;
                        end;
                    end;
                    table.sort(SkinnableWeapons);
                    local ItemImages = {};
                    if Items then
                        for _, Item in next, Items do
                            if type(Item) == 'table' and type(Item.Name) == 'string' and type(Item.Image) == 'table' then
                                ItemImages[Item.Name] = Item.Image;
                            end;
                        end;
                    end;
                    local function GetIcon(WeaponName, SkinName)
                        local Img = WeaponName and ItemImages[WeaponName];
                        if not Img then return ''; end;
                        return (SkinName and Img[SkinName]) or Img.Default or '';
                    end;

                    local DefaultWeapon = SkinnableWeapons[1];
                    local DefaultSkins = (DefaultWeapon and SkinTypes[DefaultWeapon]) or { 'Default' };
                    local DefaultSkin = DefaultSkins[1] or 'Default';

                    Self:Toggle({ Name = 'Enabled', Flag = 'Skinchanger' });
                    local Settings = Self:Settings('Skinchanger') do
                        local Preview = Settings:ImageLabel({ Name = 'Skin Preview', Ratio = 0.55, Image = GetIcon(DefaultWeapon, DefaultSkin) });
                        local SkinDropdown;
                        local WeaponDropdown = Settings:Dropdown({
                            Name = 'Weapon',
                            Flag = 'SkinPreviewWeapon',
                            Items = SkinnableWeapons,
                            Default = DefaultWeapon,
                            Callback = function(WeaponName)
                                local SkinList = SkinTypes[WeaponName] or { 'Default' };
                                local Choices = Flags['SkinChoices'];
                                local Chosen = (type(Choices) == 'table' and Choices[WeaponName]) or SkinList[1];
                                if SkinDropdown then
                                    SkinDropdown:SetOptions(SkinList);
                                    SkinDropdown:Set(Chosen);
                                end;
                                Preview.SetImage(GetIcon(WeaponName, Chosen));
                            end,
                        });
                        local Settings = WeaponDropdown:Settings() do
                            SkinDropdown = Settings:Dropdown({
                                Name = 'Skin',
                                Flag = 'SkinPreviewSkin',
                                Items = DefaultSkins,
                                Default = DefaultSkin,
                                Callback = function(SkinName)
                                    local Weapon = Flags['SkinPreviewWeapon'];
                                    local Choices = Flags['SkinChoices'];
                                    if type(Choices) ~= 'table' then Choices = {}; Flags['SkinChoices'] = Choices; end;
                                    if Weapon then Choices[Weapon] = SkinName; end;
                                    Preview.SetImage(GetIcon(Weapon, SkinName));
                                end,
                            });
                        end;
                    end;
                end;
            end;
        end;
        do --// Misc
            local Self = Window:Tab('Misc');
            local General = Self:Subtab('General');
            do --// General
                local Section = General:Section('Movement');
                Section:Toggle({
                    Name = 'Speedhack',
                    Flag = 'Speedhack',
                }):Keybind({ Name = 'Speedhack', Flag = 'SpeedhackBind' });
                local SpeedSettings = Section:Settings('Speedhack') do
                    SpeedSettings:Slider({
                        Name = 'Speed',
                        Flag = 'SpeedValue',
                        Min = 0,
                        Max = 40,
                        Default = 16,
                        Step = 1,
                    });
                end;
                Section:Toggle({
                    Name = 'Flight',
                    Flag = 'Flight',
                }):Keybind({ Name = 'Flight', Flag = 'FlightBind' });
                local FlightSettings = Section:Settings('Flight') do
                    FlightSettings:Slider({
                        Name = 'Flight Speed',
                        Flag = 'FlightSpeed',
                        Min = 1,
                        Max = 15,
                        Default = 6.5,
                        Step = 0.1,
                    });
                    FlightSettings:Toggle({
                        Name = 'Infinite Fly',
                        Flag = 'InfiniteFly',
                    });
                end;
                Section:Toggle({
                    Name = 'BunnyHop',
                    Flag = 'BHop',
                });
                Section:Toggle({
                    Name = 'Omnisprint',
                    Flag = 'Omnisprint',
                    Tooltip = 'Sprint in any direction',
                });
                Section:Toggle({
                    Name = 'Remove Fall Damage',
                    Flag = 'RemoveFallDamage',
                });
                local Section = General:Section('QoL', 'Right');
                Section:Button({
                    Name = 'Dump Backpack to Storage',
                    Callback = function() Fallen.DumpBackpack(); end,
                });
                Section:Button({
                    Name = 'Dump Inventory to Storage',
                    Callback = function() Fallen.DumpInventory(); end,
                });
                Section:Button({
                    Name = 'Sort Container',
                    Callback = function() Fallen.SortStorage(); end,
                });
                Section:Toggle({
                    Name = 'Modify Interactions',
                    Flag = 'ForceKeycardDoors',
                    Tooltip = 'Open keycard doors',
                    Callback = function(v) Fallen.ForceKeycardDoors(v); end,
                });
                -- Section:Toggle({
                --     Name = 'Instant Try Last Code',
                --     Flag = 'InstantLastCode',
                --     Callback = function(v) if Fallen.SetInstantLastCode then Fallen.SetInstantLastCode(v); end; end,
                -- });
                Section:Toggle({
                    Name = 'Auto Armor',
                    Flag = 'AutoArmor',
                });
                local Settings = Section:Settings('AutoArmor') do
                    Settings:Dropdown({
                        Name = 'Priority',
                        Flag = 'AutoArmorMode',
                        Default = 'Damage',
                        Items = { 'Damage', 'Radiation' },
                    });
                end;
                Section:Toggle({
                    Name = 'Auto Upgrade',
                    Flag = 'AutoUpgrade',
                });
                local Settings = Section:Settings('AutoUpgrade') do
                    Settings:Slider({
                        Name = 'Distance',
                        Flag = 'AutoUpgradeDistance',
                        Min = 5,
                        Max = 40,
                        Default = 20,
                        Step = 0.1,
                    });
                    Settings:Dropdown({
                        Name = 'Material',
                        Flag = 'AutoUpgradeMaterial',
                        Default = 'Wood',
                        Items = { 'Wood', 'Stone', 'Metal', 'Steel' },
                    });
                end;
                Section:Toggle({
                    Name = 'Autofarm',
                    Flag = 'Autofarm',
                }):Keybind({Name = 'Autofarm', Flag = 'AutofarmBind'});
                local Settings = Section:Settings('Autofarm') do
                    Settings:Dropdown({
                        Name = 'Farm',
                        Flag = 'AutofarmMode',
                        Default = 'Stone',
                        Items = { 'Stone', 'Metal', 'Sulfur', 'Trees' },
                    });
                    Settings:Slider({
                        Name = 'Speed',
                        Flag = 'AutofarmSpeed',
                        Min = 0,
                        Max = 40,
                        Step = 0.1,
                        Default = 28,
                    });
                end;
                local Section = General:Section('Exploits');
                Section:Toggle({
                    Name = 'Instant Loot',
                    Flag = 'InstantLoot',
                    Callback = function(v)
                        local QuickStackFunctions = (Fallen.ScanLootFuncs and Fallen.ScanLootFuncs()) or Fallen.StackFuncs or {}
				    	if #QuickStackFunctions > 0 then
				    		for _, FUNCTION in QuickStackFunctions do
				    			debug.setconstant(FUNCTION, 19, Flags['InstantLoot'] and 0 or 0.9) -- 0.9
				    			debug.setconstant(FUNCTION, 20, Flags['InstantLoot'] and 0 or 0.3) -- 0.3
				    			debug.setconstant(FUNCTION, 21, Flags['InstantLoot'] and 0 or 0.1) -- 0.1
				    		end
				    	end
                    end;
                });
                -- Section:Toggle({
                --     Name = 'Clear Walls',
                --     Flag = 'ClearWalls',
                --     Tooltip = 'Removes arena walls (combat server owner only)',
                -- }):Keybind({
                --     Name = 'Clear Walls',
                --     Flag = 'ClearWallsBind',
                --     Callback = function(Active)
                --         if Active ~= false and Flags['ClearWalls'] and CombatServerRemote then
                --             CombatServerRemote:FireServer('ClearWalls');
                --         end;
                --     end,
                -- });
                Section:Toggle({
                    Name = 'Silent Walk',
                    Flag = 'SilentWalk',
                });
                -- Section:Toggle({
                --     Name = 'Card Noclip',
                --     Flag = 'CardNoclip',
                --     Tooltip = 'Disables collisions for locked cardrooms / containers',
                -- });
                Section:Toggle({
                    Name = 'Invincible Mini',
                    Flag = 'InvincibleMini',
                });
                Section:Toggle({
                    Name = 'Remove Flycopter Sound',
                    Flag = 'RemoveFlycopterSound',
                });
                Section:Toggle({
                    Name = 'Remove Flycopter Damage',
                    Flag = 'RemoveFlycopterDamage',
                });
                Section:Toggle({
                    Name = 'Disable Shotgun Turrets',
                    Flag = 'DisableShotgunTurrets',
                });
                Section:Toggle({
                    Name = 'Disable Fire Damage',
                    Flag = 'DisableFireDamage',
                });
                Section:Toggle({
                    Name = 'Disable Spike Damage',
                    Flag = 'DisableSpikeDamage',
                });
                Section:Toggle({
                    Name = 'Instant Mini Turn',
                    Flag = 'InstantTurn',
                });
                -- Section:Toggle({
                --     Name = 'Fast Mini',
                --     Flag = 'FastMini',
                -- });
                -- Section:Toggle({
                --     Name = 'Fast Fly',
                --     Flag = 'FastFly',
                -- });
                Section:Toggle({
                    Name = 'Level Roll',
                    Flag = 'LevelRoll',
                });
                Section:Toggle({
                    Name = 'Less Flycopter Drag',
                    Flag = 'LessFlycopterDrag',
                });
                Section:Toggle({
                    Name = 'Instant Start Flycopter',
                    Flag = 'InstantStartFlycopter',
                });
                Section:Toggle({
                    Name = 'Remove Max Altitude',
                    Flag = 'RemoveMaxAltitude',
                });
                -- Section:Toggle({
                --     Name = 'Teleport Flycopter',
                --     Flag = 'TeleportFlycopter',
                -- });
                -- Section:Toggle({
                --     Name = 'Fast Boat',
                --     Flag = 'FastBoat',
                -- });
                -- local XRayToggle = Section:Toggle({
                    -- Name = 'XRay',
                    -- Flag = 'XRay',
                -- });
                -- XRayToggle:Keybind({ Name = 'XRay', Flag = 'XRayBind' });
                -- local XRaySettings = XRayToggle:Settings() do
                    -- XRaySettings:Dropdown({
                        -- Name = 'Targets',
                        -- Flag = 'XRayTargets',
                        -- Multi = true,
                        -- Default = { 'Bases' },
                        -- Items = { 'Bases', 'Monuments', 'Trees', 'Nodes', 'Arenas' },
                    -- });
                    -- XRaySettings:Slider({
                        -- Name = 'Transparency',
                        -- Flag = 'XRayTransparency',
                        -- Min = 0,
                        -- Max = 1,
                        -- Step = 0.05,
                        -- Default = 0.5,
                    -- });
                -- end;
                Section:Button({
                    Name = 'Teleport BTR',
                    Callback = function()
                        local Char = Client.Character;
                        local HRP = Char and Char:FindFirstChild('HumanoidRootPart');
                        if not HRP then return; end;
                        local Events = Cache.Workspace:FindFirstChild('Events');
                        local BTR = Events and Events:FindFirstChild('BTR');
                        if not (BTR and BTR:IsA('Model')) then return; end;
                        local Target = BTR:FindFirstChild('HumanoidRootPart');
                        local Hum = BTR:FindFirstChildOfClass('Humanoid');
                        if Target and Hum and Hum.Health > 0 then
                            Target.CFrame = HRP.CFrame;
                        end;
                    end,
                });
                -- Section:Button({
                --     Name = 'Teleport Boat',
                --     Callback = function()
                --         local Char = Client.Character;
                --         local HRP = Char and Char:FindFirstChild('HumanoidRootPart');
                --         if not HRP then return; end;
                --         local Boat;
                --         for _, v in next, Cache.Workspace:GetDescendants() do
                --             if v:IsA('VehicleSeat') and v:FindFirstAncestorOfClass('Model') and v.Occupant and v.Occupant.Parent == Char then
                --                 Boat = v:FindFirstAncestorOfClass('Model');
                --                 break;
                --             end;
                --         end;
                --         if Boat then
                --             local BRoot = Boat:FindFirstChild('HumanoidRootPart') or Boat.PrimaryPart;
                --             if BRoot then BRoot.CFrame = HRP.CFrame; end;
                --         end;
                --     end,
                -- });
                local MultiSection = General:Section({'Antiaim', 'Desync', 'Network'}, 'Right');
                local Section = MultiSection.Antiaim;
                Section:Toggle({
                    Name = 'Enabled',
                    Flag = 'AAEnabled',
                }):Keybind({Name = 'Antiaim', Flag = 'AntiaimBind'});

                local YawMode = Section:Dropdown({
                    Name = 'Yaw Mode',
                    Flag = 'AAYawMode',
                    Items = { 'Spin', 'Jitter', 'Rotation', '3Way', '5Way', 'Sway', 'Random' },
                });
                local S = YawMode:Settings('Spin') do
                    S:Slider({ Name = 'Spin Speed', Flag = 'AAYawSpinSpeed', Min = 1, Max = 720, Default = 90, Step = 1 });
                end;
                S = YawMode:Settings('Jitter') do
                    S:Slider({ Name = 'Jitter Delay', Flag = 'AAYawJitterDelay', Min = 0.01, Max = 1, Default = 0.2, Step = 0.01 });
                    S:Slider({ Name = 'Jitter Angle', Flag = 'AAYawJitterAngle', Min = 0, Max = 360, Default = 90, Step = 1 });
                end;
                S = YawMode:Settings('Rotation') do
                    S:Slider({ Name = 'Rotation Angle', Flag = 'AAYawRotationAngle', Min = 0, Max = 360, Default = 180, Step = 1 });
                end;
                S = YawMode:Settings('3Way') do
                    S:Slider({ Name = '3-Way Delay', Flag = 'AAYaw3WayDelay', Min = 0.01, Max = 1, Default = 0.2, Step = 0.01 });
                end;
                S = YawMode:Settings('5Way') do
                    S:Slider({ Name = '5-Way Delay', Flag = 'AAYaw5WayDelay', Min = 0.01, Max = 1, Default = 0.2, Step = 0.01 });
                end;
                S = YawMode:Settings('Sway') do
                    S:Slider({ Name = 'Value', Flag = 'AAYawSwayValue', Min = 1, Max = 180, Default = 90, Step = 1 });
                end;
                S = YawMode:Settings('Random') do
                    S:Slider({ Name = 'Random Delay', Flag = 'AAYawRandomDelay', Min = 0.01, Max = 1, Default = 0.2, Step = 0.01 });
                end;

                local ModeRef = Section:Dropdown({
                    Name = 'Target Reference',
                    Flag = 'AATargetRef',
                    Items = { 'At Target', 'Away Target', 'Custom' },
                });
                ModeRef:Settings('Custom'):Slider({
                    Name = 'Yaw',
                    Flag = 'AACustomYaw',
                    Min = -180,
                    Max = 180,
                    Default = 0,
                    Step = 1,
                });

                Section:Slider({
                    Name = 'Pitch',
                    Flag = 'AAPitch',
                    Min = -90,
                    Max = 90,
                    Default = -90,
                    Step = 0.1,
                });
                local Section = MultiSection.Desync;
                Section:Toggle({
                    Name = 'Fake Position',
                    Flag = 'FakePosition',
                    Tooltip = 'Spoof your replicated & server position',
                }):Keybind({Name = 'Fake Position', Flag = 'FakePositionBind'});
                Section:Toggle({
                    Name = 'Underground',
                    Flag = 'Underground',
                    -- Callback = function(v)

                    -- end;
                }):Keybind({Name = 'Underground', Flag = 'UndergroundBind'});
                -- Section:Toggle({
                --     Name = 'Fakeduck',
                --     Flag = 'Fakeduck',
                -- }):Keybind({Name = 'Fakeduck', Flag = 'FakeduckBind'});


                local Section = MultiSection.Network;
                Section:Toggle({
                    Name = 'Fakeangles',
                    Flag = 'Fakeangles',
                    Tooltip = 'May Invalid'
                }):Keybind({Name = 'Fakeangles', Flag = 'FakeanglesBind'});
                local FA = Section:Settings('Fakeangles'); do
                    FA:Slider({ Name = 'Yaw Offset', Flag = 'FakeAnglesYaw', Min = -180, Max = 180, Step = 1, Default = 90 });
                    FA:Slider({ Name = 'Update Rate', Flag = 'FakeAnglesRate', Min = 0, Max = 0.5, Step = 0.01, Default = 0.05, Suffix = 's' });
                    FA:Toggle({ Name = 'Visualize', Flag = 'FakeAnglesVisualize' }):Colorpicker({ Name = 'Color', Flag = 'FakeAnglesVisualizeColor' });
                    local FAVSettings = FA:Settings('FakeAnglesVisualize') do
                        local Self = FAVSettings;
                        local Material = Self:Dropdown({
                            Name = 'Material',
                            Flag = 'FakeAnglesVisualizeMaterial',
                            Default = 'Forcefield',
                            Items = { 'Forcefield', 'Neon', 'Glass' },
                        });
                        local GlassSettings = Material:Settings('Glass') do
                            GlassSettings:Toggle({ Name = 'Reflectance', Flag = 'FakeAnglesVisualizeReflectance' });
                            local ReflectanceSettings = GlassSettings:Settings('FakeAnglesVisualizeReflectance') do
                                ReflectanceSettings:Slider({ Flag = 'FakeAnglesVisualizeReflectanceAmount', Max = 1, Min = 0, Step = 0.01, Default = 0 });
                            end;
                        end;
                    end;
                end;
                -- Section:Toggle({
                --     Name = 'Fakeflick',
                --     Flag = 'Fakeflick',
                -- }):Keybind({Name = 'Fakeflick', Flag = 'FakeflickBind'});
                -- local FF = Section:Settings('Fakeflick'); do
                --     FF:Slider({ Name = 'Pitch Offset', Flag = 'FakeFlickPitch', Min = 1, Max = 90, Step = 1, Default = 60 });
                --     FF:Slider({ Name = 'Update Rate', Flag = 'FakeFlickRate', Min = 0, Max = 0.5, Step = 0.01, Default = 0.05 });
                --     FF:Toggle({ Name = 'Flick On Enemy Fire', Flag = 'FakeFlickOnFire', Default = true });
                -- end;
                Section:Toggle({
                    Name = 'Fakelag',
                    Flag = 'Fakelag',
                    Tooltip = 'May cause invalids',
                }):Keybind({Name = 'Fakelag', Flag = 'FakelagBind'});
                local FL = Section:Settings('Fakelag'); do
                    FL:Dropdown({ Name = 'Type', Flag = 'FakeLagType', Default = 'Instant', Items = { 'Instant', 'Smooth' } });
                    FL:Toggle({ Name = 'Smoothing', Flag = 'FakeLagSmoothing' });
                    FL:Slider({ Name = 'Smoothing Amount', Flag = 'FakeLagSmoothAmount', Min = 1, Max = 60, Step = 1, Default = 15 });
                    FL:Toggle({ Name = 'Auto Send', Flag = 'FakeLagAutosend' });
                    FL:Slider({ Name = 'Auto Send Length', Flag = 'FakeLagAutosendLength', Min = 0.05, Max = 2, Step = 0.05, Default = 0.3, Suffix = 's' });
                    FL:Slider({ Name = 'Loop Delay', Flag = 'FakeLagLoopDelay', Min = 0.01, Max = 0.2, Step = 0.01, Default = 0.03, Suffix = 's' });
                end;
                -- Section:Toggle({
                --     Name = 'Packet Choke',
                --     Flag = 'PacketChoke',
                -- }):Keybind({Name = 'Packet Choke', Flag = 'PacketChoke', Callback = function()
                --     Fallen.PacketChoke();
                -- end})
            end;
        end;
    end;
end;
rconsoleprint("UI loaded\n");
do --// Cheat
    do --// Caller Source
        local Info = debug and debug.info;
        Fallen.CallerHas = function(Name)
            if type(Info) == 'function' then
                for Level = 2, 10 do
                    local Ok, Src = pcall(Info, Level, 's');
                    if not Ok or type(Src) ~= 'string' then break; end;
                    if Src:find(Name, 1, true) then return true; end;
                end;
                return false;
            end;
            return tostring(debug.traceback()):find(Name, 1, true) ~= nil;
        end;
    end;
    do --// Remotes
        Fallen.Net = function(...)
            if type(Fallen.Network) ~= 'function' then return nil; end;
            return Fallen.Network(...);
        end;

        Fallen.FireRemote = function(Remote, ...)
            if typeof(Remote) ~= 'Instance' then return nil; end;
            return Remote:FireServer(...);
        end;
    end;
    do --// Functions
        Fallen.HitVisuals = {};
        Fallen.DamageNumbers = {};
        Fallen.RecentHits = setmetatable({}, { __mode = 'k' });
        Fallen.HitmarkerGui = NewInstance('ScreenGui');
        Fallen.HitmarkerGui.Name = '\0';
        Fallen.HitmarkerGui.IgnoreGuiInset = true;
        Fallen.HitmarkerGui.ResetOnSpawn = false;
        Fallen.HitmarkerGui.DisplayOrder = 1000;
        Fallen.HitmarkerGui.ZIndexBehavior = Enum.ZIndexBehavior.Global;
        Fallen.HitmarkerGui.Parent = (gethui and gethui()) or Cache.CoreGui;
        Fallen.FOV = Visuals and Visuals.CreateFOVCircle and Visuals:CreateFOVCircle();
        Fallen.SnaplineOutline = NewDrawing('Line');
        Fallen.SnaplineOutline.Visible = false;
        Fallen.SnaplineOutline.Color = NewColor3(0, 0, 0);
        Fallen.SnaplineOutline.Thickness = 3;
        Fallen.SnaplineOutline.Transparency = 1;
        Fallen.Snapline = NewDrawing('Line');
        Fallen.Snapline.Visible = false;
        Fallen.Snapline.Color = NewColor3(1, 1, 1);
        Fallen.Snapline.Thickness = 1;
        Fallen.Snapline.Transparency = 1;
        Fallen.IndicatorLabels = {};
        for _, Name in next, { 'Target Name', 'Target Status', 'Health', 'Remaining Ammo', 'Ragebot Status' } do
            local Label = NewInstance('TextLabel');
            Label.Name = Name;
            Label.Size = NewUDim2(0, 220, 0, 11);
            Label.BackgroundTransparency = 1;
            Label.FontFace = (Library and Library.Fonts and Library.Fonts.title) or (Draw and Draw.Fonts and Draw.Fonts.SmallestPixel);
            Label.Text = '';
            Label.TextColor3 = NewColor3(1, 1, 1);
            Label.TextSize = 9;
            Label.TextStrokeTransparency = 0;
            Label.AnchorPoint = NewVector2(0.5, 0);
            Label.TextXAlignment = Enum.TextXAlignment.Center;
            Label.TextYAlignment = Enum.TextYAlignment.Top;
            Label.Visible = false;
            Label.Parent = Fallen.HitmarkerGui;
            Fallen.IndicatorLabels[Name] = Label;
        end;

        do
            local Base = 'https://raw.githubusercontent.com/skinnedforcash/-vgkzdfhjzdffzdhk/main/files/';
            local Folder = 'Nhack/WeaponIcons';
            local Remap = { ['Nail Gun'] = 'Salvaged Nailgun' };
            local IconCache = {};
            pcall(function()
                if typeof(MakeFolder) == 'function' and typeof(IsFolder) == 'function' then
                    if not IsFolder('Nhack') then MakeFolder('Nhack'); end;
                    if not IsFolder(Folder) then MakeFolder(Folder); end;
                end;
            end);
            local function Fetch(File, Path)
                if typeof(IsFile) == 'function' and IsFile(Path) then
                    local ok, asset = pcall(GetCustomAsset, Path);
                    if ok and asset then return asset; end;
                end;
                if typeof(Request) ~= 'function' or typeof(WriteFile) ~= 'function' then return nil; end;
                local Url = Base .. tostring(File):gsub(' ', '%%20') .. '.png';
                local ok, res = pcall(Request, {
                    Url = Url,
                    Method = 'GET',
                    Headers = {
                        ['content-type'] = 'application/json',
                    },
                });
                if ok and type(res) == 'table' and res.StatusCode == 200 and res.Body then
                    pcall(WriteFile, Path, res.Body);
                    local ok2, asset = pcall(GetCustomAsset, Path);
                    if ok2 and asset then return asset; end;
                end;
                return nil;
            end;
            local IconPending = {};
            Fallen.WeaponIcon = function(Name)
                if type(Name) ~= 'string' or Name == '' then return nil; end;
                local Have = IconCache[Name];
                if Have ~= nil then return Have or nil; end;
                if IconPending[Name] then return nil; end;
                IconPending[Name] = true;
                task.spawn(function()
                    local File = Remap[Name] or Name;
                    local Ok, Asset = pcall(Fetch, File, Folder .. '/' .. File .. '.png');
                    IconCache[Name] = (Ok and Asset) or false;
                    IconPending[Name] = nil;
                end);
                return nil;
            end;
        end;

        Fallen.DmgNumber = LPH_NO_VIRTUALIZE(function(WorldPos, Damage)
            if not Flags['DamageNumbers'] or typeof(WorldPos) ~= 'Vector3' then return; end;
            local Label = NewInstance('TextLabel');
            Label.Size = NewUDim2(0, 200, 0, 14);
            Label.AnchorPoint = NewVector2(0.5, 0.5);
            Label.BackgroundTransparency = 1;
            Label.FontFace = (Library and Library.Fonts and Library.Fonts.title) or (Draw and Draw.Fonts and Draw.Fonts.SmallestPixel);
            Label.Text = tostring(Damage);
            Label.TextColor3 = NewColor3(1, 1, 1);
            Label.TextSize = 9;
            Label.TextStrokeTransparency = 0;
            Label.TextXAlignment = Enum.TextXAlignment.Center;
            Label.TextYAlignment = Enum.TextYAlignment.Center;
            Label.Visible = false;
            Label.Parent = Fallen.HitmarkerGui;
            Insert(Fallen.DamageNumbers, {
                StartedAt = Tick();
                WorldPos = WorldPos;
                Damage = Damage;
                Label = Label;
            });
        end);

        Fallen.HitpartImagePath = 'Nhack/Assets/hitpart-circle.png';
        Fallen.HitpartImageUrl = 'https://raw.githubusercontent.com/skinnedforcash/-vgkzdfhjzdffzdhk/main/files/circle.png';
        Fallen.HitpartImageFallback = 'rbxassetid://11446793122';

        Fallen.HitpartImage = LPH_NO_VIRTUALIZE(function(self)
            if type(self.HitpartImageAsset) == 'string' then
                return self.HitpartImageAsset;
            end;

            local Path = self.HitpartImagePath;
            if IsFile and WriteFile and (not IsFile(Path)) then
                pcall(function()
                    if MakeFolder and (not IsFolder or not IsFolder('Nhack')) then
                        pcall(MakeFolder, 'Nhack');
                    end;
                    if MakeFolder and (not IsFolder or not IsFolder('Nhack/Assets')) then
                        pcall(MakeFolder, 'Nhack/Assets');
                    end;
                    local Data;
                    pcall(function()
                        Data = game:HttpGet(self.HitpartImageUrl);
                    end);
                    if (type(Data) ~= 'string' or #Data <= 0) and Request then
                        local Response = Request({ Url = self.HitpartImageUrl, Method = 'GET' });
                        Data = Response and Response.Body;
                    end;
                    if type(Data) == 'string' and #Data > 0 then
                        WriteFile(Path, Data);
                    end;
                end);
            end;

            if GetCustomAsset and (not IsFile or IsFile(Path)) then
                local Ok, Asset = pcall(GetCustomAsset, Path);
                if Ok and type(Asset) == 'string' and Asset ~= '' then
                    self.HitpartImageAsset = Asset;
                    return Asset;
                end;
            end;

            self.HitpartImageAsset = self.HitpartImageFallback;
            return self.HitpartImageFallback;
        end);

        Fallen.HitpartVisualize = LPH_NO_VIRTUALIZE(function(self, Hit)
            if not Flags['HitpartVisualizer'] or typeof(Hit) ~= 'Instance' or not Hit:IsA('BasePart') then
                return;
            end;

            local Asset = self:HitpartImage();
            if not Asset then
                return;
            end;

            local Picker = Flags['HitpartVisualizerColor'];
            local Color = (Picker and Picker.Color) or (Library.AccentColor or Color3.fromRGB(152, 188, 255));
            local Alpha = Clamp((Picker and Picker.Transparency) or 0, 0, 1);
            local Marker = self.HitpartMarker;
            if not Marker or not Marker.Gui then
                local Gui = NewInstance('BillboardGui');
                Gui.Name = '\0';
                Gui.AlwaysOnTop = true;
                Gui.LightInfluence = 0;
                Gui.MaxDistance = 5000;
                Gui.Size = NewUDim2(0, 25, 0, 25);

                local Image = NewInstance('ImageLabel');
                Image.Name = '\0';
                Image.BackgroundTransparency = 1;
                Image.Size = NewUDim2(1, 0, 1, 0);
                Image.Parent = Gui;

                Marker = { Gui = Gui, Image = Image };
                self.HitpartMarker = Marker;
            end;

            local Cam = Camera or (Cache and Cache.Workspace and Cache.Workspace.CurrentCamera);
            local Dist = Cam and (Cam.CFrame.Position - Hit.Position).Magnitude or 0;
            local Size = Clamp(25 * (125 / Max(Dist, 125)), 10, 25);
            Marker.Gui.Adornee = Hit;
            Marker.Gui.Size = NewUDim2(0, Size, 0, Size);
            Marker.Gui.Parent = Hit;
            Marker.Image.Image = Asset;
            Marker.Image.ImageColor3 = Color;
            Marker.Image.ImageTransparency = Alpha;
            Marker.Image.Rotation = (Tick() * 180) % 360;
        end);

        Fallen.UpdateHitpartVisualizer = LPH_NO_VIRTUALIZE(function(self)
            local Part = (Targeting and Targeting.TargetPart and Targeting.TargetPart.Parent and Targeting.TargetPart)
                or (Targeting and Targeting.ManipulatedPart and Targeting.ManipulatedPart.Parent and Targeting.ManipulatedPart)
                or (self.Target and self.Target.Part and self.Target.Part.Parent and self.Target.Part)
                or (self.TargetPart and self.TargetPart.Parent and self.TargetPart);

            if Flags['HitpartVisualizer'] and Part then
                self:HitpartVisualize(Part);
            elseif self.HitpartMarker and self.HitpartMarker.Gui then
                self.HitpartMarker.Gui.Parent = nil;
            end;
        end);

        Fallen.KillEffectParticles = {
            Particles = {{ Texture = 'rbxassetid://11446793122', Transparency = {{0, 1}, {0.0997506, 0.38125}, {1, 1}}, Size = {{0, 0.3}, {1, 0.1}}, Squash = {{0, 0}, {0.75, 0}, {1, 0}}, Lifetime = {1, 1}, Speed = {20, 20}, RotSpeed = {-60, 60}, Rotation = {-180, 180}, SpreadAngle = {360, 360}, Acceleration = {0, 20, 0}, Brightness = 5, LightEmission = 1, LightInfluence = 0, Drag = 10, ZOffset = 0, TimeScale = 1, VelocityInheritance = 0, LockedToPart = true, Shape = 'Box', Orientation = 'VelocityParallel', EmissionDirection = 'Top', EmitCount = 30 }},
            Sparkles = {{ Texture = 'rbxassetid://298984512', Transparency = {{0, 0}, {0.0586035, 0.1}, {0.1, 0.5}, {0.15, 0}, {0.25, 0}, {0.3, 0.9}, {0.35, 0}, {0.45, 0}, {0.5, 0.9}, {0.55, 0}, {0.65, 0}, {0.7, 0.9}, {0.75, 0}, {0.85, 0}, {0.9, 0.75}, {0.95, 0.5}, {1, 1}}, Size = {{0, 0.125}, {0.0573566, 0.6875}, {1, 0}}, Squash = {{0, 0}, {1, 0}}, Lifetime = {2, 2}, Speed = {0.75, 1.1}, RotSpeed = {0, 0}, Rotation = {0, 0}, SpreadAngle = {180, 180}, Acceleration = {0, 0, 0}, Brightness = 1, LightEmission = 1, LightInfluence = 0, Drag = 0, ZOffset = 1, TimeScale = 1, VelocityInheritance = 0, LockedToPart = true, Shape = 'Box', Orientation = 'FacingCamera', EmissionDirection = 'Top', EmitCount = 9 }},
            Sparks = {{ Texture = 'rbxassetid://7587238412', Transparency = {{0, 0}, {0.5, 0}, {1, 1}}, Size = {{0, 0.5}, {1, 0.5}}, Squash = {{0, 0}, {1, 0}}, Lifetime = {1, 1}, Speed = {15, 15}, RotSpeed = {0, 0}, Rotation = {0, 0}, SpreadAngle = {360, 270}, Acceleration = {0, -50, 0}, Brightness = 1, LightEmission = 1, LightInfluence = 0, Drag = 0, ZOffset = 0, TimeScale = 1, VelocityInheritance = 0, LockedToPart = false, Shape = 'Box', Orientation = 'VelocityParallel', EmissionDirection = 'Top', EmitCount = 20 }},
        };

        Fallen.KillEffectSequence = LPH_NO_VIRTUALIZE(function(self, Points, Alpha, Scale)
            local Keypoints = {};
            for Index, Point in next, Points do
                Keypoints[Index] = NewNumberKeypoint(Point[1], Clamp(Alpha + (1 - Alpha) * (Point[2] * (Scale or 1)), 0, 1));
            end;
            Sort(Keypoints, function(A, B) return A.Time < B.Time; end);
            return NewNumberSequence(Keypoints);
        end);

        Fallen.KillEffectEmit = LPH_NO_VIRTUALIZE(function(self, Parent, Presets, Color, Alpha, SpeedScale)
            local Attachment = NewInstance('Attachment');
            Attachment.Parent = Parent;
            SpeedScale = Max(ToNumber(SpeedScale) or 1, 0);

            for _, Data in next, Presets do
                local Emitter = NewInstance('ParticleEmitter');
                Emitter.Texture = Data.Texture;
                Emitter.Color = NewColorSequence(Color);
                Emitter.Transparency = self:KillEffectSequence(Data.Transparency, Alpha);
                Emitter.Size = self:KillEffectSequence(Data.Size, 0, 1);
                Emitter.Squash = self:KillEffectSequence(Data.Squash, 0, 1);
                Emitter.Lifetime = NewNumberRange(Data.Lifetime[1], Data.Lifetime[2]);
                Emitter.Speed = NewNumberRange(Data.Speed[1] * SpeedScale, Data.Speed[2] * SpeedScale);
                Emitter.RotSpeed = NewNumberRange(Data.RotSpeed[1], Data.RotSpeed[2]);
                Emitter.Rotation = NewNumberRange(Data.Rotation[1], Data.Rotation[2]);
                Emitter.SpreadAngle = NewVector2(Data.SpreadAngle[1], Data.SpreadAngle[2]);
                Emitter.Acceleration = NewVector3(Data.Acceleration[1] * SpeedScale, Data.Acceleration[2] * SpeedScale, Data.Acceleration[3] * SpeedScale);
                Emitter.Brightness = Data.Brightness;
                Emitter.LightEmission = Data.LightEmission;
                Emitter.LightInfluence = Data.LightInfluence;
                Emitter.Drag = Data.Drag;
                Emitter.ZOffset = Data.ZOffset;
                Emitter.TimeScale = Data.TimeScale;
                Emitter.VelocityInheritance = Data.VelocityInheritance;
                Emitter.LockedToPart = Data.LockedToPart;
                Emitter.Shape = Enum.ParticleEmitterShape[Data.Shape];
                Emitter.Orientation = Enum.ParticleOrientation[Data.Orientation];
                Emitter.EmissionDirection = Enum.NormalId[Data.EmissionDirection];
                Emitter.Rate = 0;
                Emitter.Parent = Attachment;
                Emitter:Emit(Data.EmitCount);
            end;
        end);

        Fallen.KillEffectVisualize = LPH_NO_VIRTUALIZE(function(self, Position, Force, Char)
            if not ((Force or Flags['KillEffect']) and typeof(Position) == 'Vector3') then
                return;
            end;

            local Effect = Flags['KillEffectType'] or 'Particles';
            local Presets = self.KillEffectParticles[Effect] or self.KillEffectParticles.Particles;
            local Picker = Flags['KillEffectColor'];
            local Color = (Picker and Picker.Color) or (Library.AccentColor or Color3.fromRGB(152, 188, 255));
            local Alpha = Clamp((Picker and Picker.Transparency) or 0, 0, 1);
            local Life = Max(ToNumber(Flags['KillEffectLifetime']) or 1.5, 0.1);
            local Speed = Max(ToNumber(Flags['KillEffectSpeed']) or 1, 0);
            local Model = NewInstance('Model');
            Model.Name = '\0';
            Model.Parent = Cache.Workspace:FindFirstChild('VFX') or Cache.Workspace;

            if Effect == 'Particles' and Char then
                for _, Child in next, Char:GetDescendants() do
                    if Child:IsA('BasePart') and Child.Transparency < 1 then
                        local Part = NewInstance('Part');
                        Part.Name = '\0';
                        Part.Anchored = true;
                        Part.CanCollide = false;
                        Part.CanQuery = false;
                        Part.CanTouch = false;
                        Part.Transparency = 1;
                        Part.Size = NewVector3(0.1, 0.1, 0.1);
                        Part.CFrame = Child.CFrame;
                        Part.Parent = Model;
                        self:KillEffectEmit(Part, Presets, Color, Alpha, Speed);
                    end;
                end;
            else
                local Part = NewInstance('Part');
                Part.Name = '\0';
                Part.Anchored = true;
                Part.CanCollide = false;
                Part.CanQuery = false;
                Part.CanTouch = false;
                Part.Transparency = 1;
                Part.Size = NewVector3(0.1, 0.1, 0.1);
                Part.CFrame = NewCFrame(Position);
                Part.Parent = Model;
                self:KillEffectEmit(Part, Presets, Color, Alpha, Speed);
            end;

            Delay(Life, function()
                pcall(function()
                    Model:Destroy();
                end);
            end);
        end);

        Fallen.CheckKillEffect = LPH_NO_VIRTUALIZE(function(self, Hit, Position)
            if not Flags['KillEffect'] or typeof(Hit) ~= 'Instance' then
                return;
            end;

            local Char = Hit:FindFirstAncestorOfClass('Model');
            local Humanoid = Char and Char:FindFirstChildOfClass('Humanoid');
            if not Humanoid then
                return;
            end;

            Delay(0.15, function()
                if Humanoid.Parent and (Humanoid.Health <= 0 or Humanoid:GetState() == Enum.HumanoidStateType.Dead) then
                    self.KillEffectHits = self.KillEffectHits or {};
                    local Now = Tick();
                    if (self.KillEffectHits[Humanoid] or 0) + 1 > Now then
                        return;
                    end;
                    self.KillEffectHits[Humanoid] = Now;
                    local Pos = (typeof(Position) == 'Vector3' and Position) or (Hit:IsA('BasePart') and Hit.Position);
                    if Pos then
                        self:KillEffectVisualize(Pos, false, Char);
                    end;
                end;
            end);
        end);

        Fallen.HitChamsLast = nil;

        Fallen.HitChamsParticle = LPH_NO_VIRTUALIZE(function(self, Parent, Color)
            local Emitter = NewInstance('ParticleEmitter');
            Emitter.Texture = 'rbxasset://textures/particles/smoke_main.dds';
            Emitter.Color = NewColorSequence(Color);
            Emitter.Transparency = NewNumberSequence({
                NewNumberKeypoint(0, 0.6),
                NewNumberKeypoint(0.3, 0.75),
                NewNumberKeypoint(1, 1),
            });
            Emitter.Size = NewNumberSequence({
                NewNumberKeypoint(0, 0.45),
                NewNumberKeypoint(1, 1.15),
            });
            Emitter.LightEmission = 1;
            Emitter.LightInfluence = 0;
            Emitter.Lifetime = NewNumberRange(0.4);
            Emitter.Rate = 35;
            Emitter.Speed = NewNumberRange(0);
            Emitter.SpreadAngle = NewVector2(180, 180);
            Emitter.RotSpeed = NewNumberRange(-30, 30);
            Emitter.EmissionDirection = Enum.NormalId.Top;
            Emitter.Drag = 5;
            Emitter.Parent = Parent;
        end);

        Fallen.HitChamsVisualize = LPH_NO_VIRTUALIZE(function(self, Hit, Position)
            if not Flags['HitChams'] or typeof(Hit) ~= 'Instance' then
                return;
            end;

            local Char = Hit:FindFirstAncestorOfClass('Model');
            if not (Char and Char:IsA('Model')) or Char == Client.Character then
                return;
            end;

            if Flags['HitChamsPlayersOnly'] ~= false and not Cache.Players:GetPlayerFromCharacter(Char) then
                return;
            end;

            local Style = Flags['HitChamsMaterial'] or 'ForceField';

            local Picker = Flags['HitChamsColor'];
            local Color = (Picker and Picker.Color) or (Library.AccentColor or Color3.fromRGB(152, 188, 255));
            local Transparency = Clamp((Picker and Picker.Transparency) or 0, 0, 1);

            Char.Archivable = true;
            local Clone = Char:Clone();
            Char.Archivable = false;
            if not Clone then
                return;
            end;

            if Flags['HitChamsOnlyLast'] and self.HitChamsLast then
                pcall(function()
                    self.HitChamsLast:Destroy();
                end);
            end;
            self.HitChamsLast = Clone;

            local Highlight = NewInstance('Highlight');
            Highlight.Name = '\0';
            Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
            Highlight.FillColor = Color;
            Highlight.OutlineColor = Color;
            Highlight.FillTransparency = Style == 'Particles' and Max(Transparency, 0.45) or 1;
            Highlight.OutlineTransparency = Transparency;
            Highlight.Parent = Clone;

            for _, Part in next, Clone:GetDescendants() do
                if Part:IsA('BasePart') then
                    Part.Anchored = true;
                    Part.CanCollide = false;
                    Part.CanQuery = false;
                    Part.CanTouch = false;
                    Part.CastShadow = false;
                    Part:ClearAllChildren();
                    if Part:IsA('MeshPart') then
                        Part.TextureID = '';
                    end;
                    if Style == 'Outline' then
                        Part.Transparency = 1;
                        local Box = NewInstance('SelectionBox');
                        Box.Name = '\0';
                        Box.LineThickness = 0.03;
                        Box.SurfaceTransparency = 1;
                        Box.Color3 = Color;
                        Box.Transparency = Transparency;
                        Box.Adornee = Part;
                        Box.Parent = Part;
                    elseif Style == 'Particles' then
                        Part.Transparency = 1;
                        self:HitChamsParticle(Part, Color);
                    else
                        Part.Color = Color;
                        Part.Material = Enum.Material[Style] or Enum.Material.ForceField;
                        Part.Transparency = Transparency;
                    end;
                elseif not Part:IsA('Highlight') then
                    pcall(function()
                        Part:Destroy();
                    end);
                end;
            end;

            Clone.Name = '\0';
            Clone.Parent = Cache.Workspace:FindFirstChild('VFX') or Cache.Workspace;
            Delay(Max(ToNumber(Flags['HitChamsLifetime']) or 1.5, 0.05), function()
                if self.HitChamsLast == Clone then
                    self.HitChamsLast = nil;
                end;
                for Step = 1, 10 do
                    local Alpha = Step / 10;
                    for _, Obj in next, Clone:GetDescendants() do
                        if Obj:IsA('BasePart') then
                            Obj.Transparency = Obj.Transparency + (1 - Obj.Transparency) * Alpha;
                        elseif Obj:IsA('SelectionBox') then
                            Obj.Transparency = Obj.Transparency + (1 - Obj.Transparency) * Alpha;
                        elseif Obj:IsA('Highlight') then
                            Obj.FillTransparency = Obj.FillTransparency + (1 - Obj.FillTransparency) * Alpha;
                            Obj.OutlineTransparency = Obj.OutlineTransparency + (1 - Obj.OutlineTransparency) * Alpha;
                        elseif Obj:IsA('ParticleEmitter') then
                            Obj.Rate = 0;
                        end;
                    end;
                    Wait(0.025);
                end;
                pcall(function()
                    Clone:Destroy();
                end);
            end);
        end);

        Fallen.ImpactPoint = LPH_NO_VIRTUALIZE(function(Position)
            if not Flags['ImpactPoints'] or typeof(Position) ~= 'Vector3' then return; end;
            local Picker = Flags['ImpactPointsColor'];
            local Color = (type(Picker) == 'table' and Picker.Color) or (Library.AccentColor or NewRGB(114, 111, 181));
            local Alpha = (type(Picker) == 'table' and ToNumber(Picker.Transparency)) or 0;
            local Size = Clamp(ToNumber(Flags['ImpactSize']) or 1, 0.1, 10) * 0.1;
            local Life = Max(ToNumber(Flags['ImpactLifetime']) or 1, 0.1);
            local Parent = Cache.Workspace:FindFirstChild('VFX') or Cache.Workspace;

            local Ok, Anchor, Adornment, Outline = pcall(function()
                local P = NewInstance('Part');
                P.Name = 'ImpactPoint';
                P.Anchored = true;
                P.CanCollide = false;
                P.CanQuery = false;
                P.CanTouch = false;
                P.CastShadow = false;
                P.Transparency = 1;
                P.Size = NewVector3(Size, Size, Size);
                P.CFrame = NewCFrame(Position);
                P.Parent = Parent;

                local A = NewInstance('BoxHandleAdornment');
                A.Name = 'ImpactCham';
                A.Adornee = P;
                A.Size = NewVector3(Size, Size, Size);
                A.Transparency = Clamp(Alpha + 0.5, 0, 1);
                A.AlwaysOnTop = true;
                A.ZIndex = 0;
                A.Color3 = Color;
                A.Parent = P;

                local S = NewInstance('SelectionBox');
                S.Adornee = P;
                S.SurfaceTransparency = 1;
                S.LineThickness = 0.01;
                S.Color3 = Color;
                S.Transparency = Alpha;
                S.Parent = P;

                return P, A, S;
            end);
            if not Ok or not Anchor then return; end;

            task.spawn(function()
                local Start = Tick();
                local BaseFill, BaseLine = Adornment.Transparency, Outline.Transparency;
                while Anchor.Parent do
                    local T = (Tick() - Start) / Life;
                    if T >= 1 then break; end;
                    local Grown = Size * (1 + T * 0.6);
                    pcall(function()
                        Anchor.Size = NewVector3(Grown, Grown, Grown);
                        Adornment.Size = NewVector3(Grown, Grown, Grown);
                        Adornment.Transparency = BaseFill + (1 - BaseFill) * T;
                        Outline.Transparency = BaseLine + (1 - BaseLine) * T;
                    end);
                    Cache.RunService.Heartbeat:Wait();
                end;
                pcall(Anchor.Destroy, Anchor);
            end);
        end);

        Fallen.HitResult = LPH_NO_VIRTUALIZE(function(self, Hit, Position)
            self:CheckKillEffect(Hit, Position);
            self:HitChamsVisualize(Hit, Position);

            local Hum;
            if typeof(Hit) == 'Instance' then
                local Char = Hit:FindFirstAncestorOfClass('Model');
                Hum = Char and Char:FindFirstChildOfClass('Humanoid');
                if Hum then Fallen.RecentHits[Hum] = Tick(); end;
            end;
            if Hum and Flags['HitSounds'] and Utils and Utils.Sound then
                local Asset = Utils.Sound:GetHitSound(Flags['HitSound']);
                if type(Asset) == 'string' and Asset ~= '' then
                    task.spawn(function()
                        local HitSound = Instance.new('Sound');
                        HitSound.SoundId = Asset;
                        HitSound.Volume = Clamp(ToNumber(Flags['HitVolume']) or 1, 0, 5);
                        HitSound.Parent = Cache.SoundService;
                        HitSound:Play();
                        task.delay(5, function() pcall(HitSound.Destroy, HitSound) end);
                    end);
                end;
            end;

            if Flags['HitEffects'] and typeof(Position) == 'Vector3' and Visuals and Visuals.CreateHitEffect then
                local Picker = Flags['HitEffectsColor'];
                local Color = (Picker and Picker.Color) or (Library.AccentColor or Color3.fromRGB(152, 188, 255));
                local Parent = Cache.Workspace:FindFirstChild('VFX') or Cache.Workspace;
                task.spawn(function()
                    pcall(Visuals.CreateHitEffect, Visuals, Parent, Flags['EffectType'] or 'Sparks', Color, Position, ToNumber(Flags['EffectLifetime']) or 1, 1);
                end);
            end;

            if Flags['Hitmarkers'] then
                Insert(Fallen.HitVisuals, {
                    StartedAt = Tick();
                    HitPart = Hit;
                    WorldPos = (typeof(Hit) == 'Instance' and Hit:IsA('BasePart') and Hit.Position) or Position;
                    Rotation = 0;
                    Expanded = false;
                });
            end;
        end);
    end;
    do --// Hooks
        local function TracerStyleName()
            local Style = Flags['TracerStyle'];
            if Style == 'Curved' then return 'Line'; end;
            return Style or 'Flat';
        end;

        local function TracerIsCurved()
            if Flags['TracerMode'] then return Flags['TracerMode'] == 'Curved'; end;
            return Flags['TracerStyle'] == 'Curved';
        end;

        local function TracerTravelSpeed()
            local Stats = Fallen.TracerStats;
            if Stats and (Tick() - (Stats.Time or 0)) <= 5 then
                local Speed = ToNumber(Stats.Speed);
                if Speed and Speed > 0 then return Speed; end;
            end;
            return 6500;
        end;

        local function BuildTracerPath(Origin, Info)
            if typeof(Origin) ~= 'Vector3' then return nil; end;
            Info = Info or {};
            local Dest = Info.Dest;
            if typeof(Dest) ~= 'Vector3' and typeof(Info.Direction) == 'Vector3' and Info.Direction.Magnitude > 0 then
                Dest = Origin + Info.Direction.Unit * 3500;
            end;
            if typeof(Dest) ~= 'Vector3' then return nil; end;
            if not TracerIsCurved() then return { Origin, Dest }; end;

            local Delta = Dest - Origin;
            local Distance = Delta.Magnitude;
            if Distance < 1 then return { Origin, Dest }; end;

            local Stats = Fallen.TracerStats;
            local Fresh = Stats and (Tick() - (Stats.Time or 0)) <= 5;
            local Mode = Flags['CurvedMode'] or 'To Target';
            local Steps = 32;
            local Points = {};

            if Mode == 'Follow Drop' then
                local Speed = ToNumber(Info.Speed) or (Fresh and ToNumber(Stats.Speed));
                local Scale = ToNumber(Info.Gravity) or (Fresh and ToNumber(Stats.Gravity)) or 0;
                if not Speed or Speed <= 0 or Scale == 0 then return { Origin, Dest }; end;
                local Flight = Distance / Speed;
                local Accel = NewVector3(0, -196.2 * Scale, 0);
                local Launch = (Delta - Accel * (0.5 * Flight * Flight)) / Flight;
                for I = 0, Steps do
                    local T = (I / Steps) * Flight;
                    Points[I + 1] = Origin + Launch * T + Accel * (0.5 * T * T);
                end;
            else
                local Aim = (Fresh and typeof(Stats.Launch) == 'Vector3' and Stats.Launch)
                    or (typeof(Info.Launch) == 'Vector3' and Info.Launch)
                    or nil;
                local Dir = (Aim and Aim.Magnitude > 0.01 and Aim.Unit) or Delta.Unit;
                local Straight = Distance * 0.55;
                if Straight > 220 then Straight = 220; end;
                local Control = Origin + Dir * Straight;
                for I = 0, Steps do
                    local F = I / Steps;
                    local G = 1 - F;
                    Points[I + 1] = (Origin * (G * G)) + (Control * (2 * G * F)) + (Dest * (F * F));
                end;
            end;

            Points[1] = Origin;
            Points[#Points] = Dest;
            return Points;
        end;

        local function DrawLineTracer(Parent, Points, Color, Alpha, Life, TravelSpeed)
            Fallen.CurvedTracerPool = Fallen.CurvedTracerPool or {};
            local TracerPool = Fallen.CurvedTracerPool;
            task.spawn(function()
                local Segs = {};
                pcall(function()
                    local function TakeAdornment()
                        local Obj = Remove(TracerPool);
                        if Obj and Obj.Parent then Obj.Parent = nil; end;
                        if not Obj then
                            Obj = NewInstance('LineHandleAdornment');
                            Obj.Adornee = Cache.Workspace.Terrain;
                            Obj.AlwaysOnTop = true;
                        end;
                        Obj.Length = 0;
                        Obj.Visible = false;
                        Obj.Transparency = Alpha;
                        Obj.Parent = Parent;
                        return Obj;
                    end;
                    for I = 1, #Points - 1 do
                        local A, B = Points[I], Points[I + 1];
                        local CF = NewCFrame(A, B);
                        local Len = (B - A).Magnitude;
                        local Outline = TakeAdornment();
                        Outline.CFrame = CF;
                        Outline.Thickness = 3.5;
                        Outline.Color3 = Color3.new(0, 0, 0);
                        Outline.ZIndex = 0;
                        local Fill = TakeAdornment();
                        Fill.CFrame = CF;
                        Fill.Thickness = 2;
                        Fill.Color3 = Color;
                        Fill.ZIndex = 1;
                        Segs[I] = { Outline = Outline, Fill = Fill, Len = Len };
                    end;
                    local Speed = ToNumber(TravelSpeed);
                    local Reach = {};
                    local Total = 0;
                    for I = 1, #Segs do
                        Total = Total + (Speed and Speed > 0 and (Segs[I].Len / Speed) or (1 / 20));
                        Reach[I] = Total;
                    end;
                    Total = Max(Total, 0.001);
                    local Start = Tick();
                    while true do
                        local E = Tick() - Start;
                        for I = 1, #Segs do
                            local Seg = Segs[I];
                            local Began = Reach[I - 1] or 0;
                            local Span = Reach[I] - Began;
                            local Frac = Span > 0 and Clamp((E - Began) / Span, 0, 1) or 1;
                            if Frac > 0 then
                                Seg.Fill.Length = Seg.Len * Frac;
                                Seg.Fill.Visible = true;
                            end;
                        end;
                        if E >= Total then break; end;
                        Cache.RunService.Heartbeat:Wait();
                    end;
                    for I = 1, #Segs do
                        local Seg = Segs[I];
                        Seg.Outline.Length = Seg.Len;
                        Seg.Fill.Length = Seg.Len;
                    end;
                    local Dur = Life > 0 and Life or 0.5;
                    local FStart = Tick();
                    while true do
                        local E = (Tick() - FStart) / Dur;
                        if E >= 1 then break; end;
                        local Tr = Alpha + (1 - Alpha) * E;
                        for I = 1, #Segs do
                            local Seg = Segs[I];
                            if Seg.Outline.Parent then Seg.Outline.Transparency = Tr; end;
                            if Seg.Fill.Parent then Seg.Fill.Transparency = Tr; end;
                        end;
                        Cache.RunService.Heartbeat:Wait();
                    end;
                end);
                for I = 1, #Segs do
                    if Segs[I].Outline then
                        Segs[I].Outline.Visible = false;
                        Segs[I].Outline.Parent = nil;
                        TracerPool[#TracerPool + 1] = Segs[I].Outline;
                    end;
                    if Segs[I].Fill then
                        Segs[I].Fill.Visible = false;
                        Segs[I].Fill.Parent = nil;
                        TracerPool[#TracerPool + 1] = Segs[I].Fill;
                    end;
                end;
            end);
        end;

        local ThrowRayParams;
        local ThrowIgnore = {};

        local function ThrowRaycast(From, To)
            local WS = Cache.Workspace;
            if not ThrowRayParams then
                ThrowRayParams = NewRayParams();
                ThrowRayParams.FilterType = Enum.RaycastFilterType.Exclude;
            end;
            Clear(ThrowIgnore);
            local Count = 0;
            for _, Object in next, {
                Client.Character,
                WS.CurrentCamera,
                WS:FindFirstChild('VFX'),
                WS:FindFirstChild('Drops'),
                WS:FindFirstChild('Plants'),
                WS:FindFirstChild('CameraRoot'),
            } do
                Count = Count + 1;
                ThrowIgnore[Count] = Object;
            end;
            ThrowRayParams.FilterDescendantsInstances = ThrowIgnore;
            local Delta = To - From;
            if Delta.Magnitude < 0.001 then return nil; end;
            for _ = 1, 3 do
                local Result = WS:Raycast(From, Delta, ThrowRayParams);
                if not Result then return nil; end;
                if not Fallen.RayPassthrough(Result.Instance) then return Result.Position; end;
                Count = Count + 1;
                ThrowIgnore[Count] = Result.Instance;
                ThrowRayParams.FilterDescendantsInstances = ThrowIgnore;
            end;
            return nil;
        end;

        local function ThrowTracerPath(Origin, Direction, Speed, GravityScale)
            if typeof(Origin) ~= 'Vector3' or typeof(Direction) ~= 'Vector3' then return nil; end;
            Speed = ToNumber(Speed) or 0;
            if Speed <= 0 or Direction.Magnitude < 0.001 then return nil; end;
            local Step = 1 / 60;
            local Gravity = NewVector3(0, 196.2 * (ToNumber(GravityScale) or 0), 0);
            local Velocity = Direction.Unit * Speed;
            local Position = Origin;
            local Points = { Origin };
            for _ = 1, 180 do
                local Next = Position + Velocity.Unit * (Speed * Step);
                local Impact = ThrowRaycast(Position, Next);
                if Impact then
                    Points[#Points + 1] = Impact;
                    break;
                end;
                Points[#Points + 1] = Next;
                Velocity = Velocity - Gravity * Step;
                Position = Next;
            end;
            if #Points < 2 then return nil; end;
            if not TracerIsCurved() then
                return { Points[1], Points[#Points] };
            end;
            return Points;
        end;

        local function EmitTracer(Points, TravelSpeed)
            if type(Points) ~= 'table' or #Points < 2 then return; end;
            local Picker = Flags['TracerColor'];
            local Color = (Picker and Picker.Color) or (Library.AccentColor or Color3.fromRGB(255, 70, 70));
            local Alpha = (Picker and Picker.Transparency) or 0;
            local Life = ToNumber(Flags['TracerLifetime']) or 1;
            local Parent = Cache.Workspace:FindFirstChild('VFX') or Cache.Workspace;
            local Style = TracerStyleName();
            if Style == 'Line' then
                DrawLineTracer(Parent, Points, Color, Alpha, Life, TravelSpeed);
            elseif Visuals and Visuals.BeamPath then
                task.spawn(function()
                    Visuals:BeamPath(Parent, Style, Color, Color, Alpha, Alpha, Life, Points, {
                        TravelSpeed = TravelSpeed,
                        TextureSpeed = 10,
                    });
                end);
            end;
        end;

        task.wait(0.5);
        if VFX and type(VFX.CreateProjectile) == 'function' then
            local Old = VFX.CreateProjectile;
            VFX.CreateProjectile = LPH_NO_VIRTUALIZE(function(self, ...)
                local Data = ...;
                if type(Data) == 'table' then
                    local FromVM = Fallen.CallerHas('ViewmodelController');
                    local RealShot = FromVM
                        and Data.StepFunction ~= 'FakeStepFunc'
                        and Data.HitFunction ~= 'FakeHitFunc'
                        and not tostring(Data.HitFunction):find('Ignore');
                    if not FromVM and Flags['Fakeflick'] and Flags['FakeFlickOnFire'] ~= false and Fallen.FakeFlick then
                        Fallen.FakeFlick(true);
                    end;
                    if not RealShot and Fallen.ThrowPending and (Tick() - Fallen.ThrowPending.T) < 0.4
                        and typeof(Data.Position) == 'Vector3' and typeof(Data.Speed) == 'number' and typeof(Data.Gravity) == 'number' then
                        local Cam = Cache.Workspace.CurrentCamera or Camera;
                        local CamPos = Cam and Cam.CFrame.Position;
                        if CamPos and (Data.Position - CamPos).Magnitude < 14 then
                            Fallen.ThrowStats = Fallen.ThrowStats or {};
                            Fallen.ThrowStats[Fallen.ThrowPending.W] = { Speed = Data.Speed, Gravity = Data.Gravity };
                            Fallen.ThrowPending = nil;
                            if Flags['BulletTracers'] and typeof(Data.Direction) == 'Vector3' then
                                EmitTracer(ThrowTracerPath(Data.Position, Data.Direction, Data.Speed, Data.Gravity), Data.Speed);
                            end;
                        end;
                    end;
                    if RealShot and typeof(Data.MaxRange) == 'number' and Data.MaxRange > 0 then
                        Fallen.WeaponRange = Data.MaxRange;
                    end;
                    if Fallen.BowActive and FromVM then
                        if not Fallen.BowReady then
                            return;
                        end;
                        Fallen.BowReady = false;
                        Fallen.LastBowShot = tick();
                    end;
                    if RealShot and FromVM and Flags['AAEnabled'] then
                        local AAChar = Client.Character;
                        local AAHRP = AAChar and AAChar:FindFirstChild('HumanoidRootPart');
                        if AAHRP then
                            local TPart = Targeting and Targeting.TargetPart;
                            local FaceTo;
                            if TPart and TPart.Parent then
                                FaceTo = TPart.Position;
                            else
                                FaceTo = AAHRP.Position + (Cache.Workspace.CurrentCamera or Camera).CFrame.LookVector * 100;
                            end;
                            local Flat = NewVector3(FaceTo.X - AAHRP.Position.X, 0, FaceTo.Z - AAHRP.Position.Z);
                            if Flat.Magnitude > 0.001 then
                                AAHRP.CFrame = NewCFrame(AAHRP.Position, AAHRP.Position + Flat);
                                Fallen.AALastShot = Tick();
                                Fallen.AAShotDir = Flat;
                            end;
                        end;
                    end;
                    local ScanPen = Targeting and (
                        (Flags['TargetShift'] and Targeting.ScannedPosition ~= nil)
                        or (Flags['Wallbang'] and Targeting.OriginIsWallbang and Targeting.ManipulatedOrigin ~= nil)
                    ) or false;
                    if RealShot and Targeting and Flags['TeleportPeek2'] and Targeting.ManipulatedOrigin and Targeting.TargetPart and not Targeting.OriginIsWallbang then
                        Targeting.LockedPos = Targeting.ManipulatedOrigin;
                        Targeting.LockedExpiry = tick() + 0.5;
                    end;
                    if Flags['RemoveRaycastRestrictions'] or ScanPen or (Flags['TeleportToBullet'] and Fallen.TPTBActive) then
                        if RealShot then
                            if Flags['TeleportToBullet'] and Fallen.TPTBActive
                                and Client.Character and Client.Character:FindFirstChild('HumanoidRootPart') then
                                Client.Character.HumanoidRootPart.CFrame = Mouse.Hit;
                            end;
                            if (Flags['RemoveRaycastRestrictions'] or ScanPen) and type(Data.Filters) == 'table' then
                                for _, V in next, Cache.Workspace:GetChildren() do
                                    if V:IsA('Folder') and V.Name ~= 'Military' and V.Name ~= 'Events' then
                                        local Skip = false;
                                        for _, C in next, V:GetChildren() do
                                            if C:IsA('Model') and (C.Name == 'Soldier' or C.Name == 'Brutus' or C.Name == 'Bruno' or C.Name == 'Boris' or C.Name == 'BTR') then
                                                Skip = true;
                                                break;
                                            end;
                                        end;
                                        if not Skip then
                                            Insert(Data.Filters, V);
                                        end;
                                    end;
                                end;
                                Insert(Data.Filters, Cache.Workspace.Terrain);
                            end;
                        end;
                    end;
                    local HasHit = type(Data.HitFunction) == 'function';
                    if RealShot and HasHit and not Data.FallenHitWrapped then
                        Data.FallenHitWrapped = true;
                        local OldHit = Data.HitFunction;
                        Data.HitFunction = function(...)
                            local H = { ... };
                            if Flags['AimAssist'] and Flags['AimAssistMethod'] == 'pSilent'
                                and Targeting and Targeting.TargetPart and Targeting.TargetPart.Parent
                                and typeof(Targeting.SilentHitPosition) == 'Vector3'
                                and (Tick() - (Targeting.SilentHitTime or 0)) <= 0.4
                                and (typeof(H[1]) ~= 'Instance' or not (H[1] == Targeting.TargetPart or IsDescendantOf(H[1], Targeting.TargetPart.Parent)))
                            then
                                H[1] = Targeting.TargetPart;
                                H[2] = Targeting.SilentHitPosition;
                            end;
                            local Impact = { Hit = H[1], Position = H[2], Time = tick() };
                            Fallen.LastImpact = Impact;
                            if Flags['DebugImpacts'] and typeof(H[1]) == 'Instance' then
                                pcall(function()
                                    local Part = H[1];
                                    local Owner = Part.Parent;
                                    if Owner and (Owner:FindFirstChildOfClass('Humanoid') or (Owner.Parent and Owner.Parent:FindFirstChildOfClass('Humanoid'))) then return; end;
                                    Fallen.ReportedBlockers = Fallen.ReportedBlockers or {};
                                    local Key = Part:GetFullName();
                                    if Fallen.ReportedBlockers[Key] then return; end;
                                    Fallen.ReportedBlockers[Key] = true;
                                    Fallen.LastBlocker = Part;
                                    local Detail = Part.ClassName;
                                    if Part:IsA('BasePart') then
                                        Detail = ('%s | Transparency %.2f | CanCollide %s | Group %s'):format(
                                            Part.ClassName, Part.Transparency, tostring(Part.CanCollide), tostring(Part.CollisionGroup));
                                    end;
                                    Library:Notify({ Text = ('[Impact] %s\n%s'):format(Key, Detail), Lifetime = 8 });
                                end);
                            end;
                            if Fallen.ImpactPoint then Fallen.ImpactPoint(H[2]); end;
                            if Fallen.HitResult and typeof(H[1]) == 'Instance' and typeof(H[2]) == 'Vector3' then
                                Impact.Fired = true;
                                Fallen:HitResult(H[1], H[2]);
                            end;
                            return OldHit(...);
                        end;
                    end;
                    if RealShot
                        and Flags['AimAssist']
                        and Flags['AimAssistMethod'] == 'pSilent'
                        and Targeting and Targeting.TargetPart and Targeting.TargetPart.Parent
                        and typeof(Data.Position) == 'Vector3'
                    then
                        local HitChance = ToNumber(Flags['AimAssistHitChance']) or 100;
                        if HitChance < 100 and math.random(1, 100) > HitChance then
                            return Old(self, ...);
                        end;
                        if Data.Terminate then Data.Terminate = nil; end;

                        do
                            local StartPosition = Data.Position or Data.PositionFirst or Camera.CFrame.Position;
                            local ManipPos = Targeting.ManipulatedOrigin;
                            local TargetPosition = Targeting.ScannedPosition or (Targeting.TargetPart and Targeting.TargetPart.Position);
                            local GunName = "none";
                            local Character = Client.Character;

                            if Character then
                                local VC = Character:FindFirstChild("ViewmodelController");
                                local IC = Character:FindFirstChild("InventoryController");
                                if VC and IC then
                                    local Ok, Inv = pcall(function() return IC.Fetch:Invoke(); end);
                                    local Equipped = VC:GetAttribute("Equipped");
                                    local EquippedData = Ok and Inv and Inv.Toolbar and Inv.Toolbar[Equipped];
                                    local Definition = EquippedData and EquippedData ~= 0 and Items and Items[EquippedData.ID];
                                    if Definition and ToolInfo and ToolInfo[Definition.Name] then GunName = Definition.Name; end;
                                end;
                                if GunName == "none" then
                                    for _, Model in next, Character:GetChildren() do
                                        if Model:IsA("Model") and Model.Name ~= "Hair" and Model.Name ~= "HolsterModel" and Model.PrimaryPart then
                                            if Model:FindFirstChild("Detail")
                                                or Model:FindFirstChild("Main")
                                                or Model:FindFirstChild("Handle")
                                                or Model:FindFirstChild("Attachments")
                                                or Model:FindFirstChild("ArrowAttach")
                                                or Model:FindFirstChild("Attach")
                                                then
                                                GunName = Model.Name;
                                                break;
                                            end;
                                        end;
                                    end;
                                end;
                            end;

                            local WeaponCfg = GunName ~= "none" and ToolInfo and ToolInfo[GunName] or nil;
                            local IsMeleeWeapon = WeaponCfg and (
                                type(rawget(WeaponCfg, 'Melee')) == 'table'
                                or (type(rawget(WeaponCfg, 'Weapon')) == 'table' and type(rawget(WeaponCfg.Weapon, 'ThrowInfo')) == 'table')
                            ) or false;
                            if IsMeleeWeapon and not Flags['IncludeMelee'] then
                                return Old(self, ...);
                            end;

                            local BulletSpeed = Data.Speed;
                            if Character
                                and Character.Parent
                                and ToolInfo
                                and ToolInfo[GunName]
                                and Character:FindFirstChild("InventoryController")
                                and Character:FindFirstChild("ViewmodelController")
                                then
                                local InvOk, Inv = pcall(function() return Character.InventoryController.Fetch:Invoke(); end);
                                if not InvOk then Inv = nil; end;
                                local Equipped = Character.ViewmodelController:GetAttribute("Equipped");
                                local Toolbar = Inv and Inv.Toolbar;
                                local EquippedData = Toolbar and Toolbar[Equipped];
                                local Ammo = EquippedData and EquippedData.Ammo;
                                local AmmoStats = Ammo and Items and Items[Ammo.ID] and Items[Ammo.ID].AmmoStats;
                                local Bullet = ToolInfo[GunName].Bullet;
                                if Bullet and Bullet.Speed then
                                    BulletSpeed = Bullet.Speed * (AmmoStats and AmmoStats.SpeedMult or 1);
                                end;
                            end;

                            local ShotOrigin = Camera.CFrame.Position;
                            local Distance = (ShotOrigin - TargetPosition).Magnitude;
                            local Gravity = Data.Gravity or 0;
                            local TimeToHit = typeof(BulletSpeed) == 'number' and BulletSpeed > 0 and (Distance / BulletSpeed) or 0;
                            local Drop = -0.5 * (Gravity * -196.2) * TimeToHit * TimeToHit;
                            if tostring(Drop):find("nan") then Drop = 0; end;
                            Fallen.LastPredictionPos = NewVector3(0, Drop, 0);

                            if Data.Terminate then Data.Terminate = nil; end;

                            if Targeting.ManipulatedOrigin
                                and not Targeting.OriginIsWallbang
                                and Fallen.ExtendedDesyncAllowed(GunName, WeaponCfg)
                            then
                                local Root = Client.Character and Client.Character:FindFirstChild('HumanoidRootPart');
                                local TPart = Targeting.TargetPart;
                                if Root and TPart and TPart.Parent then
                                    local Diff = ManipPos - Root.Position;
                                    local Dist = Diff.Magnitude;
                                    if Dist > Fallen.DesyncMaxReach then
                                        local Now = Tick();
                                        if (Now - (Fallen.LastManipDesync or 0)) > 0.05 then
                                            Fallen.LastManipDesync = Now;
                                            local DesyncPos = ManipPos - (Diff / Dist) * Fallen.DesyncMaxReach;
                                            local TargetPos = TPart.Position;
                                            pcall(function()
                                                local Fake = Fallen.ManipFake;
                                                Fake.Real = Root.CFrame;
                                                Fake.Pos = NewCFrame(DesyncPos, TargetPos);
                                                Fake.Until = Tick() + 0.15;
                                                Fake.Active = true;
                                            end);
                                        end;
                                    end;
                                end;
                            end;

                            local Hit;
                            if Targeting.TargetPart and Targeting.TargetPart.Parent then
                                local Shifted = Targeting.ScannedPosition ~= nil;
                                local BasePosition = Shifted and Targeting.TargetPart.Position or nil;
                                local Predict = Shifted and false or not Flags['InstantBullet'];
                                Hit = Fallen.SilentHitPosition(Targeting.TargetPart, BasePosition, Predict, Shifted);
                                Targeting.SilentHitPart = Targeting.TargetPart;
                                Targeting.SilentHitPosition = Hit;
                                Targeting.SilentHitTime = Tick();
                            end;
                            if Hit then
                                local Direction = (Hit - StartPosition).Unit;
                                local RedirectPosition = NewCFrame(StartPosition, Hit).Position;
                                if ManipPos then
                                    Direction = (Hit - ManipPos).Unit;
                                    RedirectPosition = NewCFrame(ManipPos, Hit).Position;
                                end;
                                Data.Position = RedirectPosition;
                                if Data.PositionFirst then Data.PositionFirst = RedirectPosition; end;
                                Data.DirectionFirst = Direction;
                                Data.Direction = Direction;
                                if Data.SavedVariables then
                                    Data.SavedVariables[1] = Direction * (Data.Speed or BulletSpeed or 0);
                                    Data.SavedVariables[2] = StartPosition;
                                end;
                            end;
                        end;
                    end;
                    if not HasHit and Flags['BulletTracers'] and Flags['ShowOthers']
                        and typeof(Data.Position) == 'Vector3' and typeof(Data.Direction) == 'Vector3' and Data.Direction.Magnitude > 0
                    then
                        EmitTracer(BuildTracerPath(Data.Position, {
                            Direction = Data.Direction,
                            Speed = Data.Speed,
                            Gravity = Data.Gravity,
                            Launch = Data.Direction,
                        }), (ToNumber(Data.Speed) or 0) > 0 and Data.Speed or 5500);
                    end;
                    if RealShot and Flags['BulletTracers']
                        and typeof(Data.Position) == 'Vector3' and typeof(Data.Direction) == 'Vector3' and Data.Direction.Magnitude > 0
                    then
                        local Origin = Data.Position;
                        local TraceDirection = Data.Direction.Unit;
                        if (not Origin or Origin.Magnitude < 0.01) or (not TraceDirection or TraceDirection.Magnitude < 0.01) then
                            local SafePos = Fallen.Origin() or Camera.CFrame.Position;
                            if SafePos then Origin = SafePos; TraceDirection = Camera.CFrame.LookVector; end;
                        end;
                        local TraceAimPosition;
                        local TraceSpeed = Data.Speed;
                        local TraceGravity = Data.Gravity or 0;
                        if Flags['InstantBullet'] then
                            local Character = Client.Character;
                            local GunName;
                            local AmmoStats;
                            if Character then
                                local VC = Character:FindFirstChild('ViewmodelController');
                                local IC = Character:FindFirstChild('InventoryController');
                                if VC and IC and IC:FindFirstChild('Fetch') then
                                    local Ok, Inv = pcall(function() return IC.Fetch:Invoke(); end);
                                    local Equipped = VC:GetAttribute('Equipped');
                                    local EquippedData = Ok and Inv and Inv.Toolbar and Inv.Toolbar[Equipped];
                                    local Definition = EquippedData and EquippedData ~= 0 and Items and Items[EquippedData.ID];
                                    if Definition then GunName = Definition.Name; end;
                                    local Ammo = EquippedData and EquippedData.Ammo;
                                    AmmoStats = Ammo and Items and Items[Ammo.ID] and Items[Ammo.ID].AmmoStats;
                                end;
                                if not GunName then
                                    for _, Model in next, Character:GetChildren() do
                                        if Model:IsA('Model') and Model.Name ~= 'Hair' and Model.Name ~= 'HolsterModel' and Model.PrimaryPart then
                                            if Model:FindFirstChild('Detail')
                                                or Model:FindFirstChild('Main')
                                                or Model:FindFirstChild('Handle')
                                                or Model:FindFirstChild('Attachments')
                                                or Model:FindFirstChild('ArrowAttach')
                                                or Model:FindFirstChild('Attach')
                                            then
                                                GunName = Model.Name;
                                                break;
                                            end;
                                        end;
                                    end;
                                end;
                            end;
                            local Original = GunName and ToolInfoCopy and ToolInfoCopy[GunName];
                            local Current = GunName and ToolInfo and ToolInfo[GunName];
                            local Bullet = Current and Current.Bullet;
                            TraceSpeed = ToNumber((Original and Original.Speed) or (Bullet and Bullet.Speed)) or TraceSpeed;
                            TraceGravity = ToNumber((Original and Original.Gravity) or (Bullet and Bullet.Gravity)) or TraceGravity;
                            if AmmoStats and ToNumber(AmmoStats.SpeedMult) then
                                TraceSpeed = TraceSpeed * ToNumber(AmmoStats.SpeedMult);
                            end;
                        end;
                        if Targeting and typeof(Targeting.SilentHitPosition) == 'Vector3'
                            and (Tick() - (Targeting.SilentHitTime or 0)) <= 0.2 then
                            TraceAimPosition = Targeting.SilentHitPosition;
                            if Flags['InstantBullet'] then
                                local Drop = Fallen.LastPredictionPos;
                                if typeof(Drop) ~= 'Vector3' then
                                    local Dist = (TraceAimPosition - Origin).Magnitude;
                                    local Time = TraceSpeed > 0 and (Dist / TraceSpeed) or 0;
                                    local Y = -0.5 * ((TraceGravity or 0) * -196.2) * Time * Time;
                                    if Y ~= Y then Y = 0; end;
                                    Drop = NewVector3(0, Y, 0);
                                end;
                                TraceAimPosition = TraceAimPosition + Drop;
                            end;
                            local ToPredicted = TraceAimPosition - Origin;
                            if ToPredicted:Dot(ToPredicted) > 0.01 then
                                TraceDirection = ToPredicted.Unit;
                            end;
                        end;
                        Fallen.TracerStats = {
                            Speed = TraceSpeed,
                            Gravity = TraceGravity,
                            Launch = Camera.CFrame.LookVector,
                            Time = Tick(),
                        };
                    end;
                end;
                return Old(self, ...);
            end);
        end;
        task.wait(0.5);
        if VFX and type(VFX.CheckCameraDistance) == 'function' then
            local OldCheck = VFX.CheckCameraDistance;
            VFX.CheckCameraDistance = LPH_NO_VIRTUALIZE(function(...)
                if Flags['AimAssist'] and Flags['AimAssistMethod'] == 'pSilent'
                    and Targeting and Targeting.TargetPart and Targeting.TargetPart.Parent then
                    return false;
                end;
                return OldCheck(...);
            end);
        end;
        task.wait(0.5);
        if type(getgc) == 'function' then
            for _, Tbl in next, getgc(true) do
                if type(Tbl) == 'table'
                    and type(rawget(Tbl, 'AttachmentStats')) == 'function'
                    and not rawget(Tbl, 'IsHooked')
                then
                    rawset(Tbl, 'IsHooked', true);
                    local OldAttachmentStats = rawget(Tbl, 'AttachmentStats');
                    rawset(Tbl, 'AttachmentStats', LPH_NO_VIRTUALIZE(function(...)
                        if not (Flags['InstantBullet'] or Flags['RemoveSpread'] or Flags['TargetShift']) then
                            return OldAttachmentStats(...);
                        end;
                        local Result = OldAttachmentStats(...);
                        if type(Result) ~= 'table' then
                            return Result;
                        end;
                        local FromVM = Fallen.CallerHas('ViewmodelController');
                        if FromVM then
                            if Flags['InstantBullet'] then
                                Result.SpeedMult = 100;
                            end;
                            if Flags['RemoveSpread'] then
                                Result.AimSpreadMult = -1;
                                Result.HipSpreadMult = -1;
                            end;
                            if Flags['TargetShift'] then
                                Result.HideTracer = true;
                            end;
                        end;
                        return Result;
                    end));
                end;
            end;
        end;
        task.wait(0.5);
        if VFX and type(VFX.CreateBlood) == 'function' then
            local Old = VFX.CreateBlood;
            VFX.CreateBlood = LPH_NO_VIRTUALIZE(function(self, Hit, Position, ...)
                local Impact = Fallen.LastImpact;
                local Local = Impact and (tick() - (Impact.Time or 0)) <= 0.35 and typeof(Hit) == 'Instance' and (
                    (typeof(Position) == 'Vector3' and typeof(Impact.Position) == 'Vector3' and (Impact.Position - Position).Magnitude <= 3)
                    or (typeof(Impact.Hit) == 'Instance' and (Hit == Impact.Hit or Hit:IsDescendantOf(Impact.Hit) or Impact.Hit:IsDescendantOf(Hit)))
                );
                if Local and Fallen.HitResult and not Impact.Fired then
                    Impact.Fired = true;
                    Fallen:HitResult(Hit, Position);
                end;
                if Local and Flags['BulletTracers'] and typeof(Position) == 'Vector3' then
                    local Origin = (Targeting and Targeting.ManipulatedOrigin)
                        or Fallen.Origin()
                        or (Fallen.BarrelPart and Fallen.BarrelPart:IsA('BasePart') and Fallen.BarrelPart.Position)
                        or Camera.CFrame.Position;
                    local Dest = (Targeting and typeof(Targeting.ScannedPosition) == 'Vector3' and Targeting.ScannedPosition) or Position;
                    EmitTracer(BuildTracerPath(Origin, { Dest = Dest }), TracerTravelSpeed());
                end;
                return Old(self, Hit, Position, ...);
            end);
        end;
        task.wait(0.5);
        if VFX and type(VFX.CreateHole) == 'function' then
            local Old = VFX.CreateHole;
            VFX.CreateHole = LPH_NO_VIRTUALIZE(function(self, Hit, Position, ...)
                local Impact = Fallen.LastImpact;
                local Local = Impact and (tick() - (Impact.Time or 0)) <= 0.35 and (
                    (typeof(Position) == 'Vector3' and typeof(Impact.Position) == 'Vector3' and (Impact.Position - Position).Magnitude <= 3)
                    or (typeof(Hit) == 'Instance' and typeof(Impact.Hit) == 'Instance' and (Hit == Impact.Hit or Hit:IsDescendantOf(Impact.Hit) or Impact.Hit:IsDescendantOf(Hit)))
                );
                if Local and Flags['BulletTracers'] and typeof(Position) == 'Vector3' then
                    local Origin = (Targeting and Targeting.ManipulatedOrigin)
                        or Fallen.Origin()
                        or (Fallen.BarrelPart and Fallen.BarrelPart:IsA('BasePart') and Fallen.BarrelPart.Position)
                        or Camera.CFrame.Position;
                    local Dest = (Targeting and typeof(Targeting.ScannedPosition) == 'Vector3' and Targeting.ScannedPosition) or Position;
                    EmitTracer(BuildTracerPath(Origin, { Dest = Dest }), TracerTravelSpeed());
                end;
                return Old(self, Hit, Position, ...);
            end);
        end;
        task.wait(0.5);
        do --// Sound ESP
            local LastSoundRing = setmetatable({}, { __mode = 'k' });
            local SoundRings = {};
            local SoundLinePool = {};
            local SOUND_CIRCLE_SEGMENTS = 48;
            local SOUND_CIRCLE_MIN_RADIUS = 0.35;
            local SOUND_CIRCLE_MAX_RADIUS = 4.25;
            local SOUND_CIRCLE_LIFE = 0.75;
            local SOUND_CIRCLE_POINTS = {};
            for Index = 1, SOUND_CIRCLE_SEGMENTS do
                local Angle = ((Index - 1) / SOUND_CIRCLE_SEGMENTS) * TwoPi;
                SOUND_CIRCLE_POINTS[Index] = NewVector3(Cos(Angle), 0, Sin(Angle));
            end;
            local function SetLine(Line, Prop, Value)
                Line[Prop] = Value;
            end;
            local function RemoveLine(Line)
                if not Line then return; end;
                pcall(function()
                    if Line.Remove then Line:Remove();
                    elseif Line.Destroy then Line:Destroy(); end;
                end);
            end;
            local function MakeLine()
                if not NewDrawing then return nil; end;
                local Ok, Line = pcall(NewDrawing, 'Line');
                if not Ok or not Line then return nil; end;
                SetLine(Line, 'Visible', false);
                SetLine(Line, 'Transparency', 1);
                SetLine(Line, 'Thickness', 2);
                SetLine(Line, 'ZIndex', 9999);
                return Line;
            end;
            local function DestroySoundRing(Ring)
                if not Ring or not Ring.Lines then return; end;
                for _, Line in next, Ring.Lines do
                    SetLine(Line, 'Visible', false);
                    SoundLinePool[#SoundLinePool + 1] = Line;
                end;
                Ring.Lines = nil;
            end;
            local function CreateSoundRing(Position, Color, Alpha)
                local Lines = {};
                for Index = 1, SOUND_CIRCLE_SEGMENTS do
                    local Line = table.remove(SoundLinePool) or MakeLine();
                    if not Line then
                        for _, Existing in next, Lines do RemoveLine(Existing); end;
                        return;
                    end;
                    SetLine(Line, 'Visible', false);
                    Lines[Index] = Line;
                end;
                SoundRings[#SoundRings + 1] = {
                    Position = Position;
                    Color = Color;
                    Alpha = Alpha;
                    Start = Tick();
                    Life = SOUND_CIRCLE_LIFE;
                    Lines = Lines;
                };
            end;
            local function SoundSourcePosition(SoundObject, ExplicitPosition)
                if typeof(ExplicitPosition) == 'Vector3' then return ExplicitPosition, nil; end;
                if type(SoundObject) == 'table' then
                    local Pos = SoundObject.Position or SoundObject.WorldPosition;
                    if typeof(Pos) == 'Vector3' then return Pos, nil; end;
                    local Parent = SoundObject.Parent or SoundObject.Instance or SoundObject.Object or SoundObject.Part;
                    if typeof(Parent) == 'Instance' then return SoundSourcePosition(Parent); end;
                end;
                if typeof(SoundObject) ~= 'Instance' then return nil, nil; end;
                if SoundObject:IsA('Model') then
                    local Part = SoundObject:FindFirstChild('HumanoidRootPart') or SoundObject:FindFirstChild('Head') or SoundObject.PrimaryPart or SoundObject:FindFirstChildWhichIsA('BasePart');
                    return Part and Part.Position, Part;
                elseif SoundObject:IsA('Attachment') then
                    return SoundObject.WorldPosition, SoundObject;
                elseif SoundObject:IsA('BasePart') then
                    return SoundObject.Position, SoundObject;
                end;
                local Parent = SoundObject.Parent;
                if not Parent then return nil, nil; end;
                if Parent:IsA('Attachment') then
                    return Parent.WorldPosition, Parent;
                elseif Parent:IsA('BasePart') then
                    return Parent.Position, Parent;
                end;
                local Part = Parent:FindFirstChild('HumanoidRootPart') or Parent:FindFirstChild('Head') or Parent:FindFirstChildWhichIsA('BasePart');
                return Part and Part.Position, Part;
            end;
            local function SourceModel(Source)
                if typeof(Source) ~= 'Instance' then return nil; end;
                local Cur = Source;
                while Cur and Cur ~= Cache.Workspace do
                    if Cur:IsA('Model') and (Cur:FindFirstChildOfClass('Humanoid') or Cur:FindFirstChild('HumanoidRootPart')) then
                        return Cur;
                    end;
                    Cur = Cur.Parent;
                end;
            end;
            Fallen.SoundESP = LPH_NO_VIRTUALIZE(function(SoundObject, ExplicitPosition, IsFootstep)
                if IsFootstep ~= true then return; end;
                local Pos, Source = SoundSourcePosition(SoundObject, ExplicitPosition);
                if not Pos then return; end;
                local Char = Client.Character;
                local MyRoot = Char and Char:FindFirstChild('HumanoidRootPart');
                if not MyRoot then return; end;
                local Model = SourceModel(Source or SoundObject);
                if Model == Char then return; end;
                local IsAI = Model and not Cache.Players:GetPlayerFromCharacter(Model) and Model:FindFirstChildOfClass('Humanoid') ~= nil;
                local Prefix = IsAI and 'AI' or '';
                if not Flags[Prefix .. 'Sound'] then return; end;
                local MaxDist = math.min(ToNumber(Flags[Prefix .. 'MaxDistance']) or 3000, 125);
                local Delta = Pos - MyRoot.Position;
                if Delta:Dot(Delta) > MaxDist * MaxDist then return; end;
                local Key = Model or Source or SoundObject;
                local Now = Tick();
                if Key and (Now - (LastSoundRing[Key] or 0)) < 0.12 then return; end;
                if Key then LastSoundRing[Key] = Now; end;
                local Feet = Pos;
                if Model then
                    local Root = Model:FindFirstChild('HumanoidRootPart') or Model.PrimaryPart;
                    if Root then Feet = Root.Position - NewVector3(0, 2.6, 0); end;
                end;
                local Picker = Flags[Prefix .. 'SoundColor'];
                local Color = (Picker and Picker.Color) or NewColor3(1, 1, 1);
                local Alpha = Clamp((Picker and Picker.Transparency) or 0, 0, 1);
                CreateSoundRing(Feet, Color, Alpha);
            end);
            task.spawn(function()
                local SoundRemotes = Cache.ReplicatedStorage:FindFirstChild('SoundRemotes') or Cache.ReplicatedStorage:WaitForChild('SoundRemotes', 10);
                local Footsteps = SoundRemotes and (SoundRemotes:FindFirstChild('Footsteps') or SoundRemotes:WaitForChild('Footsteps', 10));
                if Footsteps and Footsteps.OnClientEvent then
                    Footsteps.OnClientEvent:Connect(LPH_NO_VIRTUALIZE(function(_, Character)
                        if not Fallen.SoundESP or typeof(Character) ~= 'Instance' then return; end;
                        local Root = Character.PrimaryPart or Character:FindFirstChild('HumanoidRootPart');
                        if not Root then return; end;
                        pcall(Fallen.SoundESP, Root, Root.Position, true);
                    end));
                end;
            end);
            Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
                if #SoundRings == 0 then return; end;
                for Index = #SoundRings, 1, -1 do
                    local Ring = SoundRings[Index];
                    local T = (Tick() - Ring.Start) / Ring.Life;
                    if T >= 1 then
                        DestroySoundRing(Ring);
                        table.remove(SoundRings, Index);
                    else
                        local Radius = SOUND_CIRCLE_MIN_RADIUS + ((SOUND_CIRCLE_MAX_RADIUS - SOUND_CIRCLE_MIN_RADIUS) * T);
                        local Transparency = Clamp((1 - Ring.Alpha) * (1 - T), 0, 1);
                        local Previous, PreviousOn, PreviousDepth;
                        local First, FirstOn, FirstDepth;
                        for Segment = 1, SOUND_CIRCLE_SEGMENTS do
                            local Unit = SOUND_CIRCLE_POINTS[Segment];
                            local Point = Ring.Position + (Unit * Radius);
                            local ScreenPoint, OnScreen = Camera:WorldToViewportPoint(Point);
                            if Segment == 1 then
                                First, FirstOn, FirstDepth = ScreenPoint, OnScreen == true, ScreenPoint.Z;
                            end;
                            if Previous then
                                local Line = Ring.Lines[Segment - 1];
                                local Visible = PreviousOn and OnScreen and PreviousDepth > 0 and ScreenPoint.Z > 0;
                                if Visible then
                                    SetLine(Line, 'From', NewVector2(Previous.X, Previous.Y));
                                    SetLine(Line, 'To', NewVector2(ScreenPoint.X, ScreenPoint.Y));
                                    SetLine(Line, 'Color', Ring.Color);
                                    SetLine(Line, 'Thickness', 2);
                                    SetLine(Line, 'Transparency', Transparency);
                                    SetLine(Line, 'Visible', true);
                                else
                                    SetLine(Line, 'Visible', false);
                                end;
                            end;
                            Previous, PreviousOn, PreviousDepth = ScreenPoint, OnScreen == true, ScreenPoint.Z;
                        end;
                        local Closing = Ring.Lines[SOUND_CIRCLE_SEGMENTS];
                        local ClosingVisible = Previous and First and PreviousOn and FirstOn and PreviousDepth > 0 and FirstDepth > 0;
                        if ClosingVisible then
                            SetLine(Closing, 'From', NewVector2(Previous.X, Previous.Y));
                            SetLine(Closing, 'To', NewVector2(First.X, First.Y));
                            SetLine(Closing, 'Color', Ring.Color);
                            SetLine(Closing, 'Thickness', 2);
                            SetLine(Closing, 'Transparency', Transparency);
                            SetLine(Closing, 'Visible', true);
                        else
                            SetLine(Closing, 'Visible', false);
                        end;
                    end;
                end;
            end));
        end;
        task.wait(0.5);
            if type(Hooks) == 'table' then
                local Mod = Cache.ReplicatedStorage:FindFirstChild('Modules') and Cache.ReplicatedStorage.Modules:FindFirstChild('SoundModule');
                if Mod then
                    local Tbl;
                    pcall(function() Tbl = require(Mod); end);
                    if type(Tbl) == 'table' then
                        do
                            local Old = Tbl.PlayDuplicateSound;
                            if Old then
                                Tbl.PlayDuplicateSound = LPH_NO_VIRTUALIZE(function(Self, a, b, c, d, e)
                                    if Fallen.AutoShooting and b and b:IsA('Sound') and (b.Name == 'Hit' or b.Name == 'HitHead') then
                                        return;
                                    end;
                                    return Old(Self, a, b, c, d, e);
                                end);
                            end;
                        end;
                        do
                            local Old = Tbl.PlaySound;
                            if Old then
                                Tbl.PlaySound = LPH_NO_VIRTUALIZE(function(Self, Sound, ...)
                                    if Fallen.AutoShooting and Sound and Sound:IsA('Sound') and (Sound.Name == 'Hit' or Sound.Name == 'HitHead') then
                                        return;
                                    end;
                                    return Old(Self, Sound, ...);
                                end);
                            end;
                        end;
                        do
                            local Old = Tbl.PlayItemSound;
                            if Old then
                                Tbl.PlayItemSound = LPH_NO_VIRTUALIZE(function(Self, Item, Action, ...)
                                    if Fallen.AutoShooting and Action == 'Hit' then
                                        return;
                                    end;
                                    return Old(Self, Item, Action, ...);
                                end);
                            end;
                        end;
                    end;
                end;
                do
                    local SS = Cache.SoundService;
                    local Muted = Instance.new('Sound');
                    Muted.SoundId = '';
                    Muted.Volume = 0;
                    Muted.Name = 'MutedHit';
                    if type(hookmetamethod) == 'function' then
                        local OldIdx;
                        OldIdx = hookmetamethod(SS, '__index', LPH_NO_VIRTUALIZE(function(Self, Key)
                            if Key == 'Hit' or Key == 'HitHead' then
                                return Muted;
                            end;
                            return OldIdx(Self, Key);
                        end));
                    end;
                    local Plr = Client;
                    do
                        local MutedHM, HMConn;
                        local function MuteSound(Snd)
                            if Snd:IsA('Sound') and Snd.Name:lower():find('hit') then
                                Snd.SoundId = '';
                                Snd.Volume = 0;
                            end;
                        end;
                        local function BindHitMarker()
                            if not Plr then return; end;
                            local PG = Plr:FindFirstChildOfClass('PlayerGui');
                            local Main = PG and PG:FindFirstChild('Main');
                            local HM = Main and Main:FindFirstChild('HitMarker');
                            if not HM or HM == MutedHM then return; end;
                            MutedHM = HM;
                            if HMConn then HMConn:Disconnect(); end;
                            for _, Snd in next, HM:GetDescendants() do pcall(MuteSound, Snd); end;
                            HMConn = HM.DescendantAdded:Connect(function(Snd) pcall(MuteSound, Snd); end);
                            HM.Destroying:Once(function() MutedHM = nil; end);
                        end;
                        task.spawn(LPH_NO_VIRTUALIZE(function()
                            while true do
                                BindHitMarker();
                                task.wait(2);
                            end;
                        end));
                    end;
                end;
            end;
            do
                local PostShot = 0;
                Cache.RunService:BindToRenderStep('HitMute', 99999, LPH_NO_VIRTUALIZE(function()
                    if Flags['Ragebot'] and (Fallen.AutoShooting or Tick() - PostShot < 0.5) then
                        PostShot = Tick();
                        local PG = Client:FindFirstChildOfClass('PlayerGui');
                        local HM = PG and PG:FindFirstChild('Main') and PG.Main:FindFirstChild('HitMarker');
                        if HM and HM.Visible then HM.Visible = false; end;
                    end;
                end));
            end;
        if Sound and type(Sound.PlayDuplicateSound) == 'function' then
            Hooks:Create(Sound.PlayDuplicateSound, LPH_NO_VIRTUALIZE(function(Old, a, b, c, d, e)
                if b and b.Name and b.Name:find('Shoot') then
                    if Fallen.CallerHas('ViewmodelController') then
                        if Flags['ShootSounds'] and Utils and Utils.Sound then
                            local Asset = Utils.Sound:GetShootSound(Flags['ShootSound']);
                            if type(Asset) == 'string' and Asset ~= '' then
                                local New = Instance.new('Sound');
                                New.SoundId = Asset;
                                New.Volume = Clamp(ToNumber(Flags['ShootVolume']) or 1, 0, 5);
                                New.Parent = b.Parent;
                                b = New;
                            end;
                        elseif Fallen.AutoShooting and b:IsA('Sound') then
                            b.Volume = 0;
                        end;
                    elseif Flags['MuteOthers'] and not Fallen.CallerHas('SoundController') then
                        b.Volume = 0;
                    end;
                end;
                return Old(a, b, c, d, e);
            end)):Hook();
        end;
        task.wait(0.5);
        if type(getstack) == 'function' and type(setstack) == 'function' and type(isvalidlevel) == 'function' and type(debug.getinfo) == 'function' then
            local OldAbs = math.abs;
            local New = function(Value)
                if Flags['RemoveBobbing'] and Fallen.CallerHas('ViewmodelController') then
                    for Level = 2, 4 do
                        local Info = isvalidlevel(Level) and debug.getinfo(Level, 'S');
                        if Info and Info.source ~= '[C]' then
                            local Stack = getstack(Level);
                            local StackValue = Stack and Stack[2];
                            if type(StackValue) == 'boolean' then
                                setstack(Level, 2, true);
                            end;
                        end;
                    end;
                end;
                return OldAbs(Value);
            end;
            pcall(function()
                if setreadonly then setreadonly(math, false); end;
                math.abs = New;
                if setreadonly then setreadonly(math, true); end;
            end);

            local OldMin = math.min;
            local IsLClosure = (type(islclosure) == 'function' and islclosure) or function() return true; end;
            local function FindRaycastRow(Stack)
                for Index = 1, (#Stack - 3) do
                    local a, b, c, d = Stack[Index], Stack[Index + 1], Stack[Index + 2], Stack[Index + 3];
                    if typeof(a) == 'Instance' and a:IsA('BasePart')
                        and typeof(b) == 'Vector3'
                        and typeof(c) == 'Vector3'
                        and typeof(d) == 'EnumItem' and d.EnumType == Enum.Material then
                        return Index, Index + 1, Index + 2, Index + 3;
                    end;
                end;
            end;
            local MinHook = function(...)
                if Flags['TargetShift'] and Targeting and Targeting.TargetPart
                    and not Targeting.OriginIsWallbang
                    and Targeting.ScannedPosition and Targeting.TargetPart.Material then
                    local Info = isvalidlevel(3) and debug.getinfo(3, 'S');
                    local Source = Info and Info.source;
                    if Source and Source:find('VFXModule', 1, true) then
                        for Level = 2, 4 do
                            local FnInfo = isvalidlevel(Level) and debug.getinfo(Level, 'f');
                            if FnInfo and IsLClosure(FnInfo.func) then
                                local Stack = getstack(Level);
                                if Stack and typeof(Stack[2]) == 'CFrame' and Stack[11] then
                                    local PartIndex, PositionIndex, NormalIndex, MaterialIndex = FindRaycastRow(Stack);
                                    if PartIndex then
                                        local HitPos = (typeof(Targeting.SilentHitPosition) == 'Vector3'
                                            and (Tick() - (Targeting.SilentHitTime or 0)) <= 0.2 and Targeting.SilentHitPosition)
                                            or Targeting.TargetPart.Position;
                                        setstack(Level, PartIndex, Targeting.TargetPart);
                                        setstack(Level, PositionIndex, HitPos);
                                        setstack(Level, NormalIndex, NewVector3(0, 0, 1));
                                        setstack(Level, MaterialIndex, Targeting.TargetPart.Material);
                                        break;
                                    end;
                                end;
                            end;
                        end;
                    end;
                end;
                return OldMin(...);
            end;
            pcall(function()
                if setreadonly then setreadonly(math, false); end;
                math.min = MinHook;
                if setreadonly then setreadonly(math, true); end;
            end);
        end;
        -- do
        --     local GetConsts = debug.getconstants or getconstants;
        --     if type(getgc) == 'function' and type(GetConsts) == 'function' then
        --         for _, Fn in next, getgc(true) do
        --             if type(Fn) == 'function' then
        --                 local ok, Consts = pcall(GetConsts, Fn);
        --                 if ok and type(Consts) == 'table'
        --                     and Consts[1] == 'Enum' and Consts[2] == 'HumanoidStateType' and Consts[3] == 'Landed' then
        --                     Hooks:Create(Fn, LPH_NO_VIRTUALIZE(function(Old, OldState, NewState, ...)
        --                         if Flags['ShootWhileDriving'] then
        --                             OldState = Enum.HumanoidStateType.Running;
        --                             NewState = Enum.HumanoidStateType.Running;
        --                         end;
        --                         return Old(OldState, NewState, ...);
        --                     end)):Hook();
        --                     break;
        --                 end;
        --             end;
        --         end;
        --     end;
        -- end;

        do
            local HookedAnims = setmetatable({}, { __mode = 'k' });
            local HookedStates = setmetatable({}, { __mode = 'k' });
            local GetConstants = debug.getconstants or getconstants;
            local GetUpvalue = debug.getupvalue or getupvalue;
            local HookedNets = setmetatable({}, { __mode = 'k' });
            local HookedFetches = setmetatable({}, { __mode = 'k' });
            local FetchCallbacks = {};
            local HookedEokaEnvs = setmetatable({}, { __mode = 'k' });
            local ScannedVCs = setmetatable({}, { __mode = 'k' });
            local HealChannel = 'd\147e\001R\169#o\249,9\133\153`B4q^W\006';
            local UseEvent = '#\250)\215\028\001U\143\237}\154\218\231Cl-\015H\001\147';
            local HitEvent = '\160\029\229\248\031\016pJ\140]\137-\250\171Z_\001\135\223#';
            local HealNames = {};
            for Name, Cfg in next, (ToolInfo or {}) do
                if type(Cfg) == 'table' and type(Cfg.Weapon) == 'table' and Cfg.Weapon.HealthItem then
                    HealNames[Name] = true;
                end;
            end;
            task.wait(0.5);
            local function Setup(Character)
                local CurrentVC = Character and Character:FindFirstChild('ViewmodelController');
                do
                    local IC = Character and Character:FindFirstChild('InventoryController');
                    local Fetch = IC and IC:FindFirstChild('Fetch');
                    if Fetch and type(getcallbackvalue) == 'function' and type(HookFunction) == 'function' and not HookedFetches[Fetch] then
                        local Callback = getcallbackvalue(Fetch, 'OnInvoke');
                        if type(Callback) == 'function' then
                            HookedFetches[Fetch] = true;
                            FetchCallbacks[#FetchCallbacks + 1] = Callback;
                            local Old;
                            Old = HookFunction(Callback, LPH_NO_VIRTUALIZE(function(...)
                                local Inv, A, B = Old(...);
                                if type(Inv) == 'table' and Flags['Skinchanger'] then
                                    local Choices = Flags['SkinChoices'];
                                    local Toolbar = Inv.Toolbar;
                                    if type(Choices) == 'table' and type(Toolbar) == 'table' then
                                        for _, ItemData in next, Toolbar do
                                            if type(ItemData) == 'table' then
                                                local Def = Items and Items[ItemData.ID];
                                                local Name = Def and Def.Name;
                                                local Skin = Name and Choices[Name];
                                                if Skin then ItemData.Skin = Skin; end;
                                            end;
                                        end;
                                    end;
                                end;
                                return Inv, A, B;
                            end));
                        end;
                    end;
                end;
                local Resolved = Fallen.VMAnimsVerified and Fallen.StartShootVerified
                    and Fallen.StopShootVerified and type(Fallen.Network) == 'function';
                if type(getgc) == 'function' and not Resolved and not (CurrentVC and ScannedVCs[CurrentVC]) then
                    for _, Fn in next, getgc(false) do
                        if type(Fn) == 'function' then
                            local Info = debug.getinfo(Fn);
                            if Info and type(Info.source) == 'string' and Info.source:find('ViewmodelController') then
                                if type(GetUpvalue) == 'function' and not Fallen.VMAnimsVerified then
                                    for i = 1, 40 do
                                        local uok, uv = pcall(GetUpvalue, Fn, i);
                                        if not uok then break; end;
                                        if type(uv) == 'table' and type(rawget(uv, 'Local')) == 'table' and type(rawget(uv, 'Global')) == 'table' then
                                            local Verified = false;
                                            if CurrentVC then
                                                local fok, env = pcall(getfenv, Fn);
                                                if fok and type(env) == 'table' and rawget(env, 'script') == CurrentVC then Verified = true; end;
                                            end;
                                            if Verified then
                                                Fallen.VMAnims = uv;
                                                Fallen.VMAnimsVerified = true;
                                                break;
                                            elseif type(Fallen.VMAnims) ~= 'table' then
                                                Fallen.VMAnims = uv;
                                            end;
                                        end;
                                    end;
                                end;
                                local Owned = false;
                                if CurrentVC then
                                    local fok, env = pcall(getfenv, Fn);
                                    if fok and type(env) == 'table' and rawget(env, 'script') == CurrentVC then
                                        Owned = true;
                                    else
                                        for i = 1, 40 do
                                            local uok, uv = pcall(GetUpvalue, Fn, i);
                                            if not uok then break; end;
                                            if uv == CurrentVC then Owned = true; break; end;
                                        end;
                                    end;
                                end;
                                if Owned and (Info.currentline == 923 or Info.linedefined == 923)
                                    and type(Fallen.StartShoot) ~= 'function' then
                                    Fallen.StartShoot = Fn;
                                    Fallen.StartShootVerified = true;
                                    Fallen.ShootVC = CurrentVC;
                                elseif Owned and (Info.currentline == 1527 or Info.linedefined == 1527)
                                    and type(Fallen.StopShoot) ~= 'function' then
                                    Fallen.StopShoot = Fn;
                                    Fallen.StopShootVerified = true;
                                    Fallen.ShootVC = CurrentVC;
                                end;
                                if type(GetConstants) == 'function' and type(GetUpvalue) == 'function' then
                                    local ok, Consts = pcall(GetConstants, Fn);
                                    if ok and type(Consts) == 'table' and Consts[1] == 'Parent' and Consts[2] == 'CFrame' then
                                        local ok2, Net = pcall(GetUpvalue, Fn, 1);
                                        if ok2 and type(Net) == 'function' then
                                            if not HookedNets[Net] then
                                                HookedNets[Net] = true;
                                                Hooks:Create(Net, LPH_NO_VIRTUALIZE(function(old, rt, remote, hash, ...)
                                                    if rt == 'Fire' and remote == HealChannel and hash == UseEvent and Flags['HealExploit'] then
                                                        local a = { ... };
                                                        if type(a[2]) == 'string' and HealNames[a[2]] then
                                                            old(rt, remote, hash, ...);
                                                        end;
                                                    end;
                                                    if rt == 'Fire' and hash == UseEvent
                                                        and Flags['AimAssist'] and Flags['AimAssistMethod'] == 'pSilent'
                                                        and Targeting and Targeting.TargetPart and Targeting.TargetPart.Parent
                                                        and select('#', ...) == 8
                                                    then
                                                        local HitShot, HitPart, HitPos, HitTime;
                                                        local ok, newArgs = pcall(function(...)
                                                            local args = { ... };
                                                            local origCamCF, MuzzlePos, origCharCF = args[3], args[4], args[5];
                                                            if typeof(origCamCF) ~= 'CFrame' or typeof(origCharCF) ~= 'CFrame' or typeof(MuzzlePos) ~= 'Vector3' then
                                                                return nil;
                                                            end;
                                                            if Flags['VMPosition'] and not (Targeting and Targeting.OriginIsWallbang) then
                                                                MuzzlePos = MuzzlePos - NewVector3(ToNumber(Flags['PosX']) or 0, ToNumber(Flags['PosY']) or 0, ToNumber(Flags['PosZ']) or 0);
                                                            end;
                                                            local TargetPart = Targeting.TargetPart;
                                                            local targetPos = Targeting.ScannedPosition or TargetPart.Position;
                                                            if Fallen.IsUnderground and TargetPart.Parent
                                                                and Flags['UndergroundResolver'] and Fallen.IsUnderground(TargetPart.Parent) then
                                                                targetPos = Targeting.ScannedPosition
                                                                    or (Fallen.UndergroundFacePosition and Fallen.UndergroundFacePosition(TargetPart))
                                                                    or nil;
                                                                if not targetPos then return nil; end;
                                                            end;
                                                            if Fallen.LastPredictionPos then
                                                                targetPos = targetPos + Fallen.LastPredictionPos;
                                                            end;
                                                            local CharacterPos = origCharCF.Position;
                                                            local ManipPos = Targeting.ManipulatedOrigin;
                                                            local FlashWorld = origCharCF:PointToWorldSpace(MuzzlePos);
                                                            if ManipPos and Targeting.OriginIsWallbang then
                                                                local WeaponPos = origCamCF.Position;
                                                                local RealOrigin = origCharCF.Position;
                                                                local Secondary = NewCFrame(RealOrigin, targetPos);
                                                                local Recoil = WeaponPos - FlashWorld;
                                                                local ShotLine = targetPos - ManipPos;
                                                                if ShotLine.Magnitude > 0.01 then
                                                                    Recoil = ShotLine.Unit * -Recoil.Magnitude;
                                                                end;
                                                                args[3] = NewCFrame(ManipPos + Recoil, targetPos);
                                                                args[4] = Secondary:PointToObjectSpace(ManipPos);
                                                                args[5] = Secondary;
                                                                args[6] = 0;
                                                                args[7] = 0;
                                                                args[8] = targetPos;
                                                                HitShot = true;
                                                                HitPart = TargetPart;
                                                                HitPos = targetPos;
                                                                HitTime = args[1];
                                                                return args;
                                                            end;
                                                            if ManipPos and Fallen.FreshManipOrigin then
                                                                local Fresh = Fallen.FreshManipOrigin(TargetPart);
                                                                if Fresh then ManipPos = Fresh; end;
                                                            end;
                                                            if ManipPos then CharacterPos = ManipPos; end;
                                                            local Offset = origCamCF:PointToObjectSpace(FlashWorld);
                                                            local Aim = NewCFrame(CharacterPos, targetPos);
                                                            local Pitch, Yaw = Aim:ToEulerAnglesYXZ();
                                                            args[3] = Aim;
                                                            args[4] = Offset;
                                                            args[5] = NewCFrame(CharacterPos) * CFrame.fromEulerAnglesYXZ(Pitch, Yaw, 0);
                                                            args[8] = targetPos;
                                                            if Targeting.ScannedPosition then
                                                                args[6] = 0;
                                                                args[7] = 0;
                                                                HitShot = true;
                                                                HitPart = TargetPart;
                                                                HitPos = targetPos;
                                                                HitTime = args[1];
                                                            end;
                                                            return args;
                                                        end, ...);
                                                        if ok and type(newArgs) == 'table' then
                                                            local Result = old(rt, remote, hash, unpack(newArgs));
                                                            if HitShot and HitPart and HitPart.Parent and HitTime then
                                                                pcall(function()
                                                                    local Seed = Round(HitTime * 10000);
                                                                    local ShotId = NewRandom(Seed):NextInteger(1, 1000000000);
                                                                    local Closest = HitPart:GetClosestPointOnSurface(HitPos);
                                                                    local ClosestLocal = HitPart.CFrame:PointToObjectSpace(Closest);
                                                                    for _ = 1, 1 do
                                                                        local BulletRandom = NewRandom(Seed);
                                                                        BulletRandom:NextNumber(0, 0);
                                                                        BulletRandom:NextNumber(0, 6.283185307179586);
                                                                        old(
                                                                            rt,
                                                                            remote,
                                                                            HitEvent,
                                                                            BulletRandom:NextInteger(1, 1000000000),
                                                                            ShotId,
                                                                            'Plastic',
                                                                            NewVector3(0, 0, 1),
                                                                            ClosestLocal,
                                                                            HitPart
                                                                        );
                                                                    end;
                                                                end);
                                                            end;
                                                            return Result;
                                                        end;
                                                    end;
                                                    if rt == 'Fire' and hash == UseEvent
                                                        and Flags['AimAssist'] and Flags['AimAssistMethod'] == 'pSilent'
                                                        and Flags['IncludeMelee']
                                                        and Targeting and Targeting.TargetPart and Targeting.TargetPart.Parent
                                                        and select('#', ...) >= 3 and select('#', ...) <= 5
                                                        and typeof((select(3, ...))) == 'CFrame'
                                                        and type((select(2, ...))) == 'string'
                                                    then
                                                        local WName = (select(2, ...));
                                                        local WInfo = ToolInfo and ToolInfo[WName];
                                                        local TI = WInfo and ((type(WInfo.ThrowInfo) == 'table' and WInfo.ThrowInfo) or (type(WInfo.Weapon) == 'table' and WInfo.Weapon.ThrowInfo));
                                                        if TI then
                                                            local TargetPart = Targeting.TargetPart;
                                                            local Stats = Fallen.ThrowStats and Fallen.ThrowStats[WName];
                                                            Fallen.ThrowPending = { T = Tick(), W = WName };
                                                            local Speed = (Stats and Stats.Speed) or ToNumber(TI.Velocity) or 80;
                                                            if Speed <= 0 then Speed = 80; end;
                                                            local Pitch = ToNumber(TI.Offset) or 0;
                                                            local Grav;
                                                            if Stats and Stats.Gravity then
                                                                Grav = 196.2 * Stats.Gravity;
                                                            else
                                                                local Store = ToolInfoCopy and ToolInfoCopy[WName];
                                                                local GMult = (Store and Store.ThrowGravityMult) or ToNumber(TI.GravityMult) or 0;
                                                                Grav = 196.2 * GMult;
                                                            end;
                                                            local ok, newArgs = pcall(function(...)
                                                                local args = { ... };
                                                                if typeof(args[3]) ~= 'CFrame' then return nil; end;
                                                                local Origin = args[3].Position;
                                                                local Base = TargetPart.Position;
                                                                local Move = NewVector3(0, 0, 0);
                                                                if Flags['AimAssistPrediction'] then
                                                                    local Hum = TargetPart.Parent and TargetPart.Parent:FindFirstChildOfClass('Humanoid');
                                                                    Move = (Hum and Hum:GetMoveVelocity()) or TargetPart.AssemblyLinearVelocity;
                                                                    Move = NewVector3(Move.X, 0, Move.Z);
                                                                end;
                                                                local V2 = Speed * Speed;
                                                                local function Solve(Target)
                                                                    local Delta = Target - Origin;
                                                                    local DX = NewVector3(Delta.X, 0, Delta.Z).Magnitude;
                                                                    if DX < 0.001 then return nil, nil; end;
                                                                    if Grav <= 0 then return (Target - Origin), DX / Speed; end;
                                                                    local Root = V2 * V2 - Grav * (Grav * DX * DX + 2 * Delta.Y * V2);
                                                                    if Root < 0 then return nil, nil; end;
                                                                    local Angle = math.atan2(V2 - math.sqrt(Root), Grav * DX);
                                                                    local AimDir = (NewVector3(Delta.X, 0, Delta.Z) / DX) * math.cos(Angle) + NewVector3(0, 1, 0) * math.sin(Angle);
                                                                    return AimDir, DX / (Speed * math.cos(Angle));
                                                                end;
                                                                local Dir, Flight = Solve(Base);
                                                                if Dir then
                                                                    local T = Flight;
                                                                    for _ = 1, 4 do
                                                                        local d, f = Solve(Base + Move * T);
                                                                        if not d then break; end;
                                                                        Dir, T = d, f;
                                                                    end;
                                                                    args[3] = NewCFrame(Origin, Origin + Dir) * CFrame.Angles(-Pitch, 0, 0);
                                                                else
                                                                    args[3] = NewCFrame(Origin, Base) * CFrame.Angles(-Pitch, 0, 0);
                                                                end;
                                                                return args;
                                                            end, ...);
                                                            if ok and type(newArgs) == 'table' then
                                                                return old(rt, remote, hash, unpack(newArgs));
                                                            end;
                                                        end;
                                                    end;
                                                    return old(rt, remote, hash, ...);
                                                end)):Hook();
                                            end;
                                            Fallen.Network = Net;
                                        end;
                                    end;
                                end;
                            end;
                        end;
                    end;
                    if CurrentVC and (Fallen.VMAnimsVerified or Fallen.StartShootVerified
                        or Fallen.StopShootVerified or type(Fallen.Network) == 'function') then
                        ScannedVCs[CurrentVC] = true;
                    end;
                end;
                local Humanoid = Character and Character:FindFirstChildOfClass('Humanoid');
                if Humanoid and type(getconnections) == 'function' then
                    for _, Conn in next, getconnections(Humanoid.StateChanged) do
                        local Fn = Conn.Function;
                        if type(Fn) == 'function' and not HookedStates[Fn] then
                            local Info = debug.getinfo(Fn);
                            if Info and type(Info.short_src) == 'string' and Info.short_src:find('ViewmodelController') then
                                HookedStates[Fn] = true;
                                Hooks:Create(Fn, LPH_NO_VIRTUALIZE(function(Old, Prev, New, ...)
                                    if Flags['RemoveShootRestrictions'] then
                                        Prev = Enum.HumanoidStateType.Running;
                                        New = Enum.HumanoidStateType.Running;
                                    end;
                                    return Old(Prev, New, ...);
                                end)):Hook();
                            end;
                        end;
                    end;
                end;
                local VC = Character and Character:FindFirstChild('ViewmodelController');
                if VC and type(getsenv) == 'function' then
                    local ok, Env = pcall(getsenv, VC);
                    if ok and type(Env) == 'table' then
                        if not Fallen.StartShoot or not Fallen.StopShoot then
                            for _, EnvFn in next, Env do
                                if type(EnvFn) == 'function' then
                                    local EInfo = debug.getinfo(EnvFn);
                                    if EInfo then
                                        if (EInfo.currentline == 923 or EInfo.linedefined == 923)
                                            and type(Fallen.StartShoot) ~= 'function' then
                                            Fallen.StartShoot = EnvFn;
                                            Fallen.StartShootVerified = true;
                                            Fallen.ShootVC = VC;
                                        elseif (EInfo.currentline == 1527 or EInfo.linedefined == 1527)
                                            and type(Fallen.StopShoot) ~= 'function' then
                                            Fallen.StopShoot = EnvFn;
                                            Fallen.StopShootVerified = true;
                                            Fallen.ShootVC = VC;
                                        end;
                                    end;
                                end;
                            end;
                        end;
                        if type(Env.ChooseRandom) == 'function' and not HookedEokaEnvs[Env] then
                            HookedEokaEnvs[Env] = true;
                            local OldChoose = Env.ChooseRandom;
                            Env.ChooseRandom = function(...)
                                if Flags['InstantEoka'] then
                                    return 0;
                                end;
                                return OldChoose(...);
                            end;
                        end;
                    end;
                end;
            end;
            task.spawn(function()
                for _ = 1, 40 do
                    if Client.Character then Setup(Client.Character); end;
                    if type(Fallen.Network) == 'function' then break; end;
                    task.wait(0.5);
                end;
            end);
            Client.CharacterRemoving:Connect(function()
                if type(RestoreFunction) == 'function' then
                    for Index = #FetchCallbacks, 1, -1 do
                        pcall(RestoreFunction, FetchCallbacks[Index]);
                        FetchCallbacks[Index] = nil;
                    end;
                end;
                Fallen.StartShoot = nil;
                Fallen.StopShoot = nil;
                Fallen.StartShootVerified = false;
                Fallen.StopShootVerified = false;
                Fallen.ShootVC = nil;
                Fallen.AutoShooting = false;
                Fallen.RageWasFiring = false;
            end);
            Client.CharacterAdded:Connect(function(Character)
                Fallen.Network = nil;
                Fallen.VMAnims = nil;
                Fallen.VMAnimsVerified = false;
                Fallen.StartShoot = nil;
                Fallen.StopShoot = nil;
                Fallen.StartShootVerified = false;
                Fallen.StopShootVerified = false;
                Fallen.ShootVC = nil;
                Fallen.AutoShooting = false;
                Fallen.RageWasFiring = false;
                Fallen.HitSoundHooked = false;
                for _ = 1, 40 do
                    task.wait(0.5);
                    Setup(Character);
                    if type(Fallen.Network) == 'function' and Fallen.StartShootVerified and Fallen.StopShootVerified then break; end;
                end;
            end);

            local RechamberAnimKeys = { 'Local', 'Global', 'Camera' };
            local LastRechamberClean = 0;
            Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
                if Flags['RemoveRechamber'] and type(Fallen.VMAnims) == 'table' then
                    local Now = Tick();
                    if Now - LastRechamberClean < 0.1 then return; end;
                    LastRechamberClean = Now;
                    for _, key in next, RechamberAnimKeys do
                        local sub = Fallen.VMAnims[key];
                        if type(sub) == 'table' and rawget(sub, 'Bolt') ~= nil then
                            sub.Bolt = nil;
                        end;
                    end;
                end;
            end));
        end;

        do
            local LastReload = 0;
            local function ReloadGun(bowOnly)
                if not (Client and Client.Character and Client.Character:FindFirstChild('ViewmodelController')) then return; end;
                if type(Fallen.Network) ~= 'function' then return; end;
                local IC = Client.Character:FindFirstChild('InventoryController');
                if not IC then return; end;
                local VC = Client.Character.ViewmodelController;
                local fok, inv = pcall(function() return IC.Fetch:Invoke(); end);
                if not fok or not inv or not inv.Toolbar then return; end;
                local equipped = inv.Toolbar[VC:GetAttribute('Equipped')];
                if not equipped or equipped == 0 then return; end;
                local gun = Items and Items[equipped.ID];
                if bowOnly and (not gun or gun.Name ~= 'Wooden Bow') then return; end;
                local ammoType = gun and gun.AmmoType;
                if not ammoType then return; end;
                local ammoId = 'None';
                for _, container in next, { 'Inventory', 'Toolbar' } do
                    for _, item in next, (inv[container] or {}) do
                        if item ~= 0 and item.Amount and item.Amount > 0 then
                            local def = Items[item.ID];
                            if def and type(def.Type) == 'string' and def.Type:find('Ammo') and def.AmmoType == ammoType then
                                ammoId = item.ID;
                                break;
                            end;
                        end;
                    end;
                    if ammoId ~= 'None' then break; end;
                end;
                Fallen.Net('Fire', 'd\147e\001R\169#o\249,9\133\153`B4q^W\006', '\197s5m:\246\237\135\220Hr\235\001\239\214\\\209\212\219\219', Cache.Workspace:GetServerTimeNow(), ammoId);
            end;
            Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
                local main = Flags['ReloadExploit'];
                if not main and not Flags['RemoveBowPullback'] then return; end;
                local now = tick();
                local VC = Client.Character and Client.Character:FindFirstChild('ViewmodelController');
                local ammo = VC and VC:GetAttribute('LocalAmmo');
                local interval = (type(ammo) == 'number' and ammo <= 0) and 0.1 or 1;
                if now - LastReload > interval then
                    LastReload = now;
                    if main and type(ammo) == 'number' and ammo <= 0 then Fallen.LastReloadExploit = now; end;
                    task.spawn(ReloadGun, not main);
                end;
            end));
        end;

        do --// Auto Equip
            local Pending, PendingAt, LastSeen, LastChar;
            local EQUIP_RETRY = 0.35;
            local function GunRange(ID)
                local cfg = Items and Items[ID];
                if type(cfg) ~= 'table' then return nil; end;
                local t = cfg.Type;
                if type(t) ~= 'string' or not t:find('Gun') then return nil; end;
                local r = ToNumber(cfg.MaxRange) or ToNumber(cfg.Range);
                if not r and type(cfg.Bullet) == 'table' then r = ToNumber(cfg.Bullet.MaxRange) or ToNumber(cfg.Bullet.Range); end;
                if not r and cfg.Name and ToolInfo and type(ToolInfo[cfg.Name]) == 'table' then
                    local tc = ToolInfo[cfg.Name];
                    r = ToNumber(tc.MaxRange) or ToNumber(tc.Range) or (type(tc.Bullet) == 'table' and (ToNumber(tc.Bullet.MaxRange) or ToNumber(tc.Bullet.Range)));
                end;
                return r or 0;
            end;
            local function HasAmmo(Item)
                local a = Item.Ammo;
                if a == nil then return true; end;
                if type(a) == 'table' then return (ToNumber(a.Amount) or ToNumber(a.Count) or 1) > 0; end;
                return a ~= 0 and a ~= false;
            end;
            Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
                if not Flags['AutoEquip'] then return; end;
                if not (Flags['Ragebot'] and Fallen.RagebotActive ~= false) then return; end;
                local Char = Client.Character;
                if Char ~= LastChar then
                    LastChar = Char;
                    Pending, PendingAt, LastSeen = nil, nil, nil;
                end;
                local IC = Char and Char:FindFirstChild('InventoryController');
                local VC = Char and Char:FindFirstChild('ViewmodelController');
                local EC = Char and Char:FindFirstChild('EquipController');
                if not IC or not VC then return; end;
                local Hum = Char:FindFirstChildOfClass('Humanoid');
                if not Hum or Hum.Health <= 0 then
                    Pending, PendingAt = nil, nil;
                    return;
                end;
                local equipped = VC:GetAttribute('Equipped');
                if equipped ~= LastSeen then
                    LastSeen = equipped;
                    Pending, PendingAt = nil, nil;
                elseif PendingAt and (Tick() - PendingAt) > EQUIP_RETRY then
                    Pending, PendingAt = nil, nil;
                end;
                local fok, inv = pcall(function() return IC.Fetch:Invoke(); end);
                if not fok or type(inv) ~= 'table' or type(inv.Toolbar) ~= 'table' then return; end;
                local BestSlot, BestRange;
                for Slot, Item in next, inv.Toolbar do
                    if type(Item) == 'table' and type(Item.Amount) == 'number' and Item.Amount > 0 and Item.ID and HasAmmo(Item) then
                        local Range = GunRange(Item.ID);
                        if Range and (not BestRange or Range > BestRange) then
                            BestRange = Range; BestSlot = Slot;
                        end;
                    end;
                end;
                if BestSlot and equipped ~= BestSlot and Pending ~= BestSlot then
                    Pending, PendingAt = BestSlot, Tick();
                    pcall(function()
                        if EC then EC:SetAttribute('Equipped', BestSlot); end;
                        local EquipVM = VC:FindFirstChild('EquipVM');
                        if EquipVM then EquipVM:Fire(BestSlot); end;
                        if Fallen.Network then
                            Fallen.Net('Fire', 'fD\021[\243Hg\020\166i%\2156N#\225\001\228\150\253', '\001\234\217\168\252\254\020,E\028\230\015\240\130>\029\157Q\026\244', BestSlot);
                        end;
                    end);
                end;
            end));
        end;

        do --// pullback bar
            local TS = Cache.TweenService;
            local Gui = NewInstance('ScreenGui');
            Gui.Name = 'BowDraw';
            Gui.IgnoreGuiInset = true;
            Gui.ResetOnSpawn = false;
            Gui.Enabled = false;
            pcall(function() Gui.Parent = (gethui and gethui()) or Cache.CoreGui; end);

            local Bg = NewInstance('Frame');
            Bg.AnchorPoint = NewVector2(0.5, 0.5);
            Bg.Position = NewUDim2(0.5, 0, 0.5, 60);
            Bg.Size = NewUDim2(0, 280, 0, 6);
            Bg.BackgroundColor3 = NewColor3(15 / 255, 15 / 255, 15 / 255);
            Bg.BackgroundTransparency = 1;
            Bg.BorderSizePixel = 0;
            Bg.Parent = Gui;

            local Fill = NewInstance('Frame');
            Fill.AnchorPoint = NewVector2(0, 0.5);
            Fill.Position = NewUDim2(0, 2, 0.5, 0);
            Fill.Size = NewUDim2(0, 0, 0, 2);
            Fill.BackgroundColor3 = Library.AccentColor or NewColor3(1, 1, 1);
            Fill.BackgroundTransparency = 1;
            Fill.BorderSizePixel = 0;
            Fill.Parent = Bg;

            local DrawTime = 0.8;
            local Token = 0;
            local Tweens = {};
            local function Cancel()
                for _, t in next, Tweens do pcall(function() t:Cancel(); end); end;
                table.clear(Tweens);
            end;
            local function Play(obj, info, props)
                local t = TS:Create(obj, info, props);
                Insert(Tweens, t);
                t:Play();
                return t;
            end;
            local function StartFill()
                Token = Token + 1;
                local tok = Token;
                Cancel();
                Fallen.BowReady = false;
                Fill.BackgroundColor3 = Library.AccentColor or Fill.BackgroundColor3;
                Fill.Size = NewUDim2(0, 0, 0, 2);
                Bg.BackgroundTransparency = 0.25;
                Fill.BackgroundTransparency = 0;
                Gui.Enabled = true;
                Play(Fill, TweenInfo.new(DrawTime, Enum.EasingStyle.Linear), { Size = NewUDim2(0, 276, 0, 2) });
                task.delay(DrawTime, function()
                    if tok ~= Token then return; end;
                    Fallen.BowReady = true;
                end);
            end;
            local function ShowFull()
                Token = Token + 1;
                Cancel();
                Fallen.BowReady = true;
                Fill.BackgroundColor3 = Library.AccentColor or Fill.BackgroundColor3;
                Fill.Size = NewUDim2(0, 276, 0, 2);
                Bg.BackgroundTransparency = 1;
                Fill.BackgroundTransparency = 1;
                Gui.Enabled = true;
                Play(Bg, TweenInfo.new(0.15), { BackgroundTransparency = 0.25 });
                Play(Fill, TweenInfo.new(0.15), { BackgroundTransparency = 0 });
            end;
            local function HideBar()
                Token = Token + 1;
                local tok = Token;
                Cancel();
                Fallen.BowReady = false;
                Play(Bg, TweenInfo.new(0.15), { BackgroundTransparency = 1 });
                Play(Fill, TweenInfo.new(0.15), { BackgroundTransparency = 1 });
                task.delay(0.18, function()
                    if tok ~= Token then return; end;
                    Gui.Enabled = false;
                end);
            end;
            Fallen.RefillBowBar = StartFill;

            local LastActive, LastFetch, LastShotSeen = false, 0, 0;
            Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
                local wantBar = Flags['RemoveBowPullback'] and true or false;
                local now = tick();
                if now - LastFetch >= 0.1 then
                    LastFetch = now;
                    local Character = Client.Character;
                    local VC = Character and Character:FindFirstChild('ViewmodelController');
                    local IC = Character and Character:FindFirstChild('InventoryController');
                    local name;
                    if VC and IC then
                        local fok, inv = pcall(function() return IC.Fetch:Invoke(); end);
                        if fok and inv and inv.Toolbar then
                            local eq = inv.Toolbar[VC:GetAttribute('Equipped')];
                            local def = eq and eq ~= 0 and Items and Items[eq.ID];
                            name = def and def.Name;
                        end;
                    end;
                    Fallen.IsBow = (name == 'Wooden Bow' or name == 'Crossbow') and true or false;
                    Fallen.BowActive = (name == 'Wooden Bow' and wantBar) and true or false;
                    local cfg = name and ToolInfo and ToolInfo[name];
                    local range;
                    if type(cfg) == 'table' then
                        range = ToNumber(cfg.MaxRange) or ToNumber(cfg.Range);
                        if not range and type(cfg.Bullet) == 'table' then
                            range = ToNumber(cfg.Bullet.MaxRange) or ToNumber(cfg.Bullet.Range);
                        end;
                        if not range and type(cfg.Weapon) == 'table' then
                            range = ToNumber(cfg.Weapon.MaxRange) or ToNumber(cfg.Weapon.Range);
                        end;
                    end;
                    Fallen.WeaponRange = range;
                end;
                local active = Fallen.BowActive and true or false;
                if active ~= LastActive then
                    LastActive = active;
                    if active then StartFill(); LastShotSeen = Fallen.LastBowShot or 0; else HideBar(); end;
                end;
                if active and (Fallen.LastBowShot or 0) ~= LastShotSeen then
                    LastShotSeen = Fallen.LastBowShot or 0;
                    StartFill();
                end;
            end));
        end;

        do
            local Gui = NewInstance('ScreenGui');
            Gui.Name = 'ReloadBar';
            Gui.IgnoreGuiInset = true;
            Gui.ResetOnSpawn = false;
            Gui.DisplayOrder = 9999;
            Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
            pcall(function() Gui.Parent = (gethui and gethui()) or Cache.CoreGui; end);

            local Root = NewInstance('CanvasGroup');
            Root.Name = 'ReloadBar';
            Root.AnchorPoint = NewVector2(0, 0.5);
            Root.Position = NewUDim2(0, 70, 0.5, 0);
            Root.Size = NewUDim2(0, 44, 0, 210);
            Root.BackgroundTransparency = 1;
            Root.GroupTransparency = 1;
            Root.Parent = Gui;

            local Label = NewInstance('TextLabel');
            Label.AnchorPoint = NewVector2(0.5, 1);
            Label.Position = NewUDim2(0.5, 0, 1, 0);
            Label.Size = NewUDim2(0, 0, 0, 0);
            Label.AutomaticSize = Enum.AutomaticSize.XY;
            Label.BackgroundTransparency = 1;
            Label.FontFace = (Library and Library.Fonts and Library.Fonts.title) or (Draw and Draw.Fonts and Draw.Fonts.SmallestPixel);
            Label.Text = '1.5s';
            Label.TextColor3 = NewColor3(1, 1, 1);
            Label.TextSize = 9;
            Label.TextStrokeTransparency = 1;
            Label.TextXAlignment = Enum.TextXAlignment.Center;
            Label.TextYAlignment = Enum.TextYAlignment.Center;
            Label.ZIndex = 5;

            local Outline = NewInstance('Frame');
            Outline.Position = NewUDim2(0, 19, 0, 10);
            Outline.Size = NewUDim2(0, 5, 0, 200);
            Outline.BackgroundColor3 = NewColor3(0, 0, 0);
            Outline.BorderSizePixel = 0;
            Outline.ZIndex = 2;
            Outline.Parent = Root;
            Label.Parent = Outline;

            local LabelStroke = NewInstance('UIStroke');
            LabelStroke.Thickness = 1;
            LabelStroke.Color = NewColor3(0, 0, 0);
            LabelStroke.Parent = Label;

            local Inner = NewInstance('Frame');
            Inner.Position = NewUDim2(0, 1, 0, 1);
            Inner.Size = NewUDim2(1, -2, 1, -2);
            Inner.BackgroundColor3 = NewRGB(28, 29, 35);
            Inner.BorderSizePixel = 0;
            Inner.ClipsDescendants = true;
            Inner.ZIndex = 3;
            Inner.Parent = Outline;

            local Fill = NewInstance('Frame');
            Fill.AnchorPoint = NewVector2(0, 1);
            Fill.Position = NewUDim2(0, 0, 1, 0);
            Fill.Size = NewUDim2(1, 0, 0, 0);
            Fill.BackgroundColor3 = Library.AccentColor or NewRGB(152, 188, 255);
            Fill.BorderSizePixel = 0;
            Fill.ZIndex = 4;
            Fill.Parent = Inner;

            local Drag = NewInstance('TextButton');
            Drag.Size = NewUDim2(1, 0, 1, 0);
            Drag.BackgroundTransparency = 1;
            Drag.Text = '';
            Drag.AutoButtonColor = false;
            Drag.Visible = false;
            Drag.ZIndex = 10;
            Drag.Parent = Root;

            local Panel = { Gui = Gui; Frame = Root; Visible = true; };
            Library:TrackWidget(Panel, 'ReloadBar');
            Library:Draggable(Root, Drag);

            local FadeTween;
            local Active = false;
            local StartedAt = 0;
            local Duration = 0;
            local ActiveTrack;
            local ReloadToken = 0;
            local LastShown;
            local LastOrientation;

            local function ApplyOrientation(Orientation)
                if LastOrientation == Orientation then return; end;
                LastOrientation = Orientation;
                if Orientation == 'Horizontal' then
                    Root.Size = NewUDim2(0, 290, 0, 34);
                    Outline.Position = NewUDim2(0, 5, 0, 19);
                    Outline.Size = NewUDim2(0, 280, 0, 5);
                    Fill.AnchorPoint = NewVector2(0, 0);
                    Fill.Position = NewUDim2(0, 0, 0, 0);
                    Label.AnchorPoint = NewVector2(0.5, 1);
                else
                    Root.Size = NewUDim2(0, 44, 0, 290);
                    Outline.Position = NewUDim2(0, 19, 0, 5);
                    Outline.Size = NewUDim2(0, 5, 0, 280);
                    Fill.AnchorPoint = NewVector2(0, 1);
                    Fill.Position = NewUDim2(0, 0, 1, 0);
                    Label.AnchorPoint = NewVector2(0.5, 1);
                end;
            end;

            local function SetShown(Shown)
                if LastShown == Shown then return; end;
                LastShown = Shown;
                if FadeTween then FadeTween:Cancel(); end;
                FadeTween = Cache.TweenService:Create(
                    Root,
                    TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    { GroupTransparency = Shown and 0 or 1 }
                );
                FadeTween:Play();
            end;

            local function EquippedName()
                local Character = Client.Character;
                local VC = Character and Character:FindFirstChild('ViewmodelController');
                local IC = Character and Character:FindFirstChild('InventoryController');
                if not (VC and IC) then return nil; end;
                local Ok, Inventory = pcall(function() return IC.Fetch:Invoke(); end);
                if not (Ok and Inventory and Inventory.Toolbar) then return nil; end;
                local Item = Inventory.Toolbar[VC:GetAttribute('Equipped')];
                local Definition = Item and Item ~= 0 and Items and Items[Item.ID];
                return Definition and Definition.Name;
            end;

            local function ReloadDuration(Model, Track)
                local Name = Model and Model.Name;
                local Config = Name and ToolInfo and ToolInfo[Name];
                if type(Config) ~= 'table' then
                    Name = EquippedName();
                    Config = Name and ToolInfo and ToolInfo[Name];
                end;
                local Weapon = type(Config) == 'table' and Config.Weapon;
                local Value = type(Weapon) == 'table' and ToNumber(Weapon.ReloadDuration)
                    or (type(Config) == 'table' and ToNumber(Config.ReloadDuration));
                if not Value or Value <= 0 then
                    Value = Track and ToNumber(Track.Length);
                    local Speed = Track and ToNumber(Track.Speed);
                    if Value and Speed and Speed > 0 then Value = Value / Speed; end;
                end;
                return Max(Value or 2, 0.05);
            end;

            local function StartReload(Model, Track)
                if not Flags['ReloadBar'] then return; end;
                ReloadToken = ReloadToken + 1;
                local Token = ReloadToken;
                Active = true;
                ActiveTrack = Track;
                StartedAt = Tick();
                Duration = ReloadDuration(Model, Track);
                Fallen.ReloadBarEnd = StartedAt + Duration;
                if Track and Track.Stopped then
                    local Connection;
                    Connection = Track.Stopped:Connect(function()
                        if Connection then Connection:Disconnect(); end;
                        if Token == ReloadToken and ActiveTrack == Track then
                            Active = false;
                            ActiveTrack = nil;
                        end;
                    end);
                end;
            end;
            Fallen.StartReloadBar = StartReload;

            local Bound = setmetatable({}, { __mode = 'k' });
            local function BindModel(Model)
                if not (Model and Model:IsA('Model')) or Bound[Model] then return; end;
                local Controller = Model:FindFirstChildOfClass('Humanoid') or Model:FindFirstChildOfClass('AnimationController');
                local Animator = Controller and Controller:FindFirstChildOfClass('Animator');
                local Signal;
                if Controller and Controller:IsA('Humanoid') then
                    Signal = Controller.AnimationPlayed;
                elseif Animator then
                    Signal = Animator.AnimationPlayed;
                end;
                if not Signal then return; end;
                Bound[Model] = true;
                Signal:Connect(function(Track)
                    local Animation = Track and Track.Animation;
                    local Name = Lower((Animation and Animation.Name) or (Track and Track.Name) or '');
                    if StringFind(Name, 'reload', 1, true) then StartReload(Model, Track); end;
                end);
            end;

            local VMFolder = VMs or (WorldVFX and WorldVFX:FindFirstChild('VMs'));
            if VMFolder then
                for _, Model in next, VMFolder:GetChildren() do BindModel(Model); end;
                VMFolder.ChildAdded:Connect(function(Model)
                    task.defer(BindModel, Model);
                    task.delay(0.2, BindModel, Model);
                    task.delay(1, BindModel, Model);
                end);
            end;

            Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
                local Enabled = Flags['ReloadBar'] == true;
                if not Enabled then
                    Drag.Visible = false;
                    SetShown(false);
                    return;
                end;
                local Orientation = Flags['ReloadBarOrientation'] == 'Horizontal' and 'Horizontal' or 'Vertical';
                ApplyOrientation(Orientation);
                local Preview = Enabled and Library and Library.CurrentWindow and Library.CurrentWindow.Visible == true;
                local Now = Tick();
                if Active and Now - StartedAt >= Duration then
                    Active = false;
                    ActiveTrack = nil;
                end;
                local Show = Enabled and (Active or Preview);
                if Drag.Visible ~= Preview then Drag.Visible = Preview; end;
                if Drag.Active ~= Preview then Drag.Active = Preview; end;
                SetShown(Show);
                local Ratio, Remaining;
                if Active then
                    local Elapsed = Clamp(Now - StartedAt, 0, Duration);
                    Ratio = Clamp(Elapsed / Duration, 0, 1);
                    Remaining = Max(Duration - Elapsed, 0);
                else
                    Ratio = 0.65;
                    Remaining = 1.5;
                end;
                if Orientation == 'Horizontal' then
                    local FillSize = NewUDim2(Ratio, 0, 1, 0);
                    local LabelPos = NewUDim2(Ratio, 0, 0, 0);
                    if Fill.Size ~= FillSize then Fill.Size = FillSize; end;
                    if Label.Position ~= LabelPos then Label.Position = LabelPos; end;
                else
                    local FillSize = NewUDim2(1, 0, Ratio, 0);
                    local LabelPos = NewUDim2(0.5, 0, 1 - Ratio, 0);
                    if Fill.Size ~= FillSize then Fill.Size = FillSize; end;
                    if Label.Position ~= LabelPos then Label.Position = LabelPos; end;
                end;
                local Text = Format('%.1fs', Remaining);
                if Label.Text ~= Text then Label.Text = Text; end;
                local Picker = Flags['ReloadBarColor'];
                local FillColor = (Picker and Picker.Color) or (Library.AccentColor or NewRGB(152, 188, 255));
                local FillTrans = Clamp((Picker and Picker.Transparency) or 0, 0, 1);
                local InnerColor = (Library and Library.WindowBgColor) or NewRGB(28, 29, 35);
                local OutlineColor = (Library and Library.WindowOuterColor) or NewRGB(7, 8, 10);
                if Fill.BackgroundColor3 ~= FillColor then Fill.BackgroundColor3 = FillColor; end;
                if Fill.BackgroundTransparency ~= FillTrans then Fill.BackgroundTransparency = FillTrans; end;
                if Inner.BackgroundColor3 ~= InnerColor then Inner.BackgroundColor3 = InnerColor; end;
                if Outline.BackgroundColor3 ~= OutlineColor then Outline.BackgroundColor3 = OutlineColor; end;
                local Font = (Library and Library.Fonts and Library.Fonts.title) or (Draw and Draw.Fonts and Draw.Fonts.SmallestPixel);
                if Font and Label.FontFace ~= Font then Label.FontFace = Font; end;
            end));
        end;

        do --// Perfect Farm
            if RaycastUtil and type(RaycastUtil.Raycast) == 'function' and type(HookFunction) == 'function' then
                local OldRaycast;
                OldRaycast = HookFunction(RaycastUtil.Raycast, LPH_NO_VIRTUALIZE(function(self, ...)
                    if not CheckCaller() and Flags['PerfectFarm'] then
                        local Out = { OldRaycast(self, ...) };
                        local HitInstance = Out[1];
                        if typeof(HitInstance) == 'Instance' and typeof(Out[2]) == 'Vector3' then
                            local Model = HitInstance.Parent;
                            if Model and Model:IsA('Model') then
                                local Folder = Model.Parent;
                                if Folder and Folder:IsA('Folder') and (Folder.Name == 'Trees' or Folder.Name == 'Nodes') then
                                    local Critical = Model:FindFirstChild('NodeSpark') or Model:FindFirstChild('TreeX');
                                    if Critical and Critical:IsA('Model') and Critical.PrimaryPart then
                                        Out[1] = Critical.PrimaryPart;
                                    end;
                                end;
                            end;
                        end;
                        return unpack(Out);
                    end;
                    return OldRaycast(self, ...);
                end));
            end;
        end;
    end;
    do --// RunService
        local function BarrelScreen(UseAim)
            local VP = Camera.ViewportSize;
            if Fallen.IsBow then
                return NewVector2(VP.X * 0.5, VP.Y * 0.5);
            end;
            local Barrel = Fallen.BarrelPart;
            if not (Barrel and Barrel:IsA('BasePart')) then return nil; end;
            local World = UseAim and (Barrel.Position + Barrel.CFrame.LookVector * 9999) or Barrel.Position;
            local S = Camera:WorldToViewportPoint(World);
            if S.Z <= 0 then return nil; end;
            return NewVector2(S.X, S.Y);
        end;
        local LastBarrelScan = 0;
        Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
            local Barrel = Fallen.BarrelPart;
            if Barrel and Barrel.Parent then
                return;
            end;
            local Now = Tick();
            if Now - LastBarrelScan < 0.1 then return; end;
            LastBarrelScan = Now;
            local Container = Cache.Workspace:FindFirstChild('VFX');
            local VMs = Container and Container:FindFirstChild('VMs');
            local VM = VMs and VMs:FindFirstChildOfClass('Model');
            local Weapon = VM and VM:FindFirstChild('Weapon');
            local Attachments = Weapon and Weapon:FindFirstChild('Attachments');
            local Found = Weapon and Weapon:FindFirstChild('FlashPart');
            if Attachments then
                for _, A in next, Attachments:GetChildren() do
                    local Flash = A:FindFirstChild('FlashPart');
                    if Flash then Found = Flash; break; end;
                end;
            end;
            Fallen.BarrelPart = Found;
        end));

        local LastTargetSelect = 0;
        local LastHitpartVisualUpdate = 0;
        Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
            local Now = Tick();
            if Fallen.UpdateHitpartVisualizer and Now - LastHitpartVisualUpdate >= 1 / 30 then
                LastHitpartVisualUpdate = Now;
                Fallen:UpdateHitpartVisualizer();
            end;

            if not (Flags['Snapline'] or Flags['TargetIndicator'] or Flags['HitpartVisualizer'] or Flags['FOVCirclePosition'] == 'Target' or (Flags['Crosshair'] and Flags['CrosshairPosition'] == 'Target')) then
                Fallen.Target = nil;
                return;
            end;
            local CamCF = Camera.CFrame;
            local SelectInterval = 0.03;
            if Now - LastTargetSelect < SelectInterval then
                local T = Fallen.Target;
                if T and T.Part and T.Part.Parent then
                    local S = Camera:WorldToViewportPoint(T.Part.Position);
                    if S.Z > 0 then
                        T.Screen = NewVector2(S.X, S.Y);
                    else
                        Fallen.Target = nil;
                    end;
                end;
                return;
            end;
            LastTargetSelect = Now;
            local Viewport = Camera.ViewportSize;
            local Center;
            local FovMode = Flags['FOVCirclePosition'] or 'Mouse';
            if FovMode == 'Barrel' then
                Center = BarrelScreen(true);
            elseif FovMode == 'Center' then
                Center = NewVector2(Viewport.X * 0.5, Viewport.Y * 0.5);
            end;
            if not Center then Center = Cache.UserInputService:GetMouseLocation(); end;
            local FovSq;
            if Flags['FOVCircle'] then
                local Degrees = Clamp(ToNumber(Flags['FOVCircleRadius']) or 360, 1, 360);
                if Degrees < 180 then
                    local Radius = Tan(Rad(Degrees * 0.5)) / Max(Tan(Rad(Camera.FieldOfView * 0.5)), 0.001) * (Viewport.Y * 0.5);
                    FovSq = Radius * Radius;
                end;
            end;
            local CamPos = CamCF.Position;
            local BestPart, BestChar, BestPlayer, BestScreen, BestDist = nil, nil, nil, nil, 9e9;
            local MaxTargetDistSq = 1500 * 1500;
            for _, Player in next, Cache.Players:GetPlayers() do
                if Player ~= Client then
                    local Char = Player.Character;
                    if Char and Char.Parent then
                        local Humanoid = Char:FindFirstChildOfClass('Humanoid');
                        if Humanoid and Humanoid.Health > 0 then
                            local Part = Char:FindFirstChild('HumanoidRootPart') or Char:FindFirstChild('Head');
                            if Part then
                                local Delta = CamPos - Part.Position;
                                if Delta.X * Delta.X + Delta.Y * Delta.Y + Delta.Z * Delta.Z <= MaxTargetDistSq then
                                    local Screen = Camera:WorldToViewportPoint(Part.Position);
                                    if Screen.Z > 0 then
                                        local Dx, Dy = Screen.X - Center.X, Screen.Y - Center.Y;
                                        local D = Dx * Dx + Dy * Dy;
                                        if D < BestDist and (not FovSq or D <= FovSq) then
                                            BestDist, BestPart, BestChar, BestPlayer, BestScreen = D, Part, Char, Player, Screen;
                                        end;
                                    end;
                                end;
                            end;
                        end;
                    end;
                end;
            end;
            local AICache = Entities and Entities.AICache;
            if AICache then
                for _, Entity in next, AICache do
                    if Entity and not Entity.IsPreview then
                        local Char = Entity.Character;
                        if Char and Char.Parent then
                            local Humanoid = Char:FindFirstChildOfClass('Humanoid');
                            if Humanoid and Humanoid.Health > 0 then
                                local Part = Char:FindFirstChild('HumanoidRootPart') or Char:FindFirstChild('Head');
                                if Part then
                                    local Delta = CamPos - Part.Position;
                                    if Delta.X * Delta.X + Delta.Y * Delta.Y + Delta.Z * Delta.Z <= MaxTargetDistSq then
                                        local Screen = Camera:WorldToViewportPoint(Part.Position);
                                        if Screen.Z > 0 then
                                            local Dx, Dy = Screen.X - Center.X, Screen.Y - Center.Y;
                                            local D = Dx * Dx + Dy * Dy;
                                            if D < BestDist and (not FovSq or D <= FovSq) then
                                                BestDist, BestPart, BestChar, BestPlayer, BestScreen = D, Part, Char, nil, Screen;
                                            end;
                                        end;
                                    end;
                                end;
                            end;
                        end;
                    end;
                end;
            end;
            if BestPart then
                Fallen.Target = { Part = BestPart, Char = BestChar, Player = BestPlayer, Screen = NewVector2(BestScreen.X, BestScreen.Y) };
            else
                Fallen.Target = nil;
            end;
        end));

        Fallen.ActiveTarget = function()
            local Part = Targeting and Targeting.TargetPart;
            if Part and Part.Parent then
                local Char = Part.Parent;
                local Player = Cache.Players:GetPlayerFromCharacter(Char);
                return Part, Char, Player;
            end;
            local T = Fallen.Target;
            if T then return T.Part, T.Char, T.Player; end;
            return nil, nil, nil;
        end;

        Fallen.ActiveTargetScreen = function()
            local Part = Targeting and Targeting.TargetPart;
            if Part and Part.Parent then
                local Screen = Camera:WorldToViewportPoint(Part.Position);
                if Screen.Z > 0 then return NewVector2(Screen.X, Screen.Y); end;
                return nil;
            end;
            local T = Fallen.Target;
            return T and T.Screen or nil;
        end;

        Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function(Dt)
            local Circle = Fallen.FOV;
            if not Circle then
                return;
            end;
            if not Flags['FOVCircle'] then
                Circle:SetVisible(false);
                return;
            end;
            local Viewport = Camera.ViewportSize;
            local Degrees = Clamp(ToNumber(Flags['FOVCircleRadius']) or 360, 1, 360);
            local Radius = Max(Viewport.X, Viewport.Y);
            if Degrees < 180 then
                Radius = Tan(Rad(Degrees * 0.5)) / Max(Tan(Rad(Camera.FieldOfView * 0.5)), 0.001) * (Viewport.Y * 0.5);
            end;
            local Mode = Flags['FOVCirclePosition'] or 'Mouse';
            local Position;
            if Mode == 'Barrel' then
                Position = BarrelScreen(true);
            elseif Mode == 'Target' then
                Position = Fallen.ActiveTargetScreen();
            elseif Mode == 'Mouse' then
                Position = Cache.UserInputService:GetMouseLocation();
            end;
            if not Position then
                Position = NewVector2(Viewport.X * 0.5, Viewport.Y * 0.5);
            end;
            Circle:SetPosition(Position);
            local Picker = Flags['FOVCircleGradient1'];
            local Picker2 = Flags['FOVCircleGradient2'];
            local Color = (Picker and Picker.Color) or (Library.AccentColor or Color3.fromRGB(152, 188, 255));
            local Color2 = (Picker2 and Picker2.Color) or Color;
            Circle.GlowSize = ToNumber(Flags['FOVCircleGlowSize']) or 18;
            Circle:Update({
                Visible = true;
                Radius = Radius;
                Color1 = Color;
                Color2 = Color2;
                Glow = Flags['FOVCircleGlow'] == true;
                Fill = Flags['FOVCircleFill'] == true;
                Rotate = Flags['FOVCircleRotate'] == true;
                FillTransparency = 0.88;
            }, Dt);
        end));

        Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
            local Line = Fallen.Snapline;
            local Outline = Fallen.SnaplineOutline;
            if not (Line and Outline) then
                return;
            end;
            if not Flags['Snapline'] then
                Line.Visible = false;
                Outline.Visible = false;
                return;
            end;
            local T = Fallen.Target;
            local Part = T and T.Part;
            if not (Part and Part.Parent) then
                Line.Visible = false;
                Outline.Visible = false;
                return;
            end;
            local Mode = Flags['SnaplinePosition'] or 'Mouse';
            local Origin;
            if Mode == 'Barrel' then
                Origin = BarrelScreen(false);
            elseif Mode == 'Mouse' then
                Origin = Cache.UserInputService:GetMouseLocation();
            end;
            if not Origin then
                local VP = Camera.ViewportSize;
                Origin = NewVector2(VP.X * 0.5, VP.Y * 0.5);
            end;
            local Finish = T.Screen;
            local Picker = Flags['SnaplineColor'];
            local Color = (Picker and Picker.Color) or (Library.AccentColor or Color3.fromRGB(152, 188, 255));
            Outline.From = Origin;
            Outline.To = Finish;
            Outline.Visible = true;
            Line.From = Origin;
            Line.To = Finish;
            Line.Color = Color;
            Line.Visible = true;
        end));

        local IndicatorOrder = { 'Target Name', 'Health', 'Target Status', 'Remaining Ammo', 'Ragebot Status' };
        Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
            local Labels = Fallen.IndicatorLabels;
            if not Labels then
                return;
            end;
            if not Flags['TargetIndicator'] then
                for _, Label in next, Labels do Label.Visible = false; end;
                return;
            end;
            local T = Fallen.Target;
            local Part = T and T.Part;
            local Char = T and T.Char;
            if not (Part and Char and Char.Parent) then
                for _, Label in next, Labels do Label.Visible = false; end;
                return;
            end;
            local Player = T.Player;
            local Mode = Flags['TargetIndicatorPosition'] or 'Mouse';
            local Base;
            if Mode == 'Target' then
                Base = T.Screen;
            elseif Mode == 'Barrel' then
                Base = BarrelScreen(false);
            elseif Mode == 'Mouse' then
                Base = Cache.UserInputService:GetMouseLocation();
            end;
            if not Base then
                local VP = Camera.ViewportSize;
                Base = NewVector2(VP.X * 0.5, VP.Y * 0.5);
            end;
            local Displays = Flags['TargetIndicatorDisplays'];
            local Humanoid = Char:FindFirstChildOfClass('Humanoid');
            local OffsetY = 0;
            for _, Name in next, IndicatorOrder do
                local Label = Labels[Name];
                local Show = type(Displays) == 'table' and (Displays[Name] == true or Find(Displays, Name) ~= nil);
                local Text, Color = '', NewColor3(1, 1, 1);
                if Show then
                    if Name == 'Target Name' then
                        local IsRealPlayer = Player and typeof(Player) == 'Instance' and Player:IsA('Player');
                        Text = (IsRealPlayer and ((Flags['UseDisplayName'] and Player.DisplayName) or Player.Name)) or (Char:GetAttribute('DisplayName') or Char.Name or '');
                    elseif Name == 'Health' and Humanoid then
                        Text = Floor(Humanoid.Health) .. '/' .. Floor(Humanoid.MaxHealth);
                    elseif Name == 'Health' and not Humanoid then
                        local BtrHealth = Char.Name == 'BTR' and Char:GetAttribute('Health');
                        if type(BtrHealth) == 'number' then
                            Text = Floor(BtrHealth) .. '';
                        end;
                    elseif Name == 'Target Status' then
                        local WeaponRange = Fallen.WeaponRange and (Fallen.WeaponRange - 100);
                        local OutOfRange = WeaponRange and Part and (Camera.CFrame.Position - Part.Position).Magnitude > WeaponRange;
                        local OnTarget = Targeting and Targeting.Manipulated
                            and ((Targeting.ManipulatedPart and IsDescendantOf(Targeting.ManipulatedPart, Char))
                                or (Targeting.TargetPart and IsDescendantOf(Targeting.TargetPart, Char)));
                        local Resolved = OnTarget and Targeting.ManipulatedType == 'Resolved';
                        local Shifted = OnTarget and Targeting.ManipulatedType == 'OriginShift';
                        local Wallbanged = OnTarget and Targeting.ManipulatedType == 'Wallbang';
                        local TargetShifted = OnTarget and Targeting.ManipulatedType == 'TargetShift';
                        local CrossShifted = OnTarget and Targeting.ManipulatedType == 'CrossShift';
                        if OutOfRange then
                            Text = 'Out of range';
                            Color = NewColor3(1, 0.1, 0.1);
                        elseif Resolved then
                            Text = 'Resolved';
                            local Picker = Flags['OriginShiftColor'];
                            Color = (Picker and Picker.Color) or NewColor3(0.75, 0.47, 1);
                        elseif Shifted then
                            if Flags['TeleportPeek2'] then
                                Text = 'TELEPORT';
                            else
                                Text = 'Origin Shifted';
                            end;
                            local Picker = Flags['OriginShiftColor'];
                            Color = (Picker and Picker.Color) or NewColor3(1, 0.31, 0.31);
                        elseif Wallbanged then
                            Text = 'Wallbang';
                            local Picker = Flags['WallbangColor'];
                            Color = (Picker and Picker.Color) or NewColor3(1, 0.31, 0.31);
                        elseif TargetShifted then
                            Text = 'Target Shifted';
                            local Picker = Flags['TargetShiftColor'];
                            Color = (Picker and Picker.Color) or NewColor3(1, 0.78, 0.27);
                        elseif CrossShifted then
                            Text = 'Cross Shifted';
                            local O = Flags['OriginShiftColor'];
                            local T = Flags['TargetShiftColor'];
                            Color = ((O and O.Color) or NewColor3(1, 0.31, 0.31)):Lerp((T and T.Color) or NewColor3(1, 0.78, 0.27), 0.5);
                        else
                        local Now = Tick();
                        if Fallen.VisChar ~= Char or not Fallen.VisNext or Now >= Fallen.VisNext then
                            Fallen.VisChar, Fallen.VisNext = Char, Now + 0.02;
                            local Params = Fallen.IndicatorRay or RaycastParams.new();
                            Fallen.IndicatorRay = Params;
                            Params.FilterType = Enum.RaycastFilterType.Exclude;
                            Params.FilterDescendantsInstances = { Client.Character, Char, Cache.Workspace:FindFirstChild('VFX') };
                            local Origin = Camera.CFrame.Position;
                            Fallen.VisHidden = Cache.Workspace:Raycast(Origin, Part.Position - Origin, Params) ~= nil;
                        end;
                        if Fallen.VisHidden then Text = 'Hidden'; Color = NewColor3(0.7, 0.7, 0.7); else Text = 'Visible'; Color = NewColor3(0.1, 0.95, 0.2); end;
                        end;
                    elseif Name == 'Remaining Ammo' then
                        local VC = Client.Character and Client.Character:FindFirstChild('ViewmodelController');
                        local Equipped = VC and VC:GetAttribute('Equipped');
                        local Ammo = VC and VC:GetAttribute('LocalAmmo');
                        if VC and Equipped and Equipped ~= 0 and type(Ammo) == 'number' then
                            if Fallen.AmmoSlot ~= Equipped then
                                Fallen.AmmoSlot = Equipped;
                                Fallen.AmmoMax = Ammo;
                            end;
                            if Ammo > (Fallen.AmmoMax or 0) then Fallen.AmmoMax = Ammo; end;
                            if (Fallen.AmmoMax or 0) > 0 then
                                Text = Ammo .. '/' .. Fallen.AmmoMax;
                                Color = NewColor3(0, 0.35, 0.75);
                            end;
                        end;
                    elseif Name == 'Ragebot Status' then
                        if Flags['Ragebot'] and Fallen.RagebotActive ~= false then
                            local Reloading = Flags['ReloadExploit'] and (Tick() - (Fallen.LastReloadExploit or 0)) < 0.25;
                            local Shooting = (Tick() - (Fallen.LastAutoShot or 0)) < 0.3;
                            if Reloading then
                                Text = 'Reloading'; Color = NewColor3(1, 0.7, 0.2);
                            elseif Shooting then
                                Text = 'Shooting'; Color = NewColor3(1, 0.4, 0.4);
                            else
                                Text = 'Searching'; Color = NewColor3(0.7, 0.7, 0.7);
                            end;
                        end;
                    end;
                end;
                if Label then
                    if Text ~= '' then
                        if Label.Text ~= Text then Label.Text = Text; end;
                        Label.TextColor3 = Color;
                        Label.Position = NewUDim2(0, Base.X, 0, Base.Y + OffsetY);
                        Label.Visible = true;
                        OffsetY = OffsetY + 10;
                    else
                        Label.Visible = false;
                    end;
                end;
            end;
        end));

        do
            local Order = { 'Held Item', 'Hotbar', 'Health', 'Ammo', 'Status', 'Max Range', 'Visible to' };
            local ColorFlags = {
                ['Held Item'] = 'HeldItemColor',
                ['Hotbar'] = 'HotbarColor',
                ['Health'] = 'HealthColor',
                ['Ammo'] = 'AmmoColor',
                ['Status'] = 'StatusColor',
                ['Max Range'] = 'MaxRangeColor',
                ['Visible to'] = 'VisibleToColor',
            };
            local LFont = (Library and Library.Fonts and Library.Fonts.title) or (Draw and Draw.Fonts and Draw.Fonts.SmallestPixel);

            local Gui = NewInstance('ScreenGui');
            Gui.Name = '\0';
            Gui.IgnoreGuiInset = true;
            Gui.ResetOnSpawn = false;
            Gui.DisplayOrder = 999;
            Gui.Enabled = false;
            pcall(function() Gui.Parent = (gethui and gethui()) or Cache.CoreGui; end);

            local Holder = NewInstance('Frame');
            Holder.AnchorPoint = NewVector2(0.5, 0);
            Holder.AutomaticSize = Enum.AutomaticSize.XY;
            Holder.BackgroundTransparency = 1;
            Holder.Parent = Gui;

            local Layout = NewInstance('UIListLayout');
            Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center;
            Layout.SortOrder = Enum.SortOrder.LayoutOrder;
            Layout.Padding = NewUDim(0, -1);
            Layout.Parent = Holder;

            local function MakeLine(LayoutOrder)
                local Label = NewInstance('TextLabel');
                Label.AutomaticSize = Enum.AutomaticSize.XY;
                Label.BackgroundTransparency = 1;
                Label.FontFace = LFont;
                Label.RichText = true;
                Label.Text = '';
                Label.TextColor3 = NewColor3(1, 1, 1);
                Label.TextSize = 9;
                Label.TextStrokeTransparency = 0;
                Label.TextXAlignment = Enum.TextXAlignment.Center;
                Label.TextYAlignment = Enum.TextYAlignment.Top;
                Label.LayoutOrder = LayoutOrder;
                Label.Visible = false;
                Label.Parent = Holder;
                return Label;
            end;

            local Lines = {};
            for i, Name in next, Order do Lines[Name] = MakeLine(i + 3); end;

            local BarIconGap = NewInstance('Frame');
            BarIconGap.BackgroundTransparency = 1;
            BarIconGap.BorderSizePixel = 0;
            BarIconGap.Size = NewUDim2(0, 0, 0, -2);
            BarIconGap.LayoutOrder = 1;
            BarIconGap.Visible = false;
            BarIconGap.Parent = Holder;

            local IconTextGap = NewInstance('Frame');
            IconTextGap.BackgroundTransparency = 1;
            IconTextGap.BorderSizePixel = 0;
            IconTextGap.Size = NewUDim2(0, 0, 0, -2);
            IconTextGap.LayoutOrder = 3;
            IconTextGap.Visible = false;
            IconTextGap.Parent = Holder;

            local HeldIcon = NewInstance('ImageLabel');
            HeldIcon.AnchorPoint = NewVector2(0.5, 0);
            HeldIcon.BackgroundTransparency = 1;
            HeldIcon.Size = NewUDim2(0, 35, 0, 35);
            HeldIcon.ScaleType = Enum.ScaleType.Fit;
            HeldIcon.ImageColor3 = NewColor3(1, 1, 1);
            HeldIcon.LayoutOrder = 2;
            HeldIcon.Visible = false;
            HeldIcon.Parent = Holder;

            local ArmorBar = NewInstance('Frame');
            ArmorBar.BackgroundColor3 = NewRGB(36, 36, 36);
            ArmorBar.BorderSizePixel = 0;
            ArmorBar.Size = NewUDim2(0, 130, 0, 3);
            ArmorBar.LayoutOrder = 0;
            ArmorBar.Visible = false;
            ArmorBar.Parent = Holder;
            local ArmorStroke = NewInstance('UIStroke');
            ArmorStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
            ArmorStroke.LineJoinMode = Enum.LineJoinMode.Miter;
            ArmorStroke.Color = NewColor3(0, 0, 0);
            ArmorStroke.Parent = ArmorBar;
            local ArmorFill = NewInstance('Frame');
            ArmorFill.AnchorPoint = NewVector2(0, 0);
            ArmorFill.Position = NewUDim2(0, 0, 0, 0);
            ArmorFill.BackgroundColor3 = NewColor3(1, 1, 1);
            ArmorFill.BorderSizePixel = 0;
            ArmorFill.Size = NewUDim2(0, 0, 1, 0);
            ArmorFill.Parent = ArmorBar;

            local ArmorResCache = {};
            local function ArmorResistance(Name)
                local Id = tostring(Name):match('^Armor_(%d+)');
                if not Id then return 0; end;
                Id = tonumber(Id);
                if ArmorResCache[Id] ~= nil then return ArmorResCache[Id]; end;
                local Res = 0;
                local Item = Items and Items[Id];
                if Item and Item.Type == 'Armor' and Item.Resistances and Item.MaxDurability
                    and (tostring(Item.Name):find('Chestplate') or tostring(Item.Name):find('Leggings') or tostring(Item.Name):find('Helmet') or tostring(Item.Name):find('Hazmat')) then
                    local R = Item.Resistances;
                    Res = ((R.Legs and R.Legs.Bullet) or 0) + ((R.Chest and R.Chest.Bullet) or 0) + ((R.Head and R.Head.Bullet) or 0);
                end;
                ArmorResCache[Id] = Res;
                return Res;
            end;

            local function RefreshItems(Char)
                local Now = Tick();
                if Now - (Fallen.LIItemsNext or 0) <= 0.25 then return; end;
                Fallen.LIItemsNext = Now;
                local Held, HeldName, Slots = '', '', {};
                local IC = Char:FindFirstChild('InventoryController');
                local VC = Char:FindFirstChild('ViewmodelController');
                if IC and IC:FindFirstChild('Fetch') then
                    local Ok, Inv = pcall(function() return IC.Fetch:Invoke(); end);
                    if Ok and type(Inv) == 'table' and type(Inv.Toolbar) == 'table' then
                        local Equipped = VC and VC:GetAttribute('Equipped');
                        for Slot, It in next, Inv.Toolbar do
                            if type(It) == 'table' and It.ID then
                                local Def = Items and Items[It.ID];
                                local SlotNumber = tonumber(Slot) or 0;
                                if Def and Def.Name and SlotNumber ~= Equipped then
                                    Slots[#Slots + 1] = { SlotNumber, tostring(Def.Name):upper() };
                                end;
                            end;
                        end;
                        local Equip = Equipped ~= nil and Inv.Toolbar[Equipped];
                        if type(Equip) == 'table' and Equip.ID then
                            local Def = Items and Items[Equip.ID];
                            if Def and Def.Name then Held = tostring(Def.Name):upper(); HeldName = tostring(Def.Name); end;
                        end;
                    end;
                end;
                table.sort(Slots, function(A, B) return A[1] < B[1]; end);
                local List = {};
                for _, E in next, Slots do List[#List + 1] = E[2]; end;
                Fallen.LIHotbarText = table.concat(List, '\n');
                Fallen.LIHeldText = Held;
                Fallen.LIHeldName = HeldName;
            end;

            local DisplayedArmor;
            local ArmorPct = 0;
            local NextArmorScan = 0;
            local VisParams = RaycastParams.new();
            VisParams.FilterType = Enum.RaycastFilterType.Exclude;
            local LastVis, VisText = 0, '';
            local SelectedLocalInfo = {};
            local LastLocalInfoOptions;
            local NextLocalInfoOptionsScan = 0;

            Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function(Dt)
                if not (Flags['LocalInfo'] and Flags['ThirdPerson']) then
                    if Gui.Enabled then Gui.Enabled = false; end;
                    if HeldIcon.Visible then HeldIcon.Visible = false; end;
                    DisplayedArmor = nil;
                    return;
                end;
                local Char = Client.Character;
                local Root = Char and Char:FindFirstChild('HumanoidRootPart');
                local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
                if not (Root and Hum and Hum.Health > 0) then
                    if Gui.Enabled then Gui.Enabled = false; end;
                    if HeldIcon.Visible then HeldIcon.Visible = false; end;
                    DisplayedArmor = nil;
                    return;
                end;
                local Feet = Root.Position - UpVector3_3;
                local Screen = Camera:WorldToViewportPoint(Feet);
                if Screen.Z <= 0 then
                    if Gui.Enabled then Gui.Enabled = false; end;
                    if HeldIcon.Visible then HeldIcon.Visible = false; end;
                    return;
                end;
                Gui.Enabled = true;
                Holder.Position = NewUDim2(0, Screen.X, 0, Screen.Y - 1);

                local Opts = Flags['LocalInfoOptions'];
                local Now = Tick();
                if Opts ~= LastLocalInfoOptions or Now >= NextLocalInfoOptionsScan then
                    LastLocalInfoOptions = Opts;
                    NextLocalInfoOptionsScan = Now + 0.25;
                    table.clear(SelectedLocalInfo);
                    if type(Opts) == 'table' then
                        for Key, Value in next, Opts do
                            if type(Key) == 'string' then
                                SelectedLocalInfo[Key] = Value == true;
                            elseif type(Value) == 'string' then
                                SelectedLocalInfo[Value] = true;
                            end;
                        end;
                    end;
                end;

                for _, Name in next, Order do
                    local Label = Lines[Name];
                    local Text = '';
                    if SelectedLocalInfo[Name] then
                        if Name == 'Held Item' then
                            RefreshItems(Char);
                            local Icon = Fallen.LIHeldName and Fallen.WeaponIcon(Fallen.LIHeldName);
                            if Icon then
                                if HeldIcon.Image ~= Icon then HeldIcon.Image = Icon; end;
                                local P = Flags['HeldItemColor'];
                                local IconColor = (P and P.Color) or NewColor3(1, 1, 1);
                                if HeldIcon.ImageColor3 ~= IconColor then HeldIcon.ImageColor3 = IconColor; end;
                                if not HeldIcon.Visible then HeldIcon.Visible = true; end;
                            else
                                if HeldIcon.Visible then HeldIcon.Visible = false; end;
                            end;
                        elseif Name == 'Hotbar' then
                            RefreshItems(Char);
                            Text = Fallen.LIHotbarText or '';
                        elseif Name == 'Health' then
                            Text = Floor(Hum.Health) .. '/' .. Floor(Hum.MaxHealth);
                        elseif Name == 'Ammo' then
                            local VC = Char:FindFirstChild('ViewmodelController');
                            local Equipped = VC and VC:GetAttribute('Equipped');
                            local Ammo = VC and VC:GetAttribute('LocalAmmo');
                            if VC and Equipped and Equipped ~= 0 and type(Ammo) == 'number' then
                                if Fallen.LIAmmoSlot ~= Equipped then Fallen.LIAmmoSlot = Equipped; Fallen.LIAmmoMax = Ammo; end;
                                if Ammo > (Fallen.LIAmmoMax or 0) then Fallen.LIAmmoMax = Ammo; end;
                                if (Fallen.LIAmmoMax or 0) > 0 then Text = Ammo .. '/' .. Fallen.LIAmmoMax; end;
                            end;
                        elseif Name == 'Status' then
                            local S = {};
                            if Flags['Underground'] then S[#S + 1] = 'Underground'; end;
                            if Flags['FakePosition'] then S[#S + 1] = 'Fake Position'; end;
                            if Flags['Fakelag'] then S[#S + 1] = 'Fakelag'; end;
                            if Flags['PacketChoke'] then
                                local ChokeEnd = Fallen._packetChokeEnd;
                                local Remaining = type(ChokeEnd) == 'number' and Max(ChokeEnd - Tick(), 0) or 0;
                                if Fallen._packetChokePriming and Remaining > 0 then
                                    S[#S + 1] = ('Choking [%.1fs]'):format(Remaining);
                                else
                                    S[#S + 1] = 'Packet Choke';
                                end;
                            end;
                            if Flags['Flight'] then S[#S + 1] = 'Flying'; end;
                            -- if Flags['DesyncResolver'] then S[#S + 1] = 'desync'; end;
                            Text = table.concat(S, ', ');
                        elseif Name == 'Max Range' then
                            local R = Fallen.WeaponRange;
                            if type(R) == 'number' and R > 0 then Text = 'Max Range - ' .. Floor(R); end;
                        elseif Name == 'Visible to' then
                            local Now = Tick();
                            if Now - LastVis > 0.2 then
                                LastVis = Now;
                                local MyHead = Char:FindFirstChild('Head') or Root;
                                local VFX = Cache.Workspace:FindFirstChild('VFX');
                                local Names = {};
                                for _, Pl in next, Cache.Players:GetPlayers() do
                                    if Pl ~= Client then
                                        local PC = Pl.Character;
                                        local PH = PC and (PC:FindFirstChild('Head') or PC:FindFirstChild('HumanoidRootPart'));
                                        local PHum = PC and PC:FindFirstChildOfClass('Humanoid');
                                        if PH and PHum and PHum.Health > 0 then
                                            VisParams.FilterDescendantsInstances = { Char, PC, VFX };
                                            local Origin = PH.Position;
                                            if not Cache.Workspace:Raycast(Origin, MyHead.Position - Origin, VisParams) then
                                                Names[#Names + 1] = (Flags['UseDisplayName'] and Pl.DisplayName) or Pl.Name;
                                            end;
                                        end;
                                    end;
                                end;
                                VisText = table.concat(Names, ', ');
                            end;
                            Text = VisText;
                        end;
                    end;
                    if Text ~= '' then
                        if Label.Text ~= Text then Label.Text = Text; end;
                        local P = Flags[ColorFlags[Name]];
                        local TextColor = (P and P.Color) or NewColor3(1, 1, 1);
                        if Label.TextColor3 ~= TextColor then Label.TextColor3 = TextColor; end;
                        if not Label.Visible then Label.Visible = true; end;
                    elseif Label.Visible then
                        Label.Visible = false;
                    end;
                end;
                if HeldIcon.Visible and not SelectedLocalInfo['Held Item'] then HeldIcon.Visible = false; end;

                if SelectedLocalInfo['Armorbar'] then
                    local Now = Tick();
                    if Now >= NextArmorScan then
                        NextArmorScan = Now + 0.12;
                        local Total = 0;
                        for _, C in next, Char:GetChildren() do Total = Total + ArmorResistance(C.Name); end;
                        ArmorPct = Clamp(Total / 105, 0, 1);
                    end;
                    local Pct = ArmorPct;
                    local Displayed = DisplayedArmor;
                    if not Displayed then
                        Displayed = Pct;
                    else
                        local Alpha = 1 - math.exp(-12 * Dt);
                        Displayed = Displayed + (Pct - Displayed) * Alpha;
                        if math.abs(Pct - Displayed) < 0.001 then Displayed = Pct; end;
                    end;
                    DisplayedArmor = Displayed;
                    local P = Flags['ArmorbarColor'];
                    local FillColor = (P and P.Color) or NewColor3(1, 1, 1);
                    if ArmorFill.BackgroundColor3 ~= FillColor then ArmorFill.BackgroundColor3 = FillColor; end;
                    local FillSize = NewUDim2(Displayed, 0, 1, 0);
                    if ArmorFill.Size ~= FillSize then ArmorFill.Size = FillSize; end;
                    if not ArmorBar.Visible then ArmorBar.Visible = true; end;
                elseif ArmorBar.Visible then
                    ArmorBar.Visible = false;
                    DisplayedArmor = nil;
                end;
                local AnyTextVisible = false;
                for _, Label in next, Lines do
                    if Label.Visible then AnyTextVisible = true; break; end;
                end;
                local ShowBarIconGap = ArmorBar.Visible and HeldIcon.Visible;
                local ShowIconTextGap = HeldIcon.Visible and AnyTextVisible;
                if BarIconGap.Visible ~= ShowBarIconGap then BarIconGap.Visible = ShowBarIconGap; end;
                if IconTextGap.Visible ~= ShowIconTextGap then IconTextGap.Visible = ShowIconTextGap; end;
            end));
        end;

        Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function(Dt)
            local List = Fallen.HitVisuals;
            if not List or #List == 0 then
                return;
            end;
            local Now = Tick();
            local Enabled = Flags['Hitmarkers'];
            local Mode = Flags['HitmarkerPosition'] or 'Center';
            local Lifetime = Max(ToNumber(Flags['HitmarkerLifetime']) or 1, 0.1);
            local Picker = Flags['HitmarkerColor'];
            local Color = (Picker and Picker.Color) or (Library.AccentColor or Color3.fromRGB(152, 188, 255));
            local Size = Clamp(ToNumber(Flags['HitmarkerSize']) or 40, 10, 120);
            local Viewport = Camera.ViewportSize;
            for Index = #List, 1, -1 do
                local Data = List[Index];
                local Elapsed = Now - Data.StartedAt;
                if not Enabled or Elapsed > Lifetime then
                    if Data.Container then Data.Container:Destroy(); end;
                    Remove(List, Index);
                else
                    local Anchor, OnScreen;
                    if Mode == 'Target' then
                        local WorldPos = Data.WorldPos;
                        if Data.HitPart and Data.HitPart.Parent and Data.HitPart:IsA('BasePart') then
                            WorldPos = Data.HitPart.Position;
                        end;
                        if typeof(WorldPos) == 'Vector3' then
                            local Screen = Camera:WorldToViewportPoint(WorldPos);
                            if Screen.Z > 0 then
                                Anchor = NewVector2(Screen.X, Screen.Y);
                                OnScreen = true;
                            end;
                        end;
                    elseif Mode == 'Barrel' and not Fallen.IsBow and Fallen.BarrelPart and Fallen.BarrelPart:IsA('BasePart') then
                        local Screen = Camera:WorldToViewportPoint(Fallen.BarrelPart.Position + Fallen.BarrelPart.CFrame.LookVector * 9999);
                        if Screen.Z > 0 and Screen.X >= 0 and Screen.X <= Viewport.X and Screen.Y >= 0 and Screen.Y <= Viewport.Y then
                            Anchor = NewVector2(Screen.X, Screen.Y);
                            OnScreen = true;
                        end;
                    end;
                    if not Anchor then
                        Anchor = NewVector2(Viewport.X * 0.5, Viewport.Y * 0.5);
                        OnScreen = true;
                    end;

                    if not Data.Container then
                        local Container = NewInstance('Frame');
                        Container.AnchorPoint = CenterVector2;
                        Container.BackgroundTransparency = 1;
                        Container.Size = NewUDim2(0, 40, 0, 40);
                        Container.ZIndex = 60;
                        Container.Visible = false;
                        Container.Parent = Fallen.HitmarkerGui;
                        local SizeScale = NewInstance('UIScale');
                        SizeScale.Parent = Container;
                        Data.SizeScale = SizeScale;
                        local Frame = NewInstance('Frame');
                        Frame.AnchorPoint = CenterVector2;
                        Frame.Position = NewUDim2(0.5, 0, 0.5, 0);
                        Frame.Size = NewUDim2(1, 0, 1, 0);
                        Frame.BackgroundTransparency = 1;
                        Frame.ZIndex = 60;
                        Frame.Parent = Container;
                        local Layout = {
                            { CenterVector2 + NewVector2(0, 0.5), NewUDim2(0.5, 0, 0.5 - (3 / 40), 0), NewUDim2(0, 3, 0, 13) },
                            { CenterVector2 - NewVector2(0, 0.5), NewUDim2(0.5, 0, 0.5 + (3 / 40), 0), NewUDim2(0, 3, 0, 13) },
                            { CenterVector2 + NewVector2(0.5, 0), NewUDim2(0.5 - (3 / 40), 0, 0.5, 0), NewUDim2(0, 13, 0, 3) },
                            { CenterVector2 - NewVector2(0.5, 0), NewUDim2(0.5 + (3 / 40), 0, 0.5, 0), NewUDim2(0, 13, 0, 3) },
                        };
                        local Outers, Inners = {}, {};
                        for I = 1, #Layout do
                            local Spec = Layout[I];
                            local Outer = NewInstance('Frame');
                            Outer.AnchorPoint = Spec[1];
                            Outer.Position = Spec[2];
                            Outer.Size = Spec[3];
                            Outer.BackgroundColor3 = NewColor3(0, 0, 0);
                            Outer.BorderSizePixel = 0;
                            Outer.ZIndex = 60;
                            Outer.Parent = Frame;
                            local OuterCorner = NewInstance('UICorner');
                            OuterCorner.CornerRadius = NewUDim(1, 0);
                            OuterCorner.Parent = Outer;
                            local Inner = NewInstance('Frame');
                            Inner.AnchorPoint = CenterVector2;
                            Inner.Position = NewUDim2(0.5, 0, 0.5, 0);
                            Inner.Size = NewUDim2(1, -2, 1, -2);
                            Inner.BackgroundColor3 = NewColor3(1, 1, 1);
                            Inner.BorderSizePixel = 0;
                            Inner.ZIndex = 61;
                            Inner.Parent = Outer;
                            local InnerCorner = NewInstance('UICorner');
                            InnerCorner.CornerRadius = NewUDim(1, 0);
                            InnerCorner.Parent = Inner;
                            Outers[I] = Outer;
                            Inners[I] = Inner;
                        end;
                        Data.Container = Container;
                        Data.Frame = Frame;
                        Data.Outers = Outers;
                        Data.Inners = Inners;
                    end;

                    local Container = Data.Container;
                    local Frame = Data.Frame;
                    local ContainerVisible = OnScreen and Anchor ~= nil;
                    if Container.Visible ~= ContainerVisible then Container.Visible = ContainerVisible; end;
                    if Container.Visible then
                        local ScaleSize = Size / 40;
                        if Data.SizeScale and Data.SizeScale.Scale ~= ScaleSize then Data.SizeScale.Scale = ScaleSize; end;
                        local Pos = NewUDim2(0, Anchor.X, 0, Anchor.Y);
                        if Container.Position ~= Pos then Container.Position = Pos; end;
                        local EndFadeStart = Lifetime - 0.3;
                        if not Data.Expanded and Elapsed < 0.1 then
                            local Scale = 1 + (3 * (Elapsed / 0.1));
                            Frame.Size = NewUDim2(Scale, 0, Scale, 0);
                        elseif not Data.Expanded then
                            Data.Expanded = true;
                            Frame.Size = NewUDim2(1, 0, 1, 0);
                        end;
                        Data.Rotation = (Data.Rotation + Dt * 120) % 360;
                        Frame.Rotation = Data.Rotation;
                        local Transparency = 0;
                        if Elapsed >= EndFadeStart then
                            local Progress = Clamp((Elapsed - EndFadeStart) / Max(Lifetime - EndFadeStart, 0.001), 0, 1);
                            local Shrink = 1 - (0.7 * Progress);
                            Frame.Size = NewUDim2(Shrink, 0, Shrink, 0);
                            Transparency = Progress;
                        end;
                        for I = 1, #Data.Inners do
                            local Inner = Data.Inners[I];
                            local Outer = Data.Outers[I];
                            if Inner.BackgroundColor3 ~= Color then Inner.BackgroundColor3 = Color; end;
                            if Inner.BackgroundTransparency ~= Transparency then Inner.BackgroundTransparency = Transparency; end;
                            if Outer.BackgroundTransparency ~= Transparency then Outer.BackgroundTransparency = Transparency; end;
                        end;
                    end;
                end;
            end;
        end));

        Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function(Dt)
            local List = Fallen.DamageNumbers;
            if not List or #List == 0 then
                return;
            end;
            local Now = Tick();
            local Enabled = Flags['DamageNumbers'];
            local Mode = Flags['DamageNumbersPosition'] or 'Target';
            local Lifetime = Max(ToNumber(Flags['DamageNumbersLifetime']) or 1.5, 0.1);
            local Picker = Flags['DamageNumbersColor'];
            local Color = (Picker and Picker.Color) or (Library.AccentColor or NewColor3(1, 1, 1));
            local Viewport = Camera.ViewportSize;
            for Index = #List, 1, -1 do
                local Data = List[Index];
                local Elapsed = Now - Data.StartedAt;
                if not Enabled or Elapsed > Lifetime then
                    if Data.Label then Data.Label:Destroy(); end;
                    Remove(List, Index);
                else
                    local Label = Data.Label;
                    local Anchor;
                    if Mode == 'Barrel' then
                        if not Fallen.IsBow and Fallen.BarrelPart and Fallen.BarrelPart:IsA('BasePart') then
                            local Screen = Camera:WorldToViewportPoint(Fallen.BarrelPart.Position);
                            if Screen.Z > 0 then Anchor = NewVector2(Screen.X, Screen.Y); end;
                        end;
                        if not Anchor then Anchor = NewVector2(Viewport.X * 0.5, Viewport.Y * 0.5); end;
                    elseif Mode == 'Center' then
                        Anchor = NewVector2(Viewport.X * 0.5, Viewport.Y * 0.5);
                    else
                        local Screen = Camera:WorldToViewportPoint(Data.WorldPos);
                        if Screen.Z > 0 then Anchor = NewVector2(Screen.X, Screen.Y); end;
                    end;
                    if Anchor then
                        local Fade = 0;
                        local FadeStart = Lifetime - 0.4;
                        if Elapsed >= FadeStart then
                            Fade = Clamp((Elapsed - FadeStart) / Max(Lifetime - FadeStart, 0.001), 0, 1);
                        end;
                        local Pos = NewUDim2(0, Anchor.X, 0, Anchor.Y - Elapsed * 30);
                        if Label.Position ~= Pos then Label.Position = Pos; end;
                        if Label.TextColor3 ~= Color then Label.TextColor3 = Color; end;
                        if Label.TextTransparency ~= Fade then Label.TextTransparency = Fade; end;
                        if Label.TextStrokeTransparency ~= Fade then Label.TextStrokeTransparency = Fade; end;
                        if Library.ESPFont and Label.FontFace ~= Library.ESPFont then Label.FontFace = Library.ESPFont; end;
                        if not Label.Visible then Label.Visible = true; end;
                    else
                        if Label.Visible then Label.Visible = false; end;
                    end;
                end;
            end;
        end));

        do
            local ViewerFont = (Library and Library.Fonts and Library.Fonts.title) or (Draw and Draw.Fonts and Draw.Fonts.SmallestPixel);
            local Accent = Library.AccentColor or NewColor3(0.6, 0.74, 1);
            local Shade = Accent:Lerp(NewColor3(0, 0, 0), 0.28);
            local Outer = NewInstance('Frame');
            Outer.Name = 'InventoryViewer';
            Outer.Position = NewUDim2(0, 18, 0, 180);
            Outer.Size = NewUDim2(0, 260, 0, 78);
            Outer.BackgroundColor3 = Color3.fromHex('07080A');
            Outer.BorderSizePixel = 0;
            Outer.Active = true;
            Outer.Visible = false;
            Outer.Parent = Fallen.HitmarkerGui;
            local Glow = NewInstance('ImageLabel');
            Glow.AnchorPoint = NewVector2(0.5, 0.5);
            Glow.Position = NewUDim2(0.5, 0, 0.5, 0);
            Glow.Size = NewUDim2(1, 30, 1, 30);
            Glow.BackgroundTransparency = 1;
            Glow.Image = 'rbxassetid://18245826428';
            Glow.ImageColor3 = Accent;
            Glow.ImageTransparency = 0.86;
            Glow.ScaleType = Enum.ScaleType.Slice;
            Glow.SliceCenter = Rect.new(21, 21, 79, 79);
            Glow.ZIndex = -1;
            Glow.Parent = Outer;
            local Inner = NewInstance('Frame');
            Inner.Position = NewUDim2(0, 1, 0, 1);
            Inner.Size = NewUDim2(1, -2, 1, -2);
            Inner.BackgroundColor3 = Color3.fromHex('24262D');
            Inner.BorderSizePixel = 0;
            Inner.Parent = Outer;
            local Main = NewInstance('Frame');
            Main.Position = NewUDim2(0, 1, 0, 1);
            Main.Size = NewUDim2(1, -2, 1, -2);
            Main.BackgroundColor3 = NewColor3(1, 1, 1);
            Main.BorderSizePixel = 0;
            Main.Parent = Inner;
            local MainGradient = NewInstance('UIGradient');
            MainGradient.Rotation = 90;
            MainGradient.Color = ColorSequence.new(Color3.fromHex('131418'), Color3.fromHex('17181D'));
            MainGradient.Parent = Main;
            local TopAccent = NewInstance('Frame');
            TopAccent.Size = NewUDim2(1, 0, 0, 1);
            TopAccent.BackgroundColor3 = Accent;
            TopAccent.BorderSizePixel = 0;
            TopAccent.ZIndex = 2;
            TopAccent.Parent = Main;
            local TopAccentShade = NewInstance('Frame');
            TopAccentShade.Position = NewUDim2(0, 0, 0, 1);
            TopAccentShade.Size = NewUDim2(1, 0, 0, 1);
            TopAccentShade.BackgroundColor3 = Shade;
            TopAccentShade.BorderSizePixel = 0;
            TopAccentShade.ZIndex = 2;
            TopAccentShade.Parent = Main;
            local Header = NewInstance('Frame');
            Header.Size = NewUDim2(1, 0, 0, 22);
            Header.BackgroundTransparency = 1;
            Header.Active = true;
            Header.ZIndex = 4;
            Header.Parent = Main;
            local Title = NewInstance('TextLabel');
            Title.Position = NewUDim2(0, 10, 0, 5);
            Title.Size = NewUDim2(1, -20, 0, 14);
            Title.BackgroundTransparency = 1;
            Title.FontFace = ViewerFont;
            Title.Text = 'Inventory';
            Title.TextColor3 = NewColor3(1, 1, 1);
            Title.TextSize = 9;
            Title.TextXAlignment = Enum.TextXAlignment.Left;
            Title.TextYAlignment = Enum.TextYAlignment.Top;
            Title.ZIndex = 5;
            Title.Parent = Header;
            local TitleGradient = NewInstance('UIGradient');
            TitleGradient.Rotation = 90;
            TitleGradient.Color = ColorSequence.new(Accent, Shade);
            TitleGradient.Parent = Title;
            local BodyOutline = NewInstance('Frame');
            BodyOutline.Position = NewUDim2(0, 6, 0, 22);
            BodyOutline.Size = NewUDim2(1, -12, 1, -28);
            BodyOutline.BackgroundColor3 = Color3.fromHex('07080A');
            BodyOutline.BorderSizePixel = 0;
            BodyOutline.ZIndex = 2;
            BodyOutline.Parent = Main;
            local BodyInner = NewInstance('Frame');
            BodyInner.Position = NewUDim2(0, 1, 0, 1);
            BodyInner.Size = NewUDim2(1, -2, 1, -2);
            BodyInner.BackgroundColor3 = Color3.fromHex('24262D');
            BodyInner.BorderSizePixel = 0;
            BodyInner.ZIndex = 2;
            BodyInner.Parent = BodyOutline;
            local Body = NewInstance('ScrollingFrame');
            Body.Position = NewUDim2(0, 1, 0, 1);
            Body.Size = NewUDim2(1, -2, 1, -2);
            Body.BackgroundColor3 = NewColor3(1, 1, 1);
            Body.BorderSizePixel = 0;
            Body.CanvasSize = NewUDim2(0, 0, 0, 0);
            Body.ScrollBarThickness = 1;
            Body.ScrollBarImageColor3 = Accent;
            Body.ScrollingDirection = Enum.ScrollingDirection.Y;
            Body.ClipsDescendants = true;
            Body.ZIndex = 2;
            Body.Parent = BodyInner;
            local BodyGradient = NewInstance('UIGradient');
            BodyGradient.Rotation = 90;
            BodyGradient.Color = ColorSequence.new(Color3.fromHex('131418'), Color3.fromHex('17181D'));
            BodyGradient.Parent = Body;
            local Text = NewInstance('TextLabel');
            Text.Position = NewUDim2(0, 8, 0, 8);
            Text.Size = NewUDim2(1, -16, 0, 0);
            Text.AutomaticSize = Enum.AutomaticSize.Y;
            Text.BackgroundTransparency = 1;
            Text.FontFace = ViewerFont;
            Text.Text = '';
            Text.TextColor3 = NewColor3(1, 1, 1);
            Text.TextStrokeTransparency = 0;
            Text.TextSize = 9;
            Text.TextWrapped = false;
            Text.TextXAlignment = Enum.TextXAlignment.Left;
            Text.TextYAlignment = Enum.TextYAlignment.Top;
            Text.ZIndex = 3;
            Text.Parent = Body;

            local ICON_COLUMNS = 4;
            local IconWidth = 236;
            local Resize;
            local IconRoot = NewInstance('Frame');
            IconRoot.Position = NewUDim2(0, 4, 0, 4);
            IconRoot.Size = NewUDim2(1, -8, 0, 0);
            IconRoot.AutomaticSize = Enum.AutomaticSize.Y;
            IconRoot.BackgroundTransparency = 1;
            IconRoot.Visible = false;
            IconRoot.ZIndex = 3;
            IconRoot.Parent = Body;
            local IconRootLayout = NewInstance('UIListLayout');
            IconRootLayout.FillDirection = Enum.FillDirection.Vertical;
            IconRootLayout.SortOrder = Enum.SortOrder.LayoutOrder;
            IconRootLayout.Padding = UDim.new(0, 4);
            IconRootLayout.Parent = IconRoot;
            local function SizeIcons()
                if not (Outer.Parent and IconRoot.Visible and Resize) then return; end;
                local ContentHeight = IconRootLayout.AbsoluteContentSize.Y + 8;
                Body.CanvasSize = NewUDim2(0, 0, 0, ContentHeight);
                local VpSize = Camera.ViewportSize;
                local UiScale = (Library.ComputeUIScale and Library:ComputeUIScale()) or 1;
                local MaxHeight = Max(120, (VpSize.Y / UiScale) - Outer.Position.Y.Offset - 12);
                Resize(NewUDim2(0, IconWidth, 0, Clamp(ContentHeight + 36, 72, MaxHeight)));
            end;
            IconRootLayout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(SizeIcons);

            local HoverPanel = NewInstance('Frame');
            HoverPanel.Size = NewUDim2(0, 120, 0, 0);
            HoverPanel.AutomaticSize = Enum.AutomaticSize.Y;
            HoverPanel.BackgroundColor3 = Color3.fromHex('07080A');
            HoverPanel.BorderSizePixel = 0;
            HoverPanel.Visible = false;
            HoverPanel.ZIndex = 40;
            HoverPanel.Parent = Outer;
            local HoverBorder = NewInstance('UIPadding');
            HoverBorder.PaddingTop = UDim.new(0, 1);
            HoverBorder.PaddingBottom = UDim.new(0, 1);
            HoverBorder.PaddingLeft = UDim.new(0, 1);
            HoverBorder.PaddingRight = UDim.new(0, 1);
            HoverBorder.Parent = HoverPanel;
            local HoverScale = NewInstance('UIScale');
            HoverScale.Scale = 1;
            HoverScale.Parent = HoverPanel;
            local HoverInner = NewInstance('Frame');
            HoverInner.Position = NewUDim2(0, 0, 0, 0);
            HoverInner.Size = NewUDim2(1, 0, 0, 0);
            HoverInner.AutomaticSize = Enum.AutomaticSize.Y;
            HoverInner.BackgroundColor3 = Color3.fromHex('17181D');
            HoverInner.BorderSizePixel = 0;
            HoverInner.ZIndex = 41;
            HoverInner.Parent = HoverPanel;
            local HoverAccent = NewInstance('Frame');
            HoverAccent.Size = NewUDim2(1, 0, 0, 1);
            HoverAccent.BackgroundColor3 = Accent;
            HoverAccent.BorderSizePixel = 0;
            HoverAccent.ZIndex = 42;
            HoverAccent.Parent = HoverInner;
            local HoverList = NewInstance('Frame');
            HoverList.Position = NewUDim2(0, 4, 0, 4);
            HoverList.Size = NewUDim2(1, -8, 0, 0);
            HoverList.AutomaticSize = Enum.AutomaticSize.Y;
            HoverList.BackgroundTransparency = 1;
            HoverList.ZIndex = 42;
            HoverList.Parent = HoverInner;
            local HoverLayout = NewInstance('UIListLayout');
            HoverLayout.FillDirection = Enum.FillDirection.Vertical;
            HoverLayout.SortOrder = Enum.SortOrder.LayoutOrder;
            HoverLayout.Padding = UDim.new(0, 2);
            HoverLayout.Parent = HoverList;
            local HoverPad = NewInstance('UIPadding');
            HoverPad.PaddingBottom = UDim.new(0, 6);
            HoverPad.Parent = HoverInner;

            local HoverRows = {};
            local HoverTween;
            local function HoverRow(Index)
                local Row = HoverRows[Index];
                if Row then return Row; end;
                local Holder = NewInstance('Frame');
                Holder.Size = NewUDim2(1, 0, 0, 18);
                Holder.BackgroundTransparency = 1;
                Holder.LayoutOrder = Index;
                Holder.ZIndex = 42;
                Holder.Parent = HoverList;
                local Icon = NewInstance('ImageLabel');
                Icon.Position = NewUDim2(0, 0, 0.5, -8);
                Icon.Size = NewUDim2(0, 16, 0, 16);
                Icon.BackgroundTransparency = 1;
                Icon.BorderSizePixel = 0;
                Icon.Image = '';
                Icon.ZIndex = 43;
                Icon.Parent = Holder;
                local Label = NewInstance('TextLabel');
                Label.Position = NewUDim2(0, 20, 0, 0);
                Label.Size = NewUDim2(1, -20, 1, 0);
                Label.BackgroundTransparency = 1;
                Label.FontFace = ViewerFont;
                Label.Text = '';
                Label.TextColor3 = NewColor3(1, 1, 1);
                Label.TextStrokeTransparency = 0;
                Label.TextSize = 9;
                Label.TextXAlignment = Enum.TextXAlignment.Left;
                Label.ZIndex = 43;
                Label.Parent = Holder;
                Row = { Holder = Holder, Icon = Icon, Label = Label };
                HoverRows[Index] = Row;
                return Row;
            end;

            local function ShowHover(Panel, Attachments)
                if not Attachments or #Attachments == 0 then
                    HoverPanel.Visible = false;
                    return;
                end;
                local Widest = 0;
                for Index = 1, #Attachments do
                    local Data = Attachments[Index];
                    local Row = HoverRow(Index);
                    Row.Holder.Visible = true;
                    if Row.Label.Text ~= Data.Name then Row.Label.Text = Data.Name; end;
                    local Icon = Data.Icon or '';
                    if Row.Icon.Image ~= Icon then Row.Icon.Image = Icon; end;
                    Widest = Max(Widest, #Data.Name);
                end;
                for Index = #Attachments + 1, #HoverRows do
                    HoverRows[Index].Holder.Visible = false;
                end;
                local Pos = Panel.AbsolutePosition - Outer.AbsolutePosition;
                HoverPanel.Size = NewUDim2(0, Clamp(Widest * 5 + 42, 90, 190), 0, 0);
                HoverPanel.Position = NewUDim2(0, Pos.X + 54, 0, Pos.Y);
                if HoverTween then pcall(function() HoverTween:Cancel(); end); end;
                HoverPanel.Visible = true;
                HoverScale.Scale = 0.92;
                if Library and Library.Tween then
                    HoverTween = Library:Tween(HoverScale, NewTweenInfo(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 });
                    HoverTween:Play();
                else
                    HoverScale.Scale = 1;
                end;
            end;
            local function HideHover()
                HoverPanel.Visible = false;
            end;

            local IconSections = {};
            local function GetSection(Name, Order)
                local Sec = IconSections[Name];
                if Sec then return Sec; end;
                local Holder = NewInstance('Frame');
                Holder.Size = NewUDim2(1, 0, 0, 0);
                Holder.AutomaticSize = Enum.AutomaticSize.Y;
                Holder.BackgroundTransparency = 1;
                Holder.LayoutOrder = Order;
                Holder.ZIndex = 3;
                Holder.Parent = IconRoot;
                local HolderLayout = NewInstance('UIListLayout');
                HolderLayout.FillDirection = Enum.FillDirection.Vertical;
                HolderLayout.SortOrder = Enum.SortOrder.LayoutOrder;
                HolderLayout.Padding = UDim.new(0, 2);
                HolderLayout.Parent = Holder;
                local Label = NewInstance('TextLabel');
                Label.Size = NewUDim2(1, 0, 0, 11);
                Label.BackgroundTransparency = 1;
                Label.FontFace = ViewerFont;
                Label.Text = Name;
                Label.TextColor3 = Accent;
                Label.TextStrokeTransparency = 0;
                Label.TextSize = 9;
                Label.TextXAlignment = Enum.TextXAlignment.Left;
                Label.LayoutOrder = 0;
                Label.ZIndex = 4;
                Label.Parent = Holder;
                local Grid = NewInstance('Frame');
                Grid.Size = NewUDim2(1, 0, 0, 0);
                Grid.AutomaticSize = Enum.AutomaticSize.Y;
                Grid.BackgroundTransparency = 1;
                Grid.LayoutOrder = 1;
                Grid.ZIndex = 3;
                Grid.Parent = Holder;
                local GridLayout = NewInstance('UIListLayout');
                GridLayout.FillDirection = Enum.FillDirection.Horizontal;
                GridLayout.SortOrder = Enum.SortOrder.LayoutOrder;
                GridLayout.Wraps = true;
                GridLayout.Padding = UDim.new(0, 2);
                GridLayout.Parent = Grid;
                Sec = { Holder = Holder, Label = Label, Grid = Grid, Cache = {}, Used = 0 };
                IconSections[Name] = Sec;
                return Sec;
            end;

            local function AddPanelCache(Sec)
                local Outline = NewInstance('Frame');
                Outline.Size = NewUDim2(0, 50, 0, 50);
                Outline.BackgroundColor3 = Color3.fromHex('07080A');
                Outline.BorderSizePixel = 0;
                Outline.Visible = false;
                Outline.ZIndex = 3;
                Outline.Parent = Sec.Grid;
                local Inline = NewInstance('Frame');
                Inline.Position = NewUDim2(0, 1, 0, 1);
                Inline.Size = NewUDim2(1, -2, 1, -2);
                Inline.BackgroundColor3 = Color3.fromHex('24262D');
                Inline.BorderSizePixel = 0;
                Inline.ZIndex = 3;
                Inline.Parent = Outline;
                local Background = NewInstance('Frame');
                Background.Position = NewUDim2(0, 1, 0, 1);
                Background.Size = NewUDim2(1, -2, 1, -2);
                Background.BackgroundColor3 = NewColor3(1, 1, 1);
                Background.BorderSizePixel = 0;
                Background.ZIndex = 3;
                Background.Parent = Inline;
                local BgGradient = NewInstance('UIGradient');
                BgGradient.Rotation = 90;
                BgGradient.Color = ColorSequence.new(Color3.fromHex('131418'), Color3.fromHex('17181D'));
                BgGradient.Parent = Background;
                local Image = NewInstance('ImageLabel');
                Image.AnchorPoint = NewVector2(0.5, 0.5);
                Image.Position = NewUDim2(0.5, 0, 0.5, -2);
                Image.Size = NewUDim2(0, 25, 0, 25);
                Image.BackgroundTransparency = 1;
                Image.BorderSizePixel = 0;
                Image.Image = '';
                Image.ZIndex = 4;
                Image.Parent = Background;
                local Label = NewInstance('TextLabel');
                Label.Position = NewUDim2(0, 3, 1, -12);
                Label.Size = NewUDim2(1, -6, 0, 10);
                Label.BackgroundTransparency = 1;
                Label.FontFace = ViewerFont;
                Label.Text = '';
                Label.TextColor3 = NewColor3(1, 1, 1);
                Label.TextStrokeTransparency = 0;
                Label.TextSize = 8;
                Label.TextXAlignment = Enum.TextXAlignment.Left;
                Label.TextTruncate = Enum.TextTruncate.AtEnd;
                Label.ZIndex = 5;
                Label.Parent = Background;
                local Entry = { Frame = Outline, Image = Image, Label = Label, Lines = nil };
                Outline.MouseEnter:Connect(function() ShowHover(Outline, Entry.Lines); end);
                Outline.MouseLeave:Connect(HideHover);
                Sec.Cache[#Sec.Cache + 1] = Entry;
                return Entry;
            end;

            local function AddPanel(Sec, Name, Icon, Lines)
                Sec.Used = Sec.Used + 1;
                local Entry = Sec.Cache[Sec.Used] or AddPanelCache(Sec);
                Entry.Frame.LayoutOrder = Sec.Used;
                Entry.Frame.Visible = true;
                if Entry.Label.Text ~= Name then Entry.Label.Text = Name; end;
                if Entry.Image.Image ~= Icon then Entry.Image.Image = Icon; end;
                Entry.Lines = Lines;
                return Entry;
            end;

            local ResizeTween;
            Resize = function(Size)
                if Outer.Size == Size then return; end;
                if ResizeTween then pcall(function() ResizeTween:Cancel(); end); end;
                if Outer.Size.X.Offset ~= Size.X.Offset then
                    Outer.Size = NewUDim2(Size.X.Scale, Size.X.Offset, Outer.Size.Y.Scale, Outer.Size.Y.Offset);
                end;
                if Library and Library.Tween then
                    ResizeTween = Library:Tween(Outer, NewTweenInfo(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Size });
                    ResizeTween:Play();
                else
                    Outer.Size = Size;
                end;
            end;

            local function BeginSections()
                for _, Sec in next, IconSections do Sec.Used = 0; end;
            end;
            local function EndSections()
                for _, Sec in next, IconSections do
                    for Index = Sec.Used + 1, #Sec.Cache do
                        Sec.Cache[Index].Frame.Visible = false;
                        Sec.Cache[Index].Lines = nil;
                    end;
                    Sec.Holder.Visible = Sec.Used > 0;
                end;
            end;

            if Library and Library.Draggable then Library:Draggable(Outer, Header); end;

            local function Map()
                local M = Fallen.TextureMap;
                if M then
                    return M;
                end;
                M = {};
                local VMs = Cache.ReplicatedStorage:FindFirstChild('VMs');
                if VMs then
                    for _, Weapon in next, VMs:GetChildren() do
                        for _, Skin in next, Weapon:GetChildren() do
                            local Folder = Skin:FindFirstChild('Weapon');
                            if Folder then
                                for _, Part in next, Folder:GetDescendants() do
                                    local Id;
                                    if Part:IsA('MeshPart') and Part.TextureID ~= '' then
                                        Id = Part.TextureID;
                                    elseif (Part:IsA('Decal') or Part:IsA('Texture')) and Part.Texture ~= '' then
                                        Id = Part.Texture;
                                    end;
                                    if Id then
                                        local Set = M[Id];
                                        if not Set then Set = {}; M[Id] = Set; end;
                                        Set[Weapon.Name] = true;
                                    end;
                                end;
                            end;
                        end;
                    end;
                end;
                Fallen.TextureMap = M;
                return M;
            end;
            local function Match(Root)
                if not Root then
                    return nil;
                end;
                local M = Map();
                local Counts, Best, High = {};
                for _, Part in next, Root:GetDescendants() do
                    local Id;
                    if Part:IsA('MeshPart') and Part.TextureID ~= '' then
                        Id = Part.TextureID;
                    elseif (Part:IsA('Decal') or Part:IsA('Texture')) and Part.Texture ~= '' then
                        Id = Part.Texture;
                    end;
                    local Set = Id and M[Id];
                    if Set then
                        local Name, Count = nil, 0;
                        for K in next, Set do Name = K; Count = Count + 1; end;
                        if Count == 1 then
                            Counts[Name] = (Counts[Name] or 0) + 1;
                            if not High or Counts[Name] > High then
                                Best, High = Name, Counts[Name];
                            end;
                        end;
                    end;
                end;
                return Best;
            end;

            local ViewerImages;
            local function ItemIcon(Name, Skin)
                if not Name then return ''; end;
                if not ViewerImages then
                    ViewerImages = {};
                    if Items then
                        for _, Item in next, Items do
                            if type(Item) == 'table' and type(Item.Name) == 'string' then
                                ViewerImages[Item.Name] = Item.Image;
                            end;
                        end;
                    end;
                end;
                local Img = ViewerImages[Name];
                if type(Img) == 'table' then
                    Img = (Skin and Img[Skin]) or Img.Default or select(2, next(Img));
                end;
                if type(Img) ~= 'string' or Img == '' then return ''; end;
                local Id = Img:match('%d+');
                return Id and ('rbxassetid://' .. Id) or Img;
            end;

            local WEAPON_MARKERS = { 'Detail', 'Main', 'Handle', 'Attachments', 'ArrowAttach', 'Attach' };

            local function BeltModel(Char)
                for _, Value in next, Char:GetChildren() do
                    if Value:IsA('Model') and Value.Name ~= 'HolsterModel' and Value.Name ~= 'Hair' and Value.PrimaryPart then
                        for _, Marker in next, WEAPON_MARKERS do
                            if Value:FindFirstChild(Marker) then return Value; end;
                        end;
                    end;
                end;
                return nil;
            end;

            local BeltCache = setmetatable({}, { __mode = 'k' });
            local BELT_LIMIT = 8;

            local function CacheBelt(Char, Name, Icon, Attachments)
                if not (Char and Icon and Icon ~= '') then return nil; end;
                local Store = BeltCache[Char];
                if not Store then Store = { Order = {}, Data = {} }; BeltCache[Char] = Store; end;
                local Entry = Store.Data[Icon];
                if not Entry then
                    Entry = { Name = Name, Icon = Icon };
                    Store.Data[Icon] = Entry;
                    Store.Order[#Store.Order + 1] = Icon;
                    if #Store.Order > BELT_LIMIT then
                        local Oldest = table.remove(Store.Order, 1);
                        if Oldest and Oldest ~= Icon then Store.Data[Oldest] = nil; end;
                    end;
                end;
                if Name then Entry.Name = Name; end;
                if Attachments then Entry.Attachments = Attachments; end;
                return Entry;
            end;

            local function BeltList(Char, HeldIcon, HolsterIcon)
                local Store = BeltCache[Char];
                if not Store then return {}; end;
                local Out = {};
                if HeldIcon and Store.Data[HeldIcon] then Out[#Out + 1] = Store.Data[HeldIcon]; end;
                if HolsterIcon and HolsterIcon ~= HeldIcon and Store.Data[HolsterIcon] then
                    Out[#Out + 1] = Store.Data[HolsterIcon];
                end;
                for _, Icon in next, Store.Order do
                    if Icon ~= HeldIcon and Icon ~= HolsterIcon then
                        Out[#Out + 1] = Store.Data[Icon];
                    end;
                end;
                return Out;
            end;

            local LastChar, LastUpdate, LastAccent = nil, 0, nil;
            Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
                if not Flags['FullInventoryViewer'] then
                    if Outer.Visible then Outer.Visible = false; end;
                    LastChar = nil;
                    return;
                end;
                local _, Char, TargetPlayer = Fallen.ActiveTarget();
                if not (Char and Char.Parent) then
                    if Outer.Visible then Outer.Visible = false; end;
                    LastChar = nil;
                    return;
                end;
                local CurAccent = Library.AccentColor or NewColor3(0.6, 0.74, 1);
                if CurAccent ~= LastAccent then
                    LastAccent = CurAccent;
                    local CurShade = CurAccent:Lerp(NewColor3(0, 0, 0), 0.28);
                    TopAccent.BackgroundColor3 = CurAccent;
                    TopAccentShade.BackgroundColor3 = CurShade;
                    Glow.ImageColor3 = CurAccent;
                    Body.ScrollBarImageColor3 = CurAccent;
                    TitleGradient.Color = ColorSequence.new(CurAccent, CurShade);
                end;
                local Now = Tick();
                if Char == LastChar and Now - LastUpdate < 0.4 then
                    return;
                end;
                LastChar, LastUpdate = Char, Now;

                local WeaponModel = BeltModel(Char);
                local Primary = WeaponModel and ((Match(WeaponModel)) or WeaponModel.Name);
                local PrimaryIcon = ItemIcon(WeaponModel and WeaponModel.Name);
                if PrimaryIcon == '' then PrimaryIcon = ItemIcon(Primary); end;
                local Holster = Char:FindFirstChild('HolsterModel');
                local Secondary = Holster and Match(Holster);
                local SecondaryIcon = ItemIcon(Secondary);
                local Player = TargetPlayer;

                local HeldAttachments;
                do
                    local Attachments = WeaponModel and WeaponModel:FindFirstChild('Attachments');
                    if Attachments then
                        HeldAttachments = {};
                        for _, Attachment in next, Attachments:GetChildren() do
                            HeldAttachments[#HeldAttachments + 1] = { Name = Attachment.Name, Icon = ItemIcon(Attachment.Name) };
                        end;
                    end;
                end;
                CacheBelt(Char, Primary, PrimaryIcon, HeldAttachments);
                CacheBelt(Char, Secondary, SecondaryIcon);
                local Cached = BeltList(Char, PrimaryIcon ~= '' and PrimaryIcon or nil, SecondaryIcon ~= '' and SecondaryIcon or nil);

                local Lines = { ((Player and Player.Name) or Char.Name) .. "" };
                if #Cached > 0 then
                    Lines[#Lines + 1] = 'Cached';
                    for _, Entry in next, Cached do
                        Lines[#Lines + 1] = '  ' .. (Entry.Name or '?');
                        if Entry.Attachments then
                            for _, Attachment in next, Entry.Attachments do
                                Lines[#Lines + 1] = '    ' .. Attachment.Name;
                            end;
                        end;
                    end;
                end;

                local Armor, SeenArmor = {}, {};
                for _, Child in next, Char:GetChildren() do
                    local Id = type(Child.Name) == 'string' and Child.Name:match('^Armor_(%d+)');
                    if Id then
                        local ItemData = Items and Items[tonumber(Id)];
                        local Name = ItemData and ItemData.Name;
                        if type(Name) == 'string' and not SeenArmor[Name] then
                            SeenArmor[Name] = true;
                            Armor[#Armor + 1] = Name;
                        end;
                    end;
                end;
                if #Armor > 0 then
                    Lines[#Lines + 1] = 'Armor';
                    for _, Name in next, Armor do
                        Lines[#Lines + 1] = '  ' .. Name;
                    end;
                end;

                if #Cached == 0 and #Armor == 0 then
                    if Outer.Visible then Outer.Visible = false; end;
                    HoverPanel.Visible = false;
                    return;
                end;
                if not Outer.Visible then Outer.Visible = true; end;

                if Flags['InventoryViewerStyle'] == 'Icon' then
                    if Text.Visible then Text.Visible = false; end;
                    if not IconRoot.Visible then IconRoot.Visible = true; end;
                    BeginSections();
                    local CachedSec = GetSection('Cached', 1);
                    for _, Entry in next, Cached do
                        AddPanel(CachedSec, Entry.Name or '', Entry.Icon, Entry.Attachments);
                    end;
                    local ArmorSec = GetSection('Armor', 2);
                    for _, Name in next, Armor do
                        AddPanel(ArmorSec, Name, ItemIcon(Name), nil);
                    end;
                    EndSections();
                    local Columns = Clamp(Max(CachedSec.Used, ArmorSec.Used), 1, ICON_COLUMNS);
                    IconWidth = Clamp(Columns * 52 - 2 + 30, 150, 236);
                    task.defer(SizeIcons);
                    return;
                end;
                if IconRoot.Visible then IconRoot.Visible = false; HoverPanel.Visible = false; end;
                if not Text.Visible then Text.Visible = true; end;

                local Str = Concat(Lines, '\n');
                if Text.Text ~= Str then
                    Text.Text = Str;
                    task.defer(function()
                        if not (Outer.Parent and Text) then
                            return;
                        end;
                        local Bounds = Text.TextBounds;
                        local VpSize = Camera.ViewportSize;
                        local UiScale = (Library.ComputeUIScale and Library:ComputeUIScale()) or 1;
                        local L = Split(Str, '\n');
                        local LineCount = Max(#L, 1);
                        local Longest = 0;
                        for _, Line in next, L do Longest = Max(Longest, #Line); end;
                        local ContentHeight = LineCount * 10 + 18;
                        local MaxHeight = Max(72, (VpSize.Y / UiScale) - Outer.Position.Y.Offset - 12);
                        local MaxWidth = Max(180, Min(440, (VpSize.X / UiScale) - Outer.Position.X.Offset - 12));
                        local Width = Clamp(Max(Longest * 6 + 42, Ceil(Bounds.X) + 38), 180, MaxWidth);
                        local Height = Clamp(ContentHeight + 38, 72, Max(72, Min(580, MaxHeight)));
                        Body.CanvasSize = NewUDim2(0, 0, 0, ContentHeight);
                        Text.Size = NewUDim2(1, -16, 0, ContentHeight);
                        Resize(NewUDim2(0, Width, 0, Height));
                    end);
                end;
            end));
        end;

        do
            local CrosshairGui = NewInstance('ScreenGui');
            CrosshairGui.Name = 'Crosshair';
            CrosshairGui.IgnoreGuiInset = true;
            CrosshairGui.ResetOnSpawn = false;
            CrosshairGui.DisplayOrder = 950;
            CrosshairGui.ZIndexBehavior = Enum.ZIndexBehavior.Global;
            CrosshairGui.Enabled = false;
            CrosshairGui.Parent = (gethui and gethui()) or Cache.CoreGui;

            local CrosshairSet = Fallen:MakeCrosshair(CrosshairGui);
            Fallen.CrosshairSet = CrosshairSet;

            local function PreviewShown(Object)
                if not Object then return false; end;
                local Pos, Size = Object.AbsolutePosition, Object.AbsoluteSize;
                if Size.X <= 0 or Size.Y <= 0 then return false; end;
                local Node = Object;
                while Node and Node ~= Game do
                    if Node:IsA('GuiObject') then
                        if not Node.Visible then return false; end;
                        if Node ~= Object and (Node.ClipsDescendants or Node:IsA('ScrollingFrame')) then
                            local CP, CS = Node.AbsolutePosition, Node.AbsoluteSize;
                            local CX = Pos.X + Size.X * 0.5;
                            local CY = Pos.Y + Size.Y * 0.5;
                            if CX < CP.X or CY < CP.Y or CX > CP.X + CS.X or CY > CP.Y + CS.Y then
                                return false;
                            end;
                        end;
                    elseif Node:IsA('LayerCollector') then
                        return Node.Enabled == true;
                    end;
                    Node = Node.Parent;
                end;
                return false;
            end;

            Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
                local On = Flags['Crosshair'] == true;
                CrosshairGui.Enabled = On;
                local PreviewSet = Fallen.CrosshairPreviewSet;
                local PreviewBox = Fallen.CrosshairPreviewContainer;
                local PreviewVisible = PreviewSet and PreviewBox and PreviewShown(PreviewBox);
                if not On and not PreviewVisible then
                    if PreviewSet then
                        for _, Object in next, PreviewSet.Objects do Object.Visible = false; end;
                    end;
                    return;
                end;

                Fallen.CrosshairRotation = (Fallen.CrosshairRotation + (ToNumber(Flags['CrosshairSpinSpeed']) or 0.5)) % 360;
                local Spin = Fallen.CrosshairRotation;
                if PreviewVisible then
                    local UIScale = Library.ComputeUIScale and Library:ComputeUIScale();
                    if not (UIScale and UIScale > 0) then UIScale = 1; end;
                    local Box = PreviewBox.AbsoluteSize;
                    local Extent = (ToNumber(Flags['CrosshairGap']) or 20) + (ToNumber(Flags['CrosshairLength']) or 19);
                    local Half = (Min(Box.X, Box.Y) / UIScale) * 0.42;
                    local PreviewScale = (Extent > 0 and Half > 0) and Min(1, Half / Extent) or 1;
                    for _, Object in next, PreviewSet.Objects do Object.Visible = true; end;
                    Fallen:StupidCrosshair(PreviewSet, NewUDim2(0.5, 0, 0.5, 0), PreviewScale, Spin);
                elseif PreviewSet then
                    for _, Object in next, PreviewSet.Objects do Object.Visible = false; end;
                end;

                if not On then return; end;

                local Viewport = Camera.ViewportSize;
                local Mode = Flags['CrosshairPosition'] or 'Center';
                local Base;
                if Mode == 'Barrel' and not Fallen.IsBow and Fallen.BarrelPart and Fallen.BarrelPart:IsA('BasePart') then
                    local Screen = Camera:WorldToViewportPoint(Fallen.BarrelPart.Position + Fallen.BarrelPart.CFrame.LookVector * 9999);
                    if Screen.Z > 0 then
                        Base = NewVector2(Screen.X, Screen.Y);
                    end;
                elseif Mode == 'Target' then
                    Base = Fallen.ActiveTargetScreen();
                elseif Mode == 'Mouse' then
                    Base = Cache.UserInputService:GetMouseLocation();
                end;
                if not Base then
                    Base = NewVector2(Viewport.X * 0.5, Viewport.Y * 0.5);
                end;

                Fallen:StupidCrosshair(CrosshairSet, NewUDim2(0, Base.X, 0, Base.Y), 1, Spin);
            end));
        end;
    end;
end;
rconsoleprint("Ragebot loaded\n");
do --// Misc ESP
    local Overlay;
    local function Init()
        if Overlay and Overlay.Parent then return Overlay; end;
        local Gui = NewInstance('ScreenGui');
        Gui.Name = 'MiscOverlay';
        Gui.IgnoreGuiInset = true;
        Gui.DisplayOrder = 900;
        Gui.ResetOnSpawn = false;
        Gui.Parent = (gethui and gethui()) or Cache.CoreGui;
        Overlay = Gui;
        return Gui;
    end;
    local MiscFont = (Library and Library.Fonts and Library.Fonts.title) or (Draw and Draw.Fonts and Draw.Fonts.SmallestPixel);
    local function MakeLabel()
        local Label = NewInstance('TextLabel');
        Label.Parent = Init();
        Label.AnchorPoint = NewVector2(0.5, 0.5);
        Label.BackgroundTransparency = 1;
        Label.BorderSizePixel = 0;
        Label.Size = NewUDim2(0, 240, 0, 12);
        Label.FontFace = MiscFont;
        Label.TextSize = 9;
        Label.TextColor3 = NewColor3(1, 1, 1);
        Label.TextStrokeTransparency = 0;
        Label.RichText = true;
        Label.Text = '';
        Label.Visible = false;
        return Label;
    end;

    local function MakePD()
        local R = {};
        R.Frame = NewInstance('Frame');
        R.Frame.Parent = Init();
        R.Frame.BackgroundTransparency = 1;
        R.Frame.BorderSizePixel = 0;
        R.Frame.Size = NewUDim2(0, 220, 0, 12);
        R.Frame.Visible = false;
        R.Name = NewInstance('TextLabel');
        R.Name.Parent = R.Frame;
        R.Name.AnchorPoint = NewVector2(0.5, 0);
        R.Name.Position = NewUDim2(0.5, 0, 0, 0);
        R.Name.Size = NewUDim2(0, 220, 0, 12);
        R.Name.BackgroundTransparency = 1;
        R.Name.FontFace = MiscFont;
        R.Name.TextSize = 9;
        R.Name.TextColor3 = NewColor3(1, 1, 1);
        R.Name.TextStrokeTransparency = 0;
        R.Name.TextWrapped = true;
        R.Name.RichText = true;
        R.Name.Text = '';
        R.Name.ZIndex = 3;
        R.Bar = NewInstance('Frame');
        R.Bar.Parent = R.Frame;
        R.Bar.AnchorPoint = NewVector2(0.5, 0);
        R.Bar.Position = NewUDim2(0.5, 0, 0, 15);
        R.Bar.Size = NewUDim2(0, 50, 0, 1);
        R.Bar.BorderSizePixel = 1;
        R.Bar.BorderColor3 = NewColor3(0, 0, 0);
        R.Bar.BackgroundColor3 = NewColor3(1, 1, 1);
        R.Bar.ZIndex = 3;
        R.Bar.Visible = false;
        R.Blackout = NewInstance('Frame');
        R.Blackout.Parent = R.Bar;
        R.Blackout.AnchorPoint = NewVector2(1, 0);
        R.Blackout.Position = NewUDim2(1, 0, 0, 0);
        R.Blackout.Size = NewUDim2(0, 0, 1, 0);
        R.Blackout.BackgroundColor3 = NewColor3(0, 0, 0);
        R.Blackout.BorderSizePixel = 0;
        R.Blackout.ZIndex = 4;
        return R;
    end;

    local Entries = {};

    local ItemsByName;
    do
        local Ok, Mod = pcall(function()
            local RS = game:GetService('ReplicatedStorage');
            local M = RS:FindFirstChild('Modules');
            local I = M and M:FindFirstChild('Items');
            return I and require(I);
        end);
        if Ok and type(Mod) == 'table' then
            ItemsByName = {};
            for _, Data in next, Mod do
                if type(Data) == 'table' and type(Data.Name) == 'string' and ItemsByName[Data.Name] == nil then
                    ItemsByName[Data.Name] = Data;
                end;
            end;
        end;
    end;
    local TypeCategory = {
        Gun = 'Weapons', Rifle = 'Weapons', Pistol = 'Weapons', Shell = 'Weapons',
        Arrow = 'Weapons', Rocket = 'Weapons', Nail = 'Weapons', Salvaged = 'Weapons',
        Armor = 'Armor', Helmet = 'Armor', Chestplate = 'Armor', Shirt = 'Armor',
        Pants = 'Armor', Kilt = 'Armor', Gloves = 'Armor', Boots = 'Armor',
        Leggings = 'Armor', Backpack = 'Armor', Hat = 'Armor', Face = 'Armor', Wetsuit = 'Armor',
        Attachment = 'Components', Sight = 'Components', Muzzle = 'Components',
        Barrel = 'Components', Magazine = 'Components', Lock = 'Components',
        Resource = 'Resources', Ammo = 'Resources',
    };
    local function DropData(E)
        if E.Flag ~= 'Drops' or not ItemsByName then return nil; end;
        if not E.ItemDataResolved then
            E.ItemDataResolved = true;
            E.ItemData = ItemsByName[E.Name];
        end;
        return E.ItemData;
    end;
    local function DropCategory(Data)
        return (Data and Data.Type and TypeCategory[Data.Type]) or 'Misc';
    end;
    local function AnySelected(Filter)
        if type(Filter) ~= 'table' then return false; end;
        for K, V in next, Filter do
            if V == true or (type(K) == 'number' and type(V) == 'string') then return true; end;
        end;
        return false;
    end;
    local function InMulti(Filter, Value)
        if type(Filter) ~= 'table' then return false; end;
        if Filter[Value] == true then return true; end;
        return table.find(Filter, Value) ~= nil;
    end;
    local function DropPassesFilter(E)
        if not ItemsByName then return true; end;
        local Filter = Flags['DropsFilter'];
        if not AnySelected(Filter) then return true; end;
        return InMulti(Filter, DropCategory(DropData(E)));
    end;
    local AttachmentTypes = { Attachment = true, Sight = true, Muzzle = true, Barrel = true, Magazine = true };
    local AttachmentRange = 4;

    local function GetPos(Object)
        if Object:IsA('BasePart') then return Object.Position; end;
        local Ok, CF = pcall(Object.GetPivot, Object);
        if Ok then return CF.Position; end;
    end;

    local function NearbyAttachments(SelfObj, SelfPos)
        if not SelfPos then return nil; end;
        local Out;
        for Obj, E in next, Entries do
            if Obj ~= SelfObj and E.Flag == 'Drops' and Obj.Parent then
                local Data = DropData(E);
                if Data and AttachmentTypes[Data.Type] then
                    local P = GetPos(Obj);
                    if P and (P - SelfPos).Magnitude <= AttachmentRange then
                        Out = Out or {};
                        Out[#Out + 1] = E.Name;
                    end;
                end;
            end;
        end;
        return Out;
    end;

    local function DropDisplayName(E, Object, Position)
        local Name = E.Name;
        local Amount = Object:GetAttribute('Amount');
        if type(Amount) == 'number' and Amount > 1 then Name = Name .. ' x' .. Floor(Amount); end;
        if Flags['DropsShowAttachments'] then
            local Data = DropData(E);
            if Data and type(Data.Attachments) == 'table' then
                local Near = NearbyAttachments(Object, Position);
                if Near and #Near > 0 then Name = Name .. ' [ ' .. table.concat(Near, ', ') .. ' ]'; end;
            end;
        end;
        return Name;
    end;
    local function Add(Object, Name, Flag, IsOre)
        if Entries[Object] then return; end;
        Entries[Object] = {
            Object = Object, Name = Name, Flag = Flag, IsOre = IsOre,
            EnabledKey = Flag .. 'Enabled',
            MaxDistanceKey = Flag .. 'MaxDistance',
            ColorKey = Flag .. 'Color',
        };
    end;
    local function RemoveObj(Object)
        local E = Entries[Object];
        if not E then return; end;
        if E.Label then E.Label:Destroy(); end;
        if E.PD and E.PD.Frame then E.PD.Frame:Destroy(); end;
        Entries[Object] = nil;
    end;
    local function HideEntry(E)
        if E.Label then E.Label.Visible = false; end;
        if E.PD and E.PD.Frame then E.PD.Frame.Visible = false; end;
    end;

    local OreSet = { Stone = true, Metal = true, Phosphate = true };
    local BaseNameMap = {
        ['Airdrop'] = 'Airdrop', ['Care Package'] = 'Airdrop',
        ['Salvaged Flycopter'] = 'Salvaged Flycopter',
        ['Body Bag'] = 'Body Bag',
        ['Auto Turret'] = 'Auto Turret',
        ['Shotgun Turret'] = 'Shotgun Turret',
    };
    local AnimalSet = { Wolf = true, Bear = true, Deer = true, Boar = true };
    local function FormatAnimal(Name)
        Name = Name:lower():gsub('prefab_animal_', ''):gsub('_', ' ');
        return (Name:gsub('^%l', string.upper));
    end;

    local function BindFolder(Folder, Handler)
        if not Folder then return; end;
        for _, Object in next, Folder:GetDescendants() do Handler(Object); end;
        Folder.DescendantAdded:Connect(Handler);
        Folder.DescendantRemoving:Connect(RemoveObj);
    end;
    local BoundFolders = setmetatable({}, { __mode = 'k' });
    local function BindNamed(Name, Handler)
        task.spawn(function()
            local Folder = Cache.Workspace:WaitForChild(Name, 60);
            if Folder and not BoundFolders[Folder] then
                BoundFolders[Folder] = true;
                BindFolder(Folder, Handler);
            end;
        end);
    end;

    BindNamed('Nodes', function(Object)
        if Object:IsA('BasePart') or Object:IsA('Model') then
            local Ore = (Object.Name:gsub('_Node$', ''));
            if OreSet[Ore] then Add(Object, Ore, Ore, true); end;
        end;
    end);
    local function HandleBaseObject(Object)
        if not Object:IsA('Model') then return; end;
        local Flag = BaseNameMap[Object.Name];
        if Flag then Add(Object, Flag, Flag, false); end;
    end;
    BindNamed('Bases', HandleBaseObject);
    BindNamed('Monuments', HandleBaseObject);
    BindNamed('Events', HandleBaseObject);
    BindNamed('Drops', function(Object)
        if Object:IsA('Model') then Add(Object, Object.Name, 'Drops', false); end;
    end);
    BindNamed('Plants', function(Object)
        if Object:IsA('Model') and Object.Name:find('Wool') then Add(Object, 'Wool', 'Wool', false); end;
    end);
    BindNamed('Animals', function(Object)
        if Object:IsA('Model') then
            local Name = FormatAnimal(Object.Name);
            if AnimalSet[Name] then Add(Object, Name, Name, false); end;
        end;
    end);

    local HealthNames = { 'Health', 'HP', 'NodeHealth' };
    local MaxHealthNames = { 'MaxHealth', 'MaxHP', 'NodeMaxHealth' };
    local function FirstAttr(Object, Names)
        for _, N in next, Names do
            local V = Object:GetAttribute(N);
            if V ~= nil then return V; end;
        end;
    end;
    local function HealthRatio(E, Object)
        local H = FirstAttr(Object, HealthNames);
        if type(H) ~= 'number' then return nil; end;
        local M = FirstAttr(Object, MaxHealthNames);
        if type(M) == 'number' and M > 0 then return Clamp(H / M, 0, 1); end;
        if H <= 1.01 then return Clamp(H, 0, 1); end;
        E.MaxHealthSeen = Max(E.MaxHealthSeen or H, H);
        if E.MaxHealthSeen > 0 then return Clamp(H / E.MaxHealthSeen, 0, 1); end;
        return nil;
    end;

    local Shown = false;
    Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
        local Cam = Cache.Workspace.CurrentCamera or Camera;
        if not (Cam and Flags['MiscEnabled']) then
            if Shown then
                for _, E in next, Entries do HideEntry(E); end;
                Shown = false;
            end;
            return;
        end;
        Shown = true;
        local Now = os.clock();
        local CamCF = Cam.CFrame;
        local CamPos = CamCF.Position;
        local Viewport = Cam.ViewportSize;
        local FOVBased = Flags['FOVBased'];
        local FOVPx = ((ToNumber(Flags['FOVBasedRadius']) or 20) / Max(Cam.FieldOfView, 1)) * Viewport.Y;
        local CX, CY = Viewport.X * 0.5, Viewport.Y * 0.5;
        local MousePos = Cache.UserInputService:GetMouseLocation();
        local MouseX, MouseY = MousePos.X, MousePos.Y;
        local BarRadius = 360;
        for Object, E in next, Entries do
            if not Object or not Object.Parent then
                RemoveObj(Object);
            elseif not Flags[E.EnabledKey] then
                HideEntry(E);
            elseif E.Flag == 'Drops' and not DropPassesFilter(E) then
                HideEntry(E);
            else
                local Position = GetPos(Object);
                if not Position then
                    HideEntry(E);
                else
                    local Screen = Cam:WorldToViewportPoint(Position);
                    local Distance = (CamPos - Position).Magnitude;
                    local Show = Screen.Z > 0 and Distance <= (ToNumber(Flags[E.MaxDistanceKey]) or 1000);
                    local Target = 0;
                    if Show and FOVBased then
                        local DX, DY = Screen.X - CX, Screen.Y - CY;
                        Target = Clamp(Sqrt(DX * DX + DY * DY) / Max(FOVPx, 1), 0, 1);
                    end;
                    if not Show then
                        E.Fade = nil;
                        HideEntry(E);
                    else
                        local Fade = E.Fade;
                        if not Fade then Fade = Target; else Fade = Fade + (Target - Fade) * 0.2; end;
                        if Fade < 0.001 then Fade = 0; elseif Fade > 0.999 then Fade = 1; end;
                        E.Fade = Fade;
                        local Picker = Flags[E.ColorKey];
                        local Color = (type(Picker) == 'table' and Picker.Color) or NewColor3(1, 1, 1);
                        local R = E.PD;
                        if not R then R = MakePD(); E.PD = R; end;
                        local X = Floor(Screen.X + 0.5);
                        local Y = Floor(Screen.Y + 0.5);
                        local FramePos = NewUDim2(0, X - 110, 0, Y - 6);
                        if R.Frame.Position ~= FramePos then R.Frame.Position = FramePos; end;
                        local Name;
                        if E.Flag == 'Drops' then
                            if not E.CachedName or Now >= (E.NextNameRefresh or 0) then
                                E.NextNameRefresh = Now + 0.4;
                                E.CachedName = DropDisplayName(E, Object, Position);
                            end;
                            Name = E.CachedName;
                        else
                            Name = E.Name;
                        end;
                        if R.Name.Text ~= Name then R.Name.Text = Name; end;
                        if R.Name.TextColor3 ~= Color then R.Name.TextColor3 = Color; end;
                        if R.Name.TextTransparency ~= Fade then R.Name.TextTransparency = Fade; end;
                        if R.Name.TextStrokeTransparency ~= Fade then R.Name.TextStrokeTransparency = Fade; end;
                        if MiscFont and R.Name.FontFace ~= MiscFont then R.Name.FontFace = MiscFont; end;
                        local Target = HealthRatio(E, Object);
                        if Target then
                            local Cur = E.BarRatio;
                            if not Cur then
                                Cur = Target;
                            else
                                Cur = Cur + (Target - Cur) * 0.15;
                                if Cur > Target - 0.004 and Cur < Target + 0.004 then Cur = Target; end;
                            end;
                            E.BarRatio = Cur;
                            local DCX, DCY = Screen.X - CX, Screen.Y - CY;
                            local DMX, DMY = Screen.X - MouseX, Screen.Y - MouseY;
                            local DC = Sqrt(DCX * DCX + DCY * DCY);
                            local DM = Sqrt(DMX * DMX + DMY * DMY);
                            local BarTarget = Clamp((DC < DM and DC or DM) / BarRadius, 0, 1);
                            local BarFade = E.BarFade;
                            if not BarFade then BarFade = BarTarget; else BarFade = BarFade + (BarTarget - BarFade) * 0.2; end;
                            E.BarFade = BarFade;
                            local BarAlpha = Max(Fade, BarFade);
                            if BarAlpha < 1 then
                                if R.Bar.BackgroundColor3 ~= Color then R.Bar.BackgroundColor3 = Color; end;
                                if R.Bar.BackgroundTransparency ~= BarAlpha then R.Bar.BackgroundTransparency = BarAlpha; end;
                                local BlackoutSize = NewUDim2(1 - Cur, 0, 1, 0);
                                if R.Blackout.Size ~= BlackoutSize then R.Blackout.Size = BlackoutSize; end;
                                if R.Blackout.BackgroundTransparency ~= BarAlpha then R.Blackout.BackgroundTransparency = BarAlpha; end;
                                if not R.Bar.Visible then R.Bar.Visible = true; end;
                            else
                                if R.Bar.Visible then R.Bar.Visible = false; end;
                            end;
                        else
                            E.BarRatio = nil;
                            E.BarFade = nil;
                            if R.Bar.Visible then R.Bar.Visible = false; end;
                        end;
                        local FrameVisible = Fade < 1;
                        if R.Frame.Visible ~= FrameVisible then R.Frame.Visible = FrameVisible; end;
                    end;
                end;
            end;
        end;
    end));
end;
rconsoleprint("Misc ESP loaded\n");
do --// Movement
    local NegY1000 = NewVector3(0, -1000, 0);
    local UpVel = NewVector3(0, 9999, 0);
    local DownVel = NewVector3(0, -9999, 0);
    local RP = RaycastParams.new();
    RP.FilterType = Enum.RaycastFilterType.Exclude;
    local FallBusy, FlyBusy = false, false;
    local Keys = Enum.KeyCode;

    local function HookOmni(Char)
        local SC = Char and Char:FindFirstChild('StateController');
        if not SC then return; end;
        local function Force()
            if Flags['Omnisprint'] and Cache.UserInputService:IsKeyDown(Keys.LeftShift) then
                SC:SetAttribute('IsSprint', true);
                SC:SetAttribute('Direction', 'Forward');
            end;
        end;
        SC:GetAttributeChangedSignal('IsSprint'):Connect(Force);
        SC:GetAttributeChangedSignal('Direction'):Connect(Force);
    end;
    task.spawn(function()
        if Client.Character then HookOmni(Client.Character); end;
        Client.CharacterAdded:Connect(function(Char)
            if Char:WaitForChild('StateController', 5) then HookOmni(Char); end;
        end);
    end);

    Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function(DeltaTime)
        local AutoFlightTarget = Fallen.AutoBuildFlightTarget;
        if not (Flags['Speedhack'] or Flags['BHop'] or Flags['Omnisprint'] or Flags['Flight'] or Flags['RemoveFallDamage'] or typeof(AutoFlightTarget) == 'Vector3' or Fallen.AutoBuildNoClipParts) then return; end;
        local Char = Client.Character;
        local Humanoid = Char and Char:FindFirstChildOfClass('Humanoid');
        local Root = Char and (Char:FindFirstChild('HumanoidRootPart') or (Humanoid and Humanoid.RootPart));
        if not (Char and Humanoid and Root) or Humanoid.Health <= 0 then return; end;
        local UIS = Cache.UserInputService;
        local CamCF = (Cache.Workspace.CurrentCamera or Camera).CFrame;
        local IsAutoFlying = typeof(AutoFlightTarget) == 'Vector3';
        local MovementDesyncBlocked = Fallen.DesyncEnabled and Flags['Underground'] ~= true;
        local IsFlying = (Flags['Flight'] == true or IsAutoFlying) and not MovementDesyncBlocked;
        RP.FilterDescendantsInstances = { Char };

        if IsAutoFlying then
            Fallen.AutoBuildNoClipParts = Fallen.AutoBuildNoClipParts or {};
            local Now = Tick();
            if Now >= (Fallen.AutoBuildNoClipNextScan or 0) then
                Fallen.AutoBuildNoClipNextScan = Now + 0.25;
                for _, Part in next, Char:GetDescendants() do
                    if Part:IsA('BasePart') then
                        if Fallen.AutoBuildNoClipParts[Part] == nil then Fallen.AutoBuildNoClipParts[Part] = Part.CanCollide; end;
                        Part.CanCollide = false;
                    end;
                end;
            end;
        elseif Fallen.AutoBuildNoClipParts then
            for Part, CanCollide in next, Fallen.AutoBuildNoClipParts do
                if Part and Part.Parent then Part.CanCollide = CanCollide; end;
            end;
            Fallen.AutoBuildNoClipParts = nil;
            Fallen.AutoBuildNoClipNextScan = nil;
        end;

        local InVehicle = Humanoid.SeatPart ~= nil;
        if Flags['Speedhack'] and not IsFlying and not MovementDesyncBlocked and not InVehicle then
            local X, Z = 0, 0;
            if UIS:IsKeyDown(Keys.D) then X = X + 1; end;
            if UIS:IsKeyDown(Keys.A) then X = X - 1; end;
            if UIS:IsKeyDown(Keys.W) then Z = Z + 1; end;
            if UIS:IsKeyDown(Keys.S) then Z = Z - 1; end;
            if X ~= 0 or Z ~= 0 then
                local Forward = NewVector3(CamCF.LookVector.X, 0, CamCF.LookVector.Z).Unit;
                local Right = NewVector3(CamCF.RightVector.X, 0, CamCF.RightVector.Z).Unit;
                local Move = (Right * X + Forward * Z).Unit * (ToNumber(Flags['SpeedValue']) or 16);
                Root.Velocity = NewVector3(Move.X, Root.Velocity.Y, Move.Z);
            end;
        end;

        if Flags['BHop'] and Humanoid.FloorMaterial ~= Enum.Material.Air
            and UIS:IsKeyDown(Keys.Space) and not MovementDesyncBlocked and not InVehicle then
            Humanoid.Jump = true;
        end;

        if Flags['Omnisprint'] and UIS:IsKeyDown(Keys.LeftShift) and not InVehicle then
            local SC = Char:FindFirstChild('StateController');
            if SC then
                SC:SetAttribute('IsSprint', true);
                SC:SetAttribute('Direction', 'Forward');
            end;
            Humanoid.WalkSpeed = 19;
        end;

        if IsFlying and not InVehicle then
            local Look, Right = CamCF.LookVector, CamCF.RightVector;
            local Move = EmptyVector3;
            if IsAutoFlying then
                local Offset = AutoFlightTarget - Root.Position;
                if Offset.Magnitude <= 1 then
                    Fallen.AutoBuildFlightTarget = nil;
                else
                    Move = Offset.Unit;
                    local Flat = NewVector3(Offset.X, 0, Offset.Z);
                    if Flat.Magnitude > 0.1 then Look = Flat.Unit; end;
                end;
            else
                if UIS:IsKeyDown(Keys.W) then Move = Move + NewVector3(Look.X, 0, Look.Z); end;
                if UIS:IsKeyDown(Keys.S) then Move = Move - NewVector3(Look.X, 0, Look.Z); end;
                if UIS:IsKeyDown(Keys.A) then Move = Move - NewVector3(Right.X, 0, Right.Z); end;
                if UIS:IsKeyDown(Keys.D) then Move = Move + NewVector3(Right.X, 0, Right.Z); end;
                if UIS:IsKeyDown(Keys.Space) then Move = Move + NewVector3(0, 1, 0); end;
                if UIS:IsKeyDown(Keys.LeftControl) then Move = Move + NewVector3(0, -1, 0); end;
            end;
            if Move.Magnitude > 0 then Move = Move.Unit; end;
            local FlightMoveSpeed = IsAutoFlying and 19.5 or ((ToNumber(Flags['FlightSpeed']) or 6.5) * 3);
            local Position = Root.CFrame.Position + Move * (DeltaTime * FlightMoveSpeed);
            Humanoid.PlatformStand = false;
            Root.Velocity = EmptyVector3;
            Root.CFrame = NewCFrame(Position, Position + NewVector3(Look.X, 0, Look.Z));

            if (Flags['InfiniteFly'] or IsAutoFlying) and not FlyBusy then
                local Result = Cache.Workspace:Raycast(Root.Position, NegY1000, RP);
                if Result and Result.Distance > 4 then
                    FlyBusy = true;
                    task.spawn(function()
                        local Old = Root.Velocity;
                        for _, Part in next, Char:GetChildren() do
                            if Part:IsA('BasePart') then Part.Velocity = DownVel; end;
                        end;
                        Cache.RunService.RenderStepped:Wait();
                        for _, Part in next, Char:GetChildren() do
                            if Part:IsA('BasePart') then Part.Velocity = Old; end;
                        end;
                        FlyBusy = false;
                    end);
                end;
            end;
        end;

        if Flags['RemoveFallDamage'] and not IsFlying and not FallBusy then
            local Result = Cache.Workspace:Raycast(Root.Position, NegY1000, RP);
            if Result and Result.Distance > 10 then
                FallBusy = true;
                task.spawn(function()
                    local Old = Root.Velocity;
                    for _, Part in next, Char:GetChildren() do
                        if Part:IsA('BasePart') then Part.Velocity = UpVel; end;
                    end;
                    Cache.RunService.RenderStepped:Wait();
                    for _, Part in next, Char:GetChildren() do
                        if Part:IsA('BasePart') then Part.Velocity = Old; end;
                    end;
                    FallBusy = false;
                end);
            end;
        end;
    end));
end;
rconsoleprint("Movement loaded\n");
do --// Antiaim
    local Way3 = { 0, 120, 240 };
    local Way5 = { 0, 72, 144, 216, 288 };

    local spinAngle = 0;
    local jitterSign, jitterTimer = 1, 0;
    local wayIndex, wayTimer = 0, 0;
    local randomAngle, randomTimer = 0, 0;
    local lastYawMode = '';
    local function YawFromLook(v) return math.atan2(-v.X, -v.Z); end;

    Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function(dt)
        local Char = Client.Character;
        local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
        local InV = Hum and Hum.SeatPart ~= nil;
        if Flags['AAEnabled'] ~= true or InV then
            if Hum and Hum.AutoRotate ~= true then Hum.AutoRotate = true; end;
            return;
        end;
        local HRP = Char and Char:FindFirstChild('HumanoidRootPart');
        local On = HRP and Hum and Hum.Health > 0 and not Fallen.DesyncEnabled;

        if not On then
            if Hum and Hum.AutoRotate ~= true then Hum.AutoRotate = true; end;
            return;
        end;

        if Hum.AutoRotate ~= false then Hum.AutoRotate = false; end;

        local Cam = Cache.Workspace.CurrentCamera or Camera;

        if Fallen.AALastShot and (Tick() - Fallen.AALastShot) < 0.12 and Fallen.AAShotDir then
            local flat = NewVector3(Fallen.AAShotDir.X, 0, Fallen.AAShotDir.Z);
            if flat.Magnitude > 0.001 then HRP.CFrame = NewCFrame(HRP.Position, HRP.Position + flat); end;
        else
            local yawMode = Flags['AAYawMode'] or 'Spin';
            local baseYaw;
            local targetRef = Flags['AATargetRef'] or 'At Target';
            if targetRef == 'Custom' then
                baseYaw = math.rad(ToNumber(Flags['AACustomYaw']) or 0);
            elseif Targeting and Targeting.TargetPart and Targeting.TargetPart.Parent then
                local d = Targeting.TargetPart.Position - HRP.Position;
                local flat = NewVector3(d.X, 0, d.Z);
                if flat.Magnitude > 0.001 then
                    baseYaw = math.atan2(-flat.Unit.X, -flat.Unit.Z);
                    if targetRef == 'Away Target' then baseYaw = baseYaw + math.pi; end;
                end;
            end;
            if not baseYaw then baseYaw = YawFromLook(Cam.CFrame.LookVector); end;

            if yawMode ~= lastYawMode then
                wayIndex, wayTimer, randomTimer, jitterTimer, jitterSign, spinAngle = 0, 0, 0, 0, 1, 0;
                lastYawMode = yawMode;
            end;

            local modeOffset = 0;
            if yawMode == 'Spin' then
                spinAngle = spinAngle + math.rad(ToNumber(Flags['AAYawSpinSpeed']) or 90) * dt;
                modeOffset = spinAngle;
            elseif yawMode == 'Jitter' then
                jitterTimer = jitterTimer + dt;
                if jitterTimer >= (ToNumber(Flags['AAYawJitterDelay']) or 0.2) then jitterTimer = 0; jitterSign = -jitterSign; end;
                modeOffset = jitterSign * math.rad(ToNumber(Flags['AAYawJitterAngle']) or 90);
            elseif yawMode == 'Rotation' then
                modeOffset = math.rad(ToNumber(Flags['AAYawRotationAngle']) or 180);
            elseif yawMode == '3Way' then
                wayTimer = wayTimer + dt;
                if wayTimer >= (ToNumber(Flags['AAYaw3WayDelay']) or 0.2) then wayTimer = 0; wayIndex = (wayIndex + 1) % 3; end;
                modeOffset = math.rad(Way3[wayIndex + 1]);
            elseif yawMode == '5Way' then
                wayTimer = wayTimer + dt;
                if wayTimer >= (ToNumber(Flags['AAYaw5WayDelay']) or 0.2) then wayTimer = 0; wayIndex = (wayIndex + 1) % 5; end;
                modeOffset = math.rad(Way5[wayIndex + 1]);
            elseif yawMode == 'Sway' then
                local val = ToNumber(Flags['AAYawSwayValue']) or 90;
                modeOffset = math.rad(math.random(0, 1) == 0 and val or -val);
            elseif yawMode == 'Random' then
                randomTimer = randomTimer + dt;
                if randomTimer >= (ToNumber(Flags['AAYawRandomDelay']) or 0.2) then randomTimer = 0; randomAngle = math.random(0, 360); end;
                modeOffset = math.rad(randomAngle);
            end;

            HRP.CFrame = NewCFrame(HRP.Position) * Angles(0, baseYaw + modeOffset, 0);
        end;
    end));
end;

do --// Fake Angles
    task.spawn(function()
        local LastUpdate = 0;
        while true do
            Cache.RunService.Heartbeat:Wait();
            if Flags['Fakeangles'] ~= true or Flags['AAEnabled'] ~= true then continue; end;
            local Char = Client.Character;
            local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
            if Hum and Hum.SeatPart ~= nil then continue; end;
            local Now = Tick();
            local Rate = ToNumber(Flags['FakeAnglesRate']) or 0.05;
            if Now - LastUpdate < Rate then continue; end;
            LastUpdate = Now;
            local Root = Char and Char:FindFirstChild('HumanoidRootPart');
            if Root then
                local Original = Root.CFrame;
                Root.CFrame = Original * Angles(0, math.rad(ToNumber(Flags['FakeAnglesYaw']) or 90), 0);
                Cache.RunService.RenderStepped:Wait();
                Root.CFrame = Original;
            end;
        end;
    end);
end;

do --// Fake Duck
    local Ducked = false;
    task.spawn(LPH_NO_VIRTUALIZE(function()
        while true do
            Cache.RunService.Heartbeat:Wait();
            local Char = Client.Character;
            local SC = Char and Char:FindFirstChild('StateController');
            if SC then
                if Flags['Fakeduck'] == true then
                    Ducked = true;
                    if SC:GetAttribute('IsCrouch') ~= true then
                        pcall(SC.SetAttribute, SC, 'IsCrouch', true);
                    end;
                elseif Ducked then
                    Ducked = false;
                    pcall(SC.SetAttribute, SC, 'IsCrouch', false);
                end;
            end;
        end;
    end));
end;

do --// Fake Flick
    local LastFlick = 0;
    local FlickSign = 1;

    Fallen.FakeFlick = LPH_NO_VIRTUALIZE(function(Force)
        if Flags['Fakeflick'] ~= true then return; end;
        local Char = Client.Character;
        local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
        if not Hum or Hum.Health <= 0 or Hum.SeatPart ~= nil then return; end;
        local TC = Char:FindFirstChild('TorsoController');
        local LookRemote = TC and TC:FindFirstChild('Look');
        if not LookRemote then return; end;

        local Now = Tick();
        if not Force then
            local Rate = ToNumber(Flags['FakeFlickRate']) or 0.05;
            if Now - LastFlick < Rate then return; end;
        end;
        LastFlick = Now;

        FlickSign = -FlickSign;
        local Offset = math.rad(Clamp(ToNumber(Flags['FakeFlickPitch']) or 60, 1, 90));
        local Pitch = Clamp(Offset * FlickSign, -1.5, 1.5);
        local A = Max(math.abs(Pitch), 1.0E-4);
        pcall(function() Fallen.FireRemote(LookRemote, Pitch < 0 and -A or A, 0); end);
    end);

    task.spawn(LPH_NO_VIRTUALIZE(function()
        while true do
            Cache.RunService.Heartbeat:Wait();
            if Flags['Fakeflick'] == true then Fallen.FakeFlick(false); end;
        end;
    end));
end;

do --// Fake Angles Visualizer
    local FAClone, FACloneParts, FAPartMap, FACloneCharacter;
    local FALastRefresh = 0;
    local FALastColor, FALastTransparency, FALastMaterial, FALastReflectance;

    local function DestroyFAClone()
        if FAClone then pcall(function() FAClone:Destroy(); end); end;
        FAClone, FACloneParts, FAPartMap, FACloneCharacter = nil, nil, nil, nil;
        FALastColor, FALastTransparency, FALastMaterial, FALastReflectance = nil, nil, nil, nil;
    end;

    Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
        if not (Flags['FakeAnglesVisualize'] and Flags['Fakeangles'] == true and Flags['AAEnabled'] == true) then
            if FAClone then DestroyFAClone(); end;
            return;
        end;
        local Char = Client.Character;
        local Root = Char and Char:FindFirstChild('HumanoidRootPart');
        if not Root then
            if FAClone then DestroyFAClone(); end;
            return;
        end;
        if not Fallen.ThirdPersonActive() then
            if FAClone then DestroyFAClone(); end;
            return;
        end;
        if not FAClone or not FAClone.Parent or FACloneCharacter ~= Char then
            DestroyFAClone();
            local Arch = Char.Archivable;
            Char.Archivable = true;
            local Ok, Clone = pcall(function() return Char:Clone(); end);
            Char.Archivable = Arch;
            if not (Ok and Clone) then return; end;
            Clone.Name = '\0';
            FAClone = Clone;
            FACloneCharacter = Char;
            FACloneParts = {};
            FAPartMap = {};
            for _, Obj in next, Clone:GetDescendants() do
                if Obj:IsA('Script') or Obj:IsA('LocalScript') or Obj:IsA('Humanoid') then
                    Obj:Destroy();
                elseif Obj:IsA('BasePart') then
                    if Obj.Transparency >= 1 then
                        Obj:Destroy();
                    else
                        FACloneParts[#FACloneParts + 1] = Obj;
                    end;
                end;
            end;
            for _, Obj in next, Char:GetDescendants() do
                if Obj:IsA('BasePart') and not FAPartMap[Obj.Name] then FAPartMap[Obj.Name] = Obj; end;
            end;
            Clone.Parent = Cache.Workspace;
        end;
        local Now = Tick();
        if Now - FALastRefresh < (1 / 30) then return; end;
        FALastRefresh = Now;

        local Picker = Flags['FakeAnglesVisualizeColor'];
        local Color = (type(Picker) == 'table' and Picker.Color) or (Library.AccentColor or Color3.fromRGB(152, 188, 255));
        local Transparency = (type(Picker) == 'table' and type(Picker.Transparency) == 'number') and Picker.Transparency or 0;
        local MatName = Flags['FakeAnglesVisualizeMaterial'] or 'Forcefield';
        local Material = MatName == 'Forcefield' and Enum.Material.ForceField or MatName == 'Neon' and Enum.Material.Neon or MatName == 'Glass' and Enum.Material.Glass or Enum.Material.ForceField;
        local Reflectance = (MatName == 'Glass' and Flags['FakeAnglesVisualizeReflectance'] and tonumber(Flags['FakeAnglesVisualizeReflectanceAmount'])) or 0;
        local RefreshVisuals = FALastColor ~= Color or FALastTransparency ~= Transparency or FALastMaterial ~= Material or FALastReflectance ~= Reflectance;
        FALastColor, FALastTransparency, FALastMaterial, FALastReflectance = Color, Transparency, Material, Reflectance;

        local RootCF = Root.CFrame;
        local FakeCF = RootCF * Angles(0, math.rad(ToNumber(Flags['FakeAnglesYaw']) or 90), 0);
        for _, Obj in next, FACloneParts do
            if Obj.Parent then
                local Source = FAPartMap[Obj.Name];
                if Source and Source.Parent then
                    Obj.CFrame = FakeCF * RootCF:ToObjectSpace(Source.CFrame);
                end;
                if RefreshVisuals then
                    Obj.Anchored = true;
                    Obj.CanCollide = false;
                    Obj.CanQuery = false;
                    Obj.CanTouch = false;
                    Obj.CastShadow = false;
                    Obj.Material = Material;
                    Obj.Color = Color;
                    Obj.Transparency = Transparency;
                    Obj.Reflectance = Reflectance;
                end;
            end;
        end;
    end));
end;

do --// Sandbox Player
    local SbLastChar, SbLastEnabled, SbLastMaterial, SbLastColor, SbLastTransparency, SbLastReflectance;
    local SbLastRefresh = 0;

    local function SbMaterial(Name)
        if not Name or Name == 'Forcefield' then return Enum.Material.ForceField; end;
        local Ok, M = pcall(function() return Enum.Material[Name]; end);
        return (Ok and typeof(M) == 'EnumItem') and M or Enum.Material.ForceField;
    end;

    Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
        local Char = Client.Character;
        local Enabled = Flags['SandboxPlayer'] == true and Fallen.ThirdPersonActive() and Char ~= nil;
        local Picker = Flags['SandboxPlayerColor'];
        local Color = (type(Picker) == 'table' and Picker.Color) or (Library.AccentColor or Color3.fromRGB(152, 188, 255));
        local Transparency = (type(Picker) == 'table' and type(Picker.Transparency) == 'number') and Picker.Transparency or 0;
        local MaterialName = Flags['SandboxPlayerMaterial'] or 'Forcefield';
        local SbReflectance = (MaterialName == 'Glass' and Flags['SandboxPlayerReflectance'] and tonumber(Flags['SandboxPlayerReflectanceAmount'])) or 0;
        local Now = Tick();
        local NeedRestore = SbLastEnabled == true;
        local Refresh = Char ~= SbLastChar
            or Enabled ~= SbLastEnabled
            or MaterialName ~= SbLastMaterial
            or Color ~= SbLastColor
            or Transparency ~= SbLastTransparency
            or SbReflectance ~= SbLastReflectance
            or ((Enabled or NeedRestore) and (Now - SbLastRefresh) >= 0.5);
        if not Refresh then return; end;
        SbLastRefresh = Now;
        SbLastChar = Char;
        SbLastEnabled = Enabled;
        SbLastMaterial = MaterialName;
        SbLastColor = Color;
        SbLastTransparency = Transparency;
        SbLastReflectance = SbReflectance;
        if not Char then return; end;

        local Material = SbMaterial(MaterialName);
        local SbReflectance = (MaterialName == 'Glass' and Flags['SandboxPlayerReflectance'] and tonumber(Flags['SandboxPlayerReflectanceAmount'])) or 0;
        for _, Part in next, Char:GetDescendants() do
            if Part:IsA('BasePart') and Part.Name ~= 'HumanoidRootPart' then
                if Enabled then
                    if Part:GetAttribute('NhSbMaterial') == nil then
                        Part:SetAttribute('NhSbMaterial', Part.Material.Name);
                        Part:SetAttribute('NhSbColor', Part.Color);
                        Part:SetAttribute('NhSbTransparency', Part.Transparency);
                        Part:SetAttribute('NhSbReflectance', Part.Reflectance);
                    end;
                    if Part.Material ~= Material then Part.Material = Material; end;
                    if Part.Color ~= Color then Part.Color = Color; end;
                    if Part.Transparency ~= Transparency then Part.Transparency = Transparency; end;
                    if Part.Reflectance ~= SbReflectance then Part.Reflectance = SbReflectance; end;
                elseif Part:GetAttribute('NhSbMaterial') ~= nil then
                    local SavedMaterial = Part:GetAttribute('NhSbMaterial');
                    local SavedColor = Part:GetAttribute('NhSbColor');
                    local SavedTransparency = Part:GetAttribute('NhSbTransparency');
                    local SavedReflectance = Part:GetAttribute('NhSbReflectance');
                    if type(SavedMaterial) == 'string' then
                        local Ok, M = pcall(function() return Enum.Material[SavedMaterial]; end);
                        if Ok and typeof(M) == 'EnumItem' then Part.Material = M; end;
                    end;
                    if typeof(SavedColor) == 'Color3' then Part.Color = SavedColor; end;
                    if type(SavedTransparency) == 'number' then Part.Transparency = SavedTransparency; end;
                    if type(SavedReflectance) == 'number' then Part.Reflectance = SavedReflectance; end;
                    Part:SetAttribute('NhSbMaterial', nil);
                    Part:SetAttribute('NhSbColor', nil);
                    Part:SetAttribute('NhSbTransparency', nil);
                    Part:SetAttribute('NhSbReflectance', nil);
                end;
            end;
        end;
    end));
end;

do --// Fake Position
    local FakePosFrames = 0;
    local FakePosOldCFrame;
    local FakePosWasActive = false;
    if type(setfflag) == 'function' then pcall(setfflag, 'S2PhysicsSenderRate', '240'); end;
    Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
        local Char = Client.Character;
        local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
        local InV = Hum and Hum.SeatPart ~= nil;
        if InV then
            if FakePosWasActive and type(sethiddenproperty) == 'function' then
                local Root = Char and Char:FindFirstChild('HumanoidRootPart');
                if Root then pcall(sethiddenproperty, Root, 'PhysicsRepRootPart', nil); end;
            end;
            FakePosWasActive = false;
            if FakePosOldCFrame then FakePosOldCFrame = nil; end;
            return;
        end;
        if Flags['FakePosition'] ~= true then
            if FakePosWasActive and type(sethiddenproperty) == 'function' then
                local Char = Client.Character;
                local Root = Char and Char:FindFirstChild('HumanoidRootPart');
                if Root then pcall(sethiddenproperty, Root, 'PhysicsRepRootPart', nil); end;
            end;
            FakePosWasActive = false;
            if FakePosOldCFrame then FakePosOldCFrame = nil; end;
            return;
        end;
        FakePosWasActive = true;
        local Char = Client.Character;
        local Root = Char and Char:FindFirstChild('HumanoidRootPart');
        if not Root then return; end;
        FakePosFrames = FakePosFrames + 1;
        FakePosOldCFrame = Root.CFrame;
        Root.CFrame = Root.CFrame * Angles(0, math.sin(Tick()) * 0.005, 0);
        if type(sethiddenproperty) == 'function' then
            pcall(sethiddenproperty, Root, 'PhysicsRepRootPart', (FakePosFrames % 4 == 0 and Root) or nil);
        end;
    end));
    Cache.RunService:BindToRenderStep('fakepositionreset', Enum.RenderPriority.First.Value, LPH_NO_VIRTUALIZE(function()
        if not FakePosOldCFrame then return; end;
        local Char = Client.Character;
        local Root = Char and Char:FindFirstChild('HumanoidRootPart');
        if Root then Root.CFrame = FakePosOldCFrame; end;
        FakePosOldCFrame = nil;
    end));
end;

do --// Fakelag
    local function SetFFlag(Name, Value)
        if type(setfflag) == 'function' then pcall(setfflag, Name, tostring(Value)); end;
    end;
    local WasActive = false;
    local LastUpdate = 0;
    local LastPhys, LastSend;
    Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
        local Active = Flags['Fakelag'] == true;
        if WasActive and not Active then
            SetFFlag('PhysicsSenderMaxBandwidthBps', 38760);
            SetFFlag('DataSenderRate', 60);
            LastPhys, LastSend = nil, nil;
            LastUpdate = 0;
        end;
        WasActive = Active;
        if not Active then return; end;
        local Now = Tick();
        local LoopDelay = ToNumber(Flags['FakeLagLoopDelay']) or 0.03;
        if Now - LastUpdate < LoopDelay then return; end;
        LastUpdate = Now;
        local PhysRate = '0';
        local SenderRate = (Flags['FakeLagType'] == 'Instant') and '-1' or '60';
        if Flags['FakeLagSmoothing'] and (Now % 0.1 > 0.05) then
            PhysRate = tostring(ToNumber(Flags['FakeLagSmoothAmount']) or 15);
        end;
        local AutoLen = ToNumber(Flags['FakeLagAutosendLength']) or 0.3;
        if Flags['FakeLagAutosend'] and (Now % (AutoLen + 0.1) > AutoLen) then
            PhysRate, SenderRate = '38760', '60';
        end;
        if PhysRate ~= LastPhys or SenderRate ~= LastSend then
            SetFFlag('PhysicsSenderMaxBandwidthBps', tonumber(PhysRate) or 0);
            SetFFlag('DataSenderRate', tonumber(SenderRate) or 60);
            LastPhys, LastSend = PhysRate, SenderRate;
        end;
    end));
end;

do --// Underground
    local OrigCF, LiveCF, AnimThread, FallbackTrack, Sunk;
    local Push = NewVector3(0, -2.345, 0);
    local GoDownAnim = NewInstance('Animation');
    GoDownAnim.AnimationId = 'rbxassetid://13435061543';

    local function FindAnims()
        local Char = Client.Character;
        local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
        if not Hum or type(getconnections) ~= 'function' or type(debug.getupvalues) ~= 'function' then return nil, nil; end;
        local ok, Conns = pcall(getconnections, Hum:GetAttributeChangedSignal('Downed'));
        if not ok or type(Conns) ~= 'table' then return nil, nil; end;
        for _, Conn in next, Conns do
            local Fn = Conn.Function or Conn.Func;
            if Fn then
                local ok2, Ups = pcall(debug.getupvalues, Fn);
                if ok2 and type(Ups) == 'table' then
                    for _, Val in next, Ups do
                        if type(Val) == 'table' and Val.DownFall and Val.Down then
                            return Val.DownFall, Val.Down;
                        end;
                    end;
                end;
            end;
        end;
        return nil, nil;
    end;

    local function TryEnable()
        local DFall, D = FindAnims();
        if not DFall or not D then
            local Char = Client.Character;
            local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
            if not Hum then return false; end;
            local Ok, Track = pcall(function() return Hum:LoadAnimation(GoDownAnim); end);
            if not Ok or not Track then return false; end;
            FallbackTrack = Track;
            AnimThread = task.spawn(function()
                Track.Looped = false;
                Track:AdjustSpeed(0);
                Track.TimePosition = Track.Length > 0 and Track.Length or 0.7;
                Track:Play();
            end);
            return true;
        end;
        AnimThread = task.spawn(function()
            pcall(function() DFall:Play(); end);
            local Len = (DFall.Length > 0) and DFall.Length or 0.7;
            task.wait(Len);
            if Flags['Underground'] then
                pcall(function() D:Play(); end);
                task.wait(0.05);
                if Flags['Underground'] then
                    pcall(function() D.TimePosition = 0.15; D:AdjustSpeed(0); end);
                end;
            end;
        end);
        return true;
    end;

    local function TryDisable()
        OrigCF = nil;
        if AnimThread then pcall(task.cancel, AnimThread); AnimThread = nil; end;
        if FallbackTrack then
            pcall(function() FallbackTrack:AdjustSpeed(1); FallbackTrack:Stop(); end);
            FallbackTrack = nil;
        end;
        local DFall, D = FindAnims();
        if D then pcall(function() D:AdjustSpeed(1); D:Stop(); end); end;
        if DFall then pcall(function() DFall:Stop(); end); end;
    end;

    local function SetToggle(On)
        Flags['Underground'] = On;
        local Setter = Library.ConfigFlags and Library.ConfigFlags['Underground'];
        if type(Setter) == 'function' then pcall(Setter, On); end;
    end;

    Client.CharacterAdded:Connect(function()
        OrigCF, LiveCF = nil, nil;
        FallbackTrack = nil;
        Sunk = false;
        if AnimThread then pcall(task.cancel, AnimThread); AnimThread = nil; end;
    end);

    Fallen.UndergroundOrigCF = function() return OrigCF; end;
    Fallen.UndergroundLiveCF = function() return LiveCF; end;
    Fallen.SetUndergroundLiveCF = function(CF) LiveCF = CF; end;
    Fallen.UndergroundFreecam = false;

    local WasOn = false;
    Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
        local On = Flags['Underground'] == true;
        if On ~= WasOn then
            WasOn = On;
            if On then
                if not TryEnable() then
                    WasOn = false;
                    SetToggle(false);
                    return;
                end;
                Sunk = false;
            else
                TryDisable();
                Sunk = false;
                Fallen.UndergroundFreecam = false;
            end;
        end;
        if not On then return; end;
        local Char = Client.Character;
        local Root = Char and Char:FindFirstChild('HumanoidRootPart');
        local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
        if not Root or not Hum or Hum.Health <= 0 then return; end;
        if not OrigCF then OrigCF = Root.CFrame; end;
        if not Sunk then
            Sunk = true;
            LiveCF = Root.CFrame;
            Root.CFrame = LiveCF + Push;
            return;
        end;
        if Fallen.UndergroundFreecam then
            if not LiveCF then LiveCF = OrigCF; end;
            Root.CFrame = LiveCF + Push;
        else
            LiveCF = Root.CFrame - Push;
            Root.CFrame = LiveCF + Push;
        end;
    end));
end;
rconsoleprint("AA loaded\n");
do
    local function buffer_writeu64_le(buf, offset, value)
        local lower = value % 4294967296
        local upper = math.floor(value / 4294967296)
        buffer.writeu32(buf, offset, lower)
        buffer.writeu32(buf, offset + 4, upper)
    end

    local function buffer_writeu64_be(buf, offset, value)
        local lower = value % 4294967296
        local upper = math.floor(value / 4294967296)
        buffer.writeu8(buf, offset, bit32.extract(upper, 24, 8))
        buffer.writeu8(buf, offset + 1, bit32.extract(upper, 16, 8))
        buffer.writeu8(buf, offset + 2, bit32.extract(upper, 8, 8))
        buffer.writeu8(buf, offset + 3, bit32.extract(upper, 0, 8))
        buffer.writeu8(buf, offset + 4, bit32.extract(lower, 24, 8))
        buffer.writeu8(buf, offset + 5, bit32.extract(lower, 16, 8))
        buffer.writeu8(buf, offset + 6, bit32.extract(lower, 8, 8))
        buffer.writeu8(buf, offset + 7, bit32.extract(lower, 0, 8))
    end

    local function buffer_readu64_le(buf, offset)
        local lower = buffer.readu32(buf, offset)
        local upper = buffer.readu32(buf, offset + 4)
        return (upper * 4294967296) + lower
    end

    local function buffer_readu64_be(buf, offset)
        local b0 = buffer.readu8(buf, offset)
        local b1 = buffer.readu8(buf, offset + 1)
        local b2 = buffer.readu8(buf, offset + 2)
        local b3 = buffer.readu8(buf, offset + 3)
        local b4 = buffer.readu8(buf, offset + 4)
        local b5 = buffer.readu8(buf, offset + 5)
        local b6 = buffer.readu8(buf, offset + 6)
        local b7 = buffer.readu8(buf, offset + 7)
        local upper = (b0 * 16777216) + (b1 * 65536) + (b2 * 256) + b3
        local lower = (b4 * 16777216) + (b5 * 65536) + (b6 * 256) + b7
        return (upper * 4294967296) + lower
    end

    local function hexDump(buf)
        local length = buffer.len(buf)
        local output = {}
        for i = 0, length - 1, 16 do
            local hexStr = ""
            local asciiChars = {}
            for j = 0, 15 do
                if j == 8 then hexStr = hexStr .. " " end
                local offset = i + j
                if offset < length then
                    local byte = buffer.readu8(buf, offset)
                    hexStr = hexStr .. string.format("%02X ", byte)
                    if byte >= 32 and byte <= 126 then
                        table.insert(asciiChars, string.char(byte))
                    else
                        table.insert(asciiChars, ".")
                    end
                else
                    hexStr = hexStr .. "   "
                end
            end
            local offsetStr = string.format("%08X", i)
            local asciiStr = table.concat(asciiChars)
            table.insert(output, string.format("%s  %s |%s|", offsetStr, hexStr, asciiStr))
        end
        return table.concat(output, "\n") .. "\n\n\n"
    end

    local function disect(packet_data)
        local iter = 0
        local hextable = {}
        local hex = buffer.tostring(packet_data):gsub(".", function(char)
            iter = iter + 1
            local st = string.format("%x", char:byte())
            local rs = (#st == 1 and "0" or "") .. st
            hextable[iter - 1] = rs
            return rs .. " " .. (iter % 8 == 0 and "\n" or "")
        end)
        return hextable, hex
    end

    Fallen.PacketChoke = function()
        local state = Flags['PacketChoke']
        local Char = Client.Character;
        local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
        if Hum and Hum.SeatPart ~= nil then
            if Fallen._chokeHook then
                raknet.remove_send_hook(Fallen._chokeHook);
                Fallen._chokeHook = nil;
            end;
            Fallen._chokeActive = false;
            return;
        end;

        if state then
            if Fallen._chokeActive then return end
            Fallen._chokeActive = true

            local old_packet_timer

            Fallen._chokeHook = function(raknet_packet)
                local packet_data = raknet_packet.AsBuffer
                if buffer.readu8(packet_data, 0) == 0x1B then
                    if not old_packet_timer then
                        old_packet_timer = buffer_readu64_le(packet_data, 1)
                    end
                    buffer_writeu64_le(packet_data, 1, old_packet_timer)

                    local timer = buffer_readu64_le(packet_data, 1)
                    -- if not LPH_OBFUSCATED then
                    --     Library:Notify({
                    --         Text = string.format(
                    --             "Outgoing 0x1B\nSize: %d\nPriority: %d\nReliability: %d\nOrdering Channel: %d\nTimer: %d",
                    --             raknet_packet.Size,
                    --             raknet_packet.Priority,
                    --             raknet_packet.Reliability,
                    --             raknet_packet.OrderingChannel,
                    --             timer
                    --         ),
                    --         Lifetime = 5
                    --     })
                    --     Library:Notify({ Text = "Hex Dump:\n" .. hexDump(packet_data), Lifetime = 8 })
                    -- end

                    raknet_packet:SetData(packet_data)
                end
                return true
            end

            raknet.add_send_hook(Fallen._chokeHook)
            Fallen._packetChokePriming = true
            Fallen._packetChokeStarted = Tick()
            Fallen._packetChokeEnd = Fallen._packetChokeStarted + 5
            Library:Notify({ Text = "Constantly move until the next notification", Lifetime = 3 })

            task.wait(5)

            if Fallen._chokeHook then
                raknet.remove_send_hook(Fallen._chokeHook)
                Fallen._chokeHook = nil
            end
            Fallen._packetChokePriming = false
            if Flags['PacketChoke'] then
                Library:Notify({ Text = "Packets choked", Lifetime = 3 })
            end

            Fallen._chokeActive = false

        else
            if Fallen._chokeHook then
                raknet.remove_send_hook(Fallen._chokeHook)
                Fallen._chokeHook = nil
            end
            if Fallen._chokeHeartbeat then
                Fallen._chokeHeartbeat:Disconnect()
                Fallen._chokeHeartbeat = nil
            end
            Fallen._packetChokePriming = nil
            Fallen._packetChokeStarted = nil
            Fallen._packetChokeEnd = nil
            Fallen._chokeActive = false
        end
    end
end

do --// QoL
    local INV_REMOTE = "\136\189BE\023r\255\001<\018\185S9\215\198\026B\245\016\217";
    local INV_XFER = "E\001\190\156a`O;8\201\21480MNv\127\190\255\023";

    local function FetchInv()
        local Char = Client.Character;
        local IC = Char and Char:FindFirstChild('InventoryController');
        local Fetch = IC and IC:FindFirstChild('Fetch');
        if not Fetch then return nil; end;
        local ok, inv = pcall(function() return Fetch:Invoke(); end);
        return ok and inv or nil;
    end;
    local function FireInv(...)
        if type(Fallen.Network) ~= 'function' then return; end;
        pcall(Fallen.Net, 'Fire', INV_REMOTE, INV_XFER, ...);
    end;

    local function FindBackpack(inv)
        for _, CName in next, { 'Armor', 'Inventory', 'Toolbar' } do
            local Cont = inv[CName];
            if type(Cont) == 'table' then
                for Idx, Item in next, Cont do
                    if type(Item) == 'table' and Item.ID and type(Item.Container) == 'table' then
                        local Def = Items and Items[Item.ID];
                        if Def and Def.Type == 'Backpack' then return CName, Idx, Item.Container; end;
                    end;
                end;
            end;
        end;
    end;
    local function BenchAllocator(inv)
        local Bench = (type(inv.Bench) == 'table') and inv.Bench or {};
        local BenchN = #Bench;
        if BenchN <= 0 then BenchN = 60; end;
        local Taken = {};
        return function()
            for i = 1, BenchN do
                local It = Bench[i];
                if not Taken[i] and (It == nil or It == 0 or (type(It) == 'table' and not It.ID)) then
                    Taken[i] = true;
                    return i;
                end;
            end;
        end;
    end;
    Fallen.DumpBackpack = LPH_NO_VIRTUALIZE(function()
        if type(Fallen.Network) ~= 'function' then return; end;
        local inv = FetchInv();
        if not inv or type(inv.Bench) ~= 'table' then return; end;
        local bpC, bpI, bpContents = FindBackpack(inv);
        if not bpContents then return; end;
        task.spawn(function()
            local NextFree = BenchAllocator(inv);
            for SubSlot, SubItem in next, bpContents do
                if type(SubItem) == 'table' and (SubItem.Amount or 0) > 0 then
                    local Dest = NextFree();
                    if not Dest then break; end;
                    FireInv(bpC, bpI, nil, 'Bench', Dest, 'RemoveItem', SubSlot, false);
                    task.wait(0.08);
                end;
            end;
        end);
    end);
    Fallen.DumpInventory = LPH_NO_VIRTUALIZE(function()
        if type(Fallen.Network) ~= 'function' then return; end;
        local inv = FetchInv();
        if not inv or type(inv.Bench) ~= 'table' or type(inv.Inventory) ~= 'table' then return; end;
        task.spawn(function()
            local NextFree = BenchAllocator(inv);
            for Slot, Item in next, inv.Inventory do
                if type(Item) == 'table' and Item.ID then
                    local Dest = NextFree();
                    if not Dest then break; end;
                    FireInv('Inventory', Slot, nil, 'Bench', Dest);
                    task.wait(0.08);
                end;
            end;
        end);
    end);

    local TYPE_ORDER = { Gun = 1, Ammo = 2, Armor = 3, Tool = 4, Consumable = 5, Resource = 6 };
    local function SortKey(Item)
        if not Item then return 9999, '', 0; end;
        local Def = Items and Items[Item.ID];
        if not Def then return 8888, tostring(Item.ID), 0; end;
        local Tp = 7;
        for K, V in next, TYPE_ORDER do
            if Def.Type and Def.Type:find(K) then Tp = V; break; end;
        end;
        return Tp, Def.Name or tostring(Item.ID), -(Item.Amount or 0);
    end;
    local function StackItems(Arr, N, Container)
        local ById = {};
        for i = 1, N do
            local Item = Arr[i];
            if type(Item) == 'table' and Item.ID and (Item.Amount or 0) > 0 then
                if not ById[Item.ID] then ById[Item.ID] = {}; end;
                table.insert(ById[Item.ID], i);
            end;
        end;
        local Moves = 0;
        for _, Slots in next, ById do
            if #Slots >= 2 then
                local Def = Items and Items[Arr[Slots[1]].ID];
                local MaxStack = (Def and (Def.MaxStack or Def.StackSize or Def.StackAmount)) or 2147483647;
                local Partial = {};
                for _, Idx in next, Slots do
                    local It = Arr[Idx];
                    if It and (It.Amount or 0) > 0 and It.Amount < MaxStack then Partial[#Partial + 1] = Idx; end;
                end;
                local Lo, Hi = 1, #Partial;
                while Lo < Hi do
                    local Ds, Ss = Partial[Lo], Partial[Hi];
                    local Di, Si = Arr[Ds], Arr[Ss];
                    if not Di or (Di.Amount or 0) >= MaxStack then
                        Lo = Lo + 1;
                    elseif not Si or (Si.Amount or 0) <= 0 then
                        Hi = Hi - 1;
                    else
                        FireInv(Container, Ss, nil, Container, Ds);
                        Moves = Moves + 1;
                        local Transfer = math.min(MaxStack - Di.Amount, Si.Amount);
                        Di.Amount = Di.Amount + Transfer;
                        Si.Amount = Si.Amount - Transfer;
                        if Si.Amount <= 0 then Arr[Ss] = nil; Hi = Hi - 1; end;
                        if Di.Amount >= MaxStack then Lo = Lo + 1; end;
                        task.wait(0.08);
                    end;
                end;
            end;
        end;
        return Moves;
    end;
    local function SortContainer(Container)
        local inv = FetchInv();
        local Src = inv and inv[Container];
        if type(Src) ~= 'table' then return; end;
        local N = #Src;
        if N == 0 then return; end;
        local Arr = {};
        for i = 1, N do Arr[i] = (type(Src[i]) == 'table' and Src[i]) or nil; end;
        local StackMoves = StackItems(Arr, N, Container);
        if StackMoves > 0 then
            task.wait(0.2);
            local Inv2 = FetchInv();
            if Inv2 and type(Inv2[Container]) == 'table' then
                local S2 = Inv2[Container];
                for i = 1, N do Arr[i] = (type(S2[i]) == 'table' and S2[i]) or nil; end;
            end;
        end;
        for i = 1, N do
            local BestI = i;
            local BestTp, BestNm, BestAmt = SortKey(Arr[i]);
            for j = i + 1, N do
                local Tp, Nm, Amt = SortKey(Arr[j]);
                if Tp < BestTp or (Tp == BestTp and Nm < BestNm) or (Tp == BestTp and Nm == BestNm and Amt < BestAmt) then
                    BestI = j; BestTp = Tp; BestNm = Nm; BestAmt = Amt;
                end;
            end;
            if BestI ~= i then
                FireInv(Container, BestI, nil, Container, i);
                Arr[i], Arr[BestI] = Arr[BestI], Arr[i];
                task.wait(0.08);
            end;
        end;
    end;
    Fallen.SortStorage = LPH_NO_VIRTUALIZE(function()
        if type(Fallen.Network) ~= 'function' then return; end;
        local inv = FetchInv();
        if not inv or not inv.Bench then return; end;
        task.spawn(function() SortContainer('Bench'); end);
    end);

    local BenchInfo;
    local CardDoors = { 'Yellow Keycard Door', 'Purple Keycard Door', 'Pink Keycard Door', 'Red Keycard Door', 'Black Keycard Door' };
    Fallen.ForceKeycardDoors = LPH_NO_VIRTUALIZE(function(Enabled)
        if not BenchInfo then pcall(function() BenchInfo = require(Modules:WaitForChild('BenchInfo', 5)); end); end;
        if not BenchInfo then return; end;
        for _, Name in next, CardDoors do
            local Door = BenchInfo[Name];
            if Door then Door.InteractDistance = Enabled and 3 or 0; end;
        end;
    end);

    local ARMOR_CATS = { Hat = 'head', Helmet = 'head', Face = 'face', Shirt = 'chest', Chestplate = 'chest', Gloves = 'gloves', Pants = 'legs', Kilt = 'legs', Boots = 'feet' };
    local ALL_TYPES = { All = true, Wetsuit = true };
    local function ArmorScore(Def, Mode)
        local R = Def and Def.Resistances;
        if not R then return 0; end;
        if Mode == 'Radiation' then return R.Radiation or 0; end;
        return ((R.Head and R.Head.Bullet) or 0) + ((R.Chest and R.Chest.Bullet) or 0) + ((R.Legs and R.Legs.Bullet) or 0);
    end;
    local function FreeToolbarSlot(inv)
        local Tb = inv.Toolbar;
        if type(Tb) ~= 'table' then return nil; end;
        for i = 1, 9 do
            local It = Tb[i];
            if It == nil or It == 0 or (type(It) == 'table' and not It.ID) then return i; end;
        end;
    end;
    local function EquipArmorSlot(Container, Slot, EquipArmor)
        if Container == 'Toolbar' then
            if EquipArmor then pcall(function() EquipArmor:Fire(Slot); end); task.wait(0.4); return; end;
            FireInv('Toolbar', Slot, 'QuickStack', false); task.wait(0.2); return;
        end;
        if EquipArmor then
            local Free = FreeToolbarSlot(FetchInv() or {});
            if not Free then return; end;
            FireInv(Container, Slot, nil, 'Toolbar', Free); task.wait(0.2);
            pcall(function() EquipArmor:Fire(Free); end); task.wait(0.4); return;
        end;
        FireInv(Container, Slot, 'QuickStack', false); task.wait(0.2);
    end;
    local AALast, AABusy = 0, false;
    Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
        if not Flags['AutoArmor'] or AABusy or not Items then return; end;
        local Now = os.clock();
        if Now - AALast < 2 then return; end;
        AALast = Now;
        local inv = FetchInv();
        if not inv then return; end;
        local Mode = Flags['AutoArmorMode'] or 'Damage';
        local PreferAll = Mode == 'Radiation';
        local WornPerCat, WornAll = {}, 0;
        local Char = Client.Character;
        if Char then
            for _, Part in next, Char:GetChildren() do
                local Aid = tostring(Part.Name):match('^Armor_(%d+)');
                if Aid then
                    local Def = Items[tonumber(Aid)];
                    if Def and Def.ArmorType then
                        local Sc = ArmorScore(Def, Mode);
                        if ALL_TYPES[Def.ArmorType] then
                            if Sc > WornAll then WornAll = Sc; end;
                        else
                            local Cat = ARMOR_CATS[Def.ArmorType];
                            if Cat and Sc > (WornPerCat[Cat] or 0) then WornPerCat[Cat] = Sc; end;
                        end;
                    end;
                end;
            end;
        end;
        local BestPerCat, BestAll = {}, nil;
        for _, CName in next, { 'Inventory', 'Toolbar' } do
            local Container = inv[CName];
            if type(Container) == 'table' then
                for Slot, Item in next, Container do
                    if type(Item) == 'table' and Item.ID then
                        local Def = Items[Item.ID];
                        if Def and Def.ArmorType then
                            local Sc = ArmorScore(Def, Mode);
                            if ALL_TYPES[Def.ArmorType] then
                                if not BestAll or Sc > BestAll.score then BestAll = { container = CName, slot = Slot, score = Sc }; end;
                            else
                                local Cat = ARMOR_CATS[Def.ArmorType];
                                if Cat and (not BestPerCat[Cat] or Sc > BestPerCat[Cat].score) then BestPerCat[Cat] = { container = CName, slot = Slot, score = Sc }; end;
                            end;
                        end;
                    end;
                end;
            end;
        end;
        local InvCtrl = Char and Char:FindFirstChild('InventoryController');
        local EquipArmor = InvCtrl and InvCtrl:FindFirstChild('EquipArmor');
        if not (type(Fallen.Network) == 'function' or EquipArmor) then return; end;
        AABusy = true;
        task.spawn(function()
            pcall(function()
                if PreferAll and BestAll then
                    if BestAll.score > WornAll then EquipArmorSlot(BestAll.container, BestAll.slot, EquipArmor); end;
                else
                    for Cat, B in next, BestPerCat do
                        if B.score > (WornPerCat[Cat] or -1) then EquipArmorSlot(B.container, B.slot, EquipArmor); end;
                    end;
                end;
            end);
            AABusy = false;
        end);
    end));
end;

do --// Exploits
    do --// Silent Walk
        local Sound;
        pcall(function() Sound = Modules and require(Modules:WaitForChild('SoundModule', 5)); end);
        if type(Sound) == 'table' then
            local function NameOf(s)
                if type(s) == 'table' and s.Name then return s.Name; end;
                if typeof(s) == 'Instance' then return s.Name; end;
                if type(s) == 'string' then return s; end;
            end;
            if type(Sound.ToggleFootstep) == 'function' then
                local ToggleFootstep = Sound.ToggleFootstep;
                Sound.ToggleFootstep = LPH_NO_VIRTUALIZE(function(...)
                    local Args = { ... };
                    local s = Args[3] or Args[2];
                    if Flags['SilentWalk'] and s then
                        local ok, r = pcall(function() return Sound:StopSound(s); end);
                        if not ok then return; end;
                        return r;
                    end;
                    local ok, r = pcall(ToggleFootstep, ...);
                    if not ok then return; end;
                    return r;
                end);
            end;
            if type(Sound.PlaySound) == 'function' then
                local PlaySound = Sound.PlaySound;
                Sound.PlaySound = LPH_NO_VIRTUALIZE(function(...)
                    local Args = { ... };
                    local s = Args[2];
                    if type(s) ~= 'table' and typeof(s) ~= 'Instance' and type(s) ~= 'string' then s = Args[1]; end;
                    if Flags['SilentWalk'] and NameOf(s) == 'WalkWater' then return; end;
                    return PlaySound(...);
                end);
            end;
            if type(Sound.ChangeSoundSpeed) == 'function' then
                local ChangeSoundSpeed = Sound.ChangeSoundSpeed;
                Sound.ChangeSoundSpeed = LPH_NO_VIRTUALIZE(function(...)
                    local Args = { ... };
                    local s = Args[2];
                    if type(s) ~= 'table' and typeof(s) ~= 'Instance' and type(s) ~= 'string' then s = Args[1]; end;
                    if Flags['SilentWalk'] and NameOf(s) == 'WalkWater' then return; end;
                    return ChangeSoundSpeed(...);
                end);
            end;
        end;
    end;

    do --// Card Noclip
        local NoclipParts = setmetatable({}, { __mode = 'k' });
        local function AddPart(Part)
            if Part:IsA('BasePart') then
                NoclipParts[Part] = true;
                Part.CanCollide = not Flags['CardNoclip'];
            end;
        end;
        local RocketWalls = Cache.Workspace:FindFirstChild('RocketFactoryPinkCardInvisWalls');
        if RocketWalls then
            for _, Part in next, RocketWalls:GetChildren() do AddPart(Part); end;
            RocketWalls.ChildAdded:Connect(AddPart);
        end;
        local Mon = Cache.Workspace:FindFirstChild('Monuments');
        if Mon then
            for _, Part in next, Mon:GetDescendants() do
                if Part:IsA('MeshPart') and Part.Name:find('FallenShippingContainer') then AddPart(Part); end;
            end;
            Mon.DescendantAdded:Connect(function(Part)
                if Part:IsA('MeshPart') and Part.Name:find('FallenShippingContainer') then AddPart(Part); end;
            end);
        end;
        local Last;
        Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
            local On = Flags['CardNoclip'] and true or false;
            if On == Last then return; end;
            Last = On;
            for Part in next, NoclipParts do
                if Part.Parent then Part.CanCollide = not On; else NoclipParts[Part] = nil; end;
            end;
        end));
    end;

    do --// Invincible Mini
        local SoundBlock = {
            EngineSound = true, CrashSound = true, GearSound = true,
            StartupSound = true, Shutoff = true, RotorWash = true,
        };
        local function IsFlycopterRemote(Inst)
            local A = Inst.Parent;
            while A and A ~= Game do
                if A.Name == 'Salvaged Flycopter' then return true; end;
                A = A.Parent;
            end;
            return false;
        end;
        local ThrowHash = '#\250)\215\028\001U\143\237}\154\218\231Cl-\015H\001\147';
        local function ThrowTargetHead()
            local Cam = Cache.Workspace.CurrentCamera or Camera;
            if not Cam then return nil; end;
            local CamCF = Cam.CFrame;
            local CamPos, CamLook = CamCF.Position, CamCF.LookVector;
            local BestHead, BestDot;
            for _, Player in next, Cache.Players:GetPlayers() do
                if Player ~= Client then
                    local Char = Player.Character;
                    local Head = Char and Char:FindFirstChild('Head');
                    local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
                    if Head and Hum and Hum.Health > 0 then
                        local Dir = Head.Position - CamPos;
                        local Mag = Dir.Magnitude;
                        if Mag > 0 then
                            local Dot = CamLook:Dot(Dir / Mag);
                            if Dot > 0.4 and (not BestDot or Dot > BestDot) then
                                BestDot, BestHead = Dot, Head;
                            end;
                        end;
                    end;
                end;
            end;
            return BestHead and BestHead.Position;
        end;
        local LastLookAt, LastLookPitch = 0, nil;
        local function NormalizePitch(P)
            P = math.clamp(P, -1.5, 1.5);
            local A = math.max(math.abs(P), 1.0E-4);
            return P < 0 and -A or A;
        end;
        Hooks:Create(NewInstance('RemoteEvent').FireServer, LPH_NO_VIRTUALIZE(function(Old, self, ...)
            if not CheckCaller() and typeof(self) == 'Instance' and self.Name == 'Look' then
                if Flags['Underground'] then
                    local Args = table.pack(...);
                    Args[1] = -1.4;
                    return Old(self, table.unpack(Args, 1, Args.n));
                end;
                if Flags['AAEnabled'] then
                    return Old(self, (-(ToNumber(Flags['AAPitch']) or -90) / 90) * 0.79, 0);
                end;
            end;

            if Flags['ThrowThroughWalls'] and not CheckCaller()
                and typeof(self) == 'Instance' and self:IsA('RemoteEvent') then
                local Args = table.pack(...);
                local IsThrow = false;
                for I = 1, Args.n do if Args[I] == ThrowHash then IsThrow = true; break; end; end;
                if IsThrow then
                    local HeadPos = ThrowTargetHead();
                    if HeadPos then
                        for I = 1, Args.n do
                            if typeof(Args[I]) == 'CFrame' then
                                Args[I] = NewCFrame(HeadPos + NewVector3(0, 3, 0)) * CFrame.Angles(0, 0, -1.5707963267948966);
                                return Old(self, table.unpack(Args, 1, Args.n));
                            end;
                        end;
                    end;
                end;
            end;

            if not CheckCaller() and typeof(self) == 'Instance' and self:IsA('RemoteEvent') then
                local Name = self.Name;
                if (Name == 'ReplicateEffect' or Name == 'ReplicateHealth') and IsFlycopterRemote(self) then
                    local Action = (...);
                    if Name == 'ReplicateEffect' and SoundBlock[Action] and (Flags['InvincibleMini'] or Flags['RemoveFlycopterSound']) then return; end;
                    if Name == 'ReplicateHealth' and Action == 'TakeDamage' and (Flags['InvincibleMini'] or Flags['RemoveFlycopterDamage']) then return; end;
                end;
            end;
            return Old(self, ...);
        end)):Hook();

        if HookMetaMethod and GetNamecallMethod and not Fallen.LookPitchNamecallHooked then
            Fallen.LookPitchNamecallHooked = true;
            local OldNamecall;
            OldNamecall = HookMetaMethod(Game, '__namecall', LPH_NO_VIRTUALIZE(function(self, ...)
                local Method = GetNamecallMethod();
                if Method == 'GetAttribute' and not CheckCaller() then
                    if (...) == 'IsSwim'
                        and Flags['RemoveShootRestrictions']
                        and Fallen.CallerHas('ViewmodelController')
                    then
                        return false;
                    end;
                end;
                if Method == 'FireServer'
                    and not CheckCaller()
                    and typeof(self) == 'Instance'
                    and self.Name == 'Look'
                then
                    if Flags['Underground'] then
                        local Args = table.pack(...);
                        Args[1] = -1.4;
                        return OldNamecall(self, table.unpack(Args, 1, Args.n));
                    end;
                    if Flags['AAEnabled'] or Fallen.DesyncEnabled then
                        local Args = table.pack(...);
                        Args[1] = (-(ToNumber(Flags['AAPitch']) or -90) / 90) * 0.79;
                        Args[2] = 0;
                        return OldNamecall(self, table.unpack(Args, 1, Args.n));
                    end;
                end;
                return OldNamecall(self, ...);
            end));
        end;

        if HookMetaMethod and not Fallen.SeatIndexHooked then
            Fallen.SeatIndexHooked = true;
            local OldIndex;
            OldIndex = HookMetaMethod(Game, '__index', LPH_NO_VIRTUALIZE(function(self, Property)
                if Property == 'SeatPart'
                    and Flags['RemoveShootRestrictions']
                    and not CheckCaller()
                    and Fallen.CallerHas('ViewmodelController')
                then
                    return nil;
                end;
                return OldIndex(self, Property);
            end));
        end;

        task.spawn(LPH_NO_VIRTUALIZE(function()
            while task.wait(0.05) do
                if not (Flags['AAEnabled'] or Fallen.DesyncEnabled) then continue; end;
                local Char = Client.Character;
                if not Char then continue; end;
                local TorsoController = Char:FindFirstChild('TorsoController');
                local LookRemote = TorsoController and TorsoController:FindFirstChild('Look');
                if not LookRemote then continue; end;
                local Now = Tick();
                if Now - LastLookAt < 0.15 then continue; end;
                local Pitch = NormalizePitch((-(ToNumber(Flags['AAPitch']) or -90) / 90) * 0.79);
                if not Pitch then continue; end;
                if LastLookPitch and math.abs(Pitch - LastLookPitch) < 0.017453292519943295 then continue; end;
                Fallen.FireRemote(LookRemote, Pitch, 0);
                LastLookAt, LastLookPitch = Now, Pitch;
            end;
        end));
    end;

    do --// Hazards
        local Store = { Turret = {}, Fire = {}, Spike = {} };
        local FLAG = { Turret = 'DisableShotgunTurrets', Fire = 'DisableFireDamage', Spike = 'DisableSpikeDamage' };
        local function Classify(Inst)
            if not Inst:IsA('BasePart') then return nil; end;
            local N = Inst.Name;
            if N == 'DamagePart' then return 'Spike'; end;
            local P = Inst.Parent;
            if N == 'TouchCollision' and P and P.Name == 'Shotgun Turret' then return 'Turret'; end;
            if N == 'Collision' and P and P.Name == 'FirePart' then return 'Fire'; end;
            return nil;
        end;
        local function Remove(Kind, Inst)
            local S = Store[Kind];
            if S[Inst] then return; end;
            S[Inst] = Inst.Parent;
            Inst.Destroying:Once(function() S[Inst] = nil; end);
            pcall(function() Inst.Parent = Cache.CoreGui; end);
        end;
        local function Restore(Kind)
            local S = Store[Kind];
            for Part, Parent in next, S do
                if Part and Parent and Part.Parent == Cache.CoreGui then
                    pcall(function() Part.Parent = Parent; end);
                end;
            end;
            table.clear(S);
        end;
        local function Scan(Kind)
            for _, Inst in next, Cache.Workspace:GetDescendants() do
                if Classify(Inst) == Kind then Remove(Kind, Inst); end;
            end;
        end;
        Cache.Workspace.DescendantAdded:Connect(LPH_NO_VIRTUALIZE(function(Inst)
            local Kind = Classify(Inst);
            if Kind and Flags[FLAG[Kind]] then Remove(Kind, Inst); end;
        end));
        local Last = {};
        Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
            for Kind, Flag in next, FLAG do
                local On = Flags[Flag] and true or false;
                if On ~= Last[Kind] then
                    Last[Kind] = On;
                    if On then Scan(Kind); else Restore(Kind); end;
                end;
            end;
        end));
    end;
end;

do --// Instant Loot
    local Scanned = false;
    Fallen.ScanLootFuncs = LPH_NO_VIRTUALIZE(function()
        if Scanned or #Fallen.StackFuncs > 0 then return Fallen.StackFuncs; end;
        if type(getgc) ~= 'function' or not debug.getconstants or not debug.setconstant then
            return Fallen.StackFuncs;
        end;
        Scanned = true;
        for _, Function in next, getgc(false) do
            if type(Function) == 'function'
                and (type(islclosure) ~= 'function' or islclosure(Function))
                and (type(isexecutorclosure) ~= 'function' or not isexecutorclosure(Function))
            then
                local ok, Consts = pcall(debug.getconstants, Function);
                if ok and type(Consts) == 'table' and Consts[1] == 'ArmorEquip' and Consts[5] == 'GetAttribute' then
                    Fallen.StackFuncs[#Fallen.StackFuncs + 1] = Function;
                end;
            end;
        end;
        return Fallen.StackFuncs;
    end);
end;

do --// Auto Upgrade
    local Remote = "NM\182\1\154\155j\149\231\163\4\179F\180\232\247\208\7\221\217";
    local Hash = "\223\155\187BG2\179\190\204\146\219\194<\1c\152\5\141:?";
    local BGrade = { Wood = 1, Stone = 2, Metal = 3, Steel = 4 };
    local AllowedBuildings = {
        ['Wall'] = true, ['Half Wall'] = true, ['Low Wall'] = true, ['Doorway'] = true,
        ['Window'] = true, ['Foundation'] = true, ['Floor'] = true, ['Triangle Floor'] = true,
        ['Wall Frame'] = true, ['Floor Frame'] = true, ['Triangle Floor Frame'] = true,
        ['L-Shaped Stairs'] = true, ['U-Shaped Stairs'] = true, ['Foundation Steps'] = true,
        ['Triangle Foundation'] = true,
    };
    local Bases = Cache.Workspace:FindFirstChild('Bases');
    if Bases then
        Bases.DescendantAdded:Connect(LPH_NO_VIRTUALIZE(function(Value)
            if not (Flags['AutoUpgrade'] and AllowedBuildings[Value.Name]) then return; end;
            local Char = Client.Character;
            if not (Char and Char:FindFirstChild('Blueprint')) then return; end;
            if type(Fallen.Network) ~= 'function' then return; end;
            local Grade = BGrade[Flags['AutoUpgradeMaterial']];
            if not Grade then return; end;
            task.spawn(function()
                if not Value.PrimaryPart then
                    local StartTime = Tick();
                    repeat task.wait(); until Value.PrimaryPart or (Tick() - StartTime) > 2;
                end;
                local Main = Value.PrimaryPart;
                if not (Main and Value.Parent) then return; end;
                local Cam = Cache.Workspace.CurrentCamera or Camera;
                if (Main.Position - Cam.CFrame.Position).Magnitude >= (ToNumber(Flags['AutoUpgradeDistance']) or 20) then return; end;
                pcall(Fallen.Net, 'Fire', Remote, Hash, Value, Grade);
            end);
        end));
    end;
end;

do --// Flycopter Mods
    local CmdRate = NewVector3(0.7853981852531433, 0.6981316804885864, 1.0471975803375244);
    local Turning = NewVector3(0.7853981852531433, 2, 1.0471975803375244);
    local Last = 0;
    local FlyCache = {};
    local FlyHooked = false;
    local function FlycopterSeat()
        local Char = Client.Character;
        local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
        local Seat = Hum and Hum.SeatPart;
        if Seat and Seat:FindFirstAncestor('Salvaged Flycopter') then return Seat; end;
        return nil;
    end;
    local function ApplyFlyFlags()
        local Tables = FlyCache;
        if #Tables == 0 then return; end;
        local Turn = Flags['InstantTurn'];
        local Fast = Flags['FastMini'];
        local FFly = Flags['FastFly'];
        local LessDrag = Flags['LessFlycopterDrag'];
        local NoMaxAlt = Flags['RemoveMaxAltitude'];
        local InstantStart = Flags['InstantStartFlycopter'];
        local LevelRoll = Flags['LevelRoll'];
        for _, T in next, Tables do
            if Turn then
                T.cmdSmoothingTau = 0;
                T.cmdRate = Turning;
            else
                T.cmdSmoothingTau = 1;
                T.cmdRate = CmdRate;
            end;
            if Fast or FFly then
                T.planarDragPerMass = 0.4;
                T.verticalDragPerMass = 0.3;
                T.collectiveAuthority = 0.4;
            else
                T.planarDragPerMass = 1.8;
                T.verticalDragPerMass = 0.8;
                T.collectiveAuthority = 0.08;
            end;
            if LessDrag then
                T.planarDragPerMass = math.min(T.planarDragPerMass or 1.8, 0.1);
                T.verticalDragPerMass = math.min(T.verticalDragPerMass or 0.8, 0.05);
            end;
            if NoMaxAlt then T.maxAltitude = 10000; end;
            if InstantStart then T.engineStartupTime = 0.5; end;
            if LevelRoll then
                T.maxTorquePerMass = T.maxTorquePerMass or 50;
            end;
        end;
    end;
    local function TryFlySettingsHook()
        if FlyHooked then return; end;
        if not Settings or type(Settings.GetSetting) ~= 'function' then return; end;
        FlyHooked = true;
        local OldGet = Settings.GetSetting;
        local Info = debug and debug.info;
        if type(Info) ~= 'function' or type(debug.getupvalues) ~= 'function' then return; end;
        Settings.GetSetting = function(SettingName, ...)
            if #FlyCache == 0 then
                local Src = Info(2, 's');
                if type(Src) == 'string' and Src:find('PilotClient', 1, true) then
                    local Caller = Info(2, 'f');
                    if Caller then
                        for _, V in next, debug.getupvalues(Caller) do
                            if type(V) == 'table'
                                and rawget(V, 'cmdRate') ~= nil
                                and not table.find(FlyCache, V) then
                                FlyCache[#FlyCache + 1] = V;
                                ApplyFlyFlags();
                            end;
                        end;
                        if #FlyCache > 0 then
                            Settings.GetSetting = OldGet;
                        end;
                    end;
                end;
            end;
            return OldGet(SettingName, ...);
        end;
    end;
    TryFlySettingsHook();
    -- do --// Teleport Flycopter
    --     Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
    --         if not Flags['TeleportFlycopter'] then return; end;
    --         local Fly = IsInFlycopter();
    --         if not Fly then return; end;
    --         local Target = Fallen.Target;
    --         local Char = Target and Target.Char;
    --         local Root = Char and Char:FindFirstChild('HumanoidRootPart');
    --         if not Root then return; end;
    --         local Seat = Fly:FindFirstChildWhichIsA('VehicleSeat');
    --         if Seat and Seat.Occupant then
    --             local HRP = Seat.Occupant.Parent and Seat.Occupant.Parent:FindFirstChild('HumanoidRootPart');
    --             if HRP then
    --                 HRP.CFrame = NewCFrame(Root.Position + NewVector3(0, 10, 0));
    --             end;
    --         end;
    --     end));
    -- end;
    do --// Fast Boat
        Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
            if not Flags['FastBoat'] then return; end;
            local Char = Client.Character;
            local Hum = Char and Char:FindFirstChildOfClass('Humanoid');
            local Seat = Hum and Hum.SeatPart;
            local Boat = Seat and Seat:FindFirstAncestorOfClass('Model');
            if not Boat then return; end;
            local Root = Boat:FindFirstChild('HumanoidRootPart') or Boat.PrimaryPart;
            if Root then
                local Velocity = Root.AssemblyLinearVelocity;
                if Velocity.Magnitude > 0 then
                    Root.AssemblyLinearVelocity = Velocity.Unit * math.max(Velocity.Magnitude, 80);
                end;
            end;
        end));
    end;
end;

-- do --// XRay
    -- local XRayFolders = { 'Bases', 'Monuments', 'Trees', 'Nodes', 'Arenas' };
    -- local XRayPieces = {
        -- ['Doorway'] = true, ['Floor'] = true, ['Floor Frame'] = true, ['Foundation'] = true,
        -- ['Foundation Steps'] = true, ['Half Wall'] = true, ['L-Shaped Stairs'] = true, ['Low Wall'] = true,
        -- ['Triangle Floor'] = true, ['Triangle Floor Frame'] = true, ['Triangle Foundation'] = true,
        -- ['U-Shaped Stairs'] = true, ['Wall'] = true, ['Wall Frame'] = true, ['Window'] = true,
    -- };
    -- local XRayApplied = {};
    -- local XRayConns = {};
    -- local XRayLastKey, XRayLastTransparency = '', nil;
    -- local XRayNext = 0;

    -- local function XRayWanted(Part, Category)
        -- if not Part:IsA('BasePart') then return false; end;
        -- if Category == 'Bases' then
            -- local Parent = Part.Parent;
            -- return Part:IsA('MeshPart') and Part.Name == 'Detail' and Parent ~= nil and XRayPieces[Parent.Name] == true;
        -- end;
        -- return true;
    -- end;

    -- local function XRayApply(Part, Transparency)
        -- if XRayApplied[Part] == nil then XRayApplied[Part] = Part.Transparency; end;
        -- if Part.Transparency ~= Transparency then Part.Transparency = Transparency; end;
    -- end;

    -- local function XRayRestore()
        -- for Part, Original in next, XRayApplied do
            -- if Part and Part.Parent then
                -- pcall(function() Part.Transparency = Original; end);
            -- end;
        -- end;
        -- table.clear(XRayApplied);
    -- end;

    -- local function XRayDisconnect()
        -- for _, Conn in next, XRayConns do
            -- if typeof(Conn) == 'RBXScriptConnection' then Conn:Disconnect(); end;
        -- end;
        -- table.clear(XRayConns);
    -- end;

    -- local function XRayRebuild(Selected, Transparency)
        -- XRayDisconnect();
        -- XRayRestore();
        -- for _, Name in next, XRayFolders do
            -- if Selected[Name] then
                -- local Folder = Cache.Workspace:FindFirstChild(Name);
                -- if Folder then
                    -- for _, Part in next, Folder:GetDescendants() do
                        -- if XRayWanted(Part, Name) then XRayApply(Part, Transparency); end;
                    -- end;
                    -- XRayConns[#XRayConns + 1] = Folder.DescendantAdded:Connect(LPH_NO_VIRTUALIZE(function(Part)
                        -- if Flags['XRay'] ~= true then return; end;
                        -- task.wait(0.5);
                        -- if Flags['XRay'] ~= true or not Part.Parent then return; end;
                        -- if XRayWanted(Part, Name) then
                            -- XRayApply(Part, ToNumber(Flags['XRayTransparency']) or 0.5);
                        -- end;
                    -- end));
                -- end;
            -- end;
        -- end;
    -- end;

    -- Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
        -- local On = Flags['XRay'] == true;
        -- if not On and XRayLastKey == '' then return; end;
        -- local Now = Tick();
        -- if Now < XRayNext then return; end;
        -- XRayNext = Now + 0.25;

        -- local Transparency = ToNumber(Flags['XRayTransparency']) or 0.5;
        -- local Selected, Key = {}, '';
        -- if On then
            -- local List = Flags['XRayTargets'];
            -- if type(List) == 'table' then
                -- for _, Name in next, List do
                    -- if type(Name) == 'string' then Selected[Name] = true; end;
                -- end;
            -- end;
            -- for _, Name in next, XRayFolders do
                -- if Selected[Name] then Key = Key .. Name .. ','; end;
            -- end;
        -- end;
        -- if Key == XRayLastKey and Transparency == XRayLastTransparency then return; end;
        -- local KeyChanged = Key ~= XRayLastKey;
        -- XRayLastKey, XRayLastTransparency = Key, Transparency;

        -- if Key == '' then
            -- XRayDisconnect();
            -- XRayRestore();
            -- return;
        -- end;
        -- if KeyChanged then
            -- XRayRebuild(Selected, Transparency);
        -- else
            -- for Part in next, XRayApplied do
                -- if Part and Part.Parent and Part.Transparency ~= Transparency then
                    -- Part.Transparency = Transparency;
                -- end;
            -- end;
        -- end;
    -- end));
-- end;
rconsoleprint("Exploits loaded\n");
do --// ESP
    local AimingAnimationId    = 'rbxassetid://10982316984';
    local HealingAnimationIds  = { ['rbxassetid://14860445359'] = true, ['rbxassetid://2529243689'] = true };
    local TextFont             = (Draw and Draw.Fonts and Draw.Fonts.SmallestPixel) or Font.new("rbxasset://fonts/families/Roboto.json", Enum.FontWeight.Regular);
    local White                = Color3.new(1, 1, 1);
    local Black                = Color3.new(0, 0, 0);
    local EspHealthLow         = Color3.fromRGB(200, 0, 0);
    local EspHealthMid         = Color3.fromRGB(200, 200, 0);
    local EspHealthHigh        = Color3.fromRGB(0, 200, 0);
    local EspFlagStatus        = Color3.fromRGB(240, 0, 0);

    local BoxCorners = {
        Vector3.new(-1, -1, -1), Vector3.new(-1, -1,  1),
        Vector3.new(-1,  1, -1), Vector3.new(-1,  1,  1),
        Vector3.new( 1, -1, -1), Vector3.new( 1, -1,  1),
        Vector3.new( 1,  1, -1), Vector3.new( 1,  1,  1),
    };

    local BoxEdges = {
        {1,2},{1,3},{1,5},{2,4},{2,6},{3,4},
        {3,7},{4,8},{5,6},{5,7},{6,8},{7,8},
    };

    local NearZ = 0.5;
    local BoxWorlds = table.create(8);
    local BoxDepths = table.create(8);
    local MaxPartDistFromHrpSq = 8 * 8;

    local ChamsIgnore = {
        ["HumanoidRootPart"] = true;
        ["Hitbox"] = true;
        ["FakeHead"] = true;
        ["FaceHitBox"] = true;
        ["HeadHB"] = true;
        ["HeadTopHitBox"] = true;
        ["PlayerCollision"] = true;
    };

    local function IsHairPart(Part)
        local Accessory = Part:FindFirstAncestorOfClass('Accessory');
        if not Accessory then return false; end;
        if Accessory.AccessoryType == Enum.AccessoryType.Hair then return true; end;
        return string.find(string.lower(Accessory.Name), 'hair') ~= nil;
    end;

    local SkeletonJoints = {
        { 'Head', 'UpperTorso' },
        { 'UpperTorso', 'LowerTorso' },
        { 'UpperTorso', 'LeftUpperArm' },
        { 'LeftUpperArm', 'LeftLowerArm' },
        { 'LeftLowerArm', 'LeftHand' },
        { 'UpperTorso', 'RightUpperArm' },
        { 'RightUpperArm', 'RightLowerArm' },
        { 'RightLowerArm', 'RightHand' },
        { 'LowerTorso', 'LeftUpperLeg' },
        { 'LeftUpperLeg', 'LeftLowerLeg' },
        { 'LeftLowerLeg', 'LeftFoot' },
        { 'LowerTorso', 'RightUpperLeg' },
        { 'RightUpperLeg', 'RightLowerLeg' },
        { 'RightLowerLeg', 'RightFoot' },
    };

    local SkeletonNodes = {};
    for Index = 1, #SkeletonJoints do
        SkeletonNodes[SkeletonJoints[Index][1]] = true;
        SkeletonNodes[SkeletonJoints[Index][2]] = true;
    end;

    Entities = {
        Main = {
            Cache = {};
            Functions = {};
        };
        PlayerCache = {};
        AICache = {};
        Global = {};
        Flags = Flags;

        Camera = Camera;
        CanRender = true;
        Loaded = false;

        FPS = 60;
        FadeSpeed = 8;
        MaxDistance = 1500;
        TextSize = 9;

        LastStep = 0;
        Overlay = nil;

        Players = {};
        PlayersIndex = 0;

        Connections = {};
    };

    Entities.__index = Entities;
    Entities.Main.Functions.__index = Entities.Main.Functions;

    local Holder;
    local ItemCache = {};
    local LosParams;

    local function ResolveStatusFolder(Player)
        local PlayersFolder = ReplicatedStorageSvc and ReplicatedStorageSvc:FindFirstChild("Players");
        local PlayerFolder = PlayersFolder and PlayersFolder:FindFirstChild(Player.Name);
        return PlayerFolder and PlayerFolder:FindFirstChild("Status");
    end;

    local ModeratorRoleGroupId = 1154360;
    local TrialModeratorIds = {
        [4619800148] = "Trial Moderator",
        [113179883] = "Trial Moderator",
        [1771300283] = "Trial Moderator",
        [1077540175] = "Trial Moderator",
        [3320377356] = "Trial Moderator",
        [3508020028] = "Trial Moderator",
        [3122439095] = "Trial Moderator",
        [3034556584] = "Trial Moderator",
        [886544546] = "Trial Moderator",
        [1616925260] = "Trial Moderator",
        [165053216] = "Trial Moderator",
        [1992294235] = "Trial Moderator",
        [971641336] = "Trial Moderator",
    };
    local FlaggedModeratorRoles = {
        ["OG"] = true,
        ["Game Tester"] = true,
        ["Game Moderator"] = true,
        ["Developers"] = true,
        ["Lead Developer"] = true,
        ["Co-Founder"] = true,
        ["Founder"] = true,
        ["Trial Moderator"] = true,
    };

    local function ComputeModerator(Player)
        if typeof(Player) ~= "Instance" or not Player:IsA("Player") or Player == Client then
            return false;
        end;
        if TrialModeratorIds[Player.UserId] then
            return true;
        end;
        local Success, Role = pcall(function()
            return Player:GetRoleInGroup(ModeratorRoleGroupId);
        end);
        if Success and FlaggedModeratorRoles[Role] then
            return true;
        end;
        return false;
    end;

    local function ComputeStats(Player)
        local Status = ResolveStatusFolder(Player);
        if not Status then return 0, 0, 0; end;
        local Journey = Status:FindFirstChild("Journey");
        local Statistics = Journey and Journey:FindFirstChild("Statistics");
        local UAC = Status:FindFirstChild("UAC");
        local Reports = UAC and UAC:FindFirstChild("Reports");
        local GV = Status:FindFirstChild("GameplayVariables");
        local Combat = GV and GV:FindFirstChild("Combat");

        local Kills = Statistics and math.max(tonumber(Statistics:GetAttribute("Kills")) or 0, 0) or 0;
        local Deaths = Statistics and math.max(tonumber(Statistics:GetAttribute("Deaths")) or 0, 0) or 0;
        local Ratio = Deaths > 0 and (Kills / Deaths) or Kills;
        local ReportAmount = Reports and math.max(tonumber(Reports:GetAttribute("Amount")) or 0, 0) or 0;
        local Headshots = Combat and math.max(tonumber(Combat:GetAttribute("Headshots")) or 0, 0) or 0;
        local Bodyshots = Combat and math.max(tonumber(Combat:GetAttribute("Bodyshots")) or 0, 0) or 0;
        local Total = Headshots + Bodyshots;
        local HSR = Total > 0 and (Headshots / Total) or 0;
        return Ratio, HSR, ReportAmount;
    end;

    local BoxMath = LPH_NO_VIRTUALIZE(function(Parts, RootPart)
        if not Parts then
            return nil, nil, false;
        end;

        local MinX, MinY = math.huge, math.huge;
        local MaxX, MaxY = -math.huge, -math.huge;
        local AnyFront = false;
        local Cam = Camera;
        local ToVP = Cam.WorldToViewportPoint;

        local HrpPos = RootPart and RootPart.Position;

        for Index = 1, #Parts do
            local Part = Parts[Index];
            if not Part.Parent then continue; end;
            if Part.Transparency >= 1 then continue; end;
            if HrpPos then
                local PP = Part.Position;
                local Dpx = PP.X - HrpPos.X;
                local Dpy = PP.Y - HrpPos.Y;
                local Dpz = PP.Z - HrpPos.Z;
                if Dpx * Dpx + Dpy * Dpy + Dpz * Dpz > MaxPartDistFromHrpSq then
                    continue;
                end;
            end;

            local CF = Part.CFrame;
            local Size = Part.Size;
            local Hx = Size.X * 0.5;
            local Hy = Size.Y * 0.5;
            local Hz = Size.Z * 0.5;
            local px, py, pz, r00, r01, r02, r10, r11, r12, r20, r21, r22 = CF:GetComponents();

            for _, Corner in next, BoxCorners do
                local cx, cy, cz = Corner.X * Hx, Corner.Y * Hy, Corner.Z * Hz;
                local Wpos = Vector3.new(
                    px + r00 * cx + r01 * cy + r02 * cz,
                    py + r10 * cx + r11 * cy + r12 * cz,
                    pz + r20 * cx + r21 * cy + r22 * cz
                );
                local P = ToVP(Cam, Wpos);
                if P.Z > NearZ then
                    AnyFront = true;
                    local X, Y = P.X, P.Y;
                    if X < MinX then MinX = X; end;
                    if Y < MinY then MinY = Y; end;
                    if X > MaxX then MaxX = X; end;
                    if Y > MaxY then MaxY = Y; end;
                end;
            end;
        end;

        if not AnyFront then
            return nil, nil, false;
        end;

        local VP = Cam.ViewportSize;
        if MaxX < 0 or MaxY < 0 or MinX > VP.X or MinY > VP.Y then
            return nil, nil, false;
        end;

        return Vector2.new(MinX, MinY), Vector2.new(MaxX - MinX, MaxY - MinY), true;
    end);

    local FarBoxDistanceSq = 650 * 650;
    local FastRootBox = LPH_NO_VIRTUALIZE(function(RootPart, DistSq)
        if not RootPart or DistSq < FarBoxDistanceSq then return nil, nil, false, false; end;
        local Cam = Camera;
        local ToVP = Cam.WorldToViewportPoint;
        local Pos = RootPart.Position;
        local Top = ToVP(Cam, Pos + NewVector3(0, 3.2, 0));
        local Bottom = ToVP(Cam, Pos - NewVector3(0, 2.8, 0));
        if Top.Z <= NearZ or Bottom.Z <= NearZ then return nil, nil, false, true; end;
        local Height = math.abs(Bottom.Y - Top.Y);
        if Height < 4 then Height = 4; end;
        local Width = math.max(2, Height * 0.45);
        local X = (Top.X + Bottom.X) * 0.5 - Width * 0.5;
        local Y = math.min(Top.Y, Bottom.Y);
        local VP = Cam.ViewportSize;
        if X + Width < 0 or Y + Height < 0 or X > VP.X or Y > VP.Y then return nil, nil, false, true; end;
        return Vector2.new(X, Y), Vector2.new(Width, Height), true, true;
    end);

    local SkeletonTorsoLift = NewVector3(0, 0.4, 0);

    local BonePos = LPH_NO_VIRTUALIZE(function(BodyParts, Name)
        local P = BodyParts[Name];
        if not P or not P.Parent then return; end;
        if Name == 'UpperTorso' then return P.Position + SkeletonTorsoLift; end;
        return P.Position;
    end);

    local function DestroySkeleton(Render)
        local Skeleton = Render.Skeleton;
        if not Skeleton then return; end;
        for _, Item in next, Skeleton do
            Item.Outline:Remove();
            Item.Fill:Remove();
        end;
        Render.Skeleton = nil;
    end;

    local function BuildSkeleton(Render, Char)
        DestroySkeleton(Render);
        if not Char or not Char:IsA('Model') then return; end;

        local Skel = table.create(#SkeletonJoints);

        for Index = 1, #SkeletonJoints do
            local Outline = NewDrawing('Line');
            Outline.Visible = false;
            Outline.Color = Black;
            Outline.Thickness = 3;
            Outline.Transparency = 1;
            Outline.ZIndex = 1;
            local Fill = NewDrawing('Line');
            Fill.Visible = false;
            Fill.Color = White;
            Fill.Thickness = 1;
            Fill.Transparency = 1;
            Fill.ZIndex = 2;
            Skel[Index] = { Outline = Outline, Fill = Fill, Bone = SkeletonJoints[Index] };
        end;

        Render.Skeleton = Skel;
    end;

    local function DestroyGlow(Render)
        local Glow = Render.Chams and Render.Chams.GlowChr;
        if Glow then
            Glow:Destroy();
            Render.Chams.GlowChr = nil;
        end;
    end;

    local function BuildParticleGlow(GlowChr, Char, GlowColor)
        local ColorSeq = ColorSequence.new(GlowColor);
        local TransparencyCurve = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.6),
            NumberSequenceKeypoint.new(0.3, 0.75),
            NumberSequenceKeypoint.new(1, 1),
        });
        local SizeCurve = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.45),
            NumberSequenceKeypoint.new(1, 1.15),
        });

        for _, Child in next, Char:GetChildren() do
            if Child:IsA('BasePart') and Child.Transparency < 1 and Child.LocalTransparencyModifier < 1 and not ChamsIgnore[Child.Name] then
                local Ok, Anchor = pcall(function()
                    return Child:Clone();
                end);
                if not Ok or typeof(Anchor) ~= 'Instance' or not Anchor:IsA('BasePart') then
                    if typeof(Anchor) == 'Instance' then pcall(function() Anchor:Destroy(); end); end;
                    continue;
                end;
                Anchor.Parent = GlowChr;
                Anchor:ClearAllChildren();
                Anchor.CanCollide = false;
                Anchor.CanQuery = false;
                Anchor.CanTouch = false;
                Anchor.Massless = true;
                Anchor.Transparency = 1;
                if Anchor:IsA('MeshPart') then
                    Anchor.TextureID = '';
                end;

                local Weld = Instance.new('WeldConstraint');
                Weld.Part0 = Anchor;
                Weld.Part1 = Child;
                Weld.Parent = Anchor;

                local Emitter = Instance.new('ParticleEmitter');
                Emitter.Texture = 'rbxasset://textures/particles/smoke_main.dds';
                Emitter.Color = ColorSeq;
                Emitter.Transparency = TransparencyCurve;
                Emitter.Size = SizeCurve;
                Emitter.LightEmission = 1;
                Emitter.LightInfluence = 0;
                Emitter.Lifetime = NumberRange.new(0.4);
                Emitter.Rate = 35;
                Emitter.Speed = NumberRange.new(0);
                Emitter.SpreadAngle = Vector2.new(180, 180);
                Emitter.RotSpeed = NumberRange.new(-30, 30);
                Emitter.EmissionDirection = Enum.NormalId.Top;
                Emitter.Drag = 5;
                Emitter.Parent = Anchor;
            end;
        end;
    end;

    local function BuildNeonGlow(GlowChr, Char, GlowColor)
        for _, Child in next, Char:GetDescendants() do
            if Child:IsA('BasePart') and Child.Transparency < 1 and Child.LocalTransparencyModifier < 1 and not ChamsIgnore[Child.Name] and not IsHairPart(Child) then
                local Ok, Shell = pcall(function()
                    return Child:Clone();
                end);
                if not Ok or typeof(Shell) ~= 'Instance' or not Shell:IsA('BasePart') then
                    if typeof(Shell) == 'Instance' then pcall(function() Shell:Destroy(); end); end;
                    continue;
                end;
                Shell.Parent = GlowChr;
                Shell:ClearAllChildren();
                Shell.CanCollide = false;
                Shell.CanQuery = false;
                Shell.CanTouch = false;
                Shell.Massless = true;
                Shell.CastShadow = false;
                Shell.Material = Enum.Material.Neon;
                Shell.Color = GlowColor;
                Shell.Transparency = 0.4;
                Shell.Size = Shell.Size + Vector3.new(0.2, 0.2, 0.2);
                if Shell:IsA('MeshPart') then
                    Shell.TextureID = '';
                    pcall(function() Shell.RenderFidelity = Enum.RenderFidelity.Performance; end);
                end;

                local Weld = Instance.new('WeldConstraint');
                Weld.Part0 = Shell;
                Weld.Part1 = Child;
                Weld.Parent = Shell;
            end;
        end;
    end;

    local function BuildGlow(Render, Char, GlowColor, Style)
        DestroyGlow(Render);
        if not Char or not Char:IsA('Model') then return; end;

        local GlowChr = Instance.new('Model');
        GlowChr.Parent = Cache.Workspace;

        if Style == 'Neon' then
            BuildNeonGlow(GlowChr, Char, GlowColor);
            else
            BuildParticleGlow(GlowChr, Char, GlowColor);
        end;

        Render.Chams.GlowChr = GlowChr;
    end;

    local function DestroyChams(Render)
        local Chams = Render.Chams;
        if not Chams then return; end;
        if Chams.ChamsChr then Chams.ChamsChr:Destroy(); end;
        if Chams.Visible then Chams.Visible:Destroy(); end;
        if Chams.Hidden then Chams.Hidden:Destroy(); end;
        if Chams.AdornChr then Chams.AdornChr:Destroy(); end;
        DestroyGlow(Render);
        Chams.ChamsChr = nil;
        Chams.Visible = nil;
        Chams.Hidden = nil;
        Chams.AdornChr = nil;
        Chams.Adorns = nil;
    end;

    local function BuildChams(Render, Char)
        DestroyChams(Render);
        if not Char or not Char:IsA('Model') then return; end;

        local ChamsChr = Instance.new('Model');
        ChamsChr.Parent = Cache.Workspace;
        local ClonedCount = 0;

        local function CloneTo(Part)
            if typeof(Part) ~= 'Instance' or not Part:IsA('BasePart') then return; end;
            local Ok, Cloned = pcall(function()
                return Part:Clone();
            end);
            if not Ok or typeof(Cloned) ~= 'Instance' or not Cloned:IsA('BasePart') then
                if typeof(Cloned) == 'Instance' then pcall(function() Cloned:Destroy(); end); end;
                return;
            end;
            Cloned.Parent = ChamsChr;
            for _, Sub in next, Cloned:GetChildren() do
                if not Sub:IsA('DataModelMesh') then Sub:Destroy(); end;
            end;
            Cloned.CanCollide = false;
            Cloned.CanQuery = false;
            Cloned.CanTouch = false;
            Cloned.Massless = true;
            Cloned.CastShadow = false;
            Cloned.Material = Enum.Material.SmoothPlastic;
            if Cloned:IsA('MeshPart') then
                Cloned.TextureID = '';
                pcall(function() Cloned.RenderFidelity = Enum.RenderFidelity.Performance; end);
            end;
            pcall(function()
                Cloned.Size = Cloned.Size * 0.98;
            end);

            local Weld = Instance.new('WeldConstraint');
            Weld.Part0 = Cloned;
            Weld.Part1 = Part;
            Weld.Parent = Cloned;
            ClonedCount = ClonedCount + 1;
        end;

        for _, Child in next, Char:GetChildren() do
            if Child:IsA('BasePart') and not ChamsIgnore[Child.Name] and Child.Transparency < 1 and Child.LocalTransparencyModifier < 1 then
                CloneTo(Child);
            elseif Child:IsA('Model') and Child.Name == 'Hair' then
                for _, Part in next, Child:GetDescendants() do
                    if Part:IsA('BasePart') and Part.Transparency < 1 and Part.LocalTransparencyModifier < 1 then
                        CloneTo(Part);
                    end;
                end;
            end;
        end;

        if ClonedCount <= 0 then
            ChamsChr:Destroy();
            return;
        end;

        local LosHighlight = Instance.new('Highlight');
        LosHighlight.DepthMode = Enum.HighlightDepthMode.Occluded;
        LosHighlight.Enabled = false;
        LosHighlight.Adornee = ChamsChr;
        LosHighlight.Parent = ChamsChr;

        local OccHighlight = Instance.new('Highlight');
        OccHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop;
        OccHighlight.Enabled = false;
        OccHighlight.Parent = ChamsChr;

        Render.Chams.ChamsChr = ChamsChr;
        Render.Chams.Visible = LosHighlight;
        Render.Chams.Hidden = OccHighlight;
    end;

    local AdornOutlineOffset = NewVector3(0.1, 0.1, 0.1);
    local AdornInlineOffset = NewVector3(-0.1, -0.1, -0.1);
    local AdornHeadRotation = NewCFrame(NewVector3(), NewVector3(0, 90, 0));
    local BodyPartSizes = {
        Head           = NewVector3(2, 1.3, 1),
        UpperTorso     = NewVector3(2, 1.6, 1),
        LowerTorso     = NewVector3(2, 0.4, 1),
        RightUpperArm  = NewVector3(1, 1.169, 1),
        RightLowerArm  = NewVector3(1, 1.052, 1),
        LeftUpperArm   = NewVector3(1, 1.169, 1),
        LeftLowerArm   = NewVector3(1, 1.052, 1),
        RightHand      = NewVector3(1, 0.3, 1),
        LeftHand       = NewVector3(1, 0.3, 1),
        RightUpperLeg  = NewVector3(1, 1.127, 1),
        RightLowerLeg  = NewVector3(1, 1.193, 1),
        RightFoot      = NewVector3(1, 0.3, 1),
        LeftUpperLeg   = NewVector3(1, 1.127, 1),
        LeftLowerLeg   = NewVector3(1, 1.193, 1),
        LeftFoot       = NewVector3(1, 0.3, 1),
    };

    local function BuildAdornChams(Render, Char)
        local Chams = Render.Chams;
        if Chams.AdornChr then Chams.AdornChr:Destroy(); end;
        Chams.AdornChr = nil;
        Chams.Adorns = nil;
        if not Char or not Char:IsA('Model') then return; end;

        local Folder = Instance.new('Folder');
        Folder.Parent = Char;

        local Adorns = {};

        local function AddAdorn(Part, Value, Outline)
            local IsHead = Part.Name == 'Head';
            local Adorn = Instance.new(IsHead and 'CylinderHandleAdornment' or 'BoxHandleAdornment');
            Adorn.Adornee = Part;
            Adorn.AlwaysOnTop = not Outline;
            Adorn.ZIndex = Outline and -1 or 1;
            Adorn.Transparency = Outline and 0.21 or 0.61;
            Adorn.AdornCullingMode = Enum.AdornCullingMode.Never;
            if IsHead then
                local Offset = Outline and 0.3 or 0.4;
                Adorn.Height = (Value.Y + 0.4) - Offset;
                Adorn.Radius = (Value.X / 2) - Offset;
                Adorn.CFrame = AdornHeadRotation;
            else
                Adorn.Size = Value + (Outline and AdornOutlineOffset or AdornInlineOffset);
            end;
            Adorn.Parent = Folder;
            Adorns[#Adorns + 1] = { Adorn = Adorn, Outline = Outline };
        end;

        for Name, Value in next, BodyPartSizes do
            local Part = Char:FindFirstChild(Name);
            if Part and Part:IsA('BasePart') and not ChamsIgnore[Name] then
                AddAdorn(Part, Value, true);
                AddAdorn(Part, Value, false);
            end;
        end;

        Chams.AdornChr = Folder;
        Chams.Adorns = Adorns;
    end;

    local function SandboxMaterial(Name)
        if not Name or Name == 'None' then return nil; end;
        if Name == 'Forcefield' then return Enum.Material.ForceField; end;
        local Ok, M = pcall(function() return Enum.Material[Name]; end);
        return (Ok and typeof(M) == 'EnumItem') and M or nil;
    end;

    local SbView = { Frame = nil, Gui = nil, Set = {}, Conn = nil };

    local function SbViewFrame()
        if SbView.Frame and SbView.Frame.Parent and SbView.Gui and SbView.Gui.Parent then
            return SbView.Frame;
        end;
        if SbView.Gui then pcall(function() SbView.Gui:Destroy(); end); end;
        local Gui = Instance.new('ScreenGui');
        Gui.IgnoreGuiInset = true;
        Gui.ResetOnSpawn = false;
        Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling;
        pcall(function() Gui.ScreenInsets = Enum.ScreenInsets.None; end);
        local VP = Instance.new('ViewportFrame');
        VP.BackgroundColor3 = Black;
        VP.BackgroundTransparency = 1;
        VP.ImageTransparency = 0;
        VP.Size = UDim2.fromScale(1, 1);
        VP.Ambient = White;
        VP.LightColor = White;
        VP.CurrentCamera = Cache.Workspace.CurrentCamera;
        VP.Parent = Gui;
        pcall(function()
            Gui.Parent = (Client and Client:FindFirstChildOfClass('PlayerGui'))
                or (gethui and gethui()) or Cache.CoreGui;
        end);
        SbView.Gui = Gui;
        SbView.Frame = VP;
        return VP;
    end;

    local function SbViewLoop()
        if SbView.Conn then return; end;
        SbView.Conn = Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
            local VP = SbView.Frame;
            if not (VP and VP.Parent) then return; end;
            local Cam = Cache.Workspace.CurrentCamera;
            if Cam and VP.CurrentCamera ~= Cam then VP.CurrentCamera = Cam; end;
            for Render in next, SbView.Set do
                local Pairs = Render.SbPairs;
                if Pairs then
                    for I = 1, #Pairs do
                        local Pair = Pairs[I];
                        local Src = Pair[2];
                        if Src.Parent then Pair[1].CFrame = Src.CFrame; end;
                    end;
                end;
            end;
        end));
    end;

    local function CloneSandboxPart(Part, Container, Mat, Color, Refl, Pairs)
        if Part.Transparency >= 1 or Part.LocalTransparencyModifier >= 1 then return 0; end;
        local Ok, Cloned = pcall(function() return Part:Clone(); end);
        if not Ok or typeof(Cloned) ~= 'Instance' or not Cloned:IsA('BasePart') then
            if typeof(Cloned) == 'Instance' then pcall(function() Cloned:Destroy(); end); end;
            return 0;
        end;
        Cloned.Parent = Container;
        for _, Sub in next, Cloned:GetChildren() do
            if not Sub:IsA('DataModelMesh') then Sub:Destroy(); end;
        end;
        Cloned.Anchored = Pairs ~= nil;
        Cloned.CanCollide = false;
        Cloned.CanQuery = false;
        Cloned.CanTouch = false;
        Cloned.Massless = true;
        Cloned.CastShadow = false;
        Cloned.Transparency = 0;
        if Color then Cloned.Color = Color; end;
        Cloned.Reflectance = Refl or 0;
        if Mat then Cloned.Material = Mat; end;
        if Cloned:IsA('MeshPart') then
            Cloned.TextureID = (Mat == Enum.Material.ForceField) and 'rbxassetid://10913193650' or '';
            pcall(function() Cloned.RenderFidelity = Enum.RenderFidelity.Performance; end);
        end;
        if Pairs then
            Cloned.CFrame = Part.CFrame;
            Pairs[#Pairs + 1] = { Cloned, Part };
        else
            local Weld = Instance.new('WeldConstraint');
            Weld.Part0 = Cloned;
            Weld.Part1 = Part;
            Weld.Parent = Cloned;
        end;
        return 1;
    end;

    local function SandboxStore(Part)
        if Part:GetAttribute('SbMat') == nil then
            Part:SetAttribute('SbMat', Part.Material.Name);
            Part:SetAttribute('SbColor', Part.Color);
            Part:SetAttribute('SbRefl', Part.Reflectance);
            if Part:IsA('MeshPart') then Part:SetAttribute('SbTex', Part.TextureID); end;
        end;
    end;

    local function SandboxRestorePart(Part)
        pcall(function()
            local M = Part:GetAttribute('SbMat');
            if M == nil then return; end;
            Part.Material = Enum.Material[M];
            local C = Part:GetAttribute('SbColor');
            if typeof(C) == 'Color3' then Part.Color = C; end;
            Part.Reflectance = Part:GetAttribute('SbRefl') or 0;
            if Part:IsA('MeshPart') then Part.TextureID = Part:GetAttribute('SbTex') or ''; end;
            Part:SetAttribute('SbMat', nil);
            Part:SetAttribute('SbColor', nil);
            Part:SetAttribute('SbRefl', nil);
            Part:SetAttribute('SbTex', nil);
        end);
    end;

    local function SandboxApplyPart(Part, Mat, Color, Refl)
        SandboxStore(Part);
        pcall(function()
            if Color then Part.Color = Color; end;
            Part.Reflectance = Refl or 0;
            if Mat then Part.Material = Mat; end;
            if Part:IsA('MeshPart') then
                Part.TextureID = (Mat == Enum.Material.ForceField) and 'rbxassetid://10913193650' or '';
            end;
        end);
    end;

    local function DestroySandbox(Render)
        SbView.Set[Render] = nil;
        if Render.SbModel then pcall(function() Render.SbModel:Destroy(); end); end;
        Render.SbModel = nil;
        Render.SbPairs = nil;
        if Render.SbHidden then
            for _, Part in next, Render.SbHidden do
                pcall(function() Part.LocalTransparencyModifier = 0; end);
            end;
            Render.SbHidden = nil;
        end;
        if Render.SbArmor then
            for _, Part in next, Render.SbArmor do
                SandboxRestorePart(Part);
            end;
            Render.SbArmor = nil;
        end;
        if Render.SbDim then
            for _, E in next, Render.SbDim do
                pcall(function() E[1].Transparency = E[2]; end);
            end;
            Render.SbDim = nil;
        end;
        if Render.SbSurfs then
            for SA, Parent in next, Render.SbSurfs do
                if SA and Parent then pcall(function() SA.Parent = Parent; end); end;
            end;
            Render.SbSurfs = nil;
        end;
        Render.SbActive = false;
        Render.SbSig = nil;
        Render.SbStamp = nil;
    end;

    local SandboxIgnore = {
        ['HumanoidRootPart'] = true, ['Hitbox'] = true, ['FaceHitBox'] = true,
        ['HeadHB'] = true, ['HeadTopHitBox'] = true, ['PlayerCollision'] = true,
    };

    local function HideOriginal(Part, Hidden)
        Part.LocalTransparencyModifier = 1;
        Hidden[#Hidden + 1] = Part;
        for _, Desc in next, Part:GetDescendants() do
            if Desc:IsA('BasePart') then
                Desc.LocalTransparencyModifier = 1;
                Hidden[#Hidden + 1] = Desc;
            end;
        end;
    end;

    local HeadParts = { ['Head'] = true, ['FakeHead'] = true };

    local function BuildSandbox(Render, Char, ModelOn, MMat, MCol, MRefl, ArmorOn, AMat, ACol, ARefl, Walls)
        DestroySandbox(Render);
        if not (Char and Char:IsA('Model')) then return; end;

        if ModelOn and Walls then
            local Arch = Char.Archivable;
            if not Arch then pcall(function() Char.Archivable = true; end); end;
            local Ok, Clone = pcall(function() return Char:Clone(); end);
            if not Arch then pcall(function() Char.Archivable = Arch; end); end;
            if Ok and typeof(Clone) == 'Instance' then
                local SrcByName = {};
                for _, S in next, Char:GetDescendants() do
                    if S:IsA('BasePart') then SrcByName[S.Name] = S; end;
                end;
                local Pairs = {};
                for _, C in next, Clone:GetDescendants() do
                    if C:IsA('BasePart') then
                        local S = SrcByName[C.Name];
                        if S and not SandboxIgnore[C.Name] and S.Transparency < 1 then
                            C.Anchored = true;
                            C.CanCollide = false;
                            C.CanQuery = false;
                            C.CanTouch = false;
                            C.CastShadow = false;
                            C.Transparency = 0;
                            if MCol then C.Color = MCol; end;
                            C.Reflectance = MRefl or 0;
                            if MMat then C.Material = MMat; end;
                            if C:IsA('MeshPart') then
                                C.TextureID = (MMat == Enum.Material.ForceField) and 'rbxassetid://10913193650' or '';
                            end;
                            if HeadParts[C.Name] and (C.Size.X > 3 or C.Size.Y > 3 or C.Size.Z > 3) then
                                C.Size = Vector3.new(1.2, 1.2, 1.2);
                            end;
                            C.CFrame = S.CFrame;
                            Pairs[#Pairs + 1] = { C, S };
                        else
                            pcall(function() C.Transparency = 1; end);
                        end;
                    elseif C:IsA('Decal') or C:IsA('Texture') or C:IsA('SurfaceAppearance')
                        or C:IsA('LuaSourceContainer') or C:IsA('ParticleEmitter') then
                        C:Destroy();
                    end;
                end;
                Clone.Parent = SbViewFrame();
                Render.SbModel = Clone;
                Render.SbPairs = Pairs;
                SbView.Set[Render] = true;
                SbViewLoop();
            end;
            return;
        end;

        if ModelOn then
            local Model = Instance.new('Model');
            local Hidden = {};
            local Dimmed = {};
            local Count = 0;
            for _, Child in next, Char:GetChildren() do
                if Child:IsA('BasePart') and not SandboxIgnore[Child.Name] then
                    local N = CloneSandboxPart(Child, Model, MMat, MCol, MRefl, nil);
                    if N > 0 then
                        if HeadParts[Child.Name] then
                            Dimmed[#Dimmed + 1] = { Child, Child.Transparency };
                            Child.Transparency = 0.99;
                        else
                            HideOriginal(Child, Hidden);
                        end;
                    end;
                    Count = Count + N;
                elseif Child:IsA('Model') and Child.Name == 'Hair' then
                    for _, Obj in next, Child:GetDescendants() do
                        if Obj:IsA('BasePart') then
                            local N = CloneSandboxPart(Obj, Model, MMat, MCol, MRefl, nil);
                            if N > 0 then HideOriginal(Obj, Hidden); end;
                            Count = Count + N;
                        end;
                    end;
                end;
            end;
            if Count > 0 then
                Model.Parent = Cache.Workspace;
                Render.SbModel = Model;
                Render.SbHidden = Hidden;
                Render.SbDim = Dimmed;
            else
                Model:Destroy();
            end;
        end;

        if ArmorOn then
            local Armor, Surfs;
            for _, Child in next, Char:GetChildren() do
                if Child:IsA('Model') and string.find(Child.Name, 'Armor', 1, true) then
                    for _, Obj in next, Child:GetDescendants() do
                        if Obj:IsA('BasePart') then
                            if Obj.Transparency < 1 then
                                SandboxApplyPart(Obj, AMat, ACol, ARefl);
                                Armor = Armor or {};
                                Armor[#Armor + 1] = Obj;
                            end;
                        elseif Obj:IsA('SurfaceAppearance') and Obj.Parent then
                            Surfs = Surfs or {};
                            Surfs[Obj] = Obj.Parent;
                            Obj.Parent = nil;
                        end;
                    end;
                end;
            end;
            Render.SbArmor = Armor;
            Render.SbSurfs = Surfs;
        end;
    end;

    local function ApplySandbox(Entity, Render, F, Char, Now)
        if Now < (Render.NextSandbox or 0) then return; end;
        Render.NextSandbox = Now + 0.2;
        local ModelOn = F.ModelSandboxing == true;
        local ArmorOn = F.ArmorSandboxing == true;
        if (not ModelOn and not ArmorOn) or Entity.Player == Client then
            if Render.SbActive then DestroySandbox(Render); end;
            return;
        end;

        local MMat = SandboxMaterial(F.ModelMaterial);
        local MColT = F.ModelColor;
        local MCol = (type(MColT) == 'table' and MColT.Color) or (typeof(MColT) == 'Color3' and MColT) or nil;
        local MRefl = (tonumber(F.ModelReflectance) or 0) * (tonumber(F.ModelReflectanceMul) or 1);
        local AMat = SandboxMaterial(F.ArmorMaterial);
        local AColT = F.ArmorColor;
        local ACol = (type(AColT) == 'table' and AColT.Color) or (typeof(AColT) == 'Color3' and AColT) or nil;
        local ARefl = (tonumber(F.ArmorReflectance) or 0) * (tonumber(F.ArmorReflectanceMul) or 1);
        local Walls = F.ModelShowThroughWalls == true;

        local Stamp = Entity.LastPartRefresh or 0;
        local Sig = (ModelOn and 'M' or '') .. (ArmorOn and 'A' or '') .. (Walls and 'W' or '')
            .. '|' .. tostring(MMat) .. '|' .. tostring(MCol) .. '|' .. MRefl
            .. '|' .. tostring(AMat) .. '|' .. tostring(ACol) .. '|' .. ARefl;
        local Fresh = Render.SbActive and Render.SbSig == Sig and Render.SbStamp == Stamp;
        if Fresh and (not ModelOn or (Render.SbModel and Render.SbModel.Parent)) then
            return;
        end;

        BuildSandbox(Render, Char, ModelOn, MMat, MCol, MRefl, ArmorOn, AMat, ACol, ARefl, Walls);
        Render.SbActive = true;
        Render.SbSig = Sig;
        Render.SbStamp = Stamp;
    end;

    local function MakeFlagLabel(Parent, Order)
        local Label = Instance.new('TextLabel');
        Label.AutomaticSize = Enum.AutomaticSize.XY;
        Label.BackgroundTransparency = 1;
        Label.FontFace = TextFont;
        Label.RichText = true;
        Label.Text = '';
        Label.TextColor3 = White;
        Label.TextSize = 9;
        Label.TextStrokeTransparency = 1;
        Label.Visible = false;
        Label.LayoutOrder = Order or 0;
        local Stroke = Instance.new('UIStroke');
        Stroke.Thickness = 1;
        Stroke.Color = Black;
        Stroke.Parent = Label;
        Label.Parent = Parent;
        return Label;
    end;

    local BuildRender = LPH_NO_VIRTUALIZE(function(Entity)
        local PlayerFrame = Instance.new('Frame');
        PlayerFrame.BackgroundTransparency = 1;
        PlayerFrame.Size = UDim2.fromOffset(100, 100);
        PlayerFrame.Visible = false;

        local Box = Instance.new('Frame');
        Box.BackgroundTransparency = 1;
        Box.Size = UDim2.new(1, 2, 1, 2);
        Box.Position = UDim2.fromOffset(-1, -1);

        local OuterRing = Instance.new('Frame');
        OuterRing.AnchorPoint = Vector2.new(0.5, 0.5);
        OuterRing.Position = UDim2.fromScale(0.5, 0.5);
        OuterRing.Size = UDim2.new(1, 4, 1, 4);
        OuterRing.BackgroundTransparency = 1;
        OuterRing.Parent = Box;

        local OuterStroke = Instance.new('UIStroke');
        OuterStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
        OuterStroke.LineJoinMode = Enum.LineJoinMode.Miter;
        OuterStroke.Thickness = 1;
        OuterStroke.Color = Black;
        OuterStroke.Parent = OuterRing;

        local MainRing = Instance.new('Frame');
        MainRing.AnchorPoint = Vector2.new(0.5, 0.5);
        MainRing.Position = UDim2.fromScale(0.5, 0.5);
        MainRing.Size = UDim2.new(1, 2, 1, 2);
        MainRing.BackgroundTransparency = 1;
        MainRing.Parent = Box;

        local MainStroke = Instance.new('UIStroke');
        MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
        MainStroke.LineJoinMode = Enum.LineJoinMode.Miter;
        MainStroke.Thickness = 1;
        MainStroke.Color = White;
        MainStroke.Parent = MainRing;

        local InnerRing = Instance.new('Frame');
        InnerRing.AnchorPoint = Vector2.new(0.5, 0.5);
        InnerRing.Position = UDim2.fromScale(0.5, 0.5);
        InnerRing.Size = UDim2.fromScale(1, 1);
        InnerRing.BackgroundTransparency = 1;
        InnerRing.Parent = Box;

        local InnerStroke = Instance.new('UIStroke');
        InnerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
        InnerStroke.LineJoinMode = Enum.LineJoinMode.Miter;
        InnerStroke.Thickness = 1;
        InnerStroke.Color = Black;
        InnerStroke.Parent = InnerRing;

        Box.Parent = PlayerFrame;

        local CornerSize = 6;
        local Corners = {};
        local CornerOutlines = {};
        local CornerSpecs = {
            {0, 0, CornerSize, 1}, {0, 0, 1, CornerSize},
            {1, 0, CornerSize, 1}, {1, 0, 1, CornerSize},
            {0, 1, CornerSize, 1}, {0, 1, 1, CornerSize},
            {1, 1, CornerSize, 1}, {1, 1, 1, CornerSize},
        };
        local BoxExtend = 0;
        for Index, Spec in next, CornerSpecs do
            local Ax, Ay, Sx, Sy = Spec[1], Spec[2], Spec[3], Spec[4];
            local CornerShiftX = Ax == 0 and -BoxExtend or BoxExtend;
            local CornerShiftY = Ay == 0 and -BoxExtend or BoxExtend;
            local OutlineShiftX = Ax == 0 and -(BoxExtend + 1) or (BoxExtend + 1);
            local OutlineShiftY = Ay == 0 and -(BoxExtend + 1) or (BoxExtend + 1);

            local Outline = Instance.new('Frame');
            Outline.AnchorPoint = Vector2.new(Ax, Ay);
            Outline.Position = UDim2.new(Ax, OutlineShiftX, Ay, OutlineShiftY);
            Outline.Size = UDim2.fromOffset(Sx + 2, Sy + 2);
            Outline.BorderSizePixel = 0;
            Outline.BackgroundColor3 = Black;
            Outline.ZIndex = 1;
            Outline.Visible = false;
            Outline.Parent = PlayerFrame;
            CornerOutlines[Index] = Outline;

            local Frame = Instance.new('Frame');
            Frame.AnchorPoint = Vector2.new(Ax, Ay);
            Frame.Position = UDim2.new(Ax, CornerShiftX, Ay, CornerShiftY);
            Frame.Size = UDim2.fromOffset(Sx, Sy);
            Frame.BorderSizePixel = 0;
            Frame.BackgroundColor3 = White;
            Frame.ZIndex = 2;
            Frame.Visible = false;
            Frame.Parent = PlayerFrame;
            Corners[Index] = Frame;
        end;

        local Sides = Instance.new('Frame');
        Sides.BackgroundTransparency = 1;
        Sides.Size = UDim2.fromScale(1, 1);

        local Bottom = Instance.new('Frame');
        Bottom.BackgroundTransparency = 1;
        Bottom.Position = UDim2.new(0, 0, 1, 5);
        Bottom.Size = UDim2.fromScale(1, 1);

        local BottomObjects = Instance.new('Frame');
        BottomObjects.AutomaticSize = Enum.AutomaticSize.XY;
        BottomObjects.BackgroundTransparency = 1;

        local BottomLayout = Instance.new('UIListLayout');
        BottomLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center;
        BottomLayout.ItemLineAlignment = Enum.ItemLineAlignment.Center;
        BottomLayout.Padding = UDim.new(0, 1);
        BottomLayout.SortOrder = Enum.SortOrder.LayoutOrder;
        BottomLayout.Parent = BottomObjects;

        local Distance = Instance.new('TextLabel');
        Distance.AutomaticSize = Enum.AutomaticSize.XY;
        Distance.BackgroundTransparency = 1;
        Distance.FontFace = TextFont;
        Distance.LayoutOrder = 1;
        Distance.RichText = true;
        Distance.Text = '';
        Distance.TextColor3 = White;
        Distance.TextSize = 9;
        Distance.TextStrokeTransparency = 1;
        Distance.Visible = false;
        local DistanceStroke = Instance.new('UIStroke');
        DistanceStroke.Thickness = 1;
        DistanceStroke.Color = Black;
        DistanceStroke.Parent = Distance;
        Distance.Parent = BottomObjects;

        local Weapon = Instance.new('TextLabel');
        Weapon.AutomaticSize = Enum.AutomaticSize.XY;
        Weapon.BackgroundTransparency = 1;
        Weapon.FontFace = TextFont;
        Weapon.LayoutOrder = 2;
        Weapon.Text = '';
        Weapon.TextColor3 = White;
        Weapon.TextSize = 9;
        Weapon.TextStrokeTransparency = 1;
        Weapon.Visible = false;
        local WeaponStroke = Instance.new('UIStroke');
        WeaponStroke.Thickness = 1;
        WeaponStroke.Color = Black;
        WeaponStroke.Parent = Weapon;
        Weapon.Parent = BottomObjects;

        local WeaponIcon = Instance.new('ImageLabel');
        WeaponIcon.BackgroundTransparency = 1;
        WeaponIcon.Size = UDim2.new(0, 25, 0, 25);
        WeaponIcon.ScaleType = Enum.ScaleType.Fit;
        WeaponIcon.ImageColor3 = White;
        WeaponIcon.LayoutOrder = 3;
        WeaponIcon.Visible = false;
        WeaponIcon.Parent = BottomObjects;

        local BottomFlags = MakeFlagLabel(BottomObjects, 4);
        BottomObjects.Parent = Bottom;

        local BottomStack = Instance.new('UIListLayout');
        BottomStack.HorizontalAlignment = Enum.HorizontalAlignment.Center;
        BottomStack.ItemLineAlignment = Enum.ItemLineAlignment.Center;
        BottomStack.Padding = UDim.new(0, 1);
        BottomStack.SortOrder = Enum.SortOrder.LayoutOrder;
        BottomStack.Parent = Bottom;
        Bottom.Parent = Sides;

        local Right = Instance.new('Frame');
        Right.BackgroundTransparency = 1;
        Right.Position = UDim2.new(1, 8, 0, -3);
        Right.Size = UDim2.fromScale(1, 1);

        local RightObjects = Instance.new('Frame');
        RightObjects.AutomaticSize = Enum.AutomaticSize.XY;
        RightObjects.BackgroundTransparency = 1;

        local RightLayout = Instance.new('UIListLayout');
        RightLayout.ItemLineAlignment = Enum.ItemLineAlignment.Start;
        RightLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left;
        RightLayout.VerticalAlignment = Enum.VerticalAlignment.Top;
        RightLayout.Padding = UDim.new(0, 1);
        RightLayout.SortOrder = Enum.SortOrder.LayoutOrder;
        RightLayout.Parent = RightObjects;

        local RightFlags = MakeFlagLabel(RightObjects);
        RightObjects.Parent = Right;

        local RightStack = Instance.new('UIListLayout');
        RightStack.FillDirection = Enum.FillDirection.Horizontal;
        RightStack.HorizontalAlignment = Enum.HorizontalAlignment.Left;
        RightStack.VerticalAlignment = Enum.VerticalAlignment.Top;
        RightStack.Padding = UDim.new(0, 1);
        RightStack.SortOrder = Enum.SortOrder.LayoutOrder;
        RightStack.Parent = Right;
        Right.Parent = Sides;

        local Top = Instance.new('Frame');
        Top.AnchorPoint = Vector2.new(0, 1);
        Top.BackgroundTransparency = 1;
        Top.Position = UDim2.fromOffset(0, -7);
        Top.Size = UDim2.fromScale(1, 1);

        local TopObjects = Instance.new('Frame');
        TopObjects.AnchorPoint = Vector2.new(0, 1);
        TopObjects.AutomaticSize = Enum.AutomaticSize.XY;
        TopObjects.BackgroundTransparency = 1;
        TopObjects.Position = UDim2.fromScale(0, 1);

        local TopLayout = Instance.new('UIListLayout');
        TopLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center;
        TopLayout.ItemLineAlignment = Enum.ItemLineAlignment.Center;
        TopLayout.Padding = UDim.new(0, 1);
        TopLayout.SortOrder = Enum.SortOrder.LayoutOrder;
        TopLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom;
        TopLayout.Parent = TopObjects;

        local NameLabel = Instance.new('TextLabel');
        NameLabel.AutomaticSize = Enum.AutomaticSize.XY;
        NameLabel.BackgroundTransparency = 1;
        NameLabel.FontFace = TextFont;
        NameLabel.LayoutOrder = 2;
        NameLabel.RichText = true;
        NameLabel.Text = '';
        NameLabel.TextColor3 = White;
        NameLabel.TextSize = 9;
        NameLabel.TextStrokeTransparency = 1;
        NameLabel.Visible = false;
        local NameStroke = Instance.new('UIStroke');
        NameStroke.Thickness = 1;
        NameStroke.Color = Black;
        NameStroke.Parent = NameLabel;
        NameLabel.Parent = TopObjects;

        local TopFlags = MakeFlagLabel(TopObjects, 1);
        TopObjects.Parent = Top;

        local TopStack = Instance.new('UIListLayout');
        TopStack.HorizontalAlignment = Enum.HorizontalAlignment.Center;
        TopStack.ItemLineAlignment = Enum.ItemLineAlignment.Center;
        TopStack.Padding = UDim.new(0, 1);
        TopStack.SortOrder = Enum.SortOrder.LayoutOrder;
        TopStack.VerticalAlignment = Enum.VerticalAlignment.Bottom;
        TopStack.Parent = Top;
        Top.Parent = Sides;

        local Left = Instance.new('Frame');
        Left.AnchorPoint = Vector2.new(1, 0);
        Left.BackgroundTransparency = 1;
        Left.Position = UDim2.new(0, -3, 0, 0);
        Left.Size = UDim2.new(1, 0, 1, 0);

        local HealthBar = Instance.new('Frame');
        HealthBar.BackgroundColor3 = White;
        HealthBar.BorderColor3 = Black;
        HealthBar.BorderSizePixel = 0;
        HealthBar.AnchorPoint = Vector2.new(1, 0);
        HealthBar.Position = UDim2.new(0, -4, 0, 0);
        HealthBar.Size = UDim2.new(0, 1, 1, 0);
        HealthBar.Visible = false;

        local Gradient = Instance.new('UIGradient');
        Gradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 0, 0)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 200, 0)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 0)),
        });
        Gradient.Rotation = -90;
        Gradient.Parent = HealthBar;

        local HealthBarStroke = Instance.new('UIStroke');
        HealthBarStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border;
        HealthBarStroke.LineJoinMode = Enum.LineJoinMode.Miter;
        HealthBarStroke.Parent = HealthBar;

        local HealthBarFill = Instance.new('Frame');
        HealthBarFill.BackgroundColor3 = Color3.fromRGB(36, 36, 36);
        HealthBarFill.BorderColor3 = Black;
        HealthBarFill.BorderSizePixel = 0;
        HealthBarFill.Size = UDim2.fromScale(1, 0.31);
        HealthBarFill.Parent = HealthBar;

        local HealthText = Instance.new('TextLabel');
        HealthText.AnchorPoint = Vector2.new(0.5, 1);
        HealthText.AutomaticSize = Enum.AutomaticSize.XY;
        HealthText.BackgroundTransparency = 1;
        HealthText.FontFace = TextFont;
        HealthText.Position = UDim2.new(0.5, 0, 0, 0);
        HealthText.RichText = true;
        HealthText.Text = '';
        HealthText.TextColor3 = White;
        HealthText.TextSize = 9;
        HealthText.TextStrokeTransparency = 1;
        HealthText.Visible = false;
        local HealthTextStroke = Instance.new('UIStroke');
        HealthTextStroke.Thickness = 1;
        HealthTextStroke.Color = Black;
        HealthTextStroke.Parent = HealthText;
        HealthText.Parent = HealthBar;

        HealthBar.Parent = PlayerFrame;

        local LeftFlags = MakeFlagLabel(Left, 0);

        local LeftStack = Instance.new('UIListLayout');
        LeftStack.FillDirection = Enum.FillDirection.Horizontal;
        LeftStack.HorizontalAlignment = Enum.HorizontalAlignment.Right;
        LeftStack.ItemLineAlignment = Enum.ItemLineAlignment.Start;
        LeftStack.Padding = UDim.new(0, 1);
        LeftStack.SortOrder = Enum.SortOrder.LayoutOrder;
        LeftStack.Parent = Left;
        Left.Parent = Sides;

        Sides.Parent = PlayerFrame;
        PlayerFrame.Parent = Holder;

        return {
            Frame = PlayerFrame,
            Box = Box,
            Corners = Corners,
            CornerOutlines = CornerOutlines,
            Strokes = { Outer = OuterStroke, Main = MainStroke, Inner = InnerStroke },
            Sides = {
                Top = { Frame = Top, Objs = TopObjects },
                Bottom = { Frame = Bottom, Objs = BottomObjects },
                Left = { Frame = Left, Hb = HealthBar, HbFill = HealthBarFill, Grad = Gradient, HbStroke = HealthBarStroke },
                Right = { Frame = Right, Objs = RightObjects },
            },
            Labels = {
                Name = NameLabel,
                Distance = Distance,
                Weapon = Weapon,
                WeaponIcon = WeaponIcon,
                HealthText = HealthText,
                Flags = { Top = TopFlags, Bottom = BottomFlags, Left = LeftFlags, Right = RightFlags },
            },
            Chams = {},
        };
    end);

    local ItemList = {};
    for _, N in next, {
        'Bandage', 'Blueprint', 'Wooden External Wall', 'Stone External Wall', 'Barricade',
        'Care Package Signal', 'Salvaged Skorpion', 'Salvaged P250', 'Salvaged AK47', 'Salvaged Python',
        'Salvaged AK74u', 'Wooden Bow', 'Nail Gun', 'Salvaged SMG', 'Crossbow', 'Salvaged M14',
        'Salvaged Sniper', 'Military M4A1', "Bruno's M4A1", 'Military USP', 'Salvaged Pump Action',
        'Military Barrett', 'Military PKM', 'Salvaged Break Action', 'Salvaged Pipe Rifle',
        'Salvaged Double Barrel', 'Salvaged Shotgun', 'Pumpkin Launcher', 'Salvaged RPG',
        'Iron Shard Pickaxe', 'Iron Shard Hatchet', 'Stone Hatchet', 'Stone Pickaxe', 'Steel Axe',
        'Steel Pickaxe', 'Wooden Spear', 'Stone Spear', 'Small Medkit', 'Military Grenade',
        'Military Grenade Launcher', 'Chainsaw', 'Mining Drill',
    } do ItemList[N] = true; end;

    local function PickerColor(Value, Fallback)
        if type(Value) == 'table' then
            return Value.Color or Value[1] or Fallback;
        end;
        return Fallback;
    end;

    local RefreshParts = LPH_NO_VIRTUALIZE(function(Entity)
        local Char = Entity.Character;
        if not Char then return; end;
        Entity.BodyParts = Entity.BodyParts or {};
        Entity.RenderParts = Entity.RenderParts or {};
        table.clear(Entity.BodyParts);
        table.clear(Entity.RenderParts);
        local BodyParts = Entity.BodyParts;
        local RenderParts = Entity.RenderParts;
        for _, Object in next, Char:GetChildren() do
            if Object:IsA("BasePart") then
                BodyParts[Object.Name] = Object;
                RenderParts[#RenderParts + 1] = Object;
            end;
        end;
        for _, Object in next, Char:GetChildren() do
            local ClassName = Object.ClassName;
            if ClassName ~= "Accessory" and ClassName ~= "Tool" and not Object:IsA("BasePart") then
                for _, Sub in next, Object:GetChildren() do
                    if Sub:IsA("BasePart") and not BodyParts[Sub.Name] then
                        BodyParts[Sub.Name] = Sub;
                        RenderParts[#RenderParts + 1] = Sub;
                    end;
                end;
            end;
        end;
        BodyParts.Torso = BodyParts.Torso or BodyParts.UpperTorso or BodyParts.LowerTorso;
        BodyParts["Left Arm"] = BodyParts["Left Arm"] or BodyParts.LeftUpperArm or BodyParts.LeftLowerArm or BodyParts.LeftHand;
        BodyParts["Right Arm"] = BodyParts["Right Arm"] or BodyParts.RightUpperArm or BodyParts.RightLowerArm or BodyParts.RightHand;
        BodyParts["Left Leg"] = BodyParts["Left Leg"] or BodyParts.LeftUpperLeg or BodyParts.LeftLowerLeg or BodyParts.LeftFoot;
        BodyParts["Right Leg"] = BodyParts["Right Leg"] or BodyParts.RightUpperLeg or BodyParts.RightLowerLeg or BodyParts.RightFoot;
        Entity.RootPart = BodyParts.HumanoidRootPart or BodyParts.Torso or BodyParts.UpperTorso or BodyParts.Head;
        Entity.Humanoid = Char:FindFirstChildOfClass("Humanoid");
        if Entity.Humanoid then
            Entity.Health = Entity.Humanoid.Health;
            Entity.MaxHealth = Entity.Humanoid.MaxHealth;
            Entity.Alive = Entity.Health > 0;
            else
            Entity.Alive = true;
        end;
        if Entity.RootPart then
            Entity.RootPosition = Entity.RootPart.Position;
            Entity.RootCFrame = Entity.RootPart.CFrame;
        end;
        local WeaponModel;
        for _, Child in next, Char:GetChildren() do
            if ItemList[Child.Name] then
                WeaponModel = Child;
            end;
        end;
        if WeaponModel ~= Entity.WeaponModel then
            Entity.WeaponModel = WeaponModel;
            Entity.Weapon = WeaponModel and WeaponModel.Name or nil;
        end;

        Entity.LastPartRefresh = tick();
    end);

    local BindChar = LPH_NO_VIRTUALIZE(function(Entity, Char)
        if not Char then return; end;
        local Render = Entity.Render;
        if not Render then return; end;

        Entity.Character = Char;
        RefreshParts(Entity);

        for _, Object in next, Char:GetChildren() do
            if Object:IsA('Tool') and not Entity.CurrentWeapon then
                Entity.CurrentWeapon = Object;
                Render.Labels.Weapon.Text = Object.Name;
                ItemCache[Entity.Pointer] = Object;
            end;
        end;

        if Entity.Connections.ChildAdded then Entity.Connections.ChildAdded:Disconnect(); end;
        Entity.Connections.ChildAdded = Char.ChildAdded:Connect(function(Object)
            task.defer(RefreshParts, Entity);
            if Object:IsA('Tool') and not Entity.CurrentWeapon then
                Entity.CurrentWeapon = Object;
                Render.Labels.Weapon.Text = Object.Name;
                ItemCache[Entity.Pointer] = Object;
            end;
        end);

        if Entity.Connections.ChildRemoved then Entity.Connections.ChildRemoved:Disconnect(); end;
        Entity.Connections.ChildRemoved = Char.ChildRemoved:Connect(function(Object)
            task.defer(RefreshParts, Entity);
            if Object == Entity.CurrentWeapon then
                Entity.CurrentWeapon = nil;
                Render.Labels.Weapon.Text = '[None]';
                ItemCache[Entity.Pointer] = nil;
            end;
        end);

        if Entity.Connections.Health then Entity.Connections.Health:Disconnect(); end;
        local Humanoid = Entity.Humanoid or Char:FindFirstChildOfClass('Humanoid');
        if Humanoid then
            local LastHealth = Humanoid.Health;
            Entity.Connections.Health = Humanoid:GetPropertyChangedSignal('Health'):Connect(function()
                local NewHealth = Humanoid.Health;
                local Dealt = LastHealth - NewHealth;
                LastHealth = NewHealth;
                if Dealt > 1 and Flags['DamageNumbers'] and Entity.Player ~= Cache.Players.LocalPlayer then
                    local Recent = Fallen.RecentHits and Fallen.RecentHits[Humanoid];
                    if Recent and (Tick() - Recent) <= 1 then
                        local Part = (Entity.BodyParts and Entity.BodyParts.Head) or Entity.RootPart
                            or Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart');
                        if Part then
                            Fallen.DmgNumber(Part.Position + NewVector3(0, 1.5, 0), Floor(Dealt));
                        end;
                    end;
                end;
            end);
        end;
    end);

    local StrokeCache = setmetatable({}, { __mode = 'k' });
    local DrawText = LPH_NO_VIRTUALIZE(function(Render, Key, Text, TextColor, Transparency, Size)
        local Label = Render.Labels[Key];
        if Text and Label.Text ~= Text then Label.Text = Text; end;
        if Label.TextColor3 ~= TextColor then Label.TextColor3 = TextColor; end;
        if Label.TextTransparency ~= Transparency then Label.TextTransparency = Transparency; end;
        local Stroke = StrokeCache[Label];
        if Stroke == nil then
            Stroke = Label:FindFirstChildOfClass("UIStroke") or false;
            StrokeCache[Label] = Stroke;
        end;
        if Stroke and Stroke.Transparency ~= Transparency then Stroke.Transparency = Transparency; end;
        if Library.ESPFont and Label.FontFace ~= Library.ESPFont then Label.FontFace = Library.ESPFont; end;
        if Label.TextSize ~= Size then Label.TextSize = Size; end;
        if not Label.Visible then Label.Visible = true; end;
    end);

    local function FlagSelected(FlagList, Name)
        if type(FlagList) == "table" then
            for Key, Selected in next, FlagList do
                if Selected == Name or (Key == Name and Selected) then return true; end;
            end;
            return false;
        end;
        return FlagList == Name;
    end;
    local function ColorTag(C, Txt)
        return Format("<font color='rgb(%d,%d,%d)'>%s</font>", Floor(C.R * 255), Floor(C.G * 255), Floor(C.B * 255), Txt);
    end;

    local function OwnerModel(Part)
        if typeof(Part) ~= "Instance" then return nil; end;
        local Model = Part:FindFirstAncestorOfClass("Model");
        while Model do
            if Model:FindFirstChildOfClass("Humanoid") then return Model; end;
            local Above = Model:FindFirstAncestorOfClass("Model");
            if not Above then return Model; end;
            Model = Above;
        end;
        return nil;
    end;

    local HideEsp = LPH_NO_VIRTUALIZE(function(Render)
        if not Render or not Render.Shown then return; end;
        Render.Shown = false;
        Render.Frame.Visible = false;
        Render.BarVisible = false;
        if Render.Sides and Render.Sides.Left and Render.Sides.Left.Hb.Visible then
            Render.Sides.Left.Hb.Visible = false;
        end;
        if Render.Chams then
            if Render.Chams.Visible then Render.Chams.Visible.Enabled = false; end;
            if Render.Chams.Hidden then Render.Chams.Hidden.Enabled = false; end;
        end;
        if Render.Skeleton then
            for _, Item in next, Render.Skeleton do
                Item.Outline.Visible = false;
                Item.Fill.Visible = false;
            end;
        end;
    end);

    Entities.Global.New = LPH_NO_VIRTUALIZE(function(self, Object, Data)
        Data = Data or {};
        local Entity = setmetatable({
            Pointer = Object;
            Player = Data.Player;
            Character = Data.Character;
            Name = Data.Name;
            Class = Data.Class or "Player";
            ClassType = Data.ClassType or Data.Class or "Player";
            Prefix = (Data.Class == "AI") and "AI" or "";
            IsPreview = Data.IsPreview == true;

            LastPartRefresh = tick();
            LastGeneralRefresh = tick();

            Render = nil;
            Skeleton = nil;
            CurrentWeapon = nil;
            Connections = {};
        }, Entities.Main.Functions);

        Entity.Render = BuildRender(Entity);

        if Data.Player then
            Spawn(function()
                local Ok, Result = pcall(function()
                    return Client:IsFriendsWith(Data.Player.UserId);
                end);
                Entity.IsFriendsList = Ok and Result == true;
            end);
        end;

        BindChar(Entity, Data.Character or (Data.Player and Data.Player.Character) or (typeof(Object) == "Instance" and Object:IsA("Model") and Object or nil));

        if Data.Player then
            Entity.Connections.CharacterAdded = Data.Player.CharacterAdded:Connect(function(Char)
                BindChar(Entity, Char);
            end);
            Entity.Connections.CharacterRemoving = Data.Player.CharacterRemoving:Connect(function()
                local Render = Entity.Render;
                DestroyChams(Render);
                DestroySkeleton(Render);
                if Render then DestroySandbox(Render); end;
                Entity.CurrentWeapon = nil;
                if Render and Render.Labels.Weapon then Render.Labels.Weapon.Text = '[None]'; end;
                ItemCache[Entity.Pointer] = nil;
            end);
        end;

        Entities.Main.Cache[Object] = Entity;
        if Entity.Class == "AI" then
            Entities.AICache[Object] = Entity;
            else
            Entities.PlayerCache[Object] = Entity;
        end;
        return Entity;
    end);

    function Entities.Main.Functions:Remove()
        local Pointer = self.Pointer;
        for _, Conn in next, self.Connections do
            if typeof(Conn) == "RBXScriptConnection" then
                Conn:Disconnect();
            end;
        end;
        self.Connections = {};
        if self.DataConnections then
            for _, Conn in next, self.DataConnections do
                if typeof(Conn) == "RBXScriptConnection" then
                    Conn:Disconnect();
                end;
            end;
            self.DataConnections = nil;
        end;
        if typeof(self.DisconnectAmmo) == "function" then
            pcall(self.DisconnectAmmo);
            self.DisconnectAmmo = nil;
        end;
        if self.Render then
            DestroySandbox(self.Render);
            DestroyChams(self.Render);
            DestroySkeleton(self.Render);
            if self.Render.Frame then self.Render.Frame:Destroy(); end;
            self.Render = nil;
        end;
        ItemCache[Pointer] = nil;
        if Pointer then
            Entities.Main.Cache[Pointer] = nil;
            Entities.PlayerCache[Pointer] = nil;
            Entities.AICache[Pointer] = nil;
        end;
    end;

    Entities.Init = LPH_NO_VIRTUALIZE(function(self, Data)
        Data = Data or {};
        self.Camera = Data.Camera or self.Camera or Cache.Workspace.CurrentCamera;
        Camera = self.Camera;
        if Data.Overlay then
            self.Overlay = Data.Overlay;
            elseif not self.Overlay then
            local Gui = Instance.new("ScreenGui");
            Gui.Name = "\0";
            Gui.IgnoreGuiInset = true;
            Gui.DisplayOrder = 900;
            Gui.ResetOnSpawn = false;
            Gui.ZIndexBehavior = Enum.ZIndexBehavior.Global;
            Gui.Parent = gethui and gethui() or game:GetService("CoreGui");
            self.Overlay = Gui;
        end;
        Holder = self.Overlay;
        return self;
    end);

    Entities.SetSettings = LPH_NO_VIRTUALIZE(function(self, Settings) return Settings; end);

    Entities.SetPlayers = LPH_NO_VIRTUALIZE(function(self, Players, PlayersIndex)
        self.Players = Players or self.Players;
        self.PlayersIndex = PlayersIndex or self.PlayersIndex or #self.Players;
        return self.Players;
    end);

    Entities.RebuildCache = LPH_NO_VIRTUALIZE(function(self) return self.Main.Cache; end);

    function Entities:ClassCache(Class)
        return Class == "AI" and self.AICache or self.PlayerCache;
    end;

    Entities.CreateRenders = LPH_NO_VIRTUALIZE(function(self, Data)
        Data.Render = BuildRender(Data);
        Data.Render.Frame.Parent = self.Overlay or Holder;
        Data.Prefix = (Data.Class == "AI") and "AI" or "";
        return { Data.Render.Frame };
    end);

    local RenderPreview = LPH_NO_VIRTUALIZE(function(self, Data, Cam)
        local Render = Data.Render;
        local Char = Data.Character;
        if not Render or not Char then return; end;
        local PrevCamera = Camera;
        Camera = Cam;
        local P = Data.Prefix or "";
        local TextSize = tonumber(Flags.ESPFontSize) or tonumber(Flags.ESPTextSize) or self.TextSize;

        local Parts = {};
        for _, Part in next, Char:GetChildren() do
            if Part:IsA("BasePart") and Part.Transparency < 1 then
                Parts[#Parts + 1] = Part;
            end;
        end;
        local Root = Data.RootPart or Char:FindFirstChild("HumanoidRootPart") or Parts[1];

        local Pos, Size, Vis = BoxMath(Parts, Root);
        if not Vis then Render.Frame.Visible = false; Camera = PrevCamera; return; end;
        Render.Frame.Position = UDim2.fromOffset(Pos.X, Pos.Y);
        Render.Frame.Size = UDim2.fromOffset(Size.X, Size.Y);

        local BoxC = Flags[P .. "BoxColor"];
        local BoxColor = (BoxC and BoxC.Color) or White;
        local BoxTrans = (BoxC and BoxC.Transparency) or 0;
        local BoxOC = Flags[P .. "BoxOutlineColor"];
        local BoxOutlineColor = (BoxOC and BoxOC.Color) or Black;
        local BoxOutlineTrans = (BoxOC and BoxOC.Transparency) or 0;
        if Flags[P .. "BoundingBox"] == true and (Flags[P .. "BoxStyle"] or "Corner") == "Box" then
            Render.Box.Visible = true;
            for i = 1, #Render.Corners do Render.Corners[i].Visible = false; Render.CornerOutlines[i].Visible = false; end;
            Render.Strokes.Main.Color = BoxColor; Render.Strokes.Main.Transparency = BoxTrans;
            Render.Strokes.Outer.Color = BoxOutlineColor; Render.Strokes.Outer.Transparency = BoxOutlineTrans;
            Render.Strokes.Inner.Color = BoxOutlineColor; Render.Strokes.Inner.Transparency = BoxOutlineTrans;
            elseif Flags[P .. "BoundingBox"] == true then
            Render.Box.Visible = false;
            local HorizLen = math.max(1, math.floor(Size.X * 0.3));
            local VertLen = math.max(1, math.floor(Size.Y * 0.3));
            for i = 1, #Render.Corners do
                local C = Render.Corners[i];
                local O = Render.CornerOutlines[i];
                if i % 2 == 1 then C.Size = UDim2.fromOffset(HorizLen, 1); O.Size = UDim2.fromOffset(HorizLen + 2, 3);
                    else C.Size = UDim2.fromOffset(1, VertLen); O.Size = UDim2.fromOffset(3, VertLen + 2); end;
                C.BackgroundColor3 = BoxColor; C.BackgroundTransparency = BoxTrans; C.Visible = true;
                O.BackgroundColor3 = BoxOutlineColor; O.BackgroundTransparency = BoxOutlineTrans; O.Visible = true;
            end;
            else
            Render.Box.Visible = false;
            for i = 1, #Render.Corners do Render.Corners[i].Visible = false; Render.CornerOutlines[i].Visible = false; end;
        end;

        local PL = Render.PreviewLabels;
        if not PL then
            local function MakeLabel(Anchor, Position)
                local L = Instance.new("TextLabel");
                L.AutomaticSize = Enum.AutomaticSize.XY;
                L.BackgroundTransparency = 1;
                L.FontFace = TextFont;
                L.RichText = true;
                L.TextSize = 9;
                L.TextStrokeTransparency = 1;
                L.AnchorPoint = Anchor;
                L.Position = Position;
                L.ZIndex = 6;
                L.Visible = false;
                local LStroke = Instance.new('UIStroke');
                LStroke.Thickness = 1;
                LStroke.Color = Black;
                LStroke.Parent = L;
                L.Parent = Render.Frame;
                return L;
            end;
            local HealthBar = Instance.new("Frame");
            HealthBar.AnchorPoint = Vector2.new(1, 0);
            HealthBar.Position = UDim2.new(0, -4, 0, 0);
            HealthBar.Size = UDim2.new(0, 1, 1, 0);
            HealthBar.BackgroundColor3 = Black;
            HealthBar.BorderSizePixel = 0;
            HealthBar.ZIndex = 5;
            HealthBar.Visible = false;
            HealthBar.Parent = Render.Frame;
            local HealthFill = Instance.new("Frame");
            HealthFill.AnchorPoint = Vector2.new(0, 1);
            HealthFill.Position = UDim2.fromScale(0, 1);
            HealthFill.Size = UDim2.fromScale(1, 0.75);
            HealthFill.BorderSizePixel = 0;
            HealthFill.BackgroundColor3 = White;
            HealthFill.ZIndex = 6;
            HealthFill.Parent = HealthBar;
            local HealthGrad = Instance.new("UIGradient");
            HealthGrad.Rotation = -90;
            HealthGrad.Parent = HealthFill;
            PL = {
                Name = MakeLabel(Vector2.new(0.5, 1), UDim2.new(0.5, 0, 0, -2)),
                Distance = MakeLabel(Vector2.new(0.5, 0), UDim2.new(0.5, 0, 1, 2)),
                Weapon = MakeLabel(Vector2.new(0.5, 0), UDim2.new(0.5, 0, 1, 12)),
                HealthBar = HealthBar,
                HealthFill = HealthFill,
                HealthGrad = HealthGrad,
            };
            Render.PreviewLabels = PL;
        end;

        if Flags[P .. "Name"] == true then
            local NameC = Flags[P .. "NameColor"];
            PL.Name.Text = Data.Name or "Preview";
            PL.Name.TextColor3 = (NameC and NameC.Color) or White;
            PL.Name.Visible = true;
            else
            PL.Name.Visible = false;
        end;

        if Flags[P .. "Distance"] == true then
            local DistC = Flags[P .. "DistanceColor"];
            PL.Distance.Text = "33m";
            PL.Distance.TextColor3 = (DistC and DistC.Color) or White;
            PL.Distance.Visible = true;
            else
            PL.Distance.Visible = false;
        end;

        if Flags[P .. "Weapon"] == true then
            local WepC = Flags[P .. "WeaponColor"];
            PL.Weapon.Text = Data.Weapon or "Weapon";
            PL.Weapon.TextColor3 = (WepC and WepC.Color) or White;
            PL.Weapon.Visible = true;
            else
            PL.Weapon.Visible = false;
        end;

        if Flags[P .. "HealthBar"] == true then
            local LowC = Flags[P .. "HealthLow"];
            local MidC = Flags[P .. "HealthMid"];
            local HighC = Flags[P .. "HealthHigh"];
            PL.HealthGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, (LowC and LowC.Color) or Color3.fromRGB(200, 0, 0)),
                ColorSequenceKeypoint.new(0.5, (MidC and MidC.Color) or Color3.fromRGB(200, 200, 0)),
                ColorSequenceKeypoint.new(1, (HighC and HighC.Color) or Color3.fromRGB(0, 200, 0)),
            });
            PL.HealthBar.Visible = true;
            else
            PL.HealthBar.Visible = false;
        end;

        Render.Frame.Visible = true;
        Camera = PrevCamera;
    end);

    local ESPFlagKeys = {
        "ESPEnabled", "MaxDistance", "BoundingBox", "BoxStyle", "BoxColor", "BoxOutlineColor",
        "HealthBar", "HealthText", "HealthLow", "HealthMid", "HealthHigh", "Name", "NameColor", "UseDisplayName",
        "Distance", "DistanceColor", "Weapon", "WeaponColor", "WeaponImage", "WeaponImageColor", "Skeleton", "SkeletonColor", "SkeletonThickness",
        "Chams", "ChamsMethod", "ChamsVisibleColor", "ChamsHiddenColor", "ChamsOutlineColor", "ChamsVisibleTextured",
        "ChamsVisibleQuality", "ChamsHiddenTextured", "ChamsHiddenQuality", "Glow", "GlowStyle", "GlowColor",
        "ChamsColor", "ChamsAdornGlow", "ChamsAdornGlowColor",
        "Flags", "FlagList", "FlagStatusColor",
        "ReloadingColor", "AimingColor", "HealingColor", "OriginShiftFlagColor", "TargetShiftFlagColor", "ResolvedFlagColor",
        "ModelSandboxing", "ModelMaterial", "ModelReflectance", "ModelReflectanceMul", "ModelColor",
        "ArmorSandboxing", "ArmorMaterial", "ArmorReflectance", "ArmorReflectanceMul", "ArmorColor",
    };
    local ESPFlagKeysAI = {};
    for I = 1, #ESPFlagKeys do ESPFlagKeysAI[I] = "AI" .. ESPFlagKeys[I]; end;

    Entities.Step = LPH_NO_VIRTUALIZE(function(self, _SettingsArg, PreviewList)
        if PreviewList then
            local Cam = self.Camera or Cache.Workspace.CurrentCamera;
            for I = 1, #PreviewList do
                RenderPreview(self, PreviewList[I], Cam);
            end;
            return;
        end;

        local Now = tick();
        local Dt = Now - self.LastStep;
        Camera = Cache.Workspace.CurrentCamera;
        local CameraCF = Camera.CFrame;
        if Dt < (1 / self.FPS) then return; end;
        self.LastStep = Now;

        if Flags.ESPEnabled ~= true and Flags.AIESPEnabled ~= true then
            if not self.AllHidden then
                self.AllHidden = true;
                for _, Entity in next, self.Main.Cache do
                    local Render = Entity.Render;
                    if Render and not Entity.IsPreview then
                        if Render.SbActive then DestroySandbox(Render); end;
                        HideEsp(Render);
                    end;
                end;
            end;
            return;
        end;
        self.AllHidden = false;

        self.Camera = Camera;
        local CameraPos = CameraCF.Position;
        local ToVP = Camera.WorldToViewportPoint;
        local ClientChar = Client.Character;
        local ClientHead = ClientChar and ClientChar:FindFirstChild("Head");
        local VisOrigin = (ClientHead and ClientHead.Position) or CameraPos;
        local FadeSpeed = tonumber(Flags.ESPFadeSpeed) or self.FadeSpeed;
        local FadeAlpha = 1 - math.exp(-FadeSpeed * Dt);
        local TextSize = tonumber(Flags.ESPFontSize) or tonumber(Flags.ESPTextSize) or self.TextSize;

        local VisInterval = tonumber(Flags.ESPVisInterval) or 0.2;
        local AnimInterval = tonumber(Flags.ESPAnimInterval) or 0.25;

        if not self.SnapP then self.SnapP = {}; self.SnapA = {}; end;
        local SnapP, SnapA = self.SnapP, self.SnapA;
        for I = 1, #ESPFlagKeys do
            local K = ESPFlagKeys[I];
            SnapP[K] = Flags[K];
            SnapA[K] = Flags[ESPFlagKeysAI[I]];
        end;
        local DP = tonumber(SnapP.MaxDistance) or self.MaxDistance;
        SnapP.MaxDistSq = DP * DP;
        local DA = tonumber(SnapA.MaxDistance) or self.MaxDistance;
        SnapA.MaxDistSq = DA * DA;

        for I = 1, 2 do
            local Snap = I == 1 and SnapP or SnapA;
            if Snap.Flags == true then
                local FlagList = Snap.FlagList;
                Snap.SelStatus      = FlagSelected(FlagList, "Status");
                Snap.SelVisible     = FlagSelected(FlagList, "Visible");
                Snap.SelReloading   = FlagSelected(FlagList, "Reloading");
                Snap.SelAiming      = FlagSelected(FlagList, "Aiming");
                Snap.SelOriginShift = FlagSelected(FlagList, "Origin Shift");
                Snap.SelTargetShift = FlagSelected(FlagList, "Target Shift");
                Snap.SelCrossShift  = FlagSelected(FlagList, "Cross Shift");
                Snap.SelResolved    = FlagSelected(FlagList, "Resolved");
                Snap.SelHealing     = FlagSelected(FlagList, "Healing");
            end;
        end;

        local TargetManipulated, TargetEntity, TargetPartChar, TargetManipChar = false;
        if Targeting and Targeting.Manipulated then
            TargetManipulated = true;
            TargetEntity = Targeting.Target;
            TargetPartChar = OwnerModel(Targeting.TargetPart);
            TargetManipChar = OwnerModel(Targeting.ManipulatedPart);
        end;

        for Pointer, Entity in next, self.Main.Cache do
            local Render = Entity.Render;
            if not Render then continue; end;

            local P = Entity.Prefix;
            local F = P == "AI" and SnapA or SnapP;
            local MasterOn = F.ESPEnabled == true or Entity.IsPreview;
            if not MasterOn then
                if Render.SbActive then DestroySandbox(Render); end;
                HideEsp(Render);
                continue;
            end;

            local Char = Entity.Player and Entity.Player.Character or Entity.Pointer;
            if typeof(Char) ~= "Instance" then
                HideEsp(Render);
                continue;
            end;
            if Char ~= Entity.Character then
                Entity.Character = Char;
                RefreshParts(Entity);
            elseif Now - (Entity.LastPartRefresh or 0) > 2 + ((Entity.Index or 0) % 10) * 0.1 then
                RefreshParts(Entity);
            end;

            if Entity.Player and Now - (Entity.LastClassRefresh or 0) > 3 then
                Entity.LastClassRefresh = Now;
                Entity.IsModerator = ComputeModerator(Entity.Player);
                local Status = (Library and type(Library.PlayerTags) == 'table' and Library.PlayerTags[Entity.Player.Name]) or nil;
                if Status == 'None' or Status == '' then Status = nil; end;
                Entity.IsFriendly = Entity.IsFriendsList == true or Status == "Friend" or Status == "Friendly";
                Entity.IsEnemy = Status == "Enemy";
                Entity.IsCaution = Status == "Caution";
            end;

            local Hrp = Entity.RootPart;
            local Hum = Entity.Humanoid;

            if not Entity.IsCheater and Hrp then
                local VY = Hrp.AssemblyLinearVelocity.Y;
                if VY > 1300 or VY < -1300 then Entity.IsCheater = true; end;
            end;

            local MaxDistSq = F.MaxDistSq;

            local IsAlive = Hrp and Hrp.Parent and Hum and Hum.Health > 0;
            local Pos, Size, Visible, Dist;
            local DeathFade = 0;

            if IsAlive then
                Render.DeathFade = nil;
                local Dx = CameraPos.X - Hrp.Position.X;
                local Dy = CameraPos.Y - Hrp.Position.Y;
                local Dz = CameraPos.Z - Hrp.Position.Z;
                local DistSq = Dx * Dx + Dy * Dy + Dz * Dz;
                if DistSq > MaxDistSq then HideEsp(Render); continue; end;

                local RootVP = ToVP(Camera, Hrp.Position);
                if RootVP.Z <= 0 then HideEsp(Render); continue; end;

                local FastChecked;
                Pos, Size, Visible, FastChecked = FastRootBox(Entity.RootPart, DistSq);
                if not FastChecked then
                    Pos, Size, Visible = BoxMath(Entity.RenderParts, Entity.RootPart);
                end;
                if not Visible then HideEsp(Render); continue; end;

                Dist = math.sqrt(DistSq);
                Render.LastPos = Pos;
                Render.LastSize = Size;
                Render.LastDist = Dist;
                Render.LastWorldPos = Hrp.Position;
                Render.LastBoxOffsetX = Pos.X - RootVP.X;
                Render.LastBoxOffsetY = Pos.Y - RootVP.Y;
            else
                if not Render.LastWorldPos then HideEsp(Render); continue; end;
                local Df = (Render.DeathFade or 0) + FadeAlpha * (1 - (Render.DeathFade or 0));
                if Df >= 0.99 then HideEsp(Render); continue; end;
                local DeathVP = ToVP(Camera, Render.LastWorldPos);
                if DeathVP.Z <= 0 then HideEsp(Render); continue; end;
                Render.DeathFade = Df;
                DeathFade = Df;
                Pos = Vector2.new(DeathVP.X + (Render.LastBoxOffsetX or 0), DeathVP.Y + (Render.LastBoxOffsetY or 0));
                Size = Render.LastSize;
                Dist = Render.LastDist or 0;
                Visible = true;
            end;

            local Fade = DeathFade;
            local InvFade = 1 - Fade;

            local IndicatorColor;
            if Flags["TargetStatusColor"] ~= false then
                local IndType;
                if TargetManipulated and (TargetEntity == Entity
                    or TargetPartChar == Char or TargetManipChar == Char) then
                    IndType = Targeting.ManipulatedType;
                elseif (Fallen.RagebotVisualUntil or 0) > Now and Fallen.RagebotVisualCharacter == Char then
                    IndType = Fallen.RagebotVisualType;
                end;
                if not IndType and Fallen.RageStatus then
                    IndType = Fallen.RageStatus[Entity];
                end;
                if IndType then
                    if IndType == "CrossShift" then
                        local O = Flags.OriginShiftColor;
                        local T = Flags.TargetShiftColor;
                        IndicatorColor = ((O and O.Color) or NewRGB(255, 80, 80)):Lerp((T and T.Color) or NewRGB(255, 200, 69), 0.5);
                    else
                        local Picker;
                        if IndType == "OriginShift" or IndType == "Bullet TP" or IndType == "Resolved" then Picker = Flags.OriginShiftColor;
                        elseif IndType == "Wallbang" then Picker = Flags.WallbangColor;
                        elseif IndType == "TargetShift" then Picker = Flags.TargetShiftColor; end;
                        IndicatorColor = Picker and Picker.Color;
                    end;
                end;
            end;

            local BoxFlag = F.BoundingBox == true;
            local BoxStyle = F.BoxStyle or "Corner";
            local BoxC = F.BoxColor;
            local BoxColor = IndicatorColor or (BoxC and BoxC.Color) or White;
            local BoxTrans = ((BoxC and BoxC.Transparency) or 0) * InvFade + Fade;
            local BoxOC = F.BoxOutlineColor;
            local BoxOutlineColor = (BoxOC and BoxOC.Color) or Black;
            local BoxOutlineTrans = ((BoxOC and BoxOC.Transparency) or 0) * InvFade + Fade;
            local CornerMode = BoxFlag and BoxStyle == "Corner";
            local StrokeMode = BoxFlag and not CornerMode;

            if Render.SideBoxStyle ~= StrokeMode then
                Render.SideBoxStyle = StrokeMode;
                if StrokeMode then
                    Render.Sides.Right.Frame.Position = UDim2.new(1, 7, 0, -6);
                    Render.Sides.Top.Frame.Position = UDim2.new(0, 0, 0, -7);
                    Render.Sides.Bottom.Frame.Position = UDim2.new(0, 0, 1, 5);
                else
                    Render.Sides.Right.Frame.Position = UDim2.new(1, 4, 0, -3);
                    Render.Sides.Top.Frame.Position = UDim2.new(0, 0, 0, -4);
                    Render.Sides.Bottom.Frame.Position = UDim2.new(0, 0, 1, 2);
                end;
            end;

            Render.Frame.Position = UDim2.fromOffset(Pos.X, Pos.Y);
            Render.Frame.Size = UDim2.fromOffset(Size.X, Size.Y);

            if CornerMode then
                if Render.BoxState ~= 1 then
                    Render.BoxState = 1;
                    Render.Box.Visible = false;
                end;
                local Corners = Render.Corners;
                local CornerOutlines = Render.CornerOutlines;
                if not Render.CornerScaleSizing then
                    Render.CornerScaleSizing = true;
                    local HSize = UDim2.new(0.3, 0, 0, 1);
                    local HOutline = UDim2.new(0.3, 2, 0, 3);
                    local VSize = UDim2.new(0, 1, 0.3, 0);
                    local VOutline = UDim2.new(0, 3, 0.3, 2);
                    for Index = 1, #Corners do
                        if Index % 2 == 1 then
                            Corners[Index].Size = HSize;
                            CornerOutlines[Index].Size = HOutline;
                        else
                            Corners[Index].Size = VSize;
                            CornerOutlines[Index].Size = VOutline;
                        end;
                    end;
                end;
                for Index = 1, #Corners do
                    local CornerFrame = Corners[Index];
                    local OutlineFrame = CornerOutlines[Index];
                    if CornerFrame.BackgroundColor3 ~= BoxColor then CornerFrame.BackgroundColor3 = BoxColor; end;
                    if CornerFrame.BackgroundTransparency ~= BoxTrans then CornerFrame.BackgroundTransparency = BoxTrans; end;
                    if OutlineFrame.BackgroundColor3 ~= BoxOutlineColor then OutlineFrame.BackgroundColor3 = BoxOutlineColor; end;
                    if OutlineFrame.BackgroundTransparency ~= BoxOutlineTrans then OutlineFrame.BackgroundTransparency = BoxOutlineTrans; end;
                    if not CornerFrame.Visible then CornerFrame.Visible = true; end;
                    if not OutlineFrame.Visible then OutlineFrame.Visible = true; end;
                end;
            elseif StrokeMode then
                if Render.BoxState ~= 2 then
                    Render.BoxState = 2;
                    Render.Box.Visible = true;
                    for Index = 1, #Render.Corners do
                        Render.Corners[Index].Visible = false;
                        Render.CornerOutlines[Index].Visible = false;
                    end;
                end;
                local Strokes = Render.Strokes;
                if Strokes.Main.Color ~= BoxColor then Strokes.Main.Color = BoxColor; end;
                if Strokes.Main.Transparency ~= BoxTrans then Strokes.Main.Transparency = BoxTrans; end;
                if Strokes.Outer.Color ~= BoxOutlineColor then Strokes.Outer.Color = BoxOutlineColor; end;
                if Strokes.Outer.Transparency ~= BoxOutlineTrans then Strokes.Outer.Transparency = BoxOutlineTrans; end;
                if Strokes.Inner.Color ~= BoxOutlineColor then Strokes.Inner.Color = BoxOutlineColor; end;
                if Strokes.Inner.Transparency ~= BoxOutlineTrans then Strokes.Inner.Transparency = BoxOutlineTrans; end;
            else
                if Render.BoxState ~= 0 then
                    Render.BoxState = 0;
                    Render.Box.Visible = false;
                    for Index = 1, #Render.Corners do
                        Render.Corners[Index].Visible = false;
                        Render.CornerOutlines[Index].Visible = false;
                    end;
                end;
            end;

            if F.Name == true then
                local NameC = F.NameColor;
                local Text = Render.CachedName;
                if Text == nil or Now - (Render.NameCacheAt or 0) > 0.5 then
                    Text = Entity.Name;
                    if Entity.Player then
                        Text = (F.UseDisplayName == true and Entity.Player.DisplayName) or Entity.Player.Name;
                        if Flags['DisplayClan'] then
                            local Tag = Entity.Player:GetAttribute('ClanTag');
                            if type(Tag) == 'string' and Tag ~= '' then
                                local C = Entity.Player:GetAttribute('ClanColor');
                                if typeof(C) ~= 'Color3' then C = White; end;
                                Text = Format("<font color='rgb(%d,%d,%d)'>[%s]</font> ", Floor(C.R * 255), Floor(C.G * 255), Floor(C.B * 255), Tag) .. Text;
                            end;
                        end;
                    end;
                    Render.CachedName = Text or "";
                    Render.NameCacheAt = Now;
                    Text = Render.CachedName;
                end;
                DrawText(Render, 'Name', Text, IndicatorColor or (NameC and NameC.Color) or White, ((NameC and NameC.Transparency) or 0) * InvFade + Fade, TextSize);
            elseif Render.Labels.Name.Visible then
                Render.Labels.Name.Visible = false;
            end;

            if F.Distance == true then
                local DistC = F.DistanceColor;
                local DistInt = math.floor(Dist);
                if Render.LastDistInt ~= DistInt then
                    Render.LastDistInt = DistInt;
                    Render.LastDistText = string.format('%dST', DistInt);
                end;
                DrawText(Render, 'Distance', Render.LastDistText, IndicatorColor or (DistC and DistC.Color) or White, ((DistC and DistC.Transparency) or 0) * InvFade + Fade, TextSize);
            elseif Render.Labels.Distance.Visible then
                Render.Labels.Distance.Visible = false;
            end;

            if F.Weapon == true and Entity.Weapon then
                local WepC = F.WeaponColor;
                DrawText(Render, 'Weapon', Entity.Weapon, IndicatorColor or (WepC and WepC.Color) or White, ((WepC and WepC.Transparency) or 0) * InvFade + Fade, TextSize);
            elseif Render.Labels.Weapon.Visible then
                Render.Labels.Weapon.Visible = false;
            end;

            local WeaponIcon = Render.Labels.WeaponIcon;
            if WeaponIcon then
                local IconId = F.WeaponImage == true and Entity.Weapon and Fallen.WeaponIcon(Entity.Weapon);
                if IconId then
                    local IconC = F.WeaponImageColor;
                    local IconColor = IndicatorColor or (IconC and IconC.Color) or White;
                    local IconTransparency = ((IconC and IconC.Transparency) or 0) * InvFade + Fade;
                    if WeaponIcon.Image ~= IconId then WeaponIcon.Image = IconId; end;
                    if WeaponIcon.ImageColor3 ~= IconColor then WeaponIcon.ImageColor3 = IconColor; end;
                    if WeaponIcon.ImageTransparency ~= IconTransparency then WeaponIcon.ImageTransparency = IconTransparency; end;
                    if not WeaponIcon.Visible then WeaponIcon.Visible = true; end;
                elseif WeaponIcon.Visible then
                    WeaponIcon.Visible = false;
                end;
            end;

            if F.HealthBar == true then
                local BtrHealth;
                if (Entity.Character and Entity.Character.Name == 'BTR') or (Entity.Pointer and typeof(Entity.Pointer) == 'Instance' and Entity.Pointer.Name == 'BTR') then
                    local Btr = Entity.Character or Entity.Pointer;
                    local Raw = Btr and Btr:GetAttribute('Health');
                    if type(Raw) == 'number' then
                        BtrHealth = Raw;
                        if not Entity.BtrMaxHealth or Raw > Entity.BtrMaxHealth then Entity.BtrMaxHealth = Raw; end;
                    end;
                end;
                local TargetPct;
                if BtrHealth then
                    TargetPct = math.clamp(BtrHealth / math.max(1, Entity.BtrMaxHealth or BtrHealth), 0, 1);
                else
                    TargetPct = Hum and math.clamp(Hum.Health / math.max(1, Hum.MaxHealth), 0, 1) or 0;
                end;
                local DisplayedPct = Render.DisplayedHealth;
                if not DisplayedPct or not Render.Frame.Visible then
                    DisplayedPct = TargetPct;
                else
                    local Alpha = 1 - math.exp(-12 * Dt);
                    DisplayedPct = DisplayedPct + (TargetPct - DisplayedPct) * Alpha;
                    if math.abs(TargetPct - DisplayedPct) < 0.001 then DisplayedPct = TargetPct; end;
                end;
                Render.DisplayedHealth = DisplayedPct;

                local LowC = F.HealthLow;
                local MidC = F.HealthMid;
                local HighC = F.HealthHigh;
                local HealthLow = IndicatorColor or (LowC and LowC.Color) or EspHealthLow;
                local HealthMid = IndicatorColor or (MidC and MidC.Color) or EspHealthMid;
                local HealthHigh = IndicatorColor or (HighC and HighC.Color) or EspHealthHigh;
                local HealthTextColor;
                if DisplayedPct < 0.5 then
                    HealthTextColor = HealthLow:Lerp(HealthMid, DisplayedPct * 2);
                else
                    HealthTextColor = HealthMid:Lerp(HealthHigh, (DisplayedPct - 0.5) * 2);
                end;

                local HealthLabel = Render.Labels.HealthText;
                if HealthLabel then
                    if F.HealthText ~= true or (not BtrHealth and TargetPct >= 1) then
                        if HealthLabel.Visible then HealthLabel.Visible = false; end;
                    else
                        local HpInt = BtrHealth and math.floor(BtrHealth + 0.5) or math.floor(DisplayedPct * 100 + 0.5);
                        if Render.LastHpInt ~= HpInt then
                            Render.LastHpInt = HpInt;
                            Render.LastHpText = string.format('%d', HpInt);
                        end;
                        DrawText(Render, 'HealthText', Render.LastHpText, HealthTextColor, Fade, TextSize);
                        local HealthPos = 1 - DisplayedPct;
                        if Render.HealthTextPos ~= HealthPos then
                            Render.HealthTextPos = HealthPos;
                            HealthLabel.Position = UDim2.new(0.5, 0, HealthPos, 0);
                        end;
                    end;
                end;

                local Side = Render.Sides.Left;
                local Grad = Side.Grad;
                if Render.GradLow ~= HealthLow or Render.GradMid ~= HealthMid or Render.GradHigh ~= HealthHigh then
                    Render.GradLow = HealthLow;
                    Render.GradMid = HealthMid;
                    Render.GradHigh = HealthHigh;
                    Grad.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, HealthLow),
                        ColorSequenceKeypoint.new(0.5, HealthMid),
                        ColorSequenceKeypoint.new(1, HealthHigh),
                    });
                end;

                local WantBoxStyle = F.BoundingBox == true and BoxStyle == "Box";
                if Render.HbBoxStyle ~= WantBoxStyle then
                    Render.HbBoxStyle = WantBoxStyle;
                    if WantBoxStyle then
                        Side.Hb.Position = UDim2.new(0, -7, 0, -3);
                        Side.Hb.Size = UDim2.new(0, 1, 1, 6);
                    else
                        Side.Hb.Position = UDim2.new(0, -4, 0, 0);
                        Side.Hb.Size = UDim2.new(0, 1, 1, 0);
                    end;
                end;
                Side.HbFill.Size = UDim2.new(1, 0, 1 - DisplayedPct, 0);
                if Side.Hb.BackgroundTransparency ~= Fade then Side.Hb.BackgroundTransparency = Fade; end;
                if Side.HbFill.BackgroundTransparency ~= Fade then Side.HbFill.BackgroundTransparency = Fade; end;
                if Side.HbStroke and Side.HbStroke.Transparency ~= Fade then Side.HbStroke.Transparency = Fade; end;
                if not Render.BarVisible then
                    Render.BarVisible = true;
                    Side.Hb.Visible = true;
                    Side.HbFill.Visible = true;
                end;
            else
                if Render.Labels.HealthText.Visible then Render.Labels.HealthText.Visible = false; end;
                Render.BarVisible = false;
                if Render.Sides.Left.Hb.Visible then Render.Sides.Left.Hb.Visible = false; end;
            end;

            if F.Chams == true and (F.ChamsMethod or 'Highlight') == 'Adornment' then
                if Render.Chams.BuiltMethod ~= 'Adornment' or not Render.Chams.AdornChr
                    or Render.Chams.BuiltRoot ~= Entity.RootPart or Render.Chams.BuiltCount ~= #Entity.RenderParts then
                    DestroyChams(Render);
                    BuildAdornChams(Render, Char);
                    Render.Chams.BuiltMethod = 'Adornment';
                    Render.Chams.BuiltRoot = Entity.RootPart;
                    Render.Chams.BuiltCount = #Entity.RenderParts;
                end;
                local Adorns = Render.Chams.Adorns;
                if Adorns then
                    local FillC = F.ChamsColor;
                    local GlowC = F.ChamsAdornGlowColor;
                    local FillColor = IndicatorColor or (FillC and FillC.Color) or White;
                    local FillTrans = ((FillC and FillC.Transparency) or 0) * InvFade + Fade;
                    local GlowOn = F.ChamsAdornGlow == true;
                    local GlowColor = (GlowC and GlowC.Color) or Black;
                    local GlowTrans = ((GlowC and GlowC.Transparency) or 0) * InvFade + Fade;
                    for Index = 1, #Adorns do
                        local Entry = Adorns[Index];
                        local Adorn = Entry.Adorn;
                        if not Adorn.Visible then Adorn.Visible = true; end;
                        if not Entry.Outline then
                            if Adorn.Color3 ~= FillColor then Adorn.Color3 = FillColor; end;
                            if Adorn.Transparency ~= FillTrans then Adorn.Transparency = FillTrans; end;
                        else
                            if GlowOn then
                                if not Adorn.AlwaysOnTop then Adorn.AlwaysOnTop = true; end;
                                if Adorn.Color3 ~= GlowColor then Adorn.Color3 = GlowColor; end;
                                if Adorn.Transparency ~= GlowTrans then Adorn.Transparency = GlowTrans; end;
                            else
                                if Adorn.AlwaysOnTop then Adorn.AlwaysOnTop = false; end;
                                if Adorn.Color3 ~= Black then Adorn.Color3 = Black; end;
                                if Adorn.Transparency ~= Fade then Adorn.Transparency = Fade; end;
                            end;
                        end;
                    end;
                end;
            elseif F.Chams == true then
                if Render.Chams.BuiltMethod == 'Adornment' then DestroyChams(Render); end;
                Render.Chams.BuiltMethod = 'Highlight';
                if not Render.Chams.ChamsChr or Render.Chams.BuiltRoot ~= Entity.RootPart or Render.Chams.BuiltCount ~= #Entity.RenderParts then
                    BuildChams(Render, Char);
                    Render.Chams.BuiltRoot = Entity.RootPart;
                    Render.Chams.BuiltCount = #Entity.RenderParts;
                end;
                local VisibleCham = Render.Chams.Visible;
                local HiddenCham = Render.Chams.Hidden;
                if VisibleCham and HiddenCham then
                    local VisC = F.ChamsVisibleColor;
                    local HidC = F.ChamsHiddenColor;
                    local OutC = F.ChamsOutlineColor;
                    local VisColor = IndicatorColor or (VisC and VisC.Color) or White;
                    local HidColor = IndicatorColor or (HidC and HidC.Color) or White;
                    local OutColor = (OutC and OutC.Color) or Black;
                    local OutTrans = ((OutC and OutC.Transparency) or 0) * InvFade + Fade;
                    local NeonOn = F.Glow == true and (F.GlowStyle or "Particle") == "Neon";
                    local VisBase = F.ChamsVisibleTextured == true and -(tonumber(F.ChamsVisibleQuality) or 4.8) or ((VisC and VisC.Transparency) or 0);
                    local HidBase = (F.ChamsHiddenTextured == true and not NeonOn) and -(tonumber(F.ChamsHiddenQuality) or 4.8) or ((HidC and HidC.Transparency) or 0);
                    local VisTrans = VisBase * InvFade + Fade;
                    local HidTrans = HidBase * InvFade + Fade;

                    if VisibleCham.FillColor ~= VisColor then VisibleCham.FillColor = VisColor; end;
                    if VisibleCham.OutlineColor ~= OutColor then VisibleCham.OutlineColor = OutColor; end;
                    if VisibleCham.FillTransparency ~= VisTrans then VisibleCham.FillTransparency = VisTrans; end;
                    if VisibleCham.OutlineTransparency ~= OutTrans then VisibleCham.OutlineTransparency = OutTrans; end;
                    if not VisibleCham.Enabled then VisibleCham.Enabled = true; end;

                    if HiddenCham.FillColor ~= HidColor then HiddenCham.FillColor = HidColor; end;
                    if HiddenCham.OutlineColor ~= OutColor then HiddenCham.OutlineColor = OutColor; end;
                    if HiddenCham.FillTransparency ~= HidTrans then HiddenCham.FillTransparency = HidTrans; end;
                    if HiddenCham.OutlineTransparency ~= OutTrans then HiddenCham.OutlineTransparency = OutTrans; end;
                    if not HiddenCham.Enabled then HiddenCham.Enabled = true; end;

                    local GlowOn = F.Glow == true;
                    if GlowOn then
                        local GlowStyle = F.GlowStyle or "Particle";
                        local GlowC = F.GlowColor;
                        local GlowColor = (GlowC and GlowC.Color) or White;
                        if not Render.Chams.GlowChr or Render.Chams.GlowStyle ~= GlowStyle then
                            Render.Chams.GlowStyle = GlowStyle;
                            BuildGlow(Render, Char, GlowColor, GlowStyle);
                        end;
                    elseif Render.Chams.GlowChr then
                        DestroyGlow(Render);
                    end;
                end;
            elseif Render.Chams.ChamsChr or Render.Chams.AdornChr then
                DestroyChams(Render);
                Render.Chams.BuiltMethod = nil;
            end;

            if F.ModelSandboxing or F.ArmorSandboxing or Render.SbActive then
                ApplySandbox(Entity, Render, F, Char, Now);
            end;

            if F.Skeleton == true then
                if not Render.Skeleton then
                    BuildSkeleton(Render, Char);
                    Render.SkelThick = nil;
                end;
                local SkelC = F.SkeletonColor;
                local SkelColor = IndicatorColor or (SkelC and SkelC.Color) or White;
                local SkelTrans = ((SkelC and SkelC.Transparency) or 0) * InvFade + Fade;
                local SkelAlpha = 1 - SkelTrans;
                if SkelAlpha < 0 then SkelAlpha = 0; elseif SkelAlpha > 1 then SkelAlpha = 1; end;
                local SkelThick = tonumber(F.SkeletonThickness) or 1;
                local SkelDirty = Render.SkelThick ~= SkelThick
                    or Render.SkelAlpha ~= SkelAlpha
                    or Render.SkelColor ~= SkelColor;
                if SkelDirty then
                    Render.SkelThick = SkelThick;
                    Render.SkelAlpha = SkelAlpha;
                    Render.SkelColor = SkelColor;
                end;
                local BodyParts = Entity.BodyParts;
                local JS = Render.JointScreen;
                if not JS then JS = {}; Render.JointScreen = JS; end;
                for Name in next, SkeletonNodes do
                    local J = JS[Name];
                    if not J then J = {}; JS[Name] = J; end;
                    local Pos = BonePos(BodyParts, Name);
                    if Pos then
                        local V = ToVP(Camera, Pos);
                        J.X, J.Y, J.On = V.X, V.Y, V.Z > 0;
                    else
                        J.On = false;
                    end;
                end;
                local Skel = Render.Skeleton;
                for Index = 1, #Skel do
                    local Item = Skel[Index];
                    local Bone = Item.Bone;
                    local A = JS[Bone[1]];
                    local B = JS[Bone[2]];
                    local Outline = Item.Outline;
                    local Fill = Item.Fill;
                    if A and B and A.On and B.On then
                        local From = NewVector2(A.X, A.Y);
                        local To = NewVector2(B.X, B.Y);
                        Outline.From = From;
                        Outline.To = To;
                        Fill.From = From;
                        Fill.To = To;
                        if SkelDirty then
                            Outline.Thickness = SkelThick + 2;
                            Outline.Transparency = SkelAlpha;
                            Fill.Thickness = SkelThick;
                            Fill.Color = SkelColor;
                            Fill.Transparency = SkelAlpha;
                        end;
                        if not Outline.Visible then Outline.Visible = true; end;
                        if not Fill.Visible then Fill.Visible = true; end;
                    else
                        if Outline.Visible then Outline.Visible = false; end;
                        if Fill.Visible then Fill.Visible = false; end;
                    end;
                end;
            elseif Render.Skeleton then
                DestroySkeleton(Render);
            end;

            local FlagsByPos = Render.FlagsByPos;
            if FlagsByPos then
                FlagsByPos.Top = nil;
                FlagsByPos.Right = nil;
                FlagsByPos.Bottom = nil;
                FlagsByPos.Left = nil;
            else
                FlagsByPos = {};
                Render.FlagsByPos = FlagsByPos;
            end;
            if F.Flags == true then
                local StatusOn      = F.SelStatus;
                local VisibleOn     = F.SelVisible;
                local ReloadingOn   = F.SelReloading;
                local AimingOn      = F.SelAiming;
                local OriginShiftOn = F.SelOriginShift;
                local TargetShiftOn = F.SelTargetShift;
                local CrossShiftOn  = F.SelCrossShift;
                local ResolvedOn    = F.SelResolved;
                local HealingOn     = F.SelHealing;

                if StatusOn then
                    local StatusText, StatusColor;
                    if Entity.IsCheater then StatusText = "Cheater";
                    elseif Entity.IsModerator then StatusText = "MOD";
                    elseif Entity.IsEnemy then StatusText = "Enemy";
                    elseif Entity.IsCaution then StatusText = "Caution"; StatusColor = Library.PlayerTagColors and Library.PlayerTagColors.Caution; end;
                    if StatusText then
                        local SC = F.FlagStatusColor;
                        local C = StatusColor or (SC and SC.Color) or EspFlagStatus;
                        if Render.LastStatusText ~= StatusText or Render.LastStatusColor ~= C then
                            Render.LastStatusText = StatusText;
                            Render.LastStatusColor = C;
                            Render.LastStatusHTML = ColorTag(C, StatusText);
                        end;
                        FlagsByPos.Top = Render.LastStatusHTML;
                    end;
                end;
                if VisibleOn and Entity.RootPart then
                    if Now - (Entity.LastVisCheck or 0) > VisInterval then
                        Entity.LastVisCheck = Now;
                        if not LosParams then
                            LosParams = RaycastParams.new();
                            LosParams.FilterType = Enum.RaycastFilterType.Exclude;
                            LosParams.IgnoreWater = true;
                        end;
                        LosParams.FilterDescendantsInstances = { Client.Character, Char };
                        local Visible = false;
                        local Candidates = { Entity.RootPart };
                        local Head = Entity.BodyParts and Entity.BodyParts.Head;
                        if Head then Candidates[#Candidates + 1] = Head; end;
                        for i = 1, #Candidates do
                            local Delta = Candidates[i].Position - VisOrigin;
                            if Delta.Magnitude < 0.01 or Cache.Workspace:Raycast(VisOrigin, Delta, LosParams) == nil then
                                Visible = true;
                                break;
                            end;
                        end;
                        Entity.Visible = Visible;
                    end;
                    if Entity.Visible then
                        FlagsByPos.Right = "<font color='rgb(10,240,20)'>VIS</font>";
                    end;
                end;

                local Bottom = Render.FlagBottom;
                if Bottom then Clear(Bottom); else Bottom = {}; Render.FlagBottom = Bottom; end;

                if (ReloadingOn or AimingOn or HealingOn) and Entity.Humanoid then
                    if Now - (Entity.LastAnimCheck or 0) > 0.1 then
                        Entity.LastAnimCheck = Now;
                        local Aiming, Reloading, Healing = false, false, false;
                        local Root = Entity.Humanoid.RootPart;
                        local Weapon = Entity.Weapon;
                        if Root and Weapon then
                            pcall(function()
                                local MagIn, MagOut;
                                if Weapon == 'Crossbow' then
                                    MagIn = Root:FindFirstChild('CrossbowPlaceArrow');
                                    MagOut = Root:FindFirstChild('CrossbowPull');
                                else
                                    MagIn = Root:FindFirstChild(Weapon .. 'MagIn');
                                    MagOut = Root:FindFirstChild(Weapon .. 'MagOut');
                                end;
                                if (MagIn and MagIn.IsPlaying) or (MagOut and MagOut.IsPlaying) then
                                    Reloading = true;
                                end;
                                if Weapon == 'Wooden Bow' then
                                    local Draw = Root:FindFirstChild('Wooden BowDraw');
                                    if Draw and Draw.IsPlaying then Aiming = true; end;
                                end;
                            end);
                        end;
                        local Ok, Tracks = pcall(Entity.Humanoid.GetPlayingAnimationTracks, Entity.Humanoid);
                        if Ok and Tracks then
                            for _, Track in next, Tracks do
                                local Anim = Track.Animation;
                                local Id = Anim and Anim.AnimationId;
                                if Id then
                                    if Id == AimingAnimationId then Aiming = true; end;
                                    if HealingAnimationIds[Id] then Healing = true; end;
                                end;
                            end;
                        end;
                        Entity.AnimAiming = Aiming;
                        Entity.AnimReloading = Reloading;
                        Entity.AnimHealing = Healing;
                    end;
                    if ReloadingOn and Entity.AnimReloading then
                        Bottom[#Bottom + 1] = ColorTag((F.ReloadingColor and F.ReloadingColor.Color) or NewRGB(255, 170, 40), "RELOAD");
                    end;
                    if AimingOn and Entity.AnimAiming then
                        Bottom[#Bottom + 1] = ColorTag((F.AimingColor and F.AimingColor.Color) or NewRGB(120, 200, 255), "AIM");
                    end;
                    if HealingOn and Entity.AnimHealing then
                        Bottom[#Bottom + 1] = ColorTag((F.HealingColor and F.HealingColor.Color) or NewRGB(80, 230, 120), "HEALING");
                    end;
                end;

                if OriginShiftOn or TargetShiftOn or CrossShiftOn or ResolvedOn then
                    local IndType;
                    if Targeting and (TargetManipulated or (Fallen.RagebotVisualUntil or 0) > Now) then
                        if TargetManipulated and (TargetEntity == Entity
                            or TargetPartChar == Char or TargetManipChar == Char) then
                            IndType = Targeting.ManipulatedType;
                        elseif (Fallen.RagebotVisualUntil or 0) > Now and Fallen.RagebotVisualCharacter == Char then
                            IndType = Fallen.RagebotVisualType;
                        end;
                    end;
                    if IndType then
                        if CrossShiftOn and IndType == "CrossShift" then
                            local OC = (F.OriginShiftFlagColor and F.OriginShiftFlagColor.Color) or NewRGB(255, 123, 8);
                            local TC = (F.TargetShiftFlagColor and F.TargetShiftFlagColor.Color) or NewRGB(112, 255, 247);
                            Bottom[#Bottom + 1] = ColorTag(OC:Lerp(TC, 0.5), "CROSS SHIFT");
                        elseif OriginShiftOn and IndType == "OriginShift" then
                            Bottom[#Bottom + 1] = ColorTag((F.OriginShiftFlagColor and F.OriginShiftFlagColor.Color) or NewRGB(255, 80, 80), "ORIGIN SHIFT");
                        elseif (OriginShiftOn or TargetShiftOn) and IndType == "Wallbang" then
                            Bottom[#Bottom + 1] = ColorTag((F.OriginShiftFlagColor and F.OriginShiftFlagColor.Color) or NewRGB(255, 80, 80), "WALLBANG");
                        elseif TargetShiftOn and IndType == "TargetShift" then
                            Bottom[#Bottom + 1] = ColorTag((F.TargetShiftFlagColor and F.TargetShiftFlagColor.Color) or NewRGB(255, 160, 60), "TARGET SHIFT");
                        elseif ResolvedOn and IndType == "Resolved" then
                            Bottom[#Bottom + 1] = ColorTag((F.ResolvedFlagColor and F.ResolvedFlagColor.Color) or NewRGB(190, 120, 255), "RESOLVED");
                        end;
                    end;
                end;

                if #Bottom > 0 then
                    local BottomText = Concat(Bottom, "<br/>");
                    FlagsByPos.Right = FlagsByPos.Right and (FlagsByPos.Right .. "<br/>" .. BottomText) or BottomText;
                end;
            end;

            local FlagLabels = Render.Labels.Flags;
            for PosName, Label in next, FlagLabels do
                local Txt = FlagsByPos[PosName];
                if Txt then
                    if Label.Text ~= Txt then Label.Text = Txt; end;
                    if Label.TextSize ~= 9 then Label.TextSize = 9; end;
                    if Label.FontFace ~= TextFont then Label.FontFace = TextFont; end;
                    if Label.TextTransparency ~= Fade then Label.TextTransparency = Fade; end;
                    local FlagStroke = StrokeCache[Label];
                    if FlagStroke == nil then
                        FlagStroke = Label:FindFirstChildOfClass("UIStroke") or false;
                        StrokeCache[Label] = FlagStroke;
                    end;
                    if FlagStroke and FlagStroke.Transparency ~= Fade then FlagStroke.Transparency = Fade; end;
                    if not Label.Visible then Label.Visible = true; end;
                elseif Label.Visible then
                    Label.Visible = false;
                end;
            end;

            Render.Frame.Visible = true;
            Render.Shown = true;
        end;
    end);
    Entities.Load = LPH_NO_VIRTUALIZE(function(self)
        if self.Loaded then return; end;
        self:Init();
        for _, Player in next, Cache.Players:GetPlayers() do
            if Player ~= Client and not self.Main.Cache[Player] then
                self.Global:New(Player, { Player = Player, Name = Player.Name, Class = "Player", ClassType = "Player" });
            end;
        end;
        self.Connections.PlayerAdded = Cache.Players.PlayerAdded:Connect(function(Player)
            if Player ~= Client and not self.Main.Cache[Player] then
                self.Global:New(Player, { Player = Player, Name = Player.Name, Class = "Player", ClassType = "Player" });
            end;
        end);
        self.Connections.PlayerRemoving = Cache.Players.PlayerRemoving:Connect(function(Player)
            local Entity = self.Main.Cache[Player];
            if Entity then Entity:Remove(); end;
        end);
        local function CacheAIModel(Model)
            if Model and typeof(Model) == "Instance" and Model:IsA("Model") and Model:FindFirstChildOfClass("Humanoid") and not self.Main.Cache[Model] then
                self.Global:New(Model, { Name = Model.Name, Character = Model, Class = "AI", ClassType = "AI" });
            end;
        end;
        local function AddAIFolder(Folder)
            for _, Model in next, Folder:GetChildren() do CacheAIModel(Model); end;
            table.insert(self.Connections, Folder.ChildAdded:Connect(function(Model)
                task.defer(CacheAIModel, Model);
            end));
            table.insert(self.Connections, Folder.ChildRemoved:Connect(function(Model)
                local Entity = self.Main.Cache[Model];
                if Entity then Entity:Remove(); end;
            end));
        end;
        local Military = Cache.Workspace:FindFirstChild("Military");
        if Military then
            for _, Folder in next, Military:GetChildren() do AddAIFolder(Folder); end;
            table.insert(self.Connections, Military.ChildAdded:Connect(function(Folder)
                AddAIFolder(Folder);
            end));
        end;
        local Events = Cache.Workspace:FindFirstChild("Events");
        if Events then AddAIFolder(Events); end;
        self.StepBindName = 'esp' .. tostring(self.Class);
        Cache.RunService:BindToRenderStep(self.StepBindName, Enum.RenderPriority.Camera.Value + 2, function()
            if not self.CanRender then return; end;
            self:Step();
        end);
        self.Loaded = true;
    end);
    Entities.Unload = LPH_NO_VIRTUALIZE(function(self)
        if self.StepBindName then pcall(function() Cache.RunService:UnbindFromRenderStep(self.StepBindName); end); self.StepBindName = nil; end;
        if self.StepConnection then self.StepConnection:Disconnect(); self.StepConnection = nil; end;
        for _, Conn in next, self.Connections do
            if typeof(Conn) == "RBXScriptConnection" then Conn:Disconnect(); end;
        end;
        self.Connections = {};
        for _, Entity in next, self.Main.Cache do
            Entity:Remove();
        end;
        self.Loaded = false;
    end);
    local function Naming(Class, ClassCache)
        local Alias = setmetatable({ Class = Class }, { __index = Entities });
        Alias.Main = { Cache = ClassCache, Functions = Entities.Main.Functions };
        Alias.Cache = ClassCache;
        Alias.Settings = {};
        Alias.Global = Entities.Global;
        return Alias;
    end;
    Esp = Naming("Player", Entities.PlayerCache);
    AI = Naming("AI", Entities.AICache);
end;
rconsoleprint("ESP loaded\n");
do --// Legitbot
    local Workspace = Cache.Workspace;
    local UserInputService = Cache.UserInputService;
    local RunService = Cache.RunService;
    local GetMouseLocation = UserInputService.GetMouseLocation;

    local ClanControllerShared;
    local function SameTeam(Data)
        local Player = Data.Player;
        if not Player then return false; end;
        if not ClanControllerShared then
            pcall(function()
                local PS = Client:FindFirstChild('PlayerScripts');
                local CC = PS and PS:FindFirstChild('ClanController');
                if CC and type(getsenv) == 'function' then
                    local Env = getsenv(CC);
                    ClanControllerShared = Env and Env.shared;
                end;
            end);
        end;
        local TeamCache = ClanControllerShared and ClanControllerShared.cachedTeamModels;
        return (TeamCache and TeamCache[Player.UserId]) and true or false;
    end;

    local function ListStatus(Player)
        if not Player or type(Library.PlayerTags) ~= 'table' then return nil; end;
        local s = Library.PlayerTags[Player.Name];
        if s == 'None' or s == '' then return nil; end;
        return s;
    end;

    local function ListFriendly(Data)
        local s = ListStatus(Data.Player or Data.Pointer);
        return s == 'Friend' or s == 'Friendly';
    end;

    local function Bullet()
        local Char = Client.Character;
        if not Char or not ToolInfo then return nil, nil; end;
        for _, Child in next, Char:GetChildren() do
            local Cfg = ToolInfo[Child.Name];
            if type(Cfg) == 'table' and type(Cfg.Bullet) == 'table' then
                return Cfg.Bullet, Child.Name;
            end;
        end;
        return nil, nil;
    end;

    Fallen.HitPosition = function(Part, BasePosition)
        local Pos = typeof(BasePosition) == 'Vector3' and BasePosition or Part.Position;
        if not BasePosition and Fallen.UndergroundFacePosition and Fallen.IsUnderground and Part and Part.Parent
            and Flags['UndergroundResolver'] and Fallen.IsUnderground(Part.Parent) then
            Pos = Fallen.UndergroundFacePosition(Part) or Part.Position;
        end;
        if not Flags['AimAssistPrediction'] or Flags['InstantBullet'] then return Pos; end;
        local Bullet = Bullet();
        if not Bullet then return Pos; end;
        local Speed = ToNumber(Bullet.Speed);
        if not Speed or Speed <= 0 then return Pos; end;
        local Gravity = ToNumber(Bullet.Gravity) or 0;
        local Cam = Workspace.CurrentCamera or Camera;
        local Origin = Fallen.Origin() or Cam.CFrame.Position;
        local Time = (Origin - Pos).Magnitude / Speed;
        local DropG = (Flags['AimAssistMethod'] == 'pSilent') and -195 or -160;
        local Drop = -0.5 * (Gravity * DropG) * Time * Time;
        if Drop ~= Drop then Drop = 0; end;
        return Pos + NewVector3(0, Drop, 0);
    end;

    Fallen.SilentHitPosition = function(Part, BasePosition, Predict, PreservePath)
        local Pos = typeof(BasePosition) == 'Vector3' and BasePosition or Part.Position;
        local Underground = Fallen.UndergroundFacePosition and Fallen.IsUnderground
            and Part and Part.Parent and Flags['UndergroundResolver'] and Fallen.IsUnderground(Part.Parent);
        local ShiftedPosition = PreservePath == true or Underground;
        if Underground then
            return Fallen.UndergroundFacePosition(Part) or Part.Position;
        end;
        local Randomization = Clamp(ToNumber(Flags['SilentPointRandomization']) or 0, 0, 10);
        if not ShiftedPosition and Randomization > 0 then
            local Factor = Randomization / 20;
            local Offset = NewVector3(
                (Random() * 2 - 1) * Part.Size.X * Factor,
                (Random() * 2 - 1) * Part.Size.Y * Factor,
                (Random() * 2 - 1) * Part.Size.Z * Factor
            );
            Pos = Pos + Part.CFrame:VectorToWorldSpace(Offset);
        end;

        if Predict ~= false then
            Pos = Fallen.HitPosition(Part, Pos);
        end;

        local Spread = Clamp((ToNumber(Flags['SilentSpread']) or 0) / 100, 0, 1);
        if not ShiftedPosition and Spread > 0 then
            local Point;
            repeat
                Point = NewVector3(Random() * 2 - 1, Random() * 2 - 1, Random() * 2 - 1);
            until Point:Dot(Point) <= 1;
            Pos = Pos + Point * (Part.Size.Magnitude * 0.5 * Spread);
        end;

        return Pos;
    end;

    Fallen.PredictionDrop = function(AimPos)
        if not Flags['AimAssistPrediction'] or Flags['InstantBullet'] then return NewVector3(0, 0, 0); end;
        local Bullet = Bullet();
        if not Bullet then return NewVector3(0, 0, 0); end;
        local Speed = ToNumber(Bullet.Speed);
        if not Speed or Speed <= 0 then return NewVector3(0, 0, 0); end;
        local Gravity = ToNumber(Bullet.Gravity) or 0;
        local Cam = Workspace.CurrentCamera or Camera;
        local Time = (Cam.CFrame.Position - AimPos).Magnitude / Speed;
        local DropG = (Flags['AimAssistMethod'] == 'pSilent') and -195 or -160;
        local Drop = -0.5 * (Gravity * DropG) * Time * Time;
        if Drop ~= Drop then Drop = 0; end;
        return NewVector3(0, Drop, 0);
    end;

    Fallen.MeleeHit = LPH_NO_VIRTUALIZE(function(self, AttackCFrame, HitInstance, WeaponName)
        if type(Fallen.Network) ~= 'function' or not AttackCFrame or not HitInstance or not WeaponName then return false; end;
        if typeof(HitInstance) ~= 'Instance' or not HitInstance:IsA('BasePart') or not HitInstance.Parent then return false; end;

        local ServerTime = Workspace:GetServerTimeNow();
        local RoundedSeed = Round(ServerTime * 10000);
        local Rng = NewRandom(RoundedSeed);
        local RandomCode1 = Rng:NextInteger(1, 1000000000);
        local RandomCode2 = NewRandom(RoundedSeed):NextInteger(1, 10000000000);
        local AttackOrigin = AttackCFrame.Position;
        local HitCharacter = HitInstance.Parent;

        local Params = NewRayParams();
        Params.FilterType = Enum.RaycastFilterType.Include;
        Params.FilterDescendantsInstances = { HitCharacter };

        local Result = Workspace:Raycast(AttackOrigin, HitInstance.Position - AttackOrigin, Params);
        if not Result then return false; end;

        Fallen.Net(
            'Fire',
            'd\147e\001R\169#o\249,9\133\153`B4q^W\006',
            '#\250)\215\028\001U\143\237}\154\218\231Cl-\015H\001\147',
            ServerTime,
            WeaponName
        );

        task.wait();

        Fallen.Net(
            'Fire',
            'd\147e\001R\169#o\249,9\133\153`B4q^W\006',
            '\160\029\229\248\031\016pJ\140]\137-\250\171Z_\001\135\223#',
            RandomCode2,
            RandomCode1,
            Result.Material.Name,
            Result.Normal,
            HitInstance.CFrame:PointToObjectSpace(Result.Position),
            HitInstance,
            NewCFrame(AttackOrigin, HitInstance.Position),
            3
        );

        return true;
    end);

    Fallen.MeleeInstantHit = LPH_NO_VIRTUALIZE(function(ServerTime, HitInstance)
        if type(Fallen.Network) ~= 'function' or not ServerTime or not HitInstance then return false; end;
        if typeof(HitInstance) ~= 'Instance' or not HitInstance:IsA('BasePart') or not HitInstance.Parent then return false; end;

        local RoundedSeed = Round(ServerTime * 10000);
        local RandomCode1 = NewRandom(RoundedSeed):NextInteger(1, 1000000000);
        local RandomCode2 = NewRandom(RoundedSeed):NextInteger(1, 10000000000);

        local Cam = Workspace.CurrentCamera or Camera;
        local AttackOrigin = Cam and Cam.CFrame.Position;
        if not AttackOrigin then
            local Root = Client.Character and Client.Character:FindFirstChild('HumanoidRootPart');
            AttackOrigin = Root and Root.Position;
        end;
        if not AttackOrigin then return false; end;

        local HitCharacter = HitInstance.Parent;
        local Params = NewRayParams();
        Params.FilterType = Enum.RaycastFilterType.Include;
        Params.FilterDescendantsInstances = { HitCharacter };

        local Result = Workspace:Raycast(AttackOrigin, HitInstance.Position - AttackOrigin, Params);
        if not Result then return false; end;

        Fallen.Net(
            'Fire',
            'd\147e\001R\169#o\249,9\133\153`B4q^W\006',
            '\160\029\229\248\031\016pJ\140]\137-\250\171Z_\001\135\223#',
            RandomCode2,
            RandomCode1,
            Result.Material.Name,
            Result.Normal,
            HitInstance.CFrame:PointToObjectSpace(Result.Position),
            HitInstance,
            NewCFrame(AttackOrigin, HitInstance.Position),
            3
        );

        return true;
    end);

    do --// Knifebot
        local LastSwing = 0;
        local Range = 6;

        RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
            if Flags['Knifebot'] ~= true then return; end;

            local Character = Client.Character;
            local Root = Character and Character:FindFirstChild('HumanoidRootPart');
            if not Root then return; end;

            local VMFolder = Workspace:FindFirstChild('VFX');
            VMFolder = VMFolder and VMFolder:FindFirstChild('VMs');
            local Weapon = VMFolder and VMFolder:FindFirstChildOfClass('Model');
            local WeaponData = Weapon and ToolInfo and ToolInfo[Weapon.Name];
            if not (Weapon and WeaponData and rawget(WeaponData, 'Weapon') and rawget(WeaponData, 'Melee') and rawget(WeaponData.Weapon, 'Cooldown')) then
                return;
            end;

            local Now = Tick();
            local Cooldown = ToNumber(WeaponData.Weapon.Cooldown) or 0.7;
            if (Now - LastSwing) <= Cooldown then return; end;

            local BestPart, BestDistance;
            local function Process(Data)
                if Type(Data) ~= 'table' or ListFriendly(Data) then return; end;
                if Data.Health and Data.Health <= 0 then return; end;

                local Char = Data.Character;
                local Humanoid = Char and Char:FindFirstChildOfClass('Humanoid');
                if not (Char and Char.Parent and Humanoid and Humanoid.Health > 0) then return; end;

                local Target = Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart') or Char:FindFirstChildWhichIsA('BasePart');
                if not Target then return; end;

                local Distance = (Target.Position - Root.Position).Magnitude;
                if Distance <= Range and (not BestDistance or Distance < BestDistance) then
                    BestDistance = Distance;
                    BestPart = Target;
                end;
            end;

            if Esp and Esp.Main and Esp.Main.Cache then
                for _, Data in next, Esp.Main.Cache do Process(Data); end;
            end;

            if not BestPart then return; end;

            LastSwing = Now;
            local AttackCFrame = NewCFrame(Root.Position + UpVector3_3, BestPart.Position);
            task.spawn(function()
                if Fallen:MeleeHit(AttackCFrame, BestPart, Weapon.Name) and Fallen.HitResult then
                    Fallen:HitResult(BestPart, BestPart.Position);
                end;
            end);
        end));

        local RingSegments = 32;
        local RingGui = NewInstance('ScreenGui');
        RingGui.Name = 'KnifeAura';
        RingGui.IgnoreGuiInset = true;
        RingGui.ResetOnSpawn = false;
        RingGui.DisplayOrder = 10;
        RingGui.Enabled = false;
        pcall(function() RingGui.Parent = (gethui and gethui()) or Cache.CoreGui; end);

        local RingLines = {};
        for i = 1, RingSegments do
            local Line = NewInstance('Frame');
            Line.AnchorPoint = CenterVector2;
            Line.BackgroundColor3 = NewColor3(1, 1, 1);
            Line.BorderSizePixel = 0;
            Line.Visible = false;
            Line.ZIndex = 2;
            Line.Parent = RingGui;
            local Stroke = NewInstance('UIStroke');
            Stroke.Thickness = 1;
            Stroke.Color = NewColor3(1, 1, 1);
            Stroke.Parent = Line;
            RingLines[i] = { Frame = Line, Stroke = Stroke };
        end;

        local function RotateLine(Object, Thickness, From, To)
            local CenterX = (From.X + To.X) / 2;
            local CenterY = (From.Y + To.Y) / 2;
            local DX = From.X - To.X;
            local DY = From.Y - To.Y;
            Object.Position = NewUDim2(0, CenterX, 0, CenterY);
            Object.Size = NewUDim2(0, math.sqrt(DX * DX + DY * DY), 0, Thickness);
            Object.Rotation = math.deg(math.atan2(DY, DX));
        end;

        RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
            if Flags['Knifebot'] ~= true then
                if RingGui.Enabled then RingGui.Enabled = false; end;
                return;
            end;
            local Character = Client.Character;
            local Root = Character and Character:FindFirstChild('HumanoidRootPart');
            local Cam = Cache.Workspace.CurrentCamera or Camera;
            if not (Root and Cam) then
                if RingGui.Enabled then RingGui.Enabled = false; end;
                return;
            end;
            RingGui.Enabled = true;
            local Picker = Flags['KnifebotColor'];
            local Color = (Picker and Picker.Color) or NewColor3(1, 1, 1);
            local Alpha = Clamp((Picker and Picker.Transparency) or 0, 0, 1);
            local Center = Root.Position - UpVector3_3;
            for i = 1, RingSegments do
                local A1 = ((i - 1) / RingSegments) * math.pi * 2;
                local A2 = (i / RingSegments) * math.pi * 2;
                local From = Center + NewVector3(math.cos(A1), 0, math.sin(A1)) * Range;
                local To = Center + NewVector3(math.cos(A2), 0, math.sin(A2)) * Range;
                local ScreenFrom, FromVisible = Cam:WorldToViewportPoint(From);
                local ScreenTo, ToVisible = Cam:WorldToViewportPoint(To);
                local Entry = RingLines[i];
                if FromVisible or ToVisible then
                    Entry.Frame.Visible = true;
                    Entry.Frame.BackgroundColor3 = Color;
                    Entry.Frame.BackgroundTransparency = Alpha;
                    Entry.Stroke.Color = Color;
                    Entry.Stroke.Transparency = Alpha;
                    RotateLine(Entry.Frame, 1, NewVector2(ScreenFrom.X, ScreenFrom.Y), NewVector2(ScreenTo.X, ScreenTo.Y));
                else
                    Entry.Frame.Visible = false;
                end;
            end;
        end));
    end;

    do --// Autofarm
        local PathService = Cache.PathfindingService;
        local NodeName = { Stone = 'Stone_Node', Metal = 'Metal_Node', Sulfur = 'Phosphate_Node' };
        local ARRIVE_DIST2 = 2.5 * 2.5;
        local WAYPOINT_TIMEOUT = 1.2;

        local function FindTarget(Mode, RootPos)
            local Best, BestD;
            if Mode == 'Trees' then
                local Trees = Workspace:FindFirstChild('Trees');
                if Trees then
                    for _, Tree in next, Trees:GetChildren() do
                        local TreeX = Tree:FindFirstChild('TreeX');
                        local Part = TreeX and TreeX:FindFirstChild('Main');
                        if Part and Part:IsA('BasePart') then
                            local D = (RootPos - Part.Position).Magnitude;
                            if not BestD or D < BestD then BestD = D; Best = Part; end;
                        end;
                    end;
                end;
            else
                local Want = NodeName[Mode];
                local Nodes = Want and Workspace:FindFirstChild('Nodes');
                if Nodes then
                    for _, Node in next, Nodes:GetChildren() do
                        if Node.Name == Want then
                            local Part = Node:FindFirstChild('Main');
                            if Part and Part:IsA('BasePart') then
                                local D = (RootPos - Part.Position).Magnitude;
                                if not BestD or D < BestD then BestD = D; Best = Part; end;
                            end;
                        end;
                    end;
                end;
            end;
            return Best;
        end;

        local LastSwing = 0;
        RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
            if Flags['Autofarm'] ~= true then return; end;
            local Char = Client.Character;
            local Root = Char and Char:FindFirstChild('HumanoidRootPart');
            if not Root then return; end;
            local VMFolder = Workspace:FindFirstChild('VFX');
            VMFolder = VMFolder and VMFolder:FindFirstChild('VMs');
            local Weapon = VMFolder and VMFolder:FindFirstChildOfClass('Model');
            local WeaponData = Weapon and ToolInfo and ToolInfo[Weapon.Name];
            if not (Weapon and WeaponData and rawget(WeaponData, 'Weapon') and rawget(WeaponData, 'Melee') and rawget(WeaponData.Weapon, 'Cooldown')) then return; end;
            local Now = Tick();
            local Cooldown = ToNumber(WeaponData.Weapon.Cooldown) or 0.7;
            if (Now - LastSwing) <= Cooldown then return; end;
            local Target = FindTarget(Flags['AutofarmMode'], Root.Position);
            if not Target or (Root.Position - Target.Position).Magnitude > 12 then return; end;
            LastSwing = Now;
            local AttackCFrame = NewCFrame(Root.Position + UpVector3_3, Target.Position);
            task.spawn(function() Fallen:MeleeHit(AttackCFrame, Target, Weapon.Name); end);
        end));

        task.spawn(function()
            while true do
                if Flags['Autofarm'] and PathService then
                    local Char = Client.Character;
                    local Root = Char and Char:FindFirstChild('HumanoidRootPart');
                    local Humanoid = Char and Char:FindFirstChildOfClass('Humanoid');
                    if Root and Humanoid and Humanoid.Health > 0 then
                        local Target = FindTarget(Flags['AutofarmMode'], Root.Position);
                        if Target and (Root.Position - Target.Position).Magnitude > 6 then
                            local Path = PathService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 2 });
                            local ok = pcall(function() Path:ComputeAsync(Root.Position, Target.Position); end);
                            if ok and Path.Status == Enum.PathStatus.Success then
                                for _, WP in next, Path:GetWaypoints() do
                                    if not Flags['Autofarm'] or not Target.Parent then break; end;
                                    if WP.Action == Enum.PathWaypointAction.Jump then Humanoid.Jump = true; end;
                                    local StartT = Tick();
                                    while Flags['Autofarm'] do
                                        local R2 = Client.Character and Client.Character:FindFirstChild('HumanoidRootPart');
                                        if not R2 or not Target.Parent then break; end;
                                        local To = Target.Position - R2.Position;
                                        if To:Dot(To) <= ARRIVE_DIST2 then break; end;
                                        local Flat = NewVector3(To.X, 0, To.Z);
                                        local Dist = Flat.Magnitude;
                                        local Dir = (Dist > 0) and (Flat / Dist) or EmptyVector3;
                                        local Desired = ToNumber(Flags['AutofarmSpeed']) or 28;
                                        local Speed = (Dist < 8) and Max(4, Min(Desired, Dist * 2)) or Desired;
                                        local CurVel = R2.AssemblyLinearVelocity;
                                        R2.AssemblyLinearVelocity = NewVector3(Dir.X * Speed, CurVel.Y, Dir.Z * Speed);
                                        if (Tick() - StartT) > WAYPOINT_TIMEOUT then break; end;
                                        RunService.Heartbeat:Wait();
                                    end;
                                end;
                                local R3 = Client.Character and Client.Character:FindFirstChild('HumanoidRootPart');
                                if R3 then
                                    local V = R3.AssemblyLinearVelocity;
                                    R3.AssemblyLinearVelocity = NewVector3(0, V.Y, 0);
                                end;
                            end;
                        end;
                    end;
                end;
                task.wait(0.05);
            end;
        end);
    end;

    local Legitbot = {
        RayParams = NewRayParams();
        LastMove = EmptyVector2;
        LastCamera = nil;
        Target = nil;
        TargetPart = nil;
    };
    Legitbot.RayParams.FilterType = Enum.RaycastFilterType.Exclude;
    Legitbot.RayParams.IgnoreWater = true;

    Legitbot.Condition = function(self, Conditions, Name)
        if Type(Conditions) ~= 'table' then return false; end;
        return Conditions[Name] == true or Find(Conditions, Name) ~= nil;
    end;

    Legitbot.IsVisible = LPH_NO_VIRTUALIZE(function(self, Data, Part, Cam)
        if not Data or not Part or not Part.Parent then return false; end;
        local Now = Tick();
        local VCache = self.VisibilityCache;
        local Key = Data.Pointer or Data.Player or Data;
        if VCache then
            local Entry = VCache[Key];
            if Entry and Entry.Part == Part and (Now - Entry.Time) < 0.05 then
                return Entry.Result;
            end;
        else
            VCache = setmetatable({}, { __mode = 'k' });
            self.VisibilityCache = VCache;
        end;
        local Character = Data.Character;
        local ClientChar = Client.Character;
        local ClientHead = ClientChar and FindFirstChild(ClientChar, 'Head');
        local Origin = (ClientHead and ClientHead.Position) or Cam.CFrame.Position;
        local Direction = Part.Position - Origin;
        if Direction.Magnitude <= 0 then
            VCache[Key] = { Time = Now, Part = Part, Result = true };
            return true;
        end;
        local Filter = self.RayFilter;
        if not Filter then Filter = {}; self.RayFilter = Filter; end;
        Filter[1] = ClientChar;
        Filter[2] = Cam;
        self.RayParams.FilterDescendantsInstances = Filter;
        local Result = WorkspaceRaycast(Workspace, Origin, Direction, self.RayParams);
        local Visible = (not Result) or (Character and IsDescendantOf(Result.Instance, Character)) or false;
        VCache[Key] = { Time = Now, Part = Part, Result = Visible };
        return Visible;
    end);

    Legitbot.GetHitPart = LPH_NO_VIRTUALIZE(function(self, Data, Mode, MousePosition, Cam)
        local Char = Data.Character;
        local Parts = Data.BodyParts;
        if not Parts or not next(Parts) then Parts = {}; end;
        local Head = Parts.Head or (Char and Char:FindFirstChild('Head'));
        local UndergroundFace = nil;
        if Flags['UndergroundResolver'] and Fallen.IsUnderground and Char and Fallen.IsUnderground(Char) then
            UndergroundFace = (Fallen.UndergroundFacePart and Fallen.UndergroundFacePart(Char))
                or Char:FindFirstChild('Face') or Char:FindFirstChild('FACE') or Char:FindFirstChild('face');
            if UndergroundFace and UndergroundFace:IsA('BasePart') then
                Head = UndergroundFace;
            end;
        end;
        local Torso = Parts.Torso or Parts.UpperTorso or Parts.LowerTorso
            or (Char and (Char:FindFirstChild('Torso') or Char:FindFirstChild('UpperTorso') or Char:FindFirstChild('LowerTorso')));
        local Root = Data.RootPart or Parts.HumanoidRootPart
            or (Char and (Char:FindFirstChild('HumanoidRootPart') or Char:FindFirstChild('Torso') or Char:FindFirstChild('UpperTorso') or Char:FindFirstChild('Head')));

        if Flags['ForceHitpart'] then
            local Name = Flags['ForceHitpartPart'] or 'Head';
            local Forced = Parts[Name] or (Char and Char:FindFirstChild(Name));
            if Forced and Forced.Parent then return Forced; end;
        end;

        if Mode == 'Head' then
            return Head or Root;
        elseif Mode == 'HumanoidRootPart' then
            return Root or Head;
        elseif Mode == 'Torso' then
            return Torso or Root;
        elseif Mode == 'Closest' then
            local BestPart, BestDistance, BestScreenPos;
            local Seen = {};
            local function Eval(Part)
                if not (Part and Part.Parent and Part:IsA('BasePart')) or Seen[Part] then return; end;
                Seen[Part] = true;
                local Sp = Cam:WorldToViewportPoint(Part.Position);
                if Sp.Z <= 0 then return; end;
                local Dx = Sp.X - MousePosition.X;
                local Dy = Sp.Y - MousePosition.Y;
                local Distance = Sqrt(Dx * Dx + Dy * Dy);
                if not BestDistance or Distance < BestDistance then
                    BestPart = Part;
                    BestDistance = Distance;
                    BestScreenPos = Sp;
                end;
            end;
            for _, Part in next, Parts do Eval(Part); end;
            if Char then
                for _, Part in next, Char:GetChildren() do Eval(Part); end;
            end;
            return BestPart or Root, BestScreenPos, BestDistance;
        elseif Mode == 'Random' then
            if Head and Head.Parent and Torso and Torso.Parent and Root and Root.Parent then
                local R = Random(1, 3);
                return (R == 1 and Head) or (R == 2 and Torso) or Root;
            end;
            return (Head and Head.Parent and Head) or (Torso and Torso.Parent and Torso) or Root;
        end;

        local RageActive = Flags['Ragebot'] and Fallen.RagebotActive ~= false;
        local BestPart, BestDistance, BestScreenPos;
        local function Eval(Part)
            if Part and Part.Parent then
                local Sp = Cam:WorldToViewportPoint(Part.Position);
                if RageActive then
                    local D = (Part.Position - Cam.CFrame.Position).Magnitude;
                    if not BestDistance or D < BestDistance then
                        BestDistance = D; BestPart = Part; BestScreenPos = Sp;
                    end;
                elseif Sp.Z > 0 then
                    local Dx = Sp.X - MousePosition.X;
                    local Dy = Sp.Y - MousePosition.Y;
                    local D = Sqrt(Dx * Dx + Dy * Dy);
                    if not BestDistance or D < BestDistance then
                        BestDistance = D; BestPart = Part; BestScreenPos = Sp;
                    end;
                end;
            end;
        end;
        Eval(Head);
        Eval(Torso);
        Eval(Root);
        return BestPart or Root, BestScreenPos, BestDistance;
    end);

    Legitbot.GetTarget = LPH_NO_VIRTUALIZE(function(self)
        local Cam = Workspace.CurrentCamera or Camera;
        if not Cam or not Esp or not Esp.Main or not Esp.Main.Cache then return nil, nil; end;
        local Now = Tick();
        if self.LastTargetCache and (Now - self.LastTargetCache.Time) < 0.016 then
            local CD, CP = self.LastTargetCache.Data, self.LastTargetCache.Part;
            if CP and CP.Parent then return CD, CP; end;
        end;
        local MousePosition = GetMouseLocation(UserInputService);
        local Conditions = Flags['AimAssistConditions'];
        local HitPartMode = Flags['AimAssistHitpart'] or 'Head';
        local CondTeam = self:Condition(Conditions, 'Team');
        local CondFriend = self:Condition(Conditions, 'Friend');
        local CondMod = self:Condition(Conditions, 'Moderator');
        local CondWall = self:Condition(Conditions, 'Wall');
        local UseFOV = Flags['FOVCircle'] == true;
        local FOVRadius = Clamp(ToNumber(Flags['FOVCircleRadius']) or 360, 1, 360) * 0.5;
        local BestData, BestPart, BestDistance;
        local CamCFrame = Cam.CFrame;
        local CamPos = CamCFrame.Position;
        local CamLook = CamCFrame.LookVector;
        local CosFOV = UseFOV and FOVRadius < 180 and Cos(Rad(FOVRadius)) or nil;

        local Ragebot = Flags['Ragebot'] and Fallen.RagebotActive ~= false;
        local RageMaxRange;
        if Ragebot then
            if Flags['FollowWeaponsMax'] then RageMaxRange = Fallen.WeaponRange and (Fallen.WeaponRange - 100);
            elseif Flags['MaxDistance'] then RageMaxRange = ToNumber(Flags['MaxDistanceSlider']); end;
        end;

        local function Process(Data)
            if not Data then return; end;
            local Player = Data.Player or Data.Pointer;
            if Player == Client or not Data.Character then return; end;
            local Root = Data.RootPart;
            if (not Root or not Root.Parent) then
                Root = Data.Character:FindFirstChild('HumanoidRootPart') or Data.Character:FindFirstChild('Torso') or Data.Character:FindFirstChild('UpperTorso') or Data.Character:FindFirstChild('Head');
            end;
            if not Root or not Root.Parent then return; end;
            if Data.Health and Data.Health <= 0 then return; end;
            if ListFriendly(Data) then return; end;
            if CondTeam and SameTeam(Data) then return; end;
            if CondFriend then
                if Data.IsFriendsList then return; end;
                if Data.Player then
                    local fc = Data._FriendCheck;
                    if not fc or (Tick() - fc.Time) > 3 then
                        local ok, fr = pcall(Data.Player.IsFriendsWith, Data.Player, Client.UserId);
                        fc = { Time = Tick(), Value = (ok and fr) == true };
                        Data._FriendCheck = fc;
                    end;
                    if fc.Value then return; end;
                end;
            end;
            if CondMod and Data.IsModerator then return; end;

            local Part, HitScreenPos, HitDistance = self:GetHitPart(Data, HitPartMode, MousePosition, Cam);
            if not Part or not Part.Parent then return; end;

            if Ragebot then
                local Dist3D = (Part.Position - CamPos).Magnitude;
                if RageMaxRange and Dist3D > RageMaxRange then return; end;
                if not BestDistance or Dist3D < BestDistance then
                    BestDistance = Dist3D; BestData = Data; BestPart = Part;
                end;
                return;
            end;

            local ScreenPosition = HitScreenPos or Cam:WorldToViewportPoint(Part.Position);
            if ScreenPosition.Z <= 0 then return; end;
            local Direction = Part.Position - CamPos;
            if Direction.Magnitude <= 0 then return; end;
            if CosFOV and Dot(CamLook, Direction.Unit) < CosFOV then return; end;
            if CondWall and not self:IsVisible(Data, Part, Cam) then return; end;
            local Distance = HitDistance;
            if not Distance then
                local Dx = ScreenPosition.X - MousePosition.X;
                local Dy = ScreenPosition.Y - MousePosition.Y;
                Distance = Sqrt(Dx * Dx + Dy * Dy);
            end;
            if not BestDistance or Distance < BestDistance then
                BestDistance = Distance; BestData = Data; BestPart = Part;
            end;
        end;

        for _, Data in next, Esp.Main.Cache do Process(Data); end;
        if Flags['AimAssistAI'] and AI and AI.Main and AI.Main.Cache then
            for _, Data in next, AI.Main.Cache do Process(Data); end;
        end;

        self.LastTargetCache = { Time = Now, Data = BestData, Part = BestPart };
        return BestData, BestPart;
    end);

    do
        local function ClearIgnoringFloors(WS, Raycast, From, To, Params, TargetParent)
            local Delta = To - From;
            local Total = Delta.Magnitude;
            if Total < 0.05 then return true; end;
            local Unit = Delta / Total;
            local Traveled = 0;
            for _ = 1, 10 do
                local Remaining = Total - Traveled;
                if Remaining <= 0.05 then return true; end;
                local Origin = From + Unit * Traveled;
                local Hit = Raycast(WS, Origin, Unit * Remaining, Params);
                if not Hit then return true; end;
                if TargetParent and Hit.Instance and Hit.Instance:IsDescendantOf(TargetParent) then
                    return true;
                end;
                if math.abs(Hit.Normal.Y) < 0.7 then
                    return false;
                end;
                Traveled = Traveled + (Hit.Position - Origin).Magnitude + 0.1;
            end;
            return false;
        end;
        local ScanParams;
        local ScanFilter = {};
        local ScanFilterVersion = 1;
        local LastFilterChar, LastFilterCam, LastFilterVFX, LastFilterGameVFX, LastFilterRoot;
        local function ManipParams()
            local Params = ScanParams;
            if not Params then
                Params = NewRayParams();
                Params.FilterType = Enum.RaycastFilterType.Exclude;
                ScanParams = Params;
            end;
            local Char = Client.Character;
            local Cam = Cache.Workspace.CurrentCamera or Camera;
            local VFXFolder = Cache.Workspace:FindFirstChild('VFX');
            local CamRoot = Cache.Workspace:FindFirstChild('CameraRoot');
            if Char ~= LastFilterChar or Cam ~= LastFilterCam or VFXFolder ~= LastFilterVFX or GameVFX ~= LastFilterGameVFX or CamRoot ~= LastFilterRoot then
                LastFilterChar, LastFilterCam, LastFilterVFX, LastFilterGameVFX, LastFilterRoot = Char, Cam, VFXFolder, GameVFX, CamRoot;
                local n = 0;
                if Char then n = n + 1; ScanFilter[n] = Char; end;
                if Cam then n = n + 1; ScanFilter[n] = Cam; end;
                if GameVFX then n = n + 1; ScanFilter[n] = GameVFX; end;
                if VFXFolder then n = n + 1; ScanFilter[n] = VFXFolder; end;
                if CamRoot then n = n + 1; ScanFilter[n] = CamRoot; end;
                for i = #ScanFilter, n + 1, -1 do ScanFilter[i] = nil; end;
                Params.FilterDescendantsInstances = ScanFilter;
                ScanFilterVersion = ScanFilterVersion + 1;
            end;
            return Params;
        end;

        local Phantom = {
            HumanoidRootPart = true,
            CollisionPart = true,
            LeafPart = true,
            CactusPart = true,
            SignPart = true,
        };

        Fallen.RayPassthrough = LPH_NO_VIRTUALIZE(function(Object)
            if not Object then return false; end;
            if not IsA(Object, 'BasePart') then return false; end;
            if Phantom[Object.Name] or Object.CollisionGroup == 'VehicleFake' then return true; end;
            if Object.Transparency < 1 then return false; end;
            if Object.CanCollide then return false; end;
            return true;
        end);

        local PenParams;
        local PenIgnore = {};
        local PenBase = 0;
        local PenSource, PenExtra, PenVersion;
        local PenDirty = true;

        Fallen.PenRaycast = LPH_NO_VIRTUALIZE(function(Origin, Direction, Params, ExtraIgnore)
            local WS = Cache.Workspace;
            local Source = Params or ManipParams();
            if not PenParams then
                PenParams = NewRayParams();
                PenParams.FilterType = Enum.RaycastFilterType.Exclude;
            end;

            if Source == PenSource and ExtraIgnore == PenExtra
                and Source == ScanParams and PenVersion == ScanFilterVersion then
                if PenDirty then
                    for Index = #PenIgnore, PenBase + 1, -1 do PenIgnore[Index] = nil; end;
                end;
            else
                Clear(PenIgnore);
                local Base = Source.FilterDescendantsInstances;
                local Count = 0;
                for Index = 1, #Base do Count = Count + 1; PenIgnore[Count] = Base[Index]; end;
                if ExtraIgnore then Count = Count + 1; PenIgnore[Count] = ExtraIgnore; end;
                PenBase = Count;
                PenSource, PenExtra = Source, ExtraIgnore;
                PenVersion = (Source == ScanParams) and ScanFilterVersion or nil;
                PenDirty = true;
            end;

            if PenDirty then
                PenParams.FilterDescendantsInstances = PenIgnore;
                PenDirty = false;
            end;

            local Count = PenBase;
            for _ = 1, 3 do
                local Result = WS:Raycast(Origin, Direction, PenParams);
                if not Result then return Result; end;
                if not Fallen.RayPassthrough(Result.Instance) then return Result; end;
                Count = Count + 1;
                PenIgnore[Count] = Result.Instance;
                PenParams.FilterDescendantsInstances = PenIgnore;
                PenDirty = true;
            end;

            return WS:Raycast(Origin, Direction, PenParams);
        end);

        local GameFilterCache = {};
        local GameIgnore = {};
        local GameFilterAllowed = not LPH_OBFUSCATED;

        local GameFilterFunction = LPH_NO_VIRTUALIZE(function(Name)
            local Cached = GameFilterCache[Name];
            if Cached == nil then
                local Ok, Fn = pcall(RaycastUtil.FilterFunction, RaycastUtil, Name);
                Cached = (Ok and Fn) or false;
                GameFilterCache[Name] = Cached;
            end;
            return Cached or nil;
        end);

        local GameIgnoreList = LPH_NO_VIRTUALIZE(function(Extra)
            Clear(GameIgnore);
            local Count = 0;
            local Char = Client.Character;
            local Cam = Cache.Workspace.CurrentCamera or Camera;
            local VFXFolder = Cache.Workspace:FindFirstChild('VFX');
            if Char then Count = Count + 1; GameIgnore[Count] = Char; end;
            if Cam then Count = Count + 1; GameIgnore[Count] = Cam; end;
            if GameVFX then Count = Count + 1; GameIgnore[Count] = GameVFX; end;
            if VFXFolder then Count = Count + 1; GameIgnore[Count] = VFXFolder; end;
            if Extra then Count = Count + 1; GameIgnore[Count] = Extra; end;
            return GameIgnore;
        end);

        Fallen.GameRaycast = LPH_NO_VIRTUALIZE(function(Origin, Direction, FilterName, Extra)
            if not GameFilterAllowed then return nil, false; end;
            if not (RaycastUtil and type(RaycastUtil.Raycast) == 'function' and type(RaycastUtil.FilterFunction) == 'function') then
                return nil, false;
            end;
            local Filter = GameFilterFunction(FilterName);
            if not Filter then return nil, false; end;
            local Ok, Result = pcall(RaycastUtil.Raycast, RaycastUtil, Origin, Direction, 'Blacklist', GameIgnoreList(Extra), false, Filter, true);
            if not Ok then
                GameFilterAllowed = false;
                return nil, false;
            end;
            if Result ~= nil and typeof(Result) ~= 'Instance' then
                GameFilterAllowed = false;
                return nil, false;
            end;
            return Result, true;
        end);

        local UseGameFilter = LPH_NO_VIRTUALIZE(function()
            return GameFilterAllowed;
        end);

        Fallen.GameOriginVisible = LPH_NO_VIRTUALIZE(function(Origin, Position)
            local Result, Supported = Fallen.GameRaycast(Origin, Position - Origin, 'View');
            if not Supported then return nil; end;
            return not Result;
        end);

        Fallen.GamePositionVisible = LPH_NO_VIRTUALIZE(function(Origin, Position, Expected, Accept)
            local Result, Supported = Fallen.GameRaycast(Origin, Position - Origin, 'HitIgnore', Expected);
            if not Supported then return nil; end;
            if not Result then return true; end;
            if Result == Expected then return true; end;
            if Accept and typeof(Result) == 'Instance' and IsDescendantOf(Result, Accept) then return true; end;
            return false;
        end);

        local function IsPartVisibleFromCF(FromCF, TargetPart, Params)
            if not (FromCF and TargetPart and Params) then return false; end;
            local TargetParent = TargetPart.Parent;
            if UseGameFilter() then
                local Visible = Fallen.GamePositionVisible(FromCF.Position, TargetPart.Position, TargetPart, TargetParent);
                if Visible ~= nil then return Visible; end;
            end;
            local Hit = Fallen.PenRaycast(FromCF.Position, TargetPart.Position - FromCF.Position, Params);
            if not Hit then return true; end;
            return Hit.Instance and Hit.Instance:IsDescendantOf(TargetParent) and true or false;
        end;

        local Clock = os.clock;
        local SCAN_BUDGET = 0.025;
        local GoldenRatio = 0.6180339887;
        local UnitUp = NewVector3(0, 1, 0);
        local UnitRight = NewVector3(1, 0, 0);
        local SameSpot = 0.01 * 0.01;

        local Coincident = LPH_NO_VIRTUALIZE(function(A, B)
            local Delta = A - B;
            return Delta:Dot(Delta) <= SameSpot;
        end);

        local SpherePoint = LPH_NO_VIRTUALIZE(function(Center, Radius, Surface)
            if Radius <= 0 then return Center; end;
            local U = Random() * 2 - 1;
            local Theta = Random() * TwoPi;
            local R = Sqrt(Max(0, 1 - U * U));
            local Distance = Surface and Radius or Radius * (Random() ^ (1 / 3));
            return Center + NewVector3(Distance * R * Cos(Theta), Distance * U, Distance * R * Sin(Theta));
        end);


        local ExtentAlong = LPH_NO_VIRTUALIZE(function(Part, Axis)
            local CF = Part.CFrame;
            local Half = Part.Size * 0.5;
            return Abs(CF.RightVector:Dot(Axis)) * Half.X
                + Abs(CF.UpVector:Dot(Axis)) * Half.Y
                + Abs(CF.LookVector:Dot(Axis)) * Half.Z;
        end);

        local NarrowestGap = LPH_NO_VIRTUALIZE(function(A, B) return A.Need < B.Need; end);

        local OriginCloud = {};
        local HitCloud = {};
        local FillHemisphere = LPH_NO_VIRTUALIZE(function(List, Center, Pole, Radius, Count)
            List[1] = Center;
            if Radius <= 0 or Count <= 0 then return 1; end;
            local Arbitrary = Abs(Pole.X) < 0.9 and UnitRight or UnitUp;
            local First = Pole:Cross(Arbitrary);
            if First.Magnitude < 0.001 then return 1; end;
            First = First.Unit;
            local Second = Pole:Cross(First).Unit;
            local Total = 1;
            for Index = 0, Count - 1 do
                local Azimuth = Index * GoldenRatio * TwoPi;
                local CosT = 1 - (Index + 0.5) / Count;
                local SinT = Sqrt(Max(1 - CosT * CosT, 0));
                local Reach = Radius * Random() ^ (1 / 3);
                local Offset = First * (SinT * Cos(Azimuth))
                    + Second * (SinT * Sin(Azimuth))
                    + Pole * CosT;
                Total = Total + 1;
                List[Total] = Center + Offset * Reach;
            end;
            return Total;
        end);

        local Cardinals = {
            NewVector3(1, 0, 0), NewVector3(-1, 0, 0),
            NewVector3(0, 1, 0), NewVector3(0, -1, 0),
            NewVector3(0, 0, 1), NewVector3(0, 0, -1),
        };
        local CardinalCursor = 1;

        local SpherePositions = LPH_NO_VIRTUALIZE(function(Points, Center, Count, Radius)
            local Base = #Points;
            for Index = 1, Count do
                local Vertical = Random() * 2 - 1;
                local Horizontal = Radius * Sqrt(Max(1 - Vertical * Vertical, 0));
                local Angle = Random() * TwoPi;
                Points[Base + Index] = Center + NewVector3(
                    Horizontal * Cos(Angle),
                    Horizontal * Sin(Angle),
                    Radius * Vertical
                );
            end;
            return Points;
        end);

        local CardinalPositions = LPH_NO_VIRTUALIZE(function(Points, Center, Count, Radius)
            local Base = #Points;
            for Index = 1, Count do
                Points[Base + Index] = Center + Cardinals[CardinalCursor] * Radius;
                CardinalCursor = CardinalCursor % 6 + 1;
            end;
            return Points;
        end);

        local RandomPositions = LPH_NO_VIRTUALIZE(function(Points, Center, Count, Radius)
            local Base = #Points;
            for Index = 1, Count do
                local Distance = Radius * Random() ^ (1 / 3);
                local Vertical = Random() * 2 - 1;
                local Horizontal = Distance * Sqrt(Max(1 - Vertical * Vertical, 0));
                local Angle = Random() * TwoPi;
                Points[Base + Index] = Center + NewVector3(
                    Horizontal * Cos(Angle),
                    Horizontal * Sin(Angle),
                    Distance * Vertical
                );
            end;
            return Points;
        end);

        local ScanModeActive = LPH_NO_VIRTUALIZE(function()
            return true;
        end);

        local ScanPointCount = LPH_NO_VIRTUALIZE(function()
            local Requested = Clamp(ToNumber(Flags['ScanPoints']) or 0, 0, 64);
            if Requested < 1 then Requested = 16; end;
            return Requested, 3;
        end);

        local GetScanPoints = LPH_NO_VIRTUALIZE(function(Points, Center, Requested, Modes, Radius)
            Clear(Points);
            if Modes < 1 or Requested < 1 or Radius <= 0 then return Points; end;
            local PerMode = Requested / Modes;
            local CardinalCount = Clamp(PerMode, 1, 6);
            local Overflow = PerMode - CardinalCount;
            if Overflow < 1 then Overflow = 0; end;
            if ScanModeActive('Sphere') then
                SpherePositions(Points, Center, Ceil(PerMode + Overflow), Radius);
            end;
            if ScanModeActive('Cardinals') then
                CardinalPositions(Points, Center, Floor(CardinalCount), Radius);
            end;
            if ScanModeActive('Random') then
                RandomPositions(Points, Center, Floor(Max(PerMode, 1)), Radius);
            end;
            return Points;
        end);

        local VisiblePoints = {};
        local ScanCandidates = {};
        local ProbeAxes = {};
        local ProbeGaps = { {}, {}, {}, {} };
        local OriginPoints = {};
        local HitCloudPoints = {};
        local CloudScratch = {};

        local BuildHitCloud = LPH_NO_VIRTUALIZE(function(Points, TargetPos, Radius)
            Clear(Points);
            Points[1] = TargetPos;
            if Radius <= 0 then return Points; end;
            local Requested, Modes = ScanPointCount();
            if Modes < 1 or Requested < 2 then return Points; end;
            GetScanPoints(CloudScratch, TargetPos, Requested - 1, Modes, Radius);
            local Total = 1;
            for Index = 1, #CloudScratch do
                Total = Total + 1;
                Points[Total] = CloudScratch[Index];
            end;
            return Points;
        end);

        local BuildCandidates = LPH_NO_VIRTUALIZE(function(Handle, Target, CameraPos, OriginRadius, HitRadius, Cap, TargetChar, Params, Deadline)
            local Count = 0;
            local SafeOrigin = OriginRadius;
            local SafeHit = Min(HitRadius, 25);

            local function Add(Start, Hit)
                if Count >= Cap then return false; end;
                if typeof(Start) ~= 'Vector3' or typeof(Hit) ~= 'Vector3' then return true; end;
                for Index = 1, Count do
                    local Candidate = ScanCandidates[Index];
                    if Coincident(Candidate.Start, Start) and Coincident(Candidate.Hit, Hit) then return true; end;
                end;
                Count = Count + 1;
                local Candidate = ScanCandidates[Count];
                if not Candidate then Candidate = {}; ScanCandidates[Count] = Candidate; end;
                Candidate.Start = Start;
                Candidate.Hit = Hit;
                return true;
            end;

            local Cloud = BuildHitCloud(HitCloudPoints, Target, SafeHit);
            local CloudCount = #Cloud;
            local function PickHit()
                if CloudCount < 2 then return Target; end;
                return Cloud[Floor(Random() * CloudCount) + 1];
            end;

            local Delta = Target - Handle;
            local Span = Delta.Magnitude;
            local Direction = Span > 0 and Delta.Unit or nil;

            Add(Handle, Target);
            if CameraPos and (CameraPos - Handle).Magnitude <= OriginRadius then
                Add(CameraPos, Target);
            end;

            if Span > 0.1 then
                local Probe = Fallen.PenRaycast(Handle, Delta, Params);
                local Wall = Probe and Probe.Instance;
                if Wall and not (TargetChar and Wall:IsDescendantOf(TargetChar)) then
                    local Point = Probe.Position;
                    local Along = Clamp((Point - Handle).Magnitude / Span, 0.05, 0.95);
                    local Right = Direction:Cross(UnitUp);
                    Right = Right.Magnitude > 0.001 and Right.Unit or UnitRight;
                    local Up = Right:Cross(Direction).Unit;

                    ProbeAxes[1], ProbeAxes[2], ProbeAxes[3], ProbeAxes[4] = Right, -Right, Up, -Up;
                    for Index = 1, 4 do
                        local Axis = ProbeAxes[Index];
                        local Gap = ProbeGaps[Index];
                        Gap.Axis = Axis;
                        Gap.Need = ExtentAlong(Wall, Axis) - (Point - Wall.Position):Dot(Axis) + 1.5;
                    end;
                    Sort(ProbeGaps, NarrowestGap);

                    for Index = 1, 4 do
                        local Axis, Need = ProbeGaps[Index].Axis, ProbeGaps[Index].Need;
                        if Need > 0 then
                            local FromOrigin = Need / (1 - Along);
                            if FromOrigin <= SafeOrigin then
                                Add(Handle + Axis * FromOrigin, Target);
                            end;
                        end;
                    end;
                end;
            end;

            if Direction and SafeOrigin > 0 then
                for Index = 1, 6 do
                    Add(Handle + Direction * (SafeOrigin * Index / 6), Target);
                end;
            end;
            if SafeOrigin > 0 then
                Add(Handle + NewVector3(0, -SafeOrigin, 0), Target);
                Add(Handle + NewVector3(0, -SafeOrigin * 0.75, 0), Target);
            end;

            for Index = 2, CloudCount do
                if not Add(Handle, Cloud[Index]) then break; end;
            end;

            local Requested, Modes = ScanPointCount();
            if Modes > 0 and SafeOrigin > 0 then
                GetScanPoints(OriginPoints, Handle, Requested, Modes, SafeOrigin);
                for Index = 1, #OriginPoints do
                    if not Add(OriginPoints[Index], Target) then break; end;
                end;
                local PairCount = Min(#OriginPoints, CloudCount);
                for Index = 1, PairCount do
                    if not Add(OriginPoints[Index], Cloud[Index]) then break; end;
                end;
            end;

            local Attempts = Cap * 8;
            for Index = 1, Attempts do
                if Count >= Cap then break; end;
                if Deadline and (Index % 8 == 0) and Clock() > Deadline then break; end;
                local Method = ((Index - 1) % 4) + 1;
                if Method == 1 and SafeOrigin > 0 then
                    Add(SpherePoint(Handle, SafeOrigin, true), Target);
                elseif Method == 2 and SafeOrigin > 0 then
                    Add(SpherePoint(Handle, SafeOrigin, false), PickHit());
                elseif Method == 3 and SafeOrigin > 0 then
                    local Depth = 0.25 + Random() * 0.75;
                    local Lateral = SafeOrigin * 0.4;
                    local Offset = NewVector3((Random() * 2 - 1) * Lateral, -SafeOrigin * Depth, (Random() * 2 - 1) * Lateral);
                    Add(Handle + Offset, PickHit());
                else
                    Add(Handle, PickHit());
                end;
            end;

            return ScanCandidates, Count;
        end);

        local OriginReachable = LPH_NO_VIRTUALIZE(function(BasePos, Start, Params)
            if Coincident(BasePos, Start) then return true; end;
            if UseGameFilter() then
                local Reachable = Fallen.GameOriginVisible(BasePos, Start);
                if Reachable ~= nil then return Reachable; end;
            end;
            return not Fallen.PenRaycast(BasePos, Start - BasePos, Params);
        end);

        local RayClear = LPH_NO_VIRTUALIZE(function(Start, Hit, Params, TargetParent, TargetPart)
            if UseGameFilter() then
                local Visible = Fallen.GamePositionVisible(Start, Hit, TargetPart or TargetParent, TargetParent);
                if Visible ~= nil then return Visible; end;
            end;
            local Blocker = Fallen.PenRaycast(Start, Hit - Start, Params);
            if not Blocker then return true; end;
            return Blocker.Instance and Blocker.Instance:IsDescendantOf(TargetParent) and true or false;
        end);

        local ClearanceAxes = {};

        local PathClear = LPH_NO_VIRTUALIZE(function(Start, Hit, Params, TargetParent, TargetPart)
            if not RayClear(Start, Hit, Params, TargetParent, TargetPart) then return false; end;

            local Radius = ToNumber(Flags['ScanClearance']) or 0.4;
            if Radius <= 0 then return true; end;

            local Delta = Hit - Start;
            if Delta.Magnitude < 0.1 then return true; end;

            local Direction = Delta.Unit;
            local Right = Direction:Cross(UnitUp);
            Right = Right.Magnitude > 0.001 and Right.Unit or UnitRight;
            local Up = Right:Cross(Direction).Unit;

            ClearanceAxes[1] = Right * Radius;
            ClearanceAxes[2] = -ClearanceAxes[1];
            ClearanceAxes[3] = Up * Radius;
            ClearanceAxes[4] = -ClearanceAxes[3];

            for Index = 1, 4 do
                local Offset = ClearanceAxes[Index];
                if not RayClear(Start + Offset, Hit + Offset, Params, TargetParent, TargetPart) then
                    return false;
                end;
            end;

            return true;
        end);

        local UNDERGROUND_MARGIN = 0.5;

        local GroundLevel = LPH_NO_VIRTUALIZE(function(Pos, Params)
            local Hit = Cache.Workspace:Raycast(Pos + NewVector3(0, 2, 0), NewVector3(0, -200, 0), Params);
            return Hit and Hit.Position.Y or nil;
        end);

        local HitReachesTarget = LPH_NO_VIRTUALIZE(function(Hit, TargetPos, Params, TargetPart)
            local Delta = TargetPos - Hit;
            if Delta.Magnitude <= 0.05 then return true; end;
            return Fallen.PenRaycast(Hit, Delta, Params, TargetPart) == nil;
        end);

        local ScoreCandidate = LPH_NO_VIRTUALIZE(function(Start, Hit, BasePos, TargetPos, OriginRadius, HitRadius)
            local OriginScore = OriginRadius > 0 and 1 - Min((Start - BasePos).Magnitude / OriginRadius, 1) or 1;
            local HitScore = HitRadius > 0 and 1 - Min((Hit - TargetPos).Magnitude / HitRadius, 1) or 1;
            local DistanceScore = 1 - Min((Hit - Start).Magnitude / 1800, 1);
            return OriginScore * 0.2 + HitScore * 0.55 + DistanceScore * 0.25;
        end);

        local SolveShift = LPH_NO_VIRTUALIZE(function(BasePos, TargetPart, Params, OriginRadius, HitRadius, Cap, AllowUnderground)
            if not (TargetPart and TargetPart.Parent and Params) then return nil, nil; end;
            local TargetPos = TargetPart.Position;
            local TargetParent = TargetPart.Parent;
            local Cam = Cache.Workspace.CurrentCamera or Camera;
            local CameraPos = Cam and Cam.CFrame.Position or nil;

            OriginRadius = Max(ToNumber(OriginRadius) or 0, 0);
            HitRadius = Max(ToNumber(HitRadius) or 0, 0);
            Cap = Clamp(ToNumber(Cap) or 24, 4, 64);

            local Deadline = Clock() + SCAN_BUDGET;
            local Candidates, Count = BuildCandidates(BasePos, TargetPos, CameraPos, OriginRadius, HitRadius, Cap, TargetParent, Params, Deadline);
            local BestStart, BestHit, BestScore = nil, nil, -math.huge;
            local FloorY = (not AllowUnderground and HitRadius > 0) and GroundLevel(TargetPos, Params) or nil;

            for Index = 1, Count do
                if Clock() > Deadline then break; end;
                local Candidate = Candidates[Index];
                local Start, Hit = Candidate.Start, Candidate.Hit;
                if typeof(Start) == 'Vector3' and typeof(Hit) == 'Vector3' then
                    local Ok = (not FloorY or Hit.Y >= FloorY - UNDERGROUND_MARGIN);
                    if Ok then
                        Ok = OriginReachable(BasePos, Start, Params);
                    end;
                    if Ok then
                        Ok = PathClear(Start, Hit, Params, TargetParent, TargetPart);
                    end;
                    if Ok and HitRadius > 0 then
                        Ok = HitReachesTarget(Hit, TargetPos, Params, TargetPart);
                    end;
                    if Ok then
                        local Score = ScoreCandidate(Start, Hit, BasePos, TargetPos, OriginRadius, HitRadius);
                        if Score > BestScore then
                            BestStart, BestHit, BestScore = Start, Hit, Score;
                        end;
                        if Score >= 0.8 then break; end;
                    end;
                end;
            end;

            if not BestStart and (OriginRadius > 0 or HitRadius > 0) then
                local Delta = TargetPos - BasePos;
                if Delta.Magnitude > 0.1 then
                    local Pole = Delta.Unit;
                    local OriginScans = OriginRadius > 0 and Clamp(Ceil(OriginRadius * 2), 1, 24) or 0;
                    local HitScans = HitRadius > 0 and Clamp(Ceil(HitRadius * 2), 1, 24) or 0;
                    local OriginCount = FillHemisphere(OriginCloud, BasePos, Pole, OriginRadius, OriginScans);
                    local HitCount = FillHemisphere(HitCloud, TargetPos, -Pole, Min(HitRadius, 25), HitScans);
                    for OriginIndex = 1, OriginCount do
                        if Clock() > Deadline then break; end;
                        local Start = OriginCloud[OriginIndex];
                        if typeof(Start) == 'Vector3' and OriginReachable(BasePos, Start, Params) then
                            for HitIndex = 1, HitCount do
                                if Clock() > Deadline then break; end;
                                local Hit = HitCloud[HitIndex];
                                if typeof(Hit) == 'Vector3'
                                    and (not FloorY or Hit.Y >= FloorY - UNDERGROUND_MARGIN)
                                    and PathClear(Start, Hit, Params, TargetParent, TargetPart)
                                    and (HitRadius <= 0 or HitReachesTarget(Hit, TargetPos, Params, TargetPart))
                                then
                                    local Score = ScoreCandidate(Start, Hit, BasePos, TargetPos, OriginRadius, HitRadius);
                                    if Score > BestScore then
                                        BestStart, BestHit, BestScore = Start, Hit, Score;
                                    end;
                                    if Score >= 0.8 then break; end;
                                end;
                            end;
                        end;
                        if BestScore >= 0.8 then break; end;
                    end;
                end;
            end;

            if typeof(BestStart) ~= 'Vector3' then return nil, nil; end;
            local ShiftedOrigin = (not Coincident(BestStart, BasePos)) and BestStart or nil;
            local ShiftedHit = (typeof(BestHit) == 'Vector3' and not Coincident(BestHit, TargetPos)) and BestHit or nil;
            return ShiftedOrigin, ShiftedHit;
        end);

        Fallen.FreshManipOrigin = function(TargetPart)
            if not (TargetPart and TargetPart.Parent) then return nil; end;
            local Char = Client.Character;
            local Head = Char and (Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart'));
            local Cam = Cache.Workspace.CurrentCamera or Camera;
            local OriginCF = (Head and Head.CFrame) or (Cam and Cam.CFrame);
            if not OriginCF then return nil; end;
            local Params = ManipParams();
            local Range = Fallen.ManipRange();
            local Origin = SolveShift(OriginCF.Position, TargetPart, Params, Range, 0, 20);
            return Origin;
        end;

        local function FindManipulationPosition(OriginCF, TargetPart, Params, MaxDistance, HitScanDistance, AllowHitscan)
            if not (OriginCF and TargetPart and TargetPart.Parent and Params) then return nil; end;
            local BasePos = typeof(OriginCF) == 'CFrame' and OriginCF.Position or OriginCF;
            if typeof(BasePos) ~= 'Vector3' then return nil; end;
            local ManipDistance = ToNumber(MaxDistance) or 6;
            local ScanDistance = AllowHitscan and (ToNumber(HitScanDistance) or 4) or 0;
            local Origin, Hit = SolveShift(BasePos, TargetPart, Params, ManipDistance, ScanDistance, 28);
            if not Origin and not Hit then return nil; end;
            if not Origin then Origin = BasePos; end;
            if AllowHitscan then return Origin, Hit; end;
            return Origin;
        end;

        local function UndergroundAimPart(TargetPart)
            local Char = TargetPart and TargetPart.Parent;
            local Aim = (Fallen.UndergroundFacePart and Fallen.UndergroundFacePart(Char)) or TargetPart;
            if Aim and Aim:IsA('BasePart') then return Aim; end;
            return TargetPart;
        end;

        local function UndergroundAimPoints(TargetPart)
            local Aim = UndergroundAimPart(TargetPart);
            if not (Aim and Aim:IsA('BasePart')) then return nil, nil; end;

            local Half = Aim.Size * 0.5;
            local MinHalf = math.min(Half.X, Half.Y, Half.Z);
            local Points = { Aim.Position };
            local Radius = math.max(MinHalf * 0.85, 0.05);
            local Samples = {
                NewVector3(0, Radius, 0), NewVector3(0, -Radius, 0),
                NewVector3(Radius, 0, 0), NewVector3(-Radius, 0, 0),
                NewVector3(0, 0, Radius), NewVector3(0, 0, -Radius),
                NewVector3(Radius, Radius, 0), NewVector3(-Radius, Radius, 0),
                NewVector3(Radius, -Radius, 0), NewVector3(-Radius, -Radius, 0),
                NewVector3(0, Radius, Radius), NewVector3(0, Radius, -Radius),
                NewVector3(0, -Radius, Radius), NewVector3(0, -Radius, -Radius),
            };

            for I = 1, #Samples do
                Points[#Points + 1] = (Aim.CFrame * NewCFrame(Samples[I])).Position;
            end;

            return Points, Aim;
        end;

        local WallbangDirections = {};
        local WallbangShifted = {};
        local WallbangDepth = {};
        local WallbangReach = {};
        local WallbangGround = {};
        local WallbangOrder = {};
        local WallbangCloud = {};
        local WallbangTargets = {};
        local DestinationCloud = {};
        local WALLBANG_DEPTHS = { 0.1, 0.15, 0.2, 0.25, 0.3, 0.4, 0.5, 0.6, 0.7 };
        local WALLBANG_DEPTH_COUNT = #WALLBANG_DEPTHS;
        local WALLBANG_BUDGET = 0.012;
        local WALLBANG_GROUND_NORMAL = 0.5;

        local function AddWallbangDirection(Direction, Reach)
            if Direction.Magnitude < 0.01 then return; end;
            WallbangDirections[#WallbangDirections + 1] = Direction.Unit * Reach;
        end;

        local function DirectWallbangTarget(TargetPart)
            Clear(WallbangTargets);
            WallbangTargets[1] = TargetPart.Position;
            return 1;
        end;

        local ExpandWallbangTargets = LPH_NO_VIRTUALIZE(function(TargetPart, Params)
            local TargetPos = TargetPart.Position;
            local Cloud = BuildHitCloud(WallbangCloud, TargetPos, ToNumber(Flags['TargetShiftRange']) or 5);
            local Count = 1;
            for Index = 2, #Cloud do
                local HitPosition = Cloud[Index];
                if typeof(HitPosition) == 'Vector3'
                    and not Fallen.PenRaycast(HitPosition, TargetPos - HitPosition, Params, TargetPart)
                then
                    Count = Count + 1;
                    WallbangTargets[Count] = HitPosition;
                end;
            end;
            return Count;
        end);

        local WallbangHitFor = LPH_NO_VIRTUALIZE(function(Shifted, TargetPart, Params, Count, Deadline)
            local TargetPos = TargetPart.Position;
            for Index = 1, Count do
                if Clock() > Deadline then return false, nil; end;
                local HitPosition = WallbangTargets[Index];
                if not Fallen.PenRaycast(Shifted, HitPosition - Shifted, Params, TargetPart) then
                    return true, (HitPosition ~= TargetPos) and HitPosition or nil;
                end;
            end;
            return false, nil;
        end);

        local WallbangCandidateOrder = LPH_NO_VIRTUALIZE(function(A, B)
            local DepthA, DepthB = WallbangDepth[A], WallbangDepth[B];
            if DepthA ~= DepthB then return DepthA < DepthB; end;
            local GroundA, GroundB = WallbangGround[A], WallbangGround[B];
            if GroundA ~= GroundB then return GroundA < GroundB; end;
            return WallbangReach[A] < WallbangReach[B];
        end);

        local BuildWallbangCandidates = LPH_NO_VIRTUALIZE(function(CamCF, TargetPos, Params, Deadline)
            local CameraPos = CamCF.Position;

            Clear(WallbangDirections);

            AddWallbangDirection(NewVector3(0, 1, 0), 5);
            AddWallbangDirection(NewVector3(0, -1, 0), 7);

            local Right = CamCF.RightVector;
            local Horizontal = NewVector3(Right.X, 0, Right.Z);
            if Horizontal.Magnitude >= 0.01 then
                Horizontal = Horizontal.Unit;
                AddWallbangDirection(Horizontal, 5);
                AddWallbangDirection(-Horizontal, 5);
            end;

            local ToTarget = TargetPos - CameraPos;
            if ToTarget.Magnitude >= 0.01 then
                local Aim = ToTarget.Unit;
                AddWallbangDirection(Aim, 7);
                local Flat = NewVector3(Aim.X, 0, Aim.Z);
                if Flat.Magnitude >= 0.01 then
                    Flat = Flat.Unit;
                    local Side = NewVector3(-Flat.Z, 0, Flat.X);
                    AddWallbangDirection(Flat, 7);
                    AddWallbangDirection(Flat + Side * 0.35, 7);
                    AddWallbangDirection(Flat - Side * 0.35, 7);
                    AddWallbangDirection(Flat + NewVector3(0, 0.35, 0), 7);
                    AddWallbangDirection(Flat - NewVector3(0, 0.35, 0), 7);
                end;
            end;

            local Count = 0;
            for Index = 1, #WallbangDirections do
                if Clock() > Deadline then break; end;
                local Result = Fallen.PenRaycast(CameraPos, WallbangDirections[Index], Params);
                if Result then
                    local Position, Normal = Result.Position, Result.Normal;
                    if typeof(Position) == 'Vector3' and typeof(Normal) == 'Vector3' then
                        local Ground = (Normal.Y >= WALLBANG_GROUND_NORMAL) and 0 or 1;
                        for Step = 1, WALLBANG_DEPTH_COUNT do
                            local Depth = WALLBANG_DEPTHS[Step];
                            local Shifted = Position - Normal * Depth;
                            Count = Count + 1;
                            WallbangShifted[Count] = Shifted;
                            WallbangDepth[Count] = Depth;
                            WallbangReach[Count] = (Shifted - CameraPos).Magnitude;
                            WallbangGround[Count] = Ground;
                            WallbangOrder[Count] = Count;
                        end;
                    end;
                end;
            end;

            for Index = #WallbangOrder, Count + 1, -1 do
                WallbangOrder[Index] = nil;
            end;
            if Count > 1 then Sort(WallbangOrder, WallbangCandidateOrder); end;
            return Count;
        end);

        local ScanWallbangCandidates = LPH_NO_VIRTUALIZE(function(TargetPart, Params, Count, Targets, Deadline)
            for Index = 1, Count do
                if Clock() > Deadline then return nil; end;
                local Slot = WallbangOrder[Index];
                local Shifted = WallbangShifted[Slot];
                local Ok, HitPosition = WallbangHitFor(Shifted, TargetPart, Params, Targets, Deadline);
                if Ok then return Shifted, HitPosition, WallbangDepth[Slot]; end;
            end;
            return nil;
        end);

        local WallbangCache = setmetatable({}, { __mode = 'k' });
        local WALLBANG_HOLD_REACH = 10;
        local WALLBANG_HOLD_TIME = 0.4;
        local WALLBANG_RECHECK = 0.003;

        local function WallbangOriginValid(Entry, TargetPart, CamCF)
            if not (Entry and typeof(Entry.Origin) == 'Vector3') then return false; end;
            if not TargetPart.Parent then return false; end;
            return (Entry.Origin - CamCF.Position).Magnitude <= WALLBANG_HOLD_REACH;
        end;

        local function StoreWallbangShot(TargetPart, Origin, Hit, Depth, Now)
            local Entry = WallbangCache[TargetPart];
            if not Entry then Entry = {}; WallbangCache[TargetPart] = Entry; end;
            Entry.Origin = Origin;
            Entry.Hit = Hit;
            Entry.Depth = Depth;
            Entry.Time = Now;
            return Origin, Hit;
        end;

        local function CachedWallbangShot(TargetPart, Params, AllowHitscan)
            if not (TargetPart and TargetPart.Parent and Params) then return nil; end;
            local Cam = Cache.Workspace.CurrentCamera or Camera;
            if not Cam then return nil; end;

            local CamCF = Cam.CFrame;
            local Now = Clock();
            local Deadline = Now + WALLBANG_BUDGET;
            local Targets = DirectWallbangTarget(TargetPart);
            local Candidates;

            for Phase = 1, 2 do
                if Phase == 2 then
                    if not AllowHitscan or Clock() > Deadline then break; end;
                    Targets = ExpandWallbangTargets(TargetPart, Params);
                    if Targets < 2 then break; end;
                end;

                if not Candidates then
                    Candidates = BuildWallbangCandidates(CamCF, TargetPart.Position, Params, Deadline);
                end;
                if Candidates > 0 then
                    local Origin, Hit, Depth = ScanWallbangCandidates(TargetPart, Params, Candidates, Targets, Deadline);
                    if Origin then
                        local Held = WallbangCache[TargetPart];
                        if Held and Held.Depth and Held.Depth <= Depth
                            and WallbangOriginValid(Held, TargetPart, CamCF) then
                            local HeldOk, HeldHit = WallbangHitFor(Held.Origin, TargetPart, Params, Targets, Clock() + WALLBANG_RECHECK);
                            if HeldOk then return StoreWallbangShot(TargetPart, Held.Origin, HeldHit, Held.Depth, Now); end;
                        end;
                        return StoreWallbangShot(TargetPart, Origin, Hit, Depth, Now);
                    end;
                end;
            end;

            local Entry = WallbangCache[TargetPart];
            if WallbangOriginValid(Entry, TargetPart, CamCF) and (Now - (Entry.Time or 0)) <= WALLBANG_HOLD_TIME then
                local Ok, Hit = WallbangHitFor(Entry.Origin, TargetPart, Params, Targets, Clock() + WALLBANG_RECHECK);
                if Ok then return StoreWallbangShot(TargetPart, Entry.Origin, Hit, Entry.Depth, Now); end;
                return Entry.Origin, Entry.Hit;
            end;

            WallbangCache[TargetPart] = nil;
            return nil;
        end;

        local function FindUndergroundOrigin(OriginCF, TargetPart, TargetPos, Params)
            if not (OriginCF and TargetPart and TargetPart.Parent and TargetPos and Params) then return nil; end;
            local Char = Client.Character;
            local Root = Char and Char:FindFirstChild('HumanoidRootPart');
            local Cam = Cache.Workspace.CurrentCamera or Camera;
            local BasePos = OriginCF.Position;
            local RootPos = (Root and Root.Position) or BasePos;
            local Range = Fallen.ManipRange();
            local StepCount = Clamp(math.ceil(Range), 2, 8);
            local StepSize = Range / StepCount;
            local WS = Cache.Workspace;
            local Raycast = WS.Raycast;
            local CamCF = Cam and Cam.CFrame or OriginCF;
            local Right = CamCF.RightVector;
            local Look = CamCF.LookVector;
            local FlatRight = NewVector3(Right.X, 0, Right.Z);
            local FlatLook = NewVector3(Look.X, 0, Look.Z);
            if FlatRight.Magnitude > 0.01 then FlatRight = FlatRight.Unit; else FlatRight = NewVector3(1, 0, 0); end;
            if FlatLook.Magnitude > 0.01 then FlatLook = FlatLook.Unit; else FlatLook = NewVector3(0, 0, -1); end;

            local Dirs = {
                NewVector3(0, -1, 0),
                NewVector3(0, -0.85, 0) + FlatRight * 0.35,
                NewVector3(0, -0.85, 0) - FlatRight * 0.35,
                NewVector3(0, -0.85, 0) + FlatLook * 0.35,
                NewVector3(0, -0.85, 0) - FlatLook * 0.35,
                FlatRight, -FlatRight, FlatLook, -FlatLook,
                NewVector3(0, 1, 0),
            };

            local Best, BestScore;
            for I = 1, #Dirs do
                local Dir = Dirs[I];
                if Dir.Magnitude > 0.01 then
                    Dir = Dir.Unit;
                    local Blocked = false;
                    for Step = 1, StepCount do
                        local Pos = BasePos + Dir * (Step * StepSize);
                        local Obstruction = Raycast(WS, BasePos, Pos - BasePos, Params);
                        if Obstruction then
                            Blocked = true;
                            break;
                        end;
                        local Hit = Raycast(WS, Pos, TargetPos - Pos, Params);
                        if Hit and Hit.Instance and Hit.Instance:IsDescendantOf(TargetPart.Parent) then
                            local RootDist = (Pos - RootPos).Magnitude;
                            if RootDist <= Range + 0.35 then
                                local Score = RootDist + (I * 0.01);
                                if not BestScore or Score < BestScore then
                                    Best, BestScore = Pos, Score;
                                end;
                            end;
                        end;
                    end;
                    if Best and not Blocked then break; end;
                end;
            end;
            return Best;
        end;

        local function IsCFrameVisible(FromCF, ToCF, Params)
            if not (FromCF and ToCF) then return false; end;
            local Hit = Cache.Workspace:Raycast(FromCF.Position, ToCF.Position - FromCF.Position, Params);
            return not Hit;
        end;

        Fallen.HitScanPosition = function(OriginCF, TargetPart, ScanDist)
            if not (OriginCF and TargetPart and TargetPart.Parent) then return nil; end;
            local Params = ManipParams();
            local BasePos = typeof(OriginCF) == 'CFrame' and OriginCF.Position or OriginCF;
            local Dist = ToNumber(ScanDist) or ToNumber(Flags['TargetShiftRange']) or 5;
            local _, Hit = SolveShift(BasePos, TargetPart, Params, 0, Dist, 24);
            return Hit;
        end;

        Fallen.FindVisiblePosition = function(OriginCF, TargetPart, MaxDist, ScanDist)
            if not (OriginCF and TargetPart and TargetPart.Parent) then return nil; end;
            local BasePos = typeof(OriginCF) == 'CFrame' and OriginCF.Position or OriginCF;
            local Params = ManipParams();
            local MaxDistance = ToNumber(MaxDist) or (Flags['TeleportPeek2'] and ToNumber(Flags['TeleportPeekDist2']) or Fallen.ManipRange());
            local TargetPos = TargetPart.Position;
            local TargetParent = TargetPart.Parent;
            local Requested, Modes = ScanPointCount();
            if Modes < 1 or MaxDistance <= 0 then return nil; end;
            local WS = Cache.Workspace;
            local Raycast = WS.Raycast;
            local Points = GetScanPoints(VisiblePoints, BasePos, Requested, Modes, MaxDistance);
            local Used = 0;

            for Index = 1, #Points do
                local Pos = Points[Index];
                if not Raycast(WS, BasePos, Pos - BasePos, Params) then
                    local Hit = Raycast(WS, Pos, TargetPos - Pos, Params);
                    if not Hit or (Hit.Instance and Hit.Instance:IsDescendantOf(TargetParent)) then
                        return Pos;
                    end;
                end;
                Used = Used + 1;
                if Used >= 16 then
                    Used = 0;
                    task.wait();
                    if not TargetPart.Parent then return nil; end;
                end;
            end;
            return nil;
        end;

        Fallen.OriginScan = function(TargetPart)
            local Char = Client.Character;
            if not TargetPart or not TargetPart.Parent or not Char then return nil; end;
            local Head = Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart');
            local OriginCF = (Head and Head.CFrame) or (Cache.Workspace.CurrentCamera or Camera).CFrame;
            local Params = ManipParams();
            if Fallen.IsUnderground and Fallen.IsUnderground(TargetPart.Parent) then
                return nil;
            end;
            if IsPartVisibleFromCF(OriginCF, TargetPart, Params) then return nil; end;
            return FindManipulationPosition(OriginCF, TargetPart, Params, Fallen.ManipRange(), 4, false);
        end;

        Fallen.WallbangScan = function(TargetPart)
            local Char = Client.Character;
            if not TargetPart or not TargetPart.Parent or not Char then return nil; end;
            local Head = Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart');
            local OriginCF = (Head and Head.CFrame) or (Cache.Workspace.CurrentCamera or Camera).CFrame;
            local Params = ManipParams();
            if IsPartVisibleFromCF(OriginCF, TargetPart, Params) then return nil; end;
            return CachedWallbangShot(TargetPart, Params, false);
        end;

        Fallen.ScanPositionVisible = function(Position, TargetPart, FromPos)
            if typeof(Position) ~= 'Vector3' then return false; end;
            local Params = ManipParams();
            local Origin = FromPos;
            if typeof(Origin) ~= 'Vector3' then
                local Char = Client.Character;
                local Head = Char and (Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart'));
                local Cam = Cache.Workspace.CurrentCamera or Camera;
                Origin = (Head and Head.Position) or (Cam and Cam.CFrame.Position);
            end;
            if typeof(Origin) ~= 'Vector3' then return false; end;
            local TargetParent = TargetPart and TargetPart.Parent;
            if not PathClear(Origin, Position, Params, TargetParent, TargetPart) then return false; end;
            local TargetPos = TargetPart and TargetPart.Position;
            if typeof(TargetPos) == 'Vector3' and not HitReachesTarget(Position, TargetPos, Params, TargetPart) then
                return false;
            end;
            return true;
        end;

        Fallen.DestinationScan = function(TargetPart, OverrideOrigin, MaxRange, AllowUnderground)
            local Char = Client.Character;
            if not TargetPart or not TargetPart.Parent or not Char then return nil; end;
            local Params = ManipParams();
            local Origin;
            if OverrideOrigin then
                Origin = OverrideOrigin;
            else
                local Head = Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart');
                local OriginCF = (Head and Head.CFrame) or (Cache.Workspace.CurrentCamera or Camera).CFrame;
                if IsPartVisibleFromCF(OriginCF, TargetPart, Params) then return nil; end;
                Origin = OriginCF.Position;
            end;
            local ScanDistance = ToNumber(Flags['TargetShiftRange']) or 5;
            local Cap = ToNumber(MaxRange);
            if Cap and ScanDistance > Cap then ScanDistance = Cap; end;
            local TargetPos = TargetPart.Position;
            local Cloud = BuildHitCloud(DestinationCloud, TargetPos, ScanDistance);
            for Index = 2, #Cloud do
                local HitPosition = Cloud[Index];
                if not Fallen.PenRaycast(HitPosition, TargetPos - HitPosition, Params, TargetPart)
                    and not Fallen.PenRaycast(Origin, HitPosition - Origin, Params, TargetPart)
                then
                    return HitPosition;
                end;
            end;
            return nil;
        end;

        Fallen.WallbangShiftScan = function(TargetPart)
            if not TargetPart or not TargetPart.Parent then return nil; end;
            local Char = Client.Character;
            if not Char then return nil; end;
            local Params = ManipParams();
            local Head = Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart');
            local OriginCF = (Head and Head.CFrame) or (Cache.Workspace.CurrentCamera or Camera).CFrame;
            if IsPartVisibleFromCF(OriginCF, TargetPart, Params) then return nil; end;
            return CachedWallbangShot(TargetPart, Params, true);
        end;

        Fallen.CrossScan = function(TargetPart)
            local Char = Client.Character;
            if not TargetPart or not TargetPart.Parent or not Char then return nil; end;
            if Fallen.IsUnderground(TargetPart.Parent) then return nil; end;
            local Head = Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart');
            local OriginCF = (Head and Head.CFrame) or (Cache.Workspace.CurrentCamera or Camera).CFrame;
            local Params = ManipParams();
            if IsPartVisibleFromCF(OriginCF, TargetPart, Params) then return nil; end;
            local Range = Fallen.ManipRange();
            local ScanDist = ToNumber(Flags['TargetShiftRange']) or 7.5;
            return FindManipulationPosition(OriginCF, TargetPart, Params, Range, ScanDist, true);
        end;

        Fallen.IsTargetVisible = function(TargetPart)
            local Char = Client.Character;
            if not TargetPart or not TargetPart.Parent or not Char then return false; end;
            local Head = Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart');
            local OriginCF = (Head and Head.CFrame) or (Cache.Workspace.CurrentCamera or Camera).CFrame;
            return IsPartVisibleFromCF(OriginCF, TargetPart, ManipParams()) and true or false;
        end;

        Fallen._UGCache = Fallen._UGCache or {};
        local UGSweep = 0;
        Fallen.IsUnderground = function(Char)
            if not Char then return false; end;
            UGSweep = UGSweep + 1;
            if UGSweep >= 240 then
                UGSweep = 0;
                for Model in next, Fallen._UGCache do
                    if not Model.Parent then Fallen._UGCache[Model] = nil; end;
                end;
            end;
            local Cached = Fallen._UGCache[Char];
            local Clock = os.clock();
            if Cached and (Clock - Cached[2]) < 0.25 then return Cached[1]; end;
            local Hum = Char:FindFirstChildOfClass('Humanoid');
            local Result = false;
            if Hum then
                local ok, tracks = pcall(Hum.GetPlayingAnimationTracks, Hum);
                if ok and type(tracks) == 'table' then
                    for _, Track in next, tracks do
                        if Track.Animation and Track.Animation.AnimationId == 'rbxassetid://13435049596' then
                            Result = true;
                            break;
                        end;
                    end;
                end;
            end;
            Fallen._UGCache[Char] = { Result, Clock };
            return Result;
        end;

        Fallen.UndergroundFacePart = function(Char)
            if not Char then return nil; end;
            local Best, BestScore;
            for _, P in next, Char:GetDescendants() do
                if P:IsA('BasePart') then
                    local S = P.Size;
                    local MinAxis = math.min(S.X, S.Y, S.Z);
                    if MinAxis >= 3 and (not BestScore or MinAxis > BestScore) then
                        Best, BestScore = P, MinAxis;
                    end;
                end;
            end;
            if Best then return Best; end;
            local Face = Char:FindFirstChild('Face') or Char:FindFirstChild('FACE') or Char:FindFirstChild('face');
            if Face and Face:IsA('BasePart') then return Face; end;
            return Char:FindFirstChild('Head');
        end;

        Fallen.UndergroundFacePosition = function(Part)
            if not (Part and Part.Parent) then return nil; end;
            local Char = Part.Parent;
            local Aim = Fallen.UndergroundFacePart(Char);
            if not (Aim and Aim:IsA('BasePart')) then Aim = Part; end;

            local Cam = Cache.Workspace.CurrentCamera or Camera;
            local Barrel = Fallen.BarrelPart;
            local FromPos = (Fallen.Origin and Fallen.Origin())
                or (Cam and Cam.CFrame.Position)
                or (Barrel and Barrel:IsA('BasePart') and Barrel.CFrame.Position)
                or Aim.Position;

            local WS = Cache.Workspace;
            local Params = ManipParams();
            local Center = Aim.Position;
            local Half = Aim.Size * 0.5;

            local function Reachable(Point)
                local Hit = WS:Raycast(FromPos, Point - FromPos, Params);
                return Hit and Hit.Instance and Hit.Instance:IsDescendantOf(Char);
            end;

            local Cands = {};
            local function AddLocal(Off, Score)
                Cands[#Cands + 1] = { Center + Aim.CFrame:VectorToWorldSpace(Off), Score };
            end;

            local TopLevels = { 0.45, 0.55, 0.35, 0.65, 0.25 };
            for Yi, Y in next, TopLevels do
                AddLocal(NewVector3(0, Half.Y * Y, 0), Yi * 0.01);

                local HorizontalLevels = { 0.12, 0.22, 0.34 };
                for Hi, H in next, HorizontalLevels do
                    local Score = (Yi * 0.04) + (Hi * 0.12);
                    AddLocal(NewVector3(Half.X * H, Half.Y * Y, 0), Score);
                    AddLocal(NewVector3(-Half.X * H, Half.Y * Y, 0), Score);
                    AddLocal(NewVector3(0, Half.Y * Y, Half.Z * H), Score);
                    AddLocal(NewVector3(0, Half.Y * Y, -Half.Z * H), Score);
                    AddLocal(NewVector3(Half.X * H, Half.Y * Y, Half.Z * H), Score + 0.06);
                    AddLocal(NewVector3(-Half.X * H, Half.Y * Y, Half.Z * H), Score + 0.06);
                    AddLocal(NewVector3(Half.X * H, Half.Y * Y, -Half.Z * H), Score + 0.06);
                    AddLocal(NewVector3(-Half.X * H, Half.Y * Y, -Half.Z * H), Score + 0.06);
                end;
            end;

            local Levels = { 0, 0.2, 0.35, 0.5, 0.65, 0.8 };
            for _, R in next, Levels do
                for DX = -1, 1 do
                    for DY = 0, 1 do
                        for DZ = -1, 1 do
                            local Off = NewVector3(DX * Half.X * R, DY * Half.Y * R, DZ * Half.Z * R);
                            local LocalY = Half.Y > 0 and (Off.Y / Half.Y) or 0;
                            local HorizontalScore = ((math.abs(Off.X) / math.max(Half.X, 0.05)) + (math.abs(Off.Z) / math.max(Half.Z, 0.05))) * 0.65;
                            local VerticalScore = math.abs(LocalY - 0.5) * 0.45;
                            AddLocal(Off, 1 + HorizontalScore + VerticalScore);
                        end;
                    end;
                end;
            end;
            table.sort(Cands, function(A, B) return A[2] < B[2]; end);
            for _, C in next, Cands do
                if Reachable(C[1]) then return C[1]; end;
            end;

            return nil;
        end;

        Fallen.UndergroundOriginPosition = function(Part)
            if not (Part and Part.Parent) then return nil, nil; end;
            local Char = Client.Character;
            if not Char then return nil, nil; end;
            local Head = Char:FindFirstChild('Head') or Char:FindFirstChild('HumanoidRootPart');
            local Cam = Cache.Workspace.CurrentCamera or Camera;
            local OriginCF = (Head and Head.CFrame) or (Cam and Cam.CFrame);
            if not OriginCF then return nil, nil; end;
            local Params = ManipParams();
            local TargetPos = Fallen.UndergroundFacePosition(Part);
            if not TargetPos then return nil, nil; end;
            local OriginPos = FindUndergroundOrigin(OriginCF, Part, TargetPos, Params);
            if not OriginPos then return nil, TargetPos; end;
            return OriginPos, TargetPos;
        end;
    end;

    local function ShootReady()
        if type(Fallen.StartShoot) ~= 'function' or type(Fallen.StopShoot) ~= 'function' then return false; end;
        local Char = Client.Character;
        if not Char or not Char.Parent then return false; end;
        local VC = Char:FindFirstChild('ViewmodelController');
        if not VC or (Fallen.ShootVC and Fallen.ShootVC ~= VC) then return false; end;
        local Hum = Char:FindFirstChildOfClass('Humanoid');
        if Hum and Hum.Health <= 0 then return false; end;
        return true;
    end;

    local RAGE_SCAN_INTERVALS = { ['No Delay'] = 0, Highest = 0, High = 0.03, Medium = 0.07, Low = 0.15, Lowest = 0.3 };
    Legitbot.RagebotStep = LPH_NO_VIRTUALIZE(function(self, Now)
        local Cam = Workspace.CurrentCamera or Camera;
        if not Cam or not Esp or not Esp.Main or not Esp.Main.Cache then return; end;
        local CamPos = Cam.CFrame.Position;
        local Conditions = Flags['AimAssistConditions'];
        local CondTeam = self:Condition(Conditions, 'Team');
        local CondFriend = self:Condition(Conditions, 'Friend');
        local CondMod = self:Condition(Conditions, 'Moderator');
        local HitPartMode = Flags['AimAssistHitpart'] or 'Head';
        local Mouse = GetMouseLocation(UserInputService);
        local Priority = Flags['PriorityOnlyRagebot'];
        local RageCond = Flags['Conditions'];
        local CondsEmpty = type(RageCond) ~= 'table' or not next(RageCond);
        local CondVisible = CondsEmpty or self:Condition(RageCond, 'Visible');
        local CondOrigin = CondsEmpty or self:Condition(RageCond, 'Origin Shift');
        local CondTargetShift = CondsEmpty or self:Condition(RageCond, 'Target Shift');
        local CondCross = CondsEmpty or self:Condition(RageCond, 'Cross Shift');
        local CondWallbang = CondsEmpty or self:Condition(RageCond, 'Wallbang');
        local MaxRange;
        if Flags['FollowWeaponsMax'] then MaxRange = Fallen.WeaponRange and (Fallen.WeaponRange - 100);
        elseif Flags['MaxDistance'] then MaxRange = ToNumber(Flags['MaxDistanceSlider']); end;
        local ScanInterval = RAGE_SCAN_INTERVALS[Flags['ScanningPriority']] or 0.07;
        local RescanInterval = 0.15;
        do
            local Best;
            if Flags['TargetShift'] then local I = RAGE_SCAN_INTERVALS[Flags['TargetShiftPriority']]; if I and (not Best or I < Best) then Best = I; end; end;
            if Flags['OriginShift'] then local I = RAGE_SCAN_INTERVALS[Flags['OriginShiftPriority']]; if I and (not Best or I < Best) then Best = I; end; end;
            if Flags['Wallbang'] then local I = RAGE_SCAN_INTERVALS[Flags['WallbangPriority']]; if I and (not Best or I < Best) then Best = I; end; end;
            if Best then RescanInterval = Best; if Best < ScanInterval then ScanInterval = Best; end; end;
        end;
        local NoYield = Flags['ScanningPriority'] == 'No Delay'
            or (Flags['TargetShift'] and Flags['TargetShiftPriority'] == 'No Delay')
            or (Flags['OriginShift'] and Flags['OriginShiftPriority'] == 'No Delay')
            or (Flags['Wallbang'] and Flags['WallbangPriority'] == 'No Delay')
            or false;

        self._RageCache = self._RageCache or {};
        local RC = self._RageCache;
        self._RageSweep = (self._RageSweep or 0) + 1;
        if self._RageSweep >= 60 then
            self._RageSweep = 0;
            for Part, Entry in next, RC do
                if not Part.Parent or (not Entry.Scanning and (Entry.Time or 0) > 0 and (Now - Entry.Time) > 10) then
                    RC[Part] = nil;
                end;
            end;
        end;
        local Best, BestPart, BestEntry, BestDist;
        local BestEnemy, BestEnemyPart, BestEnemyEntry, BestEnemyDist;
        local Stale;
        self._RageStatus = self._RageStatus or {};
        table.clear(self._RageStatus);
        local Status = self._RageStatus;
        Fallen.RageStatus = Status;

        local Consider = function(Data)
            if not Data then return; end;
            if Data.Player == Client then return; end;
            local Char = (Data.Player and Data.Player.Character) or Data.Character;
            if not Char or not Char.Parent then return; end;
            local Hum = Char:FindFirstChildOfClass('Humanoid');
            local Health = (Hum and Hum.Health) or Data.Health;
            if Health and Health <= 0 then return; end;
            if ListFriendly(Data) then return; end;
            if CondTeam and SameTeam(Data) then return; end;
            if CondFriend and Data.IsFriendsList then return; end;
            if CondMod and Data.IsModerator then return; end;
            local HitData = Data;
            if Char ~= Data.Character then HitData = { Character = Char }; end;
            local Part = self:GetHitPart(HitData, HitPartMode, Mouse, Cam);
            if not Part or not Part.Parent then return; end;
            local Dist = (Part.Position - CamPos).Magnitude;
            if MaxRange and Dist > MaxRange then return; end;
            local ScreenPos, OnScreen = Cam:WorldToViewportPoint(Part.Position);
            local MouseDist = (OnScreen and ScreenPos.Z > 0)
                and (NewVector2(ScreenPos.X, ScreenPos.Y) - Mouse).Magnitude
                or 9e9;
            local Entry = RC[Part];
            if not Entry then Entry = { Time = 0 }; RC[Part] = Entry; end;
            if not Entry.V and Entry.V ~= false then
                local ok, vis = pcall(Fallen.IsTargetVisible, Part);
                if ok then Entry.V = vis; end;
            end;
            if Entry.V == nil then Entry.V = false; end;
            if (Now - (Entry.Time or 0)) > RescanInterval and not Entry.Scanning then
                Stale = Stale or {};
                Stale[#Stale + 1] = { Part = Part, Entry = Entry, Dist = Dist, Mouse = MouseDist };
            end;
            if Entry.UG then
                local Anchor = Entry.UGPos;
                if not (Fallen.IsUnderground and Fallen.IsUnderground(Part.Parent))
                    or typeof(Anchor) ~= 'Vector3'
                    or (Part.Position - Anchor).Magnitude > 1.5
                then
                    Entry.S = nil; Entry.M = nil; Entry.UG = false; Entry.UGPos = nil;
                end;
            end;
            if Entry.S and not Entry.UG and not Entry.W and Fallen.ScanPositionVisible
                and not Fallen.ScanPositionVisible(Entry.S, Part)
            then
                Entry.S = nil;
            end;
            if Entry.M and not Entry.UG and not Entry.W and Fallen.ScanPositionVisible
                and not Fallen.ScanPositionVisible(Entry.S or Part.Position, Part, Entry.M)
            then
                Entry.M = nil;
            end;
            if Entry.CS and Entry.CO and Fallen.ScanPositionVisible
                and not Fallen.ScanPositionVisible(Entry.CS, Part, Entry.CO)
            then
                Entry.CS = nil;
            end;
            local Shootable = (Entry.V and CondVisible)
                or (Entry.M and CondOrigin)
                or (Entry.S and CondTargetShift)
                or (Entry.UG and Entry.S)
                or (Entry.CO and Entry.CS and CondCross)
                or (Entry.W and CondWallbang);
            if Shootable and (not BestDist or MouseDist < BestDist) then
                BestDist = MouseDist; Best = Data; BestPart = Part; BestEntry = Entry;
            end;
            if Shootable and Data.IsEnemy and (not BestEnemyDist or MouseDist < BestEnemyDist) then
                BestEnemyDist = MouseDist; BestEnemy = Data; BestEnemyPart = Part; BestEnemyEntry = Entry;
            end;
            Status[Data] = (Entry.UG and 'Resolved')
                or (Entry.CO and Entry.CS and 'CrossShift')
                or (Entry.W and 'Wallbang')
                or (Entry.M and 'OriginShift') or (Entry.S and 'TargetShift') or nil;
        end;

        for _, Data in next, Esp.Main.Cache do Consider(Data); end;
        if Flags['AimAssistAI'] and AI and AI.Main and AI.Main.Cache then
            for _, Data in next, AI.Main.Cache do Consider(Data); end;
        end;

        if Stale and not self._RageScanning and Now >= (self._RageScanNext or 0) then
            self._RageScanNext = Now + ScanInterval;
            table.sort(Stale, function(a, b)
                local at, bt = a.Entry.Time or 0, b.Entry.Time or 0;
                if at ~= bt then return at < bt; end;
                return (a.Dist or 9e9) < (b.Dist or 9e9);
            end);
            local ScanBudget = ToNumber(Flags['ScanBudget']) or 3;
            for i = #Stale, ScanBudget + 1, -1 do Stale[i] = nil; end;
            self._RageScanning = true;
            for _, Item in next, Stale do Item.Entry.Scanning = true; end;
            task.spawn(function()
                if not NoYield then task.wait(); end;
                for _, Item in next, Stale do
                    local Part, Entry = Item.Part, Item.Entry;
                    pcall(function()
                        local oOn, tOn, wOn = Flags['OriginShift'], Flags['TargetShift'], Flags['Wallbang'];
                        local isUnderground = Fallen.IsUnderground and Fallen.IsUnderground(Part.Parent) or false;
                        local ugTarget = Flags['UndergroundResolver'] and isUnderground or false;
                        local V = Fallen.IsTargetVisible and Fallen.IsTargetVisible(Part) or false;
                        local S, M, CO, CS, W;
                            if ugTarget then
                            if Fallen.UndergroundOriginPosition then
                                M, S = Fallen.UndergroundOriginPosition(Part);
                            else
                                S = Fallen.UndergroundFacePosition and Fallen.UndergroundFacePosition(Part) or nil;
                            end;
                        elseif not V then
                            if not isUnderground then
                                S = tOn and Fallen.DestinationScan(Part) or nil;
                                if not NoYield then task.wait(); end;
                                M = oOn and Fallen.OriginScan(Part) or nil;
                                if oOn and tOn and not M and not S then
                                    if not NoYield then task.wait(); end;
                                    local a, b = Fallen.CrossScan(Part);
                                    if b then
                                        local CrossChar = Client.Character;
                                        local CrossHead = CrossChar and (CrossChar:FindFirstChild('Head') or CrossChar:FindFirstChild('HumanoidRootPart'));
                                        local Reach = Fallen.ManipRange() + 0.5;
                                        if a and CrossHead and (a - CrossHead.Position).Magnitude <= Reach then CO, CS = a, b; end;
                                    else M = a; end;
                                end;
                                if Flags['TeleportPeek2'] and Fallen.FindVisiblePosition then
                                    if not NoYield then task.wait(); end;
                                    local Head = Client.Character and Client.Character:FindFirstChild('Head');
                                    local CF = Head and Head.CFrame or Camera and Camera.CFrame;
                                    if CF then
                                        local a = Fallen.FindVisiblePosition(CF, Part);
                                        if a then M = a; end;
                                    end;
                                end;
                            end;
                            if wOn then
                                if not NoYield then task.wait(); end;
                                if tOn then
                                    local SavedS = S;
                                    W, S = Fallen.WallbangShiftScan(Part);
                                    if not W and not S then S = SavedS; end;
                                else
                                    W = Fallen.WallbangScan(Part);
                                end;
                            end;
                            local ShotOrigin = W or M or CO;
                            if S and ShotOrigin and Fallen.ScanPositionVisible
                                and Fallen.ScanPositionVisible(Part.Position, Part, ShotOrigin)
                            then
                                S = nil;
                            end;
                        end;
                        Entry.M = M; Entry.S = S; Entry.CO = CO; Entry.CS = CS; Entry.W = W;
                        Entry.UG = ugTarget and S ~= nil or false;
                        Entry.UGPos = Entry.UG and Part.Position or nil;
                        Entry.V = V; Entry.Time = Tick();
                    end);
                    Entry.Scanning = false;
                    if not NoYield then task.wait(); end;
                end;
                self._RageScanning = false;
            end);
        end;

        local FireOK = true;
        if Priority then
            if BestEnemy then
                Best = BestEnemy; BestPart = BestEnemyPart; BestEntry = BestEnemyEntry;
            else
                FireOK = false;
            end;
        end;

        self.Target = Best; self.TargetPart = BestPart;
        if Targeting then
            Targeting.Target = Best; Targeting.TargetPart = BestPart; Targeting.CanAutoShoot = BestPart ~= nil;
            if BestEntry and BestPart then
                local Plain = BestEntry.V and not BestEntry.UG;
                if Plain then
                    BestEntry.M = nil; BestEntry.S = nil; BestEntry.CO = nil; BestEntry.CS = nil; BestEntry.W = nil;
                end;
                local Manip = BestEntry.W or BestEntry.M or BestEntry.CO;
                local Scan = BestEntry.S or BestEntry.CS;
                Targeting.ManipulatedOrigin = Manip;
                Targeting.OriginIsWallbang = BestEntry.W ~= nil;
                Targeting.ScannedPosition = Scan;
                Targeting.ScannedPart = Scan and BestPart or nil;
                Targeting.Manipulated = (Manip or Scan) and true or false;
                Targeting.ManipulatedPart = (Manip or Scan) and BestPart or nil;
                Targeting.ManipulatedType = (BestEntry.UG and 'Resolved') or (BestEntry.CO and BestEntry.CS and 'CrossShift') or (BestEntry.W and 'Wallbang') or (BestEntry.M and 'OriginShift') or (BestEntry.S and 'TargetShift') or nil;
            else
                Targeting.ManipulatedOrigin = nil; Targeting.OriginIsWallbang = false;
                Targeting.ScannedPosition = nil; Targeting.ScannedPart = nil;
                Targeting.Manipulated = false; Targeting.ManipulatedPart = nil; Targeting.ManipulatedType = nil;
            end;
        end;

        if FireOK and BestPart and BestPart.Parent then
            if ShootReady() and not Fallen.AutoShooting then
                Fallen.AutoShooting = true;
                Fallen.RageWasFiring = true;
                Fallen.LastAutoShot = Tick();
                task.spawn(function()
                    pcall(Fallen.StartShoot);
                    task.wait();
                    if ShootReady() then pcall(Fallen.StopShoot); end;
                    Fallen.AutoShooting = false;
                end);
            end;
        elseif Fallen.RageWasFiring then
            Fallen.RageWasFiring = false;
            if ShootReady() then pcall(Fallen.StopShoot); end;
        end;
    end);

    Legitbot.Step = LPH_NO_VIRTUALIZE(function(self, DeltaTime)
        local RageNow = Flags['Ragebot'] and Fallen.RagebotActive ~= false
            and Flags['AimAssist'] and Flags['AimAssistMethod'] == 'pSilent'
            and not (Library.CurrentWindow and Library.CurrentWindow.Visible == true);
        if not RageNow and Fallen.RageWasFiring then
            Fallen.RageWasFiring = false;
            if ShootReady() then pcall(Fallen.StopShoot); end;
        end;

        if Targeting and Targeting.LockedPos and Flags['TeleportPeek2'] and not Targeting.OriginIsWallbang and Targeting.TargetPart and (Targeting.LockedExpiry or 0) > tick() then
            local Root = Client.Character and Client.Character:FindFirstChild('HumanoidRootPart');
            if Root then
                Root.CFrame = NewCFrame(Targeting.LockedPos, Targeting.TargetPart.Position);
            end;
        elseif Targeting then
            Targeting.LockedPos = nil;
        end;

        if not Flags['AimAssist']
            or (Library.CurrentWindow and Library.CurrentWindow.Visible == true) then
            self.Target = nil; self.TargetPart = nil; self.LastMove = EmptyVector2; self.LastCamera = nil; self.NextTargetScan = nil;
            if Targeting then Targeting.Target = nil; Targeting.TargetPart = nil; Targeting.CanAutoShoot = false; Targeting.ManipulatedOrigin = nil; Targeting.OriginIsWallbang = false; Targeting.Manipulated = false; Targeting.ManipulatedType = nil; Targeting.ManipulatedPart = nil; Targeting.ScannedPosition = nil; Targeting.ScannedPart = nil; end;
            return;
        end;

        local Now = Tick();
        if (Flags['Ragebot'] and Fallen.RagebotActive ~= false) and Flags['AimAssistMethod'] == 'pSilent' then
            self:RagebotStep(Now);
            return;
        end;
        local Data, Part = self.Target, self.TargetPart;
        if Now >= (self.NextTargetScan or 0) or not Data or not Part or not Part.Parent then
            Data, Part = self:GetTarget();
            self.NextTargetScan = Now + 1 / 45;
        end;
        self.Target = Data; self.TargetPart = Part;
        if Targeting then Targeting.Target = Data; Targeting.TargetPart = Part; Targeting.CanAutoShoot = Part ~= nil; end;
        if not Data or not Part or not Part.Parent then self.LastMove = EmptyVector2; self.LastCamera = nil; return; end;

        if Flags['AimAssistMethod'] == 'pSilent' then
            if Targeting then
                local ScanT = Tick();
                local ScanCam = Workspace.CurrentCamera or Camera;
                local OriginPos = ScanCam and ScanCam.CFrame.Position;
                local ScanMap = self._ScanCacheMap;
                if not ScanMap then ScanMap = {}; self._ScanCacheMap = ScanMap; end;
                self._ScanSweep = (self._ScanSweep or 0) + 1;
                if self._ScanSweep >= 60 then
                    self._ScanSweep = 0;
                    for Key, Val in next, ScanMap do
                        if not Key.Parent or (ScanT - (Val.Time or 0)) > 10 then ScanMap[Key] = nil; end;
                    end;
                end;
                local SC = ScanMap[Part];
                local Reuse = SC
                    and (ScanT - (SC.Time or 0)) <= 0.1
                    and OriginPos and SC.Origin and (OriginPos - SC.Origin).Magnitude <= 4;
                if not Reuse and not self._Scanning then
                    self._Scanning = true;
                    local scanPart = Part;
                    local scanOrigin = OriginPos;
                    task.spawn(function()
                        task.wait();
                        pcall(function()
                            local oOn = Flags['OriginShift'];
                            local tOn = Flags['TargetShift'];
                            local wOn = Flags['Wallbang'];
                            local isUnderground = Fallen.IsUnderground and Fallen.IsUnderground(scanPart.Parent) or false;
                            local ugTarget = Flags['UndergroundResolver'] and isUnderground or false;
                            local V = Fallen.IsTargetVisible and Fallen.IsTargetVisible(scanPart) or false;
                        local S, M, CO, CS, W;
                            if ugTarget then
                                if Fallen.UndergroundOriginPosition then
                                    M, S = Fallen.UndergroundOriginPosition(scanPart);
                                else
                                    S = Fallen.UndergroundFacePosition and Fallen.UndergroundFacePosition(scanPart) or nil;
                                end;
                            elseif not V then
                                if not isUnderground then
                                    S = tOn and Fallen.DestinationScan and Fallen.DestinationScan(scanPart) or nil;
                                    M = oOn and Fallen.OriginScan and Fallen.OriginScan(scanPart) or nil;
                                    if oOn and tOn and not M and not S and Fallen.CrossScan then
                                        local a, b = Fallen.CrossScan(scanPart);
                                        if b then
                                            local CrossChar = Client.Character;
                                            local CrossHead = CrossChar and (CrossChar:FindFirstChild('Head') or CrossChar:FindFirstChild('HumanoidRootPart'));
                                            local Reach = Fallen.ManipRange() + 0.5;
                                            if a and CrossHead and (a - CrossHead.Position).Magnitude <= Reach then CO, CS = a, b; end;
                                        else
                                            M = a;
                                        end;
                                    end;
                                    if Flags['TeleportPeek2'] and Fallen.FindVisiblePosition then
                                        local Head = Client.Character and Client.Character:FindFirstChild('Head');
                                        local CF = Head and Head.CFrame or Camera and Camera.CFrame;
                                        if CF then
                                            local a = Fallen.FindVisiblePosition(CF, scanPart);
                                            if a then M = a; end;
                                        end;
                                    end;
                                end;
                                if wOn and Fallen.WallbangScan then
                                    if tOn and Fallen.WallbangShiftScan then
                                        local SavedS = S;
                                        W, S = Fallen.WallbangShiftScan(scanPart);
                                        if not W and not S then S = SavedS; end;
                                    else
                                        W = Fallen.WallbangScan(scanPart);
                                    end;
                                end;
                                local ShotOrigin = W or M or CO;
                                if S and ShotOrigin and Fallen.ScanPositionVisible
                                    and Fallen.ScanPositionVisible(scanPart.Position, scanPart, ShotOrigin)
                                then
                                    S = nil;
                                end;
                            end;
                            ScanMap[scanPart] = { Part = scanPart, Time = Tick(), Origin = scanOrigin, M = M, S = S, CO = CO, CS = CS, W = W, V = V, UG = ugTarget and S ~= nil or false };
                        end);
                        self._Scanning = false;
                    end);
                end;

                local Use = SC;
                local UM = Use and Use.M or nil;
                local UCO = Use and Use.CO or nil;
                local UCS = Use and Use.CS or nil;
                local US = Use and Use.S or nil;
                local UW = Use and Use.W or nil;
                local UV = Use and Use.V or false;
                local UUG = Use and Use.UG or false;

                if US and not UUG and not UW and Fallen.ScanPositionVisible
                    and not Fallen.ScanPositionVisible(US, Part)
                then
                    US = nil;
                end;
                if UCS and UCO and Fallen.ScanPositionVisible
                    and not Fallen.ScanPositionVisible(UCS, Part, UCO)
                then
                    UCS = nil;
                end;

                if UV and not UUG then
                    UM = nil; UCO = nil; UCS = nil; US = nil; UW = nil;
                end;
                local Manip = UW or UM or UCO;
                local OriginIsWallbang = UW ~= nil;
                local CrossNow = (UCO and UCS) ~= nil;

                local NowT = ScanT;
                local HoldT = 0.4;
                if UM or UCO then self._ManipSeen = { Time = NowT, Part = Part }; end;
                if UW then self._WallbangSeen = { Time = NowT, Part = Part }; end;
                if US then self._ScanSeen = { Time = NowT, Part = Part, Position = US }; end;
                if CrossNow then self._CrossSeen = { Time = NowT, Part = Part }; end;
                local HeldScan = self._ScanSeen and self._ScanSeen.Part == Part
                    and (NowT - self._ScanSeen.Time) < HoldT and self._ScanSeen.Position or nil;
                if HeldScan and Fallen.ScanPositionVisible and not Fallen.ScanPositionVisible(HeldScan, Part) then
                    HeldScan = nil;
                end;
                local Scan = US or UCS or HeldScan;

                Targeting.ManipulatedOrigin = Manip;
                Targeting.OriginIsWallbang = OriginIsWallbang;
                Targeting.ScannedPosition = Scan;
                Targeting.ScannedPart = Scan and Part or nil;

                local ManipActive = (UM or UCO) ~= nil or (self._ManipSeen and self._ManipSeen.Part == Part and (NowT - self._ManipSeen.Time) < HoldT) or false;
                local WallbangActive = (UW ~= nil or (self._WallbangSeen and self._WallbangSeen.Part == Part and (NowT - self._WallbangSeen.Time) < HoldT)) or false;
                local ScanActive = Scan ~= nil;
                local CrossActive = CrossNow or (self._CrossSeen and self._CrossSeen.Part == Part and (NowT - self._CrossSeen.Time) < HoldT) or false;

                Targeting.ManipulatedPart = (ManipActive or ScanActive or WallbangActive) and Part or nil;
                Targeting.Manipulated = ManipActive or ScanActive or WallbangActive;
                Targeting.ManipulatedType = (UUG and 'Resolved') or (CrossActive and 'CrossShift') or (WallbangActive and 'Wallbang') or (ManipActive and 'OriginShift') or (ScanActive and 'TargetShift') or nil;

                local Cond = Flags['Conditions'];
                local CondIsEmpty = type(Cond) ~= 'table' or not next(Cond);
                local function CondAllow(Name) return CondIsEmpty or self:Condition(Cond, Name); end;
                local Shootable = (
                    (UV and CondAllow('Visible'))
                    or (UM and CondAllow('Origin Shift'))
                    or (US and CondAllow('Target Shift'))
                    or (UUG and US)
                    or (UCO and UCS and CondAllow('Cross Shift'))
                    or (UW and CondAllow('Wallbang'))
                ) and true or false;
                if (Flags['Ragebot'] and Fallen.RagebotActive ~= false) and Part and Part.Parent and Shootable
                    and ShootReady() and not Fallen.AutoShooting then
                    Fallen.AutoShooting = true;
                    Fallen.LastAutoShot = Tick();
                    task.spawn(function()
                        pcall(Fallen.StartShoot);
                        task.wait();
                        if ShootReady() then pcall(Fallen.StopShoot); end;
                        Fallen.AutoShooting = false;
                    end);
                end;
                if Flags['Autoshoot'] and Fallen.AutoshootActive ~= false and Part and Part.Parent and Shootable
                    and ShootReady() and not Fallen.AutoShooting then
                    Fallen.AutoShooting = true;
                    Fallen.LastAutoShot = Tick();
                    task.spawn(function()
                        pcall(Fallen.StartShoot);
                        task.wait();
                        if ShootReady() then pcall(Fallen.StopShoot); end;
                        Fallen.AutoShooting = false;
                    end);
                end;
            end;
            return;
        end;

        local Cam = Workspace.CurrentCamera or Camera;
        if not Cam then return; end;
        local TargetPosition = Fallen.HitPosition(Part);

        local Smoothness = Clamp(ToNumber(Flags['AimAssistSmoothness']) or 0, 0, 1);
        local SmoothMethod = Flags['AimAssistSmoothMethod'] or 'Linear';
        local Alpha = Smoothness <= 0 and 1 or Clamp(DeltaTime / Max(Smoothness, 0.001), 0.01, 1);
        if Smoothness > 0 then
            if SmoothMethod == 'Exponential' then Alpha = Clamp(1 / (1 + Smoothness * 18), 0.01, 1);
            elseif SmoothMethod == 'EaseInOut' then Alpha = Sin(Alpha * Pi * 0.5);
            elseif SmoothMethod == 'WeightedAverage' then Alpha = Clamp(Alpha * 0.5, 0.01, 1); end;
        end;

        if Flags['AimAssistAimMethod'] ~= 'Mouse' then
            local CamPos = Cam.CFrame.Position;
            local Dir = TargetPosition - CamPos;
            if Dir.Magnitude <= 0 then return; end;

            if Flags['AimAssistHumanizer'] then
                local Scale = Clamp((CamPos - TargetPosition).Magnitude / 150, 0.05, 0.5);
                TargetPosition = TargetPosition + NewVector3(Random(-100, 100) / 100, Random(-100, 100) / 100, Random(-100, 100) / 100) * Scale;
            end;

            local LookCFrame = CFrame.lookAt(CamPos, TargetPosition);
            if Smoothness > 0 then
                Cam.CFrame = Cam.CFrame:Lerp(LookCFrame, Alpha);
            else
                Cam.CFrame = LookCFrame;
            end;
            return;
        end;

        if not MouseMoveRel then return; end;
        local ScreenPosition = Cam:WorldToViewportPoint(TargetPosition);
        if ScreenPosition.Z <= 0 then return; end;
        local MousePosition = GetMouseLocation(UserInputService);
        local Delta = NewVector2(ScreenPosition.X - MousePosition.X, ScreenPosition.Y - MousePosition.Y);
        local Distance = Delta.Magnitude;

        if Flags['AimAssistHumanizer'] and Distance > 0 then
            local Scale = Clamp(Distance / 150, 0.15, 1.5);
            Delta = Delta + NewVector2(Random(-100, 100) / 100, Random(-100, 100) / 100) * Scale;
        end;

        local Move = Delta * Alpha;
        if SmoothMethod == 'WeightedAverage' then
            Move = (Move + self.LastMove) * 0.5;
            self.LastMove = Move;
        end;

        MouseMoveRel(Move.X, Move.Y);
    end);

    Fallen.Legitbot = Legitbot;
    RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function(dt)
        Legitbot.Step(Legitbot, dt);
    end));

    do
        local LockedFling;
        local Random = math.random;
        local function NearestCharacter()
            local Best, BestD = nil, 9e9;
            local MousePos = Cache.UserInputService:GetMouseLocation();
            for _, Player in next, Cache.Players:GetPlayers() do
                if Player ~= Client then
                    local C = Player.Character;
                    local R = C and (C:FindFirstChild('HumanoidRootPart') or C.PrimaryPart);
                    local H = C and C:FindFirstChildOfClass('Humanoid');
                    if R and H and H.Health > 0 then
                        local Screen, OnScreen = Camera:WorldToViewportPoint(R.Position);
                        if OnScreen then
                            local D = (NewVector2(Screen.X, Screen.Y) - MousePos).Magnitude;
                            if D < BestD then BestD = D; Best = C; end;
                        end;
                    end;
                end;
            end;
            return Best;
        end;
        Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
            if not (Flags['Fling'] and Fallen.FlingActive) then
                LockedFling = nil;
                return;
            end;
            local LocalCharacter = Client.Character;
            local LocalHumanoid = LocalCharacter and LocalCharacter:FindFirstChildOfClass('Humanoid');
            local LocalRoot = LocalCharacter and (LocalCharacter:FindFirstChild('HumanoidRootPart') or (LocalHumanoid and LocalHumanoid.RootPart));
            if not LocalRoot or not LocalHumanoid or LocalHumanoid.Health <= 0 then return; end;
            local LockedHumanoid = LockedFling and LockedFling:FindFirstChildOfClass('Humanoid');
            if not LockedFling or not LockedFling.Parent or not LockedHumanoid or LockedHumanoid.Health <= 0 then
                LockedFling = (Fallen.Target and Fallen.Target.Char) or NearestCharacter();
            end;
            local TargetCharacter = LockedFling;
            local TargetRoot = TargetCharacter and (TargetCharacter:FindFirstChild('HumanoidRootPart') or TargetCharacter.PrimaryPart or TargetCharacter:FindFirstChildWhichIsA('BasePart'));
            if TargetRoot and TargetRoot ~= LocalRoot then
                local OldCFrame = LocalRoot.CFrame;
                local OldVelocity = LocalRoot.AssemblyLinearVelocity;
                LocalRoot.CFrame = NewCFrame(TargetRoot.Position) * Angles(
                    Rad(Random(0, 180)),
                    Rad(Random(0, 180)),
                    Rad(Random(0, 180))
                );
                LocalRoot.AssemblyLinearVelocity = NewVector3(16384, 16384, 16384);
                Cache.RunService.RenderStepped:Wait();
                LocalRoot.CFrame = OldCFrame;
                LocalRoot.AssemblyLinearVelocity = OldVelocity;
            end;
        end));
    end;
end;
rconsoleprint("Legitbot loaded\n");
do --// Desync Resolver
    local function ResetPlayer(Player)
        local ResolverState = Fallen.DesyncResolverState;
        if ResolverState then
            if ResolverState.State then ResolverState.State[Player] = nil; end;
            if ResolverState.Resolved then ResolverState.Resolved[Player] = nil; end;
        end;

        local Character = Player and Player.Character;
        if Character and Fallen.DesyncParts and Fallen.DesyncParts[Character] then
            Fallen.DesyncParts[Character]:Destroy();
            Fallen.DesyncParts[Character] = nil;
        end;
        if Character and Fallen.DesyncedPositions then
            Fallen.DesyncedPositions[Character] = nil;
        end;
    end;

    Cache.Players.PlayerRemoving:Connect(ResetPlayer);

    Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
        local ResolverState = Fallen.DesyncResolverState;
        if not ResolverState then return; end;

        ResolverState.State = ResolverState.State or {};
        ResolverState.Resolved = ResolverState.Resolved or {};

        local State = ResolverState.State;
        local Resolved = ResolverState.Resolved;

        if Flags["DesyncResolver"] ~= true then
            for Character, Part in next, Fallen.DesyncParts do
                if Part then Part:Destroy(); end;
                Fallen.DesyncParts[Character] = nil;
            end;
            Fallen.DesyncedPositions = {};
            Clear(State);
            Clear(Resolved);
            return;
        end;

        local Now = Tick();

        for _, Player in next, Cache.Players:GetPlayers() do
            if Player ~= Client then
                local Character = Player.Character;
                local Root = Character and Character:FindFirstChild("HumanoidRootPart");
                if not Root then
                    ResetPlayer(Player);
                else
                    local PlayerState = State[Player];
                    if not PlayerState or PlayerState.Character ~= Character then
                        local Position = Root.Position;
                        State[Player] = {
                            Character = Character;
                            LastRaw = Position;
                            LastGood = Position;
                            LastDesync = nil;
                            SpikeCount = 0;
                            LastSpikeTime = 0;
                            HoldUntil = 0;
                            SpawnTime = Now;
                            IgnoreUntil = Now + 1.2;
                        };
                        Resolved[Player] = Position;
                        Fallen.DesyncedPositions[Character] = nil;
                    else
                        local Raw = Root.Position;
                        local Current = Resolved[Player];

                        if not PlayerState.LastRaw or not PlayerState.LastGood or not Current then
                            PlayerState.LastRaw = Raw;
                            PlayerState.LastGood = Raw;
                            Resolved[Player] = Raw;
                            Root.CFrame = NewCFrame(Raw);
                            Fallen.DesyncedPositions[Character] = Raw;
                        else
                            local Distance = (Raw - PlayerState.LastRaw).Magnitude;

                            if Now < PlayerState.IgnoreUntil or Distance > 60 then
                                PlayerState.LastRaw = Raw;
                                PlayerState.LastGood = Raw;
                                PlayerState.SpikeCount = 0;
                                PlayerState.LastDesync = nil;
                                PlayerState.HoldUntil = 0;
                                Resolved[Player] = Raw;
                                Root.CFrame = NewCFrame(Raw);
                                Fallen.DesyncedPositions[Character] = Raw;
                            else
                                if Distance > 14 then
                                    local ChainDistance = PlayerState.LastDesync and (Raw - PlayerState.LastDesync).Magnitude or Distance;

                                    if ChainDistance > 6 then
                                        if (Now - PlayerState.LastSpikeTime) <= 0.45 then
                                            PlayerState.SpikeCount = PlayerState.SpikeCount + 1;
                                        else
                                            PlayerState.SpikeCount = 1;
                                        end;

                                        PlayerState.LastSpikeTime = Now;
                                        PlayerState.LastDesync = Raw;

                                        if PlayerState.SpikeCount >= 3 then
                                            PlayerState.HoldUntil = Now + 0.9;
                                        end;
                                    end;
                                else
                                    PlayerState.SpikeCount = 0;
                                    PlayerState.LastDesync = nil;
                                    PlayerState.LastGood = Raw;
                                end;

                                PlayerState.LastRaw = Raw;

                                if Now < PlayerState.HoldUntil then
                                    Resolved[Player] = Current:Lerp(PlayerState.LastGood, 0.35);
                                else
                                    Resolved[Player] = Current:Lerp(Raw, 0.35);
                                end;

                                Root.CFrame = NewCFrame(Resolved[Player]);
                                Fallen.DesyncedPositions[Character] = Resolved[Player];
                            end;
                        end;
                    end;
                end;
            end;
        end;
    end));
end;
rconsoleprint("Resolvers loaded\n");

do --// Init
    pcall(function()
        setfflag("AdornShadingAPI", "true");
    end);

    Library:EspPreview({
        Renderers = {
            Players = Esp;
            AI = AI;
        };
    });
    Entities:Load();
    Library:Configs();
    Library:PlayerList();

    Library:KeybindList({ title = "Keybinds" });
    Library:Appearance();
    local LuaPanel = Library:LuaEditor();
    if not LPH_OBFUSCATED then
        local SpotifyPanel = Library:Spotify()
    end

    if not LPH_OBFUSCATED then
        do
            local NhackData = { LuaTab = LuaPanel, Spotify = SpotifyPanel }
            if getgenv then getgenv().Nhack = NhackData end
            if shared then shared.Nhack = NhackData end
            _G.Nhack = NhackData
            Library.LuaApi = Library.LuaApi or {}
            Library.LuaApi.LuaTab = LuaPanel
            Library.LuaApi.Spotify = SpotifyPanel
            Library.LuaApi.Nhack = NhackData
        end
    else
        do
            local NhackData = { LuaTab = LuaPanel };
            if getgenv then getgenv().Nhack = NhackData; end;
            if shared then shared.Nhack = NhackData; end;
            _G.Nhack = NhackData;
            Library.LuaApi = Library.LuaApi or {};
            Library.LuaApi.LuaTab = LuaPanel;
            Library.LuaApi.Nhack = NhackData;
        end;
    end

    if Library.CurrentDock and Library.CurrentDock.RefreshBtns then Library.CurrentDock:RefreshBtns() end;
    Cache.Workspace.ChildRemoved:Connect(function(child)
        local humanoid = child:FindFirstChildOfClass("Humanoid")
        if humanoid then
            Fallen.UpdateHitbox()
        end
    end)

    Cache.RunService.Heartbeat:Connect(LPH_NO_VIRTUALIZE(function()
        if Flags['UndergroundResolver'] or Flags['ThickBullet'] then
            Fallen.UpdateHitbox()
        end
    end))

    do
        local LastTPPos, LastTPChar, LastTPIdle = nil, nil, 0;
        Fallen.TeleportPeekPosition = nil;
        Cache.RunService.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
            local Active = Fallen.TeleportPeekActive or (Flags['TeleportPeekBind'] and type(Flags['TeleportPeekBind']) == 'table' and Flags['TeleportPeekBind'].Toggled);
            if not (Flags['TeleportPeek'] and Active) then
                Fallen.TeleportPeekPosition = nil;
                LastTPPos, LastTPChar, LastTPIdle = nil, nil, 0;
                return;
            end;
            local Target = Fallen.Target;
            local Char = Target and Target.Char;
            local Root = Char and Char:FindFirstChild('HumanoidRootPart');
            if not Root then
                LastTPPos, LastTPChar, LastTPIdle = nil, nil, 0;
                return;
            end;
            local Now = Tick();
            if Char ~= LastTPChar then
                LastTPPos = Root.Position;
                LastTPChar = Char;
                LastTPIdle = Now;
                return;
            end;
            local Dist = (Root.Position - LastTPPos).Magnitude;
            if Dist > 15 then
                Fallen.TeleportPeekPosition = Root.Position;
                LastTPPos = Root.Position;
                LastTPIdle = Now;
            elseif Now - LastTPIdle > 2 then
                Fallen.TeleportPeekPosition = nil;
                LastTPPos = Root.Position;
                LastTPIdle = Now;
            else
                LastTPPos = Root.Position;
            end;
        end));
    end;

    do
        Cache.RunService:BindToRenderStep('tppeek', Enum.RenderPriority.Camera.Value + 100, LPH_NO_VIRTUALIZE(function()
            if not (Flags['TeleportPeek'] and (Fallen.TeleportPeekActive or (Flags['TeleportPeekBind'] and type(Flags['TeleportPeekBind']) == 'table' and Flags['TeleportPeekBind'].Toggled))) then return; end;
            local Pos = Fallen.TeleportPeekPosition;
            if not Pos then return; end;
            local Cam = Cache.Workspace.CurrentCamera or Camera;
            if not Cam then return; end;
            local Dist = ToNumber(Flags['TeleportPeekDistance']) or 3;
            local Direction = (Pos - Cam.CFrame.Position).Unit;
            local PeekPos = Pos - Direction * Dist;
            local TargetCF = NewCFrame(PeekPos, Pos);
            Cam.CFrame = Cam.CFrame:Lerp(TargetCF, 0.15);
        end));
    end;

    Library:Watermark({ segments = { "Coincide V3", Client.Name, "0 fps" } }); --// ill make this based off multibox selections later
    task.spawn(function()
        local acc, frames = 0, 0;
        while true do
            local Watermark = Library.CurrentWatermark;
            if not Watermark or not Watermark.Gui or not Watermark.Gui.Parent then
                break;
            end;
            local dt = Cache.RunService.RenderStepped:Wait();
            acc = acc + dt; frames = frames + 1;
            if acc >= 0.25 then
                Watermark:SetSegment(3, tostring(Floor(frames / acc + 0.5)) .. " fps"); -- might copy templehax segments for watermark
                acc = 0; frames = 0;
            end;
        end;
    end);

    do
        local DockPanels = {
            'CurrentEspPreview',
            'CurrentPlayerList', 'CurrentSpotify', 'CurrentAppearance', 'CurrentLuaEditor',
            'CurrentActivity', 'CurrentMapPanel', 'CurrentQuestPanel', 'CurrentBuildPanel',
            'CurrentDebuggerPanel',
        };
        for _, Key in next, DockPanels do
            local Panel = Library[Key];
            if type(Panel) == 'table' and Panel.Gui then
                Library:ApplyWidgetState(Panel, { Visible = false });
                Library:SaveWidgetState(Panel);
            end;
        end;
        if Library.SetNotifAnchorVisible then Library:SetNotifAnchorVisible(false); end;
        if Library.FixDim then Library:FixDim(); end;
        if Library.CurrentDock and Library.CurrentDock.RefreshBtns then Library.CurrentDock:RefreshBtns(); end;
    end;
end;
-- rconsoleprint("Cheat has finished loading. Your sub runs out in " .. LRM_SecondsLeft / 86400 .. " days");
