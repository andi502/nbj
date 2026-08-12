--[[
    落泪制作 - 请勿盗取
    娱乐专用 - 请勿作弊 - 封号自负
    手机忍者注入器专用版 v3.3
    卡密: 2824
    无限重生+自动重生合并
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local StarterGui = game:GetService("StarterGui")

if not LocalPlayer.Character then LocalPlayer.CharacterAdded:Wait() end

-- ==================== 卡密系统 ====================
local VALID_KEY = "2824"
local KeySystem = {Verified = false, Attempts = 0, MaxAttempts = 5}

local function verifyKey(key)
    if key == VALID_KEY then KeySystem.Verified = true; return true end
    return false
end

-- ==================== 语言 ====================
local Lang = "English"
local TBL = {
    Chinese = {
        title="落泪 v3.3", home="主页", aimbot="自瞄", esp="透视", speed="加速", fly="飞行", antiban="拦截", respawn="重生",
        keyTitle="卡密验证", keyPrompt="请输入卡密", keyVerify="验证", keySuccess="验证成功!", keyFailed="卡密错误!剩余:", keyLocked="已锁定!",
        enableAimbot="自瞄", smoothness="平滑度", aimbotRange="范围", teamCheck="队伍", wallCheck="掩体", showFOV="FOV圈",
        aimMode="自瞄模式", aimModeCamera="相机", aimModeMouse="鼠标",
        enableESP="透视", espTeamCheck="队伍透视", espNote="方框/名称/距离/血量",
        enableSpeed="加速", walkSpeed="速度",
        enableFly="飞行", flySpeed="飞行速度", flyNote="双击屏幕切换飞行",
        enableAntiBan="拦截",
        enableRespawn="自动重生", respawnMode="重生方式", respawnModeFast="快速重生", respawnModeButton="点击按钮", respawnModeBoth="两种都用",
        respawnNote="死亡后自动重生\n快速:直接重置角色\n按钮:点击重生按钮\n两种都用:优先快速,失败点按钮",
        on="开", off="关",
        info="落泪制作 v3.3\n手机忍者版\n卡密: 2824\n无限自动重生",
        footer="(c) 落泪 v3.3"
    },
    English = {
        title="Luolei v3.3", home="Home", aimbot="Aimbot", esp="ESP", speed="Speed", fly="Fly", antiban="AntiBan", respawn="Respawn",
        keyTitle="Key Verify", keyPrompt="Enter Key", keyVerify="Verify", keySuccess="Success!", keyFailed="Wrong! Left:", keyLocked="Locked!",
        enableAimbot="Aimbot", smoothness="Smooth", aimbotRange="Range", teamCheck="Team", wallCheck="Wall", showFOV="FOV",
        aimMode="Aim Mode", aimModeCamera="Camera", aimModeMouse="Mouse",
        enableESP="ESP", espTeamCheck="Team ESP", espNote="Box/Name/Dist/HP",
        enableSpeed="Speed", walkSpeed="Speed",
        enableFly="Fly", flySpeed="Fly Speed", flyNote="Double tap to fly",
        enableAntiBan="AntiBan",
        enableRespawn="Auto Respawn", respawnMode="Respawn Mode", respawnModeFast="Fast Respawn", respawnModeButton="Click Button", respawnModeBoth="Both",
        respawnNote="Auto respawn on death\nFast: Reset character\nButton: Click respawn btn\nBoth: Try fast first, then button",
        on="ON", off="OFF",
        info="Made by Luolei v3.3\nMobile Ninja\nKey: 2824\nAuto Respawn",
        footer="(c) Luolei v3.3"
    }
}
function T(k) return TBL[Lang][k] or k end

-- ==================== 反封号 ====================
local AntiBan = {Enabled=true, Blocked=0}
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local m = getnamecallmethod()
    if not AntiBan.Enabled then return oldNamecall(self, ...) end
    if m == "FireServer" or m == "InvokeServer" then
        local pn = tostring(self.Parent and self.Parent.Name or "")
        local sn = tostring(self.Name or "")
        local bl = {"AntiCheat", "ReportCheat", "BanEvent", "KickEvent", "AC_", "Anti-Exploit", "CheatDetection", "FlyDetect", "SpeedDetect"}
        for _, b in ipairs(bl) do
            if string.find(string.lower(pn), string.lower(b)) or string.find(string.lower(sn), string.lower(b)) then
                AntiBan.Blocked = AntiBan.Blocked + 1; return nil
            end
        end
    end
    return oldNamecall(self, ...)
end)

-- ==================== 设置 ====================
local S = {
    Aimbot = false, Smooth = 3, FOV = 150, TeamCheck = true, WallCheck = true, ShowFOV = true,
    AimMode = "Camera",
    ESP = false, ESPTeam = true,
    Speed = false, WalkSpeed = 30,
    Fly = false, FlySpeed = 50,
    AntiBanEnabled = true,
    AutoRespawn = false,
    RespawnMode = "Both" -- Fast, Button, Both
}

-- ==================== 自动重生系统 ====================
local respawnConnection = nil
local deathCheckLoop = nil

local function clickRespawnButton()
    -- 搜索并点击重生按钮
    local gui = LocalPlayer.PlayerGui
    if not gui then return false end
    
    local keywords = {"respawn", "重生", "play again", "重新开始", "replay", "继续", "continue", "play"}
    
    for _, v in pairs(gui:GetDescendants()) do
        if v:IsA("TextButton") or v:IsA("ImageButton") then
            local txt = string.lower(v.Text or "")
            local name = string.lower(v.Name or "")
            
            for _, kw in ipairs(keywords) do
                if string.find(txt, kw) or string.find(name, kw) then
                    pcall(function()
                        -- 尝试多种点击方式
                        v.Visible = true
                        v.Active = true
                        firesignal(v.MouseButton1Click)
                        firesignal(v.Activated)
                    end)
                    return true
                end
            end
        end
    end
    
    -- 也检查ScreenGui
    for _, sg in pairs(gui:GetChildren()) do
        if sg:IsA("ScreenGui") then
            for _, v in pairs(sg:GetDescendants()) do
                if v:IsA("TextButton") or v:IsA("ImageButton") then
                    local txt = string.lower(v.Text or "")
                    local name = string.lower(v.Name or "")
                    
                    for _, kw in ipairs(keywords) do
                        if string.find(txt, kw) or string.find(name, kw) then
                            pcall(function()
                                v.Visible = true
                                v.Active = true
                                firesignal(v.MouseButton1Click)
                                firesignal(v.Activated)
                            end)
                            return true
                        end
                    end
                end
            end
        end
    end
    
    return false
end

local function fastRespawn()
    -- 直接重置角色
    local success = pcall(function()
        LocalPlayer:LoadCharacter()
    end)
    return success
end

local function doRespawn()
    if S.RespawnMode == "Fast" then
        fastRespawn()
    elseif S.RespawnMode == "Button" then
        clickRespawnButton()
    elseif S.RespawnMode == "Both" then
        -- 先尝试快速重生
        local success = fastRespawn()
        -- 如果失败，尝试点击按钮
        if not success then
            wait(0.3)
            clickRespawnButton()
        end
    end
end

local function setupAutoRespawn()
    -- 停止旧的循环
    if deathCheckLoop then
        deathCheckLoop = nil
    end
    
    if not S.AutoRespawn then return end
    
    -- 启动死亡检测循环
    spawn(function()
  