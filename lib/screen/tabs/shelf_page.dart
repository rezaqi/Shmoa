import 'package:flutter/material.dart';
import 'package:shimoa/controller/library_controller.dart';
import 'package:shimoa/data/model/novels_model_f.dart';
import 'package:shimoa/widget/novel_card.dart';
import 'package:shimoa/widget/state_view.dart';

/// صفحة المفضلة وصفحة المحفوظات.
class ShelfPage extends StatelessWidget {
  final String title;
  final String section;
  final IconData icon;
  final String emptyMessage;
  final List<NovelsModelFire> Function(LibraryController c) select;

  const ShelfPage({
    super.key,
    required this.title,
    required this.section,
    required this.icon,
    required this.emptyMessage,
    required this.select,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: LibraryView(builder: (c) {
        final novels = select(c);
        if (novels.isEmpty) {
          return MessageView(
              icon: icon, title: "لا توجد قصص بعد", message: emptyMessage);
        }
        return CustomScrollView(
            slivers: [NovelGrid(novels: novels, section: section)]);
      }),
    );
  }
}
