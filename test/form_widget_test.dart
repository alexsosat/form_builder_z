import 'dart:async';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_z/example/example_form.dart';
import 'package:form_builder_z/example/example_form_widget.dart';
import 'package:form_builder_z/form_builder_z.dart';

// This deliberately retains the previous inputs/save subclass API.
class LegacyForm extends FormEntity {
  LegacyForm({String? name, super.formKey})
    : nameInput = InputEntity<String>.pure(
        field: 'name',
        value: name,
        validators: const [RequiredValidator(errorText: 'Name required')],
      );

  InputEntity<String> nameInput;
  DoubleInput number = const DoubleInput.pure(field: 'number', validators: []);
  BoolInput checkbox = const BoolInput.pure(field: 'checkbox');
  DateTimeInput date = const DateTimeInput.pure(field: 'date', validators: []);
  DateTimeRangeInput range = const DateTimeRangeInput.pure(field: 'range');
  InputEntity<int> choice = const InputEntity<int>.pure(field: 'choice');
  Uint8ListInput file = const Uint8ListInput.pure(field: 'file');
  int saves = 0;
  Map<String, dynamic>? lastSave;

  @override
  List<InputEntity> get inputs => [
    nameInput,
    number,
    checkbox,
    date,
    range,
    choice,
    file,
  ];

  @override
  void save(Map<String, dynamic> fields) {
    saves++;
    lastSave = Map.of(fields);
    nameInput = nameInput.dirty(value: fields['name'] as String?);
    number = number.dirty(value: fields['number'] as double?);
    checkbox = checkbox.dirty(value: fields['checkbox'] as bool?);
    date = date.dirty(value: fields['date'] as DateTime?);
    range = range.dirty(value: fields['range'] as DateTimeRange?);
    choice = choice.dirty(value: fields['choice'] as int?);
    file = file.dirty(value: fields['file'] as Uint8List?);
  }
}

class TextPresentationForm extends FormEntity {
  TextPresentationForm();

  InputEntity<String> userEmail = const InputEntity<String>.pure(
    field: 'User Email',
  );
  InputEntity<String> password = const InputEntity<String>.pure(
    field: 'password',
  );
  InputEntity<String> bio = const InputEntity<String>.pure(field: 'bio');
  InputEntity<String> plain = const InputEntity<String>.pure(field: 'plain');

  @override
  List<InputEntity> get inputs => [userEmail, password, bio, plain];

  @override
  void save(Map<String, dynamic> values) {
    userEmail = userEmail.dirty(value: values['User Email'] as String?);
    password = password.dirty(value: values['password'] as String?);
    bio = bio.dirty(value: values['bio'] as String?);
    plain = plain.dirty(value: values['plain'] as String?);
  }
}

List<Object> definitions(LegacyForm form) => [
  Field.text(
    form.nameInput,
    decoration: const InputDecoration(labelText: 'Name'),
  ),
  Field.number(
    form.number,
    decoration: const InputDecoration(labelText: 'Number'),
  ),
  Field.checkbox(form.checkbox, title: const Text('Agree')),
  Field.date(form.date),
  Field.dateRange(
    form.range,
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
  ),
  Field.dropdown<int>(
    form.choice,
    items: const [
      DropdownMenuItem(value: 1, child: Text('One')),
      DropdownMenuItem(value: 2, child: Text('Two')),
    ],
  ),
  Field.builder<Uint8List>(
    form.file,
    builder: (context, state) => TextButton(
      onPressed: state.enabled
          ? () => state.didChange(Uint8List.fromList([1, 2]))
          : null,
      child: const Text('Choose file'),
    ),
  ),
];

class TestFormWidget extends FormWidget {
  const TestFormWidget({
    super.key,
    required super.form,
    required this.declarations,
    super.initialValue,
    super.layoutBuilder,
    super.onSubmit,
    super.onFailure,
    super.onChanged,
    super.submitButtonBuilder,
    super.enabled,
    super.useDummyValues,
    super.header,
    super.footer,
    super.mainAxisSpacing,
    super.crossAxisSpacing,
  });

  final List<Object> declarations;

  @override
  List<Object> fields() => declarations;
}

class _DependentCallbackFormWidget extends FormWidget<LegacyForm> {
  const _DependentCallbackFormWidget({
    required super.form,
    required this.onNumberChanged,
    required this.onChoiceChanged,
  }) : super(useDummyValues: false);

  final VoidCallback onNumberChanged;
  final VoidCallback onChoiceChanged;

  @override
  List<Object> fields() => [
    Field.text(form.nameInput, hidden: form.choice.value != 2),
    Field.number(form.number, onChanged: (_) => onNumberChanged()),
    Field.checkbox(form.checkbox),
    Field.date(form.date),
    Field.dateRange(
      form.range,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    ),
    Field.dropdown<int>(
      form.choice,
      items: const [
        DropdownMenuItem(value: 1, child: Text('One')),
        DropdownMenuItem(value: 2, child: Text('Two')),
      ],
      onChanged: (value) {
        onChoiceChanged();
        form.save({
          ...form.values,
          'number': value == null ? null : value * 10.0,
        });
      },
    ),
    Field.builder<Uint8List>(form.file, builder: (_, __) => const SizedBox()),
  ];
}

Widget host(Widget child) => MaterialApp(
  localizationsDelegates: const [FormBuilderZLocalizations.delegate],
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

Future<void> enter(WidgetTester tester, String name, String value) async {
  final field = find.byKey(ValueKey(name));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pump();
}

void main() {
  testWidgets('generates all fields and preserves pure initial inputs', (
    tester,
  ) async {
    final form = LegacyForm(name: 'Initial');
    final key = GlobalKey<FormWidgetState>();
    final declaredFields = definitions(form).cast<Field>().toList();
    expect(
      declaredFields.map((field) => field.entity),
      orderedEquals(form.inputs),
    );
    expect(
      declaredFields.map((field) => field.name),
      orderedEquals(form.inputs.map((input) => input.field)),
    );
    expect(Field.widget(child: const SizedBox()).entity, isNull);
    expect(Field.widget(child: const SizedBox()).name, isEmpty);
    await tester.pumpWidget(
      host(TestFormWidget(key: key, form: form, declarations: declaredFields)),
    );
    expect(find.byType(FormBuilder), findsOneWidget);
    expect(find.byType(FormBuilderTextField), findsNWidgets(2));
    expect(find.byType(FormBuilderCheckbox), findsOneWidget);
    expect(find.byType(FormBuilderDateTimePicker), findsOneWidget);
    expect(find.byType(FormBuilderDateRangePicker), findsOneWidget);
    expect(find.byType(FormBuilderDropdown<int>), findsOneWidget);
    expect(find.byType(FormBuilderField<Uint8List>), findsOneWidget);
    for (final input in form.inputs) {
      final control = find.byKey(ValueKey(input.field));
      expect(control, findsOneWidget);
      expect(tester.widget<FormBuilderField>(control).name, input.field);
    }
    expect(form.isPure, isTrue);
    expect(form.saves, 0);
    expect(find.text('Initial'), findsOneWidget);
    expect(key.currentState!.saveAndValidate(), isTrue);
    expect(form.lastSave!.keys, unorderedEquals(form.values.keys));
  });

  testWidgets('edits save a complete typed map and retain other values', (
    tester,
  ) async {
    final form = LegacyForm(name: 'Initial');
    final formKey = GlobalKey<FormBuilderState>();
    // Use the previous externally supplied form key contract.
    final keyed = LegacyForm(name: 'Initial', formKey: formKey);
    await tester.pumpWidget(
      host(TestFormWidget(form: keyed, declarations: definitions(keyed))),
    );
    await enter(tester, 'name', 'Edited');
    expect(keyed.nameInput.value, 'Edited');
    expect(keyed.nameInput.isPure, isFalse);
    expect(keyed.lastSave!.length, 7);
    await enter(tester, 'number', '12.5');
    expect(keyed.number.value, 12.5);
    final date = DateTime(2026, 5, 1);
    final range = DateTimeRange(start: date, end: DateTime(2026, 5, 4));
    formKey.currentState!.fields['date']!.didChange(date);
    formKey.currentState!.fields['range']!.didChange(range);
    formKey.currentState!.fields['choice']!.didChange(2);
    formKey.currentState!.fields['checkbox']!.didChange(true);
    await tester.pump();
    expect(keyed.date.value, date);
    expect(keyed.range.value, range);
    expect(keyed.choice.value, 2);
    expect(keyed.checkbox.value, isTrue);
    final pick = find.text('Choose file');
    await tester.ensureVisible(pick);
    await tester.tap(pick);
    await tester.pump();
    expect(keyed.file.value, orderedEquals([1, 2]));
    expect(keyed.nameInput.value, 'Edited');
    expect(form.saves, 0);
  });

  testWidgets(
    'numeric drafts block widget validation and clear when corrected',
    (tester) async {
      final form = LegacyForm(name: 'Valid');
      final key = GlobalKey<FormWidgetState>();
      await tester.pumpWidget(
        host(
          TestFormWidget(key: key, form: form, declarations: definitions(form)),
        ),
      );
      await enter(tester, 'number', '4.5');
      await enter(tester, 'number', 'invalid');
      expect(form.number.value, 4.5);
      expect(form.isValid, isTrue);
      expect(key.currentState!.saveAndValidate(), isFalse);
      await tester.pump();
      expect(find.text('Enter a valid number'), findsOneWidget);
      await enter(tester, 'number', '6');
      expect(form.number.value, 6.0);
      expect(find.text('Enter a valid number'), findsNothing);
      expect(key.currentState!.saveAndValidate(), isTrue);
      await enter(tester, 'number', '');
      expect(form.number.value, isNull);
      expect(key.currentState!.saveAndValidate(), isTrue);
    },
  );

  testWidgets('validators resolve replaced inputs and clear submit errors', (
    tester,
  ) async {
    final form = ExampleForm(maxLength: 3);
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(
      host(ExampleFormWidget(useDummyValues: false, key: key, form: form)),
    );
    expect(key.currentState!.saveAndValidate(), isFalse);
    await tester.pump();
    await enter(tester, 'text', 'abcd');
    expect(key.currentState!.saveAndValidate(), isFalse);
    await enter(tester, 'text', 'abc');
    expect(key.currentState!.saveAndValidate(), isTrue);
    form.stringInput = form.stringInput.dirty(
      value: 'abc',
      validators: const [MaxLengthValidator(2, errorText: 'New rule')],
    );
    expect(key.currentState!.saveAndValidate(), isFalse);
    await tester.pump();
    expect(find.text('New rule'), findsOneWidget);
  });

  testWidgets('rebuilds preserve drafts and synchronize changed model values', (
    tester,
  ) async {
    final form = LegacyForm(name: 'Initial');
    final key = GlobalKey<FormWidgetState>();
    Widget page() => host(
      TestFormWidget(key: key, form: form, declarations: definitions(form)),
    );
    await tester.pumpWidget(page());
    await enter(tester, 'number', 'bad draft');
    final before = form.saves;
    await tester.pumpWidget(page());
    await tester.pump();
    expect(find.text('bad draft'), findsOneWidget);
    expect(form.saves, before);
    form.save({...form.values, 'name': 'External', 'number': 9.0});
    final after = form.saves;
    await tester.pumpWidget(page());
    await tester.pump();
    expect(find.text('External'), findsOneWidget);
    expect(find.text('9.0'), findsOneWidget);
    expect(form.saves, after);
  });

  testWidgets('custom layout and button receive fields and submit state', (
    tester,
  ) async {
    final form = ExampleForm();
    var submissions = 0;
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [Field.text(form.stringInput)],
          layoutBuilder: (context, fields) =>
              Row(children: [Expanded(child: fields.single)]),
          onSubmit: (_) {
            submissions++;
          },
          submitButtonBuilder: (context, submit, busy) => TextButton(
            onPressed: submit,
            child: Text(busy ? 'Working' : 'Send'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Send'));
    await tester.pump();
    expect(submissions, 0);
    await enter(tester, 'text', 'Valid');
    await tester.tap(find.text('Send'));
    await tester.pump();
    expect(submissions, 1);
  });

  testWidgets('async submission uses a snapshot and prevents duplicate taps', (
    tester,
  ) async {
    final form = ExampleForm();
    final pending = Completer<void>();
    final key = GlobalKey<FormWidgetState>();
    var submissions = 0;
    Map<String, dynamic>? submitted;
    await tester.pumpWidget(
      host(
        ExampleFormWidget(
          useDummyValues: false,
          key: key,
          form: form,
          onSubmit: (values) {
            submissions++;
            submitted = values;
            return pending.future;
          },
        ),
      ),
    );
    await enter(tester, 'text', 'First');
    await tester.tap(find.text('Submit'));
    await tester.pump();
    expect(key.currentState!.isSubmitting, isTrue);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
    await enter(tester, 'text', 'Second');
    expect(submissions, 1);
    expect(submitted, {'text': 'First'});
    pending.complete();
    await tester.pump();
    expect(key.currentState!.isSubmitting, isFalse);
  });

  testWidgets('programmatic submission validates and awaits the callback', (
    tester,
  ) async {
    final key = GlobalKey<FormWidgetState>();
    final pending = Completer<void>();
    final failures = <Map<String, String>>[];
    final submissions = <Map<String, dynamic>>[];
    await tester.pumpWidget(
      host(
        ExampleFormWidget(
          key: key,
          form: ExampleForm(),
          useDummyValues: false,
          onFailure: failures.add,
          onSubmit: (values) {
            submissions.add(values);
            return pending.future;
          },
          submitButtonBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );

    await key.currentState!.submit();
    expect(failures.single, contains('text'));
    expect(submissions, isEmpty);

    await enter(tester, 'text', 'Valid');
    var completed = false;
    final submission = key.currentState!.submit().then((_) => completed = true);
    await key.currentState!.submit();
    expect(completed, isFalse);
    expect(key.currentState!.isSubmitting, isTrue);
    expect(submissions.single, {'text': 'Valid'});

    pending.complete();
    await submission;
    expect(completed, isTrue);
    expect(key.currentState!.isSubmitting, isFalse);
  });

  testWidgets('submission failure reports error and restores button', (
    tester,
  ) async {
    final form = ExampleForm();
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(
      host(
        ExampleFormWidget(
          useDummyValues: false,
          key: key,
          form: form,
          onSubmit: (_) async {
            throw StateError('save failed');
          },
        ),
      ),
    );
    await enter(tester, 'text', 'Valid');
    await tester.tap(find.text('Submit'));
    await tester.pump();
    expect(tester.takeException(), isA<StateError>());
    expect(key.currentState!.isSubmitting, isFalse);
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNotNull,
    );
  });

  testWidgets('disabled forms do not accept edits or submission', (
    tester,
  ) async {
    final form = ExampleForm();
    await tester.pumpWidget(
      host(
        ExampleFormWidget(
          useDummyValues: false,
          form: form,
          enabled: false,
          onSubmit: (_) {},
        ),
      ),
    );
    expect(
      tester
          .widget<FormBuilderTextField>(find.byType(FormBuilderTextField))
          .enabled,
      isFalse,
    );
    expect(
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
      isNull,
    );
    expect(form.isPure, isTrue);
  });

  testWidgets(
    'switching forms discards old drafts and releases old ownership',
    (tester) async {
      final first = ExampleForm();
      final second = ExampleForm(
        stringInput: const InputEntity<String>.pure(
          field: 'text',
          value: 'Second',
        ),
      );
      final key = GlobalKey<FormWidgetState>();
      await tester.pumpWidget(
        host(ExampleFormWidget(useDummyValues: false, key: key, form: first)),
      );
      await enter(tester, 'text', 'First');
      await tester.pumpWidget(
        host(ExampleFormWidget(useDummyValues: false, key: key, form: second)),
      );
      expect(find.text('Second'), findsOneWidget);
      await tester.pumpWidget(
        host(ExampleFormWidget(useDummyValues: false, form: first)),
      );
      expect(find.text('First'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        host(ExampleFormWidget(useDummyValues: false, form: first)),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('missing layout fields prevent validation', (tester) async {
    final form = ExampleForm();
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(
      host(
        TestFormWidget(
          key: key,
          form: form,
          declarations: [Field.text(form.stringInput)],
          layoutBuilder: (_, fields) => const SizedBox(),
        ),
      ),
    );
    expect(() => key.currentState!.saveAndValidate(), throwsStateError);
  });

  testWidgets('old submissions cannot unlock a newly mounted form', (
    tester,
  ) async {
    final first = ExampleForm();
    final second = ExampleForm();
    final oldPending = Completer<void>();
    final newPending = Completer<void>();
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(
      host(
        ExampleFormWidget(
          useDummyValues: false,
          key: key,
          form: first,
          onSubmit: (_) => oldPending.future,
        ),
      ),
    );
    await enter(tester, 'text', 'First');
    await tester.tap(find.text('Submit'));
    await tester.pump();
    await tester.pumpWidget(
      host(
        ExampleFormWidget(
          useDummyValues: false,
          key: key,
          form: second,
          onSubmit: (_) => newPending.future,
        ),
      ),
    );
    await enter(tester, 'text', 'Second');
    await tester.tap(find.text('Submit'));
    await tester.pump();
    oldPending.complete();
    await tester.pump();
    expect(key.currentState!.isSubmitting, isTrue);
    await tester.pumpWidget(const SizedBox());
    newPending.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('rows have equal widths and embedded widgets add no values', (
    tester,
  ) async {
    final form = LegacyForm(name: 'Initial');
    final key = GlobalKey<FormWidgetState>();
    List<Object> layout() {
      final fields = definitions(form);
      return [
        [fields[0], fields[1]],
        Field.widget(child: const Divider(key: ValueKey('divider'))),
        ...fields.skip(2),
      ];
    }

    Widget page() => host(
      TestFormWidget(
        key: key,
        form: form,
        declarations: layout(),
        header: const Text('Header'),
        footer: const Text('Footer'),
        mainAxisSpacing: 20,
        crossAxisSpacing: 12,
      ),
    );
    await tester.pumpWidget(page());
    final nameRect = tester.getRect(find.byKey(const ValueKey('name')));
    final numberRect = tester.getRect(find.byKey(const ValueKey('number')));
    expect(nameRect.top, numberRect.top);
    expect(nameRect.width, closeTo(numberRect.width, 0.01));
    expect(numberRect.left - nameRect.right, closeTo(12, 0.01));
    final dividerRect = tester.getRect(find.byKey(const ValueKey('divider')));
    expect(dividerRect.top - nameRect.bottom, closeTo(20, 0.01));
    expect(find.text('Header'), findsOneWidget);
    expect(find.text('Footer'), findsOneWidget);
    await enter(tester, 'name', 'Changed');
    await tester.pumpWidget(page());
    expect(find.text('Changed'), findsOneWidget);
    expect(key.currentState!.saveAndValidate(), isTrue);
    expect(
      form.values.keys,
      unorderedEquals([
        'name',
        'number',
        'checkbox',
        'date',
        'range',
        'choice',
        'file',
      ]),
    );
  });

  testWidgets(
    'text factories configure presentation and keep exact model keys',
    (tester) async {
      final form = TextPresentationForm();
      final key = GlobalKey<FormWidgetState>();
      await tester.pumpWidget(
        host(
          TestFormWidget(
            key: key,
            form: form,
            declarations: [
              Field.email(
                form.userEmail,
                label: const LabelProps(name: 'Email address'),
              ),
              Field.password(form.password),
              Field.textArea(form.bio, maxLines: 3),
              Field.text(
                form.plain,
                decoration: const InputDecoration(labelText: 'Custom label'),
              ),
            ],
          ),
        ),
      );
      final email = tester.widget<FormBuilderTextField>(
        find.byKey(const ValueKey('User Email')),
      );
      final password = tester.widget<FormBuilderTextField>(
        find.byKey(const ValueKey('password')),
      );
      final bio = tester.widget<FormBuilderTextField>(
        find.byKey(const ValueKey('bio')),
      );
      expect(email.keyboardType, TextInputType.emailAddress);
      expect(email.decoration.labelText, 'Email address');
      expect(password.obscureText, isTrue);
      expect(bio.keyboardType, TextInputType.multiline);
      expect(bio.maxLines, 3);
      expect(
        tester
            .widget<FormBuilderTextField>(find.byKey(const ValueKey('plain')))
            .decoration
            .labelText,
        'Custom label',
      );
      // Factories do not inject validators into the existing model.
      await enter(tester, 'User Email', 'not an email');
      expect(key.currentState!.saveAndValidate(), isTrue);
      expect(form.values['User Email'], 'not an email');
      expect(form.values, isNot(contains('user_email')));
    },
  );

  testWidgets('datetime factory retains bounds and model date values', (
    tester,
  ) async {
    final form = LegacyForm(name: 'Valid');
    final fields = definitions(form);
    final first = DateTime(2020);
    final last = DateTime(2030);
    fields[3] = Field.datetime(form.date, firstDate: first, lastDate: last);
    await tester.pumpWidget(
      host(TestFormWidget(form: form, declarations: fields)),
    );
    final picker = tester.widget<FormBuilderDateTimePicker>(
      find.byType(FormBuilderDateTimePicker),
    );
    expect(picker.inputType, InputType.both);
    expect(picker.firstDate, first);
    expect(picker.lastDate, last);
  });

  testWidgets(
    'callbacks report accepted typed changes and complete validation errors',
    (tester) async {
      final form = LegacyForm();
      final key = GlobalKey<FormWidgetState>();
      final changes = <(String, dynamic)>[];
      final failures = <Map<String, String>>[];
      await tester.pumpWidget(
        host(
          TestFormWidget(
            key: key,
            form: form,
            declarations: definitions(form),
            onChanged: (name, value) {
              expect(form.values[name], value);
              expect(form.lastSave!.length, 7);
              changes.add((name, value));
            },
            onFailure: failures.add,
          ),
        ),
      );
      await enter(tester, 'number', 'bad');
      expect(changes.last, ('number', null));
      expect(failures, isEmpty);
      expect(key.currentState!.saveAndValidate(), isFalse);
      expect(failures.single, {
        'name': 'Name required',
        'number': 'Enter a valid number',
      });
      expect(key.currentState!.errors, failures.single);
      expect(() => failures.single['extra'] = 'error', throwsUnsupportedError);
      await enter(tester, 'name', 'Valid');
      await enter(tester, 'number', '12.5');
      expect(changes.last, ('number', 12.5));
      expect(key.currentState!.saveAndValidate(), isTrue);
      expect(key.currentState!.errors, isEmpty);
      expect(failures, hasLength(1));
    },
  );

  testWidgets(
    'field onChanged runs with typed model values before form onChanged',
    (tester) async {
      final formKey = GlobalKey<FormBuilderState>();
      final form = LegacyForm(formKey: formKey);
      final events = <String>[];
      final date = DateTime(2026, 6, 10);
      final datetime = DateTime(2026, 6, 10, 14, 30);
      final range = DateTimeRange(start: date, end: DateTime(2026, 6, 12));
      final textForm = TextPresentationForm();

      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            useDummyValues: false,
            onChanged: (name, value) => events.add('form:$name=$value'),
            declarations: [
              Field.text(
                form.nameInput,
                onChanged: (String? value) {
                  expect(form.nameInput.value, value);
                  events.add('field:name=$value');
                },
              ),
              Field.number(
                form.number,
                onChanged: (double? value) {
                  expect(form.number.value, value);
                  events.add('field:number=$value');
                },
              ),
              Field.checkbox(
                form.checkbox,
                onChanged: (bool? value) => events.add('field:checkbox=$value'),
              ),
              Field.date(
                form.date,
                onChanged: (DateTime? value) => events.add('field:date=$value'),
              ),
              Field.dateRange(
                form.range,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                onChanged: (DateTimeRange? value) =>
                    events.add('field:range=$value'),
              ),
              Field.dropdown<int>(
                form.choice,
                items: const [
                  DropdownMenuItem(value: 1, child: Text('One')),
                  DropdownMenuItem(value: 2, child: Text('Two')),
                ],
                onChanged: (int? value) => events.add('field:choice=$value'),
              ),
              Field.builder<Uint8List>(
                form.file,
                onChanged: (Uint8List? value) =>
                    events.add('field:file=${value?.length}'),
                builder: (_, state) => TextButton(
                  onPressed: () =>
                      state.didChange(Uint8List.fromList([7, 8, 9])),
                  child: const Text('Pick bytes'),
                ),
              ),
            ],
          ),
        ),
      );

      expect(events, isEmpty);
      await enter(tester, 'name', 'Ada');
      expect(events, ['field:name=Ada', 'form:name=Ada']);

      events.clear();
      await enter(tester, 'number', '4.5');
      await enter(tester, 'number', 'bad');
      await enter(tester, 'number', '');
      expect(events, [
        'field:number=4.5',
        'form:number=4.5',
        'field:number=4.5',
        'form:number=4.5',
        'field:number=null',
        'form:number=null',
      ]);

      events.clear();
      formKey.currentState!.fields['checkbox']!.didChange(true);
      formKey.currentState!.fields['date']!.didChange(date);
      formKey.currentState!.fields['range']!.didChange(range);
      formKey.currentState!.fields['choice']!.didChange(2);
      await tester.pump();
      final pick = find.text('Pick bytes');
      await tester.ensureVisible(pick);
      await tester.tap(pick);
      await tester.pump();
      expect(events, [
        'field:checkbox=true',
        'form:checkbox=true',
        'field:date=$date',
        'form:date=$date',
        'field:range=$range',
        'form:range=$range',
        'field:choice=2',
        'form:choice=2',
        'field:file=3',
        'form:file=[7, 8, 9]',
      ]);

      final textEvents = <(String, String?)>[];
      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: textForm,
            useDummyValues: false,
            declarations: [
              Field.email(
                textForm.userEmail,
                onChanged: (v) => textEvents.add(('email', v)),
              ),
              Field.password(
                textForm.password,
                viewable: true,
                onChanged: (v) => textEvents.add(('password', v)),
              ),
              Field.textArea(
                textForm.bio,
                onChanged: (v) => textEvents.add(('bio', v)),
              ),
              Field.text(
                textForm.plain,
                onChanged: (v) => textEvents.add(('plain', v)),
              ),
            ],
          ),
        ),
      );
      await enter(tester, 'User Email', 'ada@example.com');
      await enter(tester, 'password', 's3cr3t');
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      await enter(tester, 'bio', 'Line 1\nLine 2');
      expect(textEvents, [
        ('email', 'ada@example.com'),
        ('password', 's3cr3t'),
        ('bio', 'Line 1\nLine 2'),
      ]);

      final dtKey = GlobalKey<FormBuilderState>();
      final dtForm = LegacyForm(formKey: dtKey);
      DateTime? observedDatetime;
      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: dtForm,
            useDummyValues: false,
            declarations: [
              ...definitions(dtForm)
                ..[3] = Field.datetime(
                  dtForm.date,
                  onChanged: (value) => observedDatetime = value,
                ),
            ],
          ),
        ),
      );
      dtKey.currentState!.fields['date']!.didChange(datetime);
      await tester.pump();
      expect(observedDatetime, datetime);
    },
  );

  testWidgets(
    'field onChanged ignores dummy seeding and external syncs and uses latest closure',
    (tester) async {
      final form = ExampleForm();
      final calls = <String>[];
      Widget page(String tag) => host(
        TestFormWidget(
          form: form,
          declarations: [
            Field.text(
              form.stringInput,
              dummyValue: 'Seeded',
              onChanged: (value) => calls.add('$tag:$value'),
            ),
          ],
        ),
      );

      await tester.pumpWidget(page('v1'));
      expect(form.stringInput.value, 'Seeded');
      expect(calls, isEmpty);

      form.save({'text': 'External'});
      await tester.pumpWidget(page('v2'));
      await tester.pump();
      expect(find.text('External'), findsOneWidget);
      expect(calls, isEmpty);

      await enter(tester, 'text', 'Typed');
      expect(calls, ['v2:Typed']);
    },
  );

  testWidgets(
    'field onChanged mutations synchronize dependent fields without loops',
    (tester) async {
      final formKey = GlobalKey<FormBuilderState>();
      final form = LegacyForm(formKey: formKey);
      var numberCallbacks = 0;
      var choiceCallbacks = 0;

      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, _) => _DependentCallbackFormWidget(
              form: form,
              onNumberChanged: () => numberCallbacks++,
              onChoiceChanged: () => choiceCallbacks++,
            ),
          ),
        ),
      );

      formKey.currentState!.fields['choice']!.didChange(2);
      await tester.pump();
      expect(choiceCallbacks, 1);
      expect(numberCallbacks, 0);
      expect(form.number.value, 20.0);
      expect(formKey.currentState!.fields['number']!.value, '20.0');
      expect(find.byKey(const ValueKey('name')), findsOneWidget);

      formKey.currentState!.fields['choice']!.didChange(1);
      await tester.pump();
      expect(choiceCallbacks, 2);
      expect(numberCallbacks, 0);
      expect(form.number.value, 10.0);
      expect(formKey.currentState!.fields['number']!.value, '10.0');
      expect(find.byKey(const ValueKey('name')), findsNothing);
    },
  );

  for (final layout in <List<Object>>[
    [const Text('Use Field.widget')],
    [<Field>[]],
    [
      [
        Field.text(const InputEntity<String>.pure(field: 'text')),
        [Field.text(const InputEntity<String>.pure(field: 'text'))],
      ],
    ],
    [
      [Field.widget(child: const Divider())],
    ],
  ]) {
    testWidgets('rejects malformed field layout $layout', (tester) async {
      await tester.pumpWidget(
        host(TestFormWidget(form: ExampleForm(), declarations: layout)),
      );
      expect(tester.takeException(), isA<ArgumentError>());
    });
  }

  testWidgets('rejects changing row structure while mounted', (tester) async {
    final form = ExampleForm();
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(
      host(
        TestFormWidget(
          key: key,
          form: form,
          declarations: [Field.text(form.stringInput)],
        ),
      ),
    );
    await tester.pumpWidget(
      host(
        TestFormWidget(
          key: key,
          form: form,
          declarations: [
            [Field.text(form.stringInput)],
          ],
        ),
      ),
    );
    expect(tester.takeException(), isA<ArgumentError>());
  });

  testWidgets('duplicate mounts are rejected', (tester) async {
    final form = ExampleForm();
    await tester.pumpWidget(
      host(
        Column(
          children: [
            ExampleFormWidget(useDummyValues: false, form: form),
            ExampleFormWidget(useDummyValues: false, form: form),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isA<StateError>());
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      host(ExampleFormWidget(useDummyValues: false, form: form)),
    );
    expect(tester.takeException(), isNull);
  });

  for (final fields in <List<Object>>[
    [],
    [Field.text(const InputEntity<String>.pure(field: 'missing'))],
    [Field.number(const DoubleInput.pure(field: 'text'))],
    [
      Field.text(const InputEntity<String>.pure(field: 'text')),
      Field.text(const InputEntity<String>.pure(field: 'text')),
    ],
  ]) {
    testWidgets('rejects invalid definitions $fields', (tester) async {
      await tester.pumpWidget(
        host(TestFormWidget(form: ExampleForm(), declarations: fields)),
      );
      expect(tester.takeException(), isA<ArgumentError>());
    });
  }
}
