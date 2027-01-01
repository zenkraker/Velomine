import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:velomine_api/api.dart';

import '../../core/failure.dart';
import '../../core/providers.dart';
import '../../core/result.dart';
import '../../core/session.dart';

part 'auth_data.g.dart';

/// The version of velomine.eu/terms/ this app asks about. The server refuses any other, so a member never agrees to
/// terms they were not shown.
const termsVersion = 1;

/// The sign-in endpoints as values: the ViewModels never see an exception.
///
/// Signing in and up already answer with [AuthProblem]; the two password
/// endpoints answer with a `Result` like every other data source.
class AuthData {
  AuthData(this._session);

  final Session _session;

  Future<({AuthProblem? problem, bool needsCode})> signIn(
    String email,
    String password, {
    bool rememberMe = true,
    String? code,
  }) => _session.signIn(email, password, rememberMe: rememberMe, code: code);

  Future<({AuthProblem? problem, bool approved, bool needsConfirmation})>
  signUp(String email, String displayName, String password) =>
      _session.signUp(email, displayName, password);

  void retryRestore() => _session.retryRestore();

  Future<Result<void>> forgotPassword(String email) => _session.accounts
      .forgotPassword(ForgotPasswordRequest(email: email.trim()))
      .guard(FailureAction.resetPassword);

  Future<Result<void>> resendVerification(String email) => _session.accounts
      .resendVerification(ResendVerificationRequest(email: email.trim()))
      .guard(FailureAction.resendVerification);

  Future<Result<void>> verifyEmail({
    required String email,
    required String token,
  }) => _session.accounts
      .verifyEmail(VerifyEmailRequest(email: email.trim(), token: token))
      .guard(FailureAction.verifyEmail);

  /// Leaves the address of the member's Google account, which Google Play needs to invite them to the Android test.
  Future<Result<void>> joinAndroidTest(String email) => _session.earlyAccess
      .joinAndroidTest(JoinAndroidTestRequest(email: email))
      .guard(FailureAction.joinAndroidTest);

  /// Accepts the terms on screen, and allows health data only when [allowHealthData] says so.
  Future<Result<void>> acceptTerms({required bool allowHealthData}) async {
    final result = await _session.accounts
        .acceptTerms(
          AcceptTermsRequest(
            termsVersion: termsVersion,
            accepted: true,
            allowHealthData: allowHealthData,
          ),
        )
        .guard(FailureAction.acceptTerms);
    if (result.valueOrNull case final me?) _session.adoptMe(me);
    return switch (result) {
      Ok() => const Ok(null),
      Failed(:final failure) => Failed(failure),
    };
  }

  Future<void> signOut() => _session.signOut();

  Future<Result<void>> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) => _session.accounts
      .resetPassword(
        ResetPasswordRequest(
          email: email.trim(),
          token: token,
          newPassword: newPassword.trim(),
        ),
      )
      .guard(FailureAction.resetPassword);
}

@Riverpod(keepAlive: true)
AuthData authData(Ref ref) => AuthData(ref.watch(sessionProvider));
