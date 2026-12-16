--!strict
-- Carrega e salva o progresso dos jogadores com DataStoreService.
-- Usa pcall com novas tentativas, UpdateAsync e salvamento ao fechar o servidor.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage.GameConfig)

local store = DataStoreService:GetDataStore("ProgressoJogador_v1")

local TENTATIVAS = 3

local DataManager = {}

-- Dados de cada jogador enquanto ele está no servidor.
local sessoes: { [Player]: any } = {}

local function chave(player: Player): string
	return "jogador_" .. player.UserId
end

local function copiar(tabela: any): any
	local copia = {}
	for k, v in tabela do
		copia[k] = if type(v) == "table" then copiar(v) else v
	end
	return copia
end

-- Garante que dados antigos recebam campos novos adicionados ao jogo.
local function completarDados(dados: any): any
	for k, v in GameConfig.DADOS_PADRAO do
		if dados[k] == nil then
			dados[k] = if type(v) == "table" then copiar(v) else v
		end
	end
	return dados
end

local function comTentativas<T>(funcao: () -> T): (boolean, T?)
	for tentativa = 1, TENTATIVAS do
		local ok, resultado = pcall(funcao)
		if ok then
			return true, resultado
		end
		warn(`[DataManager] tentativa {tentativa} falhou: {resultado}`)
		task.wait(tentativa * 2)
	end
	return false, nil
end

function DataManager.carregar(player: Player): any?
	local ok, salvo = comTentativas(function()
		return store:GetAsync(chave(player))
	end)

	if not ok then
		-- Não deixa jogar sem dados carregados, para não sobrescrever o progresso salvo.
		player:Kick("Não foi possível carregar seu progresso. Tente entrar novamente.")
		return nil
	end

	local dados = completarDados(salvo or copiar(GameConfig.DADOS_PADRAO))
	sessoes[player] = dados
	return dados
end

function DataManager.salvar(player: Player): boolean
	local dados = sessoes[player]
	if not dados then
		return false
	end
	local ok = comTentativas(function()
		store:UpdateAsync(chave(player), function()
			return dados
		end)
	end)
	return ok
end

function DataManager.obter(player: Player): any?
	return sessoes[player]
end

function DataManager.encerrar(player: Player)
	DataManager.salvar(player)
	sessoes[player] = nil
end

-- Salva todo mundo quando o servidor for desligado.
game:BindToClose(function()
	local pendentes = 0
	for player in sessoes do
		pendentes += 1
		task.spawn(function()
			DataManager.salvar(player)
			pendentes -= 1
		end)
	end
	while pendentes > 0 do
		task.wait()
	end
end)

return DataManager
