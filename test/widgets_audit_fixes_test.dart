import 'dart:async';
import 'package:ccl_services/ccl_services.dart';
import 'package:ccl_ui/ccl_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stacked/stacked_annotations.dart';

void main() {
  testWidgets(
      'BackgroundProgress works without Stacked ViewModel when busy is set directly',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: BackgroundProgress(
            busy: true,
            message: 'Loading...',
            child: Text('Body'),
          ),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Loading...'), findsOneWidget);
    expect(find.byType(ClipRect), findsOneWidget);
  });

  testWidgets(
      'BackgroundProgress preserves messageStyle even when settings is passed',
      (tester) async {
    const customStyle = TextStyle(fontSize: 22);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BackgroundProgress(
            busy: true,
            message: 'Styled',
            messageStyle: customStyle,
            settings: BackgroundProgressSettings(blurBackground: false),
            child: const Text('Body'),
          ),
        ),
      ),
    );
    final text = tester.widget<Text>(find.text('Styled'));
    expect(text.style?.fontSize, 22);
  });

  testWidgets(
      'NotificationIcon cancels stream subscription on dispose without throwing',
      (tester) async {
    final locator = StackedLocator.instance;
    await locator.reset();
    addTearDown(locator.reset);
    final service = NotificationService();
    locator.registerSingleton<NotificationService>(service);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: NotificationIcon())),
    );
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox())));
    // Emitting after widget disposal must not throw ChangeNotifier-after-dispose
    service.incrementNotificationCount();
    await tester.pump();
  });

  testWidgets('StreamWidget renders initialData while waiting', (tester) async {
    final controller = StreamController<String>();
    addTearDown(controller.close);
    await tester.pumpWidget(
      MaterialApp(
        home: StreamWidget<String>(
          stream: controller.stream,
          initialData: 'cached',
          done: (data) => Text(data ?? ''),
        ),
      ),
    );
    expect(find.text('cached'), findsOneWidget);
  });

  testWidgets('AnimatedText applies textAlign', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AnimatedText('Hi', textAlign: Alignment.centerRight),
      ),
    );
    final align = tester.widget<Align>(find.byType(Align));
    expect(align.alignment, Alignment.centerRight);
  });

  test('CCLFilledInputBorder equality and scale preserve borderRadius', () {
    const a = CCLFilledInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)));
    const b = CCLFilledInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)));
    expect(a == b, isFalse);
    expect(
        a.scale(2.0).borderRadius, const BorderRadius.all(Radius.circular(16)));
  });
}
