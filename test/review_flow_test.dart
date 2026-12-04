import 'package:flutter_test/flutter_test.dart';
import 'package:ingles_na_pratica/main.dart';
import 'package:ingles_na_pratica/progress.dart';
import 'package:sqflite/sqflite.dart';

class MemoryProgress implements ProgressStore {
  final attempts = <({String id, bool correct})>[];

  @override
  Database get database => throw UnsupportedError('In-memory test store');

  @override
  Future<void> record(String exerciseId, bool correct) async {
    attempts.add((id: exerciseId, correct: correct));
  }

  @override
  Future<({int total, int correct, Set<String> pending})> load() async {
    final latest = {for (final entry in attempts) entry.id: entry.correct};
    return (
      total: attempts.length,
      correct: attempts.where((entry) => entry.correct).length,
      pending: latest.keys.where((id) => latest[id] == false).toSet(),
    );
  }
}

void main() {
  testWidgets('a mistake appears in review and disappears after a correct answer', (tester) async {
    final progress = MemoryProgress();
    await tester.pumpWidget(EnglishApp(open: () async => progress));
    await tester.pumpAndSettle();

    Future<void> tap(String label) async {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('Remarcar uma aula');
    await tap('Could we cancel on Wednesday?');
    await tap('Conferir');
    expect(find.text('Resposta correta: Could we reschedule for Wednesday?'), findsOneWidget);
    await tap('Continuar');
    await tap('Does the same time work for you?');
    await tap('Conferir');
    await tap('Ver resultado');
    expect(find.text('1 de 2 corretas'), findsOneWidget);
    await tap('Voltar ao início');

    await tap('Revisar erros (1)');
    await tap('Could we reschedule for Wednesday?');
    await tap('Conferir');
    await tap('Ver resultado');
    await tap('Voltar ao início');
    expect(find.text('Revisar erros (0)'), findsOneWidget);
    expect(find.text('2 acertos em 3 tentativas'), findsOneWidget);
  });
}
