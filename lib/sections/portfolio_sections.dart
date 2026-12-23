import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/colors.dart';
import '../core/constants.dart';
import '../data/projects.dart';
import '../data/experience.dart';
import '../data/education.dart';
import '../model/project.dart';
import '../widgets/portfolio_images.dart';
import '../widgets/project_phone_composition.dart';
import '../widgets/hover_surface.dart';
import '../services/contact_sender.dart';
import '../data/project_presentation.dart';
import 'project_case_study.dart';
import 'resume_viewer.dart';

part 'portfolio_featured.dart';
part 'portfolio_profile.dart';
part 'portfolio_contact.dart';

Future<void> openPortfolioUrl(
  BuildContext context,
  Uri uri, {
  bool newTab = false,
}) async {
  if (!await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
        webOnlyWindowName: newTab ? '_blank' : null,
      ) &&
      context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Could not open $uri')));
  }
}

class SectionShell extends StatelessWidget {
  const SectionShell({
    super.key,
    required this.child,
    this.visible = true,
    this.bandColor = AppColors.background,
  });
  final Widget child;
  final bool visible;
  final Color bandColor;
  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.of(context).disableAnimations;
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: reduced ? Duration.zero : const Duration(milliseconds: 550),
      curve: Curves.easeOut,
      child: AnimatedSlide(
        offset: visible || reduced ? Offset.zero : const Offset(0, 0.035),
        duration: reduced ? Duration.zero : const Duration(milliseconds: 550),
        curve: Curves.easeOut,
        child: ColoredBox(
          color: bandColor,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1260),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: MediaQuery.sizeOf(context).width < 600 ? 20 : 32,
                  vertical: MediaQuery.sizeOf(context).width < 600 ? 64 : 80,
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    this.description,
  });
  final String eyebrow, title;
  final String? description;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          fontFamily: 'monospace',
          letterSpacing: 2,
          color: AppColors.accentText,
        ),
      ),
      const SizedBox(height: 12),
      Text(
        title,
        style: Theme.of(context).textTheme.displayMedium?.copyWith(
          fontSize: MediaQuery.sizeOf(context).width < 600 ? 32 : 40,
        ),
      ),
      if (description != null) ...[
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 690),
          child: Text(
            description!,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ],
    ],
  );
}

class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.color,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  @override
  Widget build(BuildContext context) => HoverSurface(
    padding: padding,
    color: color ?? AppColors.surface,
    child: child,
  );
}

/// Gives every card in a row the height of that row's tallest card.
class UniformCardGrid extends StatelessWidget {
  const UniformCardGrid({
    super.key,
    required this.columns,
    required this.children,
    this.gap = 16,
  });

  final int columns;
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var start = 0; start < children.length; start += columns) ...[
        if (start > 0) SizedBox(height: gap),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var column = 0; column < columns; column++) ...[
                if (column > 0) SizedBox(width: gap),
                Expanded(
                  child: start + column < children.length
                      ? children[start + column]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}

class Tag extends StatelessWidget {
  const Tag(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(999),
      border: Border.all(color: AppColors.border),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: AppColors.heading,
      ),
    ),
  );
}
