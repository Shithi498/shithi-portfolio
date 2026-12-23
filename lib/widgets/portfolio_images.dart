import 'package:flutter/material.dart';
import '../core/colors.dart';
import '../model/project.dart';

/// The one portrait used on the portfolio. The source image keeps its ratio
/// while the circular viewport crops only the area outside the circle.
class ProfilePortrait extends StatelessWidget {
  const ProfilePortrait({super.key, required this.diameter});

  final double diameter;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    padding: const EdgeInsets.all(7),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.surface,
      border: Border.all(color: AppColors.primary, width: 2),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.24),
          blurRadius: 26,
          offset: const Offset(0, 11),
        ),
      ],
    ),
    child: ClipOval(
      child: Image.asset(
        'assets/profile_img.jpeg',
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        semanticLabel: 'Portrait of Shithi Roy',
      ),
    ),
  );
}

class MobileDeviceMockup extends StatefulWidget {
  const MobileDeviceMockup({
    super.key,
    required this.image,
    required this.title,
    this.height = 190,
    this.emphasized = false,
    this.fit = BoxFit.contain,
  });

  final String image;
  final String title;
  final double height;
  final bool emphasized;
  final BoxFit fit;

  @override
  State<MobileDeviceMockup> createState() => _MobileDeviceMockupState();
}

class _MobileDeviceMockupState extends State<MobileDeviceMockup> {
  static const _bezel = 3.0;
  double _imageRatio = .5;
  ImageStream? _stream;
  late final ImageStreamListener _listener = ImageStreamListener((
    info,
    synchronousCall,
  ) {
    final ratio = info.image.width / info.image.height;
    info.dispose();
    void update() {
      if (mounted && _imageRatio != ratio) {
        setState(() => _imageRatio = ratio);
      }
    }

    if (synchronousCall) {
      WidgetsBinding.instance.addPostFrameCallback((_) => update());
      WidgetsBinding.instance.scheduleFrame();
    } else {
      update();
    }
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveImage();
  }

  @override
  void didUpdateWidget(MobileDeviceMockup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.image != oldWidget.image) _resolveImage();
  }

  void _resolveImage() {
    final next = AssetImage(
      widget.image,
    ).resolve(createLocalImageConfiguration(context));
    if (_stream != null && _stream!.key == next.key) return;
    _stream?.removeListener(_listener);
    _stream = next..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final displayHeight = widget.height - _bezel * 2;
    final width = displayHeight * _imageRatio + _bezel * 2;
    final radius = (widget.height * .09).clamp(12.0, 23.0);
    return Container(
      height: widget.height,
      width: width,
      padding: const EdgeInsets.all(_bezel),
      decoration: BoxDecoration(
        color: const Color(0xFF141A19),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0xFF3C4745), width: .7),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF10201E,
            ).withValues(alpha: widget.emphasized ? .55 : .28),
            blurRadius: widget.emphasized ? 28 : 14,
            offset: Offset(0, widget.emphasized ? 14 : 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - _bezel),
        child: Image.asset(
          widget.image,
          width: displayHeight * _imageRatio,
          height: displayHeight,
          fit: widget.fit,
          filterQuality: FilterQuality.high,
          semanticLabel: '${widget.title} application screenshot',
        ),
      ),
    );
  }
}

class ProjectVisual extends StatelessWidget {
  const ProjectVisual({super.key, required this.project, this.height = 208});

  final Project project;
  final double height;

  bool get isMobileScreenshot =>
      project.image == 'assets/field_force.jpeg' ||
      project.image == 'assets/fish.jpeg';

  List<Color> get backgroundColors => switch (project.image) {
    'assets/projects/medifamily_ai/dashboard.webp' => const [
      Color(0xFF286B5E),
      Color(0xFF8FCDB5),
    ],
    'assets/field_force.jpeg' => const [Color(0xFF3A544F), Color(0xFF263835)],
    'assets/fish.jpeg' => const [Color(0xFF324A46), Color(0xFF1F4C47)],
    'assets/sales.png' => const [Color(0xFF344F50), Color(0xFF263835)],
    'assets/hospital.png' => const [Color(0xFF3A544F), Color(0xFF254C49)],
    'assets/discuss.png' => const [Color(0xFF324A46), Color(0xFF263835)],
    _ => const [Color(0xFF3A544F), Color(0xFF263835)],
  };

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: double.infinity,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: backgroundColors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          right: -35,
          top: -45,
          child: Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.25),
            ),
          ),
        ),
        if (!project.hasImage)
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.health_and_safety_outlined,
                color: Color(0xFF203D38),
                size: 40,
              ),
              SizedBox(height: 8),
              Text(
                'Visuals coming soon',
                style: TextStyle(
                  color: Color(0xFF203D38),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          )
        else if (isMobileScreenshot)
          MobileDeviceMockup(
            image: project.image,
            title: project.title,
            height: height - 20,
          )
        else if (project.image == 'assets/discuss.png')
          Container(
            width: 116,
            height: 116,
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.elevatedSurface,
              borderRadius: BorderRadius.circular(27),
              boxShadow: [
                BoxShadow(
                  color: AppColors.heading.withValues(alpha: 0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Image.asset(
              project.image,
              fit: BoxFit.contain,
              semanticLabel: '${project.title} project icon',
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            child: Image.asset(
              project.image,
              fit: BoxFit.contain,
              semanticLabel: '${project.title} project cover',
            ),
          ),
      ],
    ),
  );
}
