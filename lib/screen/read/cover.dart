import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimoa/core/constant/colors.dart';
import 'package:shimoa/core/constant/routs_name.dart';
import 'package:shimoa/data/model/novels_model_f.dart';
import 'package:shimoa/widget/novel_actions.dart';
import 'package:shimoa/widget/novel_image.dart';

class NovelCover extends StatefulWidget {
  const NovelCover({super.key});

  @override
  State<NovelCover> createState() => _NovelCoverState();
}

class _NovelCoverState extends State<NovelCover> {
  // تُقرأ مرة واحدة: Get.arguments يتغير عند فتح صفحة القراءة فوقها.
  final NovelsModelFire novel = Get.arguments["novel"];
  final String hero = Get.arguments["hero"];

  @override
  Widget build(BuildContext context) {
    final era = novel.isBeforeChrist ? "ق.م" : "م";
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: MediaQuery.sizeOf(context).height * 0.5,
            actions: [NovelActions(id: novel.id), const SizedBox(width: 8)],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(tag: hero, child: NovelImage(novel: novel)),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0, 0.3, 0.6, 1],
                        colors: [
                          Color(0x9919192D),
                          Color(0x0019192D),
                          Color(0x0019192D),
                          AppColor.colorBG,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            sliver: SliverList.list(
              children: [
                Text(novel.title,
                    style: const TextStyle(
                        fontSize: 28,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: AppColor.colorTex)),
                if (novel.nickName.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(novel.nickName,
                        style: const TextStyle(
                            fontSize: 17, color: AppColor.candle)),
                  ),
                if (novel.begin.isNotEmpty || novel.end.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Row(
                      children: [
                        if (novel.begin.isNotEmpty)
                          _Fact("الميلاد", "${novel.begin} $era"),
                        if (novel.end.isNotEmpty)
                          _Fact("النياحة", "${novel.end} $era"),
                      ],
                    ),
                  ),
                if (novel.intro.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Text(novel.intro,
                        style: const TextStyle(
                            fontSize: 16, height: 1.8, color: AppColor.bottom)),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton.icon(
          onPressed: () =>
              Get.toNamed(AppRouts.read, arguments: {"novel": novel}),
          icon: const Icon(Icons.menu_book),
          label: Text(
              novel.audio.isEmpty ? "ابدأ القراءة" : "ابدأ القراءة والاستماع"),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final String label;
  final String value;
  const _Fact(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 14, color: AppColor.title)),
          Text(value,
              style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: AppColor.colorTex)),
        ],
      ),
    );
  }
}
