# Concept UI (`concept_ui`), guia em português

[English README](../README.md) | A referência da API está só em inglês: [API.md](API.md)

Um pacote de UI gratuito para FiveM da Concept Studio: notificações, aviso de interação `[E]`, barra de progresso (barra e círculo), janelas de alerta e de entrada, menus context, list e radial, skill check e um olho do ox_target redesenhado. Três temas, qualquer cor principal, um editor dentro do jogo (`/editui`) e oito idiomas. As chamadas aceitam as mesmas opções do ox_lib, então trocar costuma ser só renomear.

O chat é um resource separado: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat). O concept_ui funciona com qualquer chat.

## Requisitos

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 ou mais recente, iniciado antes do concept_ui. O manifest declara ele como dependência, então sem ele o concept_ui não inicia.
- O que o bridge pede: artifacts do servidor 6116 ou mais recentes, OneSync, ox_lib e oxmysql (a partir do bridge 1.1.0).
- O framework é opcional. ox_core, Qbox, QBCore e ESX funcionam pelo bridge, e um servidor sem framework também.
- Opcional, detectado sozinho: ox_target, concept_hud, concept_chat.

## Instalação

1. Instale o concept_bridge e o que ele precisa.
2. Coloque a pasta `concept_ui` em `resources`. Mantenha o nome `concept_ui`.
3. Ordem no `server.cfg`:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # aqui o seu framework e inventário
   ensure concept_bridge
   ensure concept_ui
   # aqui os scripts que usam o concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

4. Rode uma vez `cui_oxlib install` no console do servidor e reinicie. Assim os scripts do ox_lib (ox_inventory, ox_doorlock, ...) também usam esta UI.
5. Com ox_target, você pode copiar `extras/ox_target/web` por cima de `ox_target/web` (guarde antes uma cópia do original).
6. No jogo: `/cuidemo` mostra cada parte uma vez, `/cstest` testa tudo e grava `selftest_results.md`.

## Configuração

No começo do `config.lua` fica o que a maioria dos servidores muda: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Accent` (cor principal), `Config.Theme` (default, midnight, light), `Config.Scale` e `Config.Debug`. Mais abaixo: layout, layout com HUD, permissão do editor, sons, duração e quantidade de notificações, o comando de demo e as opções do patch do ox_lib.

O `/editui` muda a aparência com prévia ao vivo. Cada jogador salva a sua, e os admins (`concept_ui.edit`) uma para todos. Um `theme.json` salvo vale mais que o `config.lua`.

## Concept Bridge

O bridge diz ao concept_ui qual framework está rodando (aparece na linha de início e no relatório do `/cstest`), por isso o concept_ui não tem código de framework próprio. O `dependency` do FiveM não verifica versões, então um bridge antigo não é pego no início: use 1.0.0 ou mais recente. A partir da próxima versão do bridge, ele escolhe o concept_ui sozinho para notificações, help text, barra de progresso, menus e janelas de entrada.

## Notificações do framework

`cui_framework install` no console do servidor adiciona uma linha no início de `QBCore.Functions.Notify` e `ESX.ShowNotification` (e faz também o `cui_oxlib install`), para que essas notificações apareçam no concept_ui. Depois reinicie o servidor. `cui_framework status` mostra o que está coberto e `cui_framework uninstall` desfaz. Antes, uma cópia dos arquivos vai para `backups`; depois de atualizar o framework, rode de novo. No ESX, em vez do patch, você pode usar `extras/esx_notify` no lugar do `esx_notify` original. `Config.Takeover` desliga por framework. Toda a interface acompanha a resolução da tela (base 1920 × 1080).

## Compatibilidade

ox_core, Qbox, QBCore, ESX e servidores sem framework, pelo bridge. Chamadas do ox_lib: `cui_oxlib install`, em qualquer versão do ox_lib. Formato de notificação do ESX e QBCore: `exports.concept_ui:Notify(msg, type, ms)`. Detalhes: [OX_LIB_COVERAGE.md](OX_LIB_COVERAGE.md).

<!-- config-reference -->
## Referência de configuração

Cada opção do `config.lua`. Os comentários no arquivo explicam com mais detalhe.

| Chave | Padrão | O que faz |
|---|---|---|
| `Config.Locale` | `'en'` | Idioma (en, hu, de, fr, es, it, pl, pt) |
| `Config.Accent` | `'#0055c4'` | Cor principal, também no concept_chat |
| `Config.Theme` | `{ preset = 'default' }` | Tema inicial: preset, background, opacity, radius |
| `Config.Scale` | `1.0` | Tamanho da UI |
| `Config.Debug` | `false` | Mais linhas no console e /uitest |
| `Config.Layout` | `see config` | Posição de cada parte (notify, textui, progress, circle, context, skill, menu) |
| `Config.HudLayout` | `see config` | Substitui Layout com o concept_hud ativo; false = ignorar o HUD |
| `Config.HideOnPause` | `true` | Ocultar no menu de pausa |
| `Config.FollowHud` | `true` | Ocultar enquanto o concept_hud está bloqueado |
| `Config.EditPermission` | `'concept_ui.edit'` | ACE que pode salvar o visual para todos no /editui |
| `Config.PlayerThemes` | `true` | Jogadores salvam o próprio visual; false = /editui só admin |
| `Config.FontAwesome` | `true` | Carregar ícones Font Awesome (senão os embutidos) |
| `Config.Colors` | `success, error, warning, info` | Cor por tipo de notificação (hex); sem primary usa Accent |
| `Config.Duration` | `5000` | Duração em ms se a chamada não informar |
| `Config.MaxVisible` | `5` | Notificações visíveis ao mesmo tempo por canto |
| `Config.Stack` | `true` | Uma repetição mostra um contador x2 |
| `Config.Sound` | `enabled, volume, events` | Sons: enabled, volume e cada evento (notify, error, open, close, move, select) |
| `Config.Progress` | `{ cancelControl = 73, cancelKeyLabel = 'X' }` | Tecla que cancela a barra de progresso e seu rótulo |
| `Config.Radial` | `{ enabled = true, key = 'z', hold = false }` | Menu radial on/off, tecla, segurar para abrir |
| `Config.Text` | `{}` | Trocar palavras do arquivo de idioma |
| `Config.Demo` | `{ command = 'cuidemo', permission = 'concept_ui.edit' }` | Comando /cuidemo e ACE; false remove |
| `Config.Selftest` | `{ enabled = true, command = 'cuitest', combined = 'cstest', permission = 'concept_ui.edit' }` | Autoteste /cuitest e /cstest, grava selftest_results.md/.json |
| `Config.OxLibAutoPatch` | `false` | Executa cui_oxlib install ao iniciar |
| `Config.OxLibHint` | `true` | Aviso no console enquanto o ox_lib desenha sua UI |
| `Config.Takeover` | `{ qb = true, esx = true, oxlib = true }` | Quais UIs de framework o cui_framework assume; false = não mexer |
<!-- /config-reference -->

## Perguntas frequentes e problemas

- O concept_ui não inicia e o console diz `Could not find dependency concept_bridge`: falta o bridge, a pasta dele tem outro nome ou ele parou com erro. Chame a pasta de `concept_bridge`, ponha `ensure concept_bridge` acima de `ensure concept_ui` e veja os erros do próprio bridge (muitas vezes falta ox_lib, oxmysql ou OneSync).
- A linha de início mostra `framework: none`: o bridge não encontrou framework. Num servidor sem framework está certo; senão, inicie o framework antes do bridge.
- Os scripts ox continuam com a cara do ox_lib: `cui_oxlib install` e reinicie. Depois de atualizar o ox_lib, de novo, ou `Config.OxLibAutoPatch = true`.
- O `/cuidemo` diz que você não tem acesso: `add_ace group.admin concept_ui.edit allow` e estar nesse grupo, ou `Config.Demo.permission = false`.
- Os ícones aparecem como quadrados: o Font Awesome carrega do jsDelivr. Se estiver bloqueado, `Config.FontAwesome = false`.
- Mudei o `config.lua` e nada mudou: vale o `theme.json` salvo. No console do servidor, `editui reset`.
- Um script dá `No such export` no concept_ui: ele inicia antes do concept_ui. Coloque-o mais abaixo no `server.cfg`.

## Suporte e licença

Suporte: [Discord](https://discord.com/invite/HPTZzHHwe6). Mais scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Código: MIT. Fontes: SIL OFL 1.1. Detalhes em `THIRD_PARTY_LICENSES.md`.
