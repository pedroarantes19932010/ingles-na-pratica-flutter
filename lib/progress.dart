import 'package:sqflite/sqflite.dart';

class ProgressStore {
  ProgressStore(this.database);

  final Database database;

  static Future<ProgressStore> open(DatabaseFactory factory, String path) async {
    final database = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute("""
          CREATE TABLE attempts (
            id INTEGER PRIMARY KEY,
            exercise_id TEXT NOT NULL,
            correct INTEGER NOT NULL CHECK (correct IN (0, 1))
          )
        """),
      ),
    );
    return ProgressStore(database);
  }

  Future<void> record(String exerciseId, bool correct) async {
    await database.insert('attempts', {
      'exercise_id': exerciseId,
      'correct': correct ? 1 : 0,
    });
  }

  Future<({int total, int correct, Set<String> pending})> load() async {
    final rows = await database.query('attempts', orderBy: 'id');
    final pending = <String>{};
    var correct = 0;
    for (final row in rows) {
      final exercise = row['exercise_id'] as String;
      if (row['correct'] == 1) {
        correct++;
        pending.remove(exercise);
      } else {
        pending.add(exercise);
      }
    }
    return (total: rows.length, correct: correct, pending: pending);
  }
}
