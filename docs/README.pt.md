# Concept UI

Um pacote de UI gratuito para FiveM da Concept Studio. Notificações, avisos de interação, barras de progresso, diálogos, menus e testes de habilidade num visual plano de jogo, com três temas e um editor dentro do jogo. As chamadas aceitam as mesmas opções do ox_lib, então trocar costuma ser só renomear, e o `cui_oxlib install` traz todos os scripts do ox_lib sem editá-los.

![Concept UI: notificações, menu de contexto, diálogo de entrada e menu radial](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · Português

## O que tem

- Notificações com contador (`x2`), aviso de interação com várias teclas, barra e círculo de progresso
- Diálogos de alerta e de entrada, menus de contexto com submenus, menus de lista pelo teclado, menu radial e testes de habilidade
- Três temas (default, midnight, light), qualquer cor principal e `/editui` para mudar o visual no jogo, para você ou para o servidor todo
- Passagem para scripts que você não pode editar: notificações do ox_lib, QBCore e ESX, e um olho do ox_target no mesmo visual
- Acompanha a resolução, o texto fica legível em qualquer cor, oito idiomas, sons de interface e suporte a controle
- `/cuidemo` mostra cada parte uma vez, `/cstest` testa tudo no jogo

O chat é um recurso gratuito separado: [concept_chat](https://github.com/Concept-Studio-Scripts/concept_chat).

## Requisitos

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 ou mais recente (gratuito). Ele precisa de ox_lib, oxmysql, OneSync e artifacts do servidor 6116 ou mais recentes.
- O framework é opcional: ox_core, Qbox, QBCore e ESX são detectados pelo bridge.

## Instalação

1. Instale o concept_bridge.
2. Coloque a pasta `concept_ui` em `resources` (mantenha o nome) e adicione-a ao `server.cfg` depois do bridge e antes dos scripts que a usam:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # seu framework e inventário aqui
   ensure concept_bridge
   ensure concept_ui
   add_ace group.admin concept_ui.edit allow
   ```

3. Rode uma vez `cui_oxlib install` no console do servidor e reinicie, para que os scripts do ox_lib também usem esta UI.
4. Entre e digite `/cuidemo`.

## Usar num script

```lua
exports.concept_ui:Notify({ title = 'Payment received', description = 'You were paid $1,250.', type = 'success' })

if exports.concept_ui:Progress({ label = 'Picking the lock', duration = 5000, canCancel = true }) then
    exports.concept_ui:ShowTextUI('Open the door', { key = 'E' })
end
```

Cada parte com exemplos (em inglês): [COMPONENTS.md](COMPONENTS.md).

## Comandos

| Comando | Quem | O que faz |
| --- | --- | --- |
| `/editui` | jogadores, admins | O editor de tema. Salvar para mim, ou para todos com `concept_ui.edit` |
| `/cuidemo` | `concept_ui.edit` | Mostra cada parte uma vez |
| `/cstest` | `concept_ui.edit` | Testa tudo no jogo e escreve um relatório |
| `cui_oxlib install` / `status` / `remove` | console do servidor | A UI de cada script do ox_lib vem para cá |
| `cui_framework install` / `status` / `uninstall` | console do servidor | O mesmo para as notificações do QBCore e ESX |
| `editui reset` | console do servidor | Volta ao visual do `config.lua` |

## Documentação

A descrição detalhada está em inglês: [Partes](COMPONENTS.md) · [Temas](THEMES.md) · [Migração](SWITCHING.md) · [Configuração](CONFIG.md) · [Solução de problemas](TROUBLESHOOTING.md) · [API](API.md).

## Suporte

Feito pela Concept Studio. Mais scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Dúvidas e novidades: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licença

Gratuito e de código aberto, MIT (veja `LICENSE`). Fontes: SIL OFL 1.1, detalhes em `THIRD_PARTY_LICENSES.md`.
