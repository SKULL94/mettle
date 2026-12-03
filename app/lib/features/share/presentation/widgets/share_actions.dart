import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/mettle_snack_bar.dart';
import '../../domain/entities/share_link.dart';

Uri linkedInShareUri(String text) => Uri.https('www.linkedin.com', '/feed/', {
  'shareActive': 'true',
  'text': text,
});

Uri whatsAppShareUri(String text) {
  final onPhone =
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  return onPhone
      ? Uri.https('wa.me', '/', {'text': text})
      : Uri.https('web.whatsapp.com', '/send', {'text': text});
}

Uri gmailShareUri(String subject, String body) => Uri.https(
  'mail.google.com',
  '/mail/',
  {'view': 'cm', 'fs': '1', 'su': subject, 'body': body},
);

class ShareActions extends StatelessWidget {
  const ShareActions({required this.link, required this.subject, super.key});

  final ShareLink link;
  final String subject;

  @override
  Widget build(BuildContext context) {
    final buttons = <Widget>[
      _ActionButton(
        icon: Icons.work_outline_rounded,
        label: AppStrings.shareLinkedIn,
        onPressed: () => _shareOnLinkedIn(context),
      ),
      _ActionButton(
        icon: Icons.chat_outlined,
        label: AppStrings.shareWhatsApp,
        onPressed: () => _launch(context, whatsAppShareUri(link.caption)),
      ),
      _ActionButton(
        icon: Icons.mail_outline_rounded,
        label: AppStrings.shareGmail,
        onPressed: () => _launch(context, gmailShareUri(subject, link.caption)),
      ),
      _ActionButton(
        icon: Icons.link_rounded,
        label: AppStrings.shareCopyLink,
        onPressed: () => _copyLink(context),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth < 360 ? 1 : 2;
        final width =
            (constraints.maxWidth - AppDimens.sm * (columns - 1)) / columns;

        return Wrap(
          spacing: AppDimens.sm,
          runSpacing: AppDimens.sm,
          children: [
            for (final button in buttons) SizedBox(width: width, child: button),
          ],
        );
      },
    );
  }

  Future<void> _shareOnLinkedIn(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: link.caption));
    if (!context.mounted) return;
    await _launch(context, linkedInShareUri(link.caption));
  }

  Future<void> _launch(BuildContext context, Uri uri) async {
    final opened = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
    if (opened || !context.mounted) return;

    await Clipboard.setData(ClipboardData(text: link.url));
    if (!context.mounted) return;
    showMettleSnackBar(context, AppStrings.shareOpenFailed);
  }

  Future<void> _copyLink(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: link.url));
    if (!context.mounted) return;
    showMettleSnackBar(context, AppStrings.shareLinkCopied);
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(AppDimens.controlHeight),
      ),
      icon: Icon(icon, size: AppDimens.iconMd),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
