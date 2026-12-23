part of 'portfolio_sections.dart';

class ContactPortfolio extends StatefulWidget {
  const ContactPortfolio({super.key, this.sender});
  final ContactSender? sender;
  @override
  State<ContactPortfolio> createState() => _ContactPortfolioState();
}

class _ContactPortfolioState extends State<ContactPortfolio> {
  int? _activeLink;
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();
  final _website = TextEditingController();
  bool _sending = false;
  bool _sent = false;
  String? _feedback;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _message.dispose();
    _website.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    setState(() {
      _feedback = null;
      _sent = false;
    });
    if (!_form.currentState!.validate()) return;
    if (_website.text.trim().isNotEmpty) {
      setState(
        () => _feedback = 'Message could not be sent. Please try again.',
      );
      return;
    }
    setState(() => _sending = true);
    try {
      await (widget.sender ?? const HttpContactSender()).send(
        ContactMessage(
          name: _name.text.trim(),
          email: _email.text.trim(),
          message: _message.text.trim(),
          website: _website.text.trim(),
        ),
      );
      if (!mounted) return;
      _form.currentState!.reset();
      _name.clear();
      _email.clear();
      _message.clear();
      _website.clear();
      setState(() {
        _sent = true;
        _feedback = 'Message sent directly to ${AppConstants.email}.';
      });
    } on ContactSendException catch (error) {
      if (mounted) setState(() => _feedback = error.message);
    } catch (_) {
      if (mounted) {
        setState(
          () => _feedback = 'Message could not be sent. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeading(
        eyebrow: 'Get in touch',
        title: "Let's build something useful",
        description:
            'For a role, a project, or an existing application that needs attention, reach out through the channel you prefer.',
      ),
      const SizedBox(height: 28),
      LayoutBuilder(
        builder: (context, constraints) {
          final links = <(IconData, String, String, Uri?)>[
            (
              Icons.email_outlined,
              'Email',
              AppConstants.email,
              Uri(scheme: 'mailto', path: AppConstants.email),
            ),
            (
              Icons.call_outlined,
              'Phone',
              AppConstants.phone,
              Uri(scheme: 'tel', path: AppConstants.phone),
            ),
            (
              Icons.chat_outlined,
              'WhatsApp',
              'Message on WhatsApp',
              Uri.parse(
                'https://wa.me/${AppConstants.phone.replaceAll('+', '')}?text=${Uri.encodeComponent('Hello Shithi, I would like to discuss a Flutter development opportunity.')}',
              ),
            ),
            (
              Icons.work_outline,
              'LinkedIn',
              'linkedin.com/in/shithiroy498',
              Uri.parse(AppConstants.linkedin),
            ),
            (
              Icons.code_outlined,
              'GitHub',
              'github.com/Shithi498',
              Uri.parse(AppConstants.github),
            ),
            (
              Icons.location_on_outlined,
              'Location',
              AppConstants.location,
              null,
            ),
          ];
          final details = SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Let's Build Something Useful",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                // ...links.asMap().entries.map(
                //   (entry) => HoverSurface(
                //     onEmphasisChanged: (active) =>
                //         setState(() => _activeLink = active ? entry.key : null),
                //     padding: EdgeInsets.zero,
                //     color: AppColors.surface,
                //     radius: 12,
                //     child: SizedBox(
                //       height: 76,
                //       child: ListTile(
                //         contentPadding: EdgeInsets.zero,
                //         leading: Icon(entry.value.$1, color: AppColors.primary),
                //         title: Text(
                //           entry.value.$2,
                //           style: const TextStyle(fontWeight: FontWeight.w700),
                //         ),
                //         subtitle: Text(entry.value.$3),
                //         trailing: entry.value.$4 == null
                //             ? null
                //             : AnimatedContainer(
                //                 duration:
                //                     MediaQuery.of(context).disableAnimations
                //                     ? Duration.zero
                //                     : const Duration(milliseconds: 220),
                //                 curve: const Cubic(0.22, 1, 0.36, 1),
                //                 transform: Matrix4.translationValues(
                //                   _activeLink == entry.key ? 3 : 0,
                //                   0,
                //                   0,
                //                 ),
                //                 child: Icon(
                //                   Icons.arrow_outward_rounded,
                //                   size: 17,
                //                   color: _activeLink == entry.key
                //                       ? AppColors.accentText
                //                       : AppColors.secondary,
                //                 ),
                //               ),
                //         onTap: entry.value.$4 == null
                //             ? null
                //             : () => openPortfolioUrl(context, entry.value.$4!),
                //       ),
                //     ),
                //   ),
                // ),

                ...links.asMap().entries.map(
                      (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: HoverSurface(
                      onEmphasisChanged: (active) =>
                          setState(() => _activeLink = active ? entry.key : null),
                      padding: EdgeInsets.zero,
                      color: AppColors.surface,
                      radius: 12,
                      child: SizedBox(
                        height: 76,
                        child: Center(
                          child: ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                            horizontalTitleGap: 12,
                            minLeadingWidth: 24,
                            leading: Icon(entry.value.$1, color: AppColors.primary),
                            title: Text(
                              entry.value.$2,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(entry.value.$3),
                            trailing: entry.value.$4 == null
                                ? null
                                : AnimatedContainer(
                              duration: MediaQuery.of(context).disableAnimations
                                  ? Duration.zero
                                  : const Duration(milliseconds: 220),
                              curve: const Cubic(0.22, 1, 0.36, 1),
                              transform: Matrix4.translationValues(
                                _activeLink == entry.key ? 3 : 0,
                                0,
                                0,
                              ),
                              child: Icon(
                                Icons.arrow_outward_rounded,
                                size: 17,
                                color: _activeLink == entry.key
                                    ? AppColors.accentText
                                    : AppColors.secondary,
                              ),
                            ),
                            onTap: entry.value.$4 == null
                                ? null
                                : () => openPortfolioUrl(context, entry.value.$4!),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
          final form = SoftCard(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Let's Build Something useful",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Send a message directly to shithi.roysis@gmail.com.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _name,
                    inputFormatters: [LengthLimitingTextInputFormatter(80)],
                    decoration: const InputDecoration(labelText: 'Your name'),
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.isEmpty) return 'Enter your name';
                      if (value.length > 80) {
                        return 'Use 80 characters or fewer';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    inputFormatters: [LengthLimitingTextInputFormatter(254)],
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                    ),
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.length > 254 ||
                          !RegExp(
                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                          ).hasMatch(value)) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _message,
                    inputFormatters: [LengthLimitingTextInputFormatter(5000)],
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText: 'Tell me about your project',
                    ),
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.isEmpty) return 'Enter a message';
                      if (value.length > 5000) {
                        return 'Use 5000 characters or fewer';
                      }
                      return null;
                    },
                  ),
                  Offstage(
                    child: TextFormField(
                      controller: _website,
                      decoration: const InputDecoration(labelText: 'Website'),
                    ),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_outlined, size: 18),
                    label: Text(_sending ? 'Sending...' : 'Send Email'),
                  ),
                  if (_feedback != null) ...[
                    const SizedBox(height: 12),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _feedback!,
                        style: TextStyle(
                          color: _sent
                              ? AppColors.accentText
                              : const Color(0xFFFFC8BE),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
          return constraints.maxWidth > 760
              ? IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: details),
                      const SizedBox(width: 18),
                      Expanded(child: form),
                    ],
                  ),
                )
              : Column(children: [details, const SizedBox(height: 18), form]);
        },
      ),
    ],
  );
}

class PortfolioFooter extends StatelessWidget {
  const PortfolioFooter({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
    color: AppColors.alternateBand,
    child: Center(
      child: Text(
        '© 2026 Shithi Roy · Built with Flutter',
        style: const TextStyle(color: AppColors.secondary),
      ),
    ),
  );
}
