import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimoa/controller/library_controller.dart';
import 'package:shimoa/screen/tabs/home_page.dart';
import 'package:shimoa/screen/tabs/shelf_page.dart';
import 'package:shimoa/screen/tabs/stories_page.dart';

class HomeAbn extends StatefulWidget {
  const HomeAbn({super.key});

  @override
  State<HomeAbn> createState() => _HomeAbnState();
}

class _HomeAbnState extends State<HomeAbn> {
  int _tab = 0;

  void _goTo(int tab) {
    FocusScope.of(context).unfocus();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // زر الرجوع يعيد إلى الرئيسية أولًا قبل إغلاق التطبيق.
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            HomePage(onOpenStories: (category) {
              Get.find<LibraryController>().setCategory(category);
              _goTo(1);
            }),
            const StoriesPage(),
            ShelfPage(
              title: "المفضلة",
              section: "favorites",
              icon: Icons.favorite_border,
              emptyMessage: "اضغط على القلب في صفحة أي قصة لتجدها هنا.",
              select: (c) => c.favorites,
            ),
            ShelfPage(
              title: "المحفوظات",
              section: "saved",
              icon: Icons.bookmark_border,
              emptyMessage: "احفظ القصص التي تريد قراءتها لاحقًا لتجدها هنا.",
              select: (c) => c.saved,
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _goTo,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: "الرئيسية"),
            NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: "القصص"),
            NavigationDestination(
                icon: Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite),
                label: "المفضلة"),
            NavigationDestination(
                icon: Icon(Icons.bookmark_border),
                selectedIcon: Icon(Icons.bookmark),
                label: "المحفوظات"),
          ],
        ),
      ),
    );
  }
}
