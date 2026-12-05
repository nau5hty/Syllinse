if getgenv().GW_Stop then pcall(getgenv().GW_Stop) end

local Players = game:GetService("Players")  
local ReplicatedStorage = game:GetService("ReplicatedStorage")  
local VirtualUser = game:GetService("VirtualUser")  
local TeleportService = game:GetService("TeleportService")  
local LP = Players.LocalPlayer

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Config = {  
autoPrompt = true,  
promptRange = 14,  
autoClick = true,  
clickRange = 14,  
autoCollect = true,  
collectNames = {"coin", "cash", "orb", "drop", "wing", "egg", "gem", "chest", "seed"},  
autoCatch = true,  
catchDelay = 0.7,  
autoCurrent = true,  
currentDelay = 5,  
autoRejoin = true,  
fps = 25,  
}

local GrowWings = ReplicatedStorage:WaitForChild("GrowWings", 9e9)  
local Remotes = GrowWings:WaitForChild("Remotes", 9e9)  
local CatchRemote = Remotes:WaitForChild("Catch", 9e9)  
local CurrentRemote = Remotes:WaitForChild("Current", 9e9)

getgenv().GW_Running = true  
local learned = {}

local function isId(v)  
return typeof(v) == "string" and v:match("^w%d+$") ~= nil  
end

local function getChar()  
local char = LP.Character  
if not char then return nil end  
local hrp = char:FindFirstChild("HumanoidRootPart")  
local hum = char:FindFirstChildOfClass("Humanoid")  
if hrp and hum and hum.Health > 0 then  
return char, hrp, hum  
end  
end

local function firePrompt(prompt)  
if fireproximityprompt then  
pcall(fireproximityprompt, prompt)  
else  
pcall(function()  
prompt:InputHoldBegin()  
task.wait(prompt.HoldDuration or 0.1)  
prompt:InputHoldEnd()  
end)  
end  
end

local Window = WindUI:CreateWindow({  
Title = "echo.AI | grow wings",  
Author = "echo.AI",  
Folder = "echoAI_GrowWings",  
Size = UDim2.fromOffset(500, 360),  
Theme = "Dark",  
})

local Farm = Window:Tab({Title = "Farm"})  
local Settings = Window:Tab({Title = "Settings"})

Farm:Toggle({Title = "auto prompt", Value = Config.autoPrompt, Callback = function(v) Config.autoPrompt = v end})  
Farm:Toggle({Title = "auto click", Value = Config.autoClick, Callback = function(v) Config.autoClick = v end})  
Farm:Toggle({Title = "auto collect", Value = Config.autoCollect, Callback = function(v) Config.autoCollect = v end})  
Farm:Toggle({Title = "auto catch", Value = Config.autoCatch, Callback = function(v) Config.autoCatch = v end})  
Farm:Toggle({Title = "auto current", Value = Config.autoCurrent, Callback = function(v) Config.autoCurrent = v end})

Settings:Slider({  
Title = "catch delay",  
Value = {Min = 0.3, Max = 3, Default = Config.catchDelay},  
Step = 0.1,  
Callback = function(v) Config.catchDelay = v end,  
})  
Settings:Toggle({Title = "auto rejoin", Value = Config.autoRejoin, Callback = function(v) Config.autoRejoin = v end})  
Settings:Button({Title = "unload", Callback = function() getgenv().GW_Stop() end})

if hookmetamethod and getnamecallmethod then  
local old  
old = hookmetamethod(game, "__namecall", function(self, ...)  
local m = getnamecallmethod()  
if self == CatchRemote and (m == "FireServer" or m == "InvokeServer") then  
local id = ...  
if isId(id) then learned[id] = true end  
end  
return old(self, ...)  
end)  
end

task.spawn(function()  
local cd = {}  
while getgenv().GW_Running do  
task.wait(1 / Config.fps)  
if Config.autoPrompt then  
local _, hrp = getChar()  
if hrp then  
for _, obj in ipairs(workspace:GetDescendants()) do  
if obj:IsA("ProximityPrompt") and obj.Enabled and obj.Parent and obj.Parent:IsA("BasePart") then  
local reach = math.min(Config.promptRange, obj.MaxActivationDistance)  
if (obj.Parent.Position - hrp.Position).Magnitude <= reach then  
local now = os.clock()  
if not cd[obj] or now - cd[obj] > 0.6 then  
cd[obj] = now  
firePrompt(obj)  
end  
end  
end  
end  
end  
end  
end  
end)

task.spawn(function()  
local cd = {}  
while getgenv().GW_Running do  
task.wait(1 / Config.fps)  
if Config.autoClick then  
local _, hrp = getChar()  
if hrp then  
for _, obj in ipairs(workspace:GetDescendants()) do  
if obj:IsA("ClickDetector") and obj.Parent and obj.Parent:IsA("BasePart") then  
if (obj.Parent.Position - hrp.Position).Magnitude <= math.min(Config.clickRange, obj.MaxActivationDistance) then  
local now = os.clock()  
if not cd[obj] or now - cd[obj] > 0.6 then  
cd[obj] = now  
pcall(fireclickdetector, obj)  
end  
end  
end  
end  
end  
end  
end  
end)

task.spawn(function()  
while getgenv().GW_Running do  
task.wait(1 / Config.fps)  
if Config.autoCollect then  
local _, hrp = getChar()  
if hrp then  
for _, obj in ipairs(workspace:GetDescendants()) do  
if obj:IsA("BasePart") and obj.Parent then  
local n = obj.Name:lower()  
local match = false  
for _, k in ipairs(Config.collectNames) do  
if n:find(k, 1, true) then match = true break end  
end  
if match and (obj.Position - hrp.Position).Magnitude < 400 then  
if firetouchinterest then  
pcall(firetouchinterest, hrp, obj, 0)  
pcall(firetouchinterest, hrp, obj, 1)  
else  
hrp.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))  
end  
end  
end  
end  
end  
end  
end  
end)

task.spawn(function()  
while getgenv().GW_Running do  
task.wait(3)  
for _, obj in ipairs(workspace:GetDescendants()) do  
if isId(obj.Name) then learned[obj.Name] = true end  
for _, v in pairs(obj:GetAttributes()) do  
if isId(v) then learned[v] = true end  
end  
end  
end  
end)

task.spawn(function()  
local last = {}  
while getgenv().GW_Running do  
task.wait(Config.catchDelay)  
if Config.autoCatch then  
local now = os.clock()  
for id in pairs(learned) do  
if not last[id] or now - last[id] > 2 then  
last[id] = now  
pcall(CatchRemote.FireServer, CatchRemote, id)  
end  
end  
end  
end  
end)

task.spawn(function()  
while getgenv().GW_Running do  
if Config.autoCurrent then  
pcall(CurrentRemote.FireServer, CurrentRemote, true)  
end  
task.wait(Config.currentDelay)  
end  
end)

LP.Idled:Connect(function()  
pcall(function()  
VirtualUser:CaptureController()  
VirtualUser:ClickButton2(Vector2.new())  
end)  
end)

Players.PlayerRemoving:Connect(function(plr)  
if plr == LP and Config.autoRejoin then  
pcall(function()  
TeleportService:Teleport(game.PlaceId, LP)  
end)  
end  
end)

getgenv().GW_Stop = function()  
getgenv().GW_Running = false  
pcall(CurrentRemote.FireServer, CurrentRemote, false)  
pcall(function() Window:Destroy() end)  
end  
