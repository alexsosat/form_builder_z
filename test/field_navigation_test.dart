import 'package:flutter/services.dart' show LogicalKeyboardKey;

import 'package:flutter_simple_calculator/flutter_simple_calculator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_z/form_builder_z.dart';
import 'package:material_ui/material_ui.dart';

import 'form_widget_test.dart' show TestFormWidget, enter, host;
import 'formatted_fields_test.dart' show FormattedForm;

const _first = InputEntity<String>.pure(field: 'first');
const _conditional = InputEntity<String>.pure(field: 'conditional');
const _last = InputEntity<double>.pure(field: 'last');

class _ConditionalForm extends FormWidget<FormattedForm> {
  const _ConditionalForm({required super.form, required super.onSubmit});

  static const _disabled = InputEntity<String>.pure(field: 'disabled');
  static const _readOnly = InputEntity<String>.pure(field: 'readOnly');

  @override
  List<Object> fields() => [
    [
      Field.password(_first),
      Field.text(_conditional, hidden: form.values['first'] == 'skip'),
    ],
    Field.widget(child: const Divider()),
    Field.text(_disabled, enabled: false),
    Field.text(_readOnly, readOnly: true),
    Field.number(_last),
  ];
}

Future<void> _submitField(WidgetTester tester, TextInputAction action) async {
  await tester.testTextInput.receiveAction(action);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('focus follows rows and current field eligibility', (
    tester,
  ) async {
    var submissions = 0;
    final form = FormattedForm([
      _first,
      _conditional,
      _ConditionalForm._disabled,
      _ConditionalForm._readOnly,
      _last,
    ]);
    Widget page() =>
        host(_ConditionalForm(form: form, onSubmit: (_) => submissions++));
    await tester.pumpWidget(page());
    final fields = form.formKey!.currentState!.fields;
    FocusNode node(String name) => fields[name]!.effectiveFocusNode;
    final original = node('first');

    await enter(tester, 'first', 'include');
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).first)
          .textInputAction,
      TextInputAction.next,
    );
    await _submitField(tester, TextInputAction.next);
    expect(node('conditional').hasPrimaryFocus, isTrue);

    await enter(tester, 'first', 'skip');
    await tester.pumpWidget(page());
    expect(node('first'), same(original));
    expect(original.hasPrimaryFocus, isTrue);
    await _submitField(tester, TextInputAction.next);
    expect(node('last').hasPrimaryFocus, isTrue);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).last)
          .textInputAction,
      TextInputAction.done,
    );
    await _submitField(tester, TextInputAction.done);
    expect(node('last').hasFocus, isFalse);
    expect(submissions, 0);
  });

  testWidgets('outside taps clear focus and reach their target', (
    tester,
  ) async {
    final form = FormattedForm([_first, _conditional]);
    var inside = 0;
    var outside = 0;
    await tester.pumpWidget(
      host(
        Column(
          children: [
            TestFormWidget(
              form: form,
              declarations: [
                Field.text(_first, textInputAction: TextInputAction.go),
                Field.textArea(_conditional),
              ],
              footer: GestureDetector(
                onTap: () => inside++,
                child: const Text('Inside'),
              ),
            ),
            GestureDetector(
              onTap: () => outside++,
              child: const Text('Outside'),
            ),
          ],
        ),
      ),
    );
    final fields = form.formKey!.currentState!.fields;
    await enter(tester, 'first', 'draft');
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).first)
          .textInputAction,
      TextInputAction.go,
    );
    await _submitField(tester, TextInputAction.go);
    expect(fields['conditional']!.effectiveFocusNode.hasPrimaryFocus, isTrue);
    expect(
      tester.testTextInput.setClientArgs?['inputAction'],
      'TextInputAction.newline',
    );

    await tester.tap(find.text('Inside'));
    await tester.pump();
    expect(inside, 1);
    expect(fields['conditional']!.effectiveFocusNode.hasFocus, isTrue);

    await enter(tester, 'conditional', 'draft');
    await tester.tap(find.text('Outside'));
    await tester.pump();
    expect(outside, 1);
    expect(fields['conditional']!.effectiveFocusNode.hasFocus, isFalse);
  });

  const date = DateTimeInput.pure(field: 'date');
  const range = DateTimeRangeInput.pure(field: 'range');
  const choice = InputEntity<int>.pure(field: 'choice');
  const choices = InputEntity<List<int>>.pure(field: 'choices');
  const price = DoubleInput.pure(field: 'price', validators: []);
  testWidgets('validation and Tab can focus a picker without opening it', (
    tester,
  ) async {
    const requiredDate = DateTimeInput.pure(
      field: 'date',
      validators: [RequiredValidator(errorText: 'Pick a date')],
    );
    final form = FormattedForm([_first, requiredDate]);
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(
      host(
        TestFormWidget(
          key: key,
          form: form,
          declarations: [Field.text(_first), Field.date(requiredDate)],
        ),
      ),
    );
    final focus =
        form.formKey!.currentState!.fields['date']!.effectiveFocusNode;
    await enter(tester, 'first', 'draft');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(focus.hasPrimaryFocus, isTrue);
    expect(find.byType(DatePickerDialog), findsNothing);

    await enter(tester, 'first', 'updated');
    expect(key.currentState!.saveAndValidate(), isFalse);
    await tester.pumpAndSettle();
    expect(focus.hasPrimaryFocus, isTrue);
    expect(find.byType(DatePickerDialog), findsNothing);
  });

  testWidgets('combined date and time picker keeps its two-step flow', (
    tester,
  ) async {
    final form = FormattedForm([
      _first,
      date.dirty(value: DateTime(2025, 3, 20)),
    ]);
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [Field.text(_first), Field.datetime(date)],
        ),
      ),
    );
    await enter(tester, 'first', 'draft');
    await _submitField(tester, TextInputAction.next);
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(form.values['date'], isA<DateTime>());
  });

  testWidgets('masked and inline currency fields submit like text fields', (
    tester,
  ) async {
    final form = FormattedForm([_first, price, _conditional]);
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [
            Field.mask(_first, mask: '##-##'),
            Field.currency(price, currency: 'USD'),
            Field.text(_conditional),
          ],
        ),
      ),
    );
    final fields = form.formKey!.currentState!.fields;
    await enter(tester, 'first', '1234');
    await _submitField(tester, TextInputAction.next);
    expect(fields['price']!.effectiveFocusNode.hasPrimaryFocus, isTrue);
    await _submitField(tester, TextInputAction.next);
    expect(fields['conditional']!.effectiveFocusNode.hasPrimaryFocus, isTrue);
  });

  final pickers = <(String, InputEntity, Field, Finder)>[
    ('date', date, Field.date(date), find.byType(DatePickerDialog)),
    (
      'date range',
      range,
      Field.dateRange(
        range,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
      ),
      find.byType(DateRangePickerDialog),
    ),
    (
      'dropdown',
      choice,
      Field.dropdown<int>(
        choice,
        items: const [DropdownMenuItem(value: 1, child: Text('Dropdown item'))],
      ),
      find.text('Dropdown item').hitTestable(),
    ),
    (
      'option picker',
      choice,
      Field.picker<int>(
        choice,
        options: const [
          FormBuilderFieldOption(value: 1, child: Text('Option')),
        ],
      ),
      find.byType(BottomSheet),
    ),
    (
      'selector',
      choice,
      Field.selector<int>(
        choice,
        items: (_, _) => [1, 2],
        popupProps: const PopupProps.dialog(),
      ),
      find.byType(Dialog),
    ),
    (
      'multi-selector',
      choices,
      Field.selectorMulti<int>(
        choices,
        items: (_, _) => [1, 2],
        popupProps: const PopupPropsMultiSelection.dialog(),
      ),
      find.byType(Dialog),
    ),
    (
      'calculator',
      price,
      Field.currency(price, currency: 'USD', showCalculator: true),
      find.byType(SimpleCalculator),
    ),
  ];
  for (final (label, input, picker, popup) in pickers) {
    testWidgets('submitting opens the $label once', (tester) async {
      final form = FormattedForm([_first, input]);
      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            declarations: [Field.text(_first), picker],
          ),
        ),
      );
      final state = form.formKey!.currentState!.fields[input.field]!;
      state.focus();
      await tester.pumpAndSettle();
      expect(state.effectiveFocusNode.hasPrimaryFocus, isTrue);
      expect(popup, findsNothing);

      await enter(tester, 'first', 'draft');
      await _submitField(tester, TextInputAction.next);
      expect(popup, findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(popup, findsNothing);
    });
  }
}
