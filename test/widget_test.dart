import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pet_happiness_diary/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('新增日記後會顯示在首頁', (WidgetTester tester) async {
    await tester.pumpWidget(const PetDiaryApp());
    await tester.pumpAndSettle();

    expect(find.text('還沒有日記'), findsOneWidget);

    await tester.tap(find.text('寫下第一篇日記'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '公園散步');
    await tester.enterText(find.byType(TextField).at(1), '今天玩得很開心');
    await tester.tap(find.text('儲存'));
    await tester.pumpAndSettle();

    expect(find.text('公園散步'), findsOneWidget);
    expect(find.textContaining('今天玩得很開心'), findsOneWidget);
  });
}
