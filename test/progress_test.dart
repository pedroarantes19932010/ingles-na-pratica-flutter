import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ingles_na_pratica/progress.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test('keeps missed exercises after reopening and clears them on success', () async {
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
  });
}
