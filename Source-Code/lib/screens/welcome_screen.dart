import 'package:material_ui/material_ui.dart';

import '../core/app_config.dart';
import '../routes/app_routes.dart';
import '../services/locale_service.dart';
import '../widgets/animated_fade_slide.dart';
import '../widgets/language_switcher.dart';
import '../widgets/licensia_card.dart';
import '../widgets/responsive_layout.dart';

/// Welcome screen introducing LICENSIA, its purpose, benefits,
/// and legal awareness objectives, with working Get Started, Login, and Explore actions.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    this.onGetStarted,
    this.onLogin,
    this.onExplore,
  });

  final VoidCallback? onGetStarted;
  final VoidCallback? onLogin;
  final VoidCallback? onExplore;

  void _handleGetStarted(BuildContext context) {
    if (onGetStarted != null) {
      onGetStarted!();
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
  }

  void _handleExplore(BuildContext context) {
    if (onExplore != null) {
      onExplore!();
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.guide);
  }

  void _handleLogin(BuildContext context) {
    if (onLogin != null) {
      onLogin!();
      return;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => _LoginDialog(
        onSuccess: () {
          Navigator.of(ctx).pop();
          _handleGetStarted(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isWide = !ResponsiveLayout.isMobile(context);

    return ListenableBuilder(
      listenable: LocaleService.instance,
      builder: (context, _) {
        final l10n = LocaleService.instance.l10n;
        return Scaffold(
          appBar: AppBar(
            title: const Text(AppConfig.appName),
            actions: const [LanguageSwitcher()],
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 48 : 20,
                  vertical: 32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1000),
                  child: AnimatedFadeSlide(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Hero Header
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.verified_user_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    AppConfig.appName,
                                    style: theme.textTheme.headlineMedium?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    l10n.t('app_tagline'),
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 28),

                        // Purpose Banner
                        LicensiaCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.t('welcome_headline'),
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                l10n.t('welcome_body'),
                                style: theme.textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 20),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  FilledButton.icon(
                                    onPressed: () => _handleGetStarted(context),
                                    icon: const Icon(Icons.rocket_launch_rounded),
                                    label: Text(l10n.t('btn_get_started')),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => _handleLogin(context),
                                    icon: const Icon(Icons.login_rounded),
                                    label: Text(l10n.t('btn_login')),
                                  ),
                                  TextButton.icon(
                                    onPressed: () => _handleExplore(context),
                                    icon: const Icon(Icons.explore_outlined),
                                    label: Text(l10n.t('btn_explore')),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    const SizedBox(height: 24),

                    // Benefits & Legal Awareness Objectives
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 700 ? 3 : 1;
                        const items = [
                          _FeatureInfo(
                            icon: Icons.gavel_rounded,
                            title: 'Legal Awareness',
                            description:
                                'Clear, accessible guidance on licensing laws, compliance duties, and statutory rights.',
                          ),
                          _FeatureInfo(
                            icon: Icons.shield_outlined,
                            title: 'Compliance Clarity',
                            description:
                                'Stay ahead of renewals, documentation, and regulatory checkpoints without guesswork.',
                          ),
                          _FeatureInfo(
                            icon: Icons.devices_rounded,
                            title: 'Unified Access',
                            description:
                                'Seamless experience across Android APK and Web Portal from one shared platform.',
                          ),
                        ];

                        if (columns == 1) {
                          return Column(
                            children: items
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _FeatureCard(item: item),
                                  ),
                                )
                                .toList(),
                          );
                        }

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: items
                              .map(
                                (item) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 6),
                                    child: _FeatureCard(item: item),
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
        );
      },
    );
  }
}

class _FeatureInfo {
  const _FeatureInfo({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.item});

  final _FeatureInfo item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return LicensiaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: colors.primary, size: 22),
          ),
          const SizedBox(height: 12),
          Text(item.title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(item.description, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _LoginDialog extends StatefulWidget {
  const _LoginDialog({required this.onSuccess});

  final VoidCallback onSuccess;

  @override
  State<_LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<_LoginDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sign in to LICENSIA'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              validator: (v) =>
                  (v == null || !v.contains('@')) ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline),
              ),
              validator: (v) =>
                  (v == null || v.length < 6) ? 'Minimum 6 characters' : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              widget.onSuccess();
            }
          },
          child: const Text('Login'),
        ),
      ],
    );
  }
}
