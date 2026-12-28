import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimoa/core/constant/colors.dart';
import 'package:shimoa/core/constant/routs_name.dart';
import 'package:shimoa/data/model/novels_model_f.dart';
import 'package:shimoa/widget/novel_image.dart';

/// بطاقة قصة. [section] يميّز وسم Hero لأن القصة نفسها قد تظهر في أكثر من قسم.
class NovelCard extends StatelessWidget {
  final NovelsModelFire novel;
  final String section;
  final String? badge;
  final double titleSize;

  const NovelCard({
    super.key,
    required this.novel,
    required this.section,
    this.badge,
    this.titleSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final heroTag = "$section-${novel.id}";
    return Semantics(
      button: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(tag: heroTag, child: NovelImage(novel: novel)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  stops: [0, 0.35, 0.7, 1],
                  colors: [
                    Color(0xF2101020),
                    Color(0xA6101020),
                    Color(0x00101020),
                    Color(0x66101020),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: 14,
              end: 14,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (badge != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(badge!,
                          style: const TextStyle(
                              color: AppColor.candle,
                              fontSize: 13,
                              fontWeight: FontWeight.w600)),
                    ),
                  Text(novel.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: AppColor.colorTex,
                          fontSize: titleSize,
                          height: 1.3,
                          fontWeight: FontWeight.w600)),
                  if (novel.nickName.isNotEmpty)
                    Text(novel.nickName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColor.bottom, fontSize: 13)),
                ],
              ),
            ),
            if (novel.audio.isNotEmpty)
              const PositionedDirectional(
                top: 12,
                end: 12,
                child: Icon(Icons.headphones,
                    size: 20,
                    color: AppColor.colorTex,
                    semanticLabel: "متاحة صوتيًا"),
              ),
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () => Get.toNamed(AppRouts.cover,
                    arguments: {"novel": novel, "hero": heroTag}),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NovelGrid extends StatelessWidget {
  final List<NovelsModelFire> novels;
  final String section;
  const NovelGrid({super.key, required this.novels, required this.section});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      sliver: SliverGrid.builder(
        itemCount: novels.length,
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 0.72,
        ),
        itemBuilder: (_, i) => NovelCard(novel: novels[i], section: section),
      ),
    );
  }
}
