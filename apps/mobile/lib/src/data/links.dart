import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a web page in the browser. Only ever behind the parental gate
/// (SPEC §9). Returns whether it opened.
typedef OpenLink = Future<bool> Function(Uri url);

final openLinkProvider = Provider<OpenLink>((ref) => openInBrowser);

Future<bool> openInBrowser(Uri url) async {
  try {
    return await launchUrl(url, mode: LaunchMode.externalApplication);
  } on Object catch (e) {
    debugPrint('open link: $e');
    return false;
  }
}

/// The published privacy policy (`site/`), in Turkish or English.
Uri privacyPolicyUrl(String lang) => Uri.parse(
  lang == 'tr'
      ? 'https://ufukgunes.github.io/hayalo/gizlilik.html'
      : 'https://ufukgunes.github.io/hayalo/en/privacy.html',
);

/// Apple's standard licence agreement, which the App Store listing uses.
/// Apps with subscriptions must link to it next to the purchase.
final Uri appleTermsUrl = Uri.parse(
  'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/',
);
