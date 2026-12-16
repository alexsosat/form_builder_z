import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_z/form_builder_z.dart';
import 'package:material_ui/material_ui.dart';

import 'form_widget_test.dart' show TestFormWidget, enter, host;
import 'formatted_fields_test.dart' show FormattedForm;

class _Picker extends ImagePicker {
  Future<XFile?>? single;
  List<XFile> batch = [];
  final sources = <ImageSource>[];
  final limits = <int?>[];

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async {
    sources.add(source);
    return await single;
  }

  @override
  Future<List<XFile>> pickMultiImage({
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    int? limit,
    bool requestFullMetadata = true,
  }) async {
    limits.add(limit);
    return batch;
  }
}

XFile _photo(String name, {int? length}) => XFile.fromData(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAACklEQVR4nGNgAAIAAAUA'
    'AYehTtQAAAAASUVORK5CYII=',
  ),
  name: name,
  length: length,
);

Future<void> _tap(WidgetTester tester, String target) async {
  final finder = find.byKey(ValueKey(target));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final multiple in [false, true]) {
    testWidgets(
      'final ${multiple ? 'gallery' : 'image'} submits only accepted images',
      (tester) async {
        const first = InputEntity<String>.pure(field: 'first');
        const avatar = XFileInput.pure(field: 'avatar');
        const gallery = XFileListInput.pure(field: 'gallery');
        final InputEntity input = multiple ? gallery : avatar;
        final picker = _Picker();
        final field = multiple
            ? Field.images(gallery, source: ImageSource.gallery, picker: picker)
            : Field.image(avatar, source: ImageSource.gallery, picker: picker);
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

        expect(picker.sources, multiple ? isEmpty : [ImageSource.gallery]);
        expect(picker.limits, multiple ? [null] : isEmpty);
        expect(form.values[input.field], isNull);
        expect(submissions, isEmpty);

        final accepted = _photo('image.png');
        picker.single = Future.value(accepted);
        picker.batch = [accepted];
        await _tap(tester, '${input.field}_pick');
        expect(
          submissions.single[input.field],
          multiple ? [accepted] : accepted,
        );
      },
    );
  }

  test(
    'XFile size validators await byte counts and enforce per-image limits',
    () async {
      final boundary = _photo('boundary.png', length: 100);
      final oversized = _photo('oversized.png', length: 101);
      const single = XFileSizeValidator(100, errorText: 'Image too large');
      const multiple = XFileListSizeValidator(
        100,
        errorText: 'Image too large',
      );
      expect(single.validate(null), isNull);
      expect(multiple.validate([]), isNull);
      expect(await single.validateAsync(boundary), isNull);
      expect(await multiple.validateAsync([boundary, boundary]), isNull);
      expect(
        await multiple.validateAsync([boundary, oversized]),
        'Image too large',
      );
      expect(single.validate(oversized), 'Image too large');
    },
  );

  test('XFile size ranges enforce optional exclusive bounds', () async {
    const range = XFileSizeValidator.range(
      minSize: 10,
      maxSize: 20,
      errorText: 'Outside range',
    );
    for (final size in [9, 10, 15, 20, 21]) {
      final file = _photo('range.png', length: size);
      expect(
        await range.validateAsync(file),
        size == 15 ? isNull : 'Outside range',
        reason: '$size bytes',
      );
    }

    const minOnly = XFileSizeValidator.range(minSize: 10);
    const maxOnly = XFileSizeValidator.range(maxSize: 20);
    const required = XFileSizeValidator.range(checkNullOrEmpty: true);
    const unbounded = XFileSizeValidator.range();
    final file = _photo('range.png', length: 15);
    expect(await minOnly.validateAsync(file), isNull);
    expect(await maxOnly.validateAsync(file), isNull);
    expect(
      await minOnly.validateAsync(_photo('range.png', length: 10)),
      'File size must be greater than 10 B.',
    );
    expect(
      await maxOnly.validateAsync(_photo('range.png', length: 20)),
      isNotNull,
    );
    expect(range.validate(null), isNull);
    expect(required.validate(null), isNotNull);
    expect(unbounded.validate(XFile('unread.png')), isNull);
  });

  testWidgets(
    'model XFile validator blocks submission without a picker limit',
    (tester) async {
      const input = XFileInput.pure(
        field: 'avatar',
        validators: [XFileSizeValidator(100, errorText: 'Image too large')],
      );
      final form = FormattedForm([input]);
      final picker = _Picker()
        ..single = Future.value(_photo('large.png', length: 101));
      final key = GlobalKey<FormWidgetState>();
      await tester.pumpWidget(
        host(
          TestFormWidget(
            key: key,
            form: form,
            declarations: [
              Field.image(input, source: ImageSource.gallery, picker: picker),
            ],
          ),
        ),
      );
      await _tap(tester, 'avatar_pick');
      expect(key.currentState!.saveAndValidate(), isFalse);
      expect(key.currentState!.errors, {'avatar': 'Image too large'});
      await tester.pumpAndSettle();

      picker.single = Future.value(_photo('valid.png', length: 100));
      await _tap(tester, 'avatar_pick');
      expect(key.currentState!.saveAndValidate(), isTrue);
      await tester.pumpAndSettle();
    },
  );

  test('image inputs preserve validators and reject invalid size limits', () {
    const avatar = XFileInput.pure(
      field: 'avatar',
      validators: [RequiredValidator()],
    );
    const gallery = XFileListInput.pure(
      field: 'gallery',
      validators: [RequiredValidator()],
    );
    final file = _photo('one.png');
    expect(avatar.dirty(value: file).validators, same(avatar.validators));
    expect(gallery.dirty(value: [file]).validators, same(gallery.validators));
    expect(() => Field.image(avatar, maxSize: 0), throwsArgumentError);
    expect(() => Field.images(gallery, maxSize: -1), throwsArgumentError);
  });

  testWidgets(
    'single rejection preserves accepted file and blocks submission',
    (tester) async {
      final original = _photo('original.png');
      final large = _photo('large.png', length: 2048);
      final replacement = _photo('replacement.png');
      final picker = _Picker()..single = Future.value(large);
      final input = XFileInput.pure(field: 'avatar', value: original);
      final form = FormattedForm([input]);
      final key = GlobalKey<FormWidgetState>();
      Map<String, String>? failure;
      final submissions = <Map<String, dynamic>>[];
      await tester.pumpWidget(
        host(
          TestFormWidget(
            key: key,
            form: form,
            onFailure: (errors) => failure = errors,
            onSubmit: (values) async => submissions.add(values),
            declarations: [
              Field.image(
                input,
                picker: picker,
                source: ImageSource.gallery,
                maxSize: 1024,
                label: const LabelProps(name: 'Portrait'),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(form.isPure, isTrue);
      expect(find.text('Portrait'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      await _tap(tester, 'avatar_pick');
      expect(form.saves, 0);
      expect(form.values['avatar'], same(original));
      final message = FormBuilderZLocalizations().fileSizeErrorText(
        '2 KiB',
        '1 KiB',
      );
      expect(find.text(message), findsOneWidget);
      expect(key.currentState!.errors, {'avatar': message});
      expect(key.currentState!.saveAndValidate(), isFalse);
      expect(failure, {'avatar': message});
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(submissions, isEmpty);

      picker.single = Future.value(replacement);
      await _tap(tester, 'avatar_pick');
      expect(form.values['avatar'], same(replacement));
      expect(key.currentState!.errors, isEmpty);
      expect(submissions.single['avatar'], same(replacement));
      await _tap(tester, 'avatar_clear');
      expect(form.values['avatar'], isNull);
      expect(submissions, hasLength(1));
    },
  );

  testWidgets(
    'empty rejected pick can be cleared and platform cancellation is pure',
    (tester) async {
      const input = XFileInput.pure(field: 'avatar');
      final form = FormattedForm([input]);
      final picker = _Picker();
      final key = GlobalKey<FormWidgetState>();
      await tester.pumpWidget(
        host(
          TestFormWidget(
            key: key,
            form: form,
            declarations: [
              Field.image(
                input,
                picker: picker,
                source: ImageSource.camera,
                maxSize: 100,
                maxSizeErrorText: 'Too big',
              ),
            ],
          ),
        ),
      );
      await _tap(tester, 'avatar_pick');
      expect(form.isPure, isTrue);
      picker.single = Future.value(_photo('large.png', length: 101));
      await _tap(tester, 'avatar_pick');
      expect(find.text('Too big'), findsOneWidget);
      expect(form.isPure, isTrue);
      await _tap(tester, 'avatar_clear');
      expect(key.currentState!.saveAndValidate(), isTrue);
      expect(form.values['avatar'], isNull);
      expect(picker.sources, [ImageSource.camera, ImageSource.camera]);
    },
  );

  testWidgets(
    'gallery rejects whole batches, clamps limits and removes items',
    (tester) async {
      final a = _photo('a.png');
      final b = _photo('b.png');
      final c = _photo('c.png');
      final large = _photo('large.png', length: 2048);
      final picker = _Picker();
      final input = XFileListInput.pure(field: 'gallery', value: [a]);
      final form = FormattedForm([input]);
      final key = GlobalKey<FormWidgetState>();
      await tester.pumpWidget(
        host(
          TestFormWidget(
            key: key,
            form: form,
            declarations: [
              Field.images(
                input,
                source: ImageSource.gallery,
                picker: picker,
                maxImages: 3,
                maxSize: 1024,
                maxSizeErrorText: 'Too big',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, 'gallery_add');
      expect(form.isPure, isTrue);
      picker.batch = [b, large];
      await _tap(tester, 'gallery_add');
      expect(form.values['gallery'], [a]);
      expect(key.currentState!.saveAndValidate(), isFalse);
      await tester.pumpAndSettle();
      picker.batch = [b, c, large];
      await _tap(tester, 'gallery_add');
      expect(picker.limits, [2, 2, 2]);
      expect(form.values['gallery'], [a, b, c]);
      expect(key.currentState!.errors, isEmpty);
      expect(find.byKey(const ValueKey('gallery_add')), findsNothing);

      await _tap(tester, 'gallery_remove_1');
      expect(form.values['gallery'], [a, c]);
      picker.single = Future.value(b);
      await _tap(tester, 'gallery_add');
      expect(picker.sources, [ImageSource.gallery]);
      expect(form.values['gallery'], [a, c, b]);
      await _tap(tester, 'gallery_clear');
      expect(form.values['gallery'], isEmpty);
    },
  );

  testWidgets(
    'initial and patched oversized values are validated after reading',
    (tester) async {
      final large = _photo('large.png', length: 2048);
      final patched = _photo('patched.png', length: 4096);
      final first = XFileInput.pure(field: 'avatar', value: large);
      const second = XFileListInput.pure(field: 'gallery');
      final form = FormattedForm([first, second]);
      final key = GlobalKey<FormWidgetState>();
      Widget app() => host(
        TestFormWidget(
          key: key,
          form: form,
          declarations: [
            Field.image(
              first,
              maxSize: 1024,
              maxSizeErrorText: 'Avatar too big',
            ),
            Field.images(
              second,
              maxSize: 1024,
              maxSizeErrorText: 'Gallery too big',
            ),
          ],
        ),
      );

      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(form.isPure, isTrue);
      expect(key.currentState!.saveAndValidate(), isFalse);
      expect(key.currentState!.errors, {'avatar': 'Avatar too big'});
      form.save({
        'avatar': null,
        'gallery': [patched],
      });
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(key.currentState!.saveAndValidate(), isFalse);
      expect(key.currentState!.errors, {'gallery': 'Gallery too big'});
      await tester.pumpAndSettle();
    },
  );

  testWidgets('source sheet cancels and closes on changes to editability', (
    tester,
  ) async {
    const input = XFileInput.pure(field: 'avatar');
    final form = FormattedForm([input]);
    final picker = _Picker();
    Widget app({
      bool enabled = true,
      bool readOnly = false,
      bool hidden = false,
    }) => host(
      TestFormWidget(
        form: form,
        enabled: enabled,
        declarations: [
          Field.image(
            input,
            picker: picker,
            readOnly: readOnly,
            hidden: hidden,
          ),
        ],
      ),
    );
    await tester.pumpWidget(app());
    await _tap(tester, 'avatar_pick');
    expect(find.text('Camera'), findsOneWidget);
    expect(find.text('Gallery'), findsOneWidget);
    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();
    expect(picker.sources, [ImageSource.gallery]);
    expect(form.isPure, isTrue);

    await _tap(tester, 'avatar_pick');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(form.isPure, isTrue);

    await _tap(tester, 'avatar_pick');
    await tester.pumpWidget(app(readOnly: true));
    await tester.pumpAndSettle();
    expect(find.text('Camera'), findsNothing);
    final trigger = find.byKey(const ValueKey('avatar_pick'));
    expect(tester.widget<InkWell>(trigger).onTap, isNull);
    await tester.pumpWidget(app(enabled: false));
    expect(tester.widget<InkWell>(trigger).onTap, isNull);
    await tester.pumpWidget(app(hidden: true));
    expect(find.byKey(const ValueKey('avatar_pick')), findsNothing);
    expect(picker.sources, [ImageSource.gallery]);
  });

  testWidgets('a pending gallery pick cannot restore removed images', (
    tester,
  ) async {
    final pending = Completer<XFile?>();
    final picker = _Picker()..single = pending.future;
    final input = XFileListInput.pure(
      field: 'gallery',
      value: [_photo('a.png')],
    );
    final form = FormattedForm([input]);
    await tester.pumpWidget(
      host(
        TestFormWidget(
          form: form,
          declarations: [
            Field.images(
              input,
              picker: picker,
              maxImages: 2,
              source: ImageSource.gallery,
            ),
          ],
        ),
      ),
    );
    await _tap(tester, 'gallery_add');
    await _tap(tester, 'gallery_remove_0');
    expect(form.values['gallery'], isEmpty);
    pending.complete(_photo('late.png'));
    await tester.pumpAndSettle();
    expect(form.values['gallery'], isEmpty);
  });

  testWidgets(
    'dummy values render and clearable false hides the clear action',
    (tester) async {
      const input = XFileInput.pure(field: 'avatar');
      final dummy = _photo('dummy.png');
      final form = FormattedForm([input]);
      await tester.pumpWidget(
        host(
          TestFormWidget(
            form: form,
            useDummyValues: true,
            declarations: [
              Field.image(input, dummyValue: dummy, clearable: false),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(form.values['avatar'], same(dummy));
      expect(find.byType(Image), findsOneWidget);
      expect(find.byKey(const ValueKey('avatar_clear')), findsNothing);
    },
  );

  testWidgets('clearing a rejected empty gallery saves an empty list', (
    tester,
  ) async {
    const input = XFileListInput.pure(field: 'gallery');
    final picker = _Picker()..batch = [_photo('large.png', length: 2048)];
    final form = FormattedForm([input]);
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(
      host(
        TestFormWidget(
          key: key,
          form: form,
          declarations: [
            Field.images(
              input,
              picker: picker,
              source: ImageSource.gallery,
              maxSize: 1024,
              maxSizeErrorText: 'Too big',
            ),
          ],
        ),
      ),
    );
    await _tap(tester, 'gallery_pick');
    expect(form.values['gallery'], isNull);
    expect(key.currentState!.errors, {'gallery': 'Too big'});
    await _tap(tester, 'gallery_clear');
    expect(form.values['gallery'], isEmpty);
    expect(key.currentState!.saveAndValidate(), isTrue);
    await tester.pumpAndSettle();
  });

  testWidgets('required image fields reject missing values', (tester) async {
    const avatar = XFileInput.pure(
      field: 'avatar',
      validators: [RequiredValidator(errorText: 'Choose avatar')],
    );
    const gallery = XFileListInput.pure(
      field: 'gallery',
      value: [],
      validators: [RequiredValidator(errorText: 'Choose gallery')],
    );
    final key = GlobalKey<FormWidgetState>();
    await tester.pumpWidget(
      host(
        TestFormWidget(
          key: key,
          form: FormattedForm([avatar, gallery]),
          declarations: [Field.image(avatar), Field.images(gallery)],
        ),
      ),
    );
    expect(key.currentState!.saveAndValidate(), isFalse);
    expect(key.currentState!.errors, {
      'avatar': 'Choose avatar',
      'gallery': 'Choose gallery',
    });
    await tester.pumpAndSettle();
  });
}
