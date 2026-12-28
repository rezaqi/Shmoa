import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimoa/core/constant/colors.dart';
import 'package:shimoa/core/constant/images.dart';
import 'package:shimoa/core/constant/routs_name.dart';
import 'package:shimoa/core/services/services.dart';

const _pages = [
  (
    image: AppImage.jesus,
    title: "الخلاص",
    body:
        "خلاص المسيح المقدم للبشرية التي خلقها وسقطت ولا يستطيع أحد أن ينقذها إلا المسيح الفادي."
  ),
  (
    image: AppImage.mosa,
    title: "قبل الخلاص",
    body:
        "يظهر تدبير الخلاص في العهد القديم من خلال الآباء والوصايا والشرائع والذبائح والأنبياء ورموز واضحة للمسيح."
  ),
  (
    image: AppImage.pry,
    title: "الملكوت",
    body:
        "تم إعلان هذا الخلاص واضحًا في العهد الجديد للعالم كله حتى يؤمن به ويتمتع بحياة بعد الموت وسعادة أبدية، فهو مرشد للإنسان يقوده إلى الملكوت."
  ),
];

class OnBording extends StatefulWidget {
  const OnBording({super.key});

  @override
  State<OnBording> createState() => _OnBordingState();
}

class _OnBordingState extends State<OnBording> {
  final _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    Get.find<MyServices>().sharedPref.setString("step", "2");
    Get.offAllNamed(AppRouts.homeAbn);
  }

  void _next() => _isLast
      ? _finish()
      : _controller.nextPage(
          duration: const Duration(milliseconds: 350), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                for (final page in _pages)
                  Column(
                    children: [
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(page.image, fit: BoxFit.cover),
                            const DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.center,
                                  colors: [AppColor.colorBG, Color(0x0019192D)],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                        child: Column(
                          children: [
                            Text(page.title,
                                style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w700,
                                    color: AppColor.colorTex)),
                            const SizedBox(height: 12),
                            Text(page.body,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.8,
                                    color: AppColor.bottom)),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _pages.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _page ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                      color: i == _page ? AppColor.candle : AppColor.colorSec,
                      borderRadius: BorderRadius.circular(4)),
                ),
            ],
          ),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Row(
              children: [
                if (!_isLast) ...[
                  TextButton(onPressed: _finish, child: const Text("تخطي")),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton(
                      onPressed: _next,
                      child: Text(_isLast ? "ابدأ الآن" : "التالي")),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
