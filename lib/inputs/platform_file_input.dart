import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:file_picker/file_picker.dart';

import '../models/input_entity.dart';

/// Input for providing a single file as an [PlatformFile].
class PlatformFileInput extends InputEntity<PlatformFile?> {
  /// Creates an unmodified input with an optional initial value.
  const PlatformFileInput.pure({
    required super.field,
    super.value,
    super.validators = const [],
  }) : super.pure();

  /// Creates a modified form input with [value].
  const PlatformFileInput.dirty({
    required super.field,
    required super.value,
    super.validators = const [],
  }) : super.dirty();

  @override
  PlatformFileInput dirty({
    PlatformFile? value,
    List<BaseValidator<PlatformFile?>>? validators,
  }) => PlatformFileInput.dirty(
    field: field,
    value: value,
    validators: validators ?? this.validators,
  );
}

/// Input for providing multiple files as a `List<PlatformFile>`.
class PlatformFileListInput extends InputEntity<List<PlatformFile>?> {
  /// Creates an unmodified input with an optional initial value.
  const PlatformFileListInput.pure({
    required super.field,
    super.value,
    super.validators = const [],
  }) : super.pure();

  /// Creates a modified form input with [value].
  const PlatformFileListInput.dirty({
    required super.field,
    required super.value,
    super.validators = const [],
  }) : super.dirty();

  @override
  PlatformFileListInput dirty({
    List<PlatformFile>? value,
    List<BaseValidator<List<PlatformFile>?>>? validators,
  }) => PlatformFileListInput.dirty(
    field: field,
    value: value,
    validators: validators ?? this.validators,
  );
}
