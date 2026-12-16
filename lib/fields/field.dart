import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_simple_calculator/flutter_simple_calculator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:multiple_result/multiple_result.dart';
import 'package:selector_plus/selector_plus.dart' as selector_plus;

import '../formatters/form_input_formatters.dart';
import '../models/form_entity.dart';
import '../models/input_entity.dart';
import '../src/field_navigation.dart';
import '../src/file_byte_length.dart';
import '../validators/src/file/picked_file_size_validators.dart';
import 'label_props.dart';

export 'label_props.dart';

part 'file_fields.dart';
part 'formatted_fields.dart';
part 'image_fields.dart';
part 'selection_fields.dart';

/// Presentation for an existing input. Values and validators belong to the form.
sealed class Field<T> {
  const Field._({
    this.label,
    this.decoration = const InputDecoration(),
    this.errorText,
    this.enabled = true,
    this.hidden = false,
    this.readOnly = false,
    this.dummyValue,
    this.onChanged,
  });

  /// Text presentation. Validation is supplied by the existing model input.
  static Field<String> text(
    InputEntity<String?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    String? dummyValue,
    ValueChanged<String?>? onChanged,
    int? maxLines = 1,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    List<TextInputFormatter> inputFormatters = const [],
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) => _TextField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    maxLines: maxLines,
    keyboardType: keyboardType,
    inputFormatters: List.unmodifiable(inputFormatters),
    textCapitalization: textCapitalization,
    textInputAction: textInputAction,
  );

  static Field<String> email(
    InputEntity<String?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    String? dummyValue,
    ValueChanged<String?>? onChanged,
    TextInputAction? textInputAction,
    List<TextInputFormatter> inputFormatters = const [],
  }) => _TextField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    keyboardType: TextInputType.emailAddress,
    inputFormatters: List.unmodifiable(inputFormatters),
    textInputAction: textInputAction,
  );

  /// Set viewable to add a show/hide button that replaces decoration.suffixIcon.
  static Field<String> password(
    InputEntity<String?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    bool viewable = false,
    String? dummyValue,
    ValueChanged<String?>? onChanged,
    TextInputAction? textInputAction,
    List<TextInputFormatter> inputFormatters = const [],
  }) => _TextField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    obscureText: true,
    viewable: viewable,
    inputFormatters: List.unmodifiable(inputFormatters),
    textInputAction: textInputAction,
  );

  static Field<String> textArea(
    InputEntity<String?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    String? dummyValue,
    ValueChanged<String?>? onChanged,
    int? maxLines = 4,
    List<TextInputFormatter> inputFormatters = const [],
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) => _TextField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    maxLines: maxLines,
    inputFormatters: List.unmodifiable(inputFormatters),
    textCapitalization: textCapitalization,
    keyboardType: TextInputType.multiline,
  );

  static Field<double> number(
    InputEntity<double?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    double? dummyValue,
    ValueChanged<double?>? onChanged,
    String parseErrorText = 'Enter a valid number',
    List<TextInputFormatter> inputFormatters = const [],
    TextInputType keyboardType = const TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    ),
  }) => _NumberField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    parseErrorText: parseErrorText,
    inputFormatters: List.unmodifiable(inputFormatters),
    keyboardType: keyboardType,
  );

  /// Builds a checkbox tile with an optional subtitle below its title.
  static Field<bool> checkbox(
    InputEntity<bool?> entity, {
    LabelProps? label,
    Widget? title,
    Widget? subtitle,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    bool? dummyValue,
    ValueChanged<bool?>? onChanged,
  }) => _CheckboxField(
    entity: entity,
    label: label,
    title: _toggleTitle(title, label, entity.field),
    subtitle: subtitle,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
  );

  static Field<DateTime> date(
    InputEntity<DateTime?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    DateTime? dummyValue,
    ValueChanged<DateTime?>? onChanged,
    DateTime? firstDate,
    DateTime? lastDate,
  }) => _DateTimeField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    inputType: InputType.date,
    firstDate: firstDate,
    lastDate: lastDate,
  );

  static Field<DateTime> datetime(
    InputEntity<DateTime?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    DateTime? dummyValue,
    ValueChanged<DateTime?>? onChanged,
    DateTime? firstDate,
    DateTime? lastDate,
  }) => _DateTimeField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    firstDate: firstDate,
    lastDate: lastDate,
  );

  static Field<DateTimeRange> dateRange(
    InputEntity<DateTimeRange?> entity, {
    required DateTime firstDate,
    required DateTime lastDate,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    DateTimeRange? dummyValue,
    ValueChanged<DateTimeRange?>? onChanged,
  }) => _DateRangeField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    firstDate: firstDate,
    lastDate: lastDate,
  );

  static Field<V> dropdown<V>(
    InputEntity<V?> entity, {
    required List<DropdownMenuItem<V>> items,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    V? dummyValue,
    ValueChanged<V?>? onChanged,
  }) => _DropdownField<V>(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    items: List.unmodifiable(items),
  );

  /// The control must call state.didChange(value) and respect state.enabled.
  static Field<V> builder<V>(
    InputEntity<V?> entity, {
    required Widget Function(
      BuildContext context,
      FormBuilderFieldState<FormBuilderField<V>, V> state,
    )
    builder,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    V? dummyValue,
    ValueChanged<V?>? onChanged,
  }) => _CustomField<V>(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    builder: builder,
  );

  static Field<String> capitalizeWords(
    InputEntity<String?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    String? dummyValue,
    ValueChanged<String?>? onChanged,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
  }) => _TextField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    keyboardType: TextInputType.text,
    textCapitalization: TextCapitalization.words,
    textInputAction: textInputAction,
    inputFormatters: List.unmodifiable(
      inputFormatters ?? const <TextInputFormatter>[],
    ),
  );

  static Field<String> capitalizeSentences(
    InputEntity<String?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    String? dummyValue,
    ValueChanged<String?>? onChanged,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
  }) => _TextField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    keyboardType: TextInputType.text,
    textCapitalization: TextCapitalization.sentences,
    textInputAction: textInputAction,
    inputFormatters: List.unmodifiable(
      inputFormatters ?? const <TextInputFormatter>[],
    ),
  );

  static Field<String> url(
    InputEntity<String?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    String? dummyValue,
    ValueChanged<String?>? onChanged,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
  }) => _TextField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    keyboardType: TextInputType.url,
    textCapitalization: TextCapitalization.none,
    textInputAction: textInputAction,
    inputFormatters: List.unmodifiable(
      inputFormatters ?? [FormInputFormatters.url()],
    ),
  );

  static Field<String> phoneNumber(
    InputEntity<String?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    String? dummyValue,
    ValueChanged<String?>? onChanged,
    String? defaultCountryCode,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
  }) => _TextField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    keyboardType: TextInputType.phone,
    textCapitalization: TextCapitalization.none,
    textInputAction: textInputAction,
    inputFormatters: List.unmodifiable(
      inputFormatters ??
          [
            FormInputFormatters.phoneNumber(
              defaultCountryCode: defaultCountryCode,
            ),
          ],
    ),
  );

  /// A formatted currency control backed by a double amount.
  /// With showCalculator, edits stay in a calculator sheet until Done is pressed.
  static Field<double> currency(
    InputEntity<double?> entity, {
    required String currency,
    String? locale,
    int? decimalDigits,
    bool showCalculator = false,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    double? dummyValue,
    ValueChanged<double?>? onChanged,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final formatter = FormInputFormatters.currency(
      currency: currency,
      locale: locale,
      decimalDigits: decimalDigits,
    );
    return _CurrencyField(
      entity: entity,
      label: label,
      decoration: decoration,
      errorText: errorText,
      enabled: enabled,
      hidden: hidden,
      readOnly: readOnly,
      dummyValue: dummyValue,
      onChanged: onChanged,
      formatter: formatter,
      showCalculator: showCalculator,
      locale: locale,
      inputFormatters: inputFormatters,
    );
  }

  /// Stores raw mask characters unless maskReturnValue is true.
  static Field<String> mask(
    InputEntity<String?> entity, {
    required String mask,
    String match = r'[\w\d]',
    bool maskReturnValue = false,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    String? dummyValue,
    ValueChanged<String?>? onChanged,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    List<TextInputFormatter>? inputFormatters,
  }) => _MaskField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    mask: mask,
    match: match,
    maskReturnValue: maskReturnValue,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    inputFormatters: inputFormatters,
  );

  static Field<V> picker<V>(
    InputEntity<V?> entity, {
    required List<FormBuilderFieldOption<V>> options,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    V? dummyValue,
    ValueChanged<V?>? onChanged,
    bool clearable = true,
  }) => _PickerField<V>(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    options: List.unmodifiable(options),
    clearable: clearable,
  );

  /// Single selection using a searchable SelectorPlus popup.
  static Field<V> selector<V>(
    InputEntity<V?> entity, {
    required selector_plus.SelectorPlusOnFind<V> items,
    SelectorFieldController<V, V>? controller,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    V? dummyValue,
    ValueChanged<V?>? onChanged,
    selector_plus.PopupProps<V> popupProps =
        const selector_plus.PopupProps.modalBottomSheet(),
    selector_plus.SelectorPlusItemAsString<V>? itemAsString,
    selector_plus.SelectorPlusCompareFn<V>? compareFn,
    selector_plus.SelectorPlusFilterFn<V>? filterFn,
    selector_plus.ItemsLoadMode itemsLoadMode =
        selector_plus.ItemsLoadMode.onOpen,
    selector_plus.DropdownSuffixProps suffixProps =
        const selector_plus.DropdownSuffixProps(),
  }) => _SelectorField<V, V>(
    entity: entity,
    controller: controller,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    selectedItems: (value) => [if (value != null) value],
    selectorBuilder: (key, value, enabled, decoration, onChanged) =>
        selector_plus.SelectorPlus<V>(
          key: key,
          selectedItem: value,
          enabled: enabled,
          items: items,
          popupProps: popupProps,
          itemAsString: itemAsString,
          compareFn: compareFn ?? (first, second) => first == second,
          filterFn: filterFn,
          itemsLoadMode: itemsLoadMode,
          suffixProps: suffixProps,
          decoratorProps: selector_plus.DropDownDecoratorProps(
            decoration: decoration,
          ),
          onChanged: onChanged,
        ),
  );

  /// Multiple selection using a searchable SelectorPlus popup.
  static Field<List<V>> selectorMulti<V>(
    InputEntity<List<V>?> entity, {
    required selector_plus.SelectorPlusOnFind<V> items,
    SelectorFieldController<V, List<V>>? controller,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    List<V>? dummyValue,
    ValueChanged<List<V>?>? onChanged,
    selector_plus.PopupPropsMultiSelection<V> popupProps =
        const selector_plus.PopupPropsMultiSelection.modalBottomSheet(),
    selector_plus.SelectorPlusItemAsString<V>? itemAsString,
    selector_plus.SelectorPlusCompareFn<V>? compareFn,
    selector_plus.SelectorPlusFilterFn<V>? filterFn,
    selector_plus.ItemsLoadMode itemsLoadMode =
        selector_plus.ItemsLoadMode.onOpen,
    selector_plus.DropdownSuffixProps suffixProps =
        const selector_plus.DropdownSuffixProps(),
  }) => _SelectorField<List<V>, V>(
    entity: entity,
    controller: controller,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    selectedItems: (value) => value ?? <V>[],
    selectorBuilder: (key, value, enabled, decoration, onChanged) =>
        selector_plus.SelectorPlus<V>.multiSelection(
          key: key,
          selectedItems: value ?? <V>[],
          enabled: enabled,
          items: items,
          popupProps: popupProps,
          itemAsString: itemAsString,
          compareFn: compareFn ?? (first, second) => first == second,
          filterFn: filterFn,
          itemsLoadMode: itemsLoadMode,
          suffixProps: suffixProps,
          decoratorProps: selector_plus.DropDownDecoratorProps(
            decoration: decoration,
          ),
          onChanged: onChanged,
        ),
  );

  /// Single selection using a searchable SelectorPlus popup.
  static Field<V> cleanSelector<V, T extends Object>(
    InputEntity<V?> entity, {
    required FutureOr<Result<List<V>, T>> useCase,
    SelectorFieldController<V, V>? controller,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    V? dummyValue,
    ValueChanged<V?>? onChanged,
    selector_plus.PopupProps<V> popupProps =
        const selector_plus.PopupProps.modalBottomSheet(),
    selector_plus.SelectorPlusItemAsString<V>? itemAsString,
    selector_plus.SelectorPlusCompareFn<V>? compareFn,
    selector_plus.SelectorPlusFilterFn<V>? filterFn,
    selector_plus.ItemsLoadMode itemsLoadMode =
        selector_plus.ItemsLoadMode.onOpen,
    selector_plus.DropdownSuffixProps suffixProps =
        const selector_plus.DropdownSuffixProps(),
  }) => _SelectorField<V, V>(
    entity: entity,
    controller: controller,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    selectedItems: (value) => [if (value != null) value],
    selectorBuilder: (key, value, enabled, decoration, onChanged) =>
        selector_plus.SelectorPlus<V>(
          key: key,
          selectedItem: value,
          enabled: enabled,
          items: (filter, loadProps) async {
            final response = await useCase;

            return response.when((data) => data, (error) => throw error);
          },
          popupProps: popupProps,
          itemAsString: itemAsString,
          compareFn: compareFn ?? (first, second) => first == second,
          filterFn: filterFn,
          itemsLoadMode: itemsLoadMode,
          suffixProps: suffixProps,
          decoratorProps: selector_plus.DropDownDecoratorProps(
            decoration: decoration,
          ),
          onChanged: onChanged,
        ),
  );

  /// Multiple selection using a searchable SelectorPlus popup.
  static Field<List<V>> cleanSelectorMulti<V, T extends Object>(
    InputEntity<List<V>?> entity, {
    required FutureOr<Result<List<V>, T>> useCase,
    SelectorFieldController<V, List<V>>? controller,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    List<V>? dummyValue,
    ValueChanged<List<V>?>? onChanged,
    selector_plus.PopupPropsMultiSelection<V> popupProps =
        const selector_plus.PopupPropsMultiSelection.modalBottomSheet(),
    selector_plus.SelectorPlusItemAsString<V>? itemAsString,
    selector_plus.SelectorPlusCompareFn<V>? compareFn,
    selector_plus.SelectorPlusFilterFn<V>? filterFn,
    selector_plus.ItemsLoadMode itemsLoadMode =
        selector_plus.ItemsLoadMode.onOpen,
    selector_plus.DropdownSuffixProps suffixProps =
        const selector_plus.DropdownSuffixProps(),
  }) => _SelectorField<List<V>, V>(
    entity: entity,
    controller: controller,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    selectedItems: (value) => value ?? <V>[],
    selectorBuilder: (key, value, enabled, decoration, onChanged) =>
        selector_plus.SelectorPlus<V>.multiSelection(
          key: key,
          selectedItems: value ?? <V>[],
          enabled: enabled,
          items: (filter, loadProps) async {
            final response = await useCase;

            return response.when((data) => data, (error) => throw error);
          },
          popupProps: popupProps,
          itemAsString: itemAsString,
          compareFn: compareFn ?? (first, second) => first == second,
          filterFn: filterFn,
          itemsLoadMode: itemsLoadMode,
          suffixProps: suffixProps,
          decoratorProps: selector_plus.DropDownDecoratorProps(
            decoration: decoration,
          ),
          onChanged: onChanged,
        ),
  );

  /// Multiple selection using a native checkbox group.
  static Field<List<V>> checkboxGroup<V>(
    InputEntity<List<V>?> entity, {
    required List<FormBuilderFieldOption<V>> options,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    List<V>? dummyValue,
    ValueChanged<List<V>?>? onChanged,
    OptionsOrientation orientation = OptionsOrientation.wrap,
    double spacing = 8,
    double runSpacing = 8,
  }) => _CheckboxGroupField<V>(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    options: List.unmodifiable(options),
    orientation: orientation,
    spacing: spacing,
    runSpacing: runSpacing,
  );

  /// Single selection using choice chips; deselecting saves null.
  static Field<V> choiceChips<V>(
    InputEntity<V?> entity, {
    required List<FormBuilderFieldOption<V>> options,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    V? dummyValue,
    ValueChanged<V?>? onChanged,
    double spacing = 8,
    double runSpacing = 8,
  }) => _ChoiceChipsField<V>(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    options: List.unmodifiable(options),
    spacing: spacing,
    runSpacing: runSpacing,
  );

  static Field<V> radio<V>(
    InputEntity<V?> entity, {
    required List<FormBuilderFieldOption<V>> options,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    V? dummyValue,
    ValueChanged<V?>? onChanged,
    OptionsOrientation orientation = OptionsOrientation.wrap,
  }) => _RadioField<V>(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    options: List.unmodifiable(options),
    orientation: orientation,
  );

  /// Multiple selection, matching Nylo's chips field.
  static Field<List<V>> chips<V>(
    InputEntity<List<V>?> entity, {
    required List<FormBuilderFieldOption<V>> options,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    List<V>? dummyValue,
    ValueChanged<List<V>?>? onChanged,
    double spacing = 8,
    double runSpacing = 8,
  }) => _ChipsField<V>(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    options: List.unmodifiable(options),
    spacing: spacing,
    runSpacing: runSpacing,
  );

  static Field<bool> switchBox(
    InputEntity<bool?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    bool? dummyValue,
    ValueChanged<bool?>? onChanged,
    Widget? title,
  }) => _SwitchField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    title: _toggleTitle(title, label, entity.field),
  );

  static Field<double> slider(
    InputEntity<double?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    double? dummyValue,
    ValueChanged<double?>? onChanged,
    double min = 0,
    double max = 1,
    int? divisions,
  }) => _SliderField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    min: min,
    max: max,
    divisions: divisions,
  );

  static Field<RangeValues> rangeSlider(
    InputEntity<RangeValues?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    RangeValues? dummyValue,
    ValueChanged<RangeValues?>? onChanged,
    double min = 0,
    double max = 1,
    int? divisions,
  }) => _RangeSliderField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    min: min,
    max: max,
    divisions: divisions,
  );

  /// Opens the native picker to select or replace one file.
  /// When supplied, [maxSize] limits each file's size in bytes.
  static Field<PlatformFile> file(
    InputEntity<PlatformFile?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    PlatformFile? dummyValue,
    ValueChanged<PlatformFile?>? onChanged,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    bool clearable = true,
    int? maxSize,
    String? maxSizeErrorText,
  }) => _FileField<PlatformFile>(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    type: type,
    allowedExtensions: allowedExtensions,
    clearable: clearable,
    maxSize: maxSize,
    maxSizeErrorText: maxSizeErrorText,
    multiple: false,
    asFiles: (value) => [if (value != null) value],
    asValue: (files) => files.firstOrNull,
  );

  /// Opens the native picker to select and append files.
  /// When supplied, [maxSize] limits each file's size in bytes.
  static Field<List<PlatformFile>> files(
    InputEntity<List<PlatformFile>?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    List<PlatformFile>? dummyValue,
    ValueChanged<List<PlatformFile>?>? onChanged,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    bool clearable = true,
    int? maxSize,
    String? maxSizeErrorText,
    int? maxFiles,
  }) => _FileField<List<PlatformFile>>(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    type: type,
    allowedExtensions: allowedExtensions,
    clearable: clearable,
    maxSize: maxSize,
    maxSizeErrorText: maxSizeErrorText,
    multiple: true,
    maxFiles: maxFiles,
    asFiles: (value) => value ?? const [],
    asValue: List<PlatformFile>.unmodifiable,
  );

  /// Single image picker backed by [XFile].
  /// When [source] is null, tapping opens a Camera / Gallery bottom sheet.
  /// Set [maxSize] in bytes to reject images exceeding that file size.
  static Field<XFile> image(
    InputEntity<XFile?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    XFile? dummyValue,
    ValueChanged<XFile?>? onChanged,
    ImageSource? source,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? maxSize,
    String? maxSizeErrorText,
    bool requestFullMetadata = true,
    bool clearable = true,
    double previewHeight = 160,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    ImagePicker? picker,
  }) => _ImageField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    source: source,
    preferredCameraDevice: preferredCameraDevice,
    maxWidth: maxWidth,
    maxHeight: maxHeight,
    imageQuality: imageQuality,
    maxSize: maxSize,
    maxSizeErrorText: maxSizeErrorText,
    requestFullMetadata: requestFullMetadata,
    clearable: clearable,
    previewHeight: previewHeight,
    fit: fit,
    placeholder: placeholder,
    picker: picker,
  );

  /// Multiple image picker backed by `List<XFile>`.
  /// When [source] is null, tapping Add opens a Camera / Gallery bottom sheet.
  /// Set [maxSize] in bytes to reject any image exceeding that file size.
  static Field<List<XFile>> images(
    InputEntity<List<XFile>?> entity, {
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    List<XFile>? dummyValue,
    ValueChanged<List<XFile>?>? onChanged,
    ImageSource? source,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? maxImages,
    int? maxSize,
    String? maxSizeErrorText,
    bool requestFullMetadata = true,
    bool clearable = true,
    double previewHeight = 120,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    ImagePicker? picker,
  }) => _ImagesField(
    entity: entity,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
    source: source,
    preferredCameraDevice: preferredCameraDevice,
    maxWidth: maxWidth,
    maxHeight: maxHeight,
    imageQuality: imageQuality,
    maxImages: maxImages,
    maxSize: maxSize,
    maxSizeErrorText: maxSizeErrorText,
    requestFullMetadata: requestFullMetadata,
    clearable: clearable,
    previewHeight: previewHeight,
    fit: fit,
    placeholder: placeholder,
    picker: picker,
  );

  /// Alias for builder: a custom control receives its registered field state.
  static Field<V> custom<V>(
    InputEntity<V?> entity, {
    required Widget Function(
      BuildContext context,
      FormBuilderFieldState<FormBuilderField<V>, V> state,
    )
    builder,
    LabelProps? label,
    InputDecoration decoration = const InputDecoration(),
    String? errorText,
    bool enabled = true,
    bool hidden = false,
    bool readOnly = false,
    V? dummyValue,
    ValueChanged<V?>? onChanged,
  }) => Field.builder<V>(
    entity,
    builder: builder,
    label: label,
    decoration: decoration,
    errorText: errorText,
    enabled: enabled,
    hidden: hidden,
    readOnly: readOnly,
    dummyValue: dummyValue,
    onChanged: onChanged,
  );

  /// Embed content without adding a model input or a submitted value.
  static Field<Never> widget({
    required Widget child,
    bool hidden = false,
    bool readOnly = false,
  }) => _WidgetField(child, hidden: hidden, readOnly: readOnly);

  /// Bound model input definition, or null for [Field.widget].
  InputEntity<T?>? get entity;

  /// Resolved field key (`entity.field`), or empty for [Field.widget].
  String get name => entity?.field ?? '';
  final LabelProps? label;

  /// Ordinary content has no input, saved value, or validator.
  bool get isInput => true;

  /// Resolved label text for dialogs, sheets, and fallbacks.
  String get effectiveLabelText => label?.name ?? decoration.labelText ?? name;

  InputDecoration get effectiveDecoration {
    final labelProps = label;
    if (labelProps == null) {
      if (decoration.label != null) return decoration;
      return decoration.copyWith(labelText: decoration.labelText ?? name);
    }
    final base = _withoutDecorationLabel(decoration);
    if (labelProps.position == LabelPosition.outside) {
      return base;
    }
    final behavior = switch (labelProps.position) {
      LabelPosition.auto => FloatingLabelBehavior.auto,
      LabelPosition.always => FloatingLabelBehavior.always,
      LabelPosition.never => FloatingLabelBehavior.never,
      LabelPosition.outside => null,
    };
    return base.copyWith(
      label: labelProps.isRequired
          ? _requiredLabelText(
              labelProps.name,
              textDirection: base.labelTextDirection,
              overflow: TextOverflow.ellipsis,
            )
          : null,
      labelText: labelProps.isRequired ? null : labelProps.name,
      labelStyle: labelProps.style ?? base.labelStyle,
      floatingLabelBehavior: behavior,
    );
  }

  final InputDecoration decoration;

  /// Message displayed below the control independently of validation.
  final String? errorText;
  final bool enabled;

  /// Keeps state and values while excluding this field from layout and validation.
  final bool hidden;

  /// Prevents user edits while retaining values and validation.
  final bool readOnly;

  /// Debug-only autofill for pure, empty inputs. Null means no dummy value.
  /// Used once per form instance when FormWidget.useDummyValues is enabled.
  final T? dummyValue;

  /// Invoked after user edits save the updated value into the form.
  final ValueChanged<T?>? onChanged;

  /// Invokes [onChanged] with the current model value for [form].
  void notifyChanged(FormEntity form) => onChanged?.call(inputFor(form).value);

  /// Text controls use native read-only behavior to allow selection and copying.
  bool get supportsReadOnlySelection => false;

  /// Resolves the current input, including replacements made by `form.save()`.
  InputEntity<T?> inputFor(FormEntity form) {
    final matches = form.inputs.where((input) => input.field == name).toList();
    if (matches.length != 1) {
      throw ArgumentError('Field "$name" must match exactly one form input.');
    }
    final input = matches.single;
    if (input is! InputEntity<T?>) {
      throw ArgumentError(
        'Field "$name" requires an InputEntity<$T?>, '
        'but received ${input.runtimeType}.',
      );
    }
    return input;
  }

  /// Converts widget values to model values.
  T? decode(Object? value) => value as T?;

  /// Checks conversion and current model validators against a widget draft.
  String? validateValue(FormEntity form, Object? value) {
    if (hidden) return null;
    try {
      return inputFor(form).validator(decode(value));
    } on FormatException catch (error) {
      return error.message;
    }
  }

  /// Converts model values to widget values.
  Object? encode(Object? value) => value;

  /// Used by the generated form; applications usually only declare definitions.
  Widget buildField(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
    VoidCallback? onSubmitted,
    TextInputAction? defaultTextInputAction,
  }) {
    Widget buildControl(BuildContext context) => _buildControl(
      context,
      form: form,
      onChanged: onChanged,
      formEnabled: formEnabled,
      autovalidateMode: autovalidateMode,
      validator: validator,
    );
    final control = onSubmitted == null
        ? buildControl(context)
        : _FieldSubmission(
            onSubmitted: onSubmitted,
            defaultAction: defaultTextInputAction,
            child: Builder(builder: buildControl),
          );
    if (!isInput) return control;
    final labelProps = label;
    final hasOutsideLabel = labelProps?.position == LabelPosition.outside;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasOutsideLabel) ...[
          _labelText(labelProps!),
          if (labelProps.spacing > 0) SizedBox(height: labelProps.spacing),
        ],
        control,
        if (errorText case final message?)
          Builder(
            builder: (context) {
              final theme = Theme.of(context);
              final supportingDecoration = decoration.applyDefaults(
                InputDecorationTheme.of(context),
              );
              return Semantics(
                liveRegion: true,
                child: Text(
                  message,
                  style: (theme.textTheme.bodySmall ?? const TextStyle())
                      .copyWith(color: theme.colorScheme.error)
                      .merge(supportingDecoration.errorStyle),
                  maxLines: supportingDecoration.errorMaxLines,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  });
}

class _FieldSubmission extends InheritedWidget {
  const _FieldSubmission({
    required this.onSubmitted,
    required this.defaultAction,
    required super.child,
  });

  final VoidCallback onSubmitted;
  final TextInputAction? defaultAction;

  static _FieldSubmission? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FieldSubmission>();

  @override
  bool updateShouldNotify(_FieldSubmission oldWidget) =>
      onSubmitted != oldWidget.onSubmitted ||
      defaultAction != oldWidget.defaultAction;
}

sealed class _InputField<T> extends Field<T> {
  const _InputField({
    required this.entity,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
  }) : super._();

  @override
  final InputEntity<T?> entity;
}

class _TextField extends _InputField<String> {
  const _TextField({
    required super.entity,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
    this.obscureText = false,
    this.viewable = false,
    this.inputFormatters = const [],
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
  }) : assert(!obscureText || maxLines == 1);

  final bool obscureText;
  final bool viewable;
  final List<TextInputFormatter> inputFormatters;
  final TextCapitalization textCapitalization;
  final int? maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  @override
  bool get supportsReadOnlySelection => true;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => _TextFieldControl(
    field: this,
    form: form,
    onChanged: onChanged,
    enabled: formEnabled && enabled,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    validator: validator,
  );
}

/// Keeps the registered text control stable as password visibility changes.
class _TextFieldControl extends StatefulWidget {
  const _TextFieldControl({
    required this.field,
    required this.form,
    required this.onChanged,
    required this.enabled,
    required this.autovalidateMode,
    this.validator,
  });

  final _TextField field;
  final FormEntity form;
  final ValueChanged<Object?> onChanged;
  final bool enabled;
  final AutovalidateMode autovalidateMode;
  final String? Function(Object?)? validator;

  @override
  State<_TextFieldControl> createState() => _TextFieldControlState();
}

class _TextFieldControlState extends State<_TextFieldControl> {
  bool _revealed = false;

  @override
  void didUpdateWidget(covariant _TextFieldControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.field.obscureText || !widget.field.viewable) _revealed = false;
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    final submission = _FieldSubmission.maybeOf(context);
    final viewable = field.obscureText && field.viewable;
    final decoration = viewable
        ? field.effectiveDecoration.copyWith(
            suffixIcon: IconButton(
              tooltip: _revealed ? 'Hide password' : 'Show password',
              onPressed: widget.enabled
                  ? () => setState(() => _revealed = !_revealed)
                  : null,
              icon: Icon(_revealed ? Icons.visibility_off : Icons.visibility),
            ),
          )
        : field.effectiveDecoration;
    return FormBuilderTextField(
      key: ValueKey(field.entity.field),
      name: field.entity.field,
      initialValue: field.encode(field.inputFor(widget.form).value) as String?,
      validator:
          widget.validator ??
          (value) => field.validateValue(widget.form, value),
      onChanged: widget.onChanged,
      valueTransformer: field.decode,
      decoration: decoration,
      enabled: widget.enabled,
      readOnly: field.readOnly,
      autovalidateMode: widget.autovalidateMode,
      obscureText: field.obscureText && !_revealed,
      maxLines: field.maxLines,
      keyboardType: field.keyboardType,
      inputFormatters: field.inputFormatters,
      textCapitalization: field.textCapitalization,
      textInputAction:
          field.textInputAction ??
          (field.maxLines == 1 ? submission?.defaultAction : null),
      onEditingComplete: field.readOnly ? null : submission?.onSubmitted,
    );
  }
}

/// A double-valued input rendered as text, retaining malformed drafts locally.
class _NumberField extends _InputField<double> {
  const _NumberField({
    required super.entity,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
    this.parseErrorText = 'Enter a valid number',
    this.inputFormatters = const [],
    this.keyboardType = const TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    ),
  });

  final String parseErrorText;
  final List<TextInputFormatter> inputFormatters;
  final TextInputType keyboardType;

  @override
  double? decode(Object? value) {
    final text = (value as String?)?.trim();
    if (text == null || text.isEmpty) return null;
    final number = double.tryParse(text);
    if (number == null) throw FormatException(parseErrorText);
    return number;
  }

  @override
  String? encode(Object? value) => (value as double?)?.toString();

  @override
  bool get supportsReadOnlySelection => true;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) {
    final submission = _FieldSubmission.maybeOf(context);
    return FormBuilderTextField(
      key: ValueKey(entity.field),
      name: entity.field,
      initialValue: encode(inputFor(form).value),
      validator: validator ?? (value) => validateValue(form, value),
      valueTransformer: (value) {
        try {
          return decode(value);
        } on FormatException {
          return inputFor(form).value;
        }
      },
      onChanged: onChanged,
      decoration: effectiveDecoration,
      enabled: formEnabled && enabled,
      readOnly: readOnly,
      autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textInputAction: submission?.defaultAction,
      onEditingComplete: readOnly ? null : submission?.onSubmitted,
    );
  }
}

class _CheckboxField extends _InputField<bool> {
  const _CheckboxField({
    required super.entity,
    required this.title,
    this.subtitle,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
  });

  final Widget title;
  final Widget? subtitle;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => FormBuilderCheckbox(
    key: ValueKey(entity.field),
    name: entity.field,
    title: title,
    subtitle: subtitle,
    initialValue: inputFor(form).value ?? false,
    validator: validator ?? (value) => validateValue(form, value),
    onChanged: onChanged,
    decoration: label?.position == LabelPosition.outside
        ? _withoutDecorationLabel(decoration)
        : decoration,
    enabled: formEnabled && enabled,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
  );
}

final _observedPickerRoutes = Expando<bool>();

Widget _reportPickerResult<R>(
  BuildContext context,
  Widget? child,
  VoidCallback onConfirmed,
) {
  final route = ModalRoute.of<R>(context);
  if (route != null && _observedPickerRoutes[route] != true) {
    _observedPickerRoutes[route] = true;
    unawaited(
      route.popped.then((result) {
        // Let the picker commit the route result before validating the form.
        if (result != null) scheduleMicrotask(onConfirmed);
      }),
    );
  }
  return child ?? const SizedBox.shrink();
}

class _DateTimeField extends _InputField<DateTime> {
  const _DateTimeField({
    required super.entity,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
    this.inputType = InputType.both,
    this.firstDate,
    this.lastDate,
  });

  final InputType inputType;
  final DateTime? firstDate;
  final DateTime? lastDate;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) {
    final onConfirmed = PickerSubmission.callbackOf(context);
    return FormBuilderDateTimePicker(
      key: ValueKey(entity.field),
      name: entity.field,
      initialValue: inputFor(form).value,
      validator: validator ?? (value) => validateValue(form, value),
      onChanged: onChanged,
      decoration: effectiveDecoration,
      enabled: formEnabled && enabled,
      autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
      inputType: inputType,
      firstDate: firstDate,
      lastDate: lastDate,
      transitionBuilder: onConfirmed == null
          ? null
          : (context, child) {
              if (inputType == InputType.both && child is! TimePickerDialog) {
                return child ?? const SizedBox.shrink();
              }
              return _reportPickerResult<Object>(context, child, onConfirmed);
            },
    );
  }
}

class _DateRangeField extends _InputField<DateTimeRange> {
  const _DateRangeField({
    required super.entity,
    required this.firstDate,
    required this.lastDate,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
  });

  final DateTime firstDate;
  final DateTime lastDate;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) {
    final onConfirmed = PickerSubmission.callbackOf(context);
    return FormBuilderDateRangePicker(
      key: ValueKey(entity.field),
      name: entity.field,
      initialValue: inputFor(form).value,
      validator: validator ?? (value) => validateValue(form, value),
      onChanged: onChanged,
      decoration: effectiveDecoration,
      enabled: formEnabled && enabled,
      autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
      firstDate: firstDate,
      lastDate: lastDate,
      pickerBuilder: onConfirmed == null
          ? null
          : (context, child) =>
                _reportPickerResult<DateTimeRange>(context, child, onConfirmed),
    );
  }
}

class _DropdownField<T> extends _InputField<T> {
  const _DropdownField({
    required super.entity,
    required this.items,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
  });

  final List<DropdownMenuItem<T>> items;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) {
    final onConfirmed = PickerSubmission.callbackOf(context);
    return FormBuilderDropdown<T>(
      key: ValueKey(entity.field),
      name: entity.field,
      items: onConfirmed == null
          ? items
          : [
              for (final item in items)
                DropdownMenuItem<T>(
                  key: item.key,
                  value: item.value,
                  enabled: item.enabled,
                  alignment: item.alignment,
                  onTap: () {
                    item.onTap?.call();
                    // Material commits the selected item after onTap returns.
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => onConfirmed(),
                    );
                  },
                  child: item.child,
                ),
            ],

      initialValue: inputFor(form).value,
      validator: validator ?? (value) => validateValue(form, value),
      onChanged: onChanged,
      decoration: effectiveDecoration,
      enabled: formEnabled && enabled,
      autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    );
  }
}

/// Build a control using `state.didChange(value)` and respect `state.enabled`.
/// The generated InputDecorator displays validation errors automatically.
class _CustomField<T> extends _InputField<T> {
  const _CustomField({
    required super.entity,
    required this.builder,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
  });

  final Widget Function(
    BuildContext context,
    FormBuilderFieldState<FormBuilderField<T>, T> state,
  )
  builder;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => FormBuilderField<T>(
    key: ValueKey(entity.field),
    name: entity.field,
    initialValue: inputFor(form).value,
    validator: validator ?? (value) => validateValue(form, value),
    onChanged: onChanged,
    enabled: formEnabled && enabled && !readOnly,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    builder: (state) => InputDecorator(
      decoration: effectiveDecoration.copyWith(
        enabled: state.widget.enabled,
        errorText: state.errorText,
      ),
      child: builder(
        context,
        state as FormBuilderFieldState<FormBuilderField<T>, T>,
      ),
    ),
  );
}

class _WidgetField extends Field<Never> {
  const _WidgetField(this.child, {super.hidden, super.readOnly}) : super._();

  final Widget child;

  @override
  InputEntity<Never?>? get entity => null;

  @override
  bool get isInput => false;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => child;
}

const _requiredMarkerStyle = TextStyle(color: Colors.red);

Text _labelText(LabelProps label) => label.isRequired
    ? _requiredLabelText(label.name, style: label.style)
    : Text(label.name, style: label.style);

Text _requiredLabelText(
  String name, {
  TextStyle? style,
  TextDirection? textDirection,
  TextOverflow? overflow,
}) => Text.rich(
  TextSpan(
    text: name,
    children: const [TextSpan(text: ' *', style: _requiredMarkerStyle)],
  ),
  style: style,
  textDirection: textDirection,
  overflow: overflow,
);

Widget _toggleTitle(Widget? title, LabelProps? label, String fallback) {
  if (label == null) return title ?? Text(fallback);
  if (label.position == LabelPosition.outside) {
    return title ?? const SizedBox.shrink();
  }
  if (title == null) return _labelText(label);
  if (!label.isRequired) return title;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: title),
      const Text(' *', style: _requiredMarkerStyle),
    ],
  );
}

InputDecoration _withoutDecorationLabel(InputDecoration decoration) {
  if (decoration.label == null && decoration.labelText == null) {
    return decoration;
  }
  return InputDecoration(
    icon: decoration.icon,
    iconColor: decoration.iconColor,
    labelStyle: decoration.labelStyle,
    floatingLabelStyle: decoration.floatingLabelStyle,
    labelTextDirection: decoration.labelTextDirection,
    helper: decoration.helper,
    helperText: decoration.helperText,
    helperStyle: decoration.helperStyle,
    helperMaxLines: decoration.helperMaxLines,
    hintText: decoration.hintText,
    hint: decoration.hint,
    hintStyle: decoration.hintStyle,
    hintTextDirection: decoration.hintTextDirection,
    hintMaxLines: decoration.hintMaxLines,
    hintFadeDuration: decoration.hintFadeDuration,
    maintainHintSize: decoration.maintainHintSize,
    maintainLabelSize: decoration.maintainLabelSize,
    error: decoration.error,
    errorText: decoration.errorText,
    errorStyle: decoration.errorStyle,
    errorMaxLines: decoration.errorMaxLines,
    floatingLabelBehavior: decoration.floatingLabelBehavior,
    floatingLabelAlignment: decoration.floatingLabelAlignment,
    isCollapsed: decoration.isCollapsed,
    isDense: decoration.isDense,
    contentPadding: decoration.contentPadding,
    prefixIcon: decoration.prefixIcon,
    prefixIconConstraints: decoration.prefixIconConstraints,
    prefix: decoration.prefix,
    prefixText: decoration.prefixText,
    prefixStyle: decoration.prefixStyle,
    prefixIconColor: decoration.prefixIconColor,
    suffixIcon: decoration.suffixIcon,
    suffix: decoration.suffix,
    suffixText: decoration.suffixText,
    suffixStyle: decoration.suffixStyle,
    suffixIconColor: decoration.suffixIconColor,
    suffixIconConstraints: decoration.suffixIconConstraints,
    counter: decoration.counter,
    counterText: decoration.counterText,
    counterStyle: decoration.counterStyle,
    filled: decoration.filled,
    fillColor: decoration.fillColor,
    focusColor: decoration.focusColor,
    hoverColor: decoration.hoverColor,
    errorBorder: decoration.errorBorder,
    focusedBorder: decoration.focusedBorder,
    focusedErrorBorder: decoration.focusedErrorBorder,
    disabledBorder: decoration.disabledBorder,
    enabledBorder: decoration.enabledBorder,
    border: decoration.border,
    enabled: decoration.enabled,
    semanticCounterText: decoration.semanticCounterText,
    alignLabelWithHint: decoration.alignLabelWithHint,
    constraints: decoration.constraints,
    visualDensity: decoration.visualDensity,
    supportingTextPadding: decoration.supportingTextPadding,
  );
}
