# Inglês na Prática

Aplicativo Android de exercícios de inglês para situações reais. Escolha uma lição, responda, escute a frase e volte às questões erradas pelo menu de revisão.

## O que o projeto demonstra

| Área | Implementação |
| --- | --- |
| Flutter e Dart | Três lições, seis exercícios, feedback imediato, áudio e resumo da sessão |
| SQLite | Histórico local e revisão calculada pela resposta mais recente de cada questão |
| GitHub Actions | Análise estática, teste de persistência e geração de APK de depuração |
| Design | Gerador de quatro telas editáveis para o Figma em `design/` |

O aplicativo usa frases e áudios incluídos no projeto. Após a instalação, os exercícios, os áudios e o registro de progresso funcionam sem conexão. O áudio inclui voz sintetizada.

## Executar no Android

Instale Flutter e o Android SDK, abra um emulador ou conecte um aparelho e rode:

```sh
flutter create --no-pub --platforms=android --org com.pedroarantes .
flutter pub get
flutter run
```

O primeiro comando gera os arquivos de plataforma Android. Execute os testes com `flutter test`. Em Linux, o teste SQLite pode precisar de `libsqlite3-dev`. O workflow inclui o APK de depuração como artefato quando a execução é bem-sucedida.

## Abrir as telas no Figma

No editor de design do Figma Desktop, abra um arquivo. Em **Plugins → Development → Import plugin from manifest**, selecione `design/manifest.json` e execute **Inglês na Prática — telas**. O plugin gera quatro frames editáveis. As telas usam a mesma paleta do aplicativo e mostram o início, a pergunta, a correção e o resultado da revisão.
