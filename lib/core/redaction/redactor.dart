/// On-device redaction. Runs BEFORE any text is stored, exported or sent to the gateway.
/// Goal: TaxMate AU never holds a TFN, card, bank account or Medicare number.
/// See docs/GUARDRAILS.md. Keep golden tests in test/redactor_test.dart in sync.
library;

enum RedactionKind { tfn, card, bankAccount, medicare, userAbn }

class RedactionHit {
  const RedactionHit(this.kind, this.count);
  final RedactionKind kind;
  final int count;
}

class RedactionResult {
  const RedactionResult(this.text, this.hits);
  final String text;
  final List<RedactionHit> hits;
  bool get changed => hits.isNotEmpty;
}

class Redactor {
  /// [userAbn]: the user's own ABN (digits, spaces allowed). Supplier ABNs are NOT redacted.
  const Redactor({this.userAbn});
  final String? userAbn;

  static const _tfnWeights = [1, 4, 3, 7, 5, 8, 6, 9, 10];

  static String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

  static bool isValidTfn(String digits) {
    if (digits.length != 9) return false;
    var sum = 0;
    for (var i = 0; i < 9; i++) {
      sum += int.parse(digits[i]) * _tfnWeights[i];
    }
    return sum % 11 == 0;
  }

  static bool passesLuhn(String digits) {
    var sum = 0;
    var alt = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var d = int.parse(digits[i]);
      if (alt) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
      alt = !alt;
    }
    return sum % 10 == 0;
  }

  RedactionResult redact(String input) {
    var text = input;
    final counts = <RedactionKind, int>{};
    void bump(RedactionKind k) => counts[k] = (counts[k] ?? 0) + 1;

    // 1. Card numbers (Luhn-valid, 13-19 digits) -> keep last 4 only.
    text = text.replaceAllMapped(RegExp(r'(?<!\d)(?:\d[ -]?){12,18}\d(?!\d)'), (m) {
      final d = _digits(m[0]!);
      if (d.length >= 13 && d.length <= 19 && passesLuhn(d)) {
        bump(RedactionKind.card);
        return '[CARD-••••${d.substring(d.length - 4)}]';
      }
      return m[0]!;
    });

    // 2. Labelled TFN (any 8-9 digits after "TFN" / "Tax file number").
    text = text.replaceAllMapped(
      RegExp(r'(tfn|tax file (?:number|no\.?))([^\d\n]{0,20})((?:\d[ -]?){8,9})', caseSensitive: false),
      (m) {
        bump(RedactionKind.tfn);
        return '${m[1]}${m[2]}[TFN-REDACTED]';
      },
    );

    // 3. Unlabelled TFN-shaped numbers that pass the ATO checksum.
    text = text.replaceAllMapped(RegExp(r'\b\d{3}[ -]\d{3}[ -]\d{3}\b'), (m) {
      if (isValidTfn(_digits(m[0]!))) {
        bump(RedactionKind.tfn);
        return '[TFN-REDACTED]';
      }
      return m[0]!;
    });
    text = text.replaceAllMapped(RegExp(r'(?<![\d.])\d{9}(?![\d.])'), (m) {
      if (isValidTfn(m[0]!)) {
        bump(RedactionKind.tfn);
        return '[TFN-REDACTED]';
      }
      return m[0]!;
    });

    // 4. Labelled BSB and account numbers.
    text = text.replaceAllMapped(RegExp(r'(bsb[:\s#]*)(\d{3}[- ]?\d{3})', caseSensitive: false), (m) {
      bump(RedactionKind.bankAccount);
      return '${m[1]}[BSB-REDACTED]';
    });
    text = text.replaceAllMapped(
      RegExp(r'(acc(?:ount)?(?:\s*(?:no\.?|number|num|#))?[:\s#]*)(\d[\d ]{4,12}\d)', caseSensitive: false),
      (m) {
        bump(RedactionKind.bankAccount);
        return '${m[1]}[ACCOUNT-REDACTED]';
      },
    );

    // 5. Labelled Medicare numbers.
    text = text.replaceAllMapped(
      RegExp(r'(medicare(?: card)?(?: (?:no\.?|number))?[:\s#]*)(\d{4}[ -]?\d{5}[ -]?\d(?:[ /-]?\d)?)', caseSensitive: false),
      (m) {
        bump(RedactionKind.medicare);
        return '${m[1]}[MEDICARE-REDACTED]';
      },
    );

    // 6. The user's own ABN (supplier ABNs are kept; they are public business identifiers).
    final abn = userAbn == null ? '' : _digits(userAbn!);
    if (abn.length == 11) {
      final pattern = abn.split('').join(r'\s?');
      text = text.replaceAllMapped(RegExp('(?<!\\d)$pattern(?!\\d)'), (m) {
        bump(RedactionKind.userAbn);
        return '[ABN-REDACTED]';
      });
    }

    return RedactionResult(
      text,
      counts.entries.map((e) => RedactionHit(e.key, e.value)).toList(),
    );
  }
}
