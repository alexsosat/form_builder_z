import 'dart:async';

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

class _RevealingPickerForm extends FormWidget<FormattedForm> {
  const _RevealingPickerForm({required super.form, required super.onSubmit});

  static const choice = InputEntity<int>.pure(field: 'choice');

  @override
  List<Object> fields() => [
    Field.picker<int>(
      choice,
      options: const [FormBuilderFieldOption(value: 1, child: Text('Reveal'))],
    ),
    Field.text(_conditional, hidden: form.values['choice'] == null),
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
    expect(submissions, 1);
  });

  testWidgets('Done validates and shares the in-flight submit guard', (
    tester,
  ) async {
    const requiredFirst = InputEntity<String>.pure(
      field: 'first',
      validators: [RequiredValidator(errorText: 'Enter first')],
    );
    final form = FormattedForm([requiredFirst, _last]);
    final pending = Completer<void>();
    final submissions = <Map<String, dynamic>>[];
    final failures = <Map<String, String>>[];
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [Field.text(requiredFirst), Field.number(_last)],
          onSubmit: (values) {
            submissions.add(values);
            return pending.future;
          },
          onFailure: failures.add,
          submitButtonBuilder: (_, submit, _) =>
              ElevatedButton(onPressed: submit, child: const Text('Submit')),
        ),
      ),
    );

    await enter(tester, 'last', '42');
    await _submitField(tester, TextInputAction.done);
    expect(failures, [
      {'first': 'Enter first'},
    ]);
    expect(submissions, isEmpty);
    expect(
      form
          .formKey!
          .currentState!
          .fields['first']!
          .effectiveFocusNode
          .hasPrimaryFocus,
      isTrue,
    );

    await enter(tester, 'first', 'ready');
    await _submitField(tester, TextInputAction.next);
    await _submitField(tester, TextInputAction.done);
    expect(submissions, [
      {'first': 'ready', 'last': 42.0},
    ]);

    await enter(tester, 'last', '43');
    await _submitField(tester, TextInputAction.done);
    expect(submissions, [
      {'first': 'ready', 'last': 42.0},
    ]);
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Submit'))
          .onPressed,
      isNull,
    );
    pending.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('a picker can reveal a later field without submitting', (
    tester,
  ) async {
    final form = FormattedForm([_RevealingPickerForm.choice, _conditional]);
    final submissions = <Map<String, dynamic>>[];
    await tester.pumpWidget(
      host(_RevealingPickerForm(form: form, onSubmit: submissions.add)),
    );
    await tester.tap(find.byKey(const ValueKey('choice')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reveal'));
    await tester.pumpAndSettle();
    expect(submissions, isEmpty);
    expect(form.values['choice'], 1);
    await enter(tester, 'conditional', 'ready');
    await _submitField(tester, TextInputAction.done);
    expect(submissions, [
      {'choice': 1, 'conditional': 'ready'},
    ]);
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
    final initial = DateTime(2025, 3, 20);
    final form = FormattedForm([_first, date.dirty(value: initial)]);
    final submissions = <Map<String, dynamic>>[];
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [Field.text(_first), Field.datetime(date)],
          onSubmit: submissions.add,
        ),
      ),
    );
    await enter(tester, 'first', 'draft');
    await _submitField(tester, TextInputAction.next);
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    expect(submissions, isEmpty);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(submissions, isEmpty);
    expect(form.values['date'], initial);

    await tester.tap(find.byKey(const ValueKey('date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(submissions, isEmpty);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(submissions.single['date'], form.values['date']);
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

  testWidgets(
    'selector controller can update an open final picker without submitting',
    (tester) async {
      final form = FormattedForm([choice]);
      final controller = SelectorFieldController<int, int>();
      final submissions = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            onSubmit: submissions.add,
            declarations: [
              Field.selector<int>(
                choice,
                controller: controller,
                items: (_, _) => [1],
                popupProps: const PopupProps.dialog(),
              ),
            ],
          ),
        ),
      );
      expect(controller.open(), isTrue);
      await tester.pumpAndSettle();
      expect(controller.setValue(2), isTrue);
      await tester.pumpAndSettle();
      expect(
        controller.retrieveItems(autoSelectIfOneItem: true),
        completion([1]),
      );
      await tester.pumpAndSettle();
      expect(form.values['choice'], 1);
      expect(controller.close(), isTrue);
      await tester.pumpAndSettle();
      expect(submissions, isEmpty);
    },
  );

  final initial = DateTime(2025, 3, 20);
  final pickers = <(String, InputEntity, Field, Finder, String, Object)>[
    (
      'date',
      date.dirty(value: initial),
      Field.date(date),
      find.byType(DatePickerDialog),
      'OK',
      initial,
    ),
    (
      'date range',
      range.dirty(
        value: DateTimeRange(start: initial, end: initial),
      ),
      Field.dateRange(
        range,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100),
      ),
      find.byType(DateRangePickerDialog),
      'Save',
      DateTimeRange(start: initial, end: initial),
    ),
    (
      'dropdown',
      choice,
      Field.dropdown<int>(
        choice,
        items: const [DropdownMenuItem(value: 1, child: Text('Dropdown item'))],
      ),
      find.text('Dropdown item').hitTestable(),
      'Dropdown item',
      1,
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
      'Option',
      1,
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
      '1',
      1,
    ),
    (
      'modal sheet selector',
      choice,
      Field.selector<int>(choice, items: (_, _) => [1, 2]),
      find.byType(BottomSheet),
      '1',
      1,
    ),
    (
      'persistent selector',
      choice,
      Field.selector<int>(
        choice,
        items: (_, _) => [1, 2],
        popupProps: const PopupProps.bottomSheet(),
      ),
      find.byType(BottomSheet),
      '1',
      1,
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
      'OK',
      [1],
    ),
    (
      'calculator',
      price.dirty(value: 12.5),
      Field.currency(price, currency: 'USD', showCalculator: true),
      find.byType(SimpleCalculator),
      'Done',
      12.5,
    ),
  ];
  for (final (label, input, picker, popup, confirm, expected) in pickers) {
    testWidgets('final $label submits only after confirmation', (tester) async {
      final form = FormattedForm([_first, input]);
      final submissions = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            declarations: [Field.text(_first), picker],
            onSubmit: submissions.add,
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
      expect(submissions, isEmpty);

      await tester.tap(find.byKey(ValueKey(input.field)));
      await tester.pumpAndSettle();
      if (label == 'multi-selector') {
        await tester.tapAt(tester.getCenter(find.text('1')));
        await tester.pumpAndSettle();
        expect(submissions, isEmpty);
      }
      await tester.tap(find.text(confirm).hitTestable().last);
      await tester.pumpAndSettle();
      expect(submissions.single[input.field], expected);
    });
  }
}
