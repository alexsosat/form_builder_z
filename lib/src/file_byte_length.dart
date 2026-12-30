import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../validators/localization/l10n.dart';

final _lengths = Expando<FileByteLength>();

FileByteLength? cachedFileByteLength(Object file) => _lengths[file];

FileByteLength fileByteLength(Object file) => _lengths[file] ??= switch (file) {
  XFile() => FileByteLength._(null, file.length),
  PlatformFile() => FileByteLength._(_tryLengthSync(file), file.length),
  _ => throw ArgumentError.value(file, 'file', 'Unsupported file type'),
};

int? _tryLengthSync(PlatformFile file) {
  try {
    return file.lengthSync();
  } catch (_) {
    return null;
  }
}

/// One asynchronous size lookup per file object, shared by fields and validators.
class FileByteLength {
  FileByteLength._(int? knownBytes, Future<int?> Function() read)
    : bytes = knownBytes {
    complete = knownBytes != null;
    pending = complete ? Future<void>.value() : _resolve(read);
  }

  int? bytes;
  late final Future<void> pending;
  bool complete = false;

  Future<void> _resolve(Future<int?> Function() read) async {
    try {
      bytes = await read();
    } catch (_) {
      bytes = null;
    }
    complete = true;
  }
}

String? fileByteSizeError(
  Iterable<Object> files,
  int? maxSize,
  String? errorText, {
  int? minSize,
  bool exclusiveMax = false,
}) {
  if (minSize == null && maxSize == null) return null;
  for (final file in files) {
    final length = fileByteLength(file);
    if (!length.complete) return 'Checking file size…';
    final bytes = length.bytes;
    if (bytes == null) return 'Unable to determine file size';
    if (minSize != null && bytes <= minSize) {
      return errorText ??
          'File size must be greater than ${_formatBytes(minSize)}.';
    }
    if (maxSize != null &&
        (bytes > maxSize || exclusiveMax && bytes == maxSize)) {
      return formatFileSizeError(bytes, maxSize, errorText);
    }
  }
  return null;
}

String formatFileSizeError(int actualBytes, int maxSize, String? errorText) =>
    errorText ??
    FormBuilderZLocalizations().fileSizeErrorText(
      _formatBytes(actualBytes),
      _formatBytes(maxSize),
    );

String _formatBytes(int bytes) {
  const units = ['B', 'KiB', 'MiB', 'GiB', 'TiB'];
  var index = 0;
  var unitSize = 1;
  while (index < units.length - 1 && bytes >= unitSize * 1024) {
    index++;
    unitSize *= 1024;
  }
  return '${NumberFormat('#,##0.#').format(max(0, bytes) / unitSize)} ${units[index]}';
}
