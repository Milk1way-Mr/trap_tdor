-- ===== АВТОПЕРЕЗАПУСК ПОСЛЕ ТЕЛЕПОРТА =====
local SCRIPT_URL = "https://raw.githubusercontent.com/Milk1way-Mr/trap_tdor/main/trap.lua"

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local env = (getgenv and getgenv()) or _G
if env.__TRAP_TDOR_BOOT then
	return
end
env.__TRAP_TDOR_BOOT = true

local qot = (syn and syn.queue_on_teleport)
	or queue_on_teleport
	or (fluxus and fluxus.queue_on_teleport)
	or queueonteleport

if qot then
	local ok, err = pcall(function()
		qot('loadstring(game:HttpGet("' .. SCRIPT_URL .. '", true))()')
	end)
	if not ok then
		warn("Не удалось поставить очередь телепорта: " .. tostring(err))
	end
else
	warn("Эксплойт не поддерживает queue_on_teleport")
end
-- ===== КОНЕЦ БЛОКА, ДАЛЬШЕ ОСНОВНОЙ КОД =====

local rawScript = [==[
repeat task.wait() until game:IsLoaded() and game:GetService("Players").LocalPlayer

if _G.TrapTdorRunning then return end
_G.TrapTdorRunning = true

local function getQueueFn()
	return (syn and syn.queue_on_teleport)
		or queue_on_teleport
		or (fluxus and fluxus.queue_on_teleport)
		or queueonteleport
end

local function setupNextTeleport()
	local qOT = getQueueFn()
	if qOT then
		pcall(function()
			local currentCode = (getgenv and getgenv().TrapTdorSource) or _G.TrapTdorSource
			if currentCode then
				qOT(currentCode)
			end
		end)
	end
end

task.spawn(function()
	task.wait(1.5)
	setupNextTeleport()
end)

game:GetService("Players").LocalPlayer.OnTeleport:Connect(function()
	setupNextTeleport()
end)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer

local PLACE_MENU = 8891436717
local PLACE_GAME = 14724642280

local MENU_START_DELAY = 7
local GAME_START_DELAY = 3
local STEP_DELAY = 0.25
local JOIN_TO_MENU_DELAY = 1
local LOOP_INTERVAL = 1

local function unlockCursor()
	pcall(function()
		UserInputService.MouseIconEnabled = true
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end)
end

-- Разблокировка курсора в любом плейсе
unlockCursor()
RunService.RenderStepped:Connect(unlockCursor)

LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.1)
	unlockCursor()
end)

if game.PlaceId ~= PLACE_MENU and game.PlaceId ~= PLACE_GAME then
	return
end

local function getContainer()
	return ReplicatedStorage
		:WaitForChild("rbxts_include")
		:WaitForChild("node_modules")
		:WaitForChild("@rbxts")
		:WaitForChild("remo")
		:WaitForChild("src")
		:WaitForChild("container")
end

local function fastClick()
	if type(mouse1click) == "function" then
		mouse1click()
	else
		local camera = workspace.CurrentCamera
		local centerX = camera and (camera.ViewportSize.X / 2) or 0
		local centerY = camera and (camera.ViewportSize.Y / 2) or 0
		VirtualInputManager:SendMouseButtonEvent(centerX, centerY, 0, true, game, 1)
		VirtualInputManager:SendMouseButtonEvent(centerX, centerY, 0, false, game, 1)
	end
end

local function fireMenuInputAction(container)
	local inputActionEvent = container:WaitForChild("player.input.action")
	inputActionEvent:FireServer(
		"menu",
		Enum.UserInputState.Begin,
		"keyboard"
	)
end

local function teleportToMenu(container)
	local menuTeleportEvent = container:WaitForChild("player.menuTeleport")
	menuTeleportEvent:FireServer()
end

local function hasOtherPlayer()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			return true
		end
	end
	return false
end

if game.PlaceId == PLACE_MENU then
	local clickConnection
	clickConnection = RunService.Heartbeat:Connect(function()
		if game.PlaceId ~= PLACE_MENU then
			clickConnection:Disconnect()
			return
		end
		fastClick()
	end)

	task.delay(MENU_START_DELAY, function()
		if game.PlaceId ~= PLACE_MENU then
			return
		end

		local container = getContainer()
		local selectEvent = container:WaitForChild("mainMenu.select")
		local teleportEvent = container:WaitForChild("mainMenu.teleport")

		selectEvent:FireServer(0)
		task.wait(STEP_DELAY)

		selectEvent:FireServer(0)
		task.wait(STEP_DELAY)

		teleportEvent:FireServer()
	end)

elseif game.PlaceId == PLACE_GAME then
	task.delay(GAME_START_DELAY, function()
		local container = getContainer()

		while game.PlaceId == PLACE_GAME do
			fireMenuInputAction(container)

			if hasOtherPlayer() then
				task.wait(JOIN_TO_MENU_DELAY)
				if game.PlaceId ~= PLACE_GAME then
					break
				end
				teleportToMenu(container)
			end

			task.wait(LOOP_INTERVAL)
		end
	end)
end
]==]

if getgenv then
	getgenv().TrapTdorSource = rawScript
end
_G.TrapTdorSource = rawScript

local qOT = (syn and syn.queue_on_teleport)
	or queue_on_teleport
	or (fluxus and fluxus.queue_on_teleport)
	or queueonteleport

if qOT then
	pcall(function()
		qOT(rawScript)
	end)
end

assert(loadstring(rawScript))()
