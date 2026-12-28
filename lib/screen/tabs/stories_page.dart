import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimoa/controller/library_controller.dart';
import 'package:shimoa/core/constant/colors.dart';
import 'package:shimoa/widget/novel_card.dart';
import 'package:shimoa/widget/state_view.dart';

class StoriesPage extends StatefulWidget {
  const StoriesPage({super.key});

  @override
  State<StoriesPage> createState() => _StoriesPageState();
}

class _StoriesPageState extends State<StoriesPage> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("القصص")),
      body: LibraryView(builder: (c) {
        final results = c.results;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _text,
                onChanged: c.setQuery,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: "ابحث باسم القديس أو لقبه",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: c.query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: "مسح",
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            _text.clear();
                            c.setQuery('');
                          }),
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final category in NovelCategory.values)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(category.label),
                        labelStyle: TextStyle(
                            fontFamily: "Rubik",
                            fontWeight: FontWeight.w500,
                            color: c.category == category
                                ? AppColor.colorBG
                                : AppColor.colorTex),
                        selected: c.category == category,
                        onSelected: (_) => c.setCategory(category),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: results.isEmpty
                  ? const MessageView(
                      icon: Icons.search_off_rounded,
                      title: "لا توجد نتائج",
                      message: "جرّب اسمًا آخر أو اختر قسم «الكل».")
                  : RefreshIndicator(
                      onRefresh: Get.find<LibraryController>().load,
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          NovelGrid(novels: results, section: "stories")
                        ],
                      ),
                    ),
            ),
          ],
        );
      }),
    );
  }
}
