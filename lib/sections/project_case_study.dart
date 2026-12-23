import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import '../core/colors.dart';
import '../core/constants.dart';
import '../data/project_presentation.dart';
import '../data/projects.dart';
import '../model/project.dart';
import '../widgets/portfolio_images.dart';
import '../widgets/hover_surface.dart';
import 'portfolio_sections.dart';

class ProjectCaseStudy extends StatelessWidget {
  const ProjectCaseStudy({super.key, required this.project});
  final Project project;

  @override
  Widget build(BuildContext context) {
    final presentation = presentationFor(project);
    final index = featuredProjects.indexOf(project);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _CaseHeader(onBack: () => Navigator.pop(context)),
            Expanded(
              child: SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1150),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: MediaQuery.sizeOf(context).width < 600
                            ? 18
                            : 30,
                        vertical: 30,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            project.title,
                            style: Theme.of(context).textTheme.displayMedium
                                ?.copyWith(
                                  fontSize:
                                      MediaQuery.sizeOf(context).width < 600
                                      ? 34
                                      : 46,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            project.subtitle,
                            style: Theme.of(
                              context,
                            ).textTheme.bodyLarge?.copyWith(fontSize: 18),
                          ),
                          const SizedBox(height: 24),
                          ProjectScreenshotShowcase(
                            project: project,
                            screens: presentation.screens,
                          ),
                          const SizedBox(height: 20),
                          ProjectInformationBar(
                            project: project,
                            presentation: presentation,
                          ),
                          const SizedBox(height: 38),
                          _sectionTitle(context, 'Overview'),
                          const SizedBox(height: 12),
                          Text(
                            presentation.overview,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          if (project.features.isNotEmpty) ...[
                            const SizedBox(height: 38),
                            _sectionTitle(context, 'Key Features'),
                            const SizedBox(height: 18),
                            ProjectFeatureGrid(features: project.features),
                          ],
                          if (project.technologies.isNotEmpty) ...[
                            const SizedBox(height: 38),
                            _sectionTitle(context, 'Tech Stack'),
                            const SizedBox(height: 17),
                            ProjectTechStack(
                              technologies: project.technologies,
                            ),
                          ],
                          const SizedBox(height: 42),
                          ProjectNavigation(index: index),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) => Text(
    title,
    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26),
  );
}

class _CaseHeader extends StatelessWidget {
  const _CaseHeader({required this.onBack});
  final VoidCallback onBack;
  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.surface,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: Row(
          children: [
            const CircleAvatar(
              radius: 17,
              backgroundColor: AppColors.primary,
              child: Text(
                'S',
                style: TextStyle(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                AppConstants.name,
                style: TextStyle(
                  color: AppColors.heading,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onBack,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: Text(
                MediaQuery.sizeOf(context).width < 360
                    ? 'Projects'
                    : 'Back to Projects',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class ProjectScreenshotShowcase extends StatefulWidget {
  const ProjectScreenshotShowcase({
    super.key,
    required this.project,
    required this.screens,
  });
  final Project project;
  final List<ProjectScreen> screens;

  @override
  State<ProjectScreenshotShowcase> createState() =>
      _ProjectScreenshotShowcaseState();
}

class _ProjectScreenshotShowcaseState extends State<ProjectScreenshotShowcase> {
  static const _phoneHeight = 216.0;
  static const _itemWidth = 146.0;
  static const _itemGap = 24.0;
  static const _endPadding = 44.0;

  final ScrollController _scrollController = ScrollController();
  final GlobalKey _galleryKey = GlobalKey();
  int? _hoveredIndex;
  int? _focusedIndex;
  double _hoverCenterX = 0;
  double _scrollOffset = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollOffset != _scrollController.offset) {
      setState(() {
        _scrollOffset = _scrollController.offset;
        _hoveredIndex = null;
      });
    }
  }

  void _setHovered(int index, Offset globalCenter) {
    final box = _galleryKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    setState(() {
      _hoveredIndex = index;
      _hoverCenterX = box.globalToLocal(globalCenter).dx;
    });
  }

  Widget _spotlight(
    BoxConstraints constraints,
    List<ProjectScreen> items, {
    required bool scrolling,
  }) {
    final index = _hoveredIndex;
    final edge = scrolling ? 42.0 : 8.0;
    final boxWidth = (constraints.maxWidth - edge * 2).clamp(0.0, 205.0);
    final phoneHeight = (_phoneHeight * 1.5).clamp(
      0.0,
      constraints.maxHeight - 56,
    );
    final left = (_hoverCenterX - boxWidth / 2).clamp(
      edge,
      constraints.maxWidth - edge - boxWidth,
    );
    return Positioned.fill(
      child: AnimatedSwitcher(
        duration: MediaQuery.of(context).disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: .84, end: 1.0).animate(animation),
            child: child,
          ),
        ),
        child: index == null
            ? const SizedBox.expand(key: ValueKey('no-spotlight'))
            : Stack(
                key: ValueKey('spotlight-$index'),
                children: [
                  Positioned(
                    left: left,
                    top: (constraints.maxHeight - phoneHeight - 32) / 2,
                    width: boxWidth,
                    child: MouseRegion(
                      onExit: (_) {
                        if (_hoveredIndex == index) {
                          setState(() => _hoveredIndex = null);
                        }
                      },
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) => _ImagePreview(
                            screens: items,
                            initialIndex: index,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MobileDeviceMockup(
                              image: items[index].asset,
                              title: 'Spotlight: ${items[index].label}',
                              height: phoneHeight,
                              emphasized: true,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              items[index].label,
                              maxLines: 2,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: AppColors.heading,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _scroll(int direction) {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final step = position.viewportDimension * .8;
    final target = (_scrollController.offset + direction * step).clamp(
      0.0,
      position.maxScrollExtent,
    );
    _scrollController.animateTo(
      target,
      duration: MediaQuery.of(context).disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _arrow({required bool previous, required bool enabled}) => SizedBox(
    width: 40,
    child: Center(
      child: IconButton(
        tooltip: previous ? 'Previous screenshots' : 'Next screenshots',
        onPressed: enabled ? () => _scroll(previous ? -1 : 1) : null,
        icon: Icon(
          previous ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
        ),
        color: AppColors.heading,
        disabledColor: AppColors.muted.withValues(alpha: .45),
        style: IconButton.styleFrom(
          backgroundColor: AppColors.elevatedSurface.withValues(alpha: .82),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final items = widget.screens.isNotEmpty
        ? widget.screens
        : (widget.project.image == 'assets/field_force.jpeg' ||
                  widget.project.image == 'assets/fish.jpeg'
              ? [ProjectScreen(widget.project.image, 'App screen')]
              : <ProjectScreen>[]);
    final visual = ProjectVisual(project: widget.project, height: 280);
    final activeIndex = _focusedIndex ?? _hoveredIndex;
    return Container(
      key: _galleryKey,
      height: 380,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: ProjectVisual(project: widget.project).backgroundColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: items.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(15),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: visual,
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final total =
                    items.length * _itemWidth +
                    (items.length - 1) * _itemGap +
                    _endPadding * 2;
                final scrolling = total > constraints.maxWidth;
                final canGoBack = scrolling && _scrollOffset > 1;
                final canGoForward =
                    scrolling &&
                    (!_scrollController.hasClients ||
                        _scrollOffset <
                            _scrollController.position.maxScrollExtent - 1);
                final rowItems = [
                  for (var i = 0; i < items.length; i++)
                    SizedBox(
                      width: _itemWidth,
                      child: _ScreenshotTile(
                        key: ValueKey(items[i].asset),
                        screen: items[i],
                        index: i,
                        screens: items,
                        height: _phoneHeight,
                        active: activeIndex == i,
                        receded: activeIndex != null && activeIndex != i,
                        onHover: (center) => _setHovered(i, center),
                        onFocus: (value) =>
                            setState(() => _focusedIndex = value ? i : null),
                      ),
                    ),
                ];
                final track = scrolling
                    ? ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(
                          scrollbars: false,
                          dragDevices: {
                            PointerDeviceKind.touch,
                            PointerDeviceKind.mouse,
                            PointerDeviceKind.stylus,
                            PointerDeviceKind.trackpad,
                          },
                        ),
                        child: Scrollbar(
                          controller: _scrollController,
                          thumbVisibility: true,
                          thickness: 3,
                          radius: const Radius.circular(3),
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            scrollDirection: Axis.horizontal,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: _endPadding,
                              ),
                              child: Row(
                                children: [
                                  for (var i = 0; i < rowItems.length; i++) ...[
                                    if (i > 0) const SizedBox(width: _itemGap),
                                    rowItems[i],
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                    : Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < rowItems.length; i++) ...[
                              if (i > 0) const SizedBox(width: _itemGap),
                              rowItems[i],
                            ],
                          ],
                        ),
                      );
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: scrolling
                          ? Row(
                              children: [
                                _arrow(previous: true, enabled: canGoBack),
                                Expanded(child: track),
                                _arrow(previous: false, enabled: canGoForward),
                              ],
                            )
                          : track,
                    ),
                    _spotlight(constraints, items, scrolling: scrolling),
                  ],
                );
              },
            ),
    );
  }
}

class _ScreenshotTile extends StatelessWidget {
  const _ScreenshotTile({
    super.key,
    required this.screen,
    required this.index,
    required this.screens,
    required this.height,
    required this.active,
    required this.receded,
    required this.onHover,
    required this.onFocus,
  });
  final ProjectScreen screen;
  final int index;
  final List<ProjectScreen> screens;
  final double height;
  final bool active, receded;
  final ValueChanged<Offset> onHover;
  final ValueChanged<bool> onFocus;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.of(context).disableAnimations;
    return MouseRegion(
      onEnter: (_) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) {
          onHover(box.localToGlobal(box.size.center(Offset.zero)));
        }
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: receded ? 1 : 0),
        duration: reduced ? Duration.zero : const Duration(milliseconds: 260),
        curve: const Cubic(0.22, 1, 0.36, 1),
        builder: (context, amount, child) {
          final saturation = 1 - .2 * amount;
          final brightness = 1 - .12 * amount;
          final red = .2126 * (1 - saturation);
          final green = .7152 * (1 - saturation);
          final blue = .0722 * (1 - saturation);
          return Transform.translate(
            offset: Offset(0, reduced ? 0 : 4 * amount),
            child: Transform.scale(
              scale: reduced ? 1 : 1 - .03 * amount,
              child: Opacity(
                opacity: 1 - .3 * amount,
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                    sigmaX: 1.2 * amount,
                    sigmaY: 1.2 * amount,
                  ),
                  child: ColorFiltered(
                    colorFilter: ColorFilter.matrix([
                      brightness * (red + saturation),
                      brightness * green,
                      brightness * blue,
                      0,
                      0,
                      brightness * red,
                      brightness * (green + saturation),
                      brightness * blue,
                      0,
                      0,
                      brightness * red,
                      brightness * green,
                      brightness * (blue + saturation),
                      0,
                      0,
                      0,
                      0,
                      0,
                      1,
                      0,
                    ]),
                    child: child!,
                  ),
                ),
              ),
            ),
          );
        },
        child: AnimatedContainer(
          duration: reduced ? Duration.zero : const Duration(milliseconds: 280),
          curve: const Cubic(0.22, 1, 0.36, 1),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: active
                  ? AppColors.primary.withValues(alpha: .85)
                  : AppColors.border,
              width: 2,
            ),
            boxShadow: active
                ? [
                    const BoxShadow(
                      color: Color(0xB8000000),
                      blurRadius: 60,
                      spreadRadius: -14,
                      offset: Offset(0, 28),
                    ),
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: .25),
                      blurRadius: 36,
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color(0x40000000),
                      blurRadius: 16,
                      offset: Offset(0, 6),
                    ),
                  ],
          ),
          child: _tileContent(context),
        ),
      ),
    );
  }

  Widget _tileContent(BuildContext context) => SizedBox(
    width: 146,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onFocusChange: onFocus,
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) =>
                _ImagePreview(screens: screens, initialIndex: index),
          ),
          child: ColorFiltered(
            colorFilter: ColorFilter.matrix(
              active
                  ? const [
                      1.0712,
                      0,
                      0,
                      0,
                      -4,
                      0,
                      1.0712,
                      0,
                      0,
                      -4,
                      0,
                      0,
                      1.0712,
                      0,
                      -4,
                      0,
                      0,
                      0,
                      1,
                      0,
                    ]
                  : const [
                      1,
                      0,
                      0,
                      0,
                      0,
                      0,
                      1,
                      0,
                      0,
                      0,
                      0,
                      0,
                      1,
                      0,
                      0,
                      0,
                      0,
                      0,
                      1,
                      0,
                    ],
            ),
            child: MobileDeviceMockup(
              image: screen.asset,
              title: screen.label,
              height: height,
              emphasized: active,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: MediaQuery.of(context).disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 260),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          decoration: BoxDecoration(
            color: active ? AppColors.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            screen.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? AppColors.heading : AppColors.secondary,
            ),
          ),
        ),
      ],
    ),
  );
}

class ProjectInformationBar extends StatelessWidget {
  const ProjectInformationBar({
    super.key,
    required this.project,
    required this.presentation,
  });
  final Project project;
  final ProjectPresentation presentation;

  @override
  Widget build(BuildContext context) {
    final entries = <(IconData, String, String)>[
      if (presentation.role != null)
        (Icons.person_outline_rounded, 'Role', presentation.role!),
      if (presentation.projectType != null)
        (Icons.work_outline_rounded, 'Project type', presentation.projectType!),
      if (presentation.platform != null)
        (Icons.phone_android_rounded, 'Platform', presentation.platform!),
      if (presentation.architecture != null)
        (
          Icons.account_tree_outlined,
          'Architecture',
          presentation.architecture!,
        ),
      if (presentation.integration != null)
        (
          Icons.hub_outlined,
          'Backend / Integration',
          presentation.integration!,
        ),
    ];
    if (entries.isEmpty &&
        project.websiteUrl == null &&
        (project.liveUrl == null || !presentation.demoAvailable)) {
      return const SizedBox.shrink();
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.elevatedSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final info = [
            for (var i = 0; i < entries.length; i++)
              _InfoItem(
                icon: entries[i].$1,
                label: entries[i].$2,
                value: entries[i].$3,
              ),
          ];
          final buttons = <Widget>[
            if (project.websiteUrl != null)
              ElevatedButton.icon(
                onPressed: () => openPortfolioUrl(
                  context,
                  Uri.parse(project.websiteUrl!),
                  newTab: true,
                ),
                icon: const Icon(Icons.open_in_new_rounded, size: 15),
                label: const Text('Try Live App'),
              ),
            if (project.liveUrl != null && presentation.demoAvailable)
              ElevatedButton.icon(
                onPressed: () => openPortfolioUrl(
                  context,
                  Uri.parse(project.liveUrl!),
                  newTab: project.websiteUrl != null,
                ),
                icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                label: const Text('View Demonstration'),
              ),
          ];
          return constraints.maxWidth >= 800 &&
                  info.length <= 3 &&
                  buttons.length <= 1
              ? Row(
                  children: [
                    for (var i = 0; i < info.length; i++) ...[
                      Expanded(child: info[i]),
                      if (i < info.length - 1)
                        Container(
                          height: 34,
                          width: 1,
                          margin: const EdgeInsets.symmetric(horizontal: 15),
                          color: AppColors.accent,
                        ),
                    ],
                    if (buttons.isNotEmpty) ...[
                      const SizedBox(width: 15),
                      buttons.first,
                    ],
                  ],
                )
              : Wrap(
                  spacing: 18,
                  runSpacing: 15,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final item in info)
                      SizedBox(
                        width: constraints.maxWidth >= 500
                            ? (constraints.maxWidth - 18) / 2
                            : constraints.maxWidth,
                        child: item,
                      ),
                    ...buttons,
                  ],
                );
        },
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label, value;
  @override
  Widget build(BuildContext context) => HoverSurface(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    color: AppColors.elevatedSurface,
    radius: 12,
    child: Row(
      children: [
        Icon(icon, size: 21, color: AppColors.primary),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.heading,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class ProjectFeatureGrid extends StatelessWidget {
  const ProjectFeatureGrid({super.key, required this.features});
  final List<String> features;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth >= 850
          ? 3
          : constraints.maxWidth >= 540
          ? 2
          : 1;
      final width = (constraints.maxWidth - (columns - 1) * 14) / columns;
      return Wrap(
        spacing: 14,
        runSpacing: 14,
        children: [
          for (final feature in features)
            SizedBox(
              width: width,
              child: _FeatureCard(title: feature),
            ),
        ],
      );
    },
  );
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.title});
  final String title;
  IconData get icon {
    final value = title.toLowerCase();
    if (value == 'ai medicine assistant') return Icons.smart_toy_outlined;
    if (value == 'ai medicine scanner') return Icons.document_scanner_outlined;
    if (value == 'ai prescription scanner') return Icons.scanner_outlined;
    if (value == 'medicine cabinet') return Icons.medication_outlined;
    if (value == 'medication reminders') return Icons.alarm_outlined;
    if (value == 'medication adherence tracking') {
      return Icons.fact_check_outlined;
    }
    if (value == 'family health management') {
      return Icons.family_restroom_outlined;
    }
    if (value == 'emergency first aid') return Icons.emergency_outlined;
    if (value == 'ai credit wallet') {
      return Icons.account_balance_wallet_outlined;
    }
    if (value == 'cross-platform synchronization') return Icons.sync_outlined;
    if (value == 'secure authentication') return Icons.lock_outline_rounded;
    if (value == 'advertisement integration') {
      return Icons.ondemand_video_outlined;
    }
    if (value.contains('location') ||
        value.contains('geofence') ||
        value.contains('delivery')) {
      return Icons.location_on_outlined;
    }
    if (value.contains('chat') ||
        value.contains('message') ||
        value.contains('group') ||
        value.contains('channel')) {
      return Icons.forum_outlined;
    }
    if (value.contains('call')) {
      return Icons.call_outlined;
    }
    if (value.contains('invoice') ||
        value.contains('pdf') ||
        value.contains('receipt')) {
      return Icons.receipt_long_outlined;
    }
    if (value.contains('sales') ||
        value.contains('payment') ||
        value.contains('cash') ||
        value.contains('purchase')) {
      return Icons.payments_outlined;
    }
    if (value.contains('product') ||
        value.contains('stock') ||
        value.contains('inventory') ||
        value.contains('cart')) {
      return Icons.inventory_2_outlined;
    }
    if (value.contains('appointment') ||
        value.contains('patient') ||
        value.contains('medical') ||
        value.contains('prescription')) {
      return Icons.medical_services_outlined;
    }
    if (value.contains('task') || value.contains('to-do')) {
      return Icons.task_alt_outlined;
    }
    if (value.contains('report') ||
        value.contains('history') ||
        value.contains('timesheet')) {
      return Icons.insights_outlined;
    }
    return Icons.auto_awesome_outlined;
  }

  @override
  Widget build(BuildContext context) => HoverSurface(
    padding: const EdgeInsets.all(18),
    radius: 18,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 82),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 25),
          const SizedBox(height: 11),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.heading,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            featureDescription(title),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontSize: 13),
          ),
        ],
      ),
    ),
  );
}

class ProjectTechStack extends StatelessWidget {
  const ProjectTechStack({super.key, required this.technologies});
  final List<String> technologies;
  IconData _icon(String value) {
    final tech = value.toLowerCase();
    if (tech.contains('flutter') || tech.contains('android')) {
      return Icons.phone_android_rounded;
    }
    if (tech.contains('firebase')) {
      return Icons.local_fire_department_outlined;
    }
    if (tech.contains('api') ||
        tech.contains('json') ||
        tech.contains('odoo')) {
      return Icons.api_rounded;
    }
    if (tech.contains('map') || tech.contains('location')) {
      return Icons.map_outlined;
    }
    if (tech.contains('pdf') || tech.contains('printing')) {
      return Icons.description_outlined;
    }
    if (tech.contains('database')) {
      return Icons.storage_outlined;
    }
    return Icons.code_rounded;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => Wrap(
      spacing: 9,
      runSpacing: 9,
      children: technologies
          .map(
            (tech) => Container(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_icon(tech), color: AppColors.primary, size: 18),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      tech,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.heading,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    ),
  );
}

class ProjectNavigation extends StatelessWidget {
  const ProjectNavigation({super.key, required this.index});
  final int index;
  @override
  Widget build(BuildContext context) {
    final previous = index > 0 ? featuredProjects[index - 1] : null;
    final next = index >= 0 && index < featuredProjects.length - 1
        ? featuredProjects[index + 1]
        : null;
    void navigate(Project target) => Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ProjectCaseStudy(project: target)),
    );
    return Container(
      padding: const EdgeInsets.only(top: 20),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final buttons = <Widget>[
            if (previous != null)
              OutlinedButton.icon(
                onPressed: () => navigate(previous),
                icon: const Icon(Icons.arrow_back_rounded),
                label: Text('Previous: ${previous.title}'),
              ),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.grid_view_rounded),
              label: const Text('Back to Projects'),
            ),
            if (next != null)
              OutlinedButton.icon(
                onPressed: () => navigate(next),
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text('Next: ${next.title}'),
              ),
          ];
          return Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 10,
            runSpacing: 10,
            children: buttons,
          );
        },
      ),
    );
  }
}

class _ImagePreview extends StatefulWidget {
  const _ImagePreview({required this.screens, required this.initialIndex});
  final List<ProjectScreen> screens;
  final int initialIndex;
  @override
  State<_ImagePreview> createState() => _ImagePreviewState();
}

class _ImagePreviewState extends State<_ImagePreview> {
  late final PageController controller = PageController(
    initialPage: widget.initialIndex,
  );
  late int index = widget.initialIndex;

  void _changePage(int next) {
    if (MediaQuery.of(context).disableAnimations) {
      controller.jumpToPage(next);
    } else {
      controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    autofocus: true,
    onKeyEvent: (node, event) {
      if (event is! KeyDownEvent) return KeyEventResult.ignored;
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        Navigator.pop(context);
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowLeft && index > 0) {
        _changePage(index - 1);
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.arrowRight &&
          index < widget.screens.length - 1) {
        _changePage(index + 1);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    },
    child: Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 1000,
          maxHeight: MediaQuery.sizeOf(context).height - 24,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.screens[index].label,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text('${index + 1} / ${widget.screens.length}'),
                  IconButton(
                    tooltip: 'Close preview',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: controller,
                  itemCount: widget.screens.length,
                  onPageChanged: (value) => setState(() => index = value),
                  itemBuilder: (context, i) => Image.asset(
                    widget.screens[i].asset,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Previous screenshot',
                    onPressed: index == 0 ? null : () => _changePage(index - 1),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  IconButton(
                    tooltip: 'Next screenshot',
                    onPressed: index == widget.screens.length - 1
                        ? null
                        : () => _changePage(index + 1),
                    icon: const Icon(Icons.arrow_forward),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
