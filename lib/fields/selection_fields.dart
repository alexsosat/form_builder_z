part of 'field.dart';

class _PickerField<T> extends _InputField<T> {
  const _PickerField({
    required super.entity,
    required this.options,
    required this.clearable,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
  });

  final List<FormBuilderFieldOption<T>> options;
  final bool clearable;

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
    enabled: formEnabled && enabled && !readOnly && !hidden,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    builder: (fieldState) {
      final state = fieldState as FormBuilderFieldState<FormBuilderField<T>, T>;
      final selected = options
          .where((option) => option.value == state.value)
          .firstOrNull;
      final open = state.enabled ? () => _select(state) : null;
      final input = InputDecorator(
        decoration: effectiveDecoration.copyWith(
          enabled: state.enabled,
          errorText: state.errorText,
        ),
        child: InkWell(
          focusNode: state.effectiveFocusNode,
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child:
                      selected?.child ??
                      Text(
                        state.value?.toString() ??
                            'Select ${label?.name ?? entity.field}',
                      ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        ),
      );
      return fieldActivation(open: open, child: input);
    },
  );

  Future<void> _select(
    FormBuilderFieldState<FormBuilderField<T>, T> state,
  ) async {
    final onConfirmed = PickerSubmission.callbackOf(state.context);
    final selection = await showModalBottomSheet<_PickerSelection<T>>(
      context: state.context,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.5,
          child: Column(
            children: [
              ListTile(
                title: Text(label?.name ?? entity.field),
                trailing: clearable
                    ? TextButton(
                        onPressed: () =>
                            Navigator.pop(context, _PickerSelection<T>(null)),
                        child: const Text('Clear'),
                      )
                    : null,
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final option in options)
                      ListTile(
                        title: option.child ?? Text(option.value.toString()),
                        selected: state.value == option.value,
                        onTap: () => Navigator.pop(
                          context,
                          _PickerSelection<T>(option.value),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selection != null && state.mounted && state.enabled) {
      state.didChange(selection.value);
      onConfirmed?.call();
    }
  }
}

class _PickerSelection<T> {
  const _PickerSelection(this.value);
  final T? value;
}

class _SwitchField extends _InputField<bool> {
  const _SwitchField({
    required super.entity,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
    required this.title,
  });

  final Widget title;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => FormBuilderSwitch(
    key: ValueKey(entity.field),
    name: entity.field,
    validator: validator ?? (value) => validateValue(form, value),
    onChanged: onChanged,
    decoration: label?.isRequired == true
        ? _withoutDecorationLabel(effectiveDecoration)
        : effectiveDecoration,
    enabled: formEnabled && enabled && !readOnly,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    initialValue: inputFor(form).value ?? false,
    title: title,
  );
}

class _CheckboxGroupField<T> extends _InputField<List<T>> {
  const _CheckboxGroupField({
    required super.entity,
    required this.options,
    required this.orientation,
    required this.spacing,
    required this.runSpacing,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
  });

  final List<FormBuilderFieldOption<T>> options;
  final OptionsOrientation orientation;
  final double spacing;
  final double runSpacing;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => FormBuilderCheckboxGroup<T>(
    key: ValueKey(entity.field),
    name: entity.field,
    initialValue: inputFor(form).value,
    validator: validator ?? (value) => validateValue(form, value),
    onChanged: onChanged,
    decoration: effectiveDecoration,
    enabled: formEnabled && enabled && !readOnly,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    options: options,
    orientation: orientation,
    wrapSpacing: spacing,
    wrapRunSpacing: runSpacing,
  );
}

class _ChoiceChipsField<T> extends _InputField<T> {
  const _ChoiceChipsField({
    required super.entity,
    required this.options,
    required this.spacing,
    required this.runSpacing,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
  });

  final List<FormBuilderFieldOption<T>> options;
  final double spacing;
  final double runSpacing;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => FormBuilderChoiceChips<T>(
    key: ValueKey(entity.field),
    name: entity.field,
    initialValue: inputFor(form).value,
    validator: validator ?? (value) => validateValue(form, value),
    onChanged: onChanged,
    decoration: effectiveDecoration,
    enabled: formEnabled && enabled && !readOnly,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    options: [
      for (final option in options)
        FormBuilderChipOption<T>(
          value: option.value,
          child: option.child ?? Text(option.value.toString()),
        ),
    ],
    spacing: spacing,
    runSpacing: runSpacing,
  );
}

class _RadioField<T> extends _InputField<T> {
  const _RadioField({
    required super.entity,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
    required this.options,
    required this.orientation,
  });

  final List<FormBuilderFieldOption<T>> options;
  final OptionsOrientation orientation;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => FormBuilderRadioGroup<T>(
    key: ValueKey(entity.field),
    name: entity.field,
    validator: validator ?? (value) => validateValue(form, value),
    onChanged: onChanged,
    decoration: effectiveDecoration,
    enabled: formEnabled && enabled && !readOnly,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    initialValue: inputFor(form).value,
    options: options,
    orientation: orientation,
  );
}

class _ChipsField<T> extends _InputField<List<T>> {
  const _ChipsField({
    required super.entity,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
    required this.options,
    required this.spacing,
    required this.runSpacing,
  });

  final List<FormBuilderFieldOption<T>> options;
  final double spacing;
  final double runSpacing;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => FormBuilderFilterChips<T>(
    key: ValueKey(entity.field),
    name: entity.field,
    validator: validator ?? (value) => validateValue(form, value),
    onChanged: onChanged,
    decoration: effectiveDecoration,
    enabled: formEnabled && enabled && !readOnly,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    initialValue: inputFor(form).value,
    options: [
      for (final option in options)
        FormBuilderChipOption<T>(
          value: option.value,
          child: option.child ?? Text(option.value.toString()),
        ),
    ],
    spacing: spacing,
    runSpacing: runSpacing,
  );
}

class _SliderField extends _InputField<double> {
  _SliderField({
    required super.entity,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
    required this.min,
    required this.max,
    this.divisions,
  }) {
    _checkSliderBounds(min, max, divisions);
  }

  final double min;
  final double max;
  final int? divisions;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) {
    final value = inputFor(form).value ?? min;
    if (!value.isFinite || value < min || value > max) {
      throw ArgumentError(
        'Slider "${entity.field}" value must be finite and within [$min, $max].',
      );
    }
    return FormBuilderSlider(
      key: ValueKey(entity.field),
      name: entity.field,
      validator: validator ?? (value) => validateValue(form, value),
      onChanged: onChanged,
      decoration: effectiveDecoration,
      enabled: formEnabled && enabled && !readOnly,
      autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
      initialValue: value,
      min: min,
      max: max,
      divisions: divisions,
    );
  }
}

class _RangeSliderField extends _InputField<RangeValues> {
  _RangeSliderField({
    required super.entity,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
    required this.min,
    required this.max,
    this.divisions,
  }) {
    _checkSliderBounds(min, max, divisions);
  }

  final double min;
  final double max;
  final int? divisions;

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) {
    final value = inputFor(form).value ?? RangeValues(min, max);
    if (!value.start.isFinite ||
        !value.end.isFinite ||
        value.start < min ||
        value.end > max ||
        value.start > value.end) {
      throw ArgumentError(
        'Range slider "${entity.field}" value must be ordered and within [$min, $max].',
      );
    }
    return FormBuilderRangeSlider(
      key: ValueKey(entity.field),
      name: entity.field,
      validator: validator ?? (value) => validateValue(form, value),
      onChanged: onChanged,
      decoration: effectiveDecoration,
      enabled: formEnabled && enabled && !readOnly,
      autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
      initialValue: value,
      min: min,
      max: max,
      divisions: divisions,
    );
  }
}

void _checkSliderBounds(double min, double max, int? divisions) {
  if (!min.isFinite || !max.isFinite || min > max) {
    throw ArgumentError('Slider bounds must be finite and min <= max.');
  }
  if (divisions != null && divisions <= 0) {
    throw ArgumentError.value(divisions, 'divisions', 'Must be > 0');
  }
}

/// Controls a mounted selector field. [Item] is the option type and [Value]
/// is the form value type (an item for single selection or a list for multiple).
class SelectorFieldController<Item, Value> {
  _SelectorControlState<Value, Item>? _control;

  /// Opens the enabled field's popup.
  bool open() => _control?._open() ?? false;

  /// Opens the enabled field's popup only when its form value is null.
  bool maybeOpen() => _control?._open(onlyIfNull: true) ?? false;

  /// Dismisses the popup without committing pending selections.
  bool close() => _control?._close() ?? false;

  /// Forwards a pin request to the open popup when pinning is configured.
  bool pin(Item item) => _control?._changePin(item, pin: true) ?? false;

  /// Forwards an unpin request to the open popup when pinning is configured.
  bool unpin(Item item) => _control?._changePin(item, pin: false) ?? false;

  /// Updates the registered form value through its normal change handling.
  bool setValue(Value? value) {
    final control = _control;
    if (control == null) return false;
    control.widget.onChanged(value);
    return true;
  }

  /// Retrieves items from a mounted selector.
  ///
  /// When [filterDisabledItems] is true, excludes items disabled by the popup's
  /// predicate. When [autoSelectIfOneItem] is true, the selector selects the
  /// sole remaining item, replacing any existing selection.
  Future<List<Item>> retrieveItems({
    String filter = '',
    bool autoSelectIfOneItem = false,
    bool filterDisabledItems = false,
  }) async {
    final control = _control;
    if (control == null) {
      throw StateError('The selector field controller is not attached.');
    }
    return control._retrieveItems(
      filter: filter,
      filterDisabledItems: filterDisabledItems,
      autoSelectIfOneItem: autoSelectIfOneItem,
    );
  }

  void _attach(_SelectorControlState<Value, Item> control) {
    if (_control != null && !identical(_control, control)) {
      throw StateError(
        'A selector field controller can control one field at a time.',
      );
    }
    _control = control;
  }

  void _detach(_SelectorControlState<Value, Item> control) {
    if (identical(_control, control)) _control = null;
  }
}

typedef _SelectorBuilder<T, V> = selector_plus.SelectorPlus<V> Function(
  GlobalKey<selector_plus.SelectorPlusState<V>> key,
  T? value,
  bool enabled,
  InputDecoration decoration,
  ValueChanged<T?> onChanged,
);

class _SelectorField<T, V> extends _InputField<T> {
  const _SelectorField({
    required super.entity,
    required this.selectorBuilder,
    required this.selectedItems,
    this.controller,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
  });

  final SelectorFieldController<V, T>? controller;
  final _SelectorBuilder<T, V> selectorBuilder;
  final List<V> Function(T? value) selectedItems;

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
    enabled: formEnabled && enabled && !readOnly && !hidden,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    builder: (fieldState) {
      final state = fieldState as FormBuilderFieldState<FormBuilderField<T>, T>;
      return _SelectorControl<T, V>(
        focusNode: state.effectiveFocusNode,
        value: state.value,
        readValue: () => state.value,
        controller: controller,
        enabled: state.widget.enabled,
        decoration: effectiveDecoration.copyWith(errorText: state.errorText),
        selectorBuilder: selectorBuilder,
        selectedItems: selectedItems,
        onChanged: state.didChange,
      );
    },
  );
}

class _SelectorControl<T, V> extends StatefulWidget {
  const _SelectorControl({
    required this.value,
    required this.focusNode,
    required this.readValue,
    required this.controller,
    required this.enabled,
    required this.decoration,
    required this.selectorBuilder,
    required this.selectedItems,
    required this.onChanged,
  });

  final T? value;
  final FocusNode focusNode;
  final T? Function() readValue;
  final SelectorFieldController<V, T>? controller;
  final bool enabled;
  final InputDecoration decoration;
  final _SelectorBuilder<T, V> selectorBuilder;
  final List<V> Function(T? value) selectedItems;
  final ValueChanged<T?> onChanged;

  @override
  State<_SelectorControl<T, V>> createState() => _SelectorControlState<T, V>();
}

class _SelectorControlState<T, V> extends State<_SelectorControl<T, V>> {
  final _selectorKey = GlobalKey<selector_plus.SelectorPlusState<V>>();
  late final T? _initialValue = widget.value;
  bool _syncing = false;
  bool _selectingProgrammatically = false;
  bool _opening = false;
  WeakReference<selector_plus.SelectorPlusPopupState<V>>? _closingPopup;

  @override
  void initState() {
    super.initState();
    widget.controller?._attach(this);
  }

  Future<List<V>> _retrieveItems({
    required String filter,
    required bool filterDisabledItems,
    required bool autoSelectIfOneItem,
  }) async {
    final selector = _selectorKey.currentState;
    if (selector == null) {
      throw StateError('The selector field controller is not attached.');
    }
    final items =
        await selector.retrieveItems(
          filter: filter,
          filterDisabledItems: filterDisabledItems,
        ) ??
        <V>[];
    if (autoSelectIfOneItem && items.length == 1 && selector.mounted) {
      _selectingProgrammatically = true;
      try {
        selector.changeSelectedItems(items);
      } finally {
        _selectingProgrammatically = false;
      }
    }
    return items;
  }

  bool get _confirmingPopup {
    final popup = _selectorKey.currentState?.getPopupState;
    if (_selectingProgrammatically ||
        popup == null ||
        identical(popup, _closingPopup?.target)) {
      return false;
    }
    // SelectorPlus closes the popup before invoking its selection callback.
    // Persistent bottom sheets close their own animation on the form route.
    final route = ModalRoute.of(popup.context);
    if (route != ModalRoute.of(context)) {
      return route?.isActive == false;
    }
    final sheet = popup.context.findAncestorWidgetOfExactType<BottomSheet>();
    return sheet?.animationController?.status == AnimationStatus.reverse;
  }

  bool _open({bool onlyIfNull = false}) {
    final selector = _selectorKey.currentState;
    if (selector == null ||
        !widget.enabled ||
        _opening ||
        selector.getPopupState != null ||
        (onlyIfNull && widget.readValue() != null)) {
      return false;
    }
    _opening = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _opening = false);
    selector.openSelectorPlus();
    return true;
  }

  bool _close() {
    final selector = _selectorKey.currentState;
    final popup = selector?.getPopupState;
    if (!_canOperateOn(popup)) return false;
    _closingPopup = WeakReference(popup!);
    selector!.closeSelectorPlus();
    return true;
  }

  bool _changePin(V item, {required bool pin}) {
    final selector = _selectorKey.currentState;
    if (!_canOperateOn(selector?.getPopupState) ||
        selector!.widget.popupProps.pinnedItemsProps?.showPinnedItems != true) {
      return false;
    }
    if (pin) {
      selector.popupAddPinnedItem(item);
    } else {
      selector.popupRemovePinnedItem(item);
    }
    return true;
  }

  bool _canOperateOn(selector_plus.SelectorPlusPopupState<V>? popup) =>
      popup != null &&
      !identical(popup, _closingPopup?.target) &&
      ModalRoute.of(popup.context)?.isCurrent != false;

  @override
  void dispose() {
    widget.controller?._detach(this);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant _SelectorControl<T, V> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.controller, oldWidget.controller)) {
      widget.controller?._attach(this);
      oldWidget.controller?._detach(this);
    }
    if (!listEquals(
      widget.selectedItems(oldWidget.value),
      widget.selectedItems(widget.value),
    )) {
      _syncAfterBuild();
    }
  }

  void _syncAfterBuild() {
    // SelectorPlus 1.0.0 notifies the popup's listeners synchronously when its
    // selection changes. Synchronize outside build while the popup is mounted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final selector = _selectorKey.currentState;
      if (!mounted || selector == null) return;
      final items = widget.selectedItems(widget.value);
      if (listEquals(selector.getSelectedItems, items)) return;
      _syncing = true;
      try {
        selector.changeSelectedItems(items);
      } finally {
        _syncing = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    excluding: !widget.enabled,
    child: fieldActivation(
      focusNode: widget.focusNode,
      open: _open,
      child: widget.selectorBuilder(
        _selectorKey,
        _initialValue,
        widget.enabled,
        widget.decoration,
        (value) {
          if (_syncing) return;
          if (widget.enabled) {
            final onConfirmed = PickerSubmission.callbackOf(context);
            final confirmed = onConfirmed != null && _confirmingPopup;
            widget.onChanged(value);
            if (confirmed) onConfirmed();
          } else {
            _syncAfterBuild();
          }
        },
      ),
    ),
  );
}
