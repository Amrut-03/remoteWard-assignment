import 'package:fieldnote/features/feedback/domain/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('name', () {
    test('accepts real names, including non-English ones', () {
      expect(Validators.name('Priya Sharma'), isNull);
      expect(Validators.name("D'Souza"), isNull);
      expect(Validators.name('अमृत'), isNull);
    });

    test('rejects empty, too short and digits', () {
      expect(Validators.name('  '), isNotNull);
      expect(Validators.name('A'), isNotNull);
      expect(Validators.name('R2D2'), isNotNull);
    });
  });

  group('email', () {
    test('accepts common shapes', () {
      expect(Validators.email('a.b+tag@mail.co.in'), isNull);
    });

    test('rejects malformed', () {
      expect(Validators.email('nope'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
      expect(Validators.email('a@@b.com'), isNotNull);
    });
  });

  group('phone', () {
    test('ignores formatting characters', () {
      expect(Validators.phone('+91 98765 43210'), isNull);
      expect(Validators.phone('(987) 654-3210'), isNull);
    });

    test('enforces 10-15 digits', () {
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('+1234567890123456'), isNotNull);
      expect(Validators.phone('98765abc10'), isNotNull);
    });

    test('normalises to digits, keeping a leading +', () {
      expect(Validators.normalisePhone(' +91 98765-43210 '), '+919876543210');
      expect(Validators.normalisePhone('098765 43210'), '09876543210');
    });
  });

  group('issue', () {
    test('title length bounds', () {
      expect(Validators.title('Bug'), isNotNull);
      expect(Validators.title('App crashes on launch'), isNull);
      expect(Validators.title('x' * 81), isNotNull);
    });

    test('description needs real detail and tells you how much more', () {
      expect(Validators.description('broken'), contains('more characters'));
      expect(Validators.description('The checkout button does nothing when tapped.'), isNull);
    });
  });
}
