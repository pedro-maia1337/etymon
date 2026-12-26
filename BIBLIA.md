# Bíblia do aplicativo: etymon

Fonte única da verdade sobre o produto. Vale para design (Paper) e para código (Flutter).

- **Versão:** 1.17, de 24 de dezembro de 2026
- **Nome do app:** etymon, sempre em minúsculas. Como desenho, em T1, na imagem compartilhada e no ícone, o "e" vira o épsilon grego: εtymon. Em textos, no nome embaixo do ícone e no leitor de tela, é sempre "etymon". As referências visuais ainda mostram T1 e a imagem com "e"
- **Conteúdo:** `palavras.json`, na mesma pasta deste arquivo
- **Referência visual:** `design/referencia.html` (tema claro) e `design/referencia-escuro.html` (tema escuro), para abrir no navegador, cada uma com sua imagem `.png`. As telas de F10 a F14 estão em `design/novidades.html`, nos dois temas
- **Desenhos das categorias:** `design/icones/temas` e `design/icones/origens`, em SVG, com o `id` da categoria no nome. O marcador de T4 vazio é `design/icones/marcador.svg`
- **Ícone do app:** `design/icones/app.svg` e `app.png`

## 0. Como usar este documento (leia primeiro, Claude Code)

1. Se algo pedido no chat contrariar este documento, avise e pergunte antes de seguir. Se a mudança for aprovada, atualize este arquivo na mesma hora.
2. Não invente telas, funções, abas, botões ou textos. O que não está aqui não existe.
3. Use sempre os códigos (T2, C5, F4) em nomes de artboards, camadas e conversas.
4. Use conteúdo real de `palavras.json`. Nunca use lorem ipsum nem escreva etimologias.
5. Se houver a pasta `referencias/`, as imagens servem só para o que está escrito em `referencias/REFERENCIAS.md`. Se uma imagem contrariar esta bíblia, vale a bíblia.
6. `design/referencia.html` e `design/referencia-escuro.html` mostram a direção visual aprovada (D10 a D17), com as telas da estreia; `design/novidades.html` mostra a de D24 a D28. Busca e favoritar funcionam nelas. Use-as para conferir aparência e comportamento. Se elas contrariarem esta bíblia, vale a bíblia. O código delas é de estudo: não o porte linha a linha para o Flutter.
7. Itens marcados com **[P]** são propostas ainda não confirmadas pelo dono do produto. Valem até que ele diga o contrário (lista na seção 11).

## 1. O produto

Um app de celular que mostra, a cada dia, a etimologia de uma palavra da língua portuguesa, dentro do app e em widgets na tela inicial e na tela de bloqueio.

- **Para quem:** falantes de português do Brasil que gostam de palavras, livros e história.
- **Promessa:** abrir o celular e aprender de onde vem uma palavra, em menos de um minuto.
- **Princípios:** uma palavra por vez; leitura antes de tudo; funciona sem internet; nada pede atenção à força.
- **Plataformas:** Android e iOS, em Flutter, com widgets nativos (Jetpack Glance e WidgetKit). Só celular, só na vertical.
- **Idioma da interface:** português do Brasil.

### Fora do produto

Login, anúncios, comentários, pontuação, sequência de dias, ranking e qualquer tela de "assine já".

## 2. Funcionalidades

| Código | Funcionalidade | Regra principal |
|---|---|---|
| F1 | Palavra do dia | Igual para todos, offline |
| F2 | Widget na tela inicial | Troca à meia-noite, no horário do aparelho |
| F3 | Léxico | Todas as palavras já liberadas |
| F4 | Favoritos | Guardados só no aparelho |
| F5 | Busca | Só nas palavras já liberadas |
| F6 | Compartilhar | Imagem (F14) ou texto simples, pelo menu do sistema |
| F7 | Notificação diária | Opcional, desligada por padrão. Sai às 8:00, pelo relógio e fuso do celular |
| F8 | Tema | Claro, escuro ou do sistema |
| F9 | Explorar por categoria | Por tema e por origem |
| F10 | Palavras que se ligam | Relacionadas já liberadas abrem T5; a família reúne as palavras de uma raiz |
| F11 | A palavra se revela | A letra se forma nos sulcos, uma vez por dia, em T2 |
| F12 | Mapa das origens | As origens em um mapa feito de sulcos |
| F13 | Abrir ao acaso | Sorteia uma palavra já liberada |
| F14 | Compartilhar como imagem | Vertical ou quadrada; o texto simples continua |
| F15 | Widget na tela de bloqueio | Transparente, só com palavra e resumo. Troca como F2 |

**Para depois, não desenhar agora:** filtro comum/literária, palavras novas sem atualizar o app.

## 3. Regras de negócio

### 3.1 Liberação das palavras

- O arquivo tem 695 palavras, na ordem de publicação. O campo `id` é a posição.
- **Lançamento:** 24 de dezembro de 2026.
- No dia do lançamento já estão liberadas 330 palavras, 30 de cada tema: as posições 1 a 31 e as 299 do fim do arquivo, 397 a 695. A 31, **saudade**, é a palavra do dia da estreia.
- A cada dia, libera-se mais uma, da posição 32 à 396. São 365 dias de palavras novas, até 24 de dezembro de 2027.
- A sequência é circular: antes da posição 1 vem a 695. Por isso as do fim do arquivo contam como anteriores à estreia.

```
dias        = dias inteiros desde o lançamento, na data local do aparelho
posicaoHoje = ((30 + dias) mod total) + 1
liberadas   = mínimo(330 + dias, total)
```

- A partir de 25 de dezembro de 2027, com todas liberadas, a palavra do dia vem das posições 397 a 695. Depois da 695, a sequência recomeça do início.
- App e widget usam a mesma conta e os mesmos dados. Nunca podem mostrar palavras diferentes.
- **[P]** Data exibida nas palavras: a posição 31 tem a data do lançamento, a 30 tem a véspera, e assim por diante, até a 397, em 29 de janeiro de 2026.

### 3.2 Palavras futuras

- Ficam totalmente ocultas: não aparecem em lista, busca, categoria nem contagem.
- Em "Relacionadas" e em T9, a palavra que já foi liberada abre T5. A que ainda não foi, ou que não existe no arquivo, é só texto, sem nada que as diferencie.

### 3.3 Categorias

- Cada palavra tem um só tema e um só grupo de origem.
- A quantidade aparece só nos temas, em T7, e no topo de T8. É sempre a de palavras **liberadas**.
- Categoria sem palavra liberada não aparece.

### 3.4 Busca

Procura em `palavra` e `etimo`. Ignora acentos e maiúsculas. Atualiza a lista enquanto a pessoa digita.

### 3.6 Famílias

- Uma família é uma raiz e as palavras que vêm dela. Fica em `familias`, em `palavras.json`.
- Só entra parentesco que já esteja escrito na história de uma das palavras. Mesmo étimo escrito não basta: *sal* e *sala* não são parentes.
- "Ver a família" aparece só nas palavras que têm uma. O app estreia com três raízes, phérein, portus e fatum, e cresce aos poucos.

### 3.7 Revelação da palavra do dia

- Acontece na primeira vez, em cada dia, em que T2 está à vista. O dia fica guardado no aparelho.
- Com o movimento reduzido, a letra aparece pronta.

### 3.8 Ao acaso

O sorteio inclui todas as palavras liberadas, menos a que está na tela.

### 3.5 Texto compartilhado

```
{palavra} ({classe})
{resumo}

{historia}

etymon
```

## 4. Dados

Raiz de `palavras.json`: `versao`, `idioma`, `temas[]`, `grupos_origem[]`, `palavras[]`, `familias[]`. Os nomes visíveis das categorias ficam em `temas` e `grupos_origem`; cada palavra guarda só o `id` da categoria.

| Campo | Uso na tela | Observação |
|---|---|---|
| `id` | Número da palavra, em romanos | 1 a 695 |
| `palavra` | Título | Até 13 letras |
| `classe` | Linha de metadados | Ex.: substantivo feminino |
| `registro` | Não aparece | `comum` ou `literario` |
| `tema` | Categoria, tocável | |
| `significado` | Definição | Até 91 caracteres |
| `origem` | Não aparece | Detalhe fino da língua |
| `grupo_origem` | Categoria, tocável | |
| `etimo` | Palavra de origem | Pode ser nulo: ocultar a linha |
| `resumo` | Frase curta, usada no widget e nas listas | Até 53 caracteres |
| `historia` | Texto principal | Até 463 caracteres |
| `relacionadas` | Lista de palavras | Pode estar vazia: ocultar a seção inteira |
| `certeza` | Não aparece | Só controle interno do conteúdo |
| `fonte_etimo` | Não aparece na palavra | Créditos em T6 |
| `revisado` | Não aparece | Sete estão `false` e precisam ser resolvidas: ver "Em aberto", na seção 11 |

Cada família tem `raiz`, `lingua` ("do grego"), `sentido` (com aspas simples) e `palavras`, na ordem da tela. As que estão no arquivo são escritas como em `palavra`.

### Temas e quantidade no dia do lançamento

| `id` | Nome na tela | Liberadas | Total |
|---|---|---|---|
| `mesa` | À mesa | 30 | 75 |
| `corpo` | Da cabeça aos pés | 30 | 55 |
| `natureza` | Céu, mar e bicho | 30 | 61 |
| `casa` | Coisas de casa | 30 | 58 |
| `viagem` | Pé na estrada | 30 | 54 |
| `tempo` | O passar dos dias | 30 | 57 |
| `sentimentos` | Por dentro da gente | 30 | 73 |
| `mitos` | Deuses e assombros | 30 | 71 |
| `linguagem` | Verso e prosa | 30 | 71 |
| `ideias` | Ideias e descobertas | 30 | 57 |
| `sociedade` | Vida em comum | 30 | 63 |

### Origens e quantidade no dia do lançamento

| `id` | Nome na tela | Liberadas | Total |
|---|---|---|---|
| `latim` | Latim | 133 | 298 |
| `grego` | Grego | 78 | 181 |
| `arabe` | Árabe | 15 | 46 |
| `europeias` | Outras línguas europeias | 41 | 70 |
| `indigenas` | Indígenas das Américas | 18 | 34 |
| `africanas` | Africanas | 15 | 24 |
| `asiaticas` | Asiáticas e hebraico | 17 | 24 |
| `outras` | Lugares e origem incerta | 13 | 18 |

## 5. Mapa de navegação

```mermaid
flowchart TD
  W[C11 e C12 Widget] --> T2
  N[Notificação] --> T2
  T1[T1 Boas-vindas] --> T2[T2 Hoje]
  T1 -.guia.-> C9[C9 Guia do widget]
  T2 --> T6[T6 Ajustes]
  T6 -.guia.-> C9
  T2 <--> T3[T3 Léxico]
  T3 <--> T7[T7 Categorias]
  T7 <--> T4[T4 Favoritos]
  T3 --> T5[T5 Detalhe da palavra]
  T4 --> T5
  T7 --> T8[T8 Palavras da categoria]
  T8 --> T5
  T2 -.toque em tema ou origem.-> T8
  T5 -.toque em tema ou origem.-> T8
  T2 -.relacionada.-> T5
  T5 -.relacionada.-> T5
  T2 -.família.-> T9[T9 Família]
  T5 -.família.-> T9
  T9 --> T5
  T7 --> T10[T10 Mapa das origens]
  T10 --> T5
  T10 --> T8
  T3 -.ao acaso.-> T5
```

- **Abas (C1), nesta ordem:** Hoje, Léxico, Categorias, Favoritos. Qualquer aba leva a qualquer outra pelo toque em C1. Deslizar para os lados passa à aba vizinha e para nas pontas.
- **C1 aparece em** T2, T3, T4 e T7. **Não aparece em** T1, T5, T6, T8, T9 e T10, que têm botão de voltar (exceto T1).
- Ao voltar, a lista mantém a posição e a busca.

## 6. Telas

### T1 Boas-vindas

- **Quando:** só na primeira abertura.
- **Objetivo:** explicar o app em uma frase e oferecer o widget.
- **Conteúdo, em ordem:** nome do app; frase; prévia do widget C11 com a palavra do dia; ação principal; ação secundária.
- **Textos:** "Uma palavra por dia, e a história que ela carrega." / "Adicionar widget" / "Agora não"
- **Ações:** "Adicionar widget" abre o pedido do sistema no Android ou o guia C9 no iOS, e depois T2. "Agora não" vai para T2.

### T2 Hoje

- **Objetivo:** ler a palavra do dia. É a tela mais importante do app.
- **Conteúdo, em ordem:** campo verde com data, C2, letra inscrita e o começo de C3 (itens 1 a 3); C5 na borda do campo; restante de C3; C1.
- **Estados:** padrão; revelando (3.7); favoritada; tema escuro.
- **Rolagem:** palavra, resumo e significado cabem na primeira dobra. O resto rola.

### T3 Léxico

- **Objetivo:** reencontrar palavras anteriores.
- **Conteúdo, em ordem:** título "Léxico"; C7 com o botão "Abrir ao acaso" à direita; lista de C6 da mais recente para a mais antiga, com a de hoje no topo.
- **Estados:** padrão; buscando; sem resultado (C8).
- **Ação:** toque em C6 abre T5.

### T4 Favoritos

- **Objetivo:** rever as palavras guardadas.
- **Conteúdo, em ordem:** título "Favoritos"; lista de C6, da favoritada mais recente para a mais antiga.
- **Estados:** com itens; vazio (C8).
- **Ação:** toque em C6 abre T5. Para remover, usa-se C5 em T5.

### T5 Detalhe da palavra

- **Objetivo:** ler uma palavra que não é a de hoje.
- **Conteúdo, em ordem:** como T2, com voltar e data no lugar de data e C2.
- **Diferença para T2:** tem voltar, não tem C2 nem C1.
- **Estados:** padrão; favoritada; ao acaso.
- **Ao acaso:** no lugar da data, "Ao acaso"; à esquerda de C5, a cápsula "Outra", que sorteia de novo. Voltar leva a T3.

### T6 Ajustes

- **Conteúdo, em ordem, com C10:**
  1. **Aparência:** Sistema, Claro ou Escuro, em uma folha inferior
  2. **Notificação diária:** só liga e desliga. A pessoa não escolhe o horário
  3. **Widget:** "Como adicionar o widget", que abre C9
  4. **Sobre:** versão e créditos
- **Créditos:** "Etimologias conferidas com o Wiktionary (CC BY-SA) e o Online Etymology Dictionary."
- **Permissão negada:** a chave volta para desligada, com o texto "As notificações estão bloqueadas nos ajustes do celular." e o botão "Abrir ajustes".

### T7 Categorias

- **Objetivo:** explorar por assunto ou por origem.
- **Conteúdo, em ordem:** título "Categorias"; grupo "Tema" com C13 em blocos; grupo "Origem", dentro de um campo verde, com "Abrir o mapa", o mapa e C13 em linhas. Tudo em uma única rolagem, na ordem das tabelas da seção 4.
- **Ação:** toque em C13 abre T8. "Abrir o mapa" e o toque no mapa abrem T10.

### T8 Palavras da categoria

- **Conteúdo, em ordem:** voltar; nome da categoria; quantidade ("4 palavras"); lista de C6, da mais recente para a mais antiga.
- **Ação:** toque em C6 abre T5.

### T9 Família

- **Objetivo:** ver que palavras diferentes nasceram da mesma raiz.
- **Conteúdo, em ordem:** voltar e "Família"; raiz; língua e sentido; os sulcos que descem da raiz e se dividem até cada palavra, com palavra e resumo.
- **Ação:** toque em uma palavra liberada abre T5. A palavra de onde a pessoa veio leva um interponto, e o toque nela volta.

### T10 Mapa das origens

- **Objetivo:** ver de onde no mundo vêm as palavras.
- **Conteúdo, em ordem:** voltar e "Categorias"; título "Origens"; mapa; origens com C13 em linhas e a quantidade.
- **Origem escolhida:** voltar e quantidade; nome da origem; mapa aproximado; as três palavras mais recentes com C14; "Ver as 78 palavras", que abre T8.
- **Ação:** toque em uma linha, ou na região do mapa, escolhe a origem. Voltar desfaz a escolha; sem escolha, sai da tela.
- "Lugares e origem incerta" não tem região: o mapa mostra o mundo inteiro.

## 7. Componentes

São 14. O código C4 foi retirado e não deve ser reutilizado; os outros não mudam de número.

| Código | Componente | Partes | Estados | Onde |
|---|---|---|---|---|
| C1 | Navegação | 4 itens com ícone e nome | ativo, inativo | T2, T3, T4, T7 |
| C2 | Botão de ajustes | ícone | normal, pressionado | T2 |
| C3 | Conteúdo da palavra | ver abaixo | com e sem étimo, com e sem relacionadas | T2, T5 |
| C5 | Ações | cápsula com Favoritar (ícone e nome) e Compartilhar (só ícone) | favoritada, não favoritada | T2, T5 |
| C6 | Item de lista | palavra, resumo, data | normal, pressionado | T3, T4, T8 |
| C7 | Campo de busca | cápsula com ícone, texto, limpar | vazio, em foco, preenchido | T3 |
| C8 | Estado vazio | título, orientação | sem favoritos, sem resultado | T3, T4 |
| C9 | Guia do widget | folha inferior com 3 passos | Android, iOS | T1, T6 |
| C10 | Linha de ajuste | nome, valor ou controle | escolha, chave, link | T6 |
| C11 | Widget pequeno | palavra, resumo | claro, escuro | tela inicial, T1 |
| C12 | Widget médio | palavra, classe, resumo, significado | claro, escuro | tela inicial |
| C13 | Item de categoria | tema: figura, nome, quantidade; origem: ícone, nome | normal, pressionado | T7, T10 |
| C14 | Palavra ligada | palavra, resumo, seta | normal, pressionado | T2, T5, T10 |
| C15 | Folha de compartilhar | prévia, formato, duas ações | vertical, quadrado | T2, T5 |
| C16 | Widget da tela de bloqueio | palavra, resumo | iOS, Android | tela de bloqueio |

### C3, ordem interna

1. Número em romanos (ex.: XXXI)
2. **Palavra**
3. Classe
4. Resumo, em itálico
5. Significado
6. Étimo, se houver
7. História
8. Relacionadas, se houver
9. Tema e origem, ambos tocáveis

Detalhes de forma:

- **Itens 1 a 3**, dentro do campo verde, abaixo da letra inscrita: número em `leitura`, cor `pastel`; palavra em `palavra`, cor `sobreVerde`; classe em `meta`, cor `pastel`
- **Itens 4 a 9**, sobre `fundo`
- **Étimo:** estilo `etimo`, cor `verde`, sem rótulo
- **Relacionadas:** rótulo "Relacionadas" em `meta`; as liberadas com C14, uma por linha; as outras em `leitura`, separadas por interponto; "Ver a família de {raiz}" em `verde`, com seta, se houver
- **Data em T2:** "Sexta-feira, 1º de janeiro", sem o ano

### Detalhes de forma dos demais componentes

- **C1:** fixa na base da tela. Ativa em `verde`, com um interponto abaixo do nome; inativas em `textoSuave`. Hoje é a exceção: no lugar do ícone, uma ficha de 52 × 32, cantos de 10, fundo `campo`, com a inicial da palavra do dia nas caneluras; o nome fica sempre em `verde`, e só o interponto mostra que está ativa
- **C5:** cápsula de 52 de altura, fundo `texto`, conteúdo em `sobreVerde`. Fica à direita, metade sobre o campo verde e metade sobre a página. Ao rolar, para 16 acima de C1 (em T5, 16 acima da área do sistema). Favoritada: marcador cheio em `pastel` e nome "Favoritada". O fim da página tem 100 de folga para a cápsula não cobrir tema e origem
- **C6:** palavra e data na mesma linha, data à direita; resumo abaixo; divisória no fim
- **C7:** cápsula de 52 de altura, dentro do campo verde. Vazia: fundo `pastel` a 16%, texto "Buscar uma palavra" em `superficie`. Em foco ou preenchida: fundo `superficie`, ícone em `verde`, texto em `texto`. Limpar aparece só quando há texto
- **Resultados da busca:** quantidade no alto da lista ("1 palavra", "4 palavras"); trecho encontrado em `verde` e sublinhado
- **C8:** título em `item`, orientação em `textoSuave`. Sem favoritos, a faixa de caneluras de T4 cresce e mostra o marcador de página (9.2)
- **C9:** folha em `superficie` sobre véu `texto` a 56%, com alça de 36 × 4 em `linha`. Título "Como adicionar o widget" em EB Garamond 32 / 38; passos separados por divisória, com número em EB Garamond 48 em `verde` e texto em Commissioner 16 / 24. Sem botão de fechar, fecha ao arrastar ou tocar fora
- **C10:** linha de 60 de altura, com divisória; nome à esquerda, valor ou controle à direita. Chave em cápsula de 52 × 32, com botão redondo de 24: ligada, fundo `verde` e botão `sobreVerde`; desligada, contorno e botão `controle`. O link leva uma seta para a direita
- **C10, escolha de aparência:** folha como a de C9, com título "Aparência" e uma linha de 60 por opção. A ativa fica em `verde`, peso 500, com um sinal de visto à direita. A escolha vale na hora; sem botão de confirmar
- **C10, permissão negada:** abaixo da chave desligada, texto em `textoSuave` e "Abrir ajustes" em cápsula de 52, fundo `texto`, conteúdo em `sobreVerde`
- **C11 e C12:** fundo `campo`. Em C11, letra inscrita no alto, em toda a largura; em C12, no canto superior direito
- **C13, tema:** bloco de 165 × 218, cantos de 16, em duas colunas com intervalo de 12. O primeiro ocupa a largura toda. Em cima, faixa de caneluras de 140 com a figura; embaixo, nome em EB Garamond 24 / 26 (32 / 36 no primeiro) e quantidade sobrescrita
- **C13, tons dos blocos no tema claro** (os do escuro estão em 9.4)**:** escuro (`texto`), verde (`campo`) e claro (`pastel`), só para dar ritmo; não identificam a categoria. Na ordem da seção 4: escuro, verde, claro, claro, escuro, verde, claro, claro, verde, escuro, claro. Figura em `pastel` nos blocos escuros e verdes, e em `verde` nos claros
- **C13, origem:** linha de 56 de altura, ícone de 24 em `pastel`, nome em EB Garamond 26 / 32 em `sobreVerde`, divisória em `pastel` a 24%. Sem quantidade em T7; em T10, a quantidade fica à direita, em `meta`
- **C14:** palavra em `item`, resumo em `resumoLista`, seta à direita em `verde`, divisória no fim
- **C15:** folha como a de C9, com título "Compartilhar"; prévia de 348 de altura (300 no quadrado); escolha "Vertical" ou "Quadrado" em cápsula de 52; "Compartilhar imagem" em cápsula de 52, fundo `texto`; "Só o texto" em `verde`
- **Abrir ao acaso:** botão redondo de 52, fundo `superficie` e livro aberto em `verde`, a 10 de C7. **Outra:** cápsula de 52 à esquerda, na altura de C5, fundo `pastel` do campo e texto do tema claro. Se não couber ao lado de C5, vira um botão de 48 no alto da página, à direita

### Detalhes de forma das telas

- **T1:** fundo `campo` na tela toda; nome em `sobreVerde`, frase em itálico em `pastel`. C11 aparece em um quadro `pastel` de 342 × 262, cantos de 16, com quatro quadrados em `fundo` no lugar dos ícones do celular. "Adicionar widget" em cápsula de 52, fundo `superficie`, texto em `verde`; "Agora não" só texto, com a mesma altura
- **T4, T6:** campo verde com título e faixa de 24. T6 tem voltar e não tem C1
- **T5:** voltar e data na primeira linha do campo verde; o resto é igual a T2
- **T8, tema:** voltar, faixa de caneluras com a figura do tema, nome e quantidade, tudo no campo verde, que cresce quando o nome ocupa duas linhas
- **T8, origem:** voltar, ícone da origem em 40 × 40, nome, quantidade e faixa de 24. T8 não tem C1
- **T9:** fundo `campo` na tela toda. Palavra liberada: feixe de cinco sulcos de 3 px, nome em EB Garamond 34 / 38. As outras: dois fios de 1 px, nome em 24 / 30, em `pastel`. Os sulcos descem em 0,8 segundo ao abrir
- **T10:** mapa em toda a largura, com 280 de altura (210 em T7) e 111 sulcos que se fecham nas bordas. Terra: barra de 30% do sulco, a 42%. Região com palavras: de 36% a 92% do sulco, conforme a quantidade; escolhida, 78%. O mapa se aproxima em 0,75 segundo. As regiões são aproximadas. Nomes com mais de 18 letras em 40 / 44

### Textos de C8

- **Sem favoritos:** "Nenhuma palavra guardada" / "Toque em Favoritar em uma palavra para encontrá-la aqui."
- **Sem resultado:** "Nada encontrado para "{busca}"" / "A busca inclui só as palavras já publicadas."

### Passos de C9

- **Android:** 1. Toque e segure um espaço vazio da tela inicial. 2. Toque em Widgets e procure etymon. 3. Arraste o widget para a tela.
- **iOS:** 1. Toque e segure um espaço vazio da tela inicial. 2. Toque em Editar e em Adicionar Widget. 3. Procure etymon e escolha o tamanho.

## 8. Fluxos do usuário

1. **Primeira vez:** abre o app → T1 → adiciona o widget ou toca em "Agora não" → T2
2. **Dia a dia:** vê o widget → toca → T2 → lê → favorita ou compartilha
3. **Rever:** T3 → busca ou rola → T5 → volta à mesma posição
4. **Favoritos:** T4 → T5 → remove, se quiser → volta
5. **Seguir uma palavra:** T5 → relacionada → T5, ou família → T9 → T5
6. **Notificação:** T2 → T6 → liga → permissão do sistema. No dia seguinte, o toque no aviso abre T2
7. **Explorar:** T7 → T8 → T5 → volta à lista, ou T7 → T10 → origem → T5
8. **Ao acaso:** T3 → "Abrir ao acaso" → T5 → "Outra"

**Texto da notificação [P]:** título "{palavra}", corpo "{resumo}".

## 9. Direção de design

### 9.1 Ideia: a letra inscrita

Uma página de livro clássico, com um campo verde no alto. A inicial da palavra surge enorme dentro das caneluras, só porque os sulcos engrossam. Cada palavra gera a sua própria imagem, feita só de tipografia. As únicas ilustrações do app são as 11 figuras dos temas e o marcador de página de T4 vazio, desenhados com a mesma técnica. A referência greco-romana vem da **tipografia, da proporção e de detalhes de inscrição**, não de ilustrações.

**Palavras-guia:** sereno, culto, preciso, arejado.

### 9.2 Três detalhes clássicos (e só estes)

1. **Numeração romana:** o número de cada palavra, como capítulo de livro. Datas e quantidades continuam em algarismos comuns, para leitura rápida.
2. **Interponto:** o sinal que separava palavras nas inscrições romanas, aqui em forma de triângulo com a ponta para baixo, de 6 a 7 px. Separa dados na mesma linha ("Por dentro da gente ▾ Latim") e marca a aba ativa. É desenhado, não digitado, e o leitor de tela o ignora.
3. **Caneluras:** linhas verticais finas, como os sulcos de uma coluna dórica, em toda a largura do campo verde. Aparecem **uma vez por tela, no máximo**: com a letra em T2, T5 e widgets; com figura em T8 de tema e em T4 vazio; como faixa de 24 na base do campo verde nas abas com título, em T6 e em T8 de origem. **Exceção:** em T7, cada bloco de tema e o mapa também têm as suas. Em T9 e T10, elas viram os ramos da família e o mapa.

#### Como desenhar as caneluras

Os sulcos se fecham nas bordas, como em um fuste visto de frente. Para largura `L` e `n` sulcos:

```
R       = (L / 2) / sen(77°)
borda_i = L / 2 + R × sen(−77° + 154° × i / n),  com i de 0 a n
fio     = linha de 1 px no centro de cada sulco, cor pastel a 32% (55% na faixa de 24)
barra   = 62% da largura do sulco, no centro, cor pastel, recortada pela letra
```

- **Letra:** primeira letra da palavra, em maiúscula, sem acento, EB Garamond 400, centralizada. Tamanho da fonte = altura da letra ÷ 0,65, ou menor, se for preciso para a letra inteira caber na faixa: a cauda do Q desce 0,248 do corpo, e a do J, 0,2
- **O leitor de tela ignora a letra e as caneluras**

| Onde | Sulcos | Altura da faixa | Altura da letra |
|---|---|---|---|
| T2 e T5 | 55 | 250, a partir de 100 do topo | 238 |
| Abas com título, T6 e T8 de origem | 55 | 24 | não tem |
| Bloco de tema | 35 (71 no primeiro) | 140 | figura em até 104 × 92 |
| T8 de tema | 55 | 160, a partir de 100 do topo | figura em até 150 × 124 |
| T4 vazio | 55 | 264, a partir de 168 do topo | marcador em até 150 × 168 |
| C11 | 33 | 54 | 38 |
| Ficha de Hoje em C1 | 11, engrossados até 74% | 32 | 25 |
| C12, faixa de 112 de largura | 27 | 76 | 54 |

#### Figuras dos temas e ícones das origens

- **Figuras:** ficam no lugar da letra, recortando as barras. Nos blocos de T7, cabem em 104 × 92; em T8, em 150 × 124. São centralizadas pelo contorno do desenho. No primeiro bloco, a figura fica centralizada sobre a coluna da direita
- **Temas:** À mesa, xícara; Da cabeça aos pés, pegada; Céu, mar e bicho, cauda de baleia; Coisas de casa, casa; Pé na estrada, veleiro; O passar dos dias, ampulheta; Por dentro da gente, coração dentro de coração; Deuses e assombros, coruja; Verso e prosa, aspas; Ideias e descobertas, chama; Vida em comum, duas pessoas
- **Origens:** Latim, arco romano; Grego, ômega; Árabe, estrela de oito pontas; Outras línguas europeias, aspas angulares; Indígenas das Américas, losangos; Africanas, círculos concêntricos; Asiáticas e hebraico, sol nascente; Lugares e origem incerta, marcador de lugar
- O leitor de tela ignora figuras e ícones, porque o nome está ao lado

### 9.3 Evitar

- Bustos, colunas, templos, louros, ânforas, pergaminho, mármore e dourado
- Faixa de meandro grego
- Letras que imitam o alfabeto grego
- Degradês, sombras fortes, vidro fosco, brilhos
- Cartões com borda em volta de tudo: separar com espaço e linhas finas
- Uma cor diferente por categoria
- Emojis

### 9.4 Cores

Contrastes calculados; os pares de texto abaixo passam de 4,5:1.

| Função | Claro | Escuro | Uso |
|---|---|---|---|
| `fundo` | `#EAF1E7` | `#141C17` | Fundo das telas |
| `superficie` | `#F6F9F4` | `#1C2620` | Folhas, campo de busca, widget |
| `pastel` | `#D5E3D0` | `#29372E` | Estado pressionado; letra inscrita, data e classe no campo verde |
| `linha` | `#BFD0BB` | `#3A4A40` | Divisórias e caneluras, só decoração |
| `controle` | `#6F8B75` | `#6F8A76` | Contorno de chave e campo |
| `campo` | `#3C5E47` | `#2F4D3A` | Campo verde do topo, grupo "Origem", T1 e widgets |
| `verde` | `#3C5E47` | `#A9C7AB` | Ícones ativos, étimo |
| `sobreVerde` | `#F6F9F4` | `#141C17` | Texto sobre `campo` e `verde` e sobre a cápsula C5 |
| `texto` | `#1E2B22` | `#E6EDE4` | Leitura; fundo da cápsula C5 |
| `textoSuave` | `#506056` | `#A6B6A9` | Classe, datas, resumo de lista |

A paleta é só de verdes. Não acrescente outra cor de destaque.

#### Exceções do tema escuro

Nestes lugares, o tema escuro não usa a cor da tabela. No claro, nada muda.

| Onde | Função | Escuro |
|---|---|---|
| Sobre `campo` | `pastel` (letra, figuras, caneluras, data, classe) | `#A9C7AB` |
| Sobre `campo` | `sobreVerde` | `#E6EDE4` |
| C5, favoritada | marcador cheio | `#3C5E47` |
| C7, vazia | texto | `#E6EDE4` |
| C13, bloco escuro | fundo; texto e figura | `#A9C7AB`; `#141C17` |
| C13, bloco claro | fundo; figura | `#1C2620`; `#A9C7AB` |
| T1, quadro do widget | fundo; quadrados | `#1C2620`; `#29372E` |
| T1, "Adicionar widget" | fundo; texto | `#E6EDE4`; `#141C17` |
| Véu das folhas | cor | `#080C09` a 68% |

### 9.5 Tipografia

- **EB Garamond:** palavra, resumo, significado, étimo, história e títulos de tela
- **Commissioner:** navegação, botões, datas, metadados, ajustes

As duas foram testadas com todos os textos de `palavras.json`, inclusive letras como ḗ, ṓ e ā. Só falta o ideograma 茶, no étimo de "chá", que usa a fonte do sistema. Não troque por Cormorant Garamond nem GFS Didot: faltam nelas letras que o conteúdo usa.

| Estilo | Fonte | Tamanho / linha | Peso | Uso |
|---|---|---|---|---|
| `palavra` | EB Garamond | de 64 a 108, linha de 1,02 | 400 | Palavra em C3: cresce até ocupar a largura |
| `titulo` | EB Garamond | 76 / 80 | 400 | Título de T3, T4, T6, T7, T8 |
| `tituloLongo` | EB Garamond | 56 / 58 | 400 | T8, em nomes com mais de 9 letras |
| `abertura` | EB Garamond | 48 / 52 | 400 | Nome do app em T1, números de C9 |
| `etimo` | EB Garamond | 32 / 38 | 400 | Étimo em C3 |
| `resumo` | EB Garamond itálico | 22 / 30 | 400 | Resumo em C3 |
| `item` | EB Garamond | 28 / 32 | 400 | Palavra em C6, título de C8 |
| `resumoLista` | EB Garamond itálico | 17 / 24 | 400 | Resumo em C6 |
| `leitura` | EB Garamond | 19 / 30 | 400 | Significado, história, relacionadas |
| `interface` | Commissioner | 16 / 24 | 400 e 500 | Botões, ajustes, busca |
| `meta` | Commissioner | 14 / 20 | 400 | Classe, data, rótulos, quantidade |
| `aba` | Commissioner | 12 / 16 | 500 | Nomes em C1 |

- A palavra sempre em minúsculas, como no dicionário, e em uma só linha. A mais larga é "serendipidade", com cerca de 338 px no menor tamanho, dentro dos 342 disponíveis. O campo verde de T2 e T5 tem sempre 568 de altura.
- Palavra com cauda (g, j, p, q, ç) sobe 13,45% do corpo em C3, para não tocar a classe. Entre a cauda e o texto de baixo ficam ao menos 6 px em C3.
- Títulos com entreletra de −1,5%.
- Texto alinhado à esquerda. Nada centralizado, exceto T1.
- Rótulos em caixa normal, sem maiúsculas espaçadas.

### 9.6 Espaço e forma

- Escala: 4, 8, 12, 16, 24, 32, 48, 64
- Margem lateral: 24. Largura de texto: até 342
- Espaço antes da palavra: 48 ou mais. Entre blocos de C3: 24
- Cantos: cápsula (metade da altura) em C5, C7, botões e chave de C10; 16 no topo das folhas, nos blocos de tema e no quadro de T1. O contorno dos widgets é o do sistema
- Divisória: 1 px, cor `linha`
- Área de toque: pelo menos 48 × 48

### 9.7 Ícones

De linha, traço de 1,5 px, 24 × 24, cantos retos. Um conjunto só em todo o app. **[P]** Hoje: ficha com a inicial do dia (7); Léxico: pilha de folhas; Categorias: lista com marcadores; Favoritos: marcador de página. O marcador de página também é o ícone de favoritar, cheio quando ativo. Ajustes: dois controles deslizantes. Compartilhar: seta curva para a direita. Voltar: seta para a esquerda. Buscar: lupa. Ao acaso: livro aberto. Limpar: xis.

### 9.8 Movimento

- Troca de tela: a padrão do sistema
- Favoritar: o marcador se preenche em 150 ms
- Revelação (3.7): os sulcos engrossam da esquerda para a direita, em 1,1 segundo. O texto já está pronto para ler
- Ao rolar T2 e T5, a letra afina junto com o dedo, até virar só sulco em 260 px
- Ao acaso: três letras passam pelos sulcos e a quarta fica, em 0,9 segundo; o nome aparece no fim
- Fora isso, nada se move sozinho. Respeitar a opção de reduzir movimento

### 9.9 Widgets

| | Área de desenho | Margem | Palavra | Resumo | Significado |
|---|---|---|---|---|---|
| C11 pequeno | 158 × 158 | 16 | 22 / 26 | itálico 14 / 18, até 3 linhas | não tem |
| C12 médio | 338 × 158 | 16 | 32 / 36 | itálico 15 / 20, 1 linha | 14 / 19, até 2 linhas |

Fundo `campo`, palavra em `sobreVerde`, resumo de C11 e classe em `pastel`. Em C12, a classe usa `meta`. O widget inteiro é uma única área de toque, que abre T2.

Seguem o tema do celular, não o de T6. No Android, a área varia com a tela inicial: o desenho cresce por igual, e em C11 a sobra de altura vai para a faixa da letra. No seletor do Android, chamam-se "Widget pequeno" e "Widget médio"; no iOS, "Palavra do dia".

#### C16, na tela de bloqueio

| | Área de desenho | Margem | Palavra | Resumo |
|---|---|---|---|---|
| iOS, retangular | a que o sistema der, perto de 160 × 72 | 0 | 26 / 30 | itálico 14 / 17, até 2 linhas |
| Android | 338 × 110, cresce por igual | 16 | 44 / 50 | itálico 19 / 24, até 2 linhas |

Sem fundo, sem letra inscrita, sem caneluras e sem classe: só texto, alinhado à esquerda e centralizado na altura. O toque abre T2.

- **iOS:** a partir do iOS 16. A cor é do sistema, que ajusta o tom ao papel de parede.
- **Android:** texto branco com sombra leve, igual nos dois temas. Só aparece nos celulares que aceitam widgets na tela de bloqueio. No seletor, chama-se "Tela de bloqueio".

### 9.9.1 Ícone do app

O "ε" de εtymon, em EB Garamond, inscrito em 19 sulcos. Fundo `campo` e letra em `pastel`, as cores do tema claro, iguais nos dois temas. O Android também tem a versão de uma cor só, para os ícones temáticos.

### 9.9.2 Imagem compartilhada

PNG de 1080 × 1920 ou 1080 × 1080, com as cores do tema claro nos dois temas: letra inscrita, palavra, resumo e "εtymon". Nada além disso.

### 9.10 Acessibilidade

- Texto do sistema ampliado até 200% sem cortar conteúdo; a palavra pode diminuir para caber
- Nenhuma informação só pela cor: favorito também muda de forma
- Ícones sem nome visível têm rótulo para leitor de tela
- O número romano é lido como número comum

## 10. Plano para o Paper

**Artboards de tela:** 390 × 844. Deixe livres 47 px no topo e 34 px na base, para as áreas do sistema. Quando o conteúdo rolar, aumente a altura do artboard e marque a dobra em 844.

**Nome dos artboards:** `T2 Hoje / padrão / claro`.

**Dia simulado:** 1º de janeiro de 2027, sexta-feira, como se fosse o lançamento. Vale só para os desenhos; a data real está na seção 3.1. Palavra do dia: `id` 31, saudade. Lista do Léxico, de cima para baixo: 31 saudade, 30 orangotango, 29 fado, 28 tangerina, 27 mágoa, 26 dilema, e assim por diante, com um dia a menos em cada uma.

**Situação em 24 de dezembro de 2026:** os artboards das etapas 1 a 3 são da direção anterior e precisam ser refeitos conforme D10 a D17. Todas as telas, nos dois temas, já têm desenho nas referências de `design/`.

### Ordem de criação

Pare ao fim de cada etapa e espere a aprovação.

**Etapa 1, base**
1. `Fundamentos`: cores, estilos de texto, espaços, caneluras e ícones
2. `T2 Hoje / padrão / claro`, para aprovar a direção visual

**Etapa 2, componentes**

3. `Componentes`: os 12 da seção 7, com todos os estados

**Etapa 3, telas no tema claro**

4. `T1 Boas-vindas / padrão / claro`
5. `T3 Léxico / padrão / claro`
6. `T3 Léxico / sem resultado / claro`
7. `T4 Favoritos / com itens / claro`
8. `T4 Favoritos / vazio / claro`
9. `T5 Detalhe / padrão / claro`, com `id` 29, fado
10. `T6 Ajustes / notificação ligada / claro`
11. `T7 Categorias / padrão / claro`
12. `T8 Categoria / Por dentro da gente / claro`
13. `C9 Guia do widget / Android / claro`
14. `C9 Guia do widget / iOS / claro`

**Etapa 4, tema escuro e widgets**

15. `T2 Hoje / padrão / escuro`
16. `T3 Léxico / padrão / escuro`
17. `T5 Detalhe / padrão / escuro`, com `id` 29, fado
18. `Widgets`: C11 e C12, claro e escuro

### Conferência de cada artboard

- [ ] Texto igual ao de `palavras.json` ou ao deste documento
- [ ] Só cores e estilos da seção 9
- [ ] Nada cortado, sobreposto ou quebrado em lugar ruim
- [ ] Caneluras no máximo uma vez (exceto em T7), e só onde são permitidas
- [ ] Funciona com "serendipidade" (`id` 80) no lugar da palavra
- [ ] Áreas de toque com 48 × 48 ou mais
- [ ] Captura de tela vista antes de dar a etapa por concluída

## 11. Decisões

### Aprovadas

| Código | Decisão |
|---|---|
| D1 | Quem instala depois vê o Léxico desde o lançamento |
| D2 | Palavras futuras ficam ocultas |
| D3 | Ao fim das 695, recomeça do início |
| D4 | 11 temas, com os nomes da seção 4 |
| D5 | Lançamento com 30 palavras de cada tema já no Léxico (D23); categorias vazias ocultas |
| D6 | Ordem atual de `palavras.json`; depois do lançamento, palavras novas entram só no fim |
| D7 | O app não mostra aviso sobre a certeza da origem. O antigo componente C4 foi removido |
| D8 | Detalhes de C3 e ícones da Etapa 1 (7 e 9.7). A direção visual foi substituída por D10 |
| D9 | Detalhes dos componentes da Etapa 2 (7). C1, C5, C6, C7, C11, C12 e C13 foram revistos por D10 a D14; C8, C9 e C10, por D15 |
| D10 | Direção visual "letra inscrita" (9.1 e 9.2) |
| D11 | A aba e a tela T3 se chamam "Léxico", no lugar de "Arquivo" |
| D12 | Busca em cápsula, com quantidade de resultados e trecho encontrado sublinhado (7) |
| D13 | Favoritar e compartilhar em cápsula, fixa ao rolar; C1 fixa na base (7) |
| D14 | T7 com blocos ilustrados para os temas e lista com ícones para as origens (7 e 9.2) |
| D15 | T1, T4, T5, T6, T8 e C9 na direção "letra inscrita"; marcador de página em T4 vazio, figura do tema em T8, chave e botões em cápsula (7 e 9.2) |
| D16 | A pessoa não escolhe o horário da notificação; o app segue o relógio e o fuso do celular (T6 e F7). O aviso sai às 8:00 |
| D17 | Tema escuro com campo próprio em verde profundo (9.4); T3 sem resultado, T6 com permissão negada e escolha de aparência (7) |
| D18 | O app se chama "etymon", em minúsculas |
| D19 | Deslizar para os lados troca de aba (5) |
| D20 | Ícone do app: "e" inscrito nas caneluras (9.9.1) |
| D21 | Lançamento em 24 de dezembro de 2026 (3.1) |
| D22 | Mais destaque para Hoje e para os títulos: palavra que ocupa a largura, ficha de Hoje em C1 e títulos em 76 (7, 9.2 e 9.5) |
| D23 | 330 palavras novas: 30 por tema já na estreia e mais 365 para um ano de palavras do dia (3.1 e 4) |
| D24 | Relacionadas com toque e família da raiz, em T9, que cresce aos poucos (3.2 e 3.6) |
| D25 | A letra se revela uma vez por dia (3.7 e 9.8) |
| D26 | Mapa das origens, em T10 e em T7 (6 e 7) |
| D27 | Abrir ao acaso, em T3 (3.8) |
| D28 | Compartilhar como imagem, com o texto como segunda opção (C15 e 9.9.2) |
| D29 | O nome é "etymon"; o épsilon grego (εtymon) é só desenho, em T1, na imagem compartilhada e no ícone (9.9.1 e 9.9.2). Revê D20 |
| D30 | Nenhuma cauda (g, j, p, q, ç) toca o texto de baixo, e a letra inscrita cabe inteira na faixa, com a cauda do Q e do J (9.2 e 9.5) |
| D31 | Widget transparente na tela de bloqueio, só com palavra e resumo (F15, C16 e 9.9) |

### Propostas a confirmar

| Código | Proposta |
|---|---|
| P1 | Datas retroativas para as palavras do lançamento (3.1) |
| P2 | Texto da notificação: palavra e resumo (8) |
| P3 | Número da palavra em romanos (9.2) |
| P4 | Caneluras como único ornamento (9.2) |
| P5 | Paleta só de verdes (9.4) |
| P6 | EB Garamond e Commissioner (9.5) |
| P7 | Ícones das abas (9.7) |

### Em aberto

- Seis palavras ainda não confirmadas, nas posições 360 a 365: segunda-feira, capivara, desejo, parabéns, peru e maçã
- A forma exata do étimo de "muamba", já liberada na estreia. A origem no quimbundo está confirmada
