import '../app_config.dart';

/// Admin-editable Help & support contact (`settings/support`).
///
/// One Pakistani mobile number is entered by Admin; display,
/// international and WhatsApp forms are all derived from it so the
/// three can never drift apart. Missing/invalid remote data falls
/// back to the built-in number.
class SupportContact {
  const SupportContact({
    required this.phoneDisplay,
    required this.phoneIntl,
    required this.whatsappUrl,
  });

  final String phoneDisplay;
  final String phoneIntl;
  final String whatsappUrl;

  static const fallback = SupportContact(
    phoneDisplay: AppConfig.supportPhoneDisplay,
    phoneIntl: AppConfig.supportPhoneIntl,
    whatsappUrl: AppConfig.supportWhatsAppUrl,
  );

  /// Accepts `0326 2630381`, `03262630381`, `+92 326 2630381`,
  /// `923262630381` (spaces/dashes/parentheses ignored). Returns null
  /// for anything that is not a Pakistani mobile (03XX XXXXXXX).
  static SupportContact? tryParse(String input) {
    var digits = input.replaceAll(RegExp(r'[\s\-()]'), '');
    if (digits.startsWith('+92')) digits = '0${digits.substring(3)}';
    if (digits.startsWith('92') && digits.length == 12) {
      digits = '0${digits.substring(2)}';
    }
    if (!RegExp(r'^03\d{9}$').hasMatch(digits)) return null;
    final intlDigits = '92${digits.substring(1)}';
    return SupportContact(
      phoneDisplay: '${digits.substring(0, 4)} ${digits.substring(4)}',
      phoneIntl: '+$intlDigits',
      whatsappUrl: 'https://wa.me/$intlDigits',
    );
  }

  static bool isValid(String input) => tryParse(input) != null;

  /// Remote doc -> contact. The stored display number is re-parsed
  /// and all forms re-derived; anything invalid -> [fallback].
  factory SupportContact.fromMap(Map<String, dynamic>? m) {
    final raw = m?['phoneDisplay'];
    if (raw is String) {
      final parsed = tryParse(raw);
      if (parsed != null) return parsed;
    }
    return fallback;
  }

  Map<String, dynamic> toMap({required String updatedBy}) => {
        'phoneDisplay': phoneDisplay,
        'phoneIntl': phoneIntl,
        'whatsappUrl': whatsappUrl,
        'updatedBy': updatedBy,
      };
}
