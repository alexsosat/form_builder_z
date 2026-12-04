import "package:form_builder_z/validators/src/base_validator.dart";
import "package:form_builder_z/validators/src/numeric/numeric_validator.dart";

import "../models/input_entity.dart";

/// Input field for providing an amount
class DoubleInput extends InputEntity<double?> {
  /// Creates an unmodified input with an optional initial value.
  const DoubleInput.pure({
    required super.field,
    super.value,
    super.validators = const [NumericValidator()],
  }) : super.pure();

  const DoubleInput.dirty({
    required super.field,
    required super.value,
    super.validators = const [NumericValidator()],
  }) : super.dirty();

  @override
  DoubleInput dirty({
    double? value,
    List<BaseValidator<double?>>? validators,
  }) => DoubleInput.dirty(
    field: field,
    value: value,
    validators: validators ?? this.validators,
  );
}
