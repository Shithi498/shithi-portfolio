import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/colors.dart';
import '../sections/portfolio_sections.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = ScrollController();
  final _keys = {
    for (final name in const [
      'Home',
      'Projects',
      'About',
      'Services',
      'Skills',
      'Experience',
      'Contact',
    ])
      name: GlobalKey(),
  };
  String _active = 'Home';
  final Set<String> _revealed = {'Home'};

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateActive);
  }

  void _updateActive() {
    String current = 'Home';
    for (final entry in _keys.entries) {
      final context = entry.value.currentContext;
      if (context == null) continue;
      final box = context.findRenderObject() as RenderBox?;
      if (box != null && box.localToGlobal(Offset.zero).dy < 190) {
        current = entry.key;
      }
    }
    if (mounted && (current != _active || !_revealed.contains(current))) {
      setState(() {
        _active = current;
        _revealed.add(current);
      });
    }
  }

  void _go(String name) {
    final target = _keys[name]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.of(context).disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
      alignment: 0.055,
    );
    setState(() {
      _active = name;
      _revealed.add(name);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _Navigation(active: _active, onGo: _go),
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              child: Column(
                children: [
                  SectionShell(
                    key: _keys['Home'],
                    child: HeroPortfolio(onGo: _go),
                  ),
                  SectionShell(
                    key: _keys['Projects'],
                    visible: _revealed.contains('Projects'),
                    bandColor: AppColors.alternateBand,
                    child: const ProjectsPortfolio(),
                  ),
                  SectionShell(
                    key: _keys['About'],
                    visible: _revealed.contains('About'),
                    child: const AboutPortfolio(),
                  ),
                  SectionShell(
                    key: _keys['Services'],
                    visible: _revealed.contains('Services'),
                    bandColor: AppColors.alternateBand,
                    child: const ServicesPortfolio(),
                  ),
                  SectionShell(
                    key: _keys['Skills'],
                    visible: _revealed.contains('Skills'),
                    child: const SkillsPortfolio(),
                  ),
                  SectionShell(
                    key: _keys['Experience'],
                    visible: _revealed.contains('Experience'),
                    bandColor: AppColors.alternateBand,
                    child: const ExperiencePortfolio(),
                  ),
                  const SectionShell(child: ProcessPortfolio()),
                  const SectionShell(
                    bandColor: AppColors.alternateBand,
                    child: EducationPortfolio(),
                  ),
                  SectionShell(
                    key: _keys['Contact'],
                    visible: _revealed.contains('Contact'),
                    child: const ContactPortfolio(),
                  ),
                  const PortfolioFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Navigation extends StatelessWidget {
  const _Navigation({required this.active, required this.onGo});
  final String active;
  final ValueChanged<String> onGo;
  static const items = [
    'Home',
    'Projects',
    'About',
    'Services',
    'Skills',
    'Experience',
    'Contact',
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xF22D423F),
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1400),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: MediaQuery.sizeOf(context).width < 400
                        ? 16
                        : 22,
                  ),
                  child: SizedBox(
                    height: 72,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final compact = constraints.maxWidth < 1280;
                        return Row(
                          children: [
                            InkWell(
                              onTap: () => onGo('Home'),
                              child: const Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: AppColors.primary,
                                    child: Text(
                                      'S',
                                      style: TextStyle(
                                        color: AppColors.onPrimary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Shithi Roy',
                                    style: TextStyle(
                                      color: AppColors.heading,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 18,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            if (!compact)
                              ...items.map(
                                (name) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: TextButton(
                                    onPressed: () => onGo(name),
                                    style: TextButton.styleFrom(
                                      foregroundColor: active == name
                                          ? AppColors.accentText
                                          : AppColors.secondary,
                                    ),
                                    child: Text(
                                      name,
                                      style: TextStyle(
                                        fontWeight: active == name
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            if (!compact) const SizedBox(width: 12),
                            if (constraints.maxWidth > 460)
                              ElevatedButton(
                                onPressed: () => onGo('Contact'),
                                child: const Text('Hire Me'),
                              ),
                            if (compact)
                              PopupMenuButton<String>(
                                tooltip: 'Open navigation menu',
                                icon: const Icon(Icons.menu_rounded),
                                onSelected: onGo,
                                itemBuilder: (_) => items
                                    .map(
                                      (name) => PopupMenuItem(
                                        value: name,
                                        child: Text(
                                          name,
                                          style: TextStyle(
                                            color: name == active
                                                ? AppColors.accentText
                                                : AppColors.heading,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
