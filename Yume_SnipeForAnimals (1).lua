local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Hub = {
    Genv = (getgenv and getgenv()) or _G,
    Registry = {},
    Cleaned = false,
}

if Hub.Genv.YumeHubUnload then
    pcall(Hub.Genv.YumeHubUnload)
end

local LocalPlayer = Players.LocalPlayer
local WindUI

local GameName = "Snipe For Animals"
local YumeIcon = 118647313672422
local CommunityIcon = 135092808329782
local DiscordInvite = "https://discord.gg/qG8sfqGkwK"

local Theme = {
    WindowColor = ColorSequence.new(Color3.fromRGB(8, 8, 8), Color3.fromRGB(0, 0, 0)),
    ShadowColor = Color3.fromRGB(0, 0, 0),
    SurfaceStroke = Color3.fromRGB(120, 15, 15),
    CornerRoundness = UDim.new(0, 8),
    ElementCornerRadius = UDim.new(0, 6),
    ContentColor = Color3.fromRGB(230, 230, 230),
    TitlingColor = Color3.fromRGB(255, 255, 255),
    ActionColor = Color3.fromRGB(255, 255, 255),
    ElementTextHoverColor = Color3.fromRGB(255, 255, 255),
    TabColor = Color3.fromRGB(255, 255, 255),
    TabBackground = ColorSequence.new(Color3.fromRGB(22, 22, 22), Color3.fromRGB(8, 8, 8)),
    TabStroke = ColorSequence.new(Color3.fromRGB(230, 30, 30), Color3.fromRGB(110, 10, 10)),
    ElementGradient = ColorSequence.new(Color3.fromRGB(18, 18, 18), Color3.fromRGB(10, 10, 10)),
    ElementStroke = Color3.fromRGB(60, 60, 60),
    ElementStrokeHover = Color3.fromRGB(230, 40, 40),
    StatBackground = Color3.fromRGB(30, 6, 6),
    AccentColor = Color3.fromRGB(220, 20, 60),
    AccentStroke = Color3.fromRGB(255, 70, 100),
    SliderBackground = Color3.fromRGB(35, 35, 35),
    SliderProgress = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(210, 210, 210)),
    SliderHandle = Color3.fromRGB(255, 255, 255),
    SliderStroke = Color3.fromRGB(60, 60, 60),
    ToggleTrack = Color3.fromRGB(30, 30, 30),
    ToggleKnobOff = Color3.fromRGB(220, 220, 220),
    DropdownHighlight = Color3.fromRGB(180, 25, 25),
    FieldBackground = Color3.fromRGB(14, 14, 14),
    FieldGlow = Color3.fromRGB(120, 20, 20),
    PlaceholderColor = Color3.fromRGB(150, 150, 150),
    NeutralButton = Color3.fromRGB(26, 26, 26),
    NeutralButtonHover = Color3.fromRGB(45, 45, 45),
    NeutralButtonStroke = Color3.fromRGB(80, 15, 15),
    ErrorColor = Color3.fromRGB(230, 40, 40),
    ErrorStrokeColor = Color3.fromRGB(255, 90, 90),
}

local Themes = {Default = Theme}
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

local Window = Rayfield:CreateWindow({
    name = "Yume Hub",
    subtitle = "by MichelLyJow",
    icon = YumeIcon,
    showName = "Yume Hub",
    showIcon = YumeIcon,
    sidebarLayout = true,
    profile = GameName,
    theme = Theme,
})

if getgenv then
    getgenv().YumeHubUI = Window
end

WindUI = {
    Notify = function(_, Opts)
        return Window:Notify({
            Title = Opts.Title,
            content = Opts.Content,
            duration = Opts.Duration,
            icon = Opts.Icon or YumeIcon,
        })
    end,
    GetThemes = function() return Themes end,
    SetTheme = function(_, Name) Window:ChangeTheme(Themes[Name] or Theme) end,
}

function Window.ToggleTransparency(Self, Value)
    if Self.SetTransparency then Self:SetTransparency(Value) end
end

function Window.SetToggleKey(Self, Key)
    if Self.settings then Self.settings.toggleKeybind = Key end
end

Window:SetToggleKey(Enum.KeyCode.RightShift)

function Window.Destroy(Self)
    if type(Self.Unload) == "function" then Self:Unload() end
end

Hub.rawNotify = WindUI.Notify

function Hub.register(Key, Element, Default)
    if Element ~= nil then
        table.insert(Hub.Registry, {Key = Key, Element = Element, Default = Default})
    end
end

local function AdaptElement(Tab, Method, Config)
    local Properties = {
        name = Config.Title,
        description = Config.Desc,
        icon = Config.Icon,
        callback = Config.Callback,
    }
    if Method == "CreateText" then
        Properties.text = Config.Text or Config.Desc or ""
    elseif Method == "CreateToggle" then
        Properties.value = Config.Value == true
    elseif Method == "CreateSlider" then
        local Val = Config.Value or {}
        Properties.range = {Val.Min or 0, Val.Max or 100}
        Properties.increment = Config.Step or 1
        Properties.value = Val.Default
    elseif Method == "CreateDropdown" then
        Properties.options = Config.Values or {}
        Properties.value = Config.Value
    elseif Method == "CreateInput" then
        Properties.placeholder = Config.Placeholder or ""
        Properties.value = Config.Value or ""
    end
    return Tab[Method](Tab, Properties)
end

local function WrapTab(Tab)
    local Methods = {
        Paragraph = "CreateText",
        Section = "CreateSection",
        Toggle = "CreateToggle",
        Slider = "CreateSlider",
        Dropdown = "CreateDropdown",
        Button = "CreateButton",
        Input = "CreateInput",
    }
    for Name, Method in pairs(Methods) do
        Tab[Name] = function(Self, Config)
            return AdaptElement(Self, Method, Config or {})
        end
    end
    Tab.Divider = function(Self)
        if type(Self.CreateDivider) == "function" then return Self:CreateDivider() end
    end
    return Tab
end

Hub.rawTab = function(Self, Config)
    local Tab = Self:CreateTab({
        name = Config.Title,
        icon = Config.Icon,
    })
    return WrapTab(Tab)
end

Window.Tab = function(Self, Cfg) return Hub.rawTab(Self, Cfg) end

local CommunityTab = Window:Tab({
    Title = "Community",
    Icon = CommunityIcon,
})

CommunityTab:Paragraph({
    Title = "Yume Community Here:",
    Text = DiscordInvite,
})

CommunityTab:Button({
    Title = "Copy Discord",
    Callback = function()
        local copied = false
        pcall(function()
            if setclipboard then
                setclipboard(DiscordInvite)
                copied = true
            elseif toclipboard then
                toclipboard(DiscordInvite)
                copied = true
            end
        end)

        if copied then
            WindUI:Notify({
                Title = "Yume Hub",
                Content = "Discord invite copied to clipboard!",
                Duration = 3,
            })
        else
            WindUI:Notify({
                Title = "Yume Hub",
                Content = "Clipboard is not supported on this executor.",
                Duration = 3,
            })
        end
    end,
})

CommunityTab:Paragraph({
    Title = "Thanks for using Yume Hub!",
    Text = "",
})


-- Isi dengan raw URL script Yume ini supaya Auto Execute (queue_on_teleport) aktif.
local YUME_LOADER_URL = ""


-- ===== Yume UI adapter: feature code memakai UI library Yume (Rayfield) =====
local Library = {
    Flags = {},
    SetFlags = {},
    Tabs = {},
}

function Library.Thread(_, Fn)
    return task.spawn(Fn)
end

function Library.Notification(_, Opts)
    pcall(function()
        Window:Notify({
            Title = Opts.Name or "Yume Hub",
            content = tostring(Opts.Description or ""),
            duration = Opts.Duration or 3,
            icon = YumeIcon,
        })
    end)
end

local function SetElement(Element, Value)
    if Element == nil then return end
    for _, Name in ipairs({"Set", "SetValue", "Update", "SetState"}) do
        if type(Element[Name]) == "function" then
            if pcall(Element[Name], Element, Value) then return end
        end
    end
end

local SectionMethods = {}
SectionMethods.__index = SectionMethods

function SectionMethods:Add(Item)
    table.insert(self.Items, Item)
end

function SectionMethods:Toggle(Cfg)
    local Flags = Library.Flags
    Flags[Cfg.Flag] = Cfg.Default == true
    local Item = {Kind = "Toggle", Cfg = Cfg}
    Library.SetFlags[Cfg.Flag] = function(Value)
        Flags[Cfg.Flag] = Value == true
        SetElement(Item.Element, Flags[Cfg.Flag])
    end
    self:Add(Item)
end

function SectionMethods:Slider(Cfg)
    local Flags = Library.Flags
    Flags[Cfg.Flag] = Cfg.Default or Cfg.Min
    local Item = {Kind = "Slider", Cfg = Cfg}
    Library.SetFlags[Cfg.Flag] = function(Value)
        if type(Value) ~= "number" then return end
        Flags[Cfg.Flag] = Value
        SetElement(Item.Element, Value)
    end
    self:Add(Item)
end

function SectionMethods:Dropdown(Cfg)
    local Flags = Library.Flags
    if Cfg.Multi then
        Flags[Cfg.Flag] = {}
        local Item = {Kind = "Multi", Cfg = Cfg, Elements = {}}
        Library.SetFlags[Cfg.Flag] = function(Value)
            if type(Value) ~= "table" then return end
            local Picked = {}
            for _, Name in ipairs(Value) do Picked[Name] = true end
            local List = {}
            for _, Name in ipairs(Cfg.Options) do
                if Picked[Name] then table.insert(List, Name) end
                SetElement(Item.Elements[Name], Picked[Name] == true)
            end
            Flags[Cfg.Flag] = List
        end
        self:Add(Item)
    else
        Flags[Cfg.Flag] = Cfg.Default or (Cfg.Options and Cfg.Options[1])
        local Item = {Kind = "Dropdown", Cfg = Cfg}
        Library.SetFlags[Cfg.Flag] = function(Value)
            if type(Value) ~= "string" then return end
            Flags[Cfg.Flag] = Value
            SetElement(Item.Element, Value)
        end
        self:Add(Item)
    end
end

function SectionMethods:Button(Cfg)
    self:Add({Kind = "Button", Cfg = Cfg})
end

local TabMethods = {}
TabMethods.__index = TabMethods

function TabMethods:Section(Cfg)
    local Section = setmetatable({Name = Cfg.Name, Items = {}}, SectionMethods)
    table.insert(self.Sections, Section)
    return Section
end

local UI = {}

function UI:Tab(Cfg)
    local Raw
    local Ok = pcall(function()
        Raw = Window:CreateTab({name = Cfg.Name, icon = Cfg.Icon})
    end)
    if not Ok or not Raw then
        Raw = Window:CreateTab({name = Cfg.Name})
    end
    local Tab = setmetatable({Raw = Raw, Sections = {}}, TabMethods)
    table.insert(Library.Tabs, Tab)
    return Tab
end

function Library.Window()
    return UI
end

-- Rayfield menaruh elemen berurutan, jadi semua section dirender sekali di akhir
-- supaya urutan Left/Right dari script tidak tercampur.
function Library:Build()
    local Flags = self.Flags
    for _, Tab in ipairs(self.Tabs) do
        local Raw = Tab.Raw
        for _, Section in ipairs(Tab.Sections) do
            pcall(function() Raw:CreateSection({name = Section.Name}) end)
            for _, Item in ipairs(Section.Items) do
                local Cfg = Item.Cfg
                local Ok, Err = pcall(function()
                    if Item.Kind == "Toggle" then
                        Item.Element = Raw:CreateToggle({
                            name = Cfg.Name,
                            value = Flags[Cfg.Flag],
                            callback = function(V) Flags[Cfg.Flag] = V == true end,
                        })
                    elseif Item.Kind == "Slider" then
                        local Title = Cfg.Suffix and (Cfg.Name .. " (" .. Cfg.Suffix .. ")") or Cfg.Name
                        Item.Element = Raw:CreateSlider({
                            name = Title,
                            range = {Cfg.Min or 0, Cfg.Max or 100},
                            increment = Cfg.Float or 1,
                            value = Flags[Cfg.Flag],
                            callback = function(V)
                                if type(V) == "number" then Flags[Cfg.Flag] = V end
                            end,
                        })
                    elseif Item.Kind == "Dropdown" then
                        Item.Element = Raw:CreateDropdown({
                            name = Cfg.Name,
                            options = Cfg.Options or {},
                            value = Flags[Cfg.Flag],
                            callback = function(V)
                                if type(V) == "table" then V = V[1] end
                                if type(V) == "string" then Flags[Cfg.Flag] = V end
                            end,
                        })
                    elseif Item.Kind == "Multi" then
                        pcall(function()
                            Raw:CreateText({name = Cfg.Name, text = "Pilih tier (kosong = semua tier)"})
                        end)
                        for _, Option in ipairs(Cfg.Options or {}) do
                            Item.Elements[Option] = Raw:CreateToggle({
                                name = Cfg.Name .. ": " .. Option,
                                value = false,
                                callback = function(V)
                                    local Picked = {}
                                    for _, Name in ipairs(Flags[Cfg.Flag]) do Picked[Name] = true end
                                    Picked[Option] = V == true or nil
                                    local List = {}
                                    for _, Name in ipairs(Cfg.Options) do
                                        if Picked[Name] then table.insert(List, Name) end
                                    end
                                    Flags[Cfg.Flag] = List
                                end,
                            })
                        end
                    elseif Item.Kind == "Button" then
                        Raw:CreateButton({name = Cfg.Name, callback = Cfg.Callback})
                    end
                end)
                if not Ok then
                    warn("[Yume Hub] UI element failed: " .. tostring(Cfg.Name) .. " | " .. tostring(Err))
                end
            end
        end
    end
end

local Env = Hub.Genv
local Run = { Connections = {}, Loops = {}, Seen = {}, Pins = {}, Alive = true }
do
	local old = Env.YumeSFA
	if type(old) == "table" and type(old.Stop) == "function" then
		pcall(old.Stop)
	end
	Env.YumeSFA = Run
	Env.YumeSFABoot = os.clock()
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
while not (LocalPlayer and game:IsLoaded()) do
	task.wait()
	LocalPlayer = Players.LocalPlayer
end

local Flags = Library.Flags
local SetFlags = Library.SetFlags
local LOADER = YUME_LOADER_URL ~= "" and ('local e = getgenv and getgenv() or {} local t0 = os.clock() for i = 1, 12 do if (e.YumeSFABoot or -1) >= t0 then break end pcall(function() loadstring(game:HttpGet("' .. YUME_LOADER_URL .. '"))() end) for _ = 1, 30 do if (e.YumeSFABoot or -1) >= t0 then break end task.wait(1) end end') or nil
local SETTINGS = "yume/SnipeForAnimals.json"


local U = {}
local Shared = {}
local Snipe = {}
local Farm = {}
local Shop = {}
local Quest = {}
local Hop = {}
local Misc = {}
local Game = {}
local Event

local Remotes = ReplicatedStorage:WaitForChild("Remotes", 30)

do
	local cache = {}
	function Shared.get(name)
		if cache[name] ~= nil then
			return cache[name] or nil
		end
		local folder = ReplicatedStorage:FindFirstChild("Shared")
		local node = folder and folder:FindFirstChild(name)
		if not node then
			return nil
		end
		local ok, mod = pcall(require, node)
		if ok and mod ~= nil then
			cache[name] = mod
			return mod
		end
		return nil
	end
end

local Herd = Shared.get("Herd")
local ScopeReach = Shared.get("ScopeReach")
local Eggs = Shared.get("Eggs")
local GunShop = Shared.get("GunShop")
local AfkStation = Shared.get("AfkStation")
local FarmMod = Shared.get("Farm")
local LuckySnipe = Shared.get("LuckySnipe")
local Clock = Shared.get("Clock")
local Tutorial = Shared.get("Tutorial")
local GunVisuals = Shared.get("GunVisuals")

do
	function U.remote(name)
		if not Remotes then
			return nil
		end
		return Remotes:FindFirstChild(name)
	end

	function U.fire(name, ...)
		local remote = U.remote(name)
		if remote then
			return pcall(remote.FireServer, remote, ...)
		end
		return false
	end

	function U.invoke(name, ...)
		local remote = U.remote(name)
		if remote then
			return pcall(remote.InvokeServer, remote, ...)
		end
		return false
	end

	function U.notify(text)
		pcall(function()
			Library:Notification({
				Name = "Yume Hub",
				Description = tostring(text),
				Duration = 4
			})
		end)
	end

	function U.now()
		if Clock and Clock.now then
			local ok, value = pcall(Clock.now)
			if ok and type(value) == "number" then
				return value
			end
		end
		return Workspace:GetServerTimeNow()
	end

	function U.attr(name)
		return LocalPlayer:GetAttribute(name)
	end

	function U.humanoid()
		local character = LocalPlayer.Character
		return character and character:FindFirstChildOfClass("Humanoid")
	end

	function U.root()
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
			return root, humanoid
		end
		return nil
	end

	function U.place(cframe)
		local character = LocalPlayer.Character
		if not character then
			return false
		end
		local ok = pcall(function()
			character:PivotTo(cframe)
			local root = character:FindFirstChild("HumanoidRootPart")
			if root then
				root.AssemblyLinearVelocity = Vector3.zero
			end
		end)
		return ok
	end

	function U.standOn(cframe)
		local root, humanoid = U.root()
		if not root then
			return false
		end
		local lift = humanoid.HipHeight + root.Size.Y / 2
		return U.place(cframe + Vector3.new(0, lift, 0))
	end

	function U.seen(key, ttl)
		local at = Run.Seen[key]
		return at ~= nil and os.clock() - at < (ttl or 60)
	end

	function U.mark(key)
		Run.Seen[key] = os.clock()
	end

	function Run.Stop()
		Run.Alive = false
		if Game.exit then
			pcall(Game.exit)
		end
		table.clear(Run.Pins)
		for connection in Run.Muted or {} do
			pcall(connection.Enable, connection)
		end
		for _, connection in Run.Connections do
			pcall(function()
				connection:Disconnect()
			end)
		end
		table.clear(Run.Connections)
	end

	local function step(rec)
		local thread = coroutine.running()
		local finished, waiting, ok, back, timer = false, false, nil, nil, nil
		local worker
		worker = task.spawn(function()
			local a, b = pcall(rec.fn)
			if not finished then
				finished, ok, back = true, a, b
				if timer then
					task.cancel(timer)
				end
				if waiting then
					task.spawn(thread)
				end
			end
		end)
		if not finished then
			waiting = true
			timer = task.delay(rec.limit, function()
				if not finished then
					finished, ok, back = true, false, "hung"
					task.cancel(worker)
					task.spawn(thread)
				end
			end)
			coroutine.yield()
		end
		return ok, back
	end

	function U.loop(fn, limit)
		local rec = { fn = fn, limit = limit or 30, beat = os.clock() }
		table.insert(Run.Loops, rec)
		Library:Thread(function()
			local streak = 0
			while Run.Alive do
				local ok, back = step(rec)
				rec.beat = os.clock()
				if not ok then
					streak += 1
					warn("[Yume Hub] " .. tostring(back))
					back = math.min(1 + streak, 8)
				else
					streak = 0
				end
				task.wait(math.max(tonumber(back) or 1, 0.03))
			end
		end)
		return rec
	end
end

do
	local function info(fn, what)
		local ok, value = pcall(debug.info, fn, what)
		return ok and value or nil
	end

	local function getup(fn)
		local get = (debug and debug.getupvalues) or getupvalues
		if type(get) ~= "function" or type(fn) ~= "function" then
			return nil
		end
		local ok, list = pcall(get, fn)
		return ok and type(list) == "table" and list or nil
	end

	local function shotTable(value)
		if type(value) ~= "table" or getmetatable(value) ~= nil then
			return false
		end
		for _, entry in value do
			if type(entry) ~= "table" or entry.model == nil then
				return false
			end
		end
		return true
	end

	local function fromHunt(fn)
		local source = info(fn, "s")
		return type(source) == "string" and string.find(source, "Hunt$") ~= nil
	end

	function Game.client(name)
		local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local client = scripts and scripts:FindFirstChild("Client")
		local node = client and client:FindFirstChild(name)
		if node and node:IsA("ModuleScript") then
			local ok, mod = pcall(require, node)
			if ok and type(mod) == "table" then
				return mod
			end
		end
		return nil
	end

	function Game.resolve()
		Game.Scope = Game.Scope or Game.client("Scope")
		Game.Cut = Game.Cut or Game.client("ShotCutscene")
		Game.Fade = Game.Fade or Game.client("ScreenFade")
		if Game.shots or type(getgc) ~= "function" then
			return
		end
		local ok, list = pcall(getgc)
		if not ok or type(list) ~= "table" then
			return
		end
		local fire
		for _, fn in list do
			if type(fn) == "function" then
				local name = info(fn, "n")
				if name == "fire" and fromHunt(fn) then
					fire = fn
				elseif name == "flash" and fromHunt(fn) then
					Game.flash = fn
				end
			end
		end
		local ups = fire and getup(fire)
		if not ups then
			return
		end
		local shots = {}
		for _, value in ups do
			if shotTable(value) then
				table.insert(shots, value)
			elseif type(value) == "table" and type(rawget(value, "preloadMeshes")) == "function" then
				Game.creatures = value
			elseif type(value) == "table" and type(rawget(value, "isActive")) == "function" and type(rawget(value, "enter")) == "function" then
				Game.Scope = value
			elseif type(value) == "table" and type(rawget(value, "isPlaying")) == "function" and type(rawget(value, "cancel")) == "function" then
				Game.Cut = value
			elseif type(value) == "function" and info(value, "n") == "flash" then
				Game.flash = Game.flash or value
			end
		end
		local kill = U.remote("HerdKill")
		if #shots > 1 and kill and type(getconnections) == "function" then
			local okList, connections = pcall(getconnections, kill.OnClientEvent)
			for _, connection in okList and connections or {} do
				local handler = connection.Function
				for _, value in handler and fromHunt(handler) and getup(handler) or {} do
					if table.find(shots, value) then
						shots = { value }
						break
					end
				end
			end
		end
		if #shots == 1 then
			Game.shots = shots[1]
		end
	end

	function Game.active()
		if not Game.Scope then
			return false
		end
		local ok, value = pcall(Game.Scope.isActive)
		return ok and value == true
	end

	function Game.playing()
		if not Game.Cut then
			return false
		end
		local ok, value = pcall(Game.Cut.isPlaying)
		return ok and value == true
	end

	function Game.busy()
		if Game.playing() then
			return true
		end
		if Game.Fade and Game.Fade.isBlack then
			local ok, value = pcall(Game.Fade.isBlack)
			return ok and value == true
		end
		return false
	end

	function Game.state()
		local ups = Game.Scope and getup(Game.Scope.isActive)
		local state = ups and ups[1]
		return type(state) == "table" and state or nil
	end

	function Game.aim(pos)
		local state = Game.state()
		local head = state and state.head
		if not (head and head.Parent) then
			return
		end
		local dir = pos - head.Position
		if dir.Magnitude < 0.01 then
			return
		end
		dir = dir.Unit
		state.yaw = math.atan2(-dir.X, -dir.Z)
		state.pitch = math.asin(math.clamp(dir.Y, -1, 1))
	end

	function Game.enter()
		if not Game.Scope or Game.active() then
			return Game.active()
		end
		local _, facing = Snipe.line()
		facing = facing or Vector3.new(0, 0, 1)
		local zone = GunVisuals and GunVisuals.Scope and GunVisuals.Scope.Zone
		local ok, entered = pcall(Game.Scope.enter, {
			yaw = math.atan2(-facing.X, -facing.Z),
			pitch = math.rad(zone and zone.PitchDegrees or 0),
			introDelay = 0
		})
		return ok and entered == true
	end

	function Game.exit()
		if Game.active() then
			pcall(Game.Scope.exit)
		end
	end

	function Game.watch()
		local on = Flags.AutoSnipe == true
		local anims = Flags.ShotAnims ~= false
		if Game.wasOn and not on then
			Game.exit()
		elseif on and not anims and Game.active() then
			Game.exit()
		end
		Game.wasOn = on
		if Game.playing() then
			Game.playSince = Game.playSince or os.clock()
			if os.clock() - Game.playSince > 30 and Game.Cut then
				pcall(Game.Cut.cancel)
				if Game.Fade then
					pcall(Game.Fade.clear, 0.25)
				end
				Game.playSince = nil
			end
		else
			Game.playSince = nil
		end
		if not Game.shots and not U.seen("resolve", 15) then
			U.mark("resolve")
			Game.resolve()
		end
		return 0.3
	end
end

do
	Snipe.entries = {}
	Snipe.bad = {}
	Snipe.waitUntil = 0
	Snipe.stages = {}
	Snipe.listedAt = {}
	Snipe.caught = 0

	function Snipe.line()
		if not ScopeReach then
			return nil
		end
		local ok, lines = pcall(ScopeReach.lines)
		if not ok or type(lines) ~= "table" or not lines[1] then
			return nil
		end
		local okLine, pos, facing = pcall(ScopeReach.lineOf, lines[1])
		if not okLine or not pos then
			return nil
		end
		return pos, facing
	end

	function Snipe.free()
		if U.attr("AfkTraining") and not U.seen("leave", 2) then
			U.mark("leave")
			U.fire("AfkLeave")
		end
	end

	function Snipe.onLine()
		local pos = Snipe.line()
		local root, humanoid = U.root()
		if not pos then
			return true
		end
		if not root then
			return false
		end
		local lift = humanoid.HipHeight + root.Size.Y / 2
		return (root.Position - (pos + Vector3.new(0, lift, 0))).Magnitude <= 3
	end

	function Snipe.pin()
		if not (Flags.AutoSnipe and Flags.PinLine ~= false) then
			Snipe.lineSince = nil
			return 0.5
		end
		if Game.active() or Game.busy() or U.attr("AfkTraining") then
			return 0.25
		end
		local pos, facing = Snipe.line()
		local root, humanoid = U.root()
		if not (pos and root) then
			return 0.5
		end
		local lift = humanoid.HipHeight + root.Size.Y / 2
		local goal = CFrame.lookAt(pos, pos + facing) + Vector3.new(0, lift, 0)
		if (root.Position - goal.Position).Magnitude > 3 then
			U.place(goal)
			Snipe.lineSince = os.clock()
		elseif not Snipe.lineSince then
			Snipe.lineSince = os.clock()
		end
		return 0.25
	end

	function Snipe.canHit(z)
		if not ScopeReach then
			return true
		end
		local ok, result = pcall(ScopeReach.canShoot, LocalPlayer, z)
		return not ok or result ~= false
	end

	function Snipe.cap()
		return Herd and Herd.MaxStagesDrawn or 6
	end

	function Snipe.watchStages()
		local stages = {}
		local folder = Workspace:FindFirstChild("Stages")
		local zoom = U.attr("ScopeZoom")
		if type(zoom) ~= "number" then
			zoom = 1
		end
		local edge
		if ScopeReach then
			local ok, value = pcall(ScopeReach.edge, zoom)
			edge = ok and type(value) == "number" and value or nil
		end
		local near = Snipe.line()
		near = near and near.Z or 0
		if folder and edge then
			local found = {}
			for _, child in folder:GetChildren() do
				local number = tonumber(string.match(child.Name, "^Stage(%d+)$"))
				local a, b = child:GetAttribute("StartZ"), child:GetAttribute("EndZ")
				if number and type(a) == "number" and type(b) == "number" and child:GetAttribute("Fogged") ~= true then
					if math.min(a, b) < edge and math.max(a, b) > near then
						table.insert(found, number)
					end
				end
			end
			table.sort(found, function(x, y)
				return x > y
			end)
			for i = 1, math.min(#found, Snipe.cap()) do
				table.insert(stages, found[i])
			end
		end
		if #stages == 0 then
			table.insert(stages, 1)
		end
		return stages
	end

	function Snipe.merge(base)
		local merged = {}
		for _, stage in Snipe.stages do
			if #merged < Snipe.cap() and not table.find(merged, stage) then
				table.insert(merged, stage)
			end
		end
		for _, stage in base or {} do
			if #merged < Snipe.cap() and not table.find(merged, stage) then
				table.insert(merged, stage)
			end
		end
		return merged
	end

	function Snipe.pose(entry)
		if Herd and Herd.pose then
			local ok, cframe = pcall(Herd.pose, entry, U.now())
			if ok then
				return cframe and cframe.Position or nil
			end
		end
		if typeof(entry.Z) == "number" then
			return Vector3.new(0, entry.Y or 0, entry.Z)
		end
		return nil
	end

	function Snipe.add(entry)
		if type(entry) == "table" and entry.Id ~= nil and type(entry.Name) == "string" then
			Snipe.entries[entry.Id] = entry
		end
	end

	function Snipe.refresh()
		local stages = Snipe.watchStages()
		local key = table.concat(stages, ",")
		if key ~= Snipe.stageKey or not U.seen("watch", 8) then
			Snipe.stageKey = key
			Snipe.stages = stages
			U.mark("watch")
			U.fire("HerdWatch", Snipe.merge(Snipe.gameStages))
		end
		for _, stage in stages do
			if os.clock() - (Snipe.listedAt[stage] or 0) > 2 then
				Snipe.listedAt[stage] = os.clock()
				local ok, list = U.invoke("HerdList", stage)
				if ok and type(list) == "table" then
					for _, entry in list do
						Snipe.add(entry)
					end
				end
			end
		end
	end

	function Snipe.wantTier(name)
		local list = Flags.Tiers
		if type(list) ~= "table" or #list == 0 then
			return true
		end
		local tier = Eggs and Eggs.tierOf(name) or "Common"
		return table.find(list, tier) ~= nil
	end

	function Snipe.score(name)
		local odds = 0
		if Herd and Herd.catchOdds then
			local ok, value = pcall(Herd.catchOdds, name)
			odds = ok and tonumber(value) or 0
		end
		local cash = 0
		if Eggs and Eggs.petCash then
			local ok, value = pcall(Eggs.petCash, name)
			cash = ok and tonumber(value) or 0
		end
		return odds * 1e20 + cash
	end

	function Snipe.tutorialOk(name, stage)
		if not Tutorial then
			return true
		end
		if U.attr(Tutorial.Attribute) ~= Tutorial.Step.Shoot then
			return true
		end
		local ok, allowed = pcall(Tutorial.firstAnimals, stage or 1)
		return not ok or type(allowed) ~= "table" or allowed[name] == true
	end

	function Snipe.targets(needModel)
		local out, ids = {}, {}
		local now = os.clock()
		local views = {}
		local view = Workspace:FindFirstChild("HerdView")
		for _, model in view and view:GetChildren() or {} do
			local id = model:IsA("Model") and model:GetAttribute("HerdId")
			if id ~= nil then
				views[id] = model
			end
		end
		local function consider(id, name, pos, stage, model)
			if needModel and not model then
				return
			end
			if ids[id] or not pos or not Snipe.tutorialOk(name, stage) then
				return
			end
			if (Snipe.bad[id] or 0) > now then
				return
			end
			if Eggs and not Eggs.isAnimal(name) then
				return
			end
			if not Snipe.canHit(pos.Z) or not Snipe.wantTier(name) then
				return
			end
			ids[id] = true
			table.insert(out, { id = id, name = name, pos = pos, model = model, score = Snipe.score(name) })
		end
		for id, entry in Snipe.entries do
			local pos = Snipe.pose(entry)
			if not pos then
				Snipe.entries[id] = nil
			else
				consider(id, entry.Name, pos, entry.Stage, views[id])
			end
		end
		for id, model in views do
			consider(id, model.Name, model:GetPivot().Position, nil, model)
		end
		if Flags.Rarest ~= false then
			table.sort(out, function(a, b)
				return a.score > b.score
			end)
		else
			table.sort(out, function(a, b)
				return a.pos.Z < b.pos.Z
			end)
		end
		return out
	end

	function Snipe.ready()
		if not U.root() then
			return false
		end
		Snipe.free()
		if U.attr("HeldPet") ~= nil or U.attr("HeldEgg") ~= nil then
			if not U.seen("hold", 2) then
				U.mark("hold")
				U.fire("EggAction", "Hold", nil)
			end
		end
		if GunShop and not GunShop.toolOf(LocalPlayer) and not U.seen("gun", 5) then
			U.mark("gun")
			U.fire("GunMissing")
		end
		if Flags.MaxRange ~= false and U.attr("ScopeUse") ~= 1 and not U.seen("use", 3) then
			U.mark("use")
			U.fire("ScopeUse", 1)
		end
		if Flags.LuckySnipe ~= nil and LuckySnipe and not U.seen("lucky", 3) then
			local on = LuckySnipe.isOn(LocalPlayer)
			if (LuckySnipe.owned(LocalPlayer) or 0) > 0 and on ~= (Flags.LuckySnipe == true) then
				U.mark("lucky")
				U.fire("LuckySnipeSwitch", Flags.LuckySnipe == true)
			end
		end
		return true
	end

	function Snipe.tick()
		if not Flags.AutoSnipe then
			return 0.5
		end
		if not Snipe.ready() then
			return 0.5
		end
		Snipe.refresh()
		if os.clock() < Snipe.waitUntil then
			return math.max(Snipe.waitUntil - os.clock(), 0.05)
		end
		local delay = math.max(tonumber(Flags.ShotDelay) or 0.35, (Herd and Herd.ShotCooldown or 0.3) + 0.05)
		if Flags.ShotAnims ~= false and Game.Scope then
			return Snipe.scoped(delay)
		end
		if not Snipe.onLine() then
			return 0.2
		end
		local target = Snipe.targets()[1]
		if not target then
			return 0.3
		end
		Snipe.last = target.id
		U.fire("ShotFx", target.pos)
		U.fire("HerdShoot", target.id)
		return delay
	end

	function Snipe.hitOf(model)
		local box = model:FindFirstChild("Hitbox")
		if box and box:IsA("BasePart") then
			return box.Position
		end
		return model:GetPivot().Position
	end

	function Snipe.scoped(delay)
		if Game.busy() then
			return 0.3
		end
		local onLine = Snipe.onLine()
		if not onLine then
			Snipe.lineSince = nil
			if Game.active() then
				Game.exit()
			end
			return 0.3
		end
		if not Game.active() then
			Snipe.lineSince = Snipe.lineSince or os.clock()
			if os.clock() - Snipe.lineSince > 2.5 and not U.seen("enter", 3) then
				U.mark("enter")
				Game.enter()
			end
			return 0.3
		end
		local target = Snipe.targets(true)[1]
		if not target then
			return 0.3
		end
		Game.aim(target.pos)
		task.wait(0.12)
		local model = target.model
		if not (model.Parent and Game.active()) or Game.playing() then
			return 0.2
		end
		local hit = Snipe.hitOf(model)
		if not Snipe.canHit(hit.Z) then
			return 0.1
		end
		Snipe.last = target.id
		U.fire("ShotFx", hit)
		if Game.flash then
			pcall(Game.flash, true)
		end
		local shots = Game.shots
		if shots then
			local now = os.clock()
			for id, entry in shots do
				if now - (entry.time or 0) > 3 then
					pcall(function()
						entry.model:Destroy()
					end)
					shots[id] = nil
				end
			end
			if shots[target.id] then
				pcall(function()
					shots[target.id].model:Destroy()
				end)
			end
			local ok, copy = pcall(model.Clone, model)
			if ok and copy then
				shots[target.id] = { model = copy, hit = hit, time = now }
			end
		end
		if Game.creatures and Eggs and Eggs.isAnimal(target.name) then
			task.spawn(pcall, Game.creatures.preloadMeshes, target.name .. "Egg")
			task.spawn(pcall, Game.creatures.preloadMeshes, target.name)
		end
		U.fire("HerdShoot", target.id)
		return delay
	end

	function Snipe.targetQuests()
		if not (Flags.AutoSnipe or Flags.AutoOres) then
			return 1
		end
		local list = {}
		for _, item in CollectionService:GetTagged("ShotTarget") do
			local part = item
			if not part:IsA("BasePart") then
				part = item:FindFirstChild("Crystal", true)
				if not (part and part:IsA("BasePart")) then
					part = item:IsA("Model") and item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart", true)
				end
			end
			if part and part:IsA("BasePart") and part:IsDescendantOf(Workspace) and Snipe.canHit(part.Position.Z) and not U.seen(part, 1) then
				table.insert(list, { part = part, core = item:GetAttribute("Core") == true })
			end
		end
		table.sort(list, function(a, b)
			return a.core and not b.core
		end)
		for _, entry in list do
			if not entry.part:IsDescendantOf(Workspace) then
				continue
			end
			U.mark(entry.part)
			U.fire("ShotFx", entry.part.Position)
			U.fire("ShotTarget", entry.part, entry.part.Position)
			task.wait((Herd and Herd.ShotCooldown or 0.3) + 0.1)
		end
		return #list > 0 and 0.1 or 1
	end

	function Snipe.listen()
		local spawn = U.remote("HerdSpawn")
		if spawn then
			table.insert(Run.Connections, spawn.OnClientEvent:Connect(function(entry)
				Snipe.add(entry)
				if Flags.RareAlert and type(entry) == "table" and type(entry.Name) == "string" and Eggs then
					local tier = Eggs.tierOf(entry.Name)
					local rank = Eggs.TierRank[tier] or 0
					local need = Eggs.TierRank[Flags.AlertTier or "Legendary"] or 5
					if rank >= need then
						U.notify(Eggs.shown(entry.Name) .. " (" .. tier .. ") spawned in stage " .. tostring(entry.Stage))
					end
				end
			end))
		end
		local kill = U.remote("HerdKill")
		if kill then
			table.insert(Run.Connections, kill.OnClientEvent:Connect(function(id, by, animal, size, mutation)
				Snipe.entries[id] = nil
				if by ~= LocalPlayer.UserId or not Flags.AutoSnipe then
					return
				end
				Snipe.caught += 1
				local scoped = Flags.ShotAnims ~= false and Game.Scope ~= nil
				if scoped and Game.shots then
					return
				end
				if scoped then
					task.defer(Game.exit)
				end
				if type(animal) == "string" then
					local shown = Eggs and Eggs.shown(animal) or animal
					local tier = Eggs and Eggs.tierOf(animal)
					local bits = {}
					if type(mutation) == "string" and mutation ~= "" then
						table.insert(bits, mutation)
					end
					local sizeName = type(size) == "number" and size > 1 and Shared.get("Luck") and Shared.get("Luck").sizeName(size)
					if sizeName then
						table.insert(bits, sizeName)
					end
					table.insert(bits, shown)
					U.notify("Caught " .. table.concat(bits, " ") .. (tier and (" (" .. tier .. ")") or ""))
				end
			end))
		end
		local refused = U.remote("HerdRefused")
		if refused then
			table.insert(Run.Connections, refused.OnClientEvent:Connect(function(id, reason)
				local now = os.clock()
				if reason == "Wait" or reason == "Loading" then
					Snipe.waitUntil = now + 0.6
				elseif reason == "Line" then
					Snipe.waitUntil = now + 0.5
				elseif reason == "Event" then
					Snipe.waitUntil = now + 5
				elseif id ~= nil then
					Snipe.bad[id] = now + (reason == "Far" and 4 or 30)
					if reason == "Gone" or reason == "Yours" then
						Snipe.entries[id] = nil
					end
				end
			end))
		end
	end

	function Snipe.hook()
		local watch = U.remote("HerdWatch")
		if not (watch and hookmetamethod and getnamecallmethod) then
			return
		end
		local wrap = newcclosure or function(fn)
			return fn
		end
		local old
		old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
			if self == watch and Run.Alive and Flags.AutoSnipe and not (checkcaller and checkcaller()) and getnamecallmethod() == "FireServer" then
				local list = ...
				if type(list) == "table" then
					Snipe.gameStages = table.clone(list)
					return old(self, Snipe.merge(list))
				end
			end
			return old(self, ...)
		end))
	end
end

do
	Farm.state = nil
	Farm.result = nil

	function Farm.listen()
		local state = U.remote("EggState")
		if state then
			table.insert(Run.Connections, state.OnClientEvent:Connect(function(data)
				if type(data) == "table" then
					Farm.state = data
				end
			end))
		end
		local result = U.remote("EggResult")
		if result then
			table.insert(Run.Connections, result.OnClientEvent:Connect(function(data)
				if type(data) == "table" then
					Farm.result = { ok = data.Ok == true, text = tostring(data.Text or ""), at = os.clock() }
				end
			end))
		end
		U.fire("EggAction", "Sync")
	end

	function Farm.upgrade()
		if not FarmMod then
			return
		end
		local plot = FarmMod.plotOf(LocalPlayer.UserId)
		if not plot then
			return
		end
		local level = plot:GetAttribute("Level") or 1
		local max = plot:GetAttribute("MaxLevel") or 1
		if level >= max then
			return
		end
		local price = FarmMod.Prices and FarmMod.Prices[level + 1]
		if price and (U.attr("Money") or 0) >= price then
			U.fire("FarmUpgrade")
		end
	end

	function Farm.tick()
		if Flags.AutoEquipBest and not U.seen("equip", 10) then
			U.mark("equip")
			U.fire("EggAction", "EquipBest")
		end
		if Flags.AutoFarmUpgrade then
			Farm.upgrade()
		end
		if Flags.AutoOffline and not U.seen("offline", 120) then
			U.mark("offline")
			U.fire("OfflineEarnings", "ask")
			task.wait(0.6)
			U.fire("OfflineEarnings", "claim")
		end
		if Flags.FreeChest and U.attr("FreeChestClaimed") ~= true and not U.seen("chest", 60) then
			U.mark("chest")
			U.fire("FreeChestClaim")
		end
		return 3
	end

	function Farm.keep(pet)
		if pet.Equipped or pet.NoSell then
			return true
		end
		if Flags.KeepMutated and pet.Mutation ~= nil and pet.Mutation ~= "" then
			return true
		end
		local keep = Flags.KeepTier
		if Eggs and type(keep) == "string" and keep ~= "None" then
			local need = Eggs.TierRank[keep]
			local have = Eggs.TierRank[Eggs.tierOf(pet.Animal)] or 0
			if need and have >= need then
				return true
			end
		end
		return false
	end

	function Farm.pads()
		local list = CollectionService:GetTagged("SellPad")
		for _, part in list do
			if part:IsA("BasePart") and part:IsDescendantOf(Workspace) then
				return part
			end
		end
		return nil
	end

	function Farm.send(...)
		Farm.result = nil
		U.fire("EggAction", ...)
		local started = os.clock()
		while os.clock() - started < 1.5 and not Farm.result do
			task.wait(0.05)
		end
		return Farm.result
	end

	function Farm.sell()
		local keepAll = (Flags.KeepTier == nil or Flags.KeepTier == "None") and not Flags.KeepMutated
		local pets = Farm.state and Farm.state.Pets
		local function run()
			if keepAll or type(pets) ~= "table" then
				return Farm.send("SellAll")
			end
			local last
			for _, pet in pets do
				if type(pet) == "table" and pet.Id ~= nil and not Farm.keep(pet) then
					last = Farm.send("Sell", pet.Id) or last
					if last and not last.ok then
						return last
					end
				end
			end
			return last
		end
		local result = run()
		if result and not result.ok and not Flags.AutoSnipe then
			local pad = Farm.pads()
			if pad then
				U.standOn(CFrame.new(pad.Position))
				task.wait(0.4)
				run()
			end
		end
	end

	function Farm.sellTick()
		if not Flags.AutoSell then
			return 3
		end
		Farm.sell()
		return tonumber(Flags.SellEvery) or 30
	end
end

do
	function Shop.affordGun()
		if not GunShop then
			return
		end
		local money = U.attr("Money") or 0
		local owned = GunShop.owned(LocalPlayer)
		local best
		for _, data in GunShop.ById do
			local price = GunShop.price(LocalPlayer, data)
			if not owned[data.Id] and money >= price then
				if not best or data.Order > best.Order then
					best = data
				end
			end
		end
		if best then
			U.fire("GunShopBuy", best.Id)
			task.wait(0.4)
		end
		local top = GunShop.best(LocalPlayer)
		if top and U.attr("GunId") ~= top.Id then
			U.fire("GunShopEquip", top.Id)
		end
	end

	function Shop.afkUpgrade()
		if not AfkStation then
			return
		end
		local level = AfkStation.level(LocalPlayer)
		local nextLevel = AfkStation.after(level)
		if nextLevel and (U.attr("Money") or 0) >= (nextLevel.Price or math.huge) and not U.seen("afkup" .. level, 6) then
			U.mark("afkup" .. level)
			U.fire("AfkUpgrade")
		end
	end

	function Shop.boost()
		if U.attr("AfkTraining") == nil then
			return
		end
		local private = LocalPlayer:FindFirstChild("PlayerGui")
		private = private and private:FindFirstChild("Private")
		local at = private and private:GetAttribute("AfkTapAt")
		if type(at) == "number" and U.now() >= at and not U.seen("boost", 0.8) then
			U.mark("boost")
			U.fire("AfkBoost")
		end
	end

	function Shop.tick()
		if Flags.AutoGun then
			Shop.affordGun()
		end
		if Flags.AutoAfkUpgrade then
			Shop.afkUpgrade()
		end
		if Flags.AutoBoost then
			Shop.boost()
		end
		return 2
	end
end

do
	function Quest.state()
		local raw = U.attr("DailyQuests")
		if type(raw) ~= "string" then
			return nil
		end
		local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
		if ok and type(data) == "table" then
			return data
		end
		return nil
	end

	function Quest.tick()
		if not Flags.AutoBounty then
			return 5
		end
		local state = Quest.state()
		if not state or type(state.Slots) ~= "table" then
			return 5
		end
		local done = 0
		for _, slot in state.Slots do
			if (slot.Got or 0) >= (slot.Goal or math.huge) then
				done += 1
			end
		end
		local claimed = state.Claimed or 0
		if Flags.AutoReroll and state.FreeRoll and not U.seen("reroll", 10) then
			local worst, ratio
			for index, slot in state.Slots do
				local goal = slot.Goal or 1
				local got = slot.Got or 0
				if got < goal and (not ratio or got / goal < ratio) then
					worst, ratio = index, got / goal
				end
			end
			if worst then
				U.mark("reroll")
				U.fire("Bounty", "Reroll", worst)
			end
		end
		for index = claimed + 1, done do
			U.fire("Bounty", "Reward", index)
			task.wait(0.3)
		end
		return 5
	end
end

do
	Event = {}

	function Event.yetis()
		local out = {}
		local folder = Workspace:FindFirstChild("SnowGlobeLocal")
		for _, model in folder and folder:GetChildren() or {} do
			local id = model:IsA("Model") and model:GetAttribute("YetiId")
			if id ~= nil then
				table.insert(out, id)
			end
		end
		return out
	end

	function Event.tick()
		if not (Flags.AutoYeti or Flags.AutoGolem) or not U.remote("SnowGlobeHit") then
			return 1
		end
		local state = ReplicatedStorage:GetAttribute("SnowGlobeState")
		if state ~= "Waves" and state ~= "Boss" then
			return 1
		end
		if (U.attr("SnowGlobeStunUntil") or 0) > U.now() then
			return 0.3
		end
		if Flags.AutoYeti then
			for _, id in Event.yetis() do
				U.fire("SnowGlobeHit", "Yeti", id)
				return 0.17
			end
		end
		if Flags.AutoGolem and state == "Boss" then
			U.fire("SnowGlobeHit", "Boss", ReplicatedStorage:GetAttribute("SnowGlobeCore") == true)
			return 0.17
		end
		return 0.5
	end

	function Event.frost()
		if not Flags.FrostClaim then
			return 5
		end
		local folder = ReplicatedStorage:FindFirstChild("FrostWeatherRemotes")
		local claim = folder and folder:FindFirstChild("Claim")
		local config = ReplicatedStorage:FindFirstChild("Shared")
		config = config and config:FindFirstChild("Events")
		config = config and config:FindFirstChild("FrostWeather")
		config = config and config:FindFirstChild("Config")
		if not (claim and config) then
			return 10
		end
		local ok, data = pcall(require, config)
		local steps = ok and type(data) == "table" and data.Track and data.Track.Steps
		if type(steps) ~= "table" then
			return 10
		end
		local claimed = tonumber(U.attr("FrostClaimed")) or 0
		local tries = tonumber(U.attr("FrostTries")) or 0
		local step = steps[claimed + 1]
		if step and tries >= (step.Tries or math.huge) then
			pcall(claim.InvokeServer, claim, claimed + 1)
			return 1
		end
		return 5
	end
end

do
	function Hop.list()
		local out = {}
		local ok, body = pcall(game.HttpGet, game, "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
		if not ok then
			return out
		end
		local okJson, data = pcall(HttpService.JSONDecode, HttpService, body)
		if okJson and type(data) == "table" and type(data.data) == "table" then
			for _, server in data.data do
				if server.id ~= game.JobId and (server.playing or 0) < (server.maxPlayers or 0) then
					table.insert(out, server)
				end
			end
		end
		return out
	end

	function Hop.go()
		local list = Hop.list()
		if #list == 0 then
			U.notify("No server found")
			return
		end
		if Flags.HopMode == "Fewest" then
			table.sort(list, function(a, b)
				return (a.playing or 0) < (b.playing or 0)
			end)
		else
			local i = math.random(1, #list)
			list[1], list[i] = list[i], list[1]
		end
		pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, list[1].id, LocalPlayer)
	end

	function Hop.rejoin()
		pcall(TeleportService.TeleportToPlaceInstance, TeleportService, game.PlaceId, game.JobId, LocalPlayer)
	end
end

do
	function Misc.afk()
		if Flags.AntiAfk == false then
			return
		end
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new())
		end)
	end

	function Misc.mute()
		Run.Muted = Run.Muted or {}
		local on = Flags.AntiAfk ~= false
		if not getconnections then
			return 10
		end
		local ok, list = pcall(getconnections, LocalPlayer.Idled)
		if ok and type(list) == "table" then
			for _, connection in list do
				local fn = connection.Function
				if on and fn ~= Run.Idle and not Run.Muted[connection] then
					Run.Muted[connection] = true
					pcall(connection.Disable, connection)
				end
			end
		end
		if not on then
			for connection in Run.Muted do
				pcall(connection.Enable, connection)
				Run.Muted[connection] = nil
			end
		end
		return 10
	end

	function Misc.queue()
		local queue = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
		if not queue or not LOADER then
			return
		end
		table.insert(Run.Connections, LocalPlayer.OnTeleport:Connect(function(state)
			if Flags.AutoExecute ~= false and state == Enum.TeleportState.Started and not Run.Queued then
				Run.Queued = true
				pcall(queue, LOADER)
			end
		end))
	end

	function Misc.keep()
		local now = os.clock()
		for key, at in Run.Seen do
			if now - at > 600 then
				Run.Seen[key] = nil
			end
		end
		return 5
	end

	function Misc.part(path)
		local node = Workspace
		for name in string.gmatch(path, "[^/]+") do
			node = node and node:FindFirstChild(name)
		end
		return node
	end

	function Misc.teleport(where)
		if where == "Scope Line" then
			local pos, facing = Snipe.line()
			if pos then
				U.standOn(CFrame.lookAt(pos, pos + facing))
			end
			return
		end
		if where == "My Farm" then
			local ok, cframe = pcall(function()
				return FarmMod and FarmMod.frontOf(LocalPlayer.UserId)
			end)
			if ok and cframe then
				U.standOn(cframe)
			end
			return
		end
		if where == "My Station" then
			local stations = Workspace:FindFirstChild("AfkStations")
			local model = stations and stations:FindFirstChild(tostring(LocalPlayer.UserId))
			local origin = model and model:GetAttribute("Origin")
			if typeof(origin) == "CFrame" then
				U.standOn(origin)
			end
			return
		end
		local paths = {
			["Gun Shop"] = "Spawn/GunShop/GunShopPad",
			["Sell Pad"] = "Spawn/SellShop/SellPad",
			["Bounty Hunter"] = "Spawn/QuestGiver/HumanoidRootPart",
			["Free Chest"] = "Spawn/FreeChest/Coin"
		}
		local part = paths[where] and Misc.part(paths[where])
		if part and part:IsA("BasePart") then
			local offset = where == "Bounty Hunter" and Vector3.new(0, 0, 5) or Vector3.zero
			U.standOn(CFrame.new(part.Position + offset))
		end
	end

	function Misc.start()
		Run.Idle = function()
			Misc.afk()
		end
		table.insert(Run.Connections, LocalPlayer.Idled:Connect(Run.Idle))
		Snipe.listen()
		Farm.listen()
		pcall(Snipe.hook)
		Game.resolve()
		U.loop(Game.watch, 10)
		U.loop(Snipe.pin, 5)
		U.loop(Snipe.tick, 15)
		U.loop(Snipe.targetQuests, 10)
		U.loop(Farm.tick, 20)
		U.loop(Farm.sellTick, 30)
		U.loop(Shop.tick, 15)
		U.loop(Quest.tick, 15)
		U.loop(Misc.keep, 15)
		U.loop(Misc.mute, 15)
		U.loop(Event.tick, 10)
		U.loop(Event.frost, 15)
		Misc.queue()
	end
end

local GameUI = Library:Window({ Name = "Yume Hub" })

do
	local tierNames = {}
	if Eggs and Eggs.TierOrder then
		for _, tier in Eggs.TierOrder do
			table.insert(tierNames, tier)
		end
	end
	local teleports = { "Scope Line", "Gun Shop", "Sell Pad", "My Farm", "My Station", "Bounty Hunter", "Free Chest" }
	local keepTiers = { "None" }
	for _, tier in tierNames do
		table.insert(keepTiers, tier)
	end

	local SnipeTab = GameUI:Tab({ Name = "Snipe", Icon = "crosshair", Category = "Game" })
	local FarmTab = GameUI:Tab({ Name = "Farm", Icon = "sprout", Category = "Game" })
	local ShopTab = GameUI:Tab({ Name = "Shop", Icon = "shopping-cart", Category = "Progress" })
	local QuestTab = GameUI:Tab({ Name = "Quests", Icon = "list-checks", Category = "Progress" })
	local EventTab = GameUI:Tab({ Name = "Events", Icon = "sparkles", Category = "Progress" })
	local TravelTab = GameUI:Tab({ Name = "Teleport", Icon = "map-pin", Category = "Extra" })
	local MiscTab = GameUI:Tab({ Name = "Misc", Icon = "settings", Category = "Extra" })

	local Auto = SnipeTab:Section({ Name = "Auto", Side = "Left" })
	local Pick = SnipeTab:Section({ Name = "Targets", Side = "Right" })
	Auto:Toggle({ Name = "Auto Snipe", Flag = "AutoSnipe", Default = false })
	Auto:Toggle({ Name = "Shot Anims", Flag = "ShotAnims", Default = true })
	Auto:Toggle({ Name = "Pin To Line", Flag = "PinLine", Default = true })
	Auto:Toggle({ Name = "Max Range", Flag = "MaxRange", Default = true })
	Auto:Slider({ Name = "Shot Delay", Flag = "ShotDelay", Min = 0.1, Max = 1, Default = 0.35, Float = 0.05, Suffix = "s" })
	Pick:Toggle({ Name = "Rarest First", Flag = "Rarest", Default = true })
	Pick:Dropdown({ Name = "Only Tiers", Flag = "Tiers", Options = tierNames, Default = {}, Multi = true })
	Pick:Toggle({ Name = "Lucky Snipe", Flag = "LuckySnipe", Default = false })
	Pick:Toggle({ Name = "Rare Alert", Flag = "RareAlert", Default = false })
	Pick:Dropdown({ Name = "Alert Tier", Flag = "AlertTier", Options = tierNames, Default = "Legendary" })

	local Pen = FarmTab:Section({ Name = "Pen", Side = "Left" })
	local Income = FarmTab:Section({ Name = "Income", Side = "Right" })
	Pen:Toggle({ Name = "Auto Sell", Flag = "AutoSell", Default = false })
	Pen:Slider({ Name = "Sell Every", Flag = "SellEvery", Min = 5, Max = 120, Default = 20, Suffix = "s" })
	Pen:Toggle({ Name = "Equip Best", Flag = "AutoEquipBest", Default = false })
	Pen:Dropdown({ Name = "Keep Tier", Flag = "KeepTier", Options = keepTiers, Default = "None" })
	Pen:Toggle({ Name = "Keep Mutated", Flag = "KeepMutated", Default = false })
	Income:Toggle({ Name = "Farm Upgrade", Flag = "AutoFarmUpgrade", Default = false })
	Income:Toggle({ Name = "Claim Offline", Flag = "AutoOffline", Default = false })
	Income:Toggle({ Name = "Free Chest", Flag = "FreeChest", Default = false })
	Income:Button({
		Name = "Sell Now",
		Callback = function()
			Farm.sell()
		end
	})

	local Guns = ShopTab:Section({ Name = "Guns", Side = "Left" })
	local Range = ShopTab:Section({ Name = "Range", Side = "Right" })
	Guns:Toggle({ Name = "Auto Buy Gun", Flag = "AutoGun", Default = false })
	Guns:Button({
		Name = "Equip Best",
		Callback = function()
			if GunShop then
				local top = GunShop.best(LocalPlayer)
				if top then
					U.fire("GunShopEquip", top.Id)
				end
			end
		end
	})
	Range:Toggle({ Name = "Auto Upgrade", Flag = "AutoAfkUpgrade", Default = false })
	Range:Toggle({ Name = "Auto Boost", Flag = "AutoBoost", Default = false })

	local Daily = QuestTab:Section({ Name = "Bounty", Side = "Left" })
	Daily:Toggle({ Name = "Auto Claim", Flag = "AutoBounty", Default = false })
	Daily:Toggle({ Name = "Auto Reroll", Flag = "AutoReroll", Default = false })

	local Frost = EventTab:Section({ Name = "Frost", Side = "Left" })
	local Globe = EventTab:Section({ Name = "Snow Globe", Side = "Right" })
	Frost:Toggle({ Name = "Auto Ores", Flag = "AutoOres", Default = false })
	Frost:Toggle({ Name = "Claim Track", Flag = "FrostClaim", Default = false })
	Globe:Toggle({ Name = "Auto Yetis", Flag = "AutoYeti", Default = false })
	Globe:Toggle({ Name = "Auto Golem", Flag = "AutoGolem", Default = false })

	local Spots = TravelTab:Section({ Name = "Go To", Side = "Left" })
	for _, where in teleports do
		Spots:Button({
			Name = where,
			Callback = function()
				Misc.teleport(where)
			end
		})
	end

	local Server = MiscTab:Section({ Name = "Server", Side = "Left" })
	local Client = MiscTab:Section({ Name = "Client", Side = "Right" })
	Server:Dropdown({ Name = "Hop Mode", Flag = "HopMode", Options = { "Random", "Fewest" }, Default = "Random" })
	Server:Button({
		Name = "Server Hop",
		Callback = function()
			task.spawn(Hop.go)
		end
	})
	Server:Button({
		Name = "Rejoin",
		Callback = function()
			Hop.rejoin()
		end
	})
	Client:Toggle({ Name = "Anti AFK", Flag = "AntiAfk", Default = true })
	Client:Toggle({ Name = "Auto Execute", Flag = "AutoExecute", Default = true })
end

Library:Build()

Misc.start()

do
	local BACKUP = SETTINGS .. ".bak"

	local function decode(path)
		local ok, result = pcall(function()
			if isfile(path) then
				return HttpService:JSONDecode(readfile(path))
			end
			return nil
		end)
		return ok and type(result) == "table" and result or nil
	end

	local function readSettings()
		if not (isfile and readfile) then
			return nil
		end
		return decode(SETTINGS) or decode(BACKUP)
	end

	local function writeSettings(encoded)
		if not (writefile and makefolder) then
			return
		end
		pcall(function()
			if isfolder and not isfolder("yume") then
				makefolder("yume")
			end
			writefile(BACKUP, encoded)
			writefile(SETTINGS, encoded)
		end)
	end

	local function snapshot()
		local out = {}
		for key, value in Flags do
			local kind = type(value)
			if kind == "boolean" or kind == "number" or kind == "string" or kind == "table" then
				out[key] = value
			end
		end
		local ok, encoded = pcall(HttpService.JSONEncode, HttpService, out)
		return ok and encoded or nil
	end

	local saved = readSettings()
	if saved then
		for key, value in saved do
			if SetFlags[key] then
				pcall(SetFlags[key], value)
			end
		end
	end

	local last = snapshot()
	Library:Thread(function()
		while Run.Alive do
			task.wait(3)
			if not Run.Alive then
				break
			end
			local encoded = snapshot()
			if encoded and encoded ~= last then
				last = encoded
				writeSettings(encoded)
			end
		end
	end)
end

U.notify("Yume Hub loaded successfully! (" .. GameName .. ")")

Hub.cleanup = function()
    if Hub.Cleaned then return end
    Hub.Cleaned = true
    pcall(function() if Run.Stop then Run.Stop() end end)
    pcall(function() Window:Destroy() end)
end

Hub.Genv.YumeHubUnload = Hub.cleanup
pcall(function()
    Window:OnDestroy(function() Hub.cleanup() end)
end)
