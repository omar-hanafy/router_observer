import 'dart:async';

// This fixture exercises the original Cupertino host's Material theme fallback.
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart' as cupertino;

// Exercise applications that still use the SDK's original Material types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:router_observer/router_observer.dart';

void main() {
  testWidgets('SDK CupertinoApp keeps the dark inspector button theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      cupertino.CupertinoApp(
        theme: const cupertino.CupertinoThemeData(brightness: Brightness.dark),
        builder: (_, child) =>
            NavDebugOverlay(observers: const [], child: child!),
        home: const SizedBox(),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('nav_debug_overlay_bubble')));
    await tester.pumpAndSettle();
    final button = tester.element(find.byType(IconButton).first);
    expect(Theme.of(button).brightness, Brightness.dark);
  });

  testWidgets('SDK MaterialApp keeps its sheet labels and overlay theme', (
    tester,
  ) async {
    final observer = RouterObserver();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamily: 'AppFont'),
        navigatorObservers: [observer],
        builder: (_, child) =>
            NavDebugOverlay(observers: [observer], child: child!),
        home: const SizedBox(),
      ),
    );
    final sheet = _SdkSheet();
    unawaited(observer.navigator!.push(sheet));
    await tester.pumpAndSettle();
    expect(observer.currentRoute!.name, '[bottom-sheet]');
    expect(observer.currentRoute!.isPopup, isTrue);

    await tester.tap(find.byKey(const ValueKey('nav_debug_overlay_bubble')));
    await tester.pumpAndSettle();
    expect(find.text('root: / / [bottom-sheet]'), findsOneWidget);
    final heading = tester.element(find.text('Navigation'));
    expect(DefaultTextStyle.of(heading).style.fontFamily, 'AppFont');

    observer.navigator!.pop();
    await tester.pumpAndSettle();
    expect(find.text('root: /'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nav_debug_overlay_close')));
    await tester.pumpAndSettle();
    expect(find.text('Navigation'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(observer.currentStack, isEmpty);
    await observer.dispose();
  });
}

class _SdkSheet extends ModalBottomSheetRoute<void> {
  _SdkSheet()
    : super(
        builder: (_) => const SizedBox(height: 100),
        isScrollControlled: false,
      );
}
