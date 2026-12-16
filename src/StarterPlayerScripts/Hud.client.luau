--!strict
-- HUD simples: mostra dinheiro, nível, XP, dano e os botões de upgrade.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.GameConfig)
local Formulas = require(ReplicatedStorage.Formulas)

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local comprarUpgrade = remotes:WaitForChild("ComprarUpgrade") :: RemoteFunction
local atualizarHud = remotes:WaitForChild("AtualizarHud") :: RemoteEvent

local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "Hud"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local painel = Instance.new("Frame")
painel.Size = UDim2.fromOffset(260, 320)
painel.Position = UDim2.fromOffset(16, 16)
painel.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
painel.BackgroundTransparency = 0.15
painel.Parent = gui

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = painel

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 10)
padding.PaddingLeft = UDim.new(0, 10)
padding.PaddingRight = UDim.new(0, 10)
padding.Parent = painel

local function criarTexto(): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 24)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Font = Enum.Font.GothamBold
	label.TextSize = 16
	label.Parent = painel
	return label
end

local textoDinheiro = criarTexto()
local textoNivel = criarTexto()
local textoDano = criarTexto()

local botoes: { [string]: TextButton } = {}
for _, upgrade in GameConfig.UPGRADES do
	local botao = Instance.new("TextButton")
	botao.Size = UDim2.new(1, 0, 0, 40)
	botao.BackgroundColor3 = Color3.fromRGB(60, 120, 220)
	botao.TextColor3 = Color3.new(1, 1, 1)
	botao.Font = Enum.Font.Gotham
	botao.TextSize = 14
	botao.Parent = painel
	botoes[upgrade.id] = botao

	botao.Activated:Connect(function()
		local ok, erro = comprarUpgrade:InvokeServer(upgrade.id)
		if not ok and erro then
			botao.Text = erro
		end
	end)
end

atualizarHud.OnClientEvent:Connect(function(estado)
	textoDinheiro.Text = `💰 {estado.dinheiro}  (+{estado.renda}/s)`
	textoNivel.Text = `⭐ Nível {estado.nivel}  ({estado.xp}/{estado.xpNecessario} XP)`
	textoDano.Text = `⚔️ Dano: {estado.dano}`

	for _, upgrade in GameConfig.UPGRADES do
		local nivel = estado.upgrades[upgrade.id] or 0
		local preco = Formulas.precoUpgrade(upgrade, nivel)
		botoes[upgrade.id].Text = `{upgrade.nome} (nv {nivel}) — $ {preco}`
	end
end)
