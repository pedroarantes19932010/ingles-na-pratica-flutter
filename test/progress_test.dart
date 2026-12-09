import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ingles_na_pratica/progress.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test(
    'keeps missed exercises after reopening and clears them on success',
    () async {
      final directory = await Directory.systemTemp.createTemp('english-test-');
      addTearDown(() => directory.delete(recursive: true));
      final location = '${directory.path}/progress.db';
      final progress = await ProgressStore.open(databaseFactoryFfi, location);
      await progress.record('class-1', false);
      await progress.record('class-2', true);
      await progress.database.close();

      final reopened = await ProgressStore.open(databaseFactoryFfi, location);
      addTearDown(reopened.database.close);
      final beforeReview = await reopened.load();
      expect(beforeReview.total, 2);
      expect(beforeReview.correct, 1);
      expect(beforeReview.pending, {'class-1'});

      await reopened.record('class-1', true);
      final afterReview = await reopened.load();
      expect(afterReview.total, 3);
      expect(afterReview.correct, 2);
      expect(afterReview.pending, isEmpty);
    },
  );

  test(
    'upgrades v1 without losing history and tracks the latest mistake',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'english-upgrade-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final location = '${directory.path}/progress.db';
      final previous = await databaseFactoryFfi.openDatabase(
        location,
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
      await previous.insert('attempts', {
        'exercise_id': 'ride-1',
        'correct': 0,
      });
      await previous.insert('attempts', {
        'exercise_id': 'ride-1',
        'correct': 1,
      });
      await previous.insert('attempts', {
        'exercise_id': 'class-1',
        'correct': 1,
      });
      await previous.close();

      final upgraded = await ProgressStore.open(databaseFactoryFfi, location);
      addTearDown(upgraded.database.close);
      expect(await upgraded.database.getVersion(), 2);
      await upgraded.record('class-1', false);

      final summary = await upgraded.load();
      expect(summary.total, 4);
      expect(summary.correct, 2);
      expect(summary.pending, {'class-1'});
    },
  );

  test('empty history has zero counts and no pending review', () async {
    final progress = await ProgressStore.open(
      databaseFactoryFfi,
      inMemoryDatabasePath,
    );
    addTearDown(progress.database.close);
    final summary = await progress.load();
    expect(summary.total, 0);
    expect(summary.correct, 0);
    expect(summary.pending, isEmpty);
  });
}
