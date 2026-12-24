# etymon

A etimologia de uma palavra da língua portuguesa por dia. App para Android e iOS, em Flutter.

- **Produto e design:** [`BIBLIA.md`](BIBLIA.md), a fonte única da verdade
- **Conteúdo:** [`palavras.json`](palavras.json)
- **Referência visual:** pasta [`design`](design)

## Como rodar

```
flutter pub get
flutter run
flutter test
```

## Estrutura

| Pasta | O que tem |
|---|---|
| `lib/design` | Cores e estilos de texto |
| `lib/dados` | Leitura das palavras e regra da palavra do dia |
| `lib/componentes` | Peças reutilizadas nas telas (C1 a C15) |
| `lib/telas` | Uma tela por arquivo (T1 a T10) |
| `android/app/src/main/kotlin` | Widgets do Android (C11 e C12), em Jetpack Glance |
| `ios/EtymonWidget` | Widgets do iOS, em WidgetKit |
