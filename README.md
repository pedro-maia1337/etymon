# etymon

Um aplicativo para Android e iOS que conta, a cada dia, de onde vem uma palavra da língua portuguesa.

## A história

O etymon nasceu de uma conversa com uma amiga apaixonada por letras e linguagem. Nós dividimos o gosto por descobrir a origem das palavras, e dali saiu a ideia de criar um aplicativo que deixasse esse conhecimento mais perto de qualquer pessoa.

A proposta é simples: abrir o celular e, em menos de um minuto, aprender de onde vem uma palavra.

## O que ele faz

- **Palavra do dia:** uma palavra por dia, a mesma para todos, com significado, origem e história.
- **Widgets:** a palavra do dia direto na tela inicial e na tela de bloqueio do celular.
- **Léxico:** todas as palavras já publicadas, com busca e a opção de abrir uma ao acaso.
- **Categorias:** palavras reunidas por tema e por origem, com um mapa das origens.
- **Famílias:** palavras que vêm de uma mesma raiz, lado a lado.
- **Favoritos:** as palavras que a pessoa quiser guardar.
- **Compartilhar:** como imagem ou como texto.
- **Notificação diária:** opcional e desligada por padrão.

O acervo tem 695 palavras. Na estreia, 330 já estão abertas, e uma nova aparece a cada dia.

## Escolhas do projeto

**Funciona sem internet.** As palavras acompanham o aplicativo, então a leitura não depende de conexão nem de servidor.

**A palavra do dia é uma conta, não um sorteio.** O aplicativo parte da data de lançamento e avança uma posição por dia. Assim, todos veem a mesma palavra, e o aplicativo e o widget seguem a mesma regra.

**Sem cadastro.** Favoritos e preferências ficam guardados no próprio aparelho. Em troca dessa simplicidade, eles não são sincronizados entre celulares.

**Nada disputa a atenção.** Não há anúncios, pontuação, ranking nem sequência de dias. O centro é a leitura.

**Widgets nativos.** O aplicativo é um só para Android e iOS, mas os widgets foram feitos com as ferramentas de cada sistema, para se comportarem como parte dele.

**Poucas dependências.** Sempre que o próprio Flutter resolve, não entra um pacote a mais. Isso vale também para o controle do estado das telas.

**Decisões por escrito.** As regras do produto, o design e o motivo do que foi construído ficam em um só documento, a [bíblia do projeto](BIBLIA.md), que orienta tanto o desenho quanto o código.

## Tecnologias

| Tecnologia | Para que serve |
|---|---|
| Flutter e Dart | O aplicativo, com uma só base de código para Android e iOS |
| Kotlin e Jetpack Glance | Widgets do Android |
| Swift e WidgetKit | Widgets do iOS |
| JSON | O acervo de palavras |
| SharedPreferences | Favoritos e preferências, no aparelho |
| GitHub Actions | Confere se a versão de iPhone continua compilando |

## Como o código está organizado

As palavras e suas regras ficam separadas das telas. Isso permite testar a regra da palavra do dia sem abrir o aplicativo e mudar o visual sem mexer no conteúdo.

| Caminho | O que tem |
|---|---|
| `palavras.json` | O acervo: palavras, categorias e famílias |
| `lib/dados` | Leitura do acervo e regra da palavra do dia |
| `lib/estado` | O que muda durante o uso, como favoritos e tema |
| `lib/servicos` | Notificações, compartilhamento e widgets |
| `lib/design` | Cores, tipografia e desenhos |
| `lib/componentes` | Peças reutilizadas nas telas |
| `lib/telas` | As telas do aplicativo |
| `android/app/src/main/kotlin` | Widgets do Android |
| `ios/EtymonWidget` | Widgets do iOS |
| `design` | Referências visuais e ícones |
| `test` | Testes automatizados |