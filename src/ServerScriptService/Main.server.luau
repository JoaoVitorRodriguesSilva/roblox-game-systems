--!strict
-- Script principal do servidor: liga os jogadores aos sistemas de dados,
-- renda automática, upgrades e experiência.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.GameConfig)
local Formulas = require(ReplicatedStorage.Formulas)
local DataManager = require(script.Parent.DataManager)

-- Comunicação com o cliente
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage

local comprarUpgrade = Instance.new("RemoteFunction")
comprarUpgrade.Name = "ComprarUpgrade"
comprarUpgrade.Parent = remotes

local atualizarHud = Instance.new("RemoteEvent")
atualizarHud.Name = "AtualizarHud"
atualizarHud.Parent = remotes

local function enviarEstado(player: Player)
	local dados = DataManager.obter(player)
	if not dados then
		return
	end
	atualizarHud:FireClient(player, {
		dinheiro = dados.dinheiro,
		nivel = dados.nivel,
		xp = dados.xp,
		xpNecessario = Formulas.xpParaProximoNivel(dados.nivel),
		upgrades = dados.upgrades,
		dano = Formulas.dano(dados.nivel, dados.upgrades),
		renda = Formulas.rendaPorTick(dados.upgrades),
	})
end

-- Experiência: chamado, por exemplo, quando o jogador derrota um inimigo.
local function darXp(player: Player, quantidade: number)
	local dados = DataManager.obter(player)
	if not dados then
		return
	end
	dados.xp += quantidade
	while dados.xp >= Formulas.xpParaProximoNivel(dados.nivel) do
		dados.xp -= Formulas.xpParaProximoNivel(dados.nivel)
		dados.nivel += 1
	end
	enviarEstado(player)
end

-- Compra de upgrade: toda validação acontece no servidor.
comprarUpgrade.OnServerInvoke = function(player: Player, upgradeId: unknown)
	if type(upgradeId) ~= "string" then
		return false, "Pedido inválido"
	end
	local upgrade = GameConfig.buscarUpgrade(upgradeId)
	local dados = DataManager.obter(player)
	if not upgrade or not dados then
		return false, "Upgrade não encontrado"
	end

	local nivelAtual = dados.upgrades[upgrade.id] or 0
	local preco = Formulas.precoUpgrade(upgrade, nivelAtual)
	if dados.dinheiro < preco then
		return false, "Dinheiro insuficiente"
	end

	dados.dinheiro -= preco
	dados.upgrades[upgrade.id] = nivelAtual + 1
	enviarEstado(player)
	return true, nil
end

Players.PlayerAdded:Connect(function(player)
	if DataManager.carregar(player) then
		enviarEstado(player)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	DataManager.encerrar(player)
end)

-- Renda automática
task.spawn(function()
	while true do
		task.wait(GameConfig.INTERVALO_RENDA)
		for _, player in Players:GetPlayers() do
			local dados = DataManager.obter(player)
			if dados then
				dados.dinheiro += Formulas.rendaPorTick(dados.upgrades)
				darXp(player, 1)
			end
		end
	end
end)

-- Salvamento automático periódico
task.spawn(function()
	while true do
		task.wait(GameConfig.INTERVALO_AUTOSAVE)
		for _, player in Players:GetPlayers() do
			task.spawn(DataManager.salvar, player)
		end
	end
end)
