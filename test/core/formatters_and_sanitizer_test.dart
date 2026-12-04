import 'package:flutter_test/flutter_test.dart';
import 'package:orbit_investment_tracker/core/constants/app_strings.dart';
import 'package:orbit_investment_tracker/core/security/input_sanitizer.dart';
import 'package:orbit_investment_tracker/core/utils/formatters.dart';

void main() {
  group('Formatters', () {
    test('formats Indian currency with 2 decimals and sign', () {
      expect(Formatters.currency(510273.22), '₹5,10,273.22');
      expect(Formatters.currency(65273.22, showSign: true), '+₹65,273.22');
      expect(Formatters.currency(-1234.5), '-₹1,234.50');
      expect(Formatters.currency(510273.22, masked: true), '₹ ••••••');
    });

    test('formats NAV (4 decimals), Units (3 decimals), and signed %', () {
      expect(Formatters.nav(102.4567), '₹102.4567');
      expect(Formatters.units(1785.432), '1785.432');
      expect(Formatters.signedPercent(14.67), '+14.67%');
      expect(Formatters.signedPercent(-2.5), '-2.50%');
    });

    test('formats dates and maps enum labels with Other fallback', () {
      expect(Formatters.date('2026-11-16'), '16 Nov 2026');
      expect(Formatters.transactionTypeLabel('REDEMPTION'), 'Redemption');
      expect(Formatters.transactionTypeLabel('SWITCH_IN'), 'Switch In');
      expect(Formatters.transactionTypeLabel('FUTURE_TYPE'), 'Other');
    });
  });

  group('InputSanitizer', () {
    test('validates username rules LGN-01', () {
      expect(InputSanitizer.validateUsername('   '), AppStrings.errUsernameEmpty);
      expect(
        InputSanitizer.validateUsername('abc'),
        AppStrings.errUsernameLength,
      );
      expect(
        InputSanitizer.validateUsername('demo@investor'),
        AppStrings.errUsernameChars,
      );
      expect(InputSanitizer.validateUsername('  demo.investor  '), isNull);
    });

    test('validates password rules LGN-02', () {
      expect(InputSanitizer.validatePassword(''), AppStrings.errPasswordEmpty);
      expect(
        InputSanitizer.validatePassword('short'),
        AppStrings.errPasswordLength,
      );
      expect(InputSanitizer.validatePassword('Demo@1234'), isNull);
    });
  });
}
