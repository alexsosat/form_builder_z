import 'dart:typed_data';

import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_z/example/conditional_form.dart';
import 'package:form_builder_z/form_builder_z.dart';
import 'package:material_ui/material_ui.dart';

import 'form_widget_test.dart'
    show LegacyForm, TestFormWidget, definitions, enter, host;

void main() {
  testWidgets('initialValue saves typed values and skips dummy values', (
    tester,
  ) async {
    final formKey = GlobalKey<FormBuilderState>();
    final date = DateTime(2026, 5, 1);
    final range = DateTimeRange(start: date, end: DateTime(2026, 5, 4));
    final bytes = Uint8List.fromList([1, 2]);
    final form = LegacyForm(name: 'Before', formKey: formKey)
      ..range = DateTimeRangeInput.pure(field: 'range', value: range);
    final validators = form.nameInput.validators;
    var changes = 0;
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [
            Field.text(form.nameInput, onChanged: (_) => changes++),
            for (final field in definitions(form).cast<Field>().skip(1))
              if (field.name == 'choice')
                Field.dropdown<int>(
                  form.choice,
                  dummyValue: 1,
                  items: const [DropdownMenuItem(value: 1, child: Text('One'))],
                )
              else
                field,
          ],
          initialValue: {
            'name': null,
            'number': 12.5,
            'checkbox': true,
            'date': date,
            'file': bytes,
          },
          onChanged: (_, __) => changes++,
        ),
      ),
    );
    expect(form.saves, 1);
    expect(changes, 0);
    expect(form.values, {
      'name': null,
      'number': 12.5,
      'checkbox': true,
      'date': date,
      'range': range,
      'choice': null,
      'file': bytes,
    });
    expect(form.lastSave, form.values);
    expect(form.isPure, isFalse);
    expect(form.nameInput.validators, same(validators));
    expect(form.nameInput.error, 'Name required');
    final fields = formKey.currentState!.fields;
    expect(fields['name']!.value, isNull);
    expect(fields['number']!.value, '12.5');
    expect(fields['checkbox']!.value, isTrue);
    expect(fields['date']!.value, date);
    expect(fields['range']!.value, range);
    expect(fields['choice']!.value, isNull);
    expect(fields['file']!.value, bytes);
  });

  testWidgets('initialValue applies once per binding', (tester) async {
    final form = LegacyForm();
    final replacement = LegacyForm();
    Widget page(LegacyForm form, String name) => host(
      TestFormWidget(
        form: form,
        declarations: definitions(form),
        initialValue: {'name': name},
      ),
    );

    await tester.pumpWidget(page(form, 'Initial'));
    expect(find.text('Initial'), findsOneWidget);
    expect(form.saves, 1);
    await enter(tester, 'name', 'Edited');
    final saves = form.saves;
    await tester.pumpWidget(page(form, 'Changed map'));
    await tester.pump();
    expect(form.nameInput.value, 'Edited');
    expect(find.text('Edited'), findsOneWidget);
    expect(form.saves, saves);

    await tester.pumpWidget(page(replacement, 'Replacement'));
    expect(replacement.nameInput.value, 'Replacement');
    expect(find.text('Replacement'), findsOneWidget);
    expect(replacement.saves, 1);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(page(replacement, 'Remounted'));
    expect(replacement.nameInput.value, 'Remounted');
    expect(find.text('Remounted'), findsOneWidget);
    expect(replacement.saves, 2);
  });

  testWidgets('initialValue updates conditional fields before display', (
    tester,
  ) async {
    final form = ConditionalForm();
    await tester.pumpWidget(
      host(
        ConditionalFormWidget(
          form: form,
          initialValue: const {'hasDetails': true, 'details': 'Seeded'},
        ),
      ),
    );
    expect(find.byKey(const ValueKey('details')), findsOneWidget);
    expect(find.text('Seeded'), findsOneWidget);
    expect(form.details.value, 'Seeded');
  });

  for (final invalid in <Map<String, dynamic>>[
    {'unknown': 'value'},
    {'number': '12.5'},
  ]) {
    testWidgets('initialValue rejects $invalid before saving', (tester) async {
      final form = LegacyForm(name: 'Before');
      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            declarations: definitions(form),
            initialValue: {'name': 'After', ...invalid},
          ),
        ),
      );
      expect(tester.takeException(), isA<ArgumentError>());
      expect(form.saves, 0);
      expect(form.nameInput.value, 'Before');
      expect(form.isPure, isTrue);
    });
  }
}
