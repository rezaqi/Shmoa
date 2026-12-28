import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimoa/controller/library_controller.dart';
import 'package:shimoa/core/constant/colors.dart';
import 'package:shimoa/core/constant/images.dart';
import 'package:shimoa/core/constant/routs_name.dart';
import 'package:shimoa/data/model/novels_model_f.dart';
import 'package:shimoa/widget/novel_card.dart';
import 'package:shimoa/widget/state_view.dart';

class HomePage extends StatelessWidget {
  final void Function(NovelCategory category) onOpenStories;
  const HomePage({super.key, required this.onOpenStories});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            Image.asset(AppImage.logo, height: 34, color: AppColor.candle),
            const SizedBox(width: 8),
            const Text("شموع"),
          ],
        ),
        actions: [
          IconButton(
            tooltip: "عن المطوّر",
            onPressed: () => Get.toNamed(AppRouts.aboutme),
            icon: const Icon(Icons.info_outline),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LibraryView(
        builder: (c) => RefreshIndicator(
          onRefresh: c.load,
          child: ListView(
            padding: const EdgeInsets.only(top: 8, bottom: 24),
            children: [
              if (c.novelOfTheDay case final novel?)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AspectRatio(
                        aspectRatio: 1.45,
                        child: NovelCard(
                            novel: novel,
                            section: "today",
                            badge: "قصة اليوم",
                            titleSize: 24),
                      ),
                    ),
                  ),
                ),
              _Section(
                  title: "مقترحات لك",
                  section: "suggest",
                  novels: c.suggestions,
                  onMore: () => onOpenStories(NovelCategory.all)),
              for (final category in NovelCategory.values.skip(1))
                _Section(
                    title: category.label,
                    section: category.name,
                    novels: c.byCategory(category).take(8).toList(),
                    onMore: () => onOpenStories(category)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String section;
  final List<NovelsModelFire> novels;
  final VoidCallback onMore;
  const _Section(
      {required this.title,
      required this.section,
      required this.novels,
      required this.onMore});

  @override
  Widget build(BuildContext context) {
    if (novels.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppColor.colorTex)),
              ),
              TextButton(onPressed: onMore, child: const Text("عرض الكل")),
            ],
          ),
        ),
        SizedBox(
          height: 210,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: novels.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) => SizedBox(
                width: 150,
                child: NovelCard(novel: novels[i], section: section)),
          ),
        ),
      ],
    );
  }
}
