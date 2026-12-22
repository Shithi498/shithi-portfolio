import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:porfolio_shithi/main.dart';
import 'package:porfolio_shithi/data/projects.dart';
import 'package:porfolio_shithi/data/project_presentation.dart';
import 'package:porfolio_shithi/sections/project_case_study.dart';
import 'package:porfolio_shithi/sections/portfolio_sections.dart';
import 'package:porfolio_shithi/services/contact_sender.dart';
import 'package:porfolio_shithi/widgets/portfolio_images.dart';
import 'package:porfolio_shithi/widgets/project_phone_composition.dart';
import 'package:porfolio_shithi/widgets/hover_surface.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class FakeContactSender implements ContactSender {
  final sent = <ContactMessage>[];
  Completer<void>? pending;
  bool fail = false;

  @override
  Future<void> send(ContactMessage message) async {
    sent.add(message);
    if (pending != null) await pending!.future;
    if (fail) {
      throw const ContactSendException('Delivery failed. Please retry.');
    }
  }
}

void main() {
  testWidgets('portfolio shows projects after hero and opens a case study', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PortfolioApp());
    expect(find.text("Hi, I'm Shithi Roy"), findsOneWidget);
    expect(find.text('MediFamily AI'), findsOneWidget);
    await tester.ensureVisible(find.text('View Details').first);
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 250),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Details').first);
    await tester.pumpAndSettle();
    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Business problem'), findsNothing);
    expect(find.textContaining('Previous:'), findsNothing);
    expect(find.text('Next: Field Force App'), findsOneWidget);
    await tester.ensureVisible(find.text('Next: Field Force App'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next: Field Force App'));
    await tester.pumpAndSettle();
    expect(find.text('Field Force App'), findsOneWidget);
    expect(find.text('Previous: MediFamily AI'), findsOneWidget);
    await tester.ensureVisible(find.text('Previous: MediFamily AI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Previous: MediFamily AI'));
    await tester.pumpAndSettle();
    expect(find.text('MediFamily AI'), findsOneWidget);
  });

  testWidgets('mobile navigation includes every requested section', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PortfolioApp());
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    for (final name in [
      'Home',
      'Projects',
      'About',
      'Services',
      'Skills',
      'Experience',
      'Contact',
    ]) {
      expect(find.text(name), findsWidgets);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('portrait appears once and image layouts fit common widths', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final width in [1440.0, 1280.0, 1024.0, 768.0, 390.0, 375.0, 320.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpWidget(const PortfolioApp());
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePortrait), findsOneWidget);
      expect(find.byType(ProjectPhoneComposition), findsNWidgets(6));
      expect(find.byType(MobileDeviceMockup), findsNWidgets(8));
      if (width == 1440) {
        final previews = find.byType(ProjectPhoneComposition);
        expect(
          tester.getSize(previews.first).width,
          isNot(tester.getSize(previews.at(1)).width),
        );
      }
      expect(
        tester.takeException(),
        isNull,
        reason: 'Layout failed at $width px',
      );
    }
  });

  testWidgets('all case studies render at phone, tablet, and desktop widths', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final width in [320.0, 390.0, 768.0, 1440.0]) {
      tester.view.physicalSize = Size(width, 900);
      for (final project in featuredProjects) {
        await tester.pumpWidget(
          MaterialApp(home: ProjectCaseStudy(project: project)),
        );
        await tester.pumpAndSettle();
        expect(find.text(project.title), findsOneWidget);
        expect(find.text('Overview'), findsOneWidget);
        expect(find.text('Business problem'), findsNothing);
        expect(find.text('Technical challenges and solutions'), findsNothing);
        expect(
          tester.takeException(),
          isNull,
          reason: '${project.title} at $width px',
        );
      }
    }
  });

  testWidgets('screenshot preview opens and registered project images load', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final fieldForce = featuredProjects[1];
    await tester.pumpWidget(
      MaterialApp(home: ProjectCaseStudy(project: fieldForce)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MobileDeviceMockup).first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Close preview'), findsOneWidget);
    await tester.tap(find.byTooltip('Close preview'));
    await tester.pumpAndSettle();
    for (final project in featuredProjects) {
      for (final screen in presentationFor(project).screens) {
        expect(await rootBundle.load(screen.asset), isNotNull);
      }
    }
  });

  testWidgets('card hover lifts, while reduced motion keeps it in place', (
    tester,
  ) async {
    Future<void> check(bool reduced) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: const Scaffold(
              body: Center(child: HoverSurface(child: Text('Hover target'))),
            ),
          ),
        ),
      );
      final card = find.byType(HoverSurface);
      final surface = find
          .descendant(of: card, matching: find.byType(AnimatedContainer))
          .first;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(0, 0));
      await mouse.moveTo(tester.getCenter(card));
      await tester.pumpAndSettle();
      final translation = tester
          .widget<AnimatedContainer>(surface)
          .transform!
          .getTranslation()
          .y;
      expect(translation, reduced ? 0 : -4);
      expect(tester.takeException(), isNull);
      await mouse.removePointer();
    }

    await check(false);
    await check(true);
  });

  testWidgets('project previews stay within page layout while hovered', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(0, 0));
    for (final width in [1440.0, 768.0, 375.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpWidget(const PortfolioApp());
      final preview = find.byType(ProjectPhoneComposition).at(1);
      await tester.ensureVisible(preview);
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(preview));
      await tester.pumpAndSettle();
      if (width == 1440) {
        final sibling = find.ancestor(
          of: find.text('MediFamily AI'),
          matching: find.byType(Opacity),
        );
        expect(
          tester
              .widgetList<Opacity>(sibling)
              .any((widget) => (widget.opacity - .38).abs() < .01),
          isTrue,
        );
        await mouse.moveTo(
          tester.getCenter(find.byType(ProjectPhoneComposition).first),
        );
        await tester.pumpAndSettle();
        final switchedSibling = find.ancestor(
          of: find.text('Field Force App'),
          matching: find.byType(Opacity),
        );
        expect(
          tester
              .widgetList<Opacity>(switchedSibling)
              .any((widget) => (widget.opacity - .38).abs() < .01),
          isTrue,
        );
      }
      expect(
        tester.takeException(),
        isNull,
        reason: 'Hover overflow at $width px',
      );
      await mouse.moveTo(const Offset(0, 0));
    }
    await mouse.removePointer();
  });

  testWidgets(
    'detail gallery screen hover stays usable at desktop and mobile widths',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(0, 0));
      for (final width in [1440.0, 375.0]) {
        tester.view.physicalSize = Size(width, 900);
        await tester.pumpWidget(
          MaterialApp(home: ProjectCaseStudy(project: featuredProjects[4])),
        );
        final screen = find.byType(MobileDeviceMockup).first;
        await tester.ensureVisible(screen);
        await tester.pumpAndSettle();
        await mouse.moveTo(tester.getCenter(screen));
        await tester.pumpAndSettle();
        final galleryRect = tester.getRect(
          find.byType(ProjectScreenshotShowcase),
        );
        final focusedRect = tester.getRect(screen);
        expect(focusedRect.left, greaterThanOrEqualTo(galleryRect.left));
        expect(focusedRect.top, greaterThanOrEqualTo(galleryRect.top));
        if (width == 1440) {
          final sibling = find.ancestor(
            of: find.byType(MobileDeviceMockup).at(1),
            matching: find.byType(Opacity),
          );
          expect(
            tester
                .widgetList<Opacity>(sibling)
                .any((widget) => (widget.opacity - .7).abs() < .01),
            isTrue,
          );
          final categories = find.byWidgetPredicate(
            (widget) =>
                widget is MobileDeviceMockup && widget.title == 'Categories',
          );
          await mouse.moveTo(tester.getCenter(categories));
          await tester.pumpAndSettle();
          final previousScreen = find.ancestor(
            of: find.byWidgetPredicate(
              (widget) =>
                  widget is MobileDeviceMockup && widget.title == 'Marketplace',
            ),
            matching: find.byType(Opacity),
          );
          expect(
            tester
                .widgetList<Opacity>(previousScreen)
                .any((widget) => (widget.opacity - .7).abs() < .01),
            isTrue,
          );
        }
        expect(
          tester.takeException(),
          isNull,
          reason: 'Gallery hover at $width px',
        );
        await mouse.moveTo(const Offset(0, 0));
      }
      await mouse.removePointer();
    },
  );

  testWidgets('cards in each section grid share row heights and widths', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final width in [1440.0, 768.0, 375.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpWidget(const PortfolioApp());
      await tester.pumpAndSettle();
      for (final gridElement in find.byType(UniformCardGrid).evaluate()) {
        final grid = gridElement.widget as UniformCardGrid;
        final cards = find.descendant(
          of: find.byElementPredicate((element) => element == gridElement),
          matching: find.byType(SoftCard),
        );
        for (
          var start = 0;
          start < cards.evaluate().length;
          start += grid.columns
        ) {
          final first = tester.getSize(cards.at(start));
          for (
            var i = start + 1;
            i < (start + grid.columns).clamp(0, cards.evaluate().length);
            i++
          ) {
            final peer = tester.getSize(cards.at(i));
            expect(
              peer.height,
              closeTo(first.height, .1),
              reason: '$width px row height',
            );
            expect(
              peer.width,
              closeTo(first.width, .1),
              reason: '$width px row width',
            );
          }
        }
      }
      if (width == 1440) {
        final contact = find.byType(ContactPortfolio);
        final panels = find.descendant(
          of: contact,
          matching: find.byType(SoftCard),
        );
        expect(
          tester.getSize(panels.at(0)).height,
          closeTo(tester.getSize(panels.at(1)).height, .1),
        );
        final rows = find.descendant(
          of: contact,
          matching: find.byType(ListTile),
        );
        for (final row in rows.evaluate()) {
          expect(
            tester.getSize(find.byElementPredicate((e) => e == row)).height,
            76,
          );
        }
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('detail screen track keeps edge insets', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(0, 0));
    for (final width in [1440.0, 768.0, 375.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        MaterialApp(home: ProjectCaseStudy(project: featuredProjects[4])),
      );
      await tester.pumpAndSettle();
      final showcase = find.byType(ProjectScreenshotShowcase);
      final first = find.byType(MobileDeviceMockup).first;
      final inset = width >= 1000 ? 32.0 : 20.0;
      expect(
        tester.getTopLeft(first).dx - tester.getTopLeft(showcase).dx,
        greaterThanOrEqualTo(inset),
      );
      final second = find.byType(MobileDeviceMockup).at(1);
      final gap =
          tester.getTopLeft(second).dx -
          (tester.getTopLeft(first).dx + tester.getSize(first).width);
      expect(gap, greaterThanOrEqualTo(20));
      final track = find.descendant(
        of: showcase,
        matching: find.byType(SingleChildScrollView),
      );
      if (track.evaluate().isNotEmpty) {
        await tester.drag(track, const Offset(-2000, 0));
        await tester.pumpAndSettle();
      }
      final last = find.byWidgetPredicate(
        (widget) =>
            widget is MobileDeviceMockup && widget.title == 'Order history',
      );
      expect(last, findsOneWidget);
      final rightInset =
          tester.getTopLeft(showcase).dx +
          tester.getSize(showcase).width -
          (tester.getTopLeft(last).dx + tester.getSize(last).width);
      expect(rightInset, greaterThanOrEqualTo(inset));
      await mouse.moveTo(tester.getCenter(last));
      await tester.pumpAndSettle();
      final galleryRect = tester.getRect(showcase);
      final focusedRect = tester.getRect(last);
      expect(focusedRect.right, lessThanOrEqualTo(galleryRect.right));
      expect(focusedRect.top, greaterThanOrEqualTo(galleryRect.top));
      await mouse.moveTo(const Offset(0, 0));
      expect(tester.takeException(), isNull);
    }
    await mouse.removePointer();
  });

  testWidgets('keyboard focus spotlights projects and gallery screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: ProjectsPortfolio())),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final projectSibling = find.ancestor(
      of: find.text('Field Force App'),
      matching: find.byType(Opacity),
    );
    expect(
      tester
          .widgetList<Opacity>(projectSibling)
          .any((widget) => (widget.opacity - .38).abs() < .01),
      isTrue,
    );

    final fish = featuredProjects[4];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 1100,
              child: ProjectScreenshotShowcase(
                project: fish,
                screens: presentationFor(fish).screens,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final screenSibling = find.ancestor(
      of: find.byType(MobileDeviceMockup).at(1),
      matching: find.byType(Opacity),
    );
    expect(
      tester
          .widgetList<Opacity>(screenSibling)
          .any((widget) => (widget.opacity - .32).abs() < .01),
      isTrue,
    );
  });

  testWidgets('contact form validates, sends once, and resets on success', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final sender = FakeContactSender()..pending = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ContactPortfolio(sender: sender)),
        ),
      ),
    );
    final submit = find.text('Send Email');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Enter your name'), findsOneWidget);
    expect(sender.sent, isEmpty);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Alex Example');
    await tester.enterText(fields.at(1), 'bad-email');
    await tester.enterText(fields.at(2), 'A useful project');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(sender.sent, isEmpty);

    await tester.enterText(fields.at(1), 'alex@example.com');
    await tester.tap(submit);
    await tester.pump();
    expect(find.text('Sending...'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Sending...'),
          )
          .onPressed,
      isNull,
    );
    expect(sender.sent.single.email, 'alex@example.com');
    sender.pending!.complete();
    await tester.pumpAndSettle();
    expect(
      find.text('Message sent directly to shithi.roysis@gmail.com.'),
      findsOneWidget,
    );
    expect(
      tester.widget<TextFormField>(fields.at(0)).controller!.text,
      isEmpty,
    );
    expect(
      tester.widget<TextFormField>(fields.at(1)).controller!.text,
      isEmpty,
    );
    expect(
      tester.widget<TextFormField>(fields.at(2)).controller!.text,
      isEmpty,
    );
    final panels = find.descendant(
      of: find.byType(ContactPortfolio),
      matching: find.byType(SoftCard),
    );
    expect(
      tester.getSize(panels.at(0)).height,
      closeTo(tester.getSize(panels.at(1)).height, .1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('contact delivery error preserves message on mobile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final sender = FakeContactSender()..fail = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ContactPortfolio(sender: sender)),
        ),
      ),
    );
    final fields = find.byType(TextFormField);
    for (var i = 0; i < 3; i++) {
      await tester.ensureVisible(fields.at(i));
    }
    await tester.enterText(fields.at(0), 'Alex Example');
    await tester.enterText(fields.at(1), 'alex@example.com');
    await tester.enterText(fields.at(2), 'Please keep this message');
    final submit = find.text('Send Email');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Delivery failed. Please retry.'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(fields.at(2)).controller!.text,
      'Please keep this message',
    );
    expect(find.text('Send Email'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('HTTP contact sender uses POST JSON and never a mailto URI', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.toString(), 'https://relay.example/contact');
      expect(request.url.scheme, 'https');
      final data = jsonDecode(request.body) as Map<String, dynamic>;
      expect(data['email'], 'alex@example.com');
      expect(data['website'], '');
      return http.Response('{"ok":true}', 200);
    });
    await HttpContactSender(
      endpoint: 'https://relay.example/contact',
      client: client,
    ).send(
      const ContactMessage(
        name: 'Alex',
        email: 'alex@example.com',
        message: 'Hello',
      ),
    );
    client.close();
  });
}
