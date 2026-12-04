import 'package:form_builder_z/validators/src/base_validator.dart';
import 'package:form_builder_z/validators/src/datetime/date_time_validator.dart';

import '../models/input_entity.dart';

/// Input that handles a date time input field
class DateTimeInput extends InputEntity<DateTime?> {
  /// Creates an unmodified input with an optional initial value.
  const DateTimeInput.pure({
    required super.field,
    super.value,
    super.validators = const [DateTimeValidator()],
  }) : super.pure();

  const DateTimeInput.dirty({
    required super.value,
    required super.field,
    super.validators = const [DateTimeValidator()],
  }) : super.dirty();

  @override
  DateTimeInput dirty({
    DateTime? value,
    List<BaseValidator<DateTime?>>? validators,
  }) => DateTimeInput.dirty(
    field: field,
    value: value,
    validators: validators ?? this.validators,
  );
}
