import 'dart:async';

import 'package:flutter/material.dart';
import 'package:refraction_ui/refraction_ui.dart';

// Sample data. Nothing on this screen is sent anywhere: put your own requests
// in [_Service] and the rest of the file stays as it is.

const _product = 'Larkmere';

/// The page the person asked for before they had to sign in.
const _requestedPage = 'Spring launch plan';
const _sampleEmail = 'maya@example.com';

/// The sample accepts everything but this password and this code.
const _refusedPassword = 'wrong';
const _refusedCode = '000000';

const _codeLength = 6;
const _passwordLength = 12;

/// Seconds before another code can be asked for: the first time, the second,
/// and from then on.
const _resendWaits = [30, 60, 300];

/// Each answer is only "yes" or "no". No answer, and no difference in how long
/// it takes, may tell whether an address has an account.
abstract final class _Service {
  static Future<bool> _answer(bool accepted) =>
      Future.delayed(const Duration(milliseconds: 600), () => accepted);

  static Future<bool> signIn(String email, String password) =>
      _answer(password != _refusedPassword);

  static Future<bool> signInWith(RefractionSocialProvider provider) =>
      _answer(true);

  static Future<bool> createAccount(String email, String password) =>
      _answer(true);

  static Future<bool> sendCode(String email) => _answer(true);

  static Future<bool> checkCode(String email, String code) =>
      _answer(code != _refusedCode);

  static Future<bool> savePassword(String email, String password) =>
      _answer(true);
}

/// What the sign-in form shows.
enum SignInLayoutState {
  /// Waiting for the person.
  ready,

  /// The form was sent.
  loading,

  /// The answer was no.
  error,
}

/// One screen of the set. In an app each has its own address.
enum SignInLayoutView {
  /// A provider, or an email with a password or a code.
  signIn,

  /// The same choices for somebody new.
  createAccount,

  /// Asks for the address a code is sent to.
  forgotPassword,

  /// Takes the code from the email.
  code,

  /// Takes the password that replaces the forgotten one.
  newPassword,

  /// Says where the person goes next.
  done,
}

/// Sign in, create an account, enter a code from an email and reset a
/// forgotten password, in one narrow column.
class SignInLayout extends StatelessWidget {
  /// What the sign-in form shows.
  final SignInLayoutState state;

  /// The view to begin with.
  final SignInLayoutView view;

  /// Called with the address of a page outside this set, such as the terms.
  final ValueChanged<String>? onOpen;

  /// Creates the screens.
  const SignInLayout({
    super.key,
    this.state = SignInLayoutState.ready,
    this.view = SignInLayoutView.signIn,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context) => _Flow(
    key: ValueKey((state, view)),
    state: state,
    firstView: view,
    onOpen: onOpen,
  );
}

/// Why a code was sent, and so where the person goes after it.
enum _Purpose { signIn, createAccount, reset }

typedef _Go = void Function(SignInLayoutView view, [_Purpose purpose]);

class _Flow extends StatefulWidget {
  final SignInLayoutState state;
  final SignInLayoutView firstView;
  final ValueChanged<String>? onOpen;

  const _Flow({
    super.key,
    required this.state,
    required this.firstView,
    required this.onOpen,
  });

  @override
  State<_Flow> createState() => _FlowState();
}

class _FlowState extends State<_Flow> {
  late var _view = widget.firstView;
  var _purpose = _Purpose.signIn;

  /// The first view leaves the focus alone; each later one takes it.
  var _moved = false;

  /// One address for the whole flow, so that nobody types it twice.
  late final _email = TextEditingController(
    text:
        widget.state != SignInLayoutState.ready ||
            widget.firstView == SignInLayoutView.code ||
            widget.firstView == SignInLayoutView.newPassword ||
            widget.firstView == SignInLayoutView.done
        ? _sampleEmail
        : '',
  );

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _go(SignInLayoutView view, [_Purpose purpose = _Purpose.signIn]) =>
      setState(() {
        _view = view;
        _purpose = purpose;
        _moved = true;
      });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final narrow = _isNarrow(context);

    final view = switch (_view) {
      SignInLayoutView.signIn => _SignInView(
        email: _email,
        go: _go,
        takeFocus: _moved,
        state: _moved ? SignInLayoutState.ready : widget.state,
      ),
      SignInLayoutView.createAccount => _CreateAccountView(
        email: _email,
        go: _go,
        takeFocus: _moved,
        onOpen: widget.onOpen,
      ),
      SignInLayoutView.forgotPassword => _ForgotPasswordView(
        email: _email,
        go: _go,
        takeFocus: _moved,
      ),
      SignInLayoutView.code => _CodeView(
        email: _email.text,
        go: _go,
        takeFocus: _moved,
        purpose: _purpose,
      ),
      SignInLayoutView.newPassword => _NewPasswordView(
        email: _email.text,
        go: _go,
        takeFocus: _moved,
      ),
      SignInLayoutView.done => _DoneView(
        email: _email.text,
        go: _go,
        purpose: _purpose,
      ),
    };

    return Scaffold(
      // In a dark theme the muted colour is brighter than the card on it.
      backgroundColor:
          narrow ||
              ThemeData.estimateBrightnessForColor(theme.colors.background) ==
                  Brightness.dark
          ? theme.colors.background
          : theme.colors.muted,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: theme.gutter,
                  vertical: narrow ? theme.spacingXl : theme.spacingLg,
                ),
                child: Align(
                  // At the top of a phone, so the keyboard covers less of it.
                  alignment: narrow ? Alignment.topCenter : Alignment.center,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 384),
                    child: RefractionCard(
                      padding: narrow
                          ? EdgeInsets.zero
                          : EdgeInsets.all(theme.spacingXl),
                      style: narrow
                          ? RefractionCardStyle(
                              background: theme.colors.background,
                              borderWidth: 0,
                              shadow: const [],
                            )
                          : null,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: theme.spacingXl,
                        children: [const _Brand(), view],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

bool _isNarrow(BuildContext context) => MediaQuery.sizeOf(context).width < 640;

// The views

class _SignInView extends StatefulWidget {
  final TextEditingController email;
  final _Go go;
  final bool takeFocus;
  final SignInLayoutState state;

  const _SignInView({
    required this.email,
    required this.go,
    required this.takeFocus,
    required this.state,
  });

  @override
  State<_SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<_SignInView> with _Requests {
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  late final _password = TextEditingController(
    text: widget.state == SignInLayoutState.loading ? 'correct-horse' : '',
  );
  late var _refused = widget.state == SignInLayoutState.error;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    if (widget.state == SignInLayoutState.loading) pending = 'password';
    if (widget.takeFocus) focus(_emailFocus);
  }

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _refused = false;
      _emailError = _checkEmail(widget.email);
      _passwordError = _password.text.isEmpty ? 'Enter your password' : null;
    });
    if (_emailError != null) return focus(_emailFocus);
    if (_passwordError != null) return focus(_passwordFocus);

    send('password', () => _Service.signIn(widget.email.text, _password.text), (
      accepted,
    ) {
      if (accepted) return widget.go(SignInLayoutView.done);
      // The address stays; the password is what they type again.
      _password.clear();
      setState(() => _refused = true);
      focus(_passwordFocus);
    });
  }

  void _emailCode() {
    setState(() {
      _refused = false;
      _passwordError = null;
      _emailError = _checkEmail(widget.email);
    });
    if (_emailError != null) return focus(_emailFocus);
    send(
      'code',
      () => _Service.sendCode(widget.email.text),
      (_) => widget.go(SignInLayoutView.code),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return _ViewForm(
      title: 'Sign in to $_product',
      lead: const TextSpan(text: '$_requestedPage opens right after.'),
      children: [
        _Providers(
          lastUsed: RefractionSocialProvider.google,
          pending: pending,
          onChoose: (provider) =>
              send(provider.name, () => _Service.signInWith(provider), (_) {
                if (widget.email.text.isEmpty) widget.email.text = _sampleEmail;
                widget.go(SignInLayoutView.done);
              }),
        ),
        _TextField(
          label: 'Email',
          controller: widget.email,
          focusNode: _emailFocus,
          error: _emailError,
          disabled: pending != null,
          onChanged: () => setState(() => _emailError = null),
          onSubmitted: _submit,
        ),
        // The link comes after the field, so that Tab goes from the email to
        // the password.
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: _isNarrow(context) ? 0 : 6,
          children: [
            _TextField(
              label: 'Password',
              password: true,
              controller: _password,
              focusNode: _passwordFocus,
              error: _passwordError,
              disabled: pending != null,
              onChanged: () => setState(() => _passwordError = null),
              onSubmitted: _submit,
            ),
            _TextAction(
              label: 'Forgot password?',
              onPressed: () => widget.go(SignInLayoutView.forgotPassword),
            ),
          ],
        ),
        if (_refused)
          Semantics(
            liveRegion: true,
            child: const RefractionCallout(
              variant: RefractionCalloutVariant.destructive,
              description:
                  'The email or password is not right. Try again, or have a '
                  'code sent to your email.',
            ),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacingSm,
          children: [
            _WideButton(
              label: 'Sign in',
              busyLabel: 'Signing in…',
              busy: pending == 'password',
              onPressed: pending == null ? _submit : null,
            ),
            _WideButton(
              label: 'Email me a code',
              busyLabel: 'Sending code…',
              variant: RefractionButtonVariant.ghost,
              busy: pending == 'code',
              onPressed: pending == null ? _emailCode : null,
            ),
          ],
        ),
        _Foot(
          text: 'New to $_product?',
          action: _TextAction(
            label: 'Create an account',
            onPressed: () => widget.go(SignInLayoutView.createAccount),
          ),
        ),
      ],
    );
  }
}

class _CreateAccountView extends StatefulWidget {
  final TextEditingController email;
  final _Go go;
  final bool takeFocus;
  final ValueChanged<String>? onOpen;

  const _CreateAccountView({
    required this.email,
    required this.go,
    required this.takeFocus,
    required this.onOpen,
  });

  @override
  State<_CreateAccountView> createState() => _CreateAccountViewState();
}

class _CreateAccountViewState extends State<_CreateAccountView> with _Requests {
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _password = TextEditingController();
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    if (widget.takeFocus) focus(_emailFocus);
  }

  @override
  void dispose() {
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _emailError = _checkEmail(widget.email);
      _passwordError = _checkNewPassword(_password.text);
    });
    if (_emailError != null) return focus(_emailFocus);
    if (_passwordError != null) return focus(_passwordFocus);
    // An address that has an account gets the same view: the email it receives
    // says so, and its code signs the person in.
    send(
      'password',
      () => _Service.createAccount(widget.email.text, _password.text),
      (_) => widget.go(SignInLayoutView.code, _Purpose.createAccount),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final colors = theme.colors;
    return _ViewForm(
      title: 'Create your $_product account',
      lead: const TextSpan(text: 'Free for up to five people. No card needed.'),
      children: [
        _Providers(
          pending: pending,
          onChoose: (provider) =>
              send(provider.name, () => _Service.signInWith(provider), (_) {
                if (widget.email.text.isEmpty) widget.email.text = _sampleEmail;
                widget.go(SignInLayoutView.done, _Purpose.createAccount);
              }),
        ),
        _TextField(
          label: 'Email',
          controller: widget.email,
          focusNode: _emailFocus,
          error: _emailError,
          disabled: pending != null,
          onChanged: () => setState(() => _emailError = null),
          onSubmitted: _submit,
        ),
        _TextField(
          label: 'Password',
          password: true,
          newPassword: true,
          hint: 'At least $_passwordLength characters',
          controller: _password,
          focusNode: _passwordFocus,
          error: _passwordError,
          disabled: pending != null,
          onChanged: () => setState(() => _passwordError = null),
          onSubmitted: _submit,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _WideButton(
              label: 'Create account',
              busyLabel: 'Creating account…',
              busy: pending == 'password',
              onPressed: pending == null ? _submit : null,
            ),
            SizedBox(height: theme.spacingMd),
            Text(
              'By creating an account you agree to the terms and the privacy '
              'notice.',
              style: theme.resolvedTypography.caption.copyWith(
                color: colors.mutedForeground,
              ),
            ),
            Wrap(
              spacing: theme.spacingLg,
              children: [
                _TextAction(
                  label: 'Terms',
                  onPressed: () => widget.onOpen?.call('/terms'),
                ),
                _TextAction(
                  label: 'Privacy notice',
                  onPressed: () => widget.onOpen?.call('/privacy'),
                ),
              ],
            ),
          ],
        ),
        _Foot(
          text: 'Already have an account?',
          action: _TextAction(
            label: 'Sign in',
            onPressed: () => widget.go(SignInLayoutView.signIn),
          ),
        ),
      ],
    );
  }
}

class _ForgotPasswordView extends StatefulWidget {
  final TextEditingController email;
  final _Go go;
  final bool takeFocus;

  const _ForgotPasswordView({
    required this.email,
    required this.go,
    required this.takeFocus,
  });

  @override
  State<_ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<_ForgotPasswordView>
    with _Requests {
  final _emailFocus = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.takeFocus) focus(_emailFocus);
  }

  @override
  void dispose() {
    _emailFocus.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _error = _checkEmail(widget.email));
    if (_error != null) return focus(_emailFocus);
    send(
      'code',
      () => _Service.sendCode(widget.email.text),
      (_) => widget.go(SignInLayoutView.code, _Purpose.reset),
    );
  }

  @override
  Widget build(BuildContext context) => _ViewForm(
    title: 'Reset your password',
    lead: const TextSpan(
      text: 'Get a code by email, then choose a new password.',
    ),
    children: [
      _TextField(
        label: 'Email',
        controller: widget.email,
        focusNode: _emailFocus,
        error: _error,
        disabled: pending != null,
        onChanged: () => setState(() => _error = null),
        onSubmitted: _submit,
      ),
      _WideButton(
        label: 'Send code',
        busyLabel: 'Sending code…',
        busy: pending != null,
        onPressed: _submit,
      ),
      _Foot(
        text: 'Remembered it?',
        action: _TextAction(
          label: 'Sign in',
          onPressed: () => widget.go(SignInLayoutView.signIn),
        ),
      ),
    ],
  );
}

class _CodeView extends StatefulWidget {
  final String email;
  final _Go go;
  final bool takeFocus;
  final _Purpose purpose;

  const _CodeView({
    required this.email,
    required this.go,
    required this.takeFocus,
    required this.purpose,
  });

  @override
  State<_CodeView> createState() => _CodeViewState();
}

class _CodeViewState extends State<_CodeView> with _Requests {
  var _code = '';
  String? _error;

  /// How often the boxes began anew: they cannot be emptied, so new ones take
  /// their place, and take the focus.
  var _round = 0;
  var _sent = 0;
  var _secondsLeft = 0;
  Timer? _wait;

  @override
  void initState() {
    super.initState();
    _startWait();
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  void _startWait() {
    final seconds = _sent < _resendWaits.length
        ? _resendWaits[_sent]
        : _resendWaits.last;
    _secondsLeft = seconds;
    _wait?.cancel();
    _wait = Timer.periodic(const Duration(seconds: 1), (timer) {
      // The tick also counts the seconds that passed while the app was away.
      setState(() => _secondsLeft = (seconds - timer.tick).clamp(0, seconds));
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  void _clear() {
    _code = '';
    _round++;
  }

  void _check() {
    if (_code.length < _codeLength) {
      setState(() => _error = 'Enter all $_codeLength digits');
      return;
    }
    setState(() => _error = null);
    send('check', () => _Service.checkCode(widget.email, _code), (accepted) {
      if (accepted) {
        return widget.go(
          widget.purpose == _Purpose.reset
              ? SignInLayoutView.newPassword
              : SignInLayoutView.done,
          widget.purpose,
        );
      }
      setState(() {
        _clear();
        _error =
            'That code is not right. Use the newest email, or send a new code.';
      });
    });
  }

  void _resend() => send('resend', () => _Service.sendCode(widget.email), (_) {
    setState(() {
      _clear();
      _error = null;
      _sent++;
      _startWait();
    });
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    final colors = theme.colors;
    final address = TextSpan(
      text: widget.email,
      style: TextStyle(color: colors.foreground, fontWeight: FontWeight.w500),
    );
    return _ViewForm(
      title: 'Check your email',
      lead: TextSpan(
        children: widget.purpose == _Purpose.createAccount
            ? [
                const TextSpan(
                  text: 'A $_codeLength-digit code is on its way to ',
                ),
                address,
                const TextSpan(text: '. It works for 10 minutes.'),
              ]
            : [
                const TextSpan(text: 'If '),
                address,
                const TextSpan(
                  text:
                      ' has an account, a $_codeLength-digit code is on its '
                      'way. It works for 10 minutes.',
                ),
              ],
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Text(
              '$_codeLength-digit code',
              style: type.label.copyWith(color: colors.foreground),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: RefractionOtpInput(
                key: ValueKey(_round),
                length: _codeLength,
                autofocus: widget.takeFocus || _round > 0,
                enabled: pending != 'check',
                invalid: _error != null,
                onChanged: (value) => setState(() {
                  _code = value;
                  _error = null;
                }),
                // The last digit sends the code: there is nothing left to
                // decide.
                onCompleted: (value) {
                  _code = value;
                  _check();
                },
              ),
            ),
            if (_error case final error?)
              Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: type.caption.copyWith(color: colors.destructiveText),
                ),
              ),
          ],
        ),
        _WideButton(
          label: 'Continue',
          busyLabel: 'Checking…',
          busy: pending == 'check',
          onPressed: _check,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacingSm,
          children: [
            const RefractionSeparator(),
            SizedBox(height: theme.spacingXs),
            Semantics(
              liveRegion: _sent > 0,
              child: Text(
                _sent > 0
                    ? 'New code sent. The earlier one no longer works.'
                    : 'Nothing after a minute? Look in your spam folder.',
                style: type.body.copyWith(color: colors.mutedForeground),
              ),
            ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: theme.spacingLg,
              children: [
                _TextAction(
                  label: _secondsLeft > 0
                      ? 'Send a new code in ${_clock(_secondsLeft)}'
                      : 'Send a new code',
                  onPressed: _secondsLeft > 0 || pending != null
                      ? null
                      : _resend,
                ),
                _TextAction(
                  label: 'Change email',
                  onPressed: () => widget.go(switch (widget.purpose) {
                    _Purpose.signIn => SignInLayoutView.signIn,
                    _Purpose.createAccount => SignInLayoutView.createAccount,
                    _Purpose.reset => SignInLayoutView.forgotPassword,
                  }),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _NewPasswordView extends StatefulWidget {
  final String email;
  final _Go go;
  final bool takeFocus;

  const _NewPasswordView({
    required this.email,
    required this.go,
    required this.takeFocus,
  });

  @override
  State<_NewPasswordView> createState() => _NewPasswordViewState();
}

class _NewPasswordViewState extends State<_NewPasswordView> with _Requests {
  final _passwordFocus = FocusNode();
  final _password = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.takeFocus) focus(_passwordFocus);
  }

  @override
  void dispose() {
    _passwordFocus.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _error = _checkNewPassword(_password.text));
    if (_error != null) return focus(_passwordFocus);
    send(
      'password',
      () => _Service.savePassword(widget.email, _password.text),
      (_) => widget.go(SignInLayoutView.done, _Purpose.reset),
    );
  }

  @override
  Widget build(BuildContext context) => _ViewForm(
    title: 'Choose a new password',
    lead: TextSpan(
      children: [
        const TextSpan(text: 'For '),
        TextSpan(
          text: widget.email,
          style: TextStyle(
            color: context.refractionTheme.colors.foreground,
            fontWeight: FontWeight.w500,
          ),
        ),
        const TextSpan(
          text: '. Saving it signs you out on every other device.',
        ),
      ],
    ),
    children: [
      _TextField(
        label: 'New password',
        password: true,
        newPassword: true,
        hint: 'At least $_passwordLength characters',
        controller: _password,
        focusNode: _passwordFocus,
        error: _error,
        disabled: pending != null,
        onChanged: () => setState(() => _error = null),
        onSubmitted: _submit,
      ),
      _WideButton(
        label: 'Save and sign in',
        busyLabel: 'Saving…',
        busy: pending != null,
        onPressed: _submit,
      ),
    ],
  );
}

/// Where the person lands. An app shows no such view: it replaces this route
/// with the page they asked for, so that Back does not lead here again.
class _DoneView extends StatelessWidget {
  final String email;
  final _Go go;
  final _Purpose purpose;

  const _DoneView({
    required this.email,
    required this.go,
    required this.purpose,
  });

  @override
  Widget build(BuildContext context) {
    final created = purpose == _Purpose.createAccount;
    return _ViewForm(
      announce: true,
      title: created ? 'Your account is ready' : 'You are signed in',
      lead: TextSpan(
        text: created
            ? 'Next you name your workspace and invite your team.'
            : 'Next you see $_requestedPage, the page you asked for.',
      ),
      children: [
        _Foot(
          text: email,
          action: _TextAction(
            label: 'Sign out',
            onPressed: () => go(SignInLayoutView.signIn),
          ),
        ),
      ],
    );
  }
}

// The parts the views share

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Row(
      spacing: theme.spacingSm,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colors.primary,
            borderRadius: BorderRadius.circular(7),
          ),
          child: SizedBox.square(
            dimension: 28,
            child: Icon(
              Icons.waves,
              size: 18,
              color: theme.colors.primaryForeground,
            ),
          ),
        ),
        Text(
          _product,
          style: theme.resolvedTypography.body.copyWith(
            color: theme.colors.foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// One view: its heading, one sentence, and what follows, 20 px apart.
class _ViewForm extends StatelessWidget {
  final String title;
  final InlineSpan lead;
  final List<Widget> children;

  /// Whether a screen reader says the heading by itself, in a view that has no
  /// field to take the focus.
  final bool announce;

  const _ViewForm({
    required this.title,
    required this.lead,
    required this.children,
    this.announce = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final type = theme.resolvedTypography;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Semantics(
              header: true,
              liveRegion: announce,
              child: Text(
                title,
                style: type.headline
                    .apply(fontSizeFactor: 24 / 28)
                    .copyWith(color: theme.colors.foreground),
              ),
            ),
            Text.rich(
              lead,
              style: type.body.copyWith(color: theme.colors.mutedForeground),
            ),
          ],
        ),
        ...children,
      ],
    );
  }
}

class _Providers extends StatelessWidget {
  final RefractionSocialProvider? lastUsed;
  final String? pending;
  final ValueChanged<RefractionSocialProvider> onChoose;

  const _Providers({
    required this.pending,
    required this.onChoose,
    this.lastUsed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final provider in const [
          RefractionSocialProvider.google,
          RefractionSocialProvider.microsoft,
        ]) ...[
          RefractionSocialAuthButton(
            provider: provider,
            lastUsed: provider == lastUsed,
            loading: pending == provider.name,
            onPressed: pending == null ? () => onChoose(provider) : null,
            style: RefractionSocialAuthButtonStyle(
              button: RefractionButtonStyle(height: theme.controlHeightLg),
            ),
          ),
          SizedBox(
            height: provider == RefractionSocialProvider.google
                ? theme.spacingMd
                : 20,
          ),
        ],
        const RefractionSeparator(label: Text('or')),
      ],
    );
  }
}

/// A field whose error takes the place of its hint, and is read out with the
/// control.
class _TextField extends StatelessWidget {
  final String label;
  final String? hint;
  final String? error;
  final bool password;

  /// Lets a password manager offer a strong one.
  final bool newPassword;
  final bool disabled;
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  const _TextField({
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.disabled,
    this.hint,
    this.error,
    this.password = false,
    this.newPassword = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    final validation = error == null
        ? null
        : RefractionInputValidationState.invalid;
    final style = RefractionInputStyle(
      height: theme.controlHeightLg,
      textStyle: const TextStyle(fontSize: 16),
    );
    return RefractionField(
      label: label,
      hint: hint,
      error: error,
      child: password
          ? RefractionPasswordInput(
              autofillHints: [
                newPassword
                    ? AutofillHints.newPassword
                    : AutofillHints.password,
              ],
              controller: controller,
              focusNode: focusNode,
              disabled: disabled,
              validationState: validation,
              onChanged: (_) => onChanged(),
              onSubmitted: (_) => onSubmitted(),
              style: style,
            )
          : RefractionInput(
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              controller: controller,
              focusNode: focusNode,
              disabled: disabled,
              validationState: validation,
              onChanged: (_) => onChanged(),
              onSubmitted: (_) => onSubmitted(),
              style: style,
            ),
    );
  }
}

class _WideButton extends StatelessWidget {
  final String label;

  /// What a screen reader says while the spinner stands in place of the label.
  final String busyLabel;
  final bool busy;
  final VoidCallback? onPressed;
  final RefractionButtonVariant variant;

  const _WideButton({
    required this.label,
    required this.busyLabel,
    required this.busy,
    required this.onPressed,
    this.variant = RefractionButtonVariant.primary,
  });

  @override
  Widget build(BuildContext context) => RefractionButton(
    variant: variant,
    size: RefractionButtonSize.lg,
    isLoading: busy,
    semanticLabel: busy ? busyLabel : null,
    onPressed: onPressed,
    child: Text(label),
  );
}

/// A quiet action in a line of text: as high as the line, and 44 px where a
/// finger presses it.
class _TextAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const _TextAction({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) => RefractionButton(
    variant: RefractionButtonVariant.link,
    onPressed: onPressed,
    style: RefractionButtonStyle(
      height: _isNarrow(context) ? 44 : 24,
      padding: EdgeInsets.zero,
      textStyle: const TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
    ),
    child: Text(label),
  );
}

class _Foot extends StatelessWidget {
  final String text;
  final Widget action;

  const _Foot({required this.text, required this.action});

  @override
  Widget build(BuildContext context) {
    final theme = context.refractionTheme;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Text(
          text,
          style: theme.resolvedTypography.body.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        action,
      ],
    );
  }
}

// Behaviour

/// One request at a time. An answer that comes after its view has gone is
/// dropped.
mixin _Requests<T extends StatefulWidget> on State<T> {
  String? pending;

  Future<void> send(
    String name,
    Future<bool> Function() request,
    ValueChanged<bool> then,
  ) async {
    if (pending != null) return;
    setState(() => pending = name);
    final accepted = await request();
    if (!mounted) return;
    setState(() => pending = null);
    then(accepted);
  }

  /// Moves the focus once this frame is drawn: a disabled field cannot take it.
  void focus(FocusNode node) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) node.requestFocus();
      });
}

String? _checkEmail(TextEditingController email) {
  // The keyboard of a phone adds a space after a suggestion.
  final address = email.text.trim();
  if (address != email.text) email.text = address;
  if (address.isEmpty) return 'Enter your email address';
  if (!RegExp(r'^\S+@\S+\.\S+$').hasMatch(address)) {
    return 'Enter an email address, like name@example.com';
  }
  return null;
}

String? _checkNewPassword(String password) => password.length < _passwordLength
    ? 'Use at least $_passwordLength characters'
    : null;

/// 90 is "1:30".
String _clock(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
