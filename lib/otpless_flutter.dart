import 'otpless_flutter_platform_interface.dart';
import 'package:otpless_headless_flutter/otpless_flutter_method_channel.dart';
import 'package:otpless_headless_flutter/models.dart';

export 'package:otpless_headless_flutter/models.dart' show OtplessSslPinning, OtplessConfigKey, SimBindingState;

class Otpless {
  final MethodChannelOtplessFlutter _otplessChannel =
      MethodChannelOtplessFlutter();

  Future<String?> getPlatformVersion() {
    return OtplessFlutterPlatform.instance.getPlatformVersion();
  }

  Future<bool> isWhatsAppInstalledForAndroid() async {
    return _otplessChannel.isWhatsAppInstalled();
  }

  /*
    start headless
  */
  Future<void> start(
      OtplessResultCallback callback, Map<String, dynamic> jsonObject) {
    return _otplessChannel.start(callback, jsonObject);
  }

  /// Initialises the native OTPLESS SDK for [appId].
  ///
  /// [sslPinning] opts in to SSL certificate pinning of the OTPLESS backend on
  /// both Android and iOS. It defaults to [OtplessSslPinning.disabled], so
  /// existing integrations see no behaviour change. With pinning enabled, a
  /// failed pin check surfaces as `responseType: "FAILED"`, `statusCode: 5004`
  /// in the response callback and no auth request is sent.
  ///
  /// [loginUri] is the deep-link URI the native SDK returns to after OAuth
  /// channels. Defaults to `null`, in which case the SDK derives
  /// `otpless.<appid>://otpless`.
  ///
  /// [config] carries optional SDK settings keyed by [OtplessConfigKey]. For
  /// example, `{OtplessConfigKey.disableOtpAutoRead: "true"}` turns off OTP
  /// auto-read on Android. Defaults to empty, which keeps native defaults.
  Future<void> initialize(
    String appId, {
    OtplessSslPinning sslPinning = OtplessSslPinning.disabled,
    String? loginUri,
    Map<OtplessConfigKey, String> config = const {},
  }) async {
    await _otplessChannel.initialize(
      appId,
      sslPinning: sslPinning,
      loginUri: loginUri,
      config: config,
    );
  }

  Future<void> setResponseCallback(OtplessResultCallback callback) {
    return _otplessChannel.setResponseCallback(callback);
  }

  Future<void> setDevLogging(bool isEnabled) {
    return _otplessChannel.setDevLogging(isEnabled);
  }

  Future<void> commitResponse(final dynamic response) async {
    return await _otplessChannel.commitResponse(response);
  }

  Future<bool> initTrueCaller(final OtplessTruecallerRequest? request) async {
    return await _otplessChannel.initTrueCaller(request);
  }

  Future<bool> isSdkReady() async {
    return await _otplessChannel.isSdkReady();
  }

  Future<bool> startOnetap(
      OtplessResultCallback callback, OtplessAuthConfig config) async {
    return await _otplessChannel.startOnetap(callback, config);
  }

  Future<void> startInBackground(
      OtplessResultCallback callback, Map<String, dynamic> jsonObject) async {
    return _otplessChannel.startInBackground(callback, jsonObject);
  }

  Future<bool> sendUserAuthEvent(
      AuthEvent event, bool fallback, ProviderType providerType,
      {Map<String, dynamic>? providerInfo}) async {
    return await _otplessChannel.sendUserAuthEvent(
        event, fallback, providerType,
        providerInfo: providerInfo);
  }

  Future<void> setMfaEnabled(bool enabled) async {
    return _otplessChannel.setMfaEnabled(enabled);
  }

  Future<void> initSession(String appId) async {
    return _otplessChannel.initSession(appId);
  }

  Future<Map<String, dynamic>> getActiveSession() async {
    return _otplessChannel.getActiveSession();
  }

  Future<void> logoutSession() async {
    return _otplessChannel.logoutSession();
  }

  Future<void> closeDialogIfOpen() async {
    return _otplessChannel.closeDialogIfOpen();
  }

  Future<bool> checkSimBindingStatus() async {
    return _otplessChannel.checkSimBindingStatus();
  }

  Future<void> clearSimBinding() async {
    return _otplessChannel.clearSimBinding();
  }

  Future<void> setSimBindingEnabled(bool enabled) async {
    return _otplessChannel.setSimBindingEnabled(enabled);
  }

  /// Starts watching for SIM changes so a removed bound SIM is reported to
  /// the [setSimBindingMonitorCallback] callback. Returns `true` if the
  /// monitor is registered. Android only; returns `false` on iOS.
  Future<bool> registerSimBindingMonitor() async {
    return _otplessChannel.registerSimBindingMonitor();
  }

  /// Stops the SIM change monitor started by [registerSimBindingMonitor].
  /// Android only; no-op on iOS.
  Future<void> unregisterSimBindingMonitor() async {
    return _otplessChannel.unregisterSimBindingMonitor();
  }

  /// Sets the callback for SIM binding state changes, see [SimBindingState].
  /// Pass `null` to remove it. Android only; no-op on iOS.
  Future<void> setSimBindingMonitorCallback(
      OtplessSimBindingMonitorCallback? callback) async {
    return _otplessChannel.setSimBindingMonitorCallback(callback);
  }

  Future<void> cleanup() async {
    await _otplessChannel.cleanup();
  }
}
