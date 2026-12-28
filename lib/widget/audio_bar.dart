import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimoa/controller/read/audio_controller.dart';
import 'package:shimoa/core/constant/colors.dart';

class AudioBar extends StatelessWidget {
  final String url;
  const AudioBar({super.key, required this.url});

  static String _format(Duration d) =>
      "${d.inMinutes}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}";

  @override
  Widget build(BuildContext context) {
    return Consumer<AudioNovelController>(builder: (context, c, _) {
      final max = c.total.inMilliseconds.toDouble();
      final value = c.position.inMilliseconds.toDouble().clamp(0.0, max);
      return Material(
        color: AppColor.surface,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Row(
              children: [
                IconButton.filled(
                  tooltip: c.isPlaying ? "إيقاف مؤقت" : "استماع",
                  onPressed: c.isLoading ? null : () => c.toggle(url),
                  icon: c.isLoading
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Icon(c.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded),
                ),
                const SizedBox(width: 8),
                if (c.hasError)
                  const Expanded(
                      child: Text("تعذّر تشغيل الصوت. أعد المحاولة لاحقًا.",
                          style: TextStyle(color: AppColor.bottom)))
                else if (max == 0)
                  const Expanded(
                      child: Text("استمع إلى القصة",
                          style: TextStyle(color: AppColor.colorTex)))
                else ...[
                  Expanded(
                    child: Slider(
                      max: max,
                      value: value,
                      onChanged: (v) =>
                          c.seek(Duration(milliseconds: v.round())),
                    ),
                  ),
                  Text("${_format(c.position)} / ${_format(c.total)}",
                      textDirection: TextDirection.ltr,
                      style:
                          const TextStyle(fontSize: 13, color: AppColor.title)),
                ],
              ],
            ),
          ),
        ),
      );
    });
  }
}
