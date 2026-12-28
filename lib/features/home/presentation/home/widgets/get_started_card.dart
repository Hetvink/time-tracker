import 'package:flutter/material.dart';
import 'package:time_trak/core/constants/app_env.dart';
import 'package:time_trak/core/constants/app_strings.dart';
import 'package:time_trak/core/widgets/ui_kit.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shown until the first session arrives.
class GetStartedCard extends StatelessWidget {
  const GetStartedCard({super.key});

  @override
  Widget build(BuildContext context) {
    final url = AppEnv.desktopDownloadUrl;
    return SurfaceCard(
      child: Wrap(
        spacing: 24,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const IconBadge(
            icon: Icons.desktop_mac_rounded,
            color: AppColors.primary,
            size: 52,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Install the desktop app to start tracking',
                  style: context.text.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Time is recorded on your Mac or Windows computer. Sign in there with this account and your hours appear here.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          if (url != null)
            PrimaryButton(
              label: AppStrings.downloadTracker,
              icon: Icons.download_rounded,
              onPressed: () => launchUrl(Uri.parse(url)),
            ),
        ],
      ),
    );
  }
}
