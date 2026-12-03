import 'package:material_ui/material_ui.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../form_builder_z.dart';

/// All additional Nylo-inspired fields using the unchanged model/save contract.
class NyloFieldsForm extends FormEntity {
  NyloFieldsForm({super.formKey});

  InputEntity<String> name = const InputEntity<String>.pure(
    field: 'name',
    validators: [RequiredValidator()],
  );
  InputEntity<String> description = const InputEntity<String>.pure(
    field: 'description',
  );
  InputEntity<String> website = InputEntity<String>.pure(
    field: 'website',
    validators: [UrlValidator()],
  );
  InputEntity<String> phone = const InputEntity<String>.pure(field: 'phone');
  InputEntity<double> amount = const InputEntity<double>.pure(
    field: 'amount',
    validators: [RequiredValidator()],
  );
  InputEntity<String> code = const InputEntity<String>.pure(
    field: 'code',
    validators: [MinLengthValidator(6)],
  );
  InputEntity<String> country = const InputEntity<String>.pure(
    field: 'country',
  );
  InputEntity<String> delivery = const InputEntity<String>.pure(
    field: 'delivery',
  );
  InputEntity<List<String>> interests = const InputEntity<List<String>>.pure(
    field: 'interests',
  );
  InputEntity<List<String>> contactMethods =
      const InputEntity<List<String>>.pure(field: 'contactMethods');
  InputEntity<String> priority = const InputEntity<String>.pure(
    field: 'priority',
  );
  BoolInput notifications = const BoolInput.pure(field: 'notifications');
  InputEntity<double> rating = const InputEntity<double>.pure(
    field: 'rating',
    value: 3,
  );
  InputEntity<RangeValues> budget = const InputEntity<RangeValues>.pure(
    field: 'budget',
    value: RangeValues(20, 80),
  );
  InputEntity<Color> color = const InputEntity<Color>.pure(
    field: 'color',
    value: Colors.blue,
  );
  XFileInput avatar = const XFileInput.pure(field: 'avatar');
  XFileListInput gallery = const XFileListInput.pure(field: 'gallery');

  PlatformFileInput document = const PlatformFileInput.pure(field: 'document');
  PlatformFileListInput attachments = const PlatformFileListInput.pure(
    field: 'attachments',
  );

  @override
  List<InputEntity> get inputs => [
    name,
    description,
    website,
    phone,
    amount,
    code,
    country,
    delivery,
    interests,
    contactMethods,
    priority,
    notifications,
    rating,
    budget,
    color,
    avatar,
    gallery,
    document,
    attachments,
  ];

  @override
  void save(Map<String, dynamic> fields) {
    name = name.dirty(value: fields[name.field] as String?);
    description = description.dirty(
      value: fields[description.field] as String?,
    );
    website = website.dirty(value: fields[website.field] as String?);
    phone = phone.dirty(value: fields[phone.field] as String?);
    amount = amount.dirty(value: fields[amount.field] as double?);
    code = code.dirty(value: fields[code.field] as String?);
    country = country.dirty(value: fields[country.field] as String?);
    delivery = delivery.dirty(value: fields[delivery.field] as String?);
    interests = interests.dirty(
      value: fields[interests.field] as List<String>?,
    );
    contactMethods = contactMethods.dirty(
      value: fields[contactMethods.field] as List<String>?,
    );
    priority = priority.dirty(value: fields[priority.field] as String?);
    notifications = notifications.dirty(
      value: fields[notifications.field] as bool?,
    );
    rating = rating.dirty(value: fields[rating.field] as double?);
    budget = budget.dirty(value: fields[budget.field] as RangeValues?);
    color = color.dirty(value: fields[color.field] as Color?);
    avatar = avatar.dirty(value: fields[avatar.field] as XFile?);
    gallery = gallery.dirty(value: fields[gallery.field] as List<XFile>?);
    document = document.dirty(value: fields[document.field] as PlatformFile?);
    attachments = attachments.dirty(
      value: fields[attachments.field] as List<PlatformFile>?,
    );
  }
}

class NyloFieldsFormWidget extends FormWidget<NyloFieldsForm> {
  const NyloFieldsFormWidget({
    super.key,
    required super.form,
    super.onSubmit,
    super.onFailure,
    super.onChanged,
    super.useDummyValues,
  });

  @override
  List<Object> fields() => [
    Field.capitalizeWords(
      form.name,
      label: const LabelProps(name: 'Name'),
      dummyValue: 'Alex Sosa',
    ),
    Field.capitalizeSentences(
      form.description,
      label: const LabelProps(
        name: 'Description',
        position: LabelPosition.outside,
      ),
      dummyValue: 'A sample description.',
    ),
    Field.url(
      form.website,
      label: const LabelProps(name: 'Website'),
      dummyValue: 'https://example.com',
    ),
    Field.phoneNumber(
      form.phone,
      label: const LabelProps(name: 'Phone'),
      dummyValue: '+1 (212) 555-1234',
    ),
    Field.currency(
      form.amount,
      label: const LabelProps(name: 'Amount'),
      currency: 'MXN',
      locale: 'es_MX',
      showCalculator: true,
      dummyValue: 150.75,
    ),
    Field.mask(
      form.code,
      label: const LabelProps(name: 'Code'),
      mask: '###-###',
      match: r'\d',
      dummyValue: '123456',
      keyboardType: TextInputType.number,
    ),
    Field.picker<String>(
      form.country,
      label: const LabelProps(name: 'Country'),
      dummyValue: 'MX',
      options: const [
        FormBuilderFieldOption(value: 'MX', child: Text('Mexico')),
        FormBuilderFieldOption(value: 'US', child: Text('United States')),
      ],
    ),
    Field.radio<String>(
      form.delivery,
      label: const LabelProps(name: 'Delivery'),
      dummyValue: 'home',
      options: const [
        FormBuilderFieldOption(value: 'home', child: Text('Home delivery')),
        FormBuilderFieldOption(value: 'pickup', child: Text('Pickup')),
      ],
    ),
    Field.chips<String>(
      form.interests,
      label: const LabelProps(name: 'Interests'),
      dummyValue: ['dart', 'flutter'],
      options: const [
        FormBuilderFieldOption(value: 'dart', child: Text('Dart')),
        FormBuilderFieldOption(value: 'flutter', child: Text('Flutter')),
      ],
    ),
    Field.checkboxGroup<String>(
      form.contactMethods,
      label: const LabelProps(name: 'Contact methods'),
      dummyValue: ['email'],
      options: const [
        FormBuilderFieldOption(value: 'email', child: Text('Email')),
        FormBuilderFieldOption(value: 'sms', child: Text('SMS')),
      ],
    ),
    Field.choiceChips<String>(
      form.priority,
      label: const LabelProps(name: 'Priority'),
      dummyValue: 'normal',
      options: const [
        FormBuilderFieldOption(value: 'normal', child: Text('Normal')),
        FormBuilderFieldOption(value: 'urgent', child: Text('Urgent')),
      ],
    ),
    Field.switchBox(
      form.notifications,
      label: const LabelProps(name: 'Notifications'),
    ),
    Field.slider(
      form.rating,
      label: const LabelProps(name: 'Rating'),
      min: 1,
      max: 5,
      divisions: 4,
    ),
    Field.rangeSlider(
      form.budget,
      label: const LabelProps(name: 'Budget'),
      min: 0,
      max: 100,
    ),
    Field.custom<Color>(
      form.color,
      label: const LabelProps(name: 'Color'),
      builder: (_, state) => Wrap(
        spacing: 8,
        children: [
          for (final color in [Colors.blue, Colors.red])
            TextButton(
              onPressed: state.enabled ? () => state.didChange(color) : null,
              child: Icon(Icons.circle, color: color),
            ),
        ],
      ),
    ),
    Field.image(
      form.avatar,
      label: const LabelProps(name: 'Avatar'),
      maxSize: 5 * 1024 * 1024,
    ),
    Field.images(
      form.gallery,
      label: const LabelProps(name: 'Gallery'),
      maxImages: 4,
      maxSize: 5 * 1024 * 1024,
    ),
    Field.file(
      form.document,
      label: const LabelProps(name: 'PDF document'),
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
      maxSize: 10 * 1024 * 1024,
    ),
    Field.files(
      form.attachments,
      label: const LabelProps(name: 'Attachments'),
      maxFiles: 4,
      maxSize: 10 * 1024 * 1024,
    ),
  ];
}
