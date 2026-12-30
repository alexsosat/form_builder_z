import "package:flutter/widgets.dart";
import "package:flutter_form_builder/flutter_form_builder.dart";
import "package:formz/formz.dart";

import "input_entity.dart";

/// Base class for all form classes
abstract class FormEntity with FormzMixin {
  /// Base class for all form classes
  const FormEntity({this.formKey});

  /// Key to access the form state
  final GlobalKey<FormBuilderState>? formKey;

  // shortcut: direct field invalidations with identical text and value are
  // indistinguishable, use explicit ownership when Form Builder exposes it.
  static final _modelFieldErrors = Expando<({Object? value, String text})>();

  /// Returns the inputs that are part of the form.
  @override
  List<InputEntity> get inputs;

  /// Returns the values of the form as a map.
  Map<String, dynamic> get values {
    final Map<String, dynamic> fields = {};

    for (var input in inputs) {
      fields[input.field] = input.value;
    }

    return fields;
  }

  /// Method that maps the form fields to the respective input values.
  void save(Map<String, dynamic> fields);

  /// Sets an error on the input's registered field, if it is mounted.
  void invalidate(InputEntity input, String errorText) {
    final field = formKey?.currentState?.fields[input.field];
    if (field == null) return;
    _modelFieldErrors[field] = null;
    field.invalidate(errorText);
  }

  /// Validates the form
  ///
  /// returns true if the form is valid.
  bool validate() => _validate(validateWidgets: true);

  bool _validate({required bool validateWidgets}) {
    final valid = isValid;
    final fields = formKey?.currentState?.fields;
    if (fields == null) return valid;

    final modelErrors = valid ? null : errors;
    for (final entry in fields.entries) {
      final field = entry.value;
      final error = modelErrors?[entry.key];
      final previous = _modelFieldErrors[field];
      if (error == null && previous == null) continue;

      if (validateWidgets) {
        field.validate(focusOnInvalid: false);
      }
      if (previous != null) {
        if (previous.value != field.value) {
          _modelFieldErrors[field] = null;
        } else if (!field.valueHasError) {
          // Widget validator errors can mask custom errors. Only clear a
          // visible error that still matches the one we installed.
          if (field.errorText == previous.text && error != previous.text) {
            field.validate(clearCustomError: true, focusOnInvalid: false);
          }
          if (field.errorText != previous.text) _modelFieldErrors[field] = null;
        }
      }

      if (error != null && !field.hasError) {
        _modelFieldErrors[field] = (value: field.value, text: error);
        field.invalidate(error, shouldAutoScrollWhenFocus: true);
      }
    }

    return valid;
  }

  /// Validates the form and returns true if the form is valid.
  ///
  /// If the [fields] parameter is provided, it will validate the form with the
  /// provided fields using model validation. Otherwise, it will validate both
  /// the model and the registered fields using the current form key value.
  ///
  /// Throws an exception if the form key or fields value is not provided.
  bool saveAndValidate([Map<String, dynamic>? fields]) {
    if (fields != null) {
      save(fields);
      return validate();
    }

    final form = formKey?.currentState;
    if (form == null) {
      throw Exception(
        "Form key or fields value is required to validate the form",
      );
    }

    form.save();
    save(form.value);
    final widgetsValid = form.validate();
    final modelValid = _validate(validateWidgets: false);
    return widgetsValid && modelValid;
  }

  /// Returns the form message errors for each input.
  ///
  /// Returns null if the form is valid.
  Map<String, String?>? get errors {
    if (isValid) return null;

    final Map<String, String?> errors = {};

    for (var input in inputs) {
      if (input.error != null) {
        errors[input.field] = input.error;
      }
    }

    return errors;
  }

  /// Returns a list of error messages for the form.
  ///
  /// Returns null if the form is valid.
  List<String>? get errorList {
    if (isValid) return null;

    final List<String> errors = [];

    for (var input in inputs) {
      if (input.error != null) {
        errors.add("${input.field}: ${input.error}");
      }
    }

    return errors;
  }
}
