import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_z/form_builder_z.dart';
import 'package:material_ui/material_ui.dart';

import 'form_widget_test.dart' show TestFormWidget, host;
import 'formatted_fields_test.dart' show FormattedForm;

void main() {
  group('LabelProps value semantics', () {
    test('defaults position to auto, spacing to 8, and style to null', () {
      const props = LabelProps(name: 'Email');
      expect(props.name, 'Email');
      expect(props.position, LabelPosition.auto);
      expect(props.spacing, 8);
      expect(props.style, isNull);
    });

    test('supports value equality and rejects negative spacing', () {
      const a = LabelProps(
        name: 'Email',
        position: LabelPosition.outside,
        style: TextStyle(fontSize: 14),
        spacing: 12,
      );
      const b = LabelProps(
        name: 'Email',
        position: LabelPosition.outside,
        style: TextStyle(fontSize: 14),
        spacing: 12,
      );
      const c = LabelProps(name: 'Email', position: LabelPosition.never);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
      expect(
        () => LabelProps(name: 'Bad', spacing: -1),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  testWidgets(
    'auto, always, and never configure InputDecoration floatingLabelBehavior and style',
    (tester) async {
      const customStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
      const autoField = InputEntity<String>.pure(field: 'autoField');
      const alwaysField = InputEntity<String>.pure(field: 'alwaysField');
      const neverField = InputEntity<String>.pure(field: 'neverField');
      final form = FormattedForm([autoField, alwaysField, neverField]);

      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            declarations: [
              Field.text(
                autoField,
                label: const LabelProps(
                  name: 'Auto Label',
                  position: LabelPosition.auto,
                  style: customStyle,
                ),
              ),
              Field.text(
                alwaysField,
                label: const LabelProps(
                  name: 'Always Label',
                  position: LabelPosition.always,
                ),
              ),
              Field.text(
                neverField,
                label: const LabelProps(
                  name: 'Never Label',
                  position: LabelPosition.never,
                ),
              ),
            ],
          ),
        ),
      );

      final autoWidget = tester.widget<FormBuilderTextField>(
        find.byKey(const ValueKey('autoField')),
      );
      final alwaysWidget = tester.widget<FormBuilderTextField>(
        find.byKey(const ValueKey('alwaysField')),
      );
      final neverWidget = tester.widget<FormBuilderTextField>(
        find.byKey(const ValueKey('neverField')),
      );

      expect(autoWidget.decoration.labelText, 'Auto Label');
      expect(
        autoWidget.decoration.floatingLabelBehavior,
        FloatingLabelBehavior.auto,
      );
      expect(autoWidget.decoration.labelStyle, customStyle);

      expect(alwaysWidget.decoration.labelText, 'Always Label');
      expect(
        alwaysWidget.decoration.floatingLabelBehavior,
        FloatingLabelBehavior.always,
      );

      expect(neverWidget.decoration.labelText, 'Never Label');
      expect(
        neverWidget.decoration.floatingLabelBehavior,
        FloatingLabelBehavior.never,
      );
    },
  );

  testWidgets(
    'outside renders a top-aligned Text widget, strips inside labels, and preserves other decoration settings',
    (tester) async {
      const labelStyle = TextStyle(fontSize: 15, fontWeight: FontWeight.bold);
      const username = InputEntity<String>.pure(field: 'username');
      const compact = InputEntity<String>.pure(field: 'compact');
      final form = FormattedForm([username, compact]);

      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            declarations: [
              Field.text(
                username,
                label: const LabelProps(
                  name: 'Username',
                  position: LabelPosition.outside,
                  style: labelStyle,
                  spacing: 12,
                ),
                decoration: const InputDecoration(
                  labelText: 'Ignored inside label',
                  hintText: 'Enter username',
                  helperText: 'Public handle',
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              Field.text(
                compact,
                label: const LabelProps(
                  name: 'Compact',
                  position: LabelPosition.outside,
                  spacing: 0,
                ),
                decoration: const InputDecoration(label: Text('Widget label')),
              ),
            ],
          ),
        ),
      );

      final usernameFieldFinder = find.byKey(const ValueKey('username'));
      final usernameField = tester.widget<FormBuilderTextField>(
        usernameFieldFinder,
      );

      // Inside decoration labels are stripped while other decoration properties survive.
      expect(usernameField.decoration.labelText, isNull);
      expect(usernameField.decoration.label, isNull);
      expect(usernameField.decoration.hintText, 'Enter username');
      expect(usernameField.decoration.helperText, 'Public handle');
      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(find.text('Ignored inside label'), findsNothing);
      expect(find.text('Widget label'), findsNothing);

      // Top Text widget lives above the field with the configured spacing and start alignment.
      final labelFinder = find.text('Username');
      expect(labelFinder, findsOneWidget);
      expect(
        find.descendant(of: usernameFieldFinder, matching: labelFinder),
        findsNothing,
      );
      expect(tester.widget<Text>(labelFinder).style, labelStyle);

      final labelRect = tester.getRect(labelFinder);
      final fieldRect = tester.getRect(usernameFieldFinder);
      expect(labelRect.left, closeTo(fieldRect.left, 0.01));
      expect(fieldRect.top - labelRect.bottom, closeTo(12, 0.01));

      // Zero spacing places the field directly beneath the outside label.
      final compactLabelRect = tester.getRect(find.text('Compact'));
      final compactFieldRect = tester.getRect(
        find.byKey(const ValueKey('compact')),
      );
      expect(compactFieldRect.top - compactLabelRect.bottom, closeTo(0, 0.01));
    },
  );

  testWidgets(
    'switching between auto and outside across rebuilds preserves registered field state and user edits',
    (tester) async {
      const note = InputEntity<String>.pure(field: 'note');
      final form = FormattedForm([note]);
      var position = LabelPosition.auto;

      Widget buildPage() => host(
        TestFormWidget(
          form: form,
          declarations: [
            Field.text(
              note,
              label: LabelProps(name: 'Note', position: position),
            ),
          ],
        ),
      );

      await tester.pumpWidget(buildPage());
      final initialRegistered = FormBuilder.of(
        tester.element(find.byKey(const ValueKey('note'))),
      )!.fields['note'];
      await tester.enterText(find.byKey(const ValueKey('note')), 'Draft value');
      await tester.pump();

      position = LabelPosition.outside;
      await tester.pumpWidget(buildPage());

      final updatedRegistered = FormBuilder.of(
        tester.element(find.byKey(const ValueKey('note'))),
      )!.fields['note'];
      expect(updatedRegistered, same(initialRegistered));
      expect(find.text('Draft value'), findsOneWidget);
      expect(
        tester
            .widget<FormBuilderTextField>(find.byKey(const ValueKey('note')))
            .decoration
            .labelText,
        isNull,
      );
      expect(find.text('Note'), findsOneWidget);
    },
  );

  testWidgets(
    'hidden fields hide outside labels and checkbox/switchBox avoid duplicate titles when outside',
    (tester) async {
      const secret = InputEntity<String>.pure(field: 'secret');
      const terms = BoolInput.pure(field: 'terms');
      const alerts = BoolInput.pure(field: 'alerts');
      final form = FormattedForm([secret, terms, alerts]);

      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            declarations: [
              Field.text(
                secret,
                hidden: true,
                label: const LabelProps(
                  name: 'Hidden Label',
                  position: LabelPosition.outside,
                ),
              ),
              Field.checkbox(
                terms,
                label: const LabelProps(
                  name: 'Terms & Conditions',
                  position: LabelPosition.outside,
                ),
              ),
              Field.switchBox(
                alerts,
                label: const LabelProps(
                  name: 'Push Alerts',
                  position: LabelPosition.outside,
                ),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Hidden Label'), findsNothing);
      expect(find.text('Hidden Label', skipOffstage: false), findsOneWidget);

      // Each outside label renders exactly once above the control, not duplicated inside title.
      expect(find.text('Terms & Conditions'), findsOneWidget);
      expect(find.text('Push Alerts'), findsOneWidget);
    },
  );
}
