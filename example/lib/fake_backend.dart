import 'dart:math';

/// An in-memory stand-in for an OTP backend.
///
/// A real backend sends the SMS through a provider. This one only builds the
/// SMS body: on an emulator, send it with `adb emu sms send 5550100 "<body>"`
/// or Extended controls → Phone. The body follows the format in
/// doc/INTEGRATION.md: a 6-digit code, no link, sent after listening starts.
class FakeOtpBackend {
  /// Creates a backend; pass [random] for repeatable codes in tests.
  FakeOtpBackend({Random? random}) : _random = random ?? Random.secure();

  /// How long a code stays valid.
  static const Duration codeLifetime = Duration(minutes: 5);

  final Random _random;
  String? _phone;
  String? _code;
  DateTime? _expiresAt;

  /// "Sends" a code to [phone] and returns the SMS body to deliver.
  Future<String> sendCode(String phone) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _phone = phone;
    _code = List.generate(6, (_) => _random.nextInt(10)).join();
    _expiresAt = DateTime.now().add(codeLifetime);
    return 'Your sms_consent_kit demo code is $_code. Do not share it.';
  }

  /// Checks [code] for [phone]; a code works once.
  Future<bool> verify(String phone, String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final ok =
        phone == _phone &&
        code == _code &&
        DateTime.now().isBefore(_expiresAt ?? DateTime(0));
    if (ok) _code = null;
    return ok;
  }
}
