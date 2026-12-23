part of 'portfolio_sections.dart';

class AboutPortfolio extends StatelessWidget {
  const AboutPortfolio({super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final first = Text(
        'I am a Flutter developer building cross-platform applications across workforce management, healthcare, enterprise communication, retail, and e-commerce. I turn operational requirements into clear interfaces and dependable mobile workflows.',
        style: Theme.of(context).textTheme.bodyLarge,
      );
      final second = Text(
        'My work includes REST and Odoo JSON-RPC integration, Firebase services, real-time chat and calling, background location tracking, and maintainable Flutter architecture. I earned a BSc in Computer Science and Engineering from American International University-Bangladesh.',
        style: Theme.of(context).textTheme.bodyLarge,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            eyebrow: 'About me',
            title: 'Mobile engineering with a business mindset',
          ),
          const SizedBox(height: 22),
          if (constraints.maxWidth > 760)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: first),
                const SizedBox(width: 34),
                Expanded(child: second),
              ],
            )
          else ...[
            first,
            const SizedBox(height: 14),
            second,
          ],
          const SizedBox(height: 22),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Tag('Flutter applications'),
              Tag('Business workflows'),
              Tag('API integration'),
              Tag('Real-time features'),
              Tag('AI-powered features'),
            ],
          ),
        ],
      );
    },
  );
}

class ServicesPortfolio extends StatelessWidget {
  const ServicesPortfolio({super.key});
  static const services = <(IconData, String, String)>[
    (
      Icons.phone_android_rounded,
      'Cross-Platform Mobile App Development',
      'Flutter apps designed for consistent Android and iOS experiences.',
    ),
    (
      Icons.business_center_outlined,
      'Custom Business Application Development',
      'Practical workflows for teams, inventory, sales, and operations.',
    ),
    (
      Icons.api_rounded,
      'API & Backend Integration (REST & JSON-RPC)',
      'Connect mobile interfaces with REST and JSON-RPC services.',
    ),
    (
      Icons.cloud_outlined,
      'Firebase Integration (Auth, Firestore, FCM, Storage)',
      'Authentication, data storage, files, and messaging features.',
    ),
    (
      Icons.auto_awesome_outlined,
      'AI-Powered Application Development',
      'Integrate intelligent features into useful mobile workflows.',
    ),
    (
      Icons.forum_outlined,
      'Real-Time Chat & Communication',
      'Messaging, channels, and calling experiences.',
    ),
  ];
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeading(
        eyebrow: 'What I do',
        title: 'Services',
        description:
            'Focused development support for teams and clients building useful mobile products.',
      ),
      const SizedBox(height: 28),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 850
              ? 3
              : constraints.maxWidth > 520
              ? 2
              : 1;
          return UniformCardGrid(
            columns: columns,
            children: services
                .map(
                  (item) => SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(item.$1, color: AppColors.primary, size: 30),
                        const SizedBox(height: 18),
                        Text(
                          item.$2,
                          style: const TextStyle(
                            color: AppColors.heading,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.$3,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    ],
  );
}

class SkillsPortfolio extends StatelessWidget {
  const SkillsPortfolio({super.key});
  static const skills = <(IconData, String, List<String>)>[
    (
      Icons.phone_android,
      'Mobile Development',
      ['Flutter', 'Dart', 'Android', 'Java'],
    ),
    (
      Icons.layers_outlined,
      'State Management',
      ['Provider', 'GetX', 'Riverpod'],
    ),
    (
      Icons.account_tree_outlined,
      'Architecture',
      ['MVC', 'MVVM', 'Clean Architecture'],
    ),
    (
      Icons.api,
      'Backend & APIs',
      ['REST API', 'JSON-RPC', 'Odoo', 'NestJS', 'TypeScript'],
    ),
    (
      Icons.cloud_outlined,
      'Firebase',
      ['Authentication', 'Firestore', 'FCM', 'Storage'],
    ),
    (Icons.storage_outlined, 'Databases', ['PostgreSQL', 'MySQL', 'SQLite']),
    (
      Icons.forum_outlined,
      'Real-Time Communication',
      ['Agora', 'WebSockets', 'SSE'],
    ),
    (
      Icons.construction_outlined,
      'Development Tools',
      ['Git', 'GitHub', 'Android Studio', 'Postman'],
    ),
    (Icons.rocket_launch_outlined, 'CI/CD', ['GitHub Actions']),
  ];
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeading(
        eyebrow: 'Toolbox',
        title: 'Technical skills',
        description:
            'Technologies and practices I use across mobile product development.',
      ),
      const SizedBox(height: 28),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 900
              ? 3
              : constraints.maxWidth > 560
              ? 2
              : 1;
          return UniformCardGrid(
            columns: columns,
            children: skills
                .map(
                  (item) => SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(item.$1, size: 22, color: AppColors.primary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.$2,
                                style: const TextStyle(
                                  color: AppColors.heading,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 17),
                        Wrap(
                          spacing: 7,
                          runSpacing: 7,
                          children: item.$3.map((name) => Tag(name)).toList(),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    ],
  );
}

class ExperiencePortfolio extends StatelessWidget {
  const ExperiencePortfolio({super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeading(eyebrow: 'Career', title: 'Professional experience'),
      const SizedBox(height: 26),
      LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth > 760;
          return UniformCardGrid(
            columns: wide ? 2 : 1,
            gap: 18,
            children: experiences
                .map(
                  (job) => SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Text(
                              job.company,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Tag(job.duration),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          job.position,
                          style: const TextStyle(
                            color: AppColors.accentText,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...job.description
                            .split(RegExp(r'\n+'))
                            .where((s) => s.trim().isNotEmpty)
                            .map(
                              (line) => Padding(
                                padding: const EdgeInsets.only(bottom: 7),
                                child: Text(
                                  '• ${line.replaceFirst(RegExp(r'^\*\s*'), '').trim()}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    ],
  );
}

class ProcessPortfolio extends StatelessWidget {
  const ProcessPortfolio({super.key});
  static const steps = [
    'Requirement Analysis',
    'Planning & UI/UX Design',
    'Development',
    'Backend Integration',
    'Testing & Quality Assurance',
    'Deployment & Maintenance',
  ];
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeading(eyebrow: 'How I work', title: 'Development process'),
      const SizedBox(height: 26),
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 1050
              ? 6
              : constraints.maxWidth > 520
              ? 3
              : 1;
          return UniformCardGrid(
            columns: columns,
            children: [
              for (var i = 0; i < steps.length; i++)
                SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}'.padLeft(2, '0'),
                        style: const TextStyle(
                          fontSize: 28,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        steps[i],
                        style: const TextStyle(
                          color: AppColors.heading,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class EducationPortfolio extends StatelessWidget {
  const EducationPortfolio({super.key});
  @override
  Widget build(BuildContext context) {
    final ordered = [education[1], education[0]];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(eyebrow: 'Background', title: 'Education'),
        const SizedBox(height: 26),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth > 650;
            return UniformCardGrid(
              columns: wide ? 2 : 1,
              children: ordered
                  .map(
                    (item) => SoftCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.school_outlined,
                            color: AppColors.primary,
                            size: 28,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            item.position,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.company,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 10),
                          Tag(item.duration),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}
