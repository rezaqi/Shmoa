import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:shimoa/controller/read/audio_controller.dart';
import 'package:shimoa/core/class/show_ad.dart';
import 'package:shimoa/core/constant/colors.dart';
import 'package:shimoa/core/services/services.dart';
import 'package:shimoa/core/utils/arabic_text.dart';
import 'package:shimoa/data/model/novels_model_f.dart';
import 'package:shimoa/widget/audio_bar.dart';

class ReadPage extends StatefulWidget {
  const ReadPage({super.key});

  @override
  State<ReadPage> createState() => _ReadPageState();
}

class _ReadPageState extends State<ReadPage> {
  static const double _minSize = 15, _maxSize = 29, _step = 2;

  final NovelsModelFire novel = Get.arguments["novel"];
  late final List<StoryPart> _parts = parseStory(novel.story);
  final _prefs = Get.find<MyServices>().sharedPref;
  late double _size = _prefs.getDouble("readFontSize") ?? 19;
  final _progress = ValueNotifier<double>(0);
  final _ad = AdShow();

  @override
  void initState() {
    super.initState();
    _ad.load();
  }

  @override
  void dispose() {
    _ad.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _resize(double delta) {
    setState(() => _size = (_size + delta).clamp(_minSize, _maxSize));
    _prefs.setDouble("readFontSize", _size);
  }

  bool _onScroll(ScrollNotification n) {
    final max = n.metrics.maxScrollExtent;
    _progress.value = max <= 0 ? 1 : (n.metrics.pixels / max).clamp(0, 1);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) return;
        context.read<AudioNovelController>().stop();
        _ad.show();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(novel.title, style: const TextStyle(fontSize: 18)),
          actions: [
            IconButton(
                tooltip: "تصغير الخط",
                onPressed: _size > _minSize ? () => _resize(-_step) : null,
                icon: const Icon(Icons.text_decrease)),
            IconButton(
                tooltip: "تكبير الخط",
                onPressed: _size < _maxSize ? () => _resize(_step) : null,
                icon: const Icon(Icons.text_increase)),
            const SizedBox(width: 8),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: ValueListenableBuilder(
              valueListenable: _progress,
              builder: (_, value, __) => LinearProgressIndicator(
                  value: value,
                  minHeight: 3,
                  backgroundColor: AppColor.surface),
            ),
          ),
        ),
        bottomNavigationBar:
            novel.audio.isEmpty ? null : AudioBar(url: novel.audio),
        body: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: Scrollbar(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              itemCount: _parts.length,
              itemBuilder: (_, i) => Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: _PartView(part: _parts[i], size: _size),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PartView extends StatelessWidget {
  final StoryPart part;
  final double size;
  const _PartView({required this.part, required this.size});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (part.heading != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(part.heading!,
                  style: TextStyle(
                      fontSize: size + 4,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: AppColor.candle)),
            ),
          Text(part.body,
              style: TextStyle(
                  fontSize: size, height: 1.9, color: AppColor.colorTex)),
        ],
      ),
    );
  }
}
