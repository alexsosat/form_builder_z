import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

import '../../../src/file_byte_length.dart';
import '../base_validator.dart';

/// Validates byte limits for each file represented by a value.
///
/// Synchronous validation returns a pending error until the size is known.
/// Use [validateAsync] when validating outside a generated picker field.
abstract class PickedFileSizeValidator<T> extends BaseValidator<T> {
  const PickedFileSizeValidator(
    int this.maxSize, {
    super.errorText,
    super.checkNullOrEmpty = false,
  }) : minSize = null,
       _exclusive = false,
       assert(maxSize >= 0);

  const PickedFileSizeValidator._range({
    this.minSize,
    this.maxSize,
    super.errorText,
    super.checkNullOrEmpty = false,
  }) : _exclusive = true,
       assert(minSize == null || minSize >= 0),
       assert(maxSize == null || maxSize >= 0);

  /// The upper bound in bytes, if specified.
  final int? maxSize;

  /// The exclusive lower bound in bytes, if specified.
  final int? minSize;

  final bool _exclusive;

  /// Whether validation needs to read the file size.
  bool get hasSizeBounds => minSize != null || maxSize != null;

  Iterable<Object> files(T value);

  @override
  String get errorText => super.errorText ?? 'Select a file';

  @override
  String? validateValue(T valueCandidate) => fileByteSizeError(
    files(valueCandidate),
    maxSize,
    super.errorText,
    minSize: minSize,
    exclusiveMax: _exclusive,
  );

  /// Waits for byte lengths before validating.
  Future<String?> validateAsync(T? value) async {
    if (hasSizeBounds && !isNullOrEmpty(value)) {
      await Future.wait(
        files(value as T).map((file) => fileByteLength(file).pending),
      );
    }
    return validate(value);
  }
}

/// Checks byte size limits for a single [XFile].
class XFileSizeValidator extends PickedFileSizeValidator<XFile?> {
  const XFileSizeValidator(
    super.maxSize, {
    super.errorText,
    super.checkNullOrEmpty,
  });

  /// Requires the file size in bytes to be strictly between the supplied bounds.
  const XFileSizeValidator.range({
    super.minSize,
    super.maxSize,
    super.errorText,
    super.checkNullOrEmpty,
  }) : super._range();

  @override
  Iterable<XFile> files(XFile? value) => [if (value != null) value];
}

/// Checks the maximum byte size of each image in a list.
class XFileListSizeValidator extends PickedFileSizeValidator<List<XFile>?> {
  const XFileListSizeValidator(
    super.maxSize, {
    super.errorText,
    super.checkNullOrEmpty,
  });

  @override
  Iterable<XFile> files(List<XFile>? value) => value ?? const [];
}

/// Checks byte size limits for a single [PlatformFile].
class PlatformFileSizeValidator extends PickedFileSizeValidator<PlatformFile?> {
  const PlatformFileSizeValidator(
    super.maxSize, {
    super.errorText,
    super.checkNullOrEmpty,
  });

  /// Requires the file size in bytes to be strictly between the supplied bounds.
  const PlatformFileSizeValidator.range({
    super.minSize,
    super.maxSize,
    super.errorText,
    super.checkNullOrEmpty,
  }) : super._range();

  @override
  Iterable<PlatformFile> files(PlatformFile? value) => [
    if (value != null) value,
  ];
}

/// Checks the maximum byte size of each file in a list.
class PlatformFileListSizeValidator
    extends PickedFileSizeValidator<List<PlatformFile>?> {
  const PlatformFileListSizeValidator(
    super.maxSize, {
    super.errorText,
    super.checkNullOrEmpty,
  });

  @override
  Iterable<PlatformFile> files(List<PlatformFile>? value) => value ?? const [];
}
