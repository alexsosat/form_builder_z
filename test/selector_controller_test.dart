import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_z/form_builder_z.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'form_widget_test.dart' show TestFormWidget, host;
import 'selection_fields_test.dart' show selectionForm;

const _choice = InputEntity<int>.pure(field: 'choice');
const _checked = InputEntity<List<int>>.pure(field: 'checked');

void main() {
  testWidgets('opens only for null and safely dismisses either selector', (
    tester,
  ) async {
    final choice = SelectorFieldController<int, int>();
    final checked = SelectorFieldController<int, List<int>>();
    final form = selectionForm(choice: 1);
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [
            Field.selector<int>(
              _choice,
              controller: choice,
              items: (_, _) => [1],
            ),
            Field.selectorMulti<int>(
              _checked,
              controller: checked,
              items: (_, _) => [1],
              popupProps: const PopupPropsMultiSelection.dialog(),
            ),
          ],
        ),
      ),
    );

    expect(choice.maybeOpen(), isFalse);
    expect(choice.open(), isTrue);
    expect(choice.open(), isFalse);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(choice.close(), isTrue);
    expect(choice.close(), isFalse);
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(form.values['choice'], 1);

    expect(checked.maybeOpen(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(checked.pin(1), isFalse);
    expect(checked.unpin(1), isFalse);
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('1')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(checked.close(), isTrue);
    await tester.pumpAndSettle();
    expect(form.values['checked'], isNull);
    expect(checked.setValue([]), isTrue);
    expect(checked.maybeOpen(), isFalse);
    expect(checked.setValue([1]), isTrue);
    expect(form.values['checked'], [1]);
    expect(checked.setValue(null), isTrue);
    expect(form.values['checked'], isNull);
    expect(choice.setValue(null), isTrue);
    expect(choice.maybeOpen(), isTrue);
    await tester.pumpAndSettle();
    expect(choice.close(), isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('updates values and callbacks and retrieves async items', (
    tester,
  ) async {
    final controller = SelectorFieldController<int, int>();
    final form = selectionForm();
    final changes = <int?>[];
    final failure = StateError('Item source failed');
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [
            Field.selector<int>(
              _choice,
              controller: controller,
              items: (filter, _) async {
                if (filter == 'fail') throw failure;
                return [
                  1,
                  2,
                  12,
                ].where((item) => item.toString().contains(filter)).toList();
              },
              readOnly: true,
              itemAsString: (item) => 'Item $item',
              onChanged: changes.add,
            ),
            Field.selectorMulti<int>(_checked, items: (_, _) => [1]),
          ],
        ),
      ),
    );

    expect(controller.open(), isFalse);
    expect(controller.setValue(2), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Item 2'), findsOneWidget);
    expect(form.values['choice'], 2);
    expect(await controller.retrieveItems(filter: '2'), [2, 12]);
    expect(await controller.retrieveItems(filter: 'none'), isEmpty);
    await expectLater(
      controller.retrieveItems(filter: 'fail'),
      throwsA(same(failure)),
    );
    expect(changes, [2]);
    expect(controller.setValue(null), isTrue);
    await tester.pumpAndSettle();
    expect(form.values['choice'], isNull);
    expect(changes, [2, null]);
  });

  testWidgets('filters disabled items before selecting a sole result', (
    tester,
  ) async {
    final choice = SelectorFieldController<int, int>();
    final checked = SelectorFieldController<int, List<int>>();
    final form = selectionForm(checked: [3]);
    bool disabled(int item) => item == 2;

    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [
            Field.selector<int>(
              _choice,
              controller: choice,
              items: (filter, _) => filter == 'disabled' ? [2] : [1, 2],
              popupProps: PopupProps.dialog(disabledItemFn: disabled),
            ),
            Field.selectorMulti<int>(
              _checked,
              controller: checked,
              items: (_, _) => [1, 2],
              popupProps: PopupPropsMultiSelection.dialog(
                disabledItemFn: disabled,
              ),
            ),
          ],
        ),
      ),
    );

    expect(await choice.retrieveItems(autoSelectIfOneItem: true), [1, 2]);
    expect(await choice.retrieveItems(filterDisabledItems: true), [1]);
    expect(
      await choice.retrieveItems(
        filter: 'disabled',
        autoSelectIfOneItem: true,
        filterDisabledItems: true,
      ),
      isEmpty,
    );
    expect(form.values['choice'], isNull);

    expect(
      await choice.retrieveItems(
        autoSelectIfOneItem: true,
        filterDisabledItems: true,
      ),
      [1],
    );
    expect(
      await checked.retrieveItems(
        autoSelectIfOneItem: true,
        filterDisabledItems: true,
      ),
      [1],
    );
    await tester.pumpAndSettle();
    expect(form.values['choice'], 1);
    expect(form.values['checked'], [1]);
  });

  testWidgets('persists pins and unpins across popup openings', (tester) async {
    final originalPreferences = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() {
      SharedPreferencesAsyncPlatform.instance = originalPreferences;
    });

    final controller = SelectorFieldController<int, int>();
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: selectionForm(),
          declarations: [
            Field.selector<int>(
              _choice,
              controller: controller,
              items: (_, _) => [1, 2],
              popupProps: PopupProps.dialog(
                pinnedItemsProps: PinnedItemsProps(
                  showPinnedItems: true,
                  pinnedItemsTag: 'field-controller-test',
                  pinnedItemsEntityTransformer: int.parse,
                  pinnedItemsStringTransformer: (value) => value.toString(),
                ),
                itemBuilder: (_, item, _, _, pinned) =>
                    Text(pinned ? 'Pinned $item' : 'Item $item'),
              ),
            ),
            Field.selectorMulti<int>(_checked, items: (_, _) => [1]),
          ],
        ),
      ),
    );

    expect(controller.pin(2), isFalse);
    expect(controller.unpin(2), isFalse);
    expect(controller.open(), isTrue);
    await tester.pumpAndSettle();
    expect(controller.pin(2), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Pinned 2'), findsOneWidget);

    expect(controller.close(), isTrue);
    await tester.pumpAndSettle();
    expect(controller.open(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Pinned 2'), findsOneWidget);
    expect(controller.unpin(2), isTrue);
    await tester.pumpAndSettle();

    expect(controller.close(), isTrue);
    await tester.pumpAndSettle();
    expect(controller.open(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Pinned 2'), findsNothing);
    expect(find.text('Item 2'), findsOneWidget);
    expect(controller.close(), isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('detaches replaced and unmounted controllers', (tester) async {
    final first = SelectorFieldController<int, int>();
    final second = SelectorFieldController<int, int>();
    final form = selectionForm();
    Widget view(SelectorFieldController<int, int> controller) => host(
      TestFormWidget(
        form: form,
        declarations: [
          Field.selector<int>(
            _choice,
            controller: controller,
            items: (_, _) => [1],
          ),
          Field.selectorMulti<int>(_checked, items: (_, _) => [1]),
        ],
      ),
    );

    await tester.pumpWidget(view(first));
    expect(await first.retrieveItems(), [1]);
    await tester.pumpWidget(view(second));
    expect(first.open(), isFalse);
    expect(first.setValue(1), isFalse);
    expect(await second.retrieveItems(), [1]);
    await tester.pumpWidget(const SizedBox());
    expect(second.close(), isFalse);
    await expectLater(second.retrieveItems(), throwsStateError);
  });
}
