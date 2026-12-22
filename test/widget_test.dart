import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myapp/main.dart';

void main() {
  testWidgets('Конверт открывается, имена видны', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Нажмите, чтобы открыть'));
    await tester.pumpAndSettle();

    expect(find.text('Хамидулло'), findsOneWidget);
    expect(find.text('Хосият'), findsOneWidget);
    expect(find.text('Ресторан «Дидор»'), findsOneWidget);
    expect(find.text('Наша просьба'), findsNothing);
    expect(find.text('28 декабря 2026 г.'), findsOneWidget);
  });

  testWidgets('Узкий экран без переполнения', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Нажмите, чтобы открыть'));
    await tester.pumpAndSettle();
    expect(find.text('Построить маршрут'), findsOneWidget);
    expect(find.text('Пожелания'), findsNothing);
  });

  testWidgets('Полоски музыки нажимаются', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: MusicBars(playing: true, onTap: () => taps++)),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Выключить музыку'));
    expect(taps, 1);
  });
}
