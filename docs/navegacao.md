# Navegação do aplicativo

A navegação segue o protótipo de alta fidelidade e a seção "Navegação" de [`justificativas.md`](justificativas.md#4-navegação). No código, ela fica em `app/lib/core/router/`, com o pacote `go_router`.

## Fluxo entre as telas

```mermaid
flowchart TD
    Entrar["Entrada<br/>(só o nome, na primeira vez)"] -- Entrar --> Mapa

    subgraph Menu["Menu inferior (4 abas)"]
        Mapa["Mapa<br/>(tela inicial)"]
        Relatos["Meus relatos"]
        Ar["Qualidade do ar"]
        Dicas["Orientações<br/>(dicas respiratórias)"]
    end

    Mapa -- "Estou vendo fumaça" --> Relatar["Relato<br/>foto, localização e descrição"]
    Relatar -- enviar --> Relatos

    Mapa & Relatos & Ar & Dicas -- sino --> Alertas["Alertas recebidos"]
    Mapa & Relatos & Ar & Dicas -- ajustes --> Config["Configurações<br/>localização, som e vibração"]
    Config -- "ligar a localização" --> Permissao
    Config -- Sair --> Entrar["Explicação da localização<br/>antes do pedido do celular"]

    Notificacao(["Notificação de alerta"]) -.-> Alertas
    Foco(["Foco a até 10 km"]) -.-> Alerta["Alerta de proximidade<br/>distância, risco e horário"]
    Alerta -- "Ver no mapa" --> Mapa
    Alerta -- "Como me proteger" --> Dicas
```

## Rotas

| Rota | Tela | Tipo | Issue que implementa |
|---|---|---|---|
| `/entrar` | Entrada com o nome, obrigatório. Aparece até a pessoa entrar e volta quando ela sai | Tela cheia, sem menu | #9 |
| `/mapa` | Home: card de qualidade do ar (#10), focos perto de você no mapa ou em lista (#11 e #16) e o botão "Estou vendo fumaça" | Aba (inicial) | #10 e #11 |
| `/relatos` | Meus relatos | Aba | #14 |
| `/qualidade-ar` | Qualidade do ar: índice, nível, escala, o que fazer agora e o atalho para as orientações. Atualiza a cada 5 minutos | Aba | #17 |
| `/dicas` | Orientações (dicas respiratórias) | Aba | #13 |
| `/relatar` | Relato de fumaça | Por cima do menu | #12 |
| `/alertas` | Alertas recebidos | Por cima do menu | #14 |
| `/configuracoes` | Configurações, com o nome e o botão "Sair" | Por cima do menu | #20 |
| `/permissao-localizacao` | Explicação da localização, antes do pedido do celular | Por cima do menu | #20 |
| `/alerta/:focoId` | Alerta de proximidade, aberto sozinho quando surge um foco perto | Por cima do menu | #21 |

* **Abas:** ficam no menu fixo embaixo, ao alcance do polegar. Cada aba guarda a própria pilha de telas, e tocar na aba atual volta para o início dela.
* **Telas por cima do menu:** abrem com `context.push(...)` e têm botão de voltar. O relato esconde o menu para a pessoa focar no envio.
* **Alerta de proximidade em 2 toques:** tocar na notificação (ou no sino do topo da Home) abre os alertas, e tocar no alerta abre o mapa. A ligação com a notificação é da issue #22.
* **Entrada com o nome (#9):** sem nome salvo, o roteador manda qualquer rota para `/entrar`. Depois de entrar, `/entrar` leva para o mapa. O nome fica só no celular e não vai nos relatos, que continuam anônimos. A decisão está em `justificativas.md`.

As constantes das rotas ficam em `core/router/rotas.dart`. Use sempre essas constantes, nunca o texto do caminho.

## Tema

O tema fica em `app/lib/core/theme/`:

* `app_colors.dart`: a paleta de `justificativas.md` e o gradiente laranja → vermelho do mapa de calor.
* `app_theme.dart`: o tema claro de alto contraste. O app usa só o tema claro, que é o mais legível sob o sol.

Os testes em `test/core/theme/` garantem o contraste mínimo da WCAG (4,5:1, e 7:1 no texto principal) e a altura dos botões. Ao mudar uma cor, rode os testes.

A fonte **Manrope** do protótipo fica em `app/assets/fonts/`, nos pesos 400, 500, 600, 700 e 800, e vai junto com o app. Assim ela funciona offline, sem baixar nada da internet. Os arquivos vêm do repositório oficial [googlefonts/manrope](https://github.com/googlefonts/manrope) e usam a licença SIL Open Font License, que está em `app/assets/fonts/OFL.txt`.
