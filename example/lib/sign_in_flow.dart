import 'package:material_ui/material_ui.dart';
import 'package:sms_consent_kit/sms_consent_kit.dart';

import 'fake_backend.dart';

/// A complete sign-in flow: phone number → SMS code → signed in.
///
/// The code page wraps its form in [SmsConsentScope], so the consent sheet
/// can only show while that page is on screen. Typing the code by hand
/// always works too: the SMS User Consent API is a shortcut, never the only
/// path.
class PhonePage extends StatefulWidget {
  /// Creates the phone number page.
  const PhonePage({super.key, required this.backend});

  /// The backend that sends and checks codes.
  final FakeOtpBackend backend;

  @override
  State<PhonePage> createState() => _PhonePageState();
}

class _PhonePageState extends State<PhonePage> {
  final TextEditingController _phone = TextEditingController(
    text: '+15555550100',
  );
  bool _sending = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sending = true);
    final phone = _phone.text.trim();
    final body = await widget.backend.sendCode(phone);
    if (!mounted) return;
    setState(() => _sending = false);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            CodePage(backend: widget.backend, phone: phone, smsBody: body),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: const InputDecoration(labelText: 'Phone number'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _sending ? null : _send,
              child: Text(_sending ? 'Sending…' : 'Send code'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Enters the code, filled from the SMS when the user allows it.
class CodePage extends StatefulWidget {
  /// Creates the code page.
  const CodePage({
    super.key,
    required this.backend,
    required this.phone,
    required this.smsBody,
  });

  /// The backend that checks the code.
  final FakeOtpBackend backend;

  /// The number the code was sent to.
  final String phone;

  /// The SMS the fake backend would have sent; shown so you can send it.
  final String smsBody;

  @override
  State<CodePage> createState() => _CodePageState();
}

class _CodePageState extends State<CodePage> {
  final TextEditingController _code = TextEditingController();
  String? _error;
  bool _verifying = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    setState(() {
      _verifying = true;
      _error = null;
    });
    final ok = await widget.backend.verify(widget.phone, _code.text);
    if (!mounted) return;
    if (ok) {
      await Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => const SignedInPage()),
        (route) => route.isFirst,
      );
      return;
    }
    setState(() {
      _verifying = false;
      _error = 'Wrong or expired code';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify')),
      body: SmsConsentScope(
        extractor: const OtpExtractor.digits(length: 6),
        onCode: (code) {
          _code.text = code;
          _verify();
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('We sent a code to ${widget.phone}.'),
              const SizedBox(height: 8),
              // Demo only: a real app never shows the SMS.
              SelectableText(
                'Demo SMS to send to this device:\n${widget.smsBody}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _code,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: 'Code',
                  errorText: _error,
                ),
              ),
              FilledButton(
                onPressed: _verifying ? null : _verify,
                child: Text(_verifying ? 'Checking…' : 'Verify'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown after a successful sign-in.
class SignedInPage extends StatelessWidget {
  /// Creates the signed-in page.
  const SignedInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome')),
      body: const Center(child: Text('Signed in')),
    );
  }
}
