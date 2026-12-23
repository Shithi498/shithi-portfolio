import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:porfolio_shithi/data/project_presentation.dart';
import 'package:porfolio_shithi/data/projects.dart';
import 'package:porfolio_shithi/sections/project_case_study.dart';
import 'package:porfolio_shithi/widgets/portfolio_images.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final project = projects.singleWhere((item) => item.title == 'MediFamily AI');
  final presentation = presentationFor(project);

  test('MediFamily AI uses real bundled screens and complete project data', () async {
    expect(presentation.screens, hasLength(8));
    expect(project.features, hasLength(12));
    expect(project.technologies, hasLength(16));
    expect(presentation.previewTechnologies, ['Flutter', 'Firebase', 'Groq AI']);
    expect(project.websiteUrl, 'https://medfamilyai.web.app/');
    expect(
      project.liveUrl,
      'https://drive.google.com/file/d/15a0O8WrKe9a8u5c_aBnOwyrAPU1XnVdX/view?usp=sharing',
    );
    for (final screen in presentation.screens) {
      final bytes = await rootBundle.load(screen.asset);
      expect(bytes.lengthInBytes, greaterThan(10000), reason: screen.asset);
    }
  });

  testWidgets('MediFamily AI details render at desktop, tablet, and mobile widths', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final width in [1440.0, 768.0, 375.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpWidget(MaterialApp(home: ProjectCaseStudy(project: project)));
      await tester.pump();
      expect(find.byType(MobileDeviceMockup), findsNWidgets(8));
      expect(find.text('Visit Website'), findsOneWidget);
      expect(find.text('View Demonstration'), findsOneWidget);
      expect(find.text('Next: Field Force App'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '$width px layout');
    }
  });
}
