import 'package:flutter_test/flutter_test.dart';
import 'package:taxmate_au/core/redaction/redactor.dart';

void main() {
  const r = Redactor(userAbn: '51 824 753 556');

  test('masks labelled TFN', () {
    final out = r.redact('Tax file number: 123 456 782');
    expect(out.text, contains('[TFN-REDACTED]'));
    expect(out.text, isNot(contains('456')));
  });

  test('masks unlabelled checksum-valid TFN, keeps invalid 9-digit numbers', () {
    expect(r.redact('Ref 123 456 782').text, contains('[TFN-REDACTED]'));
    expect(r.redact('Invoice 123456789').text, contains('123456789'));
  });

  test('masks Luhn-valid card, keeps last 4', () {
    final out = r.redact('Paid with 4111 1111 1111 1111');
    expect(out.text, contains('[CARD-••••1111]'));
  });

  test('masks BSB and account when labelled', () {
    final out = r.redact('BSB: 066-123 Account No: 10234567');
    expect(out.text, contains('[BSB-REDACTED]'));
    expect(out.text, contains('[ACCOUNT-REDACTED]'));
  });

  test('masks Medicare when labelled', () {
    expect(r.redact('Medicare number: 2123 45670 1/1').text, contains('[MEDICARE-REDACTED]'));
  });

  test('masks user ABN but keeps supplier ABN', () {
    final out = r.redact('From ABN 51 824 753 556 to supplier ABN 53 004 085 616');
    expect(out.text, contains('[ABN-REDACTED]'));
    expect(out.text, contains('53 004 085 616'));
  });

  test('leaves ordinary amounts and dates alone', () {
    const s = 'Shell 14/03/2026 Total \$87.40 GST \$7.95';
    expect(r.redact(s).text, s);
  });
}
