part of 'field.dart';

class _FileField<T> extends _InputField<T> {
  _FileField({
    required super.entity,
    super.label,
    super.decoration,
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
    for (final file in files) {
      final length = _lengthFor(file);
      if (!length.complete) return 'Checking file size…';
      final bytes = length.bytes;
      if (bytes == null) return 'Unable to determine file size';
      if (bytes > limit) {
        return _formatFileSizeError(bytes, limit, maxSizeErrorText);
      }
    }
    return null;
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
  final _pendingLengths = <_FileLength>{};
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
        await Future.wait(candidates.map((file) => _lengthFor(file).pending));
        if (!isCurrent()) return;
        final error = widget.field.sizeError(candidates);
        if (error != null) {
          state.invalidate(error, shouldFocus: false);
          return;
        }
      }
      final next = [if (field.multiple) ...current, ...candidates];
      state.didChange(field.asValue(next));
    } finally {
      _picking = false;
    }
  }

  void _watchLengths(
    FormBuilderFieldState<FormBuilderField<T>, T> state,
    List<PlatformFile> files,
  ) {
    for (final file in files) {
      final length = _lengthFor(file);
      if (length.complete || !_pendingLengths.add(length)) continue;
      length.pending.then((_) {
        _pendingLengths.remove(length);
        if (!mounted || !state.mounted || widget.field.hidden) return;
        if (state.hasError &&
            widget.field
                .asFiles(state.value)
                .any((value) => identical(file, value))) {
          state.validate(focusOnInvalid: false);
        }
      });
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
        if (!field.hidden && field.maxSize != null) _watchLengths(state, files);
        final limit = field.maxFiles;
        final canPick =
            state.enabled && (limit == null || files.length < limit);
        return InputDecorator(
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
                      onPressed: canPick ? () => _pick(state) : null,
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
      },
    );
  }
}

final _fileLengths = Expando<_FileLength>();

_FileLength _lengthFor(PlatformFile file) =>
    _fileLengths[file] ??= _FileLength(file);

class _FileLength {
  _FileLength(PlatformFile file) {
    bytes = file.lengthSync();
    complete = bytes != null;
    pending = complete ? Future<void>.value() : _resolve(file);
  }

  int? bytes;
  late bool complete;
  late final Future<void> pending;

  Future<void> _resolve(PlatformFile file) async {
    try {
      bytes = await file.length();
    } catch (_) {
      bytes = null;
    } finally {
      complete = true;
    }
  }
}
