part of 'field.dart';

class _FileField<T> extends _InputField<T> {
  _FileField({
    required super.entity,
    super.label,
    super.decoration,
    super.errorText,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
    required this.type,
    List<String>? allowedExtensions,
    required this.clearable,
    required this.maxSize,
    required this.maxSizeErrorText,
    required this.multiple,
    this.maxFiles,
    required this.asFiles,
    required this.asValue,
  }) : allowedExtensions = allowedExtensions == null
           ? null
           : List.unmodifiable(allowedExtensions) {
    if (maxSize != null && maxSize! <= 0) {
      throw ArgumentError.value(maxSize, 'maxSize', 'Must be > 0');
    }
    if (maxFiles != null && maxFiles! <= 0) {
      throw ArgumentError.value(maxFiles, 'maxFiles', 'Must be > 0');
    }
    if (type == FileType.custom) {
      if (allowedExtensions == null ||
          allowedExtensions.isEmpty ||
          allowedExtensions.any((extension) => extension.trim().isEmpty)) {
        throw ArgumentError.value(
          allowedExtensions,
          'allowedExtensions',
          'Provide at least one extension for FileType.custom',
        );
      }
    } else if (allowedExtensions != null) {
      throw ArgumentError('allowedExtensions requires FileType.custom');
    }
  }

  final FileType type;
  final List<String>? allowedExtensions;
  final bool clearable;
  final int? maxSize;
  final String? maxSizeErrorText;
  final bool multiple;
  final int? maxFiles;
  final List<PlatformFile> Function(T?) asFiles;
  final T? Function(List<PlatformFile>) asValue;

  String? sizeError(Iterable<PlatformFile> files) {
    final limit = maxSize;
    if (limit == null) return null;
    return fileByteSizeError(files, limit, maxSizeErrorText);
  }

  @override
  String? validateValue(FormEntity form, Object? value) {
    if (hidden) return null;
    return super.validateValue(form, value) ??
        sizeError(asFiles(decode(value)));
  }

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => _FileFieldControl<T>(
    field: this,
    form: form,
    onChanged: onChanged,
    editable: formEnabled && enabled && !readOnly && !hidden,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    validator: validator ?? (value) => validateValue(form, value),
  );
}

class _FileFieldControl<T> extends StatefulWidget {
  const _FileFieldControl({
    required this.field,
    required this.form,
    required this.onChanged,
    required this.editable,
    required this.autovalidateMode,
    required this.validator,
  });

  final _FileField<T> field;
  final FormEntity form;
  final ValueChanged<Object?> onChanged;
  final bool editable;
  final AutovalidateMode autovalidateMode;
  final String? Function(T?) validator;

  @override
  State<_FileFieldControl<T>> createState() => _FileFieldControlState<T>();
}

class _FileFieldControlState<T> extends State<_FileFieldControl<T>> {
  final _lengthWatcher = _FileLengthWatcher();
  bool _picking = false;
  int _revision = 0;

  @override
  void didUpdateWidget(covariant _FileFieldControl<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldField = oldWidget.field;
    final field = widget.field;
    if (!widget.editable ||
        !identical(widget.form, oldWidget.form) ||
        field.type != oldField.type ||
        !listEquals(field.allowedExtensions, oldField.allowedExtensions) ||
        field.maxFiles != oldField.maxFiles ||
        field.maxSize != oldField.maxSize) {
      _revision++;
    }
  }

  Future<void> _pick(
    FormBuilderFieldState<FormBuilderField<T>, T> state,
  ) async {
    if (!widget.editable || _picking) return;
    final onConfirmed = PickerSubmission.callbackOf(context);
    final field = widget.field;
    final initial = state.value;
    final modelValue = field.inputFor(widget.form).value;
    final current = field.asFiles(initial);
    final limit = field.maxFiles;
    final remaining = limit == null ? null : limit - current.length;
    if (remaining != null && remaining <= 0) return;

    final revision = ++_revision;
    bool isCurrent() =>
        mounted &&
        state.mounted &&
        widget.editable &&
        revision == _revision &&
        identical(initial, state.value) &&
        identical(modelValue, field.inputFor(widget.form).value);

    FocusManager.instance.primaryFocus?.unfocus();
    _picking = true;
    try {
      List<PlatformFile> picked;
      try {
        if (field.multiple) {
          picked = await FilePicker.pickFiles(
            type: field.type,
            allowedExtensions: field.allowedExtensions,
          );
        } else {
          final file = await FilePicker.pickFile(
            type: field.type,
            allowedExtensions: field.allowedExtensions,
          );
          picked = [if (file != null) file];
        }
      } catch (_) {
        if (isCurrent()) {
          state.invalidate('Unable to select files', shouldFocus: false);
        }
        return;
      }
      if (!isCurrent() || picked.isEmpty) return;

      final candidates = remaining == null ? picked : picked.take(remaining);
      if (field.maxSize != null) {
        await Future.wait(
          candidates.map((file) => fileByteLength(file).pending),
        );
        if (!isCurrent()) return;
        final error = widget.field.sizeError(candidates);
        if (error != null) {
          state.invalidate(error, shouldFocus: false);
          return;
        }
      }
      final next = [if (field.multiple) ...current, ...candidates];
      state.didChange(field.asValue(next));
      onConfirmed?.call();
    } finally {
      _picking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    return FormBuilderField<T>(
      key: ValueKey(field.name),
      name: field.name,
      initialValue: field.inputFor(widget.form).value,
      enabled: widget.editable,
      autovalidateMode: widget.autovalidateMode,
      validator: widget.validator,
      onChanged: widget.onChanged,
      builder: (fieldState) {
        final state =
            fieldState as FormBuilderFieldState<FormBuilderField<T>, T>;
        final files = field.asFiles(state.value);
        if (!field.hidden) {
          _lengthWatcher.watch(
            state,
            files,
            resolve:
                field.maxSize != null ||
                field
                    .inputFor(widget.form)
                    .validators
                    .whereType<PickedFileSizeValidator>()
                    .any((validator) => validator.hasSizeBounds),
            isCurrent: (value) =>
                mounted &&
                !widget.field.hidden &&
                widget.field
                    .asFiles(state.value)
                    .any((file) => identical(file, value)),
          );
        }
        final limit = field.maxFiles;
        final canPick =
            state.enabled && (limit == null || files.length < limit);
        final open = canPick ? () => _pick(state) : null;
        final input = InputDecorator(
          decoration: field.effectiveDecoration.copyWith(
            enabled: state.enabled,
            errorText: state.errorText,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, file) in files.indexed)
                Row(
                  children: [
                    const Icon(Icons.insert_drive_file_outlined),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(file.name, overflow: TextOverflow.ellipsis),
                    ),
                    if (state.enabled && field.multiple)
                      IconButton(
                        key: ValueKey('${field.name}_remove_$index'),
                        tooltip: 'Remove ${file.name}',
                        onPressed: () {
                          _revision++;
                          state.didChange(
                            field.asValue([...files]..removeAt(index)),
                          );
                        },
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
              Row(
                children: [
                  Flexible(
                    child: TextButton(
                      key: ValueKey('${field.name}_pick'),
                      onPressed: open,
                      child: Text(
                        field.multiple
                            ? (files.isEmpty ? 'Select files' : 'Add files')
                            : (files.isEmpty ? 'Select file' : 'Replace file'),
                      ),
                    ),
                  ),
                  if (state.enabled &&
                      field.clearable &&
                      (files.isNotEmpty || state.hasError))
                    TextButton(
                      key: ValueKey('${field.name}_clear'),
                      onPressed: () {
                        _revision++;
                        if (!field.multiple && state.value == null) {
                          state.validate(
                            clearCustomError: true,
                            focusOnInvalid: false,
                          );
                        } else {
                          state.didChange(field.asValue(const []));
                        }
                      },
                      child: const Text('Clear'),
                    ),
                ],
              ),
            ],
          ),
        );
        return fieldActivation(
          open: open,
          focusNode: state.effectiveFocusNode,
          child: input,
        );
      },
    );
  }
}

/// Refreshes a displayed validation result after its file size becomes known.
class _FileLengthWatcher {
  final _pending = <FileByteLength>{};

  void watch<T>(
    FormBuilderFieldState<FormBuilderField<T>, T> state,
    Iterable<Object> files, {
    required bool resolve,
    required bool Function(Object file) isCurrent,
  }) {
    for (final file in files) {
      final length = resolve
          ? fileByteLength(file)
          : cachedFileByteLength(file);
      if (length == null || length.complete || !_pending.add(length)) continue;
      length.pending.then((_) {
        _pending.remove(length);
        if (state.mounted && state.hasError && isCurrent(file)) {
          state.validate(focusOnInvalid: false);
        }
      });
    }
  }
}
