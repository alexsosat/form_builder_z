part of 'field.dart';

final Expando<int> _resolvedFileSizes = Expando<int>();

class _ImageField extends _InputField<XFile> {
  _ImageField({
    required super.entity,
    super.label,
    super.decoration,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
    this.source,
    this.preferredCameraDevice = CameraDevice.rear,
    this.maxWidth,
    this.maxHeight,
    this.imageQuality,
    this.maxSize,
    this.maxSizeErrorText,
    this.requestFullMetadata = true,
    this.clearable = true,
    this.previewHeight = 160,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.picker,
  }) {
    _checkImageOptions(
      previewHeight: previewHeight,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
      maxSize: maxSize,
    );
  }

  final ImageSource? source;
  final CameraDevice preferredCameraDevice;
  final double? maxWidth;
  final double? maxHeight;
  final int? imageQuality;
  final int? maxSize;
  final String? maxSizeErrorText;
  final bool requestFullMetadata;
  final bool clearable;
  final double previewHeight;
  final BoxFit fit;
  final Widget? placeholder;
  final ImagePicker? picker;

  @override
  String? validateValue(FormEntity form, Object? value) {
    if (hidden) return null;
    final error = super.validateValue(form, value);
    if (error != null) return error;
    final maxBytes = maxSize;
    final file = decode(value);
    if (maxBytes != null && file != null) {
      final resolved = _resolvedFileSizes[file];
      if (resolved != null && resolved > maxBytes) {
        return _formatFileSizeError(resolved, maxBytes, maxSizeErrorText);
      }
    }
    return null;
  }

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => _ImageFieldControl(
    field: this,
    form: form,
    onChanged: onChanged,
    enabled: formEnabled && enabled,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    validator: validator,
  );
}

class _ImagesField extends _InputField<List<XFile>> {
  _ImagesField({
    required super.entity,
    super.label,
    super.decoration,
    super.enabled,
    super.hidden,
    super.readOnly,
    super.dummyValue,
    super.onChanged,
    this.source,
    this.preferredCameraDevice = CameraDevice.rear,
    this.maxWidth,
    this.maxHeight,
    this.imageQuality,
    this.maxImages,
    this.maxSize,
    this.maxSizeErrorText,
    this.requestFullMetadata = true,
    this.clearable = true,
    this.previewHeight = 120,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.picker,
  }) {
    _checkImageOptions(
      previewHeight: previewHeight,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
      maxSize: maxSize,
      maxImages: maxImages,
    );
  }

  final ImageSource? source;
  final CameraDevice preferredCameraDevice;
  final double? maxWidth;
  final double? maxHeight;
  final int? imageQuality;
  final int? maxImages;
  final int? maxSize;
  final String? maxSizeErrorText;
  final bool requestFullMetadata;
  final bool clearable;
  final double previewHeight;
  final BoxFit fit;
  final Widget? placeholder;
  final ImagePicker? picker;

  @override
  String? validateValue(FormEntity form, Object? value) {
    if (hidden) return null;
    final error = super.validateValue(form, value);
    if (error != null) return error;
    final maxBytes = maxSize;
    final files = decode(value);
    if (maxBytes != null && files != null) {
      for (final file in files) {
        final resolved = _resolvedFileSizes[file];
        if (resolved != null && resolved > maxBytes) {
          return _formatFileSizeError(resolved, maxBytes, maxSizeErrorText);
        }
      }
    }
    return null;
  }

  @override
  Widget _buildControl(
    BuildContext context, {
    required FormEntity form,
    required ValueChanged<Object?> onChanged,
    required bool formEnabled,
    required AutovalidateMode autovalidateMode,
    String? Function(Object?)? validator,
  }) => _ImagesFieldControl(
    field: this,
    form: form,
    onChanged: onChanged,
    enabled: formEnabled && enabled,
    autovalidateMode: hidden ? AutovalidateMode.disabled : autovalidateMode,
    validator: validator,
  );
}

class _ImageFieldControl extends StatefulWidget {
  const _ImageFieldControl({
    required this.field,
    required this.form,
    required this.onChanged,
    required this.enabled,
    required this.autovalidateMode,
    this.validator,
  });

  final _ImageField field;
  final FormEntity form;
  final ValueChanged<Object?> onChanged;
  final bool enabled;
  final AutovalidateMode autovalidateMode;
  final String? Function(Object?)? validator;

  @override
  State<_ImageFieldControl> createState() => _ImageFieldControlState();
}

class _ImageFieldControlState extends State<_ImageFieldControl> {
  _ImageSourceSession? _session;
  bool _picking = false;
  int _pickRevision = 0;

  FormBuilderFieldState<FormBuilderField<XFile>, XFile>? get _fieldState =>
      FormBuilder.of(context)?.fields[widget.field.name]
          as FormBuilderFieldState<FormBuilderField<XFile>, XFile>?;

  bool get _editable =>
      widget.enabled && !widget.field.hidden && !widget.field.readOnly;

  @override
  void initState() {
    super.initState();
    _primeCurrentFileSize();
  }

  @override
  void didUpdateWidget(covariant _ImageFieldControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editable ||
        !identical(oldWidget.form, widget.form) ||
        oldWidget.field.source != widget.field.source ||
        oldWidget.field.picker != widget.field.picker ||
        oldWidget.field.maxSize != widget.field.maxSize) {
      _pickRevision++;
      _cancelSession();
    }
    _primeCurrentFileSize();
  }

  void _primeCurrentFileSize() {
    if (widget.field.maxSize == null) return;
    final file = widget.field.inputFor(widget.form).value;
    if (file == null || _resolvedFileSizes[file] != null) return;
    _resolveAndRevalidate(file);
  }

  Future<void> _resolveAndRevalidate(XFile file) async {
    final length = await _tryReadFileSize(file);
    if (length == null || !mounted) return;
    final maxBytes = widget.field.maxSize;
    if (maxBytes != null && length > maxBytes) {
      final state = _fieldState;
      if (state != null &&
          state.mounted &&
          (widget.autovalidateMode == AutovalidateMode.always ||
              state.hasError)) {
        state.validate(focusOnInvalid: false);
      }
    }
  }

  void _cancelSession() {
    final session = _session;
    if (session == null) return;
    _session = null;
    session.cancel();
  }

  Future<ImageSource?> _resolveSource() async {
    final configured = widget.field.source;
    if (configured != null) return configured;
    final navigator = Navigator.of(context);
    final route = _buildSourceSheetRoute(
      context: context,
      navigator: navigator,
      label: widget.field.effectiveLabelText,
    );
    final session = _ImageSourceSession(navigator: navigator, route: route);
    _session = session;
    final chosen = await navigator.push(route);
    if (!identical(_session, session)) return null;
    _session = null;
    return chosen;
  }

  Future<void> _pick(
    FormBuilderFieldState<FormBuilderField<XFile>, XFile> state,
  ) async {
    if (!_editable || _picking || _session != null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final revision = ++_pickRevision;
    final initialValue = state.value;
    bool isCurrent() =>
        mounted &&
        state.mounted &&
        _editable &&
        revision == _pickRevision &&
        identical(initialValue, state.value);

    _picking = true;
    try {
      final source = await _resolveSource();
      if (source == null || !isCurrent()) return;
      final field = widget.field;
      final picker = field.picker ?? ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: field.maxWidth,
        maxHeight: field.maxHeight,
        imageQuality: field.imageQuality,
        preferredCameraDevice: field.preferredCameraDevice,
        requestFullMetadata: field.requestFullMetadata,
      );
      if (picked == null || !isCurrent()) return;
      final maxBytes = widget.field.maxSize;
      if (maxBytes != null) {
        final length = await _tryReadFileSize(picked);
        if (!isCurrent()) return;
        if (length == null) {
          state.invalidate('Unable to read image size', shouldFocus: false);
          return;
        }
        if (length > maxBytes) {
          state.invalidate(
            _formatFileSizeError(
              length,
              maxBytes,
              widget.field.maxSizeErrorText,
            ),
            shouldFocus: false,
          );
          return;
        }
      }
      state.didChange(picked);
    } finally {
      _picking = false;
    }
  }

  void _clear(FormBuilderFieldState<FormBuilderField<XFile>, XFile> state) {
    if (!_editable) return;
    _pickRevision++;
    if (state.value != null) {
      state.didChange(null);
    } else if (state.hasError) {
      state.validate(clearCustomError: true, focusOnInvalid: false);
    }
  }

  @override
  void dispose() {
    _cancelSession();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    return FormBuilderField<XFile>(
      key: ValueKey(field.name),
      name: field.name,
      initialValue: field.inputFor(widget.form).value,
      validator:
          widget.validator ??
          (value) => field.validateValue(widget.form, value),
      onChanged: widget.onChanged,
      enabled: _editable,
      autovalidateMode: widget.autovalidateMode,
      builder: (fieldState) {
        final state =
            fieldState as FormBuilderFieldState<FormBuilderField<XFile>, XFile>;
        final current = state.value;
        final canClear =
            field.clearable &&
            state.enabled &&
            (current != null || state.hasError);
        return InputDecorator(
          decoration: field.effectiveDecoration.copyWith(
            enabled: state.enabled,
            errorText: state.errorText,
          ),
          isEmpty: current == null,
          child: SizedBox(
            height: field.previewHeight,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: ValueKey('${field.name}_pick'),
                      onTap: state.enabled ? () => _pick(state) : null,
                      child: current == null
                          ? (field.placeholder ??
                                _EmptyImagePlaceholder(
                                  label: 'Tap to select image',
                                  enabled: widget.enabled,
                                ))
                          : _XFileThumbnail(file: current, fit: field.fit),
                    ),
                  ),
                ),
                if (canClear)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: IconButton.filledTonal(
                      key: ValueKey('${field.name}_clear'),
                      tooltip: 'Clear image',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => _clear(state),
                      icon: const Icon(Icons.close, size: 18),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ImagesFieldControl extends StatefulWidget {
  const _ImagesFieldControl({
    required this.field,
    required this.form,
    required this.onChanged,
    required this.enabled,
    required this.autovalidateMode,
    this.validator,
  });

  final _ImagesField field;
  final FormEntity form;
  final ValueChanged<Object?> onChanged;
  final bool enabled;
  final AutovalidateMode autovalidateMode;
  final String? Function(Object?)? validator;

  @override
  State<_ImagesFieldControl> createState() => _ImagesFieldControlState();
}

class _ImagesFieldControlState extends State<_ImagesFieldControl> {
  _ImageSourceSession? _session;
  bool _picking = false;
  int _pickRevision = 0;

  FormBuilderFieldState<FormBuilderField<List<XFile>>, List<XFile>>?
  get _fieldState =>
      FormBuilder.of(context)?.fields[widget.field.name]
          as FormBuilderFieldState<FormBuilderField<List<XFile>>, List<XFile>>?;

  bool get _editable =>
      widget.enabled && !widget.field.hidden && !widget.field.readOnly;

  @override
  void initState() {
    super.initState();
    _primeCurrentFileSizes();
  }

  @override
  void didUpdateWidget(covariant _ImagesFieldControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editable ||
        !identical(oldWidget.form, widget.form) ||
        oldWidget.field.source != widget.field.source ||
        oldWidget.field.picker != widget.field.picker ||
        oldWidget.field.maxSize != widget.field.maxSize ||
        oldWidget.field.maxImages != widget.field.maxImages) {
      _pickRevision++;
      _cancelSession();
    }
    _primeCurrentFileSizes();
  }

  void _primeCurrentFileSizes() {
    if (widget.field.maxSize == null) return;
    final files = widget.field.inputFor(widget.form).value;
    if (files == null || files.isEmpty) return;
    final unresolved = files
        .where((file) => _resolvedFileSizes[file] == null)
        .toList();
    if (unresolved.isEmpty) return;
    _resolveAndRevalidate(unresolved);
  }

  Future<void> _resolveAndRevalidate(List<XFile> files) async {
    var exceeded = false;
    final maxBytes = widget.field.maxSize;
    for (final file in files) {
      final length = await _tryReadFileSize(file);
      if (maxBytes != null && length != null && length > maxBytes) {
        exceeded = true;
      }
    }
    if (!exceeded || !mounted) return;
    final state = _fieldState;
    if (state != null &&
        state.mounted &&
        (widget.autovalidateMode != AutovalidateMode.disabled ||
            state.hasError)) {
      state.validate(focusOnInvalid: false);
    }
  }

  void _cancelSession() {
    final session = _session;
    if (session == null) return;
    _session = null;
    session.cancel();
  }

  Future<ImageSource?> _resolveSource() async {
    final configured = widget.field.source;
    if (configured != null) return configured;
    final navigator = Navigator.of(context);
    final route = _buildSourceSheetRoute(
      context: context,
      navigator: navigator,
      label: widget.field.effectiveLabelText,
    );
    final session = _ImageSourceSession(navigator: navigator, route: route);
    _session = session;
    final chosen = await navigator.push(route);
    if (!identical(_session, session)) return null;
    _session = null;
    return chosen;
  }

  Future<void> _pick(
    FormBuilderFieldState<FormBuilderField<List<XFile>>, List<XFile>> state,
  ) async {
    if (!_editable || _picking || _session != null) return;
    final existing = state.value ?? const <XFile>[];
    final maxImages = widget.field.maxImages;
    if (maxImages != null && existing.length >= maxImages) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final revision = ++_pickRevision;
    final initialValue = state.value;
    bool isCurrent() =>
        mounted &&
        state.mounted &&
        _editable &&
        revision == _pickRevision &&
        identical(initialValue, state.value);

    _picking = true;
    try {
      final source = await _resolveSource();
      if (source == null || !isCurrent()) return;
      final current = state.value ?? const <XFile>[];
      final currentMax = widget.field.maxImages;
      final remaining = currentMax == null ? null : currentMax - current.length;
      if (remaining != null && remaining <= 0) return;

      final field = widget.field;
      final picker = field.picker ?? ImagePicker();
      List<XFile> picked;
      if (source == ImageSource.camera || remaining == 1) {
        final single = await picker.pickImage(
          source: source,
          maxWidth: field.maxWidth,
          maxHeight: field.maxHeight,
          imageQuality: field.imageQuality,
          preferredCameraDevice: field.preferredCameraDevice,
          requestFullMetadata: field.requestFullMetadata,
        );
        picked = single == null ? const <XFile>[] : <XFile>[single];
      } else {
        final multi = await picker.pickMultiImage(
          maxWidth: field.maxWidth,
          maxHeight: field.maxHeight,
          imageQuality: field.imageQuality,
          limit: remaining,
          requestFullMetadata: field.requestFullMetadata,
        );
        picked = remaining != null && multi.length > remaining
            ? multi.sublist(0, remaining)
            : multi;
      }
      if (picked.isEmpty || !isCurrent()) return;
      final maxBytes = widget.field.maxSize;
      if (maxBytes != null) {
        for (final file in picked) {
          final length = await _tryReadFileSize(file);
          if (!isCurrent()) return;
          if (length == null) {
            state.invalidate('Unable to read image size', shouldFocus: false);
            return;
          }
          if (length > maxBytes) {
            state.invalidate(
              _formatFileSizeError(
                length,
                maxBytes,
                widget.field.maxSizeErrorText,
              ),
              shouldFocus: false,
            );
            return;
          }
        }
      }
      state.didChange(List<XFile>.unmodifiable(<XFile>[...current, ...picked]));
    } finally {
      _picking = false;
    }
  }

  void _removeAt(
    FormBuilderFieldState<FormBuilderField<List<XFile>>, List<XFile>> state,
    int index,
  ) {
    if (!_editable) return;
    final current = state.value ?? const <XFile>[];
    if (index < 0 || index >= current.length) return;
    final next = List<XFile>.of(current)..removeAt(index);
    state.didChange(List<XFile>.unmodifiable(next));
  }

  void _clearAll(
    FormBuilderFieldState<FormBuilderField<List<XFile>>, List<XFile>> state,
  ) {
    if (!_editable) return;
    state.didChange(const <XFile>[]);
  }

  @override
  void dispose() {
    _cancelSession();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    return FormBuilderField<List<XFile>>(
      key: ValueKey(field.name),
      name: field.name,
      initialValue: field.inputFor(widget.form).value,
      validator:
          widget.validator ??
          (value) => field.validateValue(widget.form, value),
      onChanged: widget.onChanged,
      enabled: _editable,
      autovalidateMode: widget.autovalidateMode,
      builder: (fieldState) {
        final state =
            fieldState
                as FormBuilderFieldState<
                  FormBuilderField<List<XFile>>,
                  List<XFile>
                >;
        final items = state.value ?? const <XFile>[];
        final maxImages = field.maxImages;
        final canAdd =
            state.enabled && (maxImages == null || items.length < maxImages);
        final showClearAll =
            field.clearable &&
            state.enabled &&
            (items.length > 1 || (items.isNotEmpty && state.hasError));

        return InputDecorator(
          decoration: field.effectiveDecoration.copyWith(
            enabled: state.enabled,
            errorText: state.errorText,
          ),
          isEmpty: items.isEmpty,
          child: items.isEmpty
              ? SizedBox(
                  height: field.previewHeight,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: ValueKey('${field.name}_pick'),
                            onTap: canAdd ? () => _pick(state) : null,
                            child:
                                field.placeholder ??
                                _EmptyImagePlaceholder(
                                  label: 'Tap to select images',
                                  enabled: widget.enabled,
                                ),
                          ),
                        ),
                      ),
                      if (field.clearable && state.enabled && state.hasError)
                        Positioned(
                          top: 6,
                          right: 6,
                          child: IconButton.filledTonal(
                            key: ValueKey('${field.name}_clear'),
                            tooltip: 'Clear images',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _clearAll(state),
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ),
                    ],
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (showClearAll)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          key: ValueKey('${field.name}_clear'),
                          onPressed: () => _clearAll(state),
                          child: const Text('Clear'),
                        ),
                      ),
                    SizedBox(
                      height: field.previewHeight,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: items.length + (canAdd ? 1 : 0),
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          if (index == items.length) {
                            return SizedBox(
                              width: field.previewHeight,
                              height: field.previewHeight,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Material(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                                  child: InkWell(
                                    key: ValueKey('${field.name}_add'),
                                    onTap: () => _pick(state),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_photo_alternate_outlined,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary,
                                        ),
                                        const SizedBox(height: 4),
                                        const Text('Add'),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }
                          final item = items[index];
                          return SizedBox(
                            width: field.previewHeight,
                            height: field.previewHeight,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: _XFileThumbnail(
                                    file: item,
                                    fit: field.fit,
                                  ),
                                ),
                                if (state.enabled)
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: IconButton.filledTonal(
                                      key: ValueKey(
                                        '${field.name}_remove_$index',
                                      ),
                                      tooltip: 'Remove image',
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => _removeAt(state, index),
                                      icon: const Icon(Icons.close, size: 16),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _ImageSourceSession {
  const _ImageSourceSession({required this.navigator, required this.route});

  final NavigatorState navigator;
  final ModalBottomSheetRoute<ImageSource> route;

  void cancel() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (navigator.mounted && route.isActive) {
        navigator.removeRoute(route);
      }
    });
  }
}

ModalBottomSheetRoute<ImageSource> _buildSourceSheetRoute({
  required BuildContext context,
  required NavigatorState navigator,
  required String label,
}) => ModalBottomSheetRoute<ImageSource>(
  isScrollControlled: false,
  useSafeArea: true,
  capturedThemes: InheritedTheme.capture(from: context, to: navigator.context),
  barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
  builder: (sheetContext) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: Text(
            label,
            style: Theme.of(sheetContext).textTheme.titleMedium,
          ),
        ),
        ListTile(
          leading: const Icon(Icons.photo_camera_outlined),
          title: const Text('Camera'),
          onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
        ),
        ListTile(
          leading: const Icon(Icons.photo_library_outlined),
          title: const Text('Gallery'),
          onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
        ),
      ],
    ),
  ),
);

class _EmptyImagePlaceholder extends StatelessWidget {
  const _EmptyImagePlaceholder({required this.label, required this.enabled});

  final String label;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final foreground = enabled
        ? colorScheme.onSurfaceVariant
        : colorScheme.onSurface.withValues(alpha: 0.38);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(
          alpha: enabled ? 0.5 : 0.25,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 32,
              color: foreground,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}

class _XFileThumbnail extends StatefulWidget {
  const _XFileThumbnail({required this.file, required this.fit});

  final XFile file;
  final BoxFit fit;

  @override
  State<_XFileThumbnail> createState() => _XFileThumbnailState();
}

class _XFileThumbnailState extends State<_XFileThumbnail> {
  late Future<Uint8List> _bytesFuture;

  @override
  void initState() {
    super.initState();
    _bytesFuture = widget.file.readAsBytes();
  }

  @override
  void didUpdateWidget(covariant _XFileThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.file, widget.file)) {
      _bytesFuture = widget.file.readAsBytes();
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: _bytesFuture,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      }
      final bytes = snapshot.data;
      if (snapshot.hasError || bytes == null || bytes.isEmpty) {
        return _XFileFallbackTile(name: _displayFileName(widget.file));
      }
      return Image.memory(
        bytes,
        fit: widget.fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) =>
            _XFileFallbackTile(name: _displayFileName(widget.file)),
      );
    },
  );
}

class _XFileFallbackTile extends StatelessWidget {
  const _XFileFallbackTile({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.image_outlined, color: colorScheme.onSurfaceVariant),
            if (name.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _displayFileName(XFile file) {
  if (file.name.isNotEmpty) return file.name;
  final segments = file.path.split(RegExp(r'[\\/]'));
  return segments.isEmpty ? '' : segments.last;
}

Future<int?> _tryReadFileSize(XFile file) async {
  final cached = _resolvedFileSizes[file];
  if (cached != null) return cached;
  try {
    final size = await file.length();
    _resolvedFileSizes[file] = size;
    return size;
  } catch (_) {
    return null;
  }
}

void _checkImageOptions({
  required double previewHeight,
  required double? maxWidth,
  required double? maxHeight,
  required int? imageQuality,
  required int? maxSize,
  int? maxImages,
}) {
  if (!previewHeight.isFinite || previewHeight <= 0) {
    throw ArgumentError.value(
      previewHeight,
      'previewHeight',
      'Must be finite and > 0',
    );
  }
  if (maxWidth != null && (!maxWidth.isFinite || maxWidth < 0)) {
    throw ArgumentError.value(maxWidth, 'maxWidth', 'Must be finite and >= 0');
  }
  if (maxHeight != null && (!maxHeight.isFinite || maxHeight < 0)) {
    throw ArgumentError.value(
      maxHeight,
      'maxHeight',
      'Must be finite and >= 0',
    );
  }
  if (imageQuality != null && (imageQuality < 0 || imageQuality > 100)) {
    throw ArgumentError.value(
      imageQuality,
      'imageQuality',
      'Must be between 0 and 100',
    );
  }
  if (maxSize != null && maxSize <= 0) {
    throw ArgumentError.value(maxSize, 'maxSize', 'Must be > 0');
  }
  if (maxImages != null && maxImages < 1) {
    throw ArgumentError.value(maxImages, 'maxImages', 'Must be >= 1');
  }
}
