import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import 'lessons.dart';
import 'progress.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(EnglishApp(open: () async {
    final location = path.join(await getDatabasesPath(), 'english.db');
    return ProgressStore.open(databaseFactory, location);
  }));
}

class EnglishApp extends StatelessWidget {
  const EnglishApp({super.key, required this.open});

  final Future<ProgressStore> Function() open;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Inglês na Prática',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff17645c)),
      scaffoldBackgroundColor: const Color(0xfff4f8f5),
    ),
    home: Home(open: open),
  );
}

class Home extends StatefulWidget {
  const Home({super.key, required this.open});

  final Future<ProgressStore> Function() open;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<ProgressStore> store = widget.open();
  late Future<({int total, int correct, Set<String> pending})> summary =
      store.then((value) => value.load());

  Future<void> practice(String title, List<Exercise> exercises) async {
    final progress = await store;
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => Session(
        title: title, exercises: exercises, store: progress,
      )),
    );
    if (!mounted) return;
    final refreshed = progress.load();
    setState(() {
      summary = refreshed;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Inglês na Prática')),
    body: FutureBuilder(
      future: summary,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: FilledButton(
            onPressed: () => setState(() {
              store = widget.open();
              summary = store.then((value) => value.load());
            }),
            child: const Text('Falha ao carregar. Tentar de novo'),
          ));
        }
        final data = snapshot.data;
        if (data == null) return const Center(child: CircularProgressIndicator());
        final review = [
          for (final lesson in lessons)
            for (final exercise in lesson.exercises)
              if (data.pending.contains(exercise.id)) exercise,
        ];
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Seu progresso', style: Theme.of(context).textTheme.headlineSmall),
            Text('${data.correct} acertos em ${data.total} tentativas'),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              icon: const Icon(Icons.refresh),
              onPressed: review.isEmpty ? null : () => practice('Revisão', review),
              label: Text('Revisar erros (${review.length})'),
            ),
            const SizedBox(height: 28),
            Text('Escolha uma situação', style: Theme.of(context).textTheme.titleLarge),
            for (final lesson in lessons)
              Card(child: ListTile(
                title: Text(lesson.title),
                subtitle: Text('${lesson.exercises.length} exercícios'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => practice(lesson.title, lesson.exercises),
              )),
          ],
        );
      },
    ),
  );
}

class Session extends StatefulWidget {
  const Session({super.key, required this.title, required this.exercises, required this.store});

  final String title;
  final List<Exercise> exercises;
  final ProgressStore store;

  @override
  State<Session> createState() => _SessionState();
}

class _SessionState extends State<Session> {
  AudioPlayer? player;
  int index = 0;
  int? selected;
  int score = 0;
  bool saving = false;
  bool checked = false;

  @override
  void dispose() {
    player?.dispose();
    super.dispose();
  }

  void showError(String message) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> check(Exercise exercise) async {
    if (saving || checked || selected == null) return;
    setState(() => saving = true);
    try {
      final correct = selected == exercise.answer;
      await widget.store.record(exercise.id, correct);
      if (!mounted) return;
      setState(() {
        checked = true;
        if (correct) score++;
      });
    } catch (_) {
      showError('Falha ao salvar. Tente novamente.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> play(Exercise exercise) async {
    try {
      await (player ??= AudioPlayer()).play(AssetSource('audio/${exercise.id}.mp3'));
    } catch (_) {
      showError('Não foi possível reproduzir o áudio.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final count = widget.exercises.length;
    final done = index == count;
    final exercise = done ? null : widget.exercises[index];
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        if (exercise == null) ...[
          Text('Sessão concluída', style: theme.headlineMedium),
          Text('$score de $count corretas'),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Voltar ao início'),
          ),
        ] else ...[
          LinearProgressIndicator(value: (index + (checked ? 1 : 0)) / count),
          const SizedBox(height: 16),
          Text('Questão ${index + 1} de $count'),
          Text(exercise.prompt, style: theme.headlineSmall),
          const SizedBox(height: 16),
          for (var option = 0; option < exercise.options.length; option++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: checked || saving ? null : () => setState(() => selected = option),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  backgroundColor: selected == option
                      ? Theme.of(context).colorScheme.secondaryContainer
                      : null,
                ),
                child: Text(exercise.options[option]),
              ),
            ),
          if (checked) ...[
            Semantics(
              liveRegion: true,
              child: Text(selected == exercise.answer ? 'Correto!' : 'Resposta correta: ${exercise.phrase}'),
            ),
            Text(exercise.tip),
            TextButton.icon(
              onPressed: () => play(exercise),
              icon: const Icon(Icons.volume_up),
              label: const Text('Ouvir em inglês'),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: checked
                ? () => setState(() {
                    index++;
                    selected = null;
                    checked = false;
                  })
                : saving || selected == null ? null : () => check(exercise),
            child: Text(checked ? (index + 1 == count ? 'Ver resultado' : 'Continuar') : 'Conferir'),
          ),
        ],
      ]),
    );
  }
}
