--!strict
-- Configurações do jogo compartilhadas entre servidor e cliente.

export type Upgrade = {
	id: string,
	nome: string,
	precoBase: number,
	multiplicadorPreco: number, -- quanto o preço cresce a cada nível comprado
	bonusPorNivel: number,
}

local GameConfig = {}

GameConfig.DADOS_PADRAO = {
	dinheiro = 0,
	nivel = 1,
	xp = 0,
	upgrades = {} :: { [string]: number },
}

GameConfig.INTERVALO_RENDA = 1 -- segundos entre cada pagamento automático
GameConfig.RENDA_BASE = 1
GameConfig.INTERVALO_AUTOSAVE = 120

GameConfig.UPGRADES = {
	{ id = "renda", nome = "Renda por segundo", precoBase = 10, multiplicadorPreco = 1.5, bonusPorNivel = 1 },
	{ id = "multiplicador", nome = "Multiplicador de dinheiro", precoBase = 100, multiplicadorPreco = 2, bonusPorNivel = 0.25 },
	{ id = "dano", nome = "Dano extra", precoBase = 50, multiplicadorPreco = 1.8, bonusPorNivel = 2 },
} :: { Upgrade }

function GameConfig.buscarUpgrade(id: string): Upgrade?
	for _, upgrade in GameConfig.UPGRADES do
		if upgrade.id == id then
			return upgrade
		end
	end
	return nil
end

-- Bônus total de um upgrade de acordo com o nível comprado.
function GameConfig.bonus(id: string, nivel: number): number
	local upgrade = GameConfig.buscarUpgrade(id)
	return if upgrade then upgrade.bonusPorNivel * nivel else 0
end

return GameConfig
