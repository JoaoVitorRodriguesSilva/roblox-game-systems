# Roblox Game Systems

Sistemas reutilizáveis para jogos de Roblox, escritos em **Luau**: economia, upgrades, progressão de nível, dano e salvamento de progresso.

São os sistemas que uso nos meus jogos (um simulador de dinheiro e upgrades e um jogo de batalha com personagens que sobem de nível), separados em módulos para poder reaproveitar em outros projetos.

## Sistemas

| Sistema | Arquivo | O que faz |
|---------|---------|-----------|
| Configuração | `ReplicatedStorage/GameConfig.luau` | Dados iniciais, lista de upgrades e valores de balanceamento |
| Fórmulas | `ReplicatedStorage/Formulas.luau` | Preço exponencial de upgrades, renda, curva de XP e dano por nível |
| Save | `ServerScriptService/DataManager.luau` | Carrega e salva com DataStoreService, com novas tentativas e save ao fechar o servidor |
| Servidor | `ServerScriptService/Main.server.luau` | Renda automática, compra de upgrades, XP e subida de nível, autosave |
| HUD | `StarterPlayerScripts/Hud.client.luau` | Interface com dinheiro, nível, XP, dano e botões de upgrade |

## Decisões técnicas

- **O servidor valida tudo.** O cliente só pede para comprar um upgrade; preço, saldo e nível são conferidos no servidor, o que evita trapaça por exploit.
- **Save seguro.** Se o carregamento falhar, o jogador é desconectado em vez de começar do zero, para não sobrescrever o progresso salvo. O salvamento usa `UpdateAsync`, novas tentativas com espera crescente e `BindToClose`.
- **Dados que evoluem.** Quando um campo novo é adicionado ao jogo, jogadores antigos recebem o valor padrão automaticamente.
- **Balanceamento em um só lugar.** Todos os números ficam em `GameConfig`, e as fórmulas ficam isoladas em `Formulas`.
- **Tipagem estrita** (`--!strict`) em todos os scripts.

## Como usar

Com [Rojo](https://rojo.space):

```bash
rojo serve
```

Depois conecte pelo plugin do Rojo no Roblox Studio. Para salvar dados no Studio, ative **Game Settings → Security → Enable Studio Access to API Services**.

Sem Rojo, crie os scripts no Studio com os mesmos nomes e locais da tabela acima e copie o código.

## Desenvolvimento com IA

Desenvolvi estes sistemas usando IA integrada ao Roblox Studio por **MCP (Model Context Protocol)**, com o Claude lendo e editando os scripts direto no jogo. Usei a IA para acelerar a escrita do código e revisar boas práticas de DataStore; o design dos sistemas e o balanceamento foram decisões minhas.

## Próximos passos

- Sistema de inimigos que dão XP e dinheiro ao serem derrotados
- Rebirth (reiniciar o progresso em troca de um multiplicador permanente)
- Ranking com OrderedDataStore
