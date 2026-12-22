import "package:form_builder_z/validators/src/base_validator.dart";
import "package:formz/formz.dart";

/// Base class for all form inputs
class InputEntity<T> extends FormzInput<T?, String> {
  /// Constructor which create a pure [FormzInput] with a clean value.
  const InputEntity.pure({
    required this.field,
    this.validators = const [],
    T? value,
  }) : super.pure(value);

  /// Constructor which create a dirty [FormzInput] with a given value
  const InputEntity.dirty({
    required this.field,
    required this.validators,
    required T? value,
  }) : super.dirty(value);

  /// Name of the field
  final String field;

  /// Active validators for the input
  final List<BaseValidator<T?>> validators;

  /// Whether a value has the model type accepted by this input.
  bool acceptsValue(Object? value) => value is T?;

  /// Function to set the value of the input and return a new instance of
  /// the input, setting the isPure flag to false
  InputEntity<T> dirty({
    required T? value,
    List<BaseValidator<T?>>? validators,
  }) => InputEntity<T>.dirty(
    field: field,
    value: value,
    validators: validators ?? this.validators,
  );

  @override
  String? validator(T? value) {
    for (var validator in validators) {
      final error = validator.validate(value);

      if (error != null) {
        return error;
      }
    }

    return null;
  }
}
