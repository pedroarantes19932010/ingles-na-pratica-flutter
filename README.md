# Inglês na Prática

Aplicativo Android de exercícios de inglês para situações reais. Escolha uma lição, responda, escute a frase e volte às questões erradas pelo menu de revisão.

## O que o projeto demonstra

| Área | Implementação |
| --- | --- |
| Flutter e Dart | Três lições, seis exercícios, feedback imediato, áudio e resumo da sessão |
| SQLite | Histórico local e consultas SQLite que calculam os totais e a fila de revisão sem carregar todas as tentativas na memória |
| GitHub Actions | Análise estática, testes de persistência e de navegação e geração de APK de depuração |
| Design | Protótipo navegável com nove telas editáveis para o Figma em `design/` |

O aplicativo usa frases e áudios incluídos no projeto. Após a instalação, os exercícios, os áudios e o registro de progresso funcionam sem conexão. O áudio inclui voz sintetizada.

## Executar no Android

Instale Flutter e o Android SDK, abra um emulador ou conecte um aparelho e rode:

```sh
flutter create --no-pub --platforms=android --org com.pedroarantes .
flutter pub get
flutter run
```

O primeiro comando gera os arquivos de plataforma Android. Execute os testes com `flutter test`. Em Linux, o teste SQLite pode precisar de `libsqlite3-dev`. O workflow inclui o APK de depuração como artefato quando a execução é bem-sucedida.

Ao atualizar de uma instalação anterior, o banco local é migrado para adicionar um índice sem apagar as tentativas. Os totais contam todo o histórico; a fila de revisão usa apenas a tentativa mais recente de cada questão.

## Abrir as telas no Figma

No editor de design do Figma Desktop, abra um arquivo. Em **Plugins → Development → Import plugin from manifest**, selecione `design/manifest.json` e execute **Inglês na Prática — telas**. O plugin seleciona a tela inicial. Abra **Present** para simular uma resposta errada, voltar ao início, corrigir a questão na revisão e acompanhar a fila voltar a zero. As nove telas ficam editáveis no arquivo.
