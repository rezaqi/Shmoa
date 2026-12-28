import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimoa/controller/library_controller.dart';
import 'package:shimoa/core/class/status_request.dart';
import 'package:shimoa/core/constant/colors.dart';

class MessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;
  const MessageView(
      {super.key,
      required this.icon,
      required this.title,
      required this.message,
      this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColor.title),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColor.colorTex)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 15, height: 1.6, color: AppColor.title)),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              FilledButton(
                  onPressed: onRetry, child: const Text("إعادة المحاولة")),
            ],
          ],
        ),
      ),
    );
  }
}

/// يعرض [builder] عند توفر القصص، وإلا حالة التحميل أو الخطأ.
class LibraryView extends StatelessWidget {
  final Widget Function(LibraryController c) builder;
  const LibraryView({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LibraryController>(
      builder: (c) => switch (c.status) {
        StatusRequest.loading =>
          const Center(child: CircularProgressIndicator()),
        StatusRequest.offline => MessageView(
            icon: Icons.wifi_off_rounded,
            title: "لا يوجد اتصال بالإنترنت",
            message: "تحقق من الاتصال ثم أعد المحاولة.",
            onRetry: c.load),
        StatusRequest.serverFailure => MessageView(
            icon: Icons.cloud_off_rounded,
            title: "تعذّر تحميل القصص",
            message: "حدثت مشكلة في الخادم. أعد المحاولة بعد قليل.",
            onRetry: c.load),
        StatusRequest.success => builder(c),
      },
    );
  }
}
