import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:form_builder_z/form_builder_z.dart';
import 'package:form_builder_z/src/file_byte_length.dart';
import 'package:material_ui/material_ui.dart';

final class _ThrowingLengthPlatformFile extends PlatformFile {
  _ThrowingLengthPlatformFile(this.name);

  @override
  final String name;

  @override
  Uri get uri => Uri.parse('blob:https://example.test/$name');

  @override
  XFile get xFile => throw UnsupportedError('No conversion needed');

  @override
  int? lengthSync() => throw StateError('disk error');

  @override
  Future<int?> length() async => null;

  @override
  Future<Uint8List> readAsBytes() => throw UnsupportedError('Unexpected read');

  @override
  Stream<Uint8List> readAsByteStream() =>
      throw UnsupportedError('Unexpected read');
}

void main() {
  setUpAll(() => FormBuilderZLocalizations.load(const Locale('en')));

  group('FileSizeValidator', () {
    test('reports actual file size instead of 0 B', () {
      const validator = FileSizeValidator(1024);
      final bytes = Uint8List(2048);
      final error = validator.validate(bytes);
      expect(error, isNotNull);
      expect(error, contains('2 KiB'));
      expect(error, contains('1 KiB'));
      expect(error, isNot(contains('0 B')));
    });

    test('defaults checkNullOrEmpty to false and accepts null/empty', () {
      const validator = FileSizeValidator(1024);
      expect(validator.checkNullOrEmpty, isFalse);
      expect(validator.validate(null), isNull);
      expect(validator.validate(Uint8List(0)), isNull);
    });

    test('clamps formatBytes for very large values without RangeError', () {
      const validator = FileSizeValidator(1024);
      const onePiB = 1024 * 1024 * 1024 * 1024 * 1024;
      expect(validator.formatBytes(onePiB), '1,024 TiB');
      expect(validator.formatBytes(onePiB * 2), '2,048 TiB');
    });
  });

  group('IbanValidator', () {
    test('returns errorText instead of throwing on non-alphanumeric input', () {
      const validator = IbanValidator(errorText: 'Invalid IBAN');
      expect(validator.validate('DE89-3704-0044-0532'), 'Invalid IBAN');
      expect(validator.validate('DE89!370400440532'), 'Invalid IBAN');
    });

    test('accepts a valid IBAN with spaces', () {
      const validator = IbanValidator();
      expect(validator.validate('DE89 3704 0044 0532 0130 00'), isNull);
    });
  });

  group('FormFieldValidatorExtensions.log', () {
    test('logs and preserves receiver validation result', () {
      final logs = <String>[];
      final validator = FormBuilderValidators.required<String>(
        errorText: 'Required',
      ).log(log: (value) {
        final message = 'value=$value';
        logs.add(message);
        return message;
      });

      expect(validator(''), 'Required');
      expect(validator('ok'), isNull);
      expect(logs, ['value=', 'value=ok']);
    });
  });

  group('CreditCardExpirationDateValidator', () {
    test('uses creditCardExpiredErrorText for expired cards', () {
      const validator = CreditCardExpirationDateValidator();
      expect(
        validator.validate('01/20'),
        FormBuilderZLocalizations.current.creditCardExpiredErrorText,
      );
    });

    test('allows custom regex without crashing on non-MM/YY input', () {
      final validator = CreditCardExpirationDateValidator(
        regex: RegExp(r'.*'),
        errorText: 'Bad date',
      );
      expect(validator.validate('invalid'), 'Bad date');
      expect(validator.validate('12/ab'), 'Bad date');
      expect(validator.isNotExpiredCreditCardDate('invalid'), isFalse);
    });

    test('allows year 00 when checkForExpiration is false', () {
      const validator = CreditCardExpirationDateValidator(
        checkForExpiration: false,
      );
      expect(validator.validate('12/00'), isNull);
    });
  });

  group('CurrencyTextInputFormatter', () {
    test('round-trips Swiss locale apostrophe group separator', () {
      final chf = FormInputFormatters.currency(currency: 'CHF', locale: 'de_CH');
      final formatted = chf.formatAmount(1234.5);
      expect(chf.parseAmount(formatted), 1234.5);
    });
  });

  group('fileByteLength', () {
    test('handles PlatformFile whose lengthSync throws synchronously', () async {
      final file = _ThrowingLengthPlatformFile('broken.bin');
      final length = fileByteLength(file);
      await length.pending;
      expect(length.complete, isTrue);
      expect(length.bytes, isNull);
    });
  });
}
