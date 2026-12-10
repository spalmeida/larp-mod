# larp-mod

Menu de modificações dentro do jogo para o **larp** (single-player, offline).

## Instalar e jogar

1. Coloque `start-mod.bat` na mesma pasta do `Iniciar-Larp.bat` (a que tem a pasta `Larp`).
2. Dê dois cliques em `start-mod.bat`. Ele baixa ou atualiza este repositório, instala o mod em `Larp\bin` e abre o jogo pelo `Iniciar-Larp.bat`.

O repositório é privado. Na primeira vez, o Git pede o login do GitHub.

## Abrir o menu

| Teclado | Controle |
|---|---|
| **F11** | **RB + D-pad Esquerda** |

O menu inteiro funciona no controle: D-pad navega, **A** confirma, **B** volta e o D-pad para os lados ajusta valores.

## Categorias

- **Jogador:** Modo Deus, proteções, super pulo, corrida rápida, noclip, nível de procurado, dinheiro.
- **Personagem:** roupas e guarda-roupa, virar qualquer NPC, troca Jason/Lucia, animações e emotes.
- **Veículos:** criar veículos, reparo, turbo, nitro, sirenes e luzes, peças, opções de criação.
- **Armas:** pegar armas, kits, munição infinita, armas divertidas.
- **Teleporte:** waypoint, locais famosos, pontos do mapa, favoritos, desfazer.
- **Mundo:** clima, horário, câmera lenta, mar, efeitos visuais, tráfego e população.
- **NPCs e objetos:** guarda-costas, criar objetos, telecinese.
- **Câmera:** primeira pessoa, câmera livre e modo foto.
- **HUD e interface:** esconder HUD e minimapa, pausar.
- **Kits salvos**, **Perfis** e **Configurações**.

## Perfis

Em **Perfis** você salva tudo o que está ligado com um nome e troca entre variações quando quiser. O perfil ativo volta sozinho na próxima vez que o jogo abrir. **Voltar ao padrão** desliga tudo e restaura os valores de fábrica, sem apagar os perfis salvos.

Os perfis ficam em `%LOCALAPPDATA%\larp-mod\perfis`.

## Compilar

Requer Visual Studio 2022 (ou Build Tools) com C++ x64 e CMake 3.24+.

```powershell
powershell -ExecutionPolicy Bypass -File tools\build.ps1     # compila e atualiza dist\bin
powershell -ExecutionPolicy Bypass -File tools\preview.ps1   # imagens do menu sem abrir o jogo
python tools\gen_i18n.py                                     # regenera as traduções (tools\i18n)
```

## Arquivos instalados em `Larp\bin`

`xinput1_4.dll`, `larp-mod-core.dll`, `larp-mod.ini`, `plugins\larp-mod.asi`, `profiles\`, `licenses\`.
Para desinstalar, apague esses arquivos.

## Licença

MIT. Veja `LICENSE`.
