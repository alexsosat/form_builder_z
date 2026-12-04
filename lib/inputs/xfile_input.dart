import 'package:form_builder_z/validators/src/base_validator.dart';
import 'package:image_picker/image_picker.dart';

import '../models/input_entity.dart';

/// Input for providing a single image as an [XFile].
class XFileInput extends InputEntity<XFile?> {
  /// Creates an unmodified input with an optional initial value.
  const XFileInput.pure({
    required super.field,
    super.value,
    super.validators = const [],
  }) : super.pure();

  /// Creates a modified form input with [value].
  const XFileInput.dirty({
    required super.field,
    required super.value,
    super.validators = const [],
  }) : super.dirty();

  @override
  XFileInput dirty({XFile? value, List<BaseValidator<XFile?>>? validators}) =>
      XFileInput.dirty(
        field: field,
        value: value,
        validators: validators ?? this.validators,
      );
}

/// Input for providing multiple images as a `List<XFile>`.
class XFileListInput extends InputEntity<List<XFile>?> {
  /// Creates an unmodified input with an optional initial value.
  const XFileListInput.pure({
    required super.field,
    super.value,
    super.validators = const [],
  }) : super.pure();

  /// Creates a modified form input with [value].
  const XFileListInput.dirty({
    required super.field,
    required super.value,
    super.validators = const [],
  }) : super.dirty();

  @override
  XFileListInput dirty({
    List<XFile>? value,
    List<BaseValidator<List<XFile>?>>? validators,
  }) => XFileListInput.dirty(
    field: field,
    value: value,
    validators: validators ?? this.validators,
  );
}
