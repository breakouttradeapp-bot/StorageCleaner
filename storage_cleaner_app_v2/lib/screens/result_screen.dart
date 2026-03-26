import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/file_item.dart';
import '../providers/app_provider.dart';
import '../services/scanner_service.dart';
import '../theme/app_theme.dart';
import '../utils/size_formatter.dart';
import 'success_screen.dart';

class ResultScreen extends ConsumerStatefulWidget {
  final ScanResult result;
  const ResultScreen({super.key, required this.result});

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _cleaning = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _cleanNow() async {
    // FIX: read selected files at call time (not via a stale getter)
    final selected = ref.read(selectedFilesProvider);

    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select files to clean')),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirm Deletion'),
        content: Text(
          'Delete ${selected.length} file${selected.length == 1 ? '' : 's'}?\nThis action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _cleaning = true);

    final freedBytes = await ScannerService().deleteFiles(selected);

    if (!mounted) return;

    ref.read(selectedFilesProvider.notifier).clear();
    ref.read(scanProvider.notifier).reset();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => SuccessScreen(freedBytes: freedBytes),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(selectedFilesProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedSize =
        ref.read(selectedFilesProvider.notifier).totalSize;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Results'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: [
            _tabItem(
                Icons.chat_bubble_rounded, 'WA', widget.result.whatsappFiles.length),
            _tabItem(Icons.content_copy_rounded, 'Dup',
                widget.result.duplicateFiles.length),
            _tabItem(Icons.folder_zip_rounded, 'Large',
                widget.result.largeFiles.length),
          ],
        ),
      ),
      body: Column(
        children: [
          // Summary banner
          Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.secondary, AppColors.primary],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.delete_sweep_rounded,
                    color: Colors.white, size: 32),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Cleanable',
                        style:
                            TextStyle(color: Colors.white70, fontSize: 12)),
                    Text(
                      widget.result.formattedTotalSize,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${selected.length} selected',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12),
                    ),
                    if (selected.isNotEmpty)
                      Text(
                        SizeFormatter.format(selectedSize),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _FileList(
                  files: widget.result.whatsappFiles,
                  icon: Icons.chat_bubble_rounded,
                  color: AppColors.whatsappGreen,
                ),
                _FileList(
                  files: widget.result.duplicateFiles,
                  icon: Icons.content_copy_rounded,
                  color: AppColors.secondary,
                ),
                _FileList(
                  files: widget.result.largeFiles,
                  icon: Icons.folder_zip_rounded,
                  color: AppColors.warning,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    final all = [
                      ...widget.result.whatsappFiles,
                      ...widget.result.duplicateFiles,
                      ...widget.result.largeFiles,
                    ];
                    ref
                        .read(selectedFilesProvider.notifier)
                        .selectAll(all);
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text('Select All'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _cleaning ? null : _cleanNow,
                  child: _cleaning
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Clean Now 🗑️'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Tab _tabItem(IconData icon, String label, int count) => Tab(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 4),
            Text('$label ($count)'),
          ],
        ),
      );
}

class _FileList extends ConsumerWidget {
  final List<FileItem> files;
  final IconData icon;
  final Color color;

  const _FileList({
    required this.files,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedFilesProvider);

    if (files.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_rounded,
                size: 64, color: AppColors.primary),
            const SizedBox(height: 16),
            const Text('No files found here!',
                style:
                    TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
            const SizedBox(height: 8),
            Text(
              'This category is already clean.',
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      itemCount: files.length,
      itemBuilder: (context, i) {
        final file = files[i];
        final isSelected =
            selected.any((f) => f.path == file.path);

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? color.withValues(alpha: 0.08)
                : Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: color.withValues(alpha: 0.4))
                : null,
          ),
          child: ListTile(
            onTap: () => ref
                .read(selectedFilesProvider.notifier)
                .toggleFile(file),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: file.isImage
                  ? const Icon(Icons.image_rounded, color: Colors.blue)
                  : file.isVideo
                      ? const Icon(Icons.video_file_rounded,
                          color: Colors.purple)
                      : Icon(icon, color: color),
            ),
            title: Text(
              file.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontWeight: FontWeight.w500, fontSize: 13),
            ),
            subtitle: Text(
              file.formattedSize,
              style: TextStyle(
                  color: AppColors.textSecondary, fontSize: 11),
            ),
            trailing: Checkbox(
              value: isSelected,
              activeColor: color,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4)),
              onChanged: (_) => ref
                  .read(selectedFilesProvider.notifier)
                  .toggleFile(file),
            ),
          ),
        );
      },
    );
  }
}
