/*
 * Copyright (c) 2019 by Yann39.
 *
 * This file is part of CCTeam application.
 *
 * CCTeam is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * CCTeam is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with CCTeam. If not, see <http://www.gnu.org/licenses/>.
 */

import 'dart:async';
import 'dart:convert';

import 'package:ccteam/models/jwt_response.dart';
import 'package:ccteam/models/member.dart';
import 'package:ccteam/providers/message_provider.dart';
import 'package:ccteam/services/members_service.dart';
import 'package:ccteam/utils/app_environment.dart';
import 'package:ccteam/utils/custom_graphql_exception.dart';
import 'package:ccteam/utils/device_identity.dart';
import 'package:ccteam/utils/enums.dart';
import 'package:ccteam/utils/graphql_connection.dart';
import 'package:ccteam/utils/navigator_key.dart';
import 'package:ccteam/utils/strings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginProvider extends ChangeNotifier {
  final Logger _log = new Logger('LoginProvider');
  final MembersService _membersService = new MembersService();

  // message provider that can be set from the proxy provider
  late MessageProvider _messageProvider;

  // current authentication status
  AuthStatus _authStatus = AuthStatus.Unauthenticated;

  // current login process status
  LoginStatus _loginStatus = LoginStatus.EmailStep;

  // current passcode being entered for login
  String? _loginPassCode;

  // current passcode being created
  String? _firstPassCode;

  // current passcode confirmation
  String? _secondPassCode;

  // current email being enrolled
  String? _email;

  // current first name entered when preregistering
  String? firstName;

  // current last name entered when preregistering
  String? lastName;

  // current OTP being entered when confirming e-mail
  String? otp;

  // current logged member
  Member? _loggedMember;

  // current JWT token
  String? _jwtToken;

  // device binding: when a passcode login succeeds from an unrecognized
  // device, the server asks for an e-mail OTP. While that step is active,
  // [_deviceVerification] is true (so the shared OTP screen validates the
  // device instead of confirming a registration), [_deviceVerifyEmail] holds
  // the e-mail being verified, and [_pendingPasscode] holds the passcode to
  // replay once the device is trusted.
  bool _deviceVerification = false;
  String? _deviceVerifyEmail;
  String? _pendingPasscode;

  // passcode rate-limit lockout state. Populated after a 423 response
  // from the authenticate endpoint; cleared on success or once the
  // [_passcodeLockoutTimer] elapses. The keypad on the login screen
  // listens to [isPasscodeLocked] to disable input while a lockout is
  // active. The server stays the source of truth: even if the client
  // forgets the lockout (app restart), the next attempt is rejected
  // with 423 again and the state is rebuilt.
  DateTime? _passcodeLockedUntil;

  /// auto-unlock timer. When a 423 is received, we schedule this to
  /// fire at the deadline and call [clearPasscodeLockout] so the
  /// keypad re-enables automatically without any user action.
  Timer? _passcodeLockoutTimer;

  /// OTP-resend rate limit. Populated after a successful preRegister,
  /// a successful resendOtp, or a 429 from resendOtp. The OTP screen's
  /// "Renvoyer" button reads [otpResendCooldownUntil] to know whether
  /// it should disable itself and how many seconds remain.
  /// {@template otp_resend_cooldown}
  /// The server is the source of truth (the same 60 s cooldown is
  /// enforced server-side based on `member.otpDate`), so even if the
  /// client forgets the cooldown (app restart) the next request is
  /// rejected with 429 and the state is rebuilt.
  /// {@endtemplate}
  DateTime? _otpResendCooldownUntil;

  /// Companion auto-clear timer for [_otpResendCooldownUntil].
  Timer? _otpResendCooldownTimer;

  /// Cooldown duration applied locally after every successful OTP
  /// issuance (preRegister / resendOtp). Must match the server-side
  /// constant `AccountController.OTP_RESEND_COOLDOWN_SECONDS`.
  static const int _otpResendCooldownSeconds = 60;

  // constructor
  LoginProvider() {
    // as soon as it is instantiated, we check if the user needs to authenticate
    _checkUser();
  }

  Member? get loggedMember => _loggedMember;

  AuthStatus get authStatus => _authStatus;

  LoginStatus get loginStatus => _loginStatus;

  bool get isMember =>
      _loggedMember?.role == MemberRole.ROLE_MEMBER ||
      _loggedMember?.role == MemberRole.ROLE_ADMIN ||
      _loggedMember?.role == MemberRole.ROLE_DEMO;

  /// Whether the logged user sees the administration features. The demo
  /// account does too, so that every screen can be visited (its writes are
  /// refused by the demo backend).
  bool get isAdmin => _loggedMember?.role == MemberRole.ROLE_ADMIN || _loggedMember?.role == MemberRole.ROLE_DEMO;

  /// Whether the application runs the public demo (see [loginDemo]).
  bool get isDemo => AppEnvironment.isDemo;

  /// Guest member ([MemberRole.ROLE_GUEST]): can see all club content in
  /// read-only, doesn't pay a membership fee and can't participate (no event
  /// registration, no bikes/chronos). Distinct from [ROLE_USER] which is the
  /// default pending-validation role that sees nothing.
  bool get isGuest => _loggedMember?.role == MemberRole.ROLE_GUEST;

  /// Whether the logged user may VIEW club content (events, members, tracks,
  /// news, chronos…). True for members, admins and guests. Use this to gate
  /// read-only content, keep [isMember] for the actions a guest must not do
  /// (registering to events, adding bikes/chronos, liking news).
  bool get canView => isMember || isGuest;

  /// Whether the logged user is still awaiting validation ([ROLE_USER]):
  /// authenticated but neither member nor guest, so they see no content yet.
  bool get isPending => _loggedMember?.role == MemberRole.ROLE_USER;

  String? get loginPassCode => _loginPassCode;

  String? get firstPassCode => _firstPassCode;

  String? get secondPassCode => _secondPassCode;

  String? get jwtToken => _jwtToken;

  /// Whether the current OTP step is a device verification (new device) rather
  /// than a registration e-mail confirmation. Drives the shared OTP screen.
  bool get isDeviceVerification => _deviceVerification;

  /// Wall-clock time when the current lockout expires. `null` if the
  /// account is not locked. Compare against [DateTime.now] to know
  /// whether the lockout is still active.
  DateTime? get passcodeLockedUntil => _passcodeLockedUntil;

  /// Whether a lockout window is currently active.
  bool get isPasscodeLocked {
    final DateTime? until = _passcodeLockedUntil;
    return until != null && until.isAfter(DateTime.now());
  }

  /// Clear the in-memory lockout state and cancel the auto-unlock
  /// timer. Called from the scheduled timer when the deadline is
  /// reached, and from the success path so a brand new login starts
  /// clean.
  void clearPasscodeLockout() {
    _passcodeLockoutTimer?.cancel();
    _passcodeLockoutTimer = null;
    if (_passcodeLockedUntil != null) {
      _passcodeLockedUntil = null;
      _notifyListeners();
    }
  }

  /// Wall-clock time when the next OTP resend is allowed. `null` if
  /// no cooldown is active. The OTP screen's "Renvoyer" button uses
  /// this to drive its own disabled state and remaining-seconds label.
  DateTime? get otpResendCooldownUntil => _otpResendCooldownUntil;

  /// Whether the OTP resend cooldown is currently active.
  bool get isOtpResendCoolingDown {
    final DateTime? until = _otpResendCooldownUntil;
    return until != null && until.isAfter(DateTime.now());
  }

  /// Start (or restart) the OTP-resend cooldown for [seconds] seconds.
  /// Schedules a timer that calls [_clearOtpResendCooldown] at the
  /// deadline so the resend button re-enables without any user action.
  void _startOtpResendCooldown(int seconds) {
    _otpResendCooldownTimer?.cancel();
    _otpResendCooldownUntil = DateTime.now().add(Duration(seconds: seconds));
    _otpResendCooldownTimer = Timer(
      Duration(seconds: seconds),
      _clearOtpResendCooldown,
    );
    _notifyListeners();
  }

  void _clearOtpResendCooldown() {
    _otpResendCooldownTimer?.cancel();
    _otpResendCooldownTimer = null;
    if (_otpResendCooldownUntil != null) {
      _otpResendCooldownUntil = null;
      _notifyListeners();
    }
  }

  String? get email => _email;

  set email(String? email) => this._email = email;

  /// Set the current [passcode] used for login.
  set loginPassCode(String? passcode) {
    _loginPassCode = passcode;
    _notifyListeners();
  }

  /// Set the current [passcode] used in registration process.
  set firstPassCode(String? passcode) {
    _firstPassCode = passcode;
    _notifyListeners();
  }

  /// Update message provider with the specified [messageProvider].
  void updateMessageProvider(MessageProvider messageProvider) {
    _messageProvider = messageProvider;
    _notifyListeners();
  }

  /// Change the login status so that it goes back to the previous login step.
  void goToPreviousLoginStep() {
    // in device-verification mode the OTP step comes after the passcode, so
    // "back" returns there (and cancels the device verification)
    if (_deviceVerification && _loginStatus == LoginStatus.OtpStep) {
      _deviceVerification = false;
      _pendingPasscode = null;
      _setLoginStatus(LoginStatus.PasscodeStep);
      return;
    }
    switch (_loginStatus) {
      case LoginStatus.EmailStep:
        _loginStatus = LoginStatus.EmailStep;
        break;
      case LoginStatus.EmailAndInfoStep:
        _loginStatus = LoginStatus.EmailStep;
        break;
      case LoginStatus.OtpStep:
        _loginStatus = LoginStatus.EmailStep;
        break;
      case LoginStatus.PasscodeStep:
        _loginStatus = LoginStatus.EmailStep;
        break;
      case LoginStatus.CreatePasscodeStep:
        _loginStatus = LoginStatus.EmailStep;
        break;
      case LoginStatus.ConfirmPasscodeStep:
        _loginStatus = LoginStatus.CreatePasscodeStep;
        break;
      default:
        _loginStatus = LoginStatus.EmailStep;
    }
    _notifyListeners();
  }

  /// Go to the confirm password screen.
  void goToConfirmPassword() {
    _log.info("Confirming e-mail of user $_email");
    _setLoginStatus(LoginStatus.ConfirmPasscodeStep);
  }

  /// Go to the confirm password screen.
  void goToRegister() {
    _log.info("User clicked link to go to register page");
    _setLoginStatus(LoginStatus.EmailAndInfoStep);
  }

  /// Check if the user needs to authenticate.
  /// Used to be called on app start.
  /// If email is found in shared preferences and exists in the database, user will be consider as logged in.
  ///
  /// It is called from the constructor without being awaited, so any unexpected error (a plugin failing on the
  /// device for instance) is caught here, otherwise the app would stay on the loading page forever.
  Future<void> _checkUser() async {
    _log.info("Checking user...");
    _setAuthStatus(AuthStatus.Initializing);

    try {
      await _restoreSession();
    } catch (error, stackTrace) {
      _log.severe("Unexpected error while checking user, going to the login page", error, stackTrace);
      _setLoginStatus(LoginStatus.EmailStep);
      _setAuthStatus(AuthStatus.Unauthenticated);
      _messageProvider.setMessage(
        AppString.format(AppString.errorUnknown, [error.toString()]),
        MessageType.ERROR,
      );
    }
  }

  /// Restore the session stored in shared preferences (e-mail and JWT) and load the logged member from the database.
  Future<void> _restoreSession() async {
    // read shared preference to get any e-mail and JWT
    final SharedPreferences _prefs = await SharedPreferences.getInstance();
    final String? _email = _prefs.getString('email');
    final String? _jwt = _prefs.getString('jwt');

    // the app was left in the demo: talk to the demo instance, and simply log in again when there is no session to
    // restore (the demo account has no passcode)
    if (_prefs.getBool('demo') ?? false) {
      AppEnvironment.setDemo(true);
      if (_email == null || _jwt == null) {
        await loginDemo();
        return;
      }
    }

    // no e-mail found in shared preferences, it means user has to identify
    if (_email == null) {
      _log.info("Email not found in shared preferences");
      _setLoginStatus(LoginStatus.EmailStep);
      _setAuthStatus(AuthStatus.Unauthenticated);
      return;
    }

    // no JWT token found in shared preferences, it means user has to authenticate
    if (_jwt == null) {
      _log.info("JWT token not found in shared preferences");
      _setLoginStatus(LoginStatus.PasscodeStep);
      _setAuthStatus(AuthStatus.Unauthenticated);
      return;
    }

    _log.fine(
      "Email $_email and token $_jwt found in shared preferences, let's get member from database",
    );

    // set the JWT token to be used for all future GraphQL queries
    GraphQLConnection().jwtToken = _jwt;

    // retrieve full user from database, this will use and check the JWT token
    await _membersService
        .getMemberByEmail(_email)
        .timeout(Duration(seconds: 10))
        .then(
          (value) {
            _log.fine(
              "User $_email found in database and JWT token verified, consider as logged in",
            );
            _loggedMember = value;
            _setAuthStatus(AuthStatus.Authenticated);
            // this device already holds a valid session → grandfather it as a
            // trusted device so device binding doesn't force an OTP on it later
            _ensureCurrentDeviceTrusted();
          },
          onError: (error) {
            _log.info(
              "An error occurred while retrieving member from the database : $error",
            );
            // demo account not found (demo data reset…): log in to the demo again, which falls back to the login page.
            // An expired token is left to the session-expired flow below, which also logs in to the demo again
            final bool sessionExpired =
                error is CustomGraphQlException && (error.code == "token_expired" || error.code == "access_denied");
            if (AppEnvironment.isDemo && !sessionExpired) {
              loginDemo();
              return;
            }
            if (error is CustomGraphQlException) {
              // JWT token has expired
              if (error.code == "token_expired") {
                _prefs.remove('jwt');
                _messageProvider.setMessage(
                  AppString.errorTokenExpired,
                  MessageType.SESSION_EXPIRED,
                );
                return;
              }

              _setLoginStatus(LoginStatus.PasscodeStep);
              _setAuthStatus(AuthStatus.Unauthenticated);

              // member not found
              if (error.code == "member_not_found") {
                _messageProvider.setMessage(
                  AppString.format(AppString.errorEmailNotFoundInDatabase, [
                    _email,
                  ]),
                  MessageType.ERROR,
                );
              }
              // JWT token has wrong format and cannot be decoded
              else if (error.code == "wrong_token_format") {
                _messageProvider.setMessage(
                  AppString.errorTokenWrongFormat,
                  MessageType.ERROR,
                );
              }
              // JWT token has not been specified
              else if (error.code == "no_token") {
                _messageProvider.setMessage(
                  AppString.errorTokenNotFound,
                  MessageType.ERROR,
                );
              }
              // wrong credentials
              else if (error.code == "bad_credentials") {
                _messageProvider.setMessage(
                  AppString.errorBadCredentials,
                  MessageType.ERROR,
                );
              }
              // unknown error code (should never happen)
              else {
                _messageProvider.setMessage(
                  AppString.format(AppString.errorUnknown, [
                    error.code ?? "Unknown error",
                  ]),
                  MessageType.ERROR,
                );
              }
            } else if (error is TimeoutException) {
              _setAuthStatus(AuthStatus.Unauthenticated);
              _messageProvider.setMessage(
                AppString.errorServerTimeOut,
                MessageType.ERROR,
              );
            }
            // other error
            else {
              _setLoginStatus(LoginStatus.EmailStep);
              _setAuthStatus(AuthStatus.Unauthenticated);
              _log.info("Error is ${error.toString()}");
              _messageProvider.setMessage(
                AppString.format(AppString.errorUnknown, [error.toString()]),
                MessageType.ERROR,
              );
            }
          },
        );
  }

  /// Check the specified member account from the given e-mail address.
  /// It checks the registration status to know if we need to register, identify or login the user.
  Future<void> checkAccountEmail(String email) async {
    _log.info("Checking account for user $email");
    _setLoginStatus(LoginStatus.Loading);

    this._email = email;

    await _membersService
        .checkAccount(email)
        .timeout(Duration(seconds: 10))
        .then(
          (response) async {
            // account has been found with existing password and is verified
            if (response.statusCode == 200) {
              _setLoginStatus(LoginStatus.PasscodeStep);
            }
            // e-mail address is missing in the request
            else if (response.statusCode == 400) {
              _setLoginStatus(LoginStatus.EmailStep);
              _messageProvider.setMessage(
                AppString.loginEmailMissing,
                MessageType.ERROR,
              );
            }
            // no account has been found for the specified e-mail address, propose new account
            else if (response.statusCode == 404) {
              _setLoginStatus(LoginStatus.EmailStep);
              _messageProvider.setMessage(
                AppString.loginNoAccountFound,
                MessageType.ERROR,
              );
            }
            // account exists, OTP has been sent and is still valid
            else if (response.statusCode == 302) {
              _setLoginStatus(LoginStatus.OtpStep);
            }
            // account exists, OTP has been sent but is not valid anymore
            else if (response.statusCode == 417) {
              _setLoginStatus(LoginStatus.OtpStep);
            }
            // account exist, OTP has been verified, but password has not been created yet: the OTP is required again
            // to create it, so send a new one
            else if (response.statusCode == 403) {
              await resendOtp();
            }
            // unexpected status code
            else {
              _log.severe(
                "Failed to check account for user $email : ${response.body}",
              );
              _setLoginStatus(LoginStatus.EmailStep);
              _messageProvider.setMessage(
                AppString.checkAccountUnexpectedResponse,
                MessageType.ERROR,
              );
            }
          },
          onError: (error) {
            _log.severe(
              "Error while checking account for user $email : $error",
            );
            _setLoginStatus(LoginStatus.EmailStep);
            if (error is TimeoutException) {
              _messageProvider.setMessage(
                AppString.errorServerTimeOut,
                MessageType.ERROR,
              );
            } else {
              _messageProvider.setMessage(
                AppString.checkAccountError,
                MessageType.ERROR,
              );
            }
          },
        );
  }

  /// pre-register a new member according to the specified member information.
  Future<void> preRegisterMember() async {
    _log.info(
      "Pre-registering user ${this.firstName} ${this.lastName} ($_email)",
    );
    _setLoginStatus(LoginStatus.Loading);

    await _membersService
        .preRegister(this.firstName!, this.lastName!, _email!)
        .timeout(Duration(seconds: 10))
        .then(
          (response) async {
            // member has been pre-registered successfully
            if (response.statusCode == 201) {
              await _clearStoredOtpTimer();
              // start the resend cooldown so the user can't immediately spam "Renvoyer"
              _startOtpResendCooldown(_otpResendCooldownSeconds);
              _setLoginStatus(LoginStatus.OtpStep);
            }
            // e-mail address, first name, or last name is missing from the request
            else if (response.statusCode == 400) {
              _setLoginStatus(LoginStatus.EmailAndInfoStep);
              _messageProvider.setMessage(
                AppString.preRegisterMissingData,
                MessageType.ERROR,
              );
            }
            // e-mail address already exists
            else if (response.statusCode == 409) {
              _setLoginStatus(LoginStatus.EmailAndInfoStep);
              _messageProvider.setMessage(
                AppString.loginAccountEmailAlreadyExist,
                MessageType.ERROR,
              );
            }
            // member successfully created but the confirmation e-mail failed to be sent
            else if (response.statusCode == 207) {
              await _clearStoredOtpTimer();
              _startOtpResendCooldown(_otpResendCooldownSeconds);
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.format(
                  AppString.preRegisterConfirmationEmailNotSent,
                  [_email!],
                ),
                MessageType.WARNING,
              );
            }
            // unexpected status code
            else {
              _log.severe(
                "Failed to pre-register user $_email : ${response.body}",
              );
              _setLoginStatus(LoginStatus.EmailAndInfoStep);
              _messageProvider.setMessage(
                AppString.preRegisterUnexpectedResponse,
                MessageType.ERROR,
              );
            }
          },
          onError: (error) {
            _log.severe("Error while pre-registering user $_email : $error");
            _setLoginStatus(LoginStatus.EmailAndInfoStep);
            if (error is TimeoutException) {
              _messageProvider.setMessage(
                AppString.errorServerTimeOut,
                MessageType.ERROR,
              );
            } else {
              _messageProvider.setMessage(
                AppString.preRegisterError,
                MessageType.ERROR,
              );
            }
          },
        );
  }

  /// Resend the OTP to the user corresponding to the specified e-mail address.
  Future<void> resendOtp() async {
    _log.info("Resending OTP to user $_email");
    _setLoginStatus(LoginStatus.Loading);

    await _membersService
        .resendOtp(_email!)
        .timeout(Duration(seconds: 10))
        .then(
          (response) async {
            // OTP has been resent successfully
            if (response.statusCode == 200) {
              // store the OTP sent date in the shared preferences for timer
              final SharedPreferences prefs =
                  await SharedPreferences.getInstance();
              prefs.setString(
                'otpDate',
                DateTime.now().millisecondsSinceEpoch.toString(),
              );
              await _clearStoredOtpTimer();
              // arm a fresh cooldown so the next resend is also rate-limited locally
              _startOtpResendCooldown(_otpResendCooldownSeconds);
              _setLoginStatus(LoginStatus.OtpStep);
            }
            // e-mail address is missing in the request
            else if (response.statusCode == 400) {
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.resendOtpMissingData,
                MessageType.ERROR,
              );
            }
            // no account has been found for the specified e-mail address
            else if (response.statusCode == 404) {
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.resendOtpNoAccountFound,
                MessageType.ERROR,
              );
            }
            // cooldown not elapsed yet (the user managed to call resend despite the UI guard — e.g. app restart)
            else if (response.statusCode == 429) {
              final int? secondsLeft = _extractSecondsLeft(response.body);
              if (secondsLeft != null && secondsLeft > 0) {
                _startOtpResendCooldown(secondsLeft);
              }
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.format(AppString.resendOtpTooSoon, [
                  secondsLeft ?? _otpResendCooldownSeconds,
                ]),
                MessageType.WARNING,
              );
            }
            // the OTP has been successfully updated but the mail failed to be sent
            else if (response.statusCode == 207) {
              await _clearStoredOtpTimer();
              _startOtpResendCooldown(_otpResendCooldownSeconds);
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.format(AppString.resendOtpEmailNotSent, [_email!]),
                MessageType.WARNING,
              );
            }
            // unexpected status code
            else {
              _log.severe(
                "Failed to resend OTP to user $_email : ${response.body}",
              );
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.resendOtpUnexpectedResponse,
                MessageType.ERROR,
              );
            }
          },
          onError: (error) {
            _log.severe("Error while resending OTP to user $_email : $error");
            _setLoginStatus(LoginStatus.OtpStep);
            if (error is TimeoutException) {
              _messageProvider.setMessage(
                AppString.errorServerTimeOut,
                MessageType.ERROR,
              );
            } else {
              _messageProvider.setMessage(
                AppString.resendOtpError,
                MessageType.ERROR,
              );
            }
          },
        );
  }

  /// Confirm the user e-mail address according to specified OTP.
  Future<void> confirmEmail() async {
    _log.info("Confirming e-mail of user $_email");

    await _membersService
        .confirmEmail(_email!, otp!)
        .timeout(Duration(seconds: 10))
        .then(
          (response) async {
            // e-mail has been verified successfully
            if (response.statusCode == 202) {
              _setLoginStatus(LoginStatus.CreatePasscodeStep);
            }
            // e-mail address or OTP is missing from the request
            else if (response.statusCode == 400) {
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.confirmEmailMissingData,
                MessageType.ERROR,
              );
            }
            // e-mail address has not been found in the database
            else if (response.statusCode == 404) {
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.confirmEmailNoAccountFound,
                MessageType.ERROR,
              );
            }
            // the specified OTP has expired
            else if (response.statusCode == 406) {
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.confirmEmailOtpExpired,
                MessageType.ERROR,
              );
            }
            // the specified OTP does not match the one from the database
            else if (response.statusCode == 401) {
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.confirmEmailWrongOtp,
                MessageType.ERROR,
              );
            }
            // too many wrong attempts, the OTP is blocked
            else if (response.statusCode == 429) {
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.confirmEmailTooManyAttempts,
                MessageType.ERROR,
              );
            }
            // unexpected status code
            else {
              _log.severe(
                "Failed to confirm e-mail for user $_email : ${response.body}",
              );
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                AppString.confirmEmailUnexpectedResponse,
                MessageType.ERROR,
              );
            }
          },
          onError: (error) {
            _log.severe(
              "Error while confirming e-mail for user $_email : $error",
            );
            _setLoginStatus(LoginStatus.OtpStep);
            if (error is TimeoutException) {
              _messageProvider.setMessage(
                AppString.errorServerTimeOut,
                MessageType.ERROR,
              );
            } else {
              _messageProvider.setMessage(
                AppString.confirmEmailError,
                MessageType.ERROR,
              );
            }
          },
        );
  }

  /// Complete user registration according to the specified member information.
  Future<void> completeRegistration(String passcode) async {
    _log.info("Completing registration of user $_email");
    await _membersService
        .completeRegistration(_email!, passcode, otp!)
        .timeout(Duration(seconds: 10))
        .then(
          (response) async {
            // account has been created successfully
            if (response.statusCode == 200) {
              otp = null;
              _setLoginStatus(LoginStatus.PasscodeStep);
            }
            // e-mail address, password or OTP is missing from the request
            else if (response.statusCode == 400) {
              _setLoginStatus(LoginStatus.ConfirmPasscodeStep);
              _messageProvider.setMessage(
                AppString.completeRegistrationMissingData,
                MessageType.ERROR,
              );
            }
            // member not found in the database
            else if (response.statusCode == 404) {
              _setLoginStatus(LoginStatus.ConfirmPasscodeStep);
              _messageProvider.setMessage(
                AppString.completeRegistrationNoAccountFound,
                MessageType.ERROR,
              );
            }
            // the account already has a password (a previous attempt succeeded but its response was lost for instance)
            else if (response.statusCode == 409) {
              otp = null;
              _setLoginStatus(LoginStatus.PasscodeStep);
              _messageProvider.setMessage(
                AppString.completeRegistrationAlreadyDone,
                MessageType.WARNING,
              );
            }
            // the OTP has expired, is not the last one sent anymore or is blocked, go back to the OTP screen
            else if (response.statusCode == 406 || response.statusCode == 401 || response.statusCode == 429) {
              otp = null;
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(
                response.statusCode == 406
                    ? AppString.completeRegistrationOtpExpired
                    : response.statusCode == 401
                    ? AppString.confirmEmailWrongOtp
                    : AppString.confirmEmailTooManyAttempts,
                MessageType.ERROR,
              );
            }
            // unexpected status code
            else {
              _log.severe(
                "Failed to complete registration for user $_email : ${response.body}",
              );
              _setLoginStatus(LoginStatus.CreatePasscodeStep);
              _messageProvider.setMessage(
                AppString.completeRegistrationUnexpectedResponse,
                MessageType.ERROR,
              );
            }
          },
          onError: (error) {
            _log.severe(
              "Error while completing registration for user $_email : $error",
            );
            _setLoginStatus(LoginStatus.CreatePasscodeStep);
            if (error is TimeoutException) {
              _messageProvider.setMessage(
                AppString.errorServerTimeOut,
                MessageType.ERROR,
              );
            } else {
              _messageProvider.setMessage(
                AppString.completeRegistrationError,
                MessageType.ERROR,
              );
            }
          },
        );
  }

  /// Log in the specified [member] identified by email and password.
  Future<void> loginMember(String passcode) async {
    _setAuthStatus(AuthStatus.Authenticating);
    _setLoginStatus(LoginStatus.Loading);

    // keep the passcode so we can replay the login after a device verification
    _pendingPasscode = passcode;

    // get email from shared preferences if present
    String? email;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('email')) {
      email = prefs.get('email') as String?;
    }

    // no email found in shared preferences, get current email from enrollment process
    if (email == null) {
      _log.info("No email found in shared preferences");
      email = _email;
    }

    // device-binding secret sent along the passcode so the server can tell
    // whether this device is already trusted
    final String deviceSecret = await DeviceIdentity.getOrCreateSecret();

    _log.info("Logging in user $email");

    await _membersService
        .authenticate(email!, passcode, deviceSecret)
        .timeout(Duration(seconds: 10))
        .then(
          (response) async {
            // status OK, check response and get the JWT token
            if (response.statusCode == 200) {
              _log.info(
                "User $email successfully authenticated and got a JWT token",
              );

              // get and store JWT token
              final JwtResponse jwt = JwtResponse.fromJson(
                json.decode(response.body),
              );
              _jwtToken = jwt.jwtToken;

              // set the JWT token to be used for all future GraphQL queries
              GraphQLConnection().jwtToken = _jwtToken;
              _log.info("JWT token set for member $email : $_jwtToken");

              // get the full member from the database
              await _membersService
                  .getMemberByEmail(email!)
                  .timeout(Duration(seconds: 10))
                  .then(
                    (m) async {
                      _log.info(
                        "Member ${m.email} successfully retrieved from database with role ${m.role}",
                      );

                      // store the user's e-mail and token in the shared preferences
                      final SharedPreferences prefs =
                          await SharedPreferences.getInstance();

                      if (m.email != null) {
                        prefs.setString('email', m.email!);
                      } else {
                        _log.severe(
                          "Retrieved member has a null email address!",
                        );
                      }

                      if (_jwtToken != null) {
                        prefs.setString('jwt', _jwtToken!);
                      } else {
                        _log.severe(
                          "JWT token is null after successful authentication!",
                        );
                      }

                      _loggedMember = m;
                      // successful auth → the server has cleared its
                      // lockout state; mirror that locally and cancel
                      // any pending auto-unlock timer so we don't
                      // leak it across logins.
                      clearPasscodeLockout();
                      // device binding done for this login, clear transient state
                      _deviceVerification = false;
                      _pendingPasscode = null;
                      _setAuthStatus(AuthStatus.Authenticated);
                      _setLoginStatus(LoginStatus.EmailStep);
                      // make sure this device is registered as trusted (grandfathers
                      // an already-authenticated device, and enrolls a member's first
                      // device after registration). Best-effort, never blocks login.
                      _ensureCurrentDeviceTrusted();
                    },
                    onError: (error) {
                      _log.info(
                        "Error while getting member with email $email from database: $error",
                      );
                      _loggedMember = null;
                      _jwtToken = null;
                      GraphQLConnection().jwtToken = null;
                      _setAuthStatus(AuthStatus.Unauthenticated);
                      _setLoginStatus(LoginStatus.PasscodeStep);

                      if (error is CustomGraphQlException) {
                        // member not found
                        if (error.code == "member_not_found") {
                          _messageProvider.setMessage(
                            AppString.format(
                              AppString.errorEmailNotFoundInDatabase,
                              [email ?? ""],
                            ),
                            MessageType.ERROR,
                          );
                        }
                        // JWT token has expired
                        else if (error.code == "token_expired") {
                          prefs.remove('jwt');
                          _messageProvider.setMessage(
                            AppString.errorTokenExpired,
                            MessageType.SESSION_EXPIRED,
                          );
                        }
                        // JWT token has wrong format and cannot be decoded
                        else if (error.code == "wrong_token_format") {
                          _messageProvider.setMessage(
                            AppString.errorTokenWrongFormat,
                            MessageType.ERROR,
                          );
                        }
                        // JWT token has not been specified
                        else if (error.code == "no_token") {
                          _messageProvider.setMessage(
                            AppString.errorTokenNotFound,
                            MessageType.ERROR,
                          );
                        }
                        // wrong credentials
                        else if (error.code == "bad_credentials") {
                          _messageProvider.setMessage(
                            AppString.errorBadCredentials,
                            MessageType.ERROR,
                          );
                        }
                        // unknown error code (should never happen)
                        else {
                          _messageProvider.setMessage(
                            AppString.format(AppString.errorUnknown, [
                              error.code ?? "Unknown error",
                            ]),
                            MessageType.ERROR,
                          );
                        }
                      } else if (error is TimeoutException) {
                        _messageProvider.setMessage(
                          AppString.errorServerTimeOut,
                          MessageType.ERROR,
                        );
                      } else {
                        _log.info("Error is ${error.toString()}");
                        _messageProvider.setMessage(
                          AppString.format(AppString.errorUnknown, [
                            error.toString(),
                          ]),
                          MessageType.ERROR,
                        );
                      }
                    },
                  );
            }
            // wrong credentials
            else if (response.statusCode == 401) {
              _log.info(
                "Failed to authenticate member $email, wrong username or password",
              );
              _setAuthStatus(AuthStatus.Unauthenticated);
              _setLoginStatus(LoginStatus.PasscodeStep);
              // parse the optional body: when the e-mail is known the
              // server includes `attemptsLeft` so we can warn the user
              // before the next lockout. For unknown e-mails the body
              // is empty and we fall back to the generic error.
              final int? attemptsLeft = _extractAttemptsLeft(response.body);
              if (attemptsLeft != null) {
                final String message = attemptsLeft <= 1
                    ? AppString.passcodeOneAttemptLeft
                    : AppString.format(AppString.passcodeAttemptsLeft, [
                        attemptsLeft,
                      ]);
                _messageProvider.setMessage(message, MessageType.WARNING);
              } else {
                _messageProvider.setMessage(
                  AppString.errorBadCredentials,
                  MessageType.ERROR,
                );
              }
            }
            // device verification required: the passcode is correct, but this
            // device is not trusted yet. Switch to the OTP screen (device mode)
            // and send a code so the user can enroll this device.
            else if (response.statusCode == 428) {
              _log.info("Device not trusted for $email, e-mail verification required");
              _email = email;
              _deviceVerifyEmail = email;
              _deviceVerification = true;
              _setAuthStatus(AuthStatus.Unauthenticated);
              _setLoginStatus(LoginStatus.OtpStep);
              try {
                await _membersService.resendOtp(email!);
              } catch (e) {
                _log.warning("Failed to send device-verification OTP ($e)");
              }
            }
            // account locked due to too many failed attempts
            else if (response.statusCode == 423) {
              _log.info(
                "Failed to authenticate member $email, account is locked",
              );
              _setAuthStatus(AuthStatus.Unauthenticated);
              _setLoginStatus(LoginStatus.PasscodeStep);
              final int? secondsLeft = _extractLockedUntilSeconds(
                response.body,
              );
              if (secondsLeft != null && secondsLeft > 0) {
                _passcodeLockedUntil = DateTime.now().add(
                  Duration(seconds: secondsLeft),
                );
                // schedule an auto-unlock so the keypad re-enables
                // itself at the deadline without any user action.
                _passcodeLockoutTimer?.cancel();
                _passcodeLockoutTimer = Timer(
                  Duration(seconds: secondsLeft),
                  () => clearPasscodeLockout(),
                );
                _messageProvider.setMessage(
                  AppString.format(AppString.passcodeLocked, [
                    _formatLockoutDuration(secondsLeft),
                  ]),
                  MessageType.ERROR,
                );
              } else {
                // defensive: server said locked but didn't say for
                // how long. Still inform the user — keypad stays
                // enabled, they'll just get another 423 on retry.
                _messageProvider.setMessage(
                  AppString.format(AppString.passcodeLocked, [
                    AppString.passcodeLockedFallback,
                  ]),
                  MessageType.ERROR,
                );
              }
            }
            // unexpected status code
            else {
              _log.info(
                "Failed to authenticate user $email : ${response.body}",
              );
              _setAuthStatus(AuthStatus.Unauthenticated);
              _setLoginStatus(LoginStatus.PasscodeStep);
              _messageProvider.setMessage(
                AppString.loginMemberUnexpectedResponse,
                MessageType.ERROR,
              );
            }
          },
          onError: (error) {
            _log.info(
              "Error while authenticating user with e-mail $email ($error)",
            );
            _loggedMember = null;
            _jwtToken = null;
            GraphQLConnection().jwtToken = null;
            _setAuthStatus(AuthStatus.Unauthenticated);
            _setLoginStatus(LoginStatus.PasscodeStep);
            if (error is TimeoutException) {
              _messageProvider.setMessage(
                AppString.errorServerTimeOut,
                MessageType.ERROR,
              );
            } else {
              _messageProvider.setMessage(
                AppString.loginMemberError,
                MessageType.ERROR,
              );
            }
          },
        );
  }

  /// Log in as the public demo account, on the demo instance of the backend.
  ///
  /// No e-mail, passcode or device verification: the demo instance gives a
  /// token to anyone, on a database of fictitious data, and refuses every
  /// write. The session is stored like a regular one (plus a `demo` flag) so
  /// the app reopens in the demo, until [logoutMember].
  Future<void> loginDemo() async {
    _log.info("Logging in to the demo");
    _setAuthStatus(AuthStatus.Authenticating);
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    try {
      final http.Response response = await _membersService.demoLogin().timeout(Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw Exception("Unexpected demo login response ${response.statusCode}");
      }
      final Map<String, dynamic> body = json.decode(response.body);
      final String jwtToken = JwtResponse.fromJson(body).jwtToken!;
      final String email = body['email'];

      AppEnvironment.setDemo(true);
      _jwtToken = jwtToken;
      GraphQLConnection().jwtToken = jwtToken;
      final Member member = await _membersService.getMemberByEmail(email).timeout(Duration(seconds: 10));

      await prefs.setBool('demo', true);
      await prefs.setString('email', email);
      await prefs.setString('jwt', jwtToken);
      _loggedMember = member;
      _setLoginStatus(LoginStatus.EmailStep);
      _setAuthStatus(AuthStatus.Authenticated);
    } catch (error) {
      _log.severe("Error while logging in to the demo ($error)");
      await _leaveDemo(prefs);
      _setLoginStatus(LoginStatus.EmailStep);
      _setAuthStatus(AuthStatus.Unauthenticated);
      _messageProvider.setMessage(
        error is TimeoutException ? AppString.errorServerTimeOut : AppString.demoLoginError,
        MessageType.ERROR,
      );
    }
  }

  /// Forget the demo session and talk to the production instance again.
  Future<void> _leaveDemo(SharedPreferences prefs) async {
    await prefs.remove('demo');
    await prefs.remove('email');
    await prefs.remove('jwt');
    _loggedMember = null;
    _jwtToken = null;
    GraphQLConnection().jwtToken = null;
    AppEnvironment.setDemo(false);
  }

  /// Called by the shared OTP screen when the user submits a code. Routes to
  /// the device-verification flow when a new-device login is in progress,
  /// otherwise to the registration e-mail confirmation.
  Future<void> submitOtp() async {
    if (_deviceVerification) {
      await _verifyDeviceAndLogin();
    } else {
      await confirmEmail();
    }
  }

  /// Validate the OTP to trust this device, then replay the pending passcode
  /// login (now that the device is trusted, the server issues a token).
  Future<void> _verifyDeviceAndLogin() async {
    _setLoginStatus(LoginStatus.Loading);
    final String deviceSecret = await DeviceIdentity.getOrCreateSecret();
    await _membersService
        .verifyDevice(_deviceVerifyEmail!, otp!, deviceSecret, DeviceIdentity.label)
        .timeout(Duration(seconds: 10))
        .then(
          (response) async {
            // device trusted → mark it locally and replay the passcode login
            if (response.statusCode == 200) {
              await DeviceIdentity.setEnrolled();
              _deviceVerification = false;
              await loginMember(_pendingPasscode!);
            }
            // OTP does not match
            else if (response.statusCode == 401) {
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(AppString.confirmEmailWrongOtp, MessageType.ERROR);
            }
            // too many wrong attempts, the OTP is blocked
            else if (response.statusCode == 429) {
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(AppString.confirmEmailTooManyAttempts, MessageType.ERROR);
            }
            // OTP expired
            else if (response.statusCode == 406) {
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(AppString.confirmEmailOtpExpired, MessageType.ERROR);
            }
            // e-mail not found
            else if (response.statusCode == 404) {
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(AppString.confirmEmailNoAccountFound, MessageType.ERROR);
            }
            // unexpected
            else {
              _log.severe("Failed to verify device for $_deviceVerifyEmail : ${response.body}");
              _setLoginStatus(LoginStatus.OtpStep);
              _messageProvider.setMessage(AppString.confirmEmailUnexpectedResponse, MessageType.ERROR);
            }
          },
          onError: (error) {
            _log.severe("Error while verifying device for $_deviceVerifyEmail : $error");
            _setLoginStatus(LoginStatus.OtpStep);
            if (error is TimeoutException) {
              _messageProvider.setMessage(AppString.errorServerTimeOut, MessageType.ERROR);
            } else {
              _messageProvider.setMessage(AppString.confirmEmailError, MessageType.ERROR);
            }
          },
        );
  }

  /// Register the current device as trusted on the backend if not already done
  /// (device-binding "grandfathering"). Best-effort: silently retried on the
  /// next launch if it fails, and never surfaces an error to the user.
  Future<void> _ensureCurrentDeviceTrusted() async {
    // the demo account has no device binding (and the demo instance refuses writes)
    if (AppEnvironment.isDemo) return;
    try {
      if (await DeviceIdentity.isEnrolled()) return;
      final String deviceSecret = await DeviceIdentity.getOrCreateSecret();
      final bool ok = await _membersService.trustCurrentDevice(deviceSecret, DeviceIdentity.label);
      if (ok) await DeviceIdentity.setEnrolled();
    } catch (error) {
      _log.warning("Failed to enroll current device as trusted ($error)");
    }
  }

  /// Sync the in-memory logged member with the version returned from a
  /// profile edit (called from add_edit_member.submitForm). Only applies
  /// when the edited member matches the logged-in user — i.e. when a
  /// member edits their own profile — so widgets bound to the logged
  /// member (drawer header, etc.) reflect the latest avatar / fields.
  void updateLoggedMember(Member updatedMember) {
    if (_loggedMember?.id != null && _loggedMember!.id == updatedMember.id) {
      _loggedMember = updatedMember;
      _notifyListeners();
    }
  }

  /// Re-fetch the logged member from the backend and rebind it.
  ///
  /// Used as a "refresh everything that hangs off the user" hook
  /// after any mutation that affects the member's associated data —
  /// event registrations, membership fees, bikes, board role, etc.
  /// Widgets bound to [LoginProvider] (notably the home stats panel)
  /// then rebuild with the fresh `loggedMember`, and proxy providers
  /// downstream of `LoginProvider` also re-pull their state via their
  /// `updateLoginProvider` hook.
  ///
  /// Safe to await: silently no-ops when no member is currently
  /// logged in, and swallows fetch failures (we don't want a flaky
  /// refresh to bubble up over a successful mutation).
  Future<void> refreshLoggedMember() async {
    final String? email = _loggedMember?.email;
    if (email == null) return;
    try {
      final Member updated = await _membersService.getMemberByEmail(email);
      _loggedMember = updated;
      _notifyListeners();
    } catch (e, st) {
      _log.warning("Failed to refresh logged member: $e", e, st);
    }
  }

  /// Change the header palette of the currently logged member.
  ///
  /// Used by the "Mon compte" hub which is the canonical place to
  /// customise the user's own header colours. Passing `null` resets
  /// the choice (the client then falls back to the seed-based
  /// default in the picker).
  ///
  /// The mutation's projection is intentionally narrow (id, palette
  /// only), so we follow it up with [refreshLoggedMember] to avoid
  /// wiping the full member object (fees, events, bikes…). On
  /// failure we surface a generic error snackbar via [MessageProvider]
  /// but never throw — the caller is a fire-and-forget tap handler.
  Future<void> updateMyHeaderPalette(int? palette) async {
    final int? id = _loggedMember?.id;
    if (id == null) return;
    try {
      await _membersService.setMemberPalette(id, palette);
      await refreshLoggedMember();
    } catch (error) {
      _log.warning("Failed to update header palette: $error");
      _messageProvider.setMessage(
        AppString.memberUpdateFailed,
        MessageType.ERROR,
      );
    }
  }

  /// Log out the current member, or leave the demo.
  Future<void> logoutMember() async {
    _log.info("Logging out user ${_loggedMember?.email}");
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (AppEnvironment.isDemo) {
      await _leaveDemo(prefs);
    }
    prefs.remove('email');
    _loggedMember = null;
    _jwtToken = null;
    prefs.remove('jwt');
    _setLoginStatus(LoginStatus.EmailStep);
    _setAuthStatus(AuthStatus.Unauthenticated);
  }

  /// Handle a session expiration: clear the JWT and the in-memory state but
  /// keep the e-mail in shared preferences, so the user can re-authenticate
  /// straight from the passcode screen without having to type the e-mail
  /// again.
  Future<void> handleSessionExpired() async {
    _log.info("Session expired for user ${_loggedMember?.email}");
    // the demo account has no passcode, simply log in to the demo again
    if (AppEnvironment.isDemo) {
      await loginDemo();
      return;
    }
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('jwt');
    _loggedMember = null;
    _jwtToken = null;
    GraphQLConnection().jwtToken = null;
    _setLoginStatus(LoginStatus.PasscodeStep);
    _setAuthStatus(AuthStatus.Unauthenticated);
  }

  @override
  void dispose() {
    _passcodeLockoutTimer?.cancel();
    _otpResendCooldownTimer?.cancel();
    super.dispose();
  }

  /// Parse the `secondsLeft` field from a 429 resendOtp response.
  /// Returns null when the body is missing or malformed — caller
  /// falls back to the default cooldown duration.
  int? _extractSecondsLeft(String body) {
    if (body.isEmpty) return null;
    try {
      final dynamic decoded = json.decode(body);
      if (decoded is Map && decoded['secondsLeft'] != null) {
        final dynamic v = decoded['secondsLeft'];
        if (v is num) return v.toInt();
      }
    } catch (_) {
      // body was not JSON — no info
    }
    return null;
  }

  /// Turn a lockout duration (seconds) into a human-readable label
  /// for the snackbar, in French. Uses the coarsest meaningful unit
  /// — our lockout values are 60 s / 5 min / 15 min / 1 h, so we get
  /// "1 minute", "5 minutes", "15 minutes", "1 heure" naturally.
  String _formatLockoutDuration(int seconds) {
    if (seconds < 60) {
      return seconds == 1 ? '1 seconde' : '$seconds secondes';
    }
    if (seconds < 3600) {
      final int minutes = (seconds / 60).round();
      return minutes == 1 ? '1 minute' : '$minutes minutes';
    }
    final int hours = (seconds / 3600).round();
    return hours == 1 ? '1 heure' : '$hours heures';
  }

  /// Parse the `attemptsLeft` field from a 401 authenticate response.
  /// Returns null when the body is empty, malformed, or doesn't carry
  /// the field (typically the case for unknown e-mail addresses where
  /// we intentionally don't leak any info).
  int? _extractAttemptsLeft(String body) {
    if (body.isEmpty) return null;
    try {
      final dynamic decoded = json.decode(body);
      if (decoded is Map && decoded['attemptsLeft'] is int) {
        return decoded['attemptsLeft'] as int;
      }
    } catch (_) {
      // body was not JSON — that's fine, just no info
    }
    return null;
  }

  /// Parse the `lockedUntilSeconds` field from a 423 authenticate
  /// response. Returns null when the body is missing the field, in
  /// which case the caller falls back to a generic "locked" message.
  int? _extractLockedUntilSeconds(String body) {
    if (body.isEmpty) return null;
    try {
      final dynamic decoded = json.decode(body);
      if (decoded is Map && decoded['lockedUntilSeconds'] != null) {
        final dynamic v = decoded['lockedUntilSeconds'];
        if (v is num) return v.toInt();
      }
    } catch (_) {
      // body was not JSON — no countdown info
    }
    return null;
  }

  /// Remove the persisted OTP-countdown timestamp from
  /// SharedPreferences.
  ///
  /// [TimerProvider] persists the start time of an OTP countdown in
  /// the `otp_timer` key so it can resume the remaining time if the
  /// user navigates away and back. The key is, however, never cleaned
  /// up on its own — so a previous (now-defunct) registration attempt
  /// would otherwise make [TimerProvider.resumeOrStartCountDown]
  /// re-load a stale, already-expired timestamp the next time the
  /// user reaches the OTP screen, showing "00:00" instead of a fresh
  /// 10-min countdown.
  ///
  /// Called whenever the server issues a fresh OTP (currently:
  /// [preRegisterMember] success path) so the next mount of the OTP
  /// screen starts from a clean state.
  Future<void> _clearStoredOtpTimer() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('otp_timer');
  }

  /// Notify all the registered listeners of this provider.
  void _notifyListeners() {
    _log.info("Notifying listeners of LoginProvider");
    notifyListeners();
  }

  /// Change the current authentication [status].
  void _setAuthStatus(AuthStatus status) {
    final bool becomesAuthenticated =
        status == AuthStatus.Authenticated &&
        _authStatus != AuthStatus.Authenticated;
    _authStatus = status;
    // dismiss any snackbar that might still be on screen
    if (becomesAuthenticated) {
      scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
    }
    _notifyListeners();
  }

  /// Change the current login [status].
  void _setLoginStatus(LoginStatus status) {
    // if we go to login passcode, always clear it first
    if (status == LoginStatus.PasscodeStep) {
      _loginPassCode = null;
    }
    _loginStatus = status;
    _notifyListeners();
  }
}
