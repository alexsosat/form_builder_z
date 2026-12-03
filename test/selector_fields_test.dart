import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_z/form_builder_z.dart';
import 'package:material_ui/material_ui.dart';
import 'package:selector_plus/selector_plus.dart' show SelectorPlus;

import 'form_widget_test.dart' show TestFormWidget, host;
import 'selection_fields_test.dart' show selectionForm;

const _choice = InputEntity<int>.pure(field: 'choice');
const _checked = InputEntity<List<int>>.pure(field: 'checked');

const _clearSuffix = DropdownSuffixProps(
  clearButtonProps: ClearButtonProps(isVisible: true),
);

List<Object> _fields({
  bool enabled = true,
  bool readOnly = false,
  bool hidden = false,
  ValueChanged<int?>? onChoiceChanged,
  ValueChanged<List<int>?>? onCheckedChanged,
}) => [
  Field.selector<int>(
    _choice,
    items: (_, _) => [1, 2],
    itemAsString: (item) => 'Option $item',
    popupProps: const PopupProps.dialog(),
    suffixProps: _clearSuffix,
    enabled: enabled,
    readOnly: readOnly,
    hidden: hidden,
    onChanged: onChoiceChanged,
  ),
  Field.selectorMulti<int>(
    _checked,
    items: (_, _) async => [1, 2],
    itemAsString: (item) => 'Option $item',
    popupProps: const PopupPropsMultiSelection.dialog(),
    suffixProps: _clearSuffix,
    enabled: enabled,
    readOnly: readOnly,
    hidden: hidden,
    onChanged: onCheckedChanged,
  ),
];

Finder _control(String name) => find.descendant(
  of: find.byKey(ValueKey(name)),
  matching: find.byType(SelectorPlus<int>),
);

Finder _inside(Finder parent, Finder child) =>
    find.descendant(of: parent, matching: child);

Finder _popupOption(int option) => find
    .ancestor(
      of: _inside(find.byType(Dialog), find.text('Option $option')),
      matching: find.byWidgetPredicate(
        (widget) => widget is ListTile || widget is CheckboxListTile,
      ),
    )
    .first;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('selectors reflect initial, patched, and reset values', (
    tester,
  ) async {
    final form = selectionForm(choice: 1, checked: [2]);
    await tester.pumpWidget(
      host(
        FormBuilder(
          child: Builder(
            builder: (context) => Column(
              children: [
                for (final field in _fields().cast<Field>())
                  field.buildField(
                    context,
                    form: form,
                    onChanged: (_) {},
                    formEnabled: true,
                    autovalidateMode: AutovalidateMode.disabled,
                    validator: null,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final state = tester.state<FormBuilderState>(find.byType(FormBuilder));

    void expectSelection(String name, int option) {
      expect(
        _inside(_control(name), find.text('Option $option')),
        findsOneWidget,
      );
    }

    expectSelection('choice', 1);
    expectSelection('checked', 2);
    expect(form.saves, 0);

    state.patchValue({
      'choice': 2,
      'checked': <int>[1],
    });
    await tester.pumpAndSettle();
    expectSelection('choice', 2);
    expectSelection('checked', 1);

    state.reset();
    await tester.pumpAndSettle();
    expectSelection('choice', 1);
    expectSelection('checked', 2);
  });

  testWidgets('single selector commits, clears, and shows validation', (
    tester,
  ) async {
    final form = selectionForm();
    final key = GlobalKey<FormWidgetState>();
    final changes = <int?>[];
    await tester.pumpWidget(
      host(
        TestFormWidget(
          key: key,
          form: form,
          declarations: _fields(onChoiceChanged: changes.add),
        ),
      ),
    );
    expect(key.currentState!.saveAndValidate(), isFalse);
    await tester.pumpAndSettle();
    final control = _control('choice');
    expect(_inside(control, find.text('Choose an option')), findsOneWidget);

    await _tap(tester, _inside(control, find.byType(InputDecorator)));
    await _tap(tester, _popupOption(2));
    expect(form.values['choice'], 2);
    expect(changes, [2]);

    await _tap(tester, _inside(control, find.byIcon(Icons.clear)));
    expect(form.values['choice'], isNull);
    expect(changes, [2, null]);
  });

  testWidgets('multi selector commits only on confirmation and clears to []', (
    tester,
  ) async {
    final form = selectionForm();
    final changes = <List<int>?>[];
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: _fields(onCheckedChanged: changes.add),
        ),
      ),
    );
    final control = _control('checked');
    final dialog = find.byType(Dialog);
    final state = tester.state<FormBuilderState>(find.byType(FormBuilder));
    expect(state.fields['checked']!.value, isNull);

    Future<void> openAndSelect() async {
      await _tap(tester, _inside(control, find.byType(InputDecorator)));
      await _tap(tester, _popupOption(1));
    }

    await openAndSelect();
    Navigator.of(tester.element(dialog)).pop();
    await tester.pumpAndSettle();
    expect(state.fields['checked']!.value, isNull);
    expect(changes, isEmpty);

    await openAndSelect();
    await _tap(tester, _popupOption(2));
    await _tap(tester, _inside(dialog, find.text('OK')));
    expect(form.values['checked'], [1, 2]);

    await _tap(tester, _inside(control, find.byIcon(Icons.clear)));
    expect(form.values['checked'], isEmpty);
    expect(changes, [
      [1, 2],
      <int>[],
    ]);
  });

  testWidgets('disabled and read-only selectors cannot open or clear', (
    tester,
  ) async {
    final form = selectionForm(choice: 1, checked: [2]);
    for (final (fieldEnabled, readOnly, formEnabled) in [
      (false, false, true),
      (true, true, true),
      (true, false, false),
    ]) {
      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            enabled: formEnabled,
            declarations: _fields(enabled: fieldEnabled, readOnly: readOnly),
          ),
        ),
      );
      for (final name in ['choice', 'checked']) {
        final control = _control(name);
        expect(tester.widget<SelectorPlus<int>>(control).enabled, isFalse);
        await tester.tap(
          _inside(control, find.byType(InputDecorator)),
          warnIfMissed: false,
        );
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
      }
      expect(form.saves, 0);
    }
  });

  testWidgets('hidden selectors remain registered and disabled', (
    tester,
  ) async {
    final form = selectionForm();
    await tester.pumpWidget(
      host(TestFormWidget(form: form, declarations: _fields(hidden: true))),
    );
    expect(find.byType(SelectorPlus<int>), findsNothing);
    final selectors = tester.widgetList<SelectorPlus<int>>(
      find.byType(SelectorPlus<int>, skipOffstage: false),
    );
    expect(selectors.map((selector) => selector.enabled), [false, false]);
    final state = tester.state<FormBuilderState>(find.byType(FormBuilder));
    expect(state.fields.keys, containsAll(['choice', 'checked']));
  });
}
