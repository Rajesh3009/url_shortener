import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/url_provider.dart';
import '../utils/constants.dart';
import '../widgets/glass_card.dart';
import '../widgets/gradient_button.dart';
import '../widgets/url_card.dart';
import '../widgets/stats_card.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _urlController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // Fetch URLs when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UrlProvider>(context, listen: false).fetchUrls();
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _handleShorten() async {
    if (_formKey.currentState!.validate()) {
      final urlProvider = Provider.of<UrlProvider>(context, listen: false);
      final success = await urlProvider.shortenUrl(_urlController.text.trim());

      if (success && mounted) {
        _urlController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('URL shortened successfully!'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
        );
      }
    }
  }

  Future<void> _handleLogout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final urlProvider = Provider.of<UrlProvider>(context, listen: false);

    await authProvider.logout();
    urlProvider.clear();

    if (mounted) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  Future<void> _handleUrlTap(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not launch $url'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 768;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const Icon(
                        Icons.link,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'URL Shortener',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                actions: [
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, _) {
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.md),
                        child: Row(
                          children: [
                            if (authProvider.userEmail != null) ...[
                              Text(
                                authProvider.userEmail!,
                                style: GoogleFonts.inter(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                            ],
                            IconButton(
                              onPressed: _handleLogout,
                              icon: const Icon(Icons.logout),
                              color: AppColors.error,
                              tooltip: 'Logout',
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),

              // Content
              SliverPadding(
                padding: EdgeInsets.all(
                  isMobile ? AppSpacing.md : AppSpacing.lg,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Hero Section
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 800),
                        child: Column(
                          children: [
                            const SizedBox(height: AppSpacing.lg),

                            Text(
                              'Shorten Your URLs',
                              style: GoogleFonts.poppins(
                                fontSize: isMobile ? 28 : 40,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.sm),

                            Text(
                              'Create short, memorable links in seconds',
                              style: GoogleFonts.inter(
                                fontSize: isMobile ? 14 : 18,
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.xxl),

                            // URL Input Form
                            GlassCard(
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    TextFormField(
                                      controller: _urlController,
                                      style: const TextStyle(
                                        color: AppColors.textPrimary,
                                      ),
                                      decoration: InputDecoration(
                                        labelText: 'Enter your long URL',
                                        hintText:
                                            'https://example.com/very/long/url',
                                        hintStyle: TextStyle(
                                          color: AppColors.textHint.withOpacity(
                                            0.5,
                                          ),
                                        ),
                                        labelStyle: const TextStyle(
                                          color: AppColors.textSecondary,
                                        ),
                                        prefixIcon: const Icon(
                                          Icons.link,
                                          color: AppColors.primary,
                                        ),
                                        filled: true,
                                        fillColor: AppColors.surface,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.md,
                                          ),
                                          borderSide: BorderSide.none,
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.md,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.surfaceLight
                                                .withOpacity(0.3),
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.md,
                                          ),
                                          borderSide: const BorderSide(
                                            color: AppColors.primary,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Please enter a URL';
                                        }
                                        final urlProvider =
                                            Provider.of<UrlProvider>(
                                              context,
                                              listen: false,
                                            );
                                        if (!urlProvider.isValidUrl(value)) {
                                          return 'Please enter a valid URL (must start with http:// or https://)';
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: AppSpacing.lg),

                                    Consumer<UrlProvider>(
                                      builder: (context, urlProvider, _) {
                                        return GradientButton(
                                          text: 'Shorten URL',
                                          onPressed: _handleShorten,
                                          isLoading: urlProvider.isLoading,
                                          icon: Icons.content_cut,
                                        );
                                      },
                                    ),

                                    // Error message
                                    Consumer<UrlProvider>(
                                      builder: (context, urlProvider, _) {
                                        if (urlProvider.errorMessage != null) {
                                          return Container(
                                            padding: const EdgeInsets.all(
                                              AppSpacing.md,
                                            ),
                                            margin: const EdgeInsets.only(
                                              top: AppSpacing.lg,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.error
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppRadius.sm,
                                                  ),
                                              border: Border.all(
                                                color: AppColors.error,
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.error,
                                                  color: AppColors.error,
                                                  size: 20,
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.sm,
                                                ),
                                                Expanded(
                                                  child: SelectableText(
                                                    urlProvider.errorMessage!,
                                                    style: const TextStyle(
                                                      color: AppColors.error,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }
                                        return const SizedBox.shrink();
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xxl),

                            // Statistics
                            Consumer<UrlProvider>(
                              builder: (context, urlProvider, _) {
                                return LayoutBuilder(
                                  builder: (context, constraints) {
                                    if (isMobile) {
                                      return Column(
                                        children: [
                                          StatsCard(
                                            title: 'Total URLs',
                                            value: '${urlProvider.urls.length}',
                                            icon: Icons.link,
                                            gradient: AppColors.primaryGradient,
                                          ),
                                          const SizedBox(height: AppSpacing.md),
                                          StatsCard(
                                            title: 'Total Clicks',
                                            value: '${urlProvider.totalClicks}',
                                            icon: Icons.mouse,
                                            gradient: AppColors.accentGradient,
                                          ),
                                        ],
                                      );
                                    }

                                    return Row(
                                      children: [
                                        Expanded(
                                          child: StatsCard(
                                            title: 'Total URLs',
                                            value: '${urlProvider.urls.length}',
                                            icon: Icons.link,
                                            gradient: AppColors.primaryGradient,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.md),
                                        Expanded(
                                          child: StatsCard(
                                            title: 'Total Clicks',
                                            value: '${urlProvider.totalClicks}',
                                            icon: Icons.mouse,
                                            gradient: AppColors.accentGradient,
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                            const SizedBox(height: AppSpacing.xxl),

                            // URL History
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Your Shortened URLs',
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),

                            Consumer<UrlProvider>(
                              builder: (context, urlProvider, _) {
                                if (urlProvider.isLoading &&
                                    urlProvider.urls.isEmpty) {
                                  return const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(AppSpacing.xxl),
                                      child: CircularProgressIndicator(
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  );
                                }

                                if (urlProvider.urls.isEmpty) {
                                  return GlassCard(
                                    child: Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(
                                          AppSpacing.xxl,
                                        ),
                                        child: Column(
                                          children: [
                                            Icon(
                                              Icons.link_off,
                                              size: 64,
                                              color: AppColors.textHint
                                                  .withOpacity(0.5),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.md,
                                            ),
                                            Text(
                                              'No URLs yet',
                                              style: GoogleFonts.inter(
                                                fontSize: 18,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.sm,
                                            ),
                                            Text(
                                              'Start by shortening your first URL above',
                                              style: GoogleFonts.inter(
                                                fontSize: 14,
                                                color: AppColors.textHint,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                return Column(
                                  children: urlProvider.urls.map((url) {
                                    return UrlCard(
                                      url: url,
                                      onTap: () => _handleUrlTap(url.shortUrl),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
