import 'package:ccl_ui/ccl_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
      'getScreenWidthFraction & getScreenHeightFraction multiply by fraction',
      (tester) async {
    late double w;
    late double h;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(400, 800)),
        child: Builder(
          builder: (context) {
            w = getScreenWidthFraction(context, fraction: 0.5);
            h = getScreenHeightFraction(context, fraction: 0.25);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(w, 200.0);
    expect(h, 200.0);
  });

  testWidgets('flexibleSpaceBarExpandedHeight uses tablet divisor at >=600px',
      (tester) async {
    late double mobileHeight;
    late double tabletHeight;

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(400, 1000)),
        child: Builder(
          builder: (context) {
            mobileHeight = flexibleSpaceBarExpandedHeight(context);
            return const SizedBox();
          },
        ),
      ),
    );

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(600, 1000)),
        child: Builder(
          builder: (context) {
            tabletHeight = flexibleSpaceBarExpandedHeight(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(mobileHeight, 200.0);
    expect(tabletHeight, 250.0);
  });

  test('settings classes implement value equality', () {
    final a = CCLUiSettings(
      generalSettings: GeneralSettings(
        emptyWidgetSettings:
            EmptyWidgetSettings(title: 'Empty', message: 'None'),
      ),
      backgroundProgressSettings:
          BackgroundProgressSettings(blurBackground: false),
    );
    final b = CCLUiSettings(
      generalSettings: GeneralSettings(
        emptyWidgetSettings:
            EmptyWidgetSettings(title: 'Empty', message: 'None'),
      ),
      backgroundProgressSettings:
          BackgroundProgressSettings(blurBackground: false),
    );
    final c = CCLUiSettings(
      generalSettings: GeneralSettings(
        emptyWidgetSettings:
            EmptyWidgetSettings(title: 'Different', message: 'None'),
      ),
      backgroundProgressSettings:
          BackgroundProgressSettings(blurBackground: false),
    );

    expect(a, equals(b));
    expect(a.hashCode, equals(b.hashCode));
    expect(a, isNot(equals(c)));
  });

  testWidgets(
      'CCLUiConfigurator.maybeOfEmptyWidget and ofEmptyWidget resolve without recursion',
      (tester) async {
    final emptySettings = EmptyWidgetSettings(title: 'Empty', message: 'None');
    EmptyWidgetSettings? maybeFound;
    late EmptyWidgetSettings requiredFound;

    await tester.pumpWidget(
      MaterialApp(
        home: CCLUiConfigurator(
          settings: CCLUiSettings(
            generalSettings: GeneralSettings(
              emptyWidgetSettings: emptySettings,
            ),
          ),
          builder: (context) {
            maybeFound = CCLUiConfigurator.maybeOfEmptyWidget(context);
            requiredFound = CCLUiConfigurator.ofEmptyWidget(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(maybeFound, equals(emptySettings));
    expect(requiredFound, equals(emptySettings));

    late BuildContext missingContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            missingContext = context;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(CCLUiConfigurator.maybeOfEmptyWidget(missingContext), isNull);
    expect(
      () => CCLUiConfigurator.ofEmptyWidget(missingContext),
      throwsFlutterError,
    );
  });
}
