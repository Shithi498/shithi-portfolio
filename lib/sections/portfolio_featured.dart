part of 'portfolio_sections.dart';

class HeroPortfolio extends StatelessWidget {
  const HeroPortfolio({super.key, required this.onGo});
  final ValueChanged<String> onGo;
  Future<void> _download(BuildContext context) async {
    try {
      final bytes = await const ResumeViewer().generatePdf(PdfPageFormat.a4);
      await Printing.sharePdf(bytes: bytes, filename: 'Shithi_Roy_CV.pdf');
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'CV could not be generated. Please contact me for a copy.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth > 780;
      final copy = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'FLUTTER DEVELOPER  /  DHAKA, BANGLADESH',
            style: TextStyle(
              color: AppColors.accentText,
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            "Hi, I'm Shithi Roy",
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(fontSize: wide ? 58 : 42),
          ),
          const SizedBox(height: 18),
          Text(
            'Building intelligent mobile applications that solve real-world problems.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontSize: wide ? 28 : 23,
              height: 1.25,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'I build cross-platform Flutter applications for business and everyday use, connecting clean mobile experiences with REST APIs, Odoo JSON-RPC, Firebase, real-time communication, and AI-powered features.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                onPressed: () => onGo('Projects'),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text('View Projects'),
              ),
              OutlinedButton.icon(
                onPressed: () => _download(context),
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Download CV'),
              ),
              TextButton(
                onPressed: () => onGo('Contact'),
                child: const Text('Hire Me →'),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 4,
            children: [
              IconButton(
                tooltip: 'GitHub profile',
                onPressed: () =>
                    openPortfolioUrl(context, Uri.parse(AppConstants.github)),
                icon: const Icon(Icons.code_rounded),
              ),
              IconButton(
                tooltip: 'LinkedIn profile',
                onPressed: () =>
                    openPortfolioUrl(context, Uri.parse(AppConstants.linkedin)),
                icon: const Icon(Icons.work_outline_rounded),
              ),
            ],
          ),
        ],
      );
      final portraitSize = wide
          ? (constraints.maxWidth > 1050 ? 248.0 : 216.0)
          : (constraints.maxWidth > 600 ? 206.0 : 178.0);
      final visual = SoftCard(
        color: AppColors.elevatedSurface,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfilePortrait(diameter: portraitSize),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _heroBadge(Icons.phone_android_rounded, 'Flutter + Dart'),
                _heroBadge(Icons.bolt_rounded, 'Apps that work'),
              ],
            ),
          ],
        ),
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 62, child: copy),
                  const SizedBox(width: 30),
                  Expanded(flex: 38, child: visual),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [copy, const SizedBox(height: 24), visual],
              ),
      );
    },
  );
  Widget _heroBadge(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.elevatedSurface,
      borderRadius: BorderRadius.circular(13),
      boxShadow: const [BoxShadow(color: Color(0x1C123D3B), blurRadius: 16)],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: AppColors.primary),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.heading,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ],
    ),
  );
}

class ProjectsPortfolio extends StatefulWidget {
  const ProjectsPortfolio({super.key});
  @override
  State<ProjectsPortfolio> createState() => _ProjectsPortfolioState();
}

class _ProjectsPortfolioState extends State<ProjectsPortfolio> {
  int? activeProject;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeading(
        eyebrow: 'Selected work',
        title: 'Projects',
        description:
            'Mobile products spanning healthcare, workforce operations, retail, communication, and commerce.',
      ),
      const SizedBox(height: 26),
      LayoutBuilder(
        builder: (context, constraints) {
          const gap = 18.0;
          final desktop = constraints.maxWidth >= 1040;
          final tablet = constraints.maxWidth >= 640;
          final unit = (constraints.maxWidth - 11 * gap) / 12;
          Widget card(
            int index,
            double width,
            double height,
            bool horizontal,
          ) => SizedBox(
            width: width,
            height: height,
            child: _ProjectCard(
              key: ValueKey(featuredProjects[index].title),
              project: featuredProjects[index],
              horizontal: horizontal,
              receded: activeProject != null && activeProject != index,
              onEmphasisChanged: (active) => setState(() {
                if (active) {
                  activeProject = index;
                } else if (activeProject == index) {
                  activeProject = null;
                }
              }),
            ),
          );
          if (desktop) {
            double span(int count) => unit * count + gap * (count - 1);
            Widget row(List<int> indices, List<int> spans, double height) {
              final widths = [for (final count in spans) span(count)];
              final lefts = <double>[];
              var left = 0.0;
              for (final width in widths) {
                lefts.add(left);
                left += width + gap;
              }
              return SizedBox(
                height: height,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var i = 0; i < indices.length; i++)
                      Positioned(
                        key: ValueKey(indices[i]),
                        left: lefts[i],
                        top: 0,
                        child: card(
                          indices[i],
                          widths[i],
                          height,
                          indices[i] == 0,
                        ),
                      ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                row(const [0, 1], const [7, 5], 400),
                const SizedBox(height: gap),
                row(const [2, 3, 4], const [4, 4, 4], 420),
                const SizedBox(height: gap),
                card(5, constraints.maxWidth, 290, true),
              ],
            );
          }
          final width = tablet
              ? (constraints.maxWidth - gap) / 2
              : constraints.maxWidth;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (var i = 0; i < featuredProjects.length; i++)
                card(i, width, tablet ? 480 : 470, false),
            ],
          );
        },
      ),
    ],
  );
}

class _ProjectCard extends StatefulWidget {
  const _ProjectCard({
    super.key,
    required this.project,
    required this.horizontal,
    required this.receded,
    required this.onEmphasisChanged,
  });
  final Project project;
  final bool horizontal;
  final bool receded;
  final ValueChanged<bool> onEmphasisChanged;
  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool hovered = false;
  bool focused = false;

  void _setEmphasis({bool? hover, bool? focus}) {
    final before = hovered || focused;
    setState(() {
      hovered = hover ?? hovered;
      focused = focus ?? focused;
    });
    final after = hovered || focused;
    if (before != after) widget.onEmphasisChanged(after);
  }

  void _openDetails() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ProjectCaseStudy(project: widget.project),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final active = hovered || focused;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final project = widget.project;
    final screens = presentationFor(project).screens;
    final previewScreens =
        project.title == 'Fish Marketplace App' && screens.length >= 4
        ? [screens.first, screens[3]]
        : screens.take(2).toList();
    final information = _ProjectCardInformation(
      project: project,
      hovered: active,
      onOpen: _openDetails,
    );
    final preview = ProjectPhoneComposition(
      project: project,
      screens: previewScreens,
      hovered: active,
    );
    final card = Focus(
      skipTraversal: true,
      onFocusChange: (value) => _setEmphasis(focus: value),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _setEmphasis(hover: true),
        onExit: (_) => _setEmphasis(hover: false),
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 280),
          curve: const Cubic(0.22, 1, 0.36, 1),
          transform: Matrix4.identity()
            ..setEntry(3, 2, .0004)
            ..translateByDouble(
              0,
              active && !reduceMotion ? -8 : 0,
              active && !reduceMotion ? 24 : 0,
              1,
            )
            ..scaleByDouble(
              active && !reduceMotion ? 1.025 : 1,
              active && !reduceMotion ? 1.025 : 1,
              1,
              1,
            ),
          decoration: BoxDecoration(
            color: active ? AppColors.elevatedSurface : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active
                  ? AppColors.primary.withValues(alpha: 0.85)
                  : AppColors.border,
            ),
            boxShadow: active
                ? [
                    const BoxShadow(
                      color: Color(0xAD000000),
                      blurRadius: 52,
                      spreadRadius: -14,
                      offset: Offset(0, 24),
                    ),
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.5),
                      spreadRadius: 1,
                    ),
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.18),
                      blurRadius: 32,
                    ),
                  ]
                : const [],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _openDetails,
              borderRadius: BorderRadius.circular(16),
              child: widget.horizontal
                  ? Row(
                      children: [
                        if (project.title != 'MediFamily AI')
                          Expanded(flex: 52, child: information),
                        Expanded(
                          flex: 48,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: preview,
                          ),
                        ),
                        if (project.title == 'MediFamily AI')
                          Expanded(flex: 52, child: information),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(
                          flex: 38,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: preview,
                          ),
                        ),
                        Expanded(flex: 62, child: information),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
    return TweenAnimationBuilder<double>(
      tween: Tween(end: widget.receded ? 1 : 0),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 260),
      curve: const Cubic(0.22, 1, 0.36, 1),
      builder: (context, amount, child) {
        final saturation = 1 - .4 * amount;
        final brightness = 1 - .18 * amount;
        final red = .2126 * (1 - saturation);
        final green = .7152 * (1 - saturation);
        final blue = .0722 * (1 - saturation);
        final matrix = <double>[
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
        ];
        return Transform.scale(
          scale: 1 - .03 * amount,
          child: Opacity(
            opacity: 1 - .62 * amount,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: 2 * amount,
                sigmaY: 2 * amount,
              ),
              child: ColorFiltered(
                colorFilter: ColorFilter.matrix(matrix),
                child: child!,
              ),
            ),
          ),
        );
      },
      child: active
          ? ColorFiltered(
              colorFilter: const ColorFilter.matrix([
                1.03,
                0,
                0,
                0,
                0,
                0,
                1.03,
                0,
                0,
                0,
                0,
                0,
                1.03,
                0,
                0,
                0,
                0,
                0,
                1,
                0,
              ]),
              child: card,
            )
          : card,
    );
  }
}

class _ProjectCardInformation extends StatelessWidget {
  const _ProjectCardInformation({
    required this.project,
    required this.hovered,
    required this.onOpen,
  });

  final Project project;
  final bool hovered;
  final VoidCallback onOpen;

  String get previewDescription => switch (project.title) {
    'MediFamily AI' => project.description,
    'Field Force App' =>
      'Helps field teams manage attendance, journeys, and work hours with location-aware records.',
    'Sales Purchase App' =>
      'Brings inventory, purchases, sales, invoices, and business reports into one mobile workflow.',
    'Discuss App' =>
      'Keeps teams connected through messaging, channels, file sharing, and audio or video calls.',
    'Hospital Management App' =>
      'Supports patient care with appointments, prescriptions, medical records, and invoices.',
    'Fish Marketplace App' =>
      'Makes fish products easy to browse and order with cart, checkout, and delivery options.',
    _ => project.description,
  };

  IconData _technologyIcon(String value) {
    final tech = value.toLowerCase();
    if (tech.contains('flutter') || tech.contains('dart')) {
      return Icons.phone_android_rounded;
    }
    if (tech.contains('firebase')) return Icons.local_fire_department_outlined;
    if (tech.contains('api') || tech.contains('json')) return Icons.api_rounded;
    if (tech.contains('provider')) return Icons.account_tree_outlined;
    if (tech.contains('mvc')) return Icons.layers_outlined;
    return Icons.code_rounded;
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(13, 15, 17, 13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          project.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.heading,
            fontSize: 22,
            height: 1.15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          previewDescription,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 11),
        if (project.technologies.isNotEmpty)
          Wrap(
            spacing: 5,
            runSpacing: 5,
            children: [
              for (final tech
                  in (presentationFor(project).previewTechnologies ??
                      project.technologies.take(4)))
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _technologyIcon(tech),
                        size: 13,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        tech,
                        style: const TextStyle(
                          color: AppColors.heading,
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        const Spacer(),
        TextButton(
          onPressed: onOpen,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: AppColors.accentText,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'View Details',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 4),
              AnimatedContainer(
                duration: MediaQuery.of(context).disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                curve: const Cubic(0.22, 1, 0.36, 1),
                transform: Matrix4.translationValues(hovered ? 3 : 0, 0, 0),
                child: const Icon(Icons.arrow_forward_rounded, size: 17),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
