import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimoa/controller/library_controller.dart';
import 'package:shimoa/core/constant/colors.dart';

/// زر المفضلة وزر الحفظ لقصة واحدة.
class NovelActions extends StatelessWidget {
  final String id;
  const NovelActions({super.key, required this.id});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LibraryController>(builder: (c) {
      final favorite = c.isFavorite(id);
      final saved = c.isSaved(id);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: favorite ? "إزالة من المفضلة" : "إضافة إلى المفضلة",
            onPressed: () => c.toggleFavorite(id),
            icon: Icon(favorite ? Icons.favorite : Icons.favorite_border,
                color: favorite ? Colors.redAccent : AppColor.colorTex),
          ),
          IconButton(
            tooltip: saved ? "إزالة من المحفوظات" : "حفظ",
            onPressed: () => c.toggleSaved(id),
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border,
                color: saved ? AppColor.candle : AppColor.colorTex),
          ),
        ],
      );
    });
  }
}
