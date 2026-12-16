import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_z/form_builder_z.dart';
import 'package:material_ui/material_ui.dart';

import 'form_widget_test.dart' show TestFormWidget, enter, host;
import 'formatted_fields_test.dart' show FormattedForm;

final class _File extends PlatformFile {
  _File(this.name, {this.size, this.readLength});

  @override
  final String name;
  final int? size;
  final Future<int?>? readLength;
  int lengthCalls = 0;

  @override
  Uri get uri => Uri.parse('blob:https://example.test/$name');

  @override
  XFile get xFile => throw UnsupportedError('No conversion needed');

  @override
  int? lengthSync() => size;

  @override
  Future<int?> length() async {
    lengthCalls++;
    return await readLength;
  }

  @override
  Future<Uint8List> readAsBytes() => throw UnsupportedError('Unexpected read');

  @override
  Stream<Uint8List> readAsByteStream() =>
      throw UnsupportedError('Unexpected read');
}

class _Picker extends FilePickerPlatform {
  Future<PlatformFile?>? single;
  List<PlatformFile> batch = [];
  final calls = <(bool, FileType, List<String>?)>[];

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    calls.add((false, type, allowedExtensions));
    return await single;
  }

  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    calls.add((true, type, allowedExtensions));
    return batch;
  }
}

Future<void> _tap(WidgetTester tester, String target) async {
  final button = find.byKey(ValueKey(target));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  const document = PlatformFileInput.pure(field: 'document');
  const attachments = PlatformFileListInput.pure(field: 'attachments');
  late _Picker picker;

  setUp(() {
    final original = FilePickerPlatform.instance;
    picker = _Picker();
    FilePickerPlatform.instance = picker;
    addTearDown(() => FilePickerPlatform.instance = original);
  });

  for (final (input, field, multiple) in <(InputEntity, Field, bool)>[
    (document, Field.file(document, maxSize: 10), false),
    (attachments, Field.files(attachments, maxSize: 10), true),
  ]) {
    testWidgets('final ${input.field} submits only accepted files', (
      tester,
    ) async {
      const first = InputEntity<String>.pure(field: 'first');
      final form = FormattedForm([first, input]);
      final submissions = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            declarations: [Field.text(first), field],
            onSubmit: submissions.add,
          ),
        ),
      );
      await enter(tester, 'first', 'draft');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();

      expect(picker.calls, [(multiple, FileType.any, null)]);
      expect(form.values[input.field], isNull);
      expect(submissions, isEmpty);

      final oversized = _File('large.txt', size: 11);
      picker.single = Future.value(oversized);
      picker.batch = [oversized];
      await _tap(tester, '${input.field}_pick');
      expect(form.values[input.field], isNull);
      expect(submissions, isEmpty);

      final accepted = _File('valid.txt', size: 10);
      picker.single = Future.value(accepted);
      picker.batch = [accepted];
      await _tap(tester, '${input.field}_pick');
      expect(submissions.single[input.field], multiple ? [accepted] : accepted);
    });
  }

  testWidgets('final file waits for model size validation before submitting', (
    tester,
  ) async {
    const input = PlatformFileInput.pure(
      field: 'document',
      validators: [PlatformFileSizeValidator(10)],
    );
    final form = FormattedForm([input]);
    final length = Completer<int?>();
    final file = _File('pending.txt', readLength: length.future);
    picker.single = Future.value(file);
    final submissions = <Map<String, dynamic>>[];
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [Field.file(input)],
          onSubmit: submissions.add,
        ),
      ),
    );
    await _tap(tester, 'document_pick');
    expect(form.values['document'], same(file));
    expect(submissions, isEmpty);

    length.complete(10);
    await tester.pumpAndSettle();
    expect(submissions.single['document'], same(file));
    expect(file.lengthCalls, 1);
  });

  test(
    'PlatformFile size validators use metadata or await a single size lookup',
    () async {
      const single = PlatformFileSizeValidator(10, errorText: 'Too large');
      const multiple = PlatformFileListSizeValidator(
        10,
        errorText: 'Too large',
      );
      final boundary = _File('boundary.txt', size: 10);
      final oversized = _File('oversized.txt', readLength: Future.value(11));
      final unknown = _File('unknown.txt');
      expect(single.validate(boundary), isNull);
      expect(boundary.lengthCalls, 0);
      expect(await multiple.validateAsync([boundary, oversized]), 'Too large');
      expect(single.validate(oversized), 'Too large');
      expect(oversized.lengthCalls, 1);
      expect(
        await single.validateAsync(unknown),
        'Unable to determine file size',
      );
    },
  );

  test('PlatformFile size ranges enforce optional exclusive bounds', () async {
    const range = PlatformFileSizeValidator.range(
      minSize: 10,
      maxSize: 20,
      errorText: 'Outside range',
    );
    for (final size in [9, 10, 15, 20, 21]) {
      final file = _File('range.txt', size: size);
      expect(
        await range.validateAsync(file),
        size == 15 ? isNull : 'Outside range',
        reason: '$size bytes',
      );
    }

    const minOnly = PlatformFileSizeValidator.range(minSize: 10);
    const maxOnly = PlatformFileSizeValidator.range(maxSize: 20);
    const required = PlatformFileSizeValidator.range(checkNullOrEmpty: true);
    const unbounded = PlatformFileSizeValidator.range();
    final file = _File('range.txt', size: 15);
    expect(await minOnly.validateAsync(file), isNull);
    expect(await maxOnly.validateAsync(file), isNull);
    expect(
      await minOnly.validateAsync(_File('range.txt', size: 10)),
      'File size must be greater than 10 B.',
    );
    expect(
      await maxOnly.validateAsync(_File('range.txt', size: 20)),
      isNotNull,
    );
    expect(range.validate(null), isNull);
    expect(required.validate(null), isNotNull);
    final unknown = _File('unbounded.txt');
    expect(await unbounded.validateAsync(unknown), isNull);
    expect(unknown.lengthCalls, 0);
  });

  testWidgets(
    'model PlatformFile validator refreshes after a pending size lookup',
    (tester) async {
      final length = Completer<int?>();
      final file = _File('attachment.txt', readLength: length.future);
      final input = PlatformFileListInput.pure(
        field: 'attachments',
        value: [file],
        validators: const [PlatformFileListSizeValidator(10)],
      );
      final form = FormattedForm([input]);
      final key = GlobalKey<FormWidgetState>();
      await tester.pumpWidget(
        host(
          TestFormWidget(
            key: key,
            form: form,
            declarations: [Field.files(input)],
          ),
        ),
      );
      expect(key.currentState!.saveAndValidate(), isFalse);
      expect(key.currentState!.errors, {'attachments': 'Checking file size…'});
      await tester.pumpAndSettle();
      length.complete(10);
      await tester.pumpAndSettle();
      expect(key.currentState!.errors, isEmpty);
      expect(key.currentState!.saveAndValidate(), isTrue);
      await tester.pumpAndSettle();
    },
  );

  test(
    'inputs preserve validators and options are validated at declaration',
    () {
      const first = PlatformFileInput.pure(
        field: 'document',
        validators: [RequiredValidator()],
      );
      const second = PlatformFileListInput.pure(
        field: 'attachments',
        validators: [RequiredValidator()],
      );
      final file = _File('report.pdf');
      expect(first.dirty(value: file).validators, same(first.validators));
      expect(second.dirty(value: [file]).validators, same(second.validators));
      expect(() => Field.file(document, maxSize: 0), throwsArgumentError);
      expect(() => Field.files(attachments, maxFiles: 0), throwsArgumentError);
      expect(
        () => Field.file(document, type: FileType.custom),
        throwsArgumentError,
      );
      expect(
        () => Field.files(attachments, allowedExtensions: ['pdf']),
        throwsArgumentError,
      );
    },
  );

  testWidgets(
    'model PlatformFile size range blocks submission after a pending lookup',
    (tester) async {
      final length = Completer<int?>();
      final file = _File('attachment.txt', readLength: length.future);
      final input = PlatformFileInput.pure(
        field: 'attachments',
        value: file,
        validators: const [
          PlatformFileSizeValidator.range(minSize: 10, errorText: 'Too small'),
        ],
      );
      final form = FormattedForm([input]);
      final key = GlobalKey<FormWidgetState>();
      await tester.pumpWidget(
        host(
          TestFormWidget(
            key: key,
            form: form,
            declarations: [Field.file(input)],
          ),
        ),
      );
      expect(key.currentState!.saveAndValidate(), isFalse);
      expect(key.currentState!.errors, {'attachments': 'Checking file size…'});
      await tester.pumpAndSettle();
      length.complete(10);
      await tester.pumpAndSettle();
      expect(key.currentState!.errors, {'attachments': 'Too small'});
      expect(key.currentState!.saveAndValidate(), isFalse);
      expect(file.lengthCalls, 1);
      await tester.pumpAndSettle();
    },
  );

  test(
    'inputs preserve validators and options are validated at declaration',
    () {
      const first = PlatformFileInput.pure(
        field: 'document',
        validators: [RequiredValidator()],
      );
      const second = PlatformFileInput.pure(
        field: 'attachments',
        validators: [RequiredValidator()],
      );
      final file = _File('report.pdf');
      expect(first.dirty(value: file).validators, same(first.validators));
      expect(second.dirty(value: file).validators, same(second.validators));
      expect(() => Field.file(document, maxSize: 0), throwsArgumentError);
      expect(() => Field.files(attachments, maxFiles: 0), throwsArgumentError);
      expect(
        () => Field.file(document, type: FileType.custom),
        throwsArgumentError,
      );
      expect(
        () => Field.files(attachments, allowedExtensions: ['pdf']),
        throwsArgumentError,
      );
    },
  );

  testWidgets('single picks forward filters, replace, and clear the file', (
    tester,
  ) async {
    final form = FormattedForm([document]);
    final changed = <PlatformFile?>[];
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [
            Field.file(
              document,
              label: const LabelProps(
                name: 'Document',
                position: LabelPosition.outside,
              ),
              type: FileType.custom,
              allowedExtensions: ['pdf'],
              onChanged: changed.add,
            ),
          ],
        ),
      ),
    );
    await _tap(tester, 'document_pick');
    expect(form.isPure, isTrue);
    expect(form.saves, 0);
    final (multiple, type, extensions) = picker.calls.single;
    expect(multiple, isFalse);
    expect(type, FileType.custom);
    expect(extensions, ['pdf']);
    expect(find.text('Document'), findsOneWidget);

    final first = _File('first.pdf');
    final second = _File('second.pdf');
    picker.single = Future.value(first);
    await _tap(tester, 'document_pick');
    expect(find.text('first.pdf'), findsOneWidget);
    picker.single = Future.value(second);
    await _tap(tester, 'document_pick');
    expect(find.text('first.pdf'), findsNothing);
    expect(find.text('second.pdf'), findsOneWidget);
    expect(form.values['document'], same(second));
    await _tap(tester, 'document_clear');
    expect(form.values['document'], isNull);
    expect(changed, [first, second, null]);
    expect(first.lengthCalls + second.lengthCalls, 0);
  });

  testWidgets(
    'multiple picks append in order up to the limit and allow removal',
    (tester) async {
      final form = FormattedForm([attachments]);
      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            declarations: [
              Field.files(attachments, maxFiles: 3, clearable: false),
            ],
          ),
        ),
      );
      await _tap(tester, 'attachments_pick');
      expect(form.isPure, isTrue);
      expect(picker.calls.single, (true, FileType.any, null));

      final a = _File('a.txt');
      final b = _File('b.txt');
      final c = _File('c.txt');
      picker.batch = [a];
      await _tap(tester, 'attachments_pick');
      picker.batch = [b, c, _File('excess.txt')];
      await _tap(tester, 'attachments_pick');
      expect(form.values['attachments'], [a, b, c]);
      expect(find.text('excess.txt'), findsNothing);
      expect(
        tester
            .widget<TextButton>(find.byKey(const ValueKey('attachments_pick')))
            .onPressed,
        isNull,
      );
      expect(find.byKey(const ValueKey('attachments_clear')), findsNothing);
      await _tap(tester, 'attachments_remove_1');
      expect(form.values['attachments'], [a, c]);
      await _tap(tester, 'attachments_remove_1');
      await _tap(tester, 'attachments_remove_0');
      expect(form.values['attachments'], isEmpty);
    },
  );

  testWidgets(
    'size rejection preserves the value and blocks submission until corrected',
    (tester) async {
      final initial = _File('initial.pdf', size: 1024);
      final form = FormattedForm([
        PlatformFileInput.pure(field: 'document', value: initial),
      ]);
      final key = GlobalKey<FormWidgetState>();
      final submissions = <Map<String, dynamic>>[];
      Map<String, String>? failure;
      await tester.pumpWidget(
        host(
          TestFormWidget(
            key: key,
            form: form,
            onFailure: (errors) => failure = errors,
            onSubmit: (values) async => submissions.add(values),
            declarations: [Field.file(document, maxSize: 1024)],
          ),
        ),
      );
      expect(form.isPure, isTrue);
      picker.single = Future.value(_File('large.pdf', size: 2048));
      await _tap(tester, 'document_pick');
      expect(form.values['document'], same(initial));
      expect(form.saves, 0);
      final expected = FormBuilderZLocalizations().fileSizeErrorText(
        '2 KiB',
        '1 KiB',
      );
      expect(key.currentState!.errors, {'document': expected});
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(failure, {'document': expected});
      expect(submissions, isEmpty);

      final unreadable = _File('unknown.pdf');
      picker.single = Future.value(unreadable);
      await _tap(tester, 'document_pick');
      expect(unreadable.lengthCalls, 1);
      expect(form.values['document'], same(initial));
      expect(find.text('Unable to determine file size'), findsOneWidget);

      final replacement = _File('empty.pdf', readLength: Future.value(0));
      picker.single = Future.value(replacement);
      await _tap(tester, 'document_pick');
      expect(key.currentState!.errors, isEmpty);
      expect(submissions.single['document'], same(replacement));
    },
  );

  testWidgets(
    'multiple picks reject a whole batch and Clear dismisses the error',
    (tester) async {
      final form = FormattedForm([attachments]);
      final key = GlobalKey<FormWidgetState>();
      await tester.pumpWidget(
        host(
          TestFormWidget(
            key: key,
            form: form,
            declarations: [
              Field.files(
                attachments,
                maxSize: 5,
                maxSizeErrorText: 'Too large',
              ),
            ],
          ),
        ),
      );
      picker.batch = [_File('small.txt', size: 5), _File('large.txt', size: 6)];
      await _tap(tester, 'attachments_pick');
      expect(form.values['attachments'], isNull);
      expect(form.isPure, isTrue);
      expect(find.text('Too large'), findsOneWidget);
      expect(key.currentState!.saveAndValidate(), isFalse);
      await tester.pumpAndSettle();
      await _tap(tester, 'attachments_clear');
      expect(form.values['attachments'], isEmpty);
      expect(key.currentState!.saveAndValidate(), isTrue);
      await tester.pumpAndSettle();
    },
  );

  testWidgets('initial and externally patched file sizes are validated', (
    tester,
  ) async {
    final length = Completer<int?>();
    final pending = _File('initial.pdf', readLength: length.future);
    final form = FormattedForm([
      PlatformFileInput.pure(field: 'document', value: pending),
      attachments,
    ]);
    final key = GlobalKey<FormWidgetState>();
    Widget app() => host(
      TestFormWidget(
        key: key,
        form: form,
        declarations: [
          Field.file(
            document,
            maxSize: 5,
            maxSizeErrorText: 'Document too large',
          ),
          Field.files(
            attachments,
            maxSize: 5,
            maxSizeErrorText: 'Attachment too large',
          ),
        ],
      ),
    );

    await tester.pumpWidget(app());
    expect(form.isPure, isTrue);
    expect(key.currentState!.saveAndValidate(), isFalse);
    expect(key.currentState!.errors, {'document': 'Checking file size…'});
    length.complete(6);
    await tester.pumpAndSettle();
    expect(find.text('Document too large'), findsOneWidget);
    expect(pending.lengthCalls, 1);

    form.save({
      'document': null,
      'attachments': [_File('patched.txt', size: 6)],
    });
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(key.currentState!.saveAndValidate(), isFalse);
    expect(key.currentState!.errors, {'attachments': 'Attachment too large'});
    await tester.pumpAndSettle();
  });

  testWidgets('required validation reaches the generated form', (tester) async {
    const requiredFile = PlatformFileInput.pure(
      field: 'document',
      validators: [RequiredValidator(errorText: 'Select a document')],
    );
    const requiredFiles = PlatformFileListInput.pure(
      field: 'attachments',
      value: [],
      validators: [RequiredValidator(errorText: 'Select an attachment')],
    );
    final form = FormattedForm([requiredFile, requiredFiles]);
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(
      host(
        TestFormWidget(
          key: key,
          form: form,
          declarations: [Field.file(document), Field.files(attachments)],
        ),
      ),
    );
    expect(key.currentState!.saveAndValidate(), isFalse);
    expect(key.currentState!.errors, {
      'document': 'Select a document',
      'attachments': 'Select an attachment',
    });
    await tester.pumpAndSettle();
  });

  testWidgets('picker failures surface as field errors', (tester) async {
    final form = FormattedForm([document]);
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(
      host(
        TestFormWidget(
          key: key,
          form: form,
          declarations: [Field.file(document)],
        ),
      ),
    );
    final pending = Completer<PlatformFile?>();
    picker.single = pending.future;
    await _tap(tester, 'document_pick');
    pending.completeError(PlatformException(code: 'unavailable'));
    await tester.pumpAndSettle();
    expect(key.currentState!.errors['document'], 'Unable to select files');
    expect(form.isPure, isTrue);
    expect(key.currentState!.saveAndValidate(), isFalse);
    await tester.pumpAndSettle();
    await _tap(tester, 'document_clear');
    expect(key.currentState!.errors, isEmpty);
  });

  testWidgets(
    'pending results are discarded after disabling, hiding, or rebinding',
    (tester) async {
      final form = FormattedForm([document]);
      final replacement = FormattedForm([document]);
      Widget app({
        bool enabled = true,
        bool hidden = false,
        bool readOnly = false,
        bool rebind = false,
      }) => host(
        TestFormWidget(
          form: rebind ? replacement : form,
          enabled: enabled,
          declarations: [
            Field.file(document, hidden: hidden, readOnly: readOnly),
          ],
        ),
      );
      for (final blocked in [
        app(enabled: false),
        app(hidden: true),
        app(readOnly: true),
        app(rebind: true),
      ]) {
        final pending = Completer<PlatformFile?>();
        picker.single = pending.future;
        await tester.pumpWidget(app());
        final before = picker.calls.length;
        await _tap(tester, 'document_pick');
        await _tap(tester, 'document_pick');
        expect(picker.calls.length, before + 1);
        await tester.pumpWidget(blocked);
        await tester.pumpWidget(app());
        pending.complete(_File('stale.txt'));
        await tester.pumpAndSettle();
        expect(form.saves, 0);
        expect(replacement.saves, 0);
      }
    },
  );

  testWidgets('editing during the size check prevents a stale commit', (
    tester,
  ) async {
    final original = _File('initial.pdf', size: 5);
    final length = Completer<int?>();
    picker.single = Future.value(
      _File('replacement.pdf', readLength: length.future),
    );
    final form = FormattedForm([
      PlatformFileInput.pure(field: 'document', value: original),
    ]);
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [Field.file(document, maxSize: 5)],
        ),
      ),
    );
    await _tap(tester, 'document_pick');
    await _tap(tester, 'document_clear');
    length.complete(5);
    await tester.pumpAndSettle();
    expect(form.values['document'], isNull);
    expect(form.saves, 1);
  });
}
