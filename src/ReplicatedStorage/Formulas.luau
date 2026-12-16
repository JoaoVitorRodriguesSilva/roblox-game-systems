--!strict
-- Fórmulas de progressão: preço de upgrades, renda, XP e dano.
-- Ficam separadas para poder testar e balancear sem mexer no resto do jogo.

local GameConfig = require(script.Parent.GameConfig)

local Formulas = {}

-- Preço do próximo nível de um upgrade (cresce de forma exponencial).
function Formulas.precoUpgrade(upgrade: GameConfig.Upgrade, nivelAtual: number): number
	return math.floor(upgrade.precoBase * upgrade.multiplicadorPreco ^ nivelAtual)
end

-- Dinheiro ganho a cada pagamento automático.
function Formulas.rendaPorTick(upgrades: { [string]: number }): number
	local renda = GameConfig.RENDA_BASE + GameConfig.bonus("renda", upgrades.renda or 0)
	local multiplicador = 1 + GameConfig.bonus("multiplicador", upgrades.multiplicador or 0)
	return math.floor(renda * multiplicador)
end

-- XP necessário para sair do nível atual.
function Formulas.xpParaProximoNivel(nivel: number): number
	return math.floor(100 * nivel ^ 1.5)
end

-- Dano causado nos inimigos: cresce com o nível do jogador e o upgrade de dano.
function Formulas.dano(nivel: number, upgrades: { [string]: number }): number
	local danoBase = 10
	local porNivel = 5
	local extra = GameConfig.bonus("dano", upgrades.dano or 0)
	return danoBase + (nivel - 1) * porNivel + extra
end

return Formulas
