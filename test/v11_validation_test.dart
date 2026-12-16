import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_z/form_builder_z.dart';
import 'package:material_ui/material_ui.dart';

import 'form_widget_test.dart' show TestFormWidget, host, enter;
import 'formatted_fields_test.dart' show FormattedForm;

const _nameInput = InputEntity<String>.pure(field: 'name', value: 'Valid');

FormattedForm validForm() => FormattedForm([_nameInput]);

void main() {
  testWidgets('declarative errors update without blocking submission', (
    tester,
  ) async {
    const customInput = InputEntity<String>.pure(field: 'custom');
    final form = FormattedForm([_nameInput, customInput]);
    final key = GlobalKey<FormWidgetState>();
    Widget view(String? errorText) => host(
      TestFormWidget(
        key: key,
        form: form,
        declarations: [
          Field.text(
            _nameInput,
            errorText: errorText,
            decoration: const InputDecoration(
              errorStyle: TextStyle(color: Colors.orange),
              errorMaxLines: 2,
            ),
          ),
          Field.custom(
            customInput,
            errorText: errorText,
            builder: (_, _) => const SizedBox(height: 24),
          ),
        ],
      ),
    );

    await tester.pumpWidget(view('First message'));
    expect(find.text('First message'), findsNWidgets(2));
    final messages = tester.widgetList<Text>(find.text('First message'));
    expect(
      messages,
      contains(
        isA<Text>()
            .having((text) => text.style?.color, 'color', Colors.orange)
            .having((text) => text.maxLines, 'maxLines', 2),
      ),
    );
    expect(key.currentState!.saveAndValidate(), isTrue);
    expect(key.currentState!.errors, isEmpty);
    await tester.pumpWidget(view('Updated message'));
    expect(find.text('First message'), findsNothing);
    expect(find.text('Updated message'), findsNWidgets(2));
    await tester.pumpWidget(view(null));
    expect(find.text('Updated message'), findsNothing);
  });

  test('invalidating an unmounted form is a no-op', () {
    validForm().invalidate(_nameInput, 'Unregistered error');
  });

  testWidgets(
    'invalidate errors survive validation and reach failure callbacks',
    (tester) async {
      final form = validForm();
      final key = GlobalKey<FormWidgetState>();
      final failures = <Map<String, String>>[];
      await tester.pumpWidget(
        host(
          TestFormWidget(
            key: key,
            form: form,
            onFailure: failures.add,
            declarations: [Field.text(_nameInput)],
          ),
        ),
      );
      final field = form.formKey!.currentState!.fields['name']!;
      form.invalidate(
        const InputEntity<String>.pure(field: 'missing'),
        'Ignored',
      );
      form.invalidate(_nameInput, 'Name already exists');
      await tester.pump();
      expect(find.text('Name already exists'), findsOneWidget);
      expect(find.text('Ignored'), findsNothing);
      expect(field.validate(focusOnInvalid: false), isFalse);
      expect(key.currentState!.errors, {'name': 'Name already exists'});
      expect(key.currentState!.saveAndValidate(), isFalse);
      await tester.pump();
      expect(key.currentState!.saveAndValidate(), isFalse);
      await tester.pump();
      expect(failures, [
        {'name': 'Name already exists'},
        {'name': 'Name already exists'},
      ]);
      await enter(tester, 'name', 'Updated');
      expect(key.currentState!.saveAndValidate(), isTrue);
      await tester.pump();
      expect(key.currentState!.errors, isEmpty);
    },
  );

  testWidgets('reset clears retained custom errors', (tester) async {
    final form = validForm();
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(
      host(
        TestFormWidget(
          key: key,
          form: form,
          declarations: [Field.text(_nameInput)],
        ),
      ),
    );
    final field = form.formKey!.currentState!.fields['name']!;
    field.invalidate('Server error', shouldFocus: false);
    await tester.pump();
    field.reset();
    await tester.pump();
    expect(key.currentState!.errors, isEmpty);
    expect(key.currentState!.saveAndValidate(), isTrue);
    await tester.pump();
  });

  testWidgets(
    'hidden fields retain invalidations without blocking submission',
    (tester) async {
      final form = validForm();
      final key = GlobalKey<FormWidgetState>();
      Widget view(bool hidden) => host(
        TestFormWidget(
          key: key,
          form: form,
          declarations: [Field.text(_nameInput, hidden: hidden)],
        ),
      );
      await tester.pumpWidget(view(false));
      final field = form.formKey!.currentState!.fields['name']!;
      field.invalidate('Retained error', shouldFocus: false);
      await tester.pump();
      await tester.pumpWidget(view(true));
      expect(key.currentState!.saveAndValidate(), isTrue);
      await tester.pump();
      expect(field.errorText, 'Retained error');
      expect(key.currentState!.errors, isEmpty);
      await tester.pumpWidget(view(false));
      expect(form.formKey!.currentState!.fields['name'], same(field));
      expect(key.currentState!.saveAndValidate(), isFalse);
      await tester.pump();
      expect(key.currentState!.errors, {'name': 'Retained error'});
    },
  );

  testWidgets('retained errors prevent async submit until edited', (
    tester,
  ) async {
    final form = validForm();
    var submissions = 0;
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          onSubmit: (_) => submissions++,
          declarations: [Field.text(_nameInput)],
        ),
      ),
    );
    form.formKey!.currentState!.fields['name']!.invalidate(
      'Try another name',
      shouldFocus: false,
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Submit'));
    await tester.pump();
    expect(submissions, 0);
    await enter(tester, 'name', 'Other name');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Submit'));
    await tester.pump();
    expect(submissions, 1);
  });
}
