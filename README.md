# Lig 4 / Connect 4 — Flutter Android

Aplicativo Android plenamente funcional do clássico **Lig 4 (Connect 4)**, onde o
jogador humano (vermelho) enfrenta uma CPU (azul) em um tabuleiro de **7 colunas por
6 linhas**. O jogo reconhece vitória/empate, mantém um placar persistente e oferece
temas claro e escuro seguindo as referências visuais do projeto.

---

## Regras do jogo

- Tabuleiro de **7 colunas × 6 linhas** (42 posições), com a ficha caindo na linha
  mais baixa disponível da coluna escolhida.
- O **humano usa vermelho e começa** a partida; a **CPU usa azul**.
- Os jogadores alternam turnos após cada jogada válida.
- Uma **coluna cheia** rejeita a jogada e **não altera o turno**.
- A partida termina quando alguém alinha **4 fichas** na horizontal, vertical ou em
  qualquer diagonal.
- Se as **42 posições** forem preenchidas sem vencedor, a partida termina em **empate**.
- Partidas encerradas **não aceitam novas jogadas**.
- Vitórias são contabilizadas **uma única vez**; empates **não alteram** o placar.
- "Reiniciar partida" **preserva o placar**; "Zerar placar" reinicia a partida e
  **zera o placar** de ambos os jogadores.

---

## Funcionalidades implementadas

- Tabuleiro 7×6 responsivo, com numeração das colunas de 1 a 7.
- Alternância de turno com bloqueio de jogadas durante o processamento da CPU.
- Detecção confiável de vitória nas quatro direções e de empate.
- CPU com minimax + poda alfa-beta que:
  - vence imediatamente quando há oportunidade;
  - bloqueia a vitória imediata do humano;
  - valoriza colunas centrais e ameaças futuras;
  - usa a mesma validação de jogada do humano.
- Placar separado ("Você" × "Máquina"), contado uma vez por partida.
- Persistência local do placar com `SharedPreferences`, restaurado na abertura.
- Mensagens claras de "Você venceu!", "Máquina venceu!" e "Empate!".
- Botões "Reiniciar partida" e "Zerar placar".
- Temas **claro** e **escuro** com `ThemeMode.system`.
- Callback/timer da CPU cancelado ou ignorado ao reiniciar/zerar o placar, sem
  atualizar uma partida descartada.

---

## Stack e dependências

- **Flutter 3.50.2** / **Dart 3.14.2** (Material 3).
- [`provider`](https://pub.dev/packages/provider) — injeção do `ChangeNotifier`.
- [`shared_preferences`](https://pub.dev/packages/shared_preferences) — persistência do placar.
- `material_ui` — biblioteca Material usada pelo Flutter 3.50 (substitui o import
  `package:flutter/material.dart`, que está marcado como obsoleto nessa versão).
- `flutter_lints` — regras de lint do analyzer.

---

## Arquitetura

Separação simples e testável: regras de jogo puras, estado observável e UI em widgets.

```
lib/
├── main.dart                     # App, injeção do controller e temas
├── models/
│   ├── player_color.dart         # Enum PlayerColor { red, blue }
│   └── cell_state.dart           # Enum CellState { empty, red, blue }
├── game/
│   ├── connect_four_game.dart    # Regras puras: jogada, vitória, empate, reset, clone
│   └── cpu_player.dart           # Minimax com poda alfa-beta e heurística
├── controllers/
│   └── game_controller.dart      # ChangeNotifier: turnos, CPU, placar, timers
├── screens/
│   └── game_screen.dart          # Tela principal
├── theme/
│   └── game_theme.dart           # Cores (ThemeExtension) e ThemeData claro/escuro
└── widgets/
    ├── game_header.dart          # Cabeçalho "SOLO / VS. MÁQUINA" + título + discos
    ├── score_board.dart          # Cartão do placar
    ├── turn_indicator.dart       # Indicador de turno
    ├── game_board.dart           # Grade 7×6 responsiva e tocável
    ├── game_disc.dart            # Disco (vazio/vermelho/azul)
    └── game_over_banner.dart     # Banner de fim de partida
```

### Decisões de implementação

- **Fonte única de estado**: `ConnectFourGame` concentra as regras; o
  `GameController` apenas orquestra turno, CPU, placar e persistência. A UI não
  contém regras de vitória ou posicionamento de fichas.
- **CPU assíncrona**: após a jogada humana há um atraso curto e, durante o
  processamento, novas jogadas são rejeitadas (`canHumanPlay == false`).
- **Proteção contra partidas descartadas**: um contador de geração invalida
  callbacks pendentes da CPU quando uma nova partida começa; timers são cancelados
  no `newGame` e no `dispose`.
- **Minimax com clones**: cada simulação opera em uma cópia do jogo
  (`ConnectFourGame.clone()`), sem mutar o estado real.
- **Placar idempotente**: uma flag garante que o resultado é contabilizado apenas
  uma vez por partida.
- **Cores centralizadas**: `GameColors` (um `ThemeExtension`) define todas as cores
  do jogo para os temas claro e escuro.

---

## Como executar

Pré-requisitos: Flutter SDK instalado, Android SDK configurado e um
dispositivo/emulador Android (ou apenas para build, o SDK + build-tools).

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d <id_do_dispositivo_android>
```

Gerar APKs:

```powershell
flutter build apk            # debug
flutter build apk --release  # release (assinado com chave de debug do template)
```

Artefatos gerados:

```
build/app/outputs/flutter-apk/app-debug.apk
build/app/outputs/flutter-apk/app-release.apk
```

> O APK de release atual usa a assinatura de debug configurada no template. Para
> publicação na Play Store, configure uma keystore de release em
> `android/app/build.gradle.kts`.

---

## Testes

A suíte cobre regras, CPU, controller e interface:

```
test/
├── game/
│   ├── connect_four_game_test.dart   # regras, vitórias H/V/diagonais, empate, reset, turno
│   └── cpu_player_test.dart          # vitória/bloqueio imediatos, coluna válida, centro
├── controllers/
│   └── game_controller_test.dart     # turno, placar, vitória, CPU, persistência
└── widgets/
    └── game_screen_test.dart         # placar inicial, turno, botões, vitória, empate
```

Executar:

```powershell
flutter test
```

Cobertura funcional principal:

- ficha cai na linha mais baixa disponível;
- coluna cheia rejeita a jogada;
- jogada inválida não muda o turno;
- vitória horizontal, vertical e nas duas diagonais;
- empate após 42 jogadas sem vencedor;
- reinício limpa o tabuleiro sem zerar o placar;
- "Zerar placar" reinicia o tabuleiro, zera e persiste o placar;
- CPU vence imediatamente e bloqueia vitória imediata do humano;
- CPU só escolhe coluna não cheia;
- indicador de turno e mensagens de fim de jogo na UI.

---

## Placar e persistência

- Chaves persistidas: `humanScore` e `cpuScore`.
- O placar é restaurado ao abrir o aplicativo e salvo ao término de cada partida.
- Empates não alteram o placar.
- Reiniciar a partida não apaga o placar; "Zerar placar" apaga e persiste os zeros.

---

## Temas e acessibilidade

- **Tema claro**: fundo claro, cabeçalho escuro, tabuleiro claro com borda e cartões
  com destaque.
- **Tema escuro**: fundo azul profundo, tabuleiro azul escuro e acentos dourados.
- Seleção automática conforme o tema do sistema (`ThemeMode.system`).
- Discos com contraste, células circulares e área de toque por coluna.
- `Semantics` em colunas e controles relevantes; rótulos úteis para ações.
- Layout em retrato (activity fixada em `portrait`), sem overflow em telas comuns.

---

## Validação realizada

- `dart format .`
- `flutter analyze` — sem problemas
- `flutter test` — 30 testes passando
- `flutter build apk --debug` — OK
- `flutter build apk --release` — OK (42,5 MB)

A execução em dispositivo/emulador Android deve ser feita instalando um dos APKs
gerados ou via `flutter run -d <id>` em um ambiente com dispositivo conectado.
