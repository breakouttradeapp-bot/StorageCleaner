import 'dart:io';

enum FileCategory {
  whatsappImage,
  whatsappVideo,
  whatsappDocument,
  duplicate,
  largeFile,
  cache,
}

class FileItem {
  final String path;
  final String name;
  final int size;
  final FileCategory category;
  final DateTime? modifiedDate;
  String? hash;
  bool isSelected;
  File? thumbnailFile;

  FileItem({
    required this.path,
    required this.name,
    required this.size,
    required this.category,
    this.modifiedDate,
    this.hash,
    this.isSelected = false,
    this.thumbnailFile,
  });

  String get formattedSize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  String get extension => name.contains('.') ? name.split('.').last.toUpperCase() : 'FILE';

  bool get isImage => ['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp']
      .contains(name.split('.').last.toLowerCase());

  bool get isVideo =>
      ['mp4', 'mkv', 'avi', 'mov', '3gp', 'webm'].contains(name.split('.').last.toLowerCase());

  FileItem copyWith({bool? isSelected}) {
    return FileItem(
      path: path,
      name: name,
      size: size,
      category: category,
      modifiedDate: modifiedDate,
      hash: hash,
      isSelected: isSelected ?? this.isSelected,
      thumbnailFile: thumbnailFile,
    );
  }
}

class ScanResult {
  final List<FileItem> whatsappFiles;
  final List<FileItem> duplicateFiles;
  final List<FileItem> largeFiles;
  final int totalCleanableSize;

  ScanResult({
    required this.whatsappFiles,
    required this.duplicateFiles,
    required this.largeFiles,
    required this.totalCleanableSize,
  });

  String get formattedTotalSize {
    if (totalCleanableSize < 1024) return '$totalCleanableSize B';
    if (totalCleanableSize < 1024 * 1024) {
      return '${(totalCleanableSize / 1024).toStringAsFixed(1)} KB';
    }
    if (totalCleanableSize < 1024 * 1024 * 1024) {
      return '${(totalCleanableSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(totalCleanableSize / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}
