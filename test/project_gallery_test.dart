import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, PointerScrollEvent;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:porfolio_shithi/data/project_presentation.dart';
import 'package:porfolio_shithi/data/projects.dart';
import 'package:porfolio_shithi/sections/project_case_study.dart';
import 'package:porfolio_shithi/widgets/portfolio_images.dart';

void main() {
  final project = projects.first;
  final assets = presentationFor(project).screens;

  testWidgets('phone frame follows the actual image proportions', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (asset, ratio) in [
      (assets.first.asset, 576 / 1280),
      (presentationFor(projects[1]).screens.first.asset, 432 / 863),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: MobileDeviceMockup(
                image: asset,
                title: 'Sample',
                height: 216,
              ),
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => precacheImage(
          AssetImage(asset),
          tester.element(find.byType(MobileDeviceMockup)),
        ),
      );
      await tester.pumpAndSettle();
      final phone = find.byType(MobileDeviceMockup);
      expect(tester.getSize(phone).height, 216);
      expect(tester.getSize(phone).width, closeTo(210 * ratio + 6, 1));
      expect(tester.widget<MobileDeviceMockup>(phone).fit, BoxFit.contain);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('gallery scrolls within its rounded container at varied sizes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(0, 0));

    for (final (width, count) in [
      (320.0, 1),
      (390.0, 2),
      (768.0, 4),
      (1024.0, 6),
      (1280.0, 9),
      (1440.0, 9),
      (1920.0, 12),
    ]) {
      final screens = List.generate(
        count,
        (index) =>
            ProjectScreen(assets[index % assets.length].asset, 'Screen $index'),
      );
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProjectScreenshotShowcase(project: project, screens: screens),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final gallery = find.byType(ProjectScreenshotShowcase);
      final galleryRect = tester.getRect(gallery);
      expect(galleryRect.height, 380);
      expect(find.byType(MobileDeviceMockup), findsNWidgets(count));
      expect(
        tester
            .widgetList<MobileDeviceMockup>(find.byType(MobileDeviceMockup))
            .every((phone) => phone.fit == BoxFit.contain),
        isTrue,
      );
      final container = find.descendant(
        of: gallery,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container && widget.clipBehavior == Clip.antiAlias,
        ),
      );
      expect(container, findsWidgets);

      final contentWidth = count * 146 + (count - 1) * 24 + 88;
      final scrolling = contentWidth > width;
      final next = find.byWidgetPredicate(
        (widget) =>
            widget is IconButton && widget.tooltip == 'Next screenshots',
      );
      final previous = find.byWidgetPredicate(
        (widget) =>
            widget is IconButton && widget.tooltip == 'Previous screenshots',
      );
      expect(next, scrolling ? findsOneWidget : findsNothing);
      expect(previous, scrolling ? findsOneWidget : findsNothing);
      expect(
        find.descendant(of: gallery, matching: find.byType(Scrollbar)),
        scrolling ? findsOneWidget : findsNothing,
      );

      final first = find.byWidgetPredicate(
        (widget) => widget is MobileDeviceMockup && widget.title == 'Screen 0',
      );
      expect(tester.getRect(first).left, greaterThan(galleryRect.left));
      await mouse.moveTo(tester.getCenter(first));
      await tester.pumpAndSettle();
      expect(tester.getRect(first).left, greaterThan(galleryRect.left));
      expect(tester.getRect(first).top, greaterThan(galleryRect.top));
      await mouse.moveTo(const Offset(0, 0));
      await tester.pumpAndSettle();
      if (scrolling) {
        expect(tester.widget<IconButton>(previous).onPressed, isNull);
        for (var i = 0; i < 20; i++) {
          final button = tester.widget<IconButton>(next);
          if (button.onPressed == null) break;
          await tester.tap(next);
          await tester.pumpAndSettle();
        }
        expect(tester.widget<IconButton>(next).onPressed, isNull);
      }
      final last = find.byWidgetPredicate(
        (widget) =>
            widget is MobileDeviceMockup &&
            widget.title == 'Screen ${count - 1}',
      );
      expect(tester.getRect(last).right, lessThan(galleryRect.right));
      await mouse.moveTo(tester.getCenter(last));
      await tester.pumpAndSettle();
      expect(tester.getRect(last).right, lessThan(galleryRect.right));
      expect(tester.getRect(last).top, greaterThan(galleryRect.top));
      expect(tester.getRect(last).bottom, lessThan(galleryRect.bottom));
      await mouse.moveTo(const Offset(0, 0));
      expect(
        tester.takeException(),
        isNull,
        reason: '$width px with $count screens',
      );
    }
    await mouse.removePointer();
  });

  testWidgets('touch swipe and mouse drag scroll the screenshot track', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProjectScreenshotShowcase(project: project, screens: assets),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final scrollView = find.byType(SingleChildScrollView);
    final controller = tester
        .widget<SingleChildScrollView>(scrollView)
        .controller!;
    await tester.drag(scrollView, const Offset(-180, 0));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
    expect(find.byType(Dialog), findsNothing);

    controller.jumpTo(0);
    await tester.pumpAndSettle();
    final mouse = await tester.startGesture(
      tester.getCenter(scrollView),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(-30, 0));
    await tester.pump();
    await mouse.moveBy(const Offset(-150, 0));
    await tester.pump();
    await mouse.up();
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));

    controller.jumpTo(0);
    await tester.pumpAndSettle();
    tester.binding.handlePointerEvent(
      PointerScrollEvent(
        position: tester.getCenter(scrollView),
        scrollDelta: const Offset(180, 0),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('hover spotlight enlarges edge phones without leaving gallery', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final screens = List.generate(
      6,
      (index) =>
          ProjectScreen(assets[index % assets.length].asset, 'Screen $index'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProjectScreenshotShowcase(project: project, screens: screens),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final galleryRect = tester.getRect(find.byType(ProjectScreenshotShowcase));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(0, 0));
    Future<void> checkSpotlight(int index) async {
      final regular = find.byWidgetPredicate(
        (widget) =>
            widget is MobileDeviceMockup && widget.title == 'Screen $index',
      );
      await mouse.moveTo(tester.getCenter(regular));
      await tester.pumpAndSettle();
      final spotlight = find.byWidgetPredicate(
        (widget) =>
            widget is MobileDeviceMockup &&
            widget.title == 'Spotlight: Screen $index',
      );
      expect(spotlight, findsOneWidget);
      expect(
        tester.getSize(spotlight).height / tester.getSize(regular).height,
        inInclusiveRange(1.45, 1.6),
      );
      final rect = tester.getRect(spotlight);
      expect(rect.left, greaterThanOrEqualTo(galleryRect.left));
      expect(rect.right, lessThanOrEqualTo(galleryRect.right));
      expect(rect.top, greaterThanOrEqualTo(galleryRect.top));
      expect(rect.bottom, lessThanOrEqualTo(galleryRect.bottom));
    }

    await checkSpotlight(0);
    final firstSpotlight = find.byWidgetPredicate(
      (widget) =>
          widget is MobileDeviceMockup && widget.title == 'Spotlight: Screen 0',
    );
    final spotRect = tester.getRect(firstSpotlight);
    await mouse.moveTo(Offset(spotRect.left + 8, spotRect.center.dy));
    await tester.pumpAndSettle();
    expect(firstSpotlight, findsOneWidget);
    await tester.tap(firstSpotlight);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    await tester.tap(find.byTooltip('Close preview'));
    await tester.pumpAndSettle();
    await mouse.moveTo(const Offset(0, 0));
    await tester.pumpAndSettle();
    final next = find.byTooltip('Next screenshots');
    for (var i = 0; i < 10; i++) {
      final button = find.byWidgetPredicate(
        (widget) =>
            widget is IconButton && widget.tooltip == 'Next screenshots',
      );
      if (tester.widget<IconButton>(button).onPressed == null) break;
      await tester.tap(next);
      await tester.pumpAndSettle();
    }
    await checkSpotlight(5);
    await mouse.moveTo(const Offset(0, 0));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is MobileDeviceMockup &&
            widget.title == 'Spotlight: Screen 5',
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
    await mouse.removePointer();
  });

  testWidgets('tap preview supports buttons, keyboard arrows, and Escape', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProjectScreenshotShowcase(project: project, screens: assets),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MobileDeviceMockup).first);
    await tester.pumpAndSettle();
    final dialog = find.byType(Dialog);
    expect(dialog, findsOneWidget);
    expect(
      find.descendant(of: dialog, matching: find.text(assets[0].label)),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Next screenshot'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: dialog, matching: find.text(assets[1].label)),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: dialog, matching: find.text(assets[2].label)),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: dialog, matching: find.text(assets[1].label)),
      findsOneWidget,
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'details page keeps the gallery inside the page at common widths',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final width in [
        1920.0,
        1440.0,
        1280.0,
        1024.0,
        768.0,
        390.0,
        320.0,
      ]) {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(
          MaterialApp(home: ProjectCaseStudy(project: project)),
        );
        await tester.pumpAndSettle();
        final rect = tester.getRect(find.byType(ProjectScreenshotShowcase));
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(width));
        expect(
          tester.takeException(),
          isNull,
          reason: '$width px details page',
        );
      }
    },
  );
}
