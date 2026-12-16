import 'package:form_builder_z/form_builder_z.dart';
import 'package:form_builder_z/models/form_entity.dart';
import 'package:form_builder_z/models/input_entity.dart';
import 'package:form_builder_z/validators/src/collection/max_length_validator.dart';
import 'package:form_builder_z/validators/src/core/required_validator.dart';

class ExampleForm extends FormEntity {
  ExampleForm({
    InputEntity<String>? stringInput,
    int maxLength = 8,
    super.formKey,
  }) : stringInput =
           stringInput ??
           InputEntity<String>.pure(
             field: 'text',
             validators: [
               const RequiredValidator(),
               MaxLengthValidator(maxLength),
             ],
           ),
       fileInput = const InputEntity<XFile>.pure(
         field: 'file',
         validators: [
           RequiredValidator(),
           XFileSizeValidator(
             1024 * 1024, // 1MB
           ),
         ],
       );

  InputEntity<String> stringInput;

  InputEntity<XFile>? fileInput;

  @override
  List<InputEntity> get inputs => [stringInput];

  @override
  void save(Map<String, dynamic> fields) {
    stringInput = stringInput.dirty(
      value: fields[stringInput.field] as String?,
    );
  }
}
