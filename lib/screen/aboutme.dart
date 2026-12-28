import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shimoa/core/constant/colors.dart';
import 'package:shimoa/core/constant/images.dart';
import 'package:url_launcher/url_launcher.dart';

const _links = [
  (
    title: "Facebook",
    icon: FontAwesomeIcons.facebookF,
    url: "https://www.facebook.com/profile.php?id=100078638467499"
  ),
  (
    title: "TikTok",
    icon: FontAwesomeIcons.tiktok,
    url: "https://www.tiktok.com/@rezaqi_adib"
  ),
  (
    title: "YouTube",
    icon: FontAwesomeIcons.youtube,
    url: "https://www.youtube.com/channel/UCv8KqR1VgVvCEp41aI6L8hg"
  ),
  (
    title: "Instagram",
    icon: FontAwesomeIcons.instagram,
    url: "https://www.instagram.com/rezaqiadib/"
  ),
];

class AboutMe extends StatelessWidget {
  const AboutMe({super.key});

  Future<void> _open(BuildContext context, String url) async {
    var opened = false;
    try {
      opened =
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('Link: $e');
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("تعذّر فتح الرابط")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("عن المطوّر")),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              Image.asset(AppImage.developer, height: 180),
              const SizedBox(height: 16),
              const Text("Rezeqi Adib",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontFamily: "Monoton",
                      fontSize: 28,
                      color: AppColor.colorTex)),
              const SizedBox(height: 28),
              for (final link in _links)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    onTap: () => _open(context, link.url),
                    tileColor: AppColor.surface,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    leading: FaIcon(link.icon, color: AppColor.candle),
                    title: Text(link.title),
                    trailing: const Icon(Icons.open_in_new,
                        size: 18, color: AppColor.title),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
