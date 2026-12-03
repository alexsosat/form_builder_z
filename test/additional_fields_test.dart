import 'package:material_ui/material_ui.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_z/example/nylo_fields_form.dart';
import 'package:form_builder_z/form_builder_z.dart';

import 'form_widget_test.dart' show TestFormWidget, host, enter;

class AdditionalFieldsForm extends FormEntity {
  AdditionalFieldsForm({bool empty = false})
    : currency = InputEntity<double>.pure(
        field: 'currency',
        value: empty ? null : 1234.5,
      ),
      slider = InputEntity<double>.pure(
        field: 'slider',
        value: empty ? null : 0.25,
      ),
      range = InputEntity<RangeValues>.pure(
        field: 'range',
        value: empty ? null : const RangeValues(0.2, 0.8),
      ),
      super(formKey: GlobalKey<FormBuilderState>());

  InputEntity<double> currency;
  InputEntity<String> words = const InputEntity<String>.pure(field: 'words');
  InputEntity<String> sentences = const InputEntity<String>.pure(
    field: 'sentences',
  );
  InputEntity<String> url = const InputEntity<String>.pure(field: 'url');
  InputEntity<String> phone = const InputEntity<String>.pure(field: 'phone');
  InputEntity<String> mask = const InputEntity<String>.pure(field: 'mask');
  InputEntity<String> custom = const InputEntity<String>.pure(field: 'custom');
  InputEntity<int> picker = const InputEntity<int>.pure(field: 'picker');
  InputEntity<int> radio = const InputEntity<int>.pure(field: 'radio');
  InputEntity<List<int>> chips = const InputEntity<List<int>>.pure(
    field: 'chips',
  );
  InputEntity<bool> switchBox = const InputEntity<bool>.pure(field: 'switch');
  InputEntity<double> slider;
  InputEntity<RangeValues> range;
  int saves = 0;
  Map<String, dynamic>? lastSave;

  @override
  List<InputEntity> get inputs => [
    currency,
    words,
    sentences,
    url,
    phone,
    mask,
    custom,
    picker,
    radio,
    chips,
    switchBox,
    slider,
    range,
  ];

  @override
  void save(Map<String, dynamic> values) {
    saves++;
    lastSave = Map.of(values);
    currency = currency.dirty(value: values['currency'] as double?);
    words = words.dirty(value: values['words'] as String?);
    sentences = sentences.dirty(value: values['sentences'] as String?);
    url = url.dirty(value: values['url'] as String?);
    phone = phone.dirty(value: values['phone'] as String?);
    mask = mask.dirty(value: values['mask'] as String?);
    custom = custom.dirty(value: values['custom'] as String?);
    picker = picker.dirty(value: values['picker'] as int?);
    radio = radio.dirty(value: values['radio'] as int?);
    chips = chips.dirty(value: values['chips'] as List<int>?);
    switchBox = switchBox.dirty(value: values['switch'] as bool?);
    slider = slider.dirty(value: values['slider'] as double?);
    range = range.dirty(value: values['range'] as RangeValues?);
  }
}

List<FormBuilderFieldOption<int>> options(String prefix) => [
  FormBuilderFieldOption(value: 1, child: Text('$prefix One')),
  FormBuilderFieldOption(value: 2, child: Text('$prefix Two')),
];

List<Object> declarations(
  AdditionalFieldsForm form, {
  bool hidden = false,
  bool readOnly = false,
  bool dummy = false,
}) => [
  Field.currency(
    form.currency,
    currency: 'USD',
    locale: 'en_US',
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? 50.25 : null,
  ),
  Field.capitalizeWords(
    form.words,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? 'Sample Name' : null,
  ),
  Field.capitalizeSentences(
    form.sentences,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? 'Sample sentence.' : null,
  ),
  Field.url(
    form.url,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? 'https://example.com' : null,
  ),
  Field.phoneNumber(
    form.phone,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? '+1 (212) 555-1234' : null,
  ),
  Field.mask(
    form.mask,
    mask: '###-###',
    match: r'\d',
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? '123456' : null,
  ),
  Field.picker<int>(
    form.picker,
    options: options('Picker'),
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? 2 : null,
  ),
  Field.radio<int>(
    form.radio,
    options: options('Radio'),
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? 2 : null,
  ),
  Field.chips<int>(
    form.chips,
    options: options('Chip'),
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? [1, 2] : null,
  ),
  Field.switchBox(
    form.switchBox,
    label: const LabelProps(name: 'Switch'),
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? true : null,
  ),
  Field.slider(
    form.slider,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? 0.75 : null,
  ),
  Field.rangeSlider(
    form.range,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? const RangeValues(0.3, 0.7) : null,
  ),
  Field.custom<String>(
    form.custom,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummy ? 'Sample' : null,
    builder: (_, state) => TextButton(
      onPressed: state.enabled ? () => state.didChange('Changed') : null,
      child: const Text('Change custom'),
    ),
  ),
];

void main() {
  testWidgets('the complete example mounts and validates its debug samples', (
    tester,
  ) async {
    final form = NyloFieldsForm(formKey: GlobalKey<FormBuilderState>());
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(host(NyloFieldsFormWidget(key: key, form: form)));
    expect(form.formKey!.currentState!.fields.length, 19);
    expect(form.validate(), isTrue);
    expect(form.values['amount'], 150.75);
    expect(form.values['code'], '123456');
    expect(form.values['contactMethods'], ['email']);
    expect(form.values['priority'], 'normal');
    expect(key.currentState!.saveAndValidate(), isTrue);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('all additional factories mount typed registered fields', (
    tester,
  ) async {
    final form = AdditionalFieldsForm();
    await tester.pumpWidget(
      host(TestFormWidget(form: form, declarations: declarations(form))),
    );
    expect(
      form.formKey!.currentState!.fields.keys,
      unorderedEquals(form.values.keys),
    );
    expect(form.saves, 0);
    expect(form.inputs.every((input) => input.isPure), isTrue);
    expect(find.byType(FormBuilderRadioGroup<int>), findsOneWidget);
    expect(find.byType(FormBuilderFilterChips<int>), findsOneWidget);
    expect(find.byType(FormBuilderSwitch), findsOneWidget);
    expect(find.byType(FormBuilderSlider), findsOneWidget);
    expect(find.byType(FormBuilderRangeSlider), findsOneWidget);
    final words = tester.widget<FormBuilderTextField>(
      find.byKey(const ValueKey('words')),
    );
    final sentences = tester.widget<FormBuilderTextField>(
      find.byKey(const ValueKey('sentences')),
    );
    final url = tester.widget<FormBuilderTextField>(
      find.byKey(const ValueKey('url')),
    );
    final phone = tester.widget<FormBuilderTextField>(
      find.byKey(const ValueKey('phone')),
    );
    expect(words.textCapitalization, TextCapitalization.words);
    expect(sentences.textCapitalization, TextCapitalization.sentences);
    expect(url.keyboardType, TextInputType.url);
    expect(phone.keyboardType, TextInputType.phone);
    expect(form.formKey!.currentState!.fields['currency']!.value, '1,234.50');
    expect(tester.takeException(), isNull);
  });

  testWidgets('new fields save complete typed maps through native controls', (
    tester,
  ) async {
    final form = AdditionalFieldsForm();
    await tester.pumpWidget(
      host(TestFormWidget(form: form, declarations: declarations(form))),
    );
    await enter(tester, 'mask', '123456');
    expect(form.values['mask'], '123456');
    expect(form.formKey!.currentState!.fields['mask']!.value, '123-456');
    final radio = find.text('Radio Two');
    await tester.ensureVisible(radio);
    await tester.tap(radio);
    await tester.pump();
    expect(form.values['radio'], 2);
    for (final label in ['Chip One', 'Chip Two', 'Chip One']) {
      final chip = find.text(label);
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pump();
    }
    expect(form.values['chips'], [2]);
    final toggle = find.byType(Switch);
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pump();
    expect(form.values['switch'], isTrue);
    tester.widget<Slider>(find.byType(Slider)).onChanged!(0.75);
    tester.widget<RangeSlider>(find.byType(RangeSlider)).onChanged!(
      const RangeValues(0.3, 0.7),
    );
    await tester.pump();
    expect(form.values['slider'], 0.75);
    expect(form.values['range'], const RangeValues(0.3, 0.7));
    final custom = find.text('Change custom');
    await tester.ensureVisible(custom);
    await tester.tap(custom);
    await tester.pump();
    expect(form.values['custom'], 'Changed');
    expect(form.lastSave!.keys, unorderedEquals(form.values.keys));
    expect(form.values['currency'], 1234.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('picker selects, clears and dismisses without spurious saves', (
    tester,
  ) async {
    final form = AdditionalFieldsForm();
    await tester.pumpWidget(
      host(TestFormWidget(form: form, declarations: declarations(form))),
    );
    final picker = find.descendant(
      of: find.byKey(const ValueKey('picker')),
      matching: find.byType(InkWell),
    );
    Future<void> open() async {
      await tester.ensureVisible(picker);
      await tester.tap(picker);
      await tester.pumpAndSettle();
    }

    await open();
    await tester.tap(find.text('Picker Two'));
    await tester.pumpAndSettle();
    expect(form.values['picker'], 2);
    final saves = form.saves;
    await open();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(form.values['picker'], 2);
    expect(form.saves, saves);
    await open();
    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(form.values['picker'], isNull);
    expect(form.saves, saves + 1);
  });

  testWidgets('dummy values populate every new input with its model type', (
    tester,
  ) async {
    final form = AdditionalFieldsForm(empty: true);
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: declarations(form, dummy: true),
        ),
      ),
    );
    expect(form.saves, 1);
    expect(form.values, {
      'currency': 50.25,
      'words': 'Sample Name',
      'sentences': 'Sample sentence.',
      'url': 'https://example.com',
      'phone': '+1 (212) 555-1234',
      'mask': '123456',
      'custom': 'Sample',
      'picker': 2,
      'radio': 2,
      'chips': [1, 2],
      'switch': true,
      'slider': 0.75,
      'range': const RangeValues(0.3, 0.7),
    });
    expect(form.formKey!.currentState!.fields['mask']!.value, '123-456');
    expect(form.formKey!.currentState!.fields['currency']!.value, '50.25');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'read-only controls are disabled and external updates synchronize',
    (tester) async {
      final form = AdditionalFieldsForm();
      Widget page() => host(
        TestFormWidget(
          form: form,
          declarations: declarations(form, readOnly: true),
        ),
      );
      await tester.pumpWidget(page());
      expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
      expect(
        tester.widget<RangeSlider>(find.byType(RangeSlider)).onChanged,
        isNull,
      );
      expect(tester.widget<Switch>(find.byType(Switch)).onChanged, isNull);
      expect(
        tester
            .widget<FormBuilderRadioGroup<int>>(
              find.byType(FormBuilderRadioGroup<int>),
            )
            .enabled,
        isFalse,
      );
      expect(
        tester
            .widget<FormBuilderFilterChips<int>>(
              find.byType(FormBuilderFilterChips<int>),
            )
            .enabled,
        isFalse,
      );
      final picker = tester.widget<InkWell>(
        find.descendant(
          of: find.byKey(const ValueKey('picker')),
          matching: find.byType(InkWell),
        ),
      );
      expect(picker.onTap, isNull);
      form.save({
        ...form.values,
        'picker': 2,
        'chips': <int>[2],
        'slider': 0.6,
        'range': const RangeValues(0.4, 0.9),
      });
      final saves = form.saves;
      await tester.pumpWidget(page());
      await tester.pump();
      expect(form.saves, saves);
      expect(form.formKey!.currentState!.fields['picker']!.value, 2);
      expect(tester.widget<Slider>(find.byType(Slider)).value, 0.6);
      expect(
        tester.widget<RangeSlider>(find.byType(RangeSlider)).values,
        const RangeValues(0.4, 0.9),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('hidden new controls remain registered and retain their values', (
    tester,
  ) async {
    final form = AdditionalFieldsForm();
    final key = GlobalKey<FormWidgetState>();
    var hidden = false;
    Widget page() => host(
      TestFormWidget(
        key: key,
        form: form,
        declarations: declarations(form, hidden: hidden),
      ),
    );
    await tester.pumpWidget(page());
    await enter(tester, 'mask', '123456');
    final registered = Map.of(form.formKey!.currentState!.fields);
    hidden = true;
    await tester.pumpWidget(page());
    expect(find.byType(Slider), findsNothing);
    expect(find.byType(FormBuilderRadioGroup<int>), findsNothing);
    expect(key.currentState!.saveAndValidate(), isTrue);
    await tester.pump();
    expect(form.values['mask'], '123456');
    for (final entry in registered.entries) {
      expect(form.formKey!.currentState!.fields[entry.key], same(entry.value));
    }
    hidden = false;
    await tester.pumpWidget(page());
    expect(form.formKey!.currentState!.fields['mask']!.value, '123-456');
    expect(tester.takeException(), isNull);
  });

  test('slider and mask declarations reject invalid configuration', () {
    const slider = InputEntity<double>.pure(field: 'slider');
    const range = InputEntity<RangeValues>.pure(field: 'range');
    const mask = InputEntity<String>.pure(field: 'mask');
    expect(() => Field.slider(slider, min: 2, max: 1), throwsArgumentError);
    expect(() => Field.rangeSlider(range, divisions: 0), throwsArgumentError);
    expect(
      () => Field.slider(slider, max: double.infinity),
      throwsArgumentError,
    );
    expect(() => Field.mask(mask, mask: '---'), throwsArgumentError);
  });

  testWidgets(
    'all specialized and selection factories invoke typed onChanged',
    (tester) async {
      final formKey = GlobalKey<FormBuilderState>();
      final form = _AllSpecializedFieldsForm(formKey: formKey);
      final events = <String, List<dynamic>>{};
      void record(String name, dynamic value) {
        expect(form.values[name], value);
        (events[name] ??= []).add(value);
      }

      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            useDummyValues: false,
            declarations: [
              Field.currency(
                form.currency,
                currency: 'USD',
                locale: 'en_US',
                onChanged: (double? v) => record('currency', v),
              ),
              Field.capitalizeWords(
                form.words,
                onChanged: (String? v) => record('words', v),
              ),
              Field.capitalizeSentences(
                form.sentences,
                onChanged: (String? v) => record('sentences', v),
              ),
              Field.url(
                form.url,
                onChanged: (String? v) => record('url', v),
              ),
              Field.phoneNumber(
                form.phone,
                defaultCountryCode: 'US',
                onChanged: (String? v) => record('phone', v),
              ),
              Field.mask(
                form.mask,
                mask: '###-###',
                match: r'\d',
                onChanged: (String? v) => record('mask', v),
              ),
              Field.mask(
                form.maskedRaw,
                mask: '###-###',
                match: r'\d',
                maskReturnValue: true,
                onChanged: (String? v) => record('maskedRaw', v),
              ),
              Field.picker<int>(
                form.picker,
                options: options('Picker'),
                onChanged: (int? v) => record('picker', v),
              ),
              Field.checkboxGroup<int>(
                form.checkboxGroup,
                options: options('Group'),
                onChanged: (List<int>? v) => record('checkboxGroup', v),
              ),
              Field.choiceChips<int>(
                form.choiceChips,
                options: options('ChoiceChip'),
                onChanged: (int? v) => record('choiceChips', v),
              ),
              Field.radio<int>(
                form.radio,
                options: options('Radio'),
                onChanged: (int? v) => record('radio', v),
              ),
              Field.chips<int>(
                form.chips,
                options: options('Chip'),
                onChanged: (List<int>? v) => record('chips', v),
              ),
              Field.switchBox(
                form.switchBox,
                onChanged: (bool? v) => record('switch', v),
              ),
              Field.slider(
                form.slider,
                onChanged: (double? v) => record('slider', v),
              ),
              Field.rangeSlider(
                form.range,
                onChanged: (RangeValues? v) => record('range', v),
              ),
              Field.custom<String>(
                form.custom,
                onChanged: (String? v) => record('custom', v),
                builder: (_, state) => TextButton(
                  onPressed: () => state.didChange('CustomValue'),
                  child: const Text('Apply custom'),
                ),
              ),
            ],
          ),
        ),
      );

      expect(events, isEmpty);
      await enter(tester, 'currency', '42.5');
      await enter(tester, 'words', 'ada lovelace');
      await enter(tester, 'sentences', 'hello world');
      await enter(tester, 'url', 'https://dart.dev');
      await enter(tester, 'phone', '2125551234');
      await enter(tester, 'mask', '123456');
      await enter(tester, 'maskedRaw', '654321');

      final picker = find.descendant(
        of: find.byKey(const ValueKey('picker')),
        matching: find.byType(InkWell),
      );
      await tester.ensureVisible(picker);
      await tester.tap(picker);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Picker Two'));
      await tester.pumpAndSettle();
      // Dismissing picker sheet does not invoke onChanged.
      await tester.tap(picker);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      // Clearing picker passes null.
      await tester.tap(picker);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Clear'));
      await tester.pumpAndSettle();

      formKey.currentState!.fields['checkboxGroup']!.didChange(<int>[1, 2]);
      formKey.currentState!.fields['choiceChips']!.didChange(2);
      formKey.currentState!.fields['choiceChips']!.didChange(null);
      formKey.currentState!.fields['radio']!.didChange(1);
      formKey.currentState!.fields['chips']!.didChange(<int>[2]);
      formKey.currentState!.fields['switch']!.didChange(true);
      formKey.currentState!.fields['slider']!.didChange(0.5);
      formKey.currentState!.fields['range']!.didChange(
        const RangeValues(0.1, 0.9),
      );
      await tester.pump();

      final applyCustom = find.text('Apply custom');
      await tester.ensureVisible(applyCustom);
      await tester.tap(applyCustom);
      await tester.pump();

      expect(events['currency'], [42.5]);
      expect(events['words'], ['ada lovelace']);
      expect(events['sentences'], ['hello world']);
      expect(events['url'], ['https://dart.dev']);
      expect(events['phone'], isNotEmpty);
      expect(events['mask'], ['123456']);
      expect(events['maskedRaw'], ['654-321']);
      expect(events['picker'], [2, null]);
      expect(events['checkboxGroup'], [
        [1, 2],
      ]);
      expect(events['choiceChips'], [2, null]);
      expect(events['radio'], [1]);
      expect(events['chips'], [
        [2],
      ]);
      expect(events['switch'], [true]);
      expect(events['slider'], [0.5]);
      expect(events['range'], [const RangeValues(0.1, 0.9)]);
      expect(events['custom'], ['CustomValue']);
    },
  );
}

class _AllSpecializedFieldsForm extends FormEntity {
  _AllSpecializedFieldsForm({super.formKey});

  InputEntity<double> currency = const InputEntity<double>.pure(
    field: 'currency',
  );
  InputEntity<String> words = const InputEntity<String>.pure(field: 'words');
  InputEntity<String> sentences = const InputEntity<String>.pure(
    field: 'sentences',
  );
  InputEntity<String> url = const InputEntity<String>.pure(field: 'url');
  InputEntity<String> phone = const InputEntity<String>.pure(field: 'phone');
  InputEntity<String> mask = const InputEntity<String>.pure(field: 'mask');
  InputEntity<String> maskedRaw = const InputEntity<String>.pure(
    field: 'maskedRaw',
  );
  InputEntity<String> custom = const InputEntity<String>.pure(field: 'custom');
  InputEntity<int> picker = const InputEntity<int>.pure(field: 'picker');
  InputEntity<List<int>> checkboxGroup = const InputEntity<List<int>>.pure(
    field: 'checkboxGroup',
  );
  InputEntity<int> choiceChips = const InputEntity<int>.pure(
    field: 'choiceChips',
  );
  InputEntity<int> radio = const InputEntity<int>.pure(field: 'radio');
  InputEntity<List<int>> chips = const InputEntity<List<int>>.pure(
    field: 'chips',
  );
  InputEntity<bool> switchBox = const InputEntity<bool>.pure(field: 'switch');
  InputEntity<double> slider = const InputEntity<double>.pure(
    field: 'slider',
    value: 0.25,
  );
  InputEntity<RangeValues> range = const InputEntity<RangeValues>.pure(
    field: 'range',
    value: RangeValues(0.2, 0.8),
  );

  @override
  List<InputEntity> get inputs => [
    currency,
    words,
    sentences,
    url,
    phone,
    mask,
    maskedRaw,
    custom,
    picker,
    checkboxGroup,
    choiceChips,
    radio,
    chips,
    switchBox,
    slider,
    range,
  ];

  @override
  void save(Map<String, dynamic> values) {
    currency = currency.dirty(value: values['currency'] as double?);
    words = words.dirty(value: values['words'] as String?);
    sentences = sentences.dirty(value: values['sentences'] as String?);
    url = url.dirty(value: values['url'] as String?);
    phone = phone.dirty(value: values['phone'] as String?);
    mask = mask.dirty(value: values['mask'] as String?);
    maskedRaw = maskedRaw.dirty(value: values['maskedRaw'] as String?);
    custom = custom.dirty(value: values['custom'] as String?);
    picker = picker.dirty(value: values['picker'] as int?);
    checkboxGroup = checkboxGroup.dirty(
      value: values['checkboxGroup'] as List<int>?,
    );
    choiceChips = choiceChips.dirty(value: values['choiceChips'] as int?);
    radio = radio.dirty(value: values['radio'] as int?);
    chips = chips.dirty(value: values['chips'] as List<int>?);
    switchBox = switchBox.dirty(value: values['switch'] as bool?);
    slider = slider.dirty(value: values['slider'] as double?);
    range = range.dirty(value: values['range'] as RangeValues?);
  }
}
