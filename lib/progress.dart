import 'package:sqflite/sqflite.dart';

class ProgressStore {
  ProgressStore(this.database);

  final Database database;

  static Future<ProgressStore> open(
    DatabaseFactory factory,
    String path,
  ) async {
    final database = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, _) async {
          await db.execute("""
          CREATE TABLE attempts (
            id INTEGER PRIMARY KEY,
            exercise_id TEXT NOT NULL,
            correct INTEGER NOT NULL CHECK (correct IN (0, 1))
          )
          """);
          await _createHistoryIndex(db);
        },
        onUpgrade: (db, oldVersion, _) async {
          if (oldVersion < 2) await _createHistoryIndex(db);
        },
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

  static Future<void> _createHistoryIndex(Database db) => db.execute(
    'CREATE INDEX IF NOT EXISTS attempts_exercise_id_idx '
    'ON attempts (exercise_id, id)',
  );

  Future<({int total, int correct, Set<String> pending})> load() async {
    return database.transaction((txn) async {
      final counts = (await txn.rawQuery("""
        SELECT COUNT(*) AS total, COALESCE(SUM(correct), 0) AS correct
        FROM attempts
      """)).single;

      // Only the most recent attempt determines whether an exercise is pending.
      final misses = await txn.rawQuery("""
        SELECT attempt.exercise_id
        FROM attempts AS attempt
        JOIN (
          SELECT MAX(id) AS latest_id FROM attempts GROUP BY exercise_id
        ) AS latest ON attempt.id = latest.latest_id
        WHERE attempt.correct = 0
      """);

      return (
        total: counts['total'] as int,
        correct: counts['correct'] as int,
        pending: {for (final row in misses) row['exercise_id'] as String},
      );
    });
  }
}
