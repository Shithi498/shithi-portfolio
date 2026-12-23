import 'package:flutter/material.dart';
import '../core/colors.dart';
import '../data/project_presentation.dart';
import '../model/project.dart';
import 'portfolio_images.dart';

/// A compact pair of real application screens for project preview cards.
class ProjectPhoneComposition extends StatelessWidget {
  const ProjectPhoneComposition({
    super.key,
    required this.project,
    required this.screens,
    this.hovered = false,
  });

  final Project project;
  final List<ProjectScreen> screens;
  final bool hovered;

  Widget _motion(
    BuildContext context,
    Widget child, {
    required bool left,
    bool single = false,
    bool center = false,
  }) {
    final reduced = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: hovered && !reduced ? 1 : 0),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 280),
      curve: const Cubic(0.22, 1, 0.36, 1),
      builder: (context, t, child) {
        final x = single || center ? 0.0 : (left ? -12.0 : 12.0) * t;
        final y = center
            ? -12.0 * t
            : single
            ? -6.0 * t
            : (left ? 2.0 - 10.0 * t : -2.0 - 6.0 * t);
        final angle = center
            ? 0.0
            : single
            ? (-2 + 6 * t)
            : (left ? -6 - 4 * t : 6 + 4 * t);
        final scale = 1 + (center ? .07 : .05) * t;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, .001)
            ..translateByDouble(
              x,
              y,
              (center
                      ? 30
                      : single
                      ? 18
                      : 20) *
                  t,
              1,
            )
            ..rotateZ(angle * 0.01745329252)
            ..scaleByDouble(scale, scale, scale, 1),
          child: child,
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = ProjectVisual(project: project).backgroundColors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final phoneHeight = (height * 0.74)
            .clamp(115.0, width * 0.74)
            .clamp(115.0, 205.0);
        final secondaryHeight = phoneHeight * 0.93;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              if (screens.length >= 2)
                SizedBox(
                  width: width,
                  height: height,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      Transform.translate(
                        offset: Offset(phoneHeight * 0.32, 4),
                        child: _motion(
                          context,
                          MobileDeviceMockup(
                            image: screens[screens.length >= 3 ? 2 : 1].asset,
                            title:
                                '${project.title}: ${screens[screens.length >= 3 ? 2 : 1].label}',
                            height: secondaryHeight,
                            emphasized: hovered,
                          ),
                          left: false,
                        ),
                      ),
                      Transform.translate(
                        offset: Offset(-phoneHeight * 0.28, -2),
                        child: _motion(
                          context,
                          MobileDeviceMockup(
                            image: screens[0].asset,
                            title: '${project.title}: ${screens[0].label}',
                            height: phoneHeight,
                            emphasized: hovered,
                          ),
                          left: true,
                        ),
                      ),
                      if (screens.length >= 3)
                        _motion(
                          context,
                          MobileDeviceMockup(
                            image: screens[1].asset,
                            title: '${project.title}: ${screens[1].label}',
                            height: phoneHeight,
                            emphasized: hovered,
                          ),
                          left: false,
                          center: true,
                        ),
                    ],
                  ),
                )
              else
                _motion(
                  context,
                  _UnavailableProjectPreview(project: project),
                  left: true,
                  single: true,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _UnavailableProjectPreview extends StatelessWidget {
  const _UnavailableProjectPreview({required this.project});
  final Project project;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(14),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.elevatedSurface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (project.hasImage)
          Expanded(
            child: Image.asset(
              project.image,
              fit: BoxFit.contain,
              semanticLabel: '${project.title} existing project artwork',
            ),
          )
        else
          const Expanded(
            child: Icon(
              Icons.health_and_safety_outlined,
              size: 48,
              color: AppColors.primary,
            ),
          ),
        const SizedBox(height: 7),
        const Text(
          'App screenshots unavailable',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.heading,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
