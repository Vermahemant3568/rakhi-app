import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';
import '../../core/constants/app_colors.dart';

class PdfViewerScreen extends StatefulWidget {
  final String url;
  const PdfViewerScreen({super.key, required this.url});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  String? _localPath;
  String? _error;

  @override
  void initState() {
    super.initState();
    _downloadPdf();
  }

  Future<void> _downloadPdf() async {
    try {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/plan_${DateTime.now().millisecondsSinceEpoch}.pdf';
      await Dio().download(widget.url, path);
      if (mounted) setState(() => _localPath = path);
    } catch (_) {
      if (mounted) setState(() => _error = 'Failed to load PDF.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textSecondary),
          onPressed: () => context.pop(),
        ),
        title: const Text('Plan PDF', style: TextStyle(color: Colors.white, fontSize: 18)),
      ),
      body: _error != null
        ? Center(child: Text(_error!, style: const TextStyle(color: AppColors.error)))
        : _localPath == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : PDFView(filePath: _localPath!),
    );
  }
}
