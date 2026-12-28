
<p align="center">
  <img src="https://github.com/otpless-tech/Otpless-iOS-SDK/blob/main/otpless.svg" height="80"/>
</p>

# OTPLESS Flutter Headless SDK

The new Headless Authentication SDK offers faster performance, greater reliability, and enhanced security. For a smoother authentication and integration experience, we strongly recommend migrating by removing the old SDK and following the steps below.


# Install OTPLESS SDK Dependency
[![pub package](https://img.shields.io/pub/v/otpless_headless_flutter.svg)](https://pub.dartlang.org/packages/otpless_headless_flutter)


# Installation

```xml
dependencies: otpless_headless_flutter: ^<latest_version>
```

```dart
flutter pub get
```

## Toolchain requirements (2.0.0+)

The underlying native SDKs (as of plugin 3.4.1: `otpless-headless-sdk 2.4.0` on Android, `OtplessBM 4.0.1` on iOS via Swift Package Manager) pull in transitive dependencies that require newer toolchains than the pre-2.0 releases needed:

- **Android**: Android Gradle Plugin **8.9.1+** and `compileSdkVersion` **36+**. The Android SDK transitively depends on `androidx.core:core:1.18.0`, which enforces this minimum. Update `android/settings.gradle` and `android/app/build.gradle` in your consuming app accordingly.
- **iOS**: use **Swift Package Manager** (recommended): from plugin 3.4.0 it uses the OtplessBM 4.0.0 binary (about 1.3 MB, iOS **15.0+**, Xcode **26.6+**). CocoaPods still works but **stays on the previous, larger iOS SDK** for now, so move your app to Swift Package Manager to get 4.0.0. Both CocoaPods and Swift Package Manager are supported from plugin 3.1.0 — see [iOS dependency managers](#ios-dependency-managers-cocoapods-and-swift-package-manager). On CocoaPods, if you use `OtplessChannelType.GOOGLE_SDK` or `FACEBOOK_SDK`, add the matching subspec (`OtplessBM/GoogleSupport`, `OtplessBM/FacebookSupport`) to your `ios/Podfile`.

| Plugin | Android `otpless-headless-sdk` | iOS `OtplessBM` |
|---|---|---|
| 3.4.1 | 2.4.0 | 4.0.1 (Swift Package Manager) |
| 3.4.0 | 2.4.0 | 4.0.0 (Swift Package Manager) |
| 3.3.1 | 2.4.0 | 3.1.1 |
| 3.3.0 | 2.4.0 | 3.1.1 |
| 3.2.0 | 2.3.0 | 3.0.2 |
| 3.1.0 | 2.0.1 | 3.0.1 |
| 3.0.1 | 2.0.1 | 3.0.1 |
| 3.0.0 | 2.0.1 | 3.0.0 |
| 2.0.0 | 0.9.0 | 2.3.2 |

## iOS dependency managers (CocoaPods and Swift Package Manager)

From plugin **3.1.0** the iOS side ships both a podspec and a Swift package, so either dependency manager works. You do not need to choose explicitly: Flutter uses whichever your app is set up for.

- **CocoaPods** — still works, but stays on the previous iOS SDK; we recommend Swift Package Manager.
- **Swift Package Manager** — requires **Flutter 3.44+**, where SPM is enabled by default. On older versions that support it, enable with `flutter config --enable-swift-package-manager`. From plugin 3.4.0 it uses OtplessBM 4.0.0, a prebuilt static binary from [otpless-headless-iOS-sdk-release](https://github.com/otpless-tech/otpless-headless-iOS-sdk-release) (about 1.3 MB in your app, OtplessEventIO built in), which needs iOS 15.0+ and Xcode 26.6+. Verified on Flutter 3.47.9 with Xcode 27.2.

CocoaPods support in Flutter is in maintenance mode until 2 December 2026, so moving to SPM is the forward path even though both work today.

> Plugin versions before 3.1.0 shipped no `Package.swift`. Flutter does **not** fall back to CocoaPods for a plugin that lacks one, so on an SPM-migrated app those versions fail to integrate entirely. If you are on SPM, upgrade to 3.1.0 or later.

### Google and Facebook channels on SPM

Swift packages have no equivalent of a CocoaPods subspec. Under SPM the plugin depends only on the core `OtplessBM` product, so apps that don't use native Google / Facebook login don't carry those SDKs.

From plugin 3.4.0 (OtplessBM 4.0.0), native Google sign-in and Facebook login on SPM need the matching OTPLESS add-on product in **your app target**. Adding the Google or Facebook SDK by itself no longer works:

1. In Xcode, open `ios/Runner.xcworkspace`, select the **Runner** project → **Package Dependencies** → **+**.
2. Enter `https://github.com/otpless-tech/otpless-headless-iOS-sdk-release`, choose **Exact Version** `4.0.1` (it must match the version your plugin uses: plugin 3.4.0 needs `4.0.0`).
3. Add `OtplessBMGoogle` and/or `OtplessBMFacebook` to the **Runner** target. They bring in Google Sign-In / the Facebook SDK. (It is the same package the plugin uses, so there is still one OtplessBM in the app.)
4. Add the provider keys to `ios/Runner/Info.plist`: for Google, `GIDClientID` and the reversed client ID as a URL scheme; for Facebook, `FacebookAppID`, `FacebookClientToken`, `FacebookDisplayName`, the `fb<APP_ID>` URL scheme and `fbapi` in `LSApplicationQueriesSchemes` (details in the [OTPLESS iOS SDK login guide](https://otpless.com/docs/frontend-sdks/app-sdks/ios/new/references/sdklogin)). For Facebook, also add the `registerFBApp` calls (see [Facebook SDK](#facebook-sdk-only-if-using-facebook_sdk-channel)).

> **Facebook SDK version:** plugin 3.4.1 (OtplessBM 4.0.1) works with Facebook SDK 17, 18 and 19. **Use Facebook SDK 19.1.0 or newer if you are on 18.1.0 or later.** Facebook SDK 18.1.0 to 19.0.1 has a bug, fixed by Facebook in 19.1.0, that can stop an app from launching on iOS 17 and 18 after an App Store update ([facebook-ios-sdk #3997](https://github.com/meta/facebook-ios-sdk/issues/3997)). Check the `facebook-ios-sdk` version in your app's `Package.resolved`.

Native login also needs Google / Facebook enabled for your app in the OTPLESS dashboard. Without the add-on or that setting, `GOOGLE_SDK` / `FACEBOOK_SDK` use the web login flow instead. CocoaPods users keep using the subspecs as before.

## Platform support matrix

| Dart method | Android | iOS |
|---|:---:|:---:|
| `initialize` (`sslPinning`, `loginUri` — new in 2.1) | ✅ | ✅ |
| `initialize` `config: {OtplessConfigKey.disableOtpAutoRead: …}` (3.2.0+) | ✅ | ➖ (ignored; iOS has no OTP auto-read) |
| `setResponseCallback` | ✅ | ✅ |
| `setDevLogging` | ✅ | ✅ |
| `start` | ✅ | ✅ |
| `startOnetap` (OneTap discovery) — renamed from `startBackground` | ✅ | ✅ *(new in 2.0)* |
| `commitResponse` | ✅ | ✅ |
| `isSdkReady` | ✅ | ✅ |
| `sendUserAuthEvent` | ✅ | ✅ *(new in 2.0)* |
| `setMfaEnabled` | ✅ | ✅ |
| `initSession` / `getActiveSession` / `logoutSession` | ✅ | ✅ |
| `startInBackground` (silent regular auth) | ✅ | ❌ (no SDK equivalent) |
| `isWhatsAppInstalledForAndroid` | ✅ | ❌ returns `false` |
| `initTrueCaller` | ✅ | ❌ returns `false` (no iOS Truecaller SDK) |
| `checkSimBindingStatus` / `clearSimBinding` / `setSimBindingEnabled` | ✅ | ❌ (no SDK equivalent) |
| `registerSimBindingMonitor` / `unregisterSimBindingMonitor` / `setSimBindingMonitorCallback` (3.2.0+) | ✅ | ❌ (no SDK equivalent) |
| `closeDialogIfOpen` | ✅ | ❌ (no SDK equivalent) |
| Deep-link handling / Passkey / Facebook SDK register | via manifest / no-op | client wires up in `AppDelegate` / `SceneDelegate` (see below) |

# Initialize the SDK

## Import 

```dart
import 'package:otpless_headless_flutter/otpless_flutter.dart';
```

```dart
final _otplessHeadlessPlugin = Otpless();
```

```dart
@override
void initState() {
  super.initState();
  _otplessHeadlessPlugin.initialize("YOUR_APP_ID");
  _otplessHeadlessPlugin.setResponseCallback(onOtplessResponse);
}
```

## `initialize` options (3.0.0+)

```dart
Future<void> initialize(
  String appId, {
  OtplessSslPinning sslPinning = OtplessSslPinning.disabled,
  String? loginUri,
  Map<OtplessConfigKey, String> config = const {}, // 3.2.0+
});
```

| Parameter | Default | Notes |
|---|---|---|
| `sslPinning` | `OtplessSslPinning.disabled` | Opt-in SSL certificate pinning of the OTPLESS backend on both platforms. See [SSL pinning](#ssl-pinning). |
| `loginUri` | `null` (SDK derives `otpless.<appid>://otpless`) | Deep-link URI the SDK returns to after OAuth channels. Forwarded to both native SDKs. |
| `config` | `{}` (native defaults) | Optional SDK settings keyed by `OtplessConfigKey`. See [Disabling OTP auto-read](#disabling-otp-auto-read-android-320). |

### Disabling OTP auto-read (Android, 3.2.0+)

By default the Android SDK registers SMS and WhatsApp zero-tap receivers to auto-read OTPs. Integrations that only use SNA (silent network auth) can turn this off:

```dart
_otplessHeadlessPlugin.initialize(
  "YOUR_APP_ID",
  config: {OtplessConfigKey.disableOtpAutoRead: "true"},
);
```

Auto-read stays on when the key is absent or its value is anything other than exactly `"true"`. The setting applies per `initialize` call, so call `initialize` again to change it. iOS ignores this key.

## SSL pinning

Pinning is **off by default**. Turn it on at initialisation time:

```dart
_otplessHeadlessPlugin.initialize(
  "YOUR_APP_ID",
  sslPinning: OtplessSslPinning.enabled,
);
```

With pinning enabled the native SDKs (Android `otpless-headless-sdk 2.0.1`, iOS `OtplessBM 3.0.1`) validate the certificate chain of the OTPLESS backend (`sigma.otpless.app`) against a signed remote pin manifest before any authentication request is sent. If validation fails the SDK **fails closed**: no request leaves the device and your response callback receives

```json
{
  "responseType": "FAILED",
  "statusCode": 5004,
  "response": { "errorCode": "5004", "errorMessage": "SSL pin validation failed" }
}
```

Common causes are a debugging proxy (Charles, Proxyman, mitmproxy) or a corporate TLS-inspecting gateway. Do not enable pinning in builds you intend to inspect with a proxy. Pinning cannot be toggled without calling `initialize` again.

Device integrity attestation needs no plugin API on either platform:

- **Android — Google Play Integrity.** Internal to `otpless-headless-sdk` (2.0.1+). Your app must be distributed through Google Play and linked to a Play Console project for attestation to succeed. Since plugin 3.3.0 (`otpless-headless-sdk 2.4.0`), setup no longer delays `initialize`, and when Play Integrity is not mandatory for your app the SDK waits up to 5 seconds (was 2) for the token before sending the intent.
- **iOS — Apple App Attest (iOS 14+).** Internal to `OtplessBM` (3.1.0+, plugin 3.3.0+) and switched on per app by OTPLESS through the merchant config. It runs in the background after `SDK_READY` and never delays or fails an authentication. Without any entitlement Apple issues development keys; for App Store / TestFlight builds add the `com.apple.developer.devicecheck.appattest-environment` entitlement with the value `production` to your app's `Runner.entitlements`. The simulator and unsupported devices are skipped.

# Initiate Authentication
## Phone Auth

### Request
```dart
void startWithPhone(String phoneNumber) {
    final Map<String, dynamic> args = {
        "phone": "phoneNumber",
        "countryCode": "countryCode",
    };
    _otplessHeadlessPlugin.start(onOtplessResponse, args);
}
```

### Verify

```dart
void verifyPhoneOtp(String phoneNumber, String otp) {
    final Map<String, dynamic> args = {
        "phone": "phoneNumber",
        "countryCode": "countryCode",
        "otp": "otp",
    };
    _otplessHeadlessPlugin.start(onOtplessResponse, args);
}
```

# Response Handling

```dart
void onOtplessResponse(dynamic result) {
  _otplessHeadlessPlugin.commitResponse(result);

  final responseType = result['responseType'];

  switch (responseType) {
    case "SDK_READY":
      debugPrint("SDK is ready");
      break;

    case "FAILED":
      // Terminal SDK-level failure. See "SDK-level FAILED codes" below.
      final code = result["statusCode"];
      if (code == 5004) {
        debugPrint("SSL pin validation failed; nothing was sent to the backend");
      } else {
        debugPrint("SDK initialization failed: ${result["response"]}");
      }
      break;

    case "INITIATE":
      if (result["statusCode"] == 200) {
        debugPrint("Headless authentication initiated");
        final authType = result["response"]["authType"]; // This is the authentication type
        if (authType == "OTP") {
         // Take user to OTP verification screen
        } else if (authType == "SILENT_AUTH") {
          // Handle Silent Authentication initiation by showing 
          // loading status for SNA flow.
        }
      } else {
        // Handle initiation error. 
        // To handle initiation error response, please refer to the error handling section.
        if (Platform.isAndroid) {
          handleInitiateErrorAndroid(result["response"]);
        } else if (Platform.isIOS) {  
          handleInitiateErrorIOS(result["response"]);
        }
      }
      break;

    case "OTP_AUTO_READ":
      // OTP_AUTO_READ is triggered only in ANDROID devices for WhatsApp and SMS.
        final otp = result["response"]["otp"];
        debugPrint("OTP Received: $otp");
      break;

    case "VERIFY":
      final authType = result["response"]["authType"];
      if (authType == "SILENT_AUTH") {
        if (result["statusCode"] == 9106) {
            // Silent Authentication and all fallback authentication methods in SmartAuth have failed.
            //  The transaction cannot proceed further. 
            // Handle the scenario to gracefully exit the authentication flow 
        } else {
            // Silent Authentication failed. 
            // If SmartAuth is enabled, the INITIATE response 
            // will include the next available authentication method configured in the dashboard.
        }
      } else {
        // To handle verification failed response, please refer to the error handling section.
        if (Platform.isAndroid) {
          handleVerifyErrorAndroid(result["response"]);
        } else if (Platform.isIOS) {  
          handleVerifyErrorIOS(result["response"]);
        }
      }
      break;

    case "DELIVERY_STATUS":
        // This function is called when delivery is successful for your authType.
        final authType = result["response"]["authType"];
        // It is the authentication type (OTP, MAGICLINK, OTP_LINK) for which the delivery status is being sent
        final deliveryChannel = result["response"]["deliveryChannel"];
        // It is the delivery channel (SMS, WHATSAPP, etc) on which the authType has been delivered
        break;

    case "ONETAP":
      final token = result["response"]["token"];
      if (token != null) {
        debugPrint("OneTap Data: $token");
        // Process token and proceed
      }
      break;

    case "FALLBACK_TRIGGERED":
        // A fallback occurs when an OTP delivery attempt on one channel fails,  
        // and the system automatically retries via the subsequent channel selected on Otpless Dashboard.  
        // For example, if a merchant opts for SmartAuth with primary channal as WhatsApp and secondary channel as SMS,
        // in that case, if OTP delivery on WhatsApp fails, the system will automatically retry via SMS.
        // The response will contain the deliveryChannel to which the OTP has been sent.
        final newDeliveryChannel = result["response"]["deliveryChannel"];
        if (newDeliveryChannel != null) {
            // This is the deliveryChannel to which the OTP has been sent
        }
      break;

    default:
      debugPrint("Unknown response type: $responseType");
      break;
  }

}
```


## SDK-level `FAILED` codes

These arrive with `responseType: "FAILED"`; `statusCode` and `response.errorCode` carry the same value.

| `statusCode` | `errorMessage` | Meaning | Platforms |
|---|---|---|---|
| `5003` | `Failed to initialize the SDK` | `initialize` could not complete (network, bad `appId`, etc.). Retry `initialize`. | Android, iOS |
| `5004` | `SSL pin validation failed` | `sslPinning` was `enabled` and the backend certificate did not match the pinned set. The SDK fails closed; no auth request was sent. Check for a MITM proxy, or initialise with `OtplessSslPinning.disabled`. | Android, iOS (2.1.0+) |

# Android manifest update
Add Network Security Config inside your android/app/src/main/AndroidManifest.xml file into your <application> code block (Only required if you are using the SNA feature):

```xml
android:networkSecurityConfig="@xml/otpless_network_security_config"
```
<br>

# Ios info.plist update

Add the following block to your ios/Runner/info.plist file (Only required if you are using the SNA feature):

```xml
<dict>
	<key>NSAllowsArbitraryLoads</key>
	<true/>
	<key>NSExceptionDomains</key>
	<dict>
		<key>80.in.safr.sekuramobile.com</key>
		<dict>
			<key>NSIncludesSubdomains</key>
			<true/>
			<key>NSTemporaryExceptionAllowsInsecureHTTPLoads</key>
			<true/>
			<key>NSTemporaryExceptionMinimumTLSVersion</key>
			<string>TLSv1.1</string>
		</dict>
		<key>partnerapi.jio.com</key>
		<dict>
			<key>NSIncludesSubdomains</key>
			<true/>
			<key>NSTemporaryExceptionAllowsInsecureHTTPLoads</key>
			<true/>
			<key>NSTemporaryExceptionMinimumTLSVersion</key>
			<string>TLSv1.1</string>
		</dict>
	</dict>
</dict>
```

</br>
</br>

# iOS AppDelegate / SceneDelegate integration

The plugin does not wrap iOS URL handlers, Facebook SDK registration, or WebAuthn. If your merchant flow requires them, add the following in your host iOS app.

## Deep-link callback (required for OAuth channel types like `GMAIL`, `TWITTER`, etc.)

In `ios/Runner/AppDelegate.swift`:

```swift
import OtplessBM

override func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
    if Otpless.shared.isOtplessDeeplink(url: url) {
        Task { await Otpless.shared.handleDeeplink(url) }
        return true
    }
    return super.application(app, open: url, options: options)
}
```

For SceneDelegate apps, add to `SceneDelegate.swift`:

```swift
func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    for context in URLContexts where Otpless.shared.isOtplessDeeplink(url: context.url) {
        Task { await Otpless.shared.handleDeeplink(context.url) }
    }
}
```

## Facebook SDK (only if using `FACEBOOK_SDK` channel)

Add `OtplessBM/FacebookSupport` subspec to `ios/Podfile`. Then wire it up in `AppDelegate.swift`:

> **Swift Package Manager:** this subspec is CocoaPods-only. On an SPM project (plugin 3.4.0+), add the `OtplessBMFacebook` product from `otpless-headless-iOS-sdk-release` to your Runner target instead — see [Google and Facebook channels on SPM](#google-and-facebook-channels-on-spm). The `registerFBApp` calls below are the same.

```swift
override func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    Otpless.shared.registerFBApp(application, didFinishLaunchingWithOptions: launchOptions)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
}

override func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
    Otpless.shared.registerFBApp(app, open: url, options: options)
    return super.application(app, open: url, options: options)
}
```

## Passkey / WebAuthn

`Otpless.shared.authorizeViaPasskey(withRequest:windowScene:)` is not exposed through this Flutter plugin. If your flow needs it, call it from Swift with a resolved `UIWindowScene`.


# Migration from 2.0 to 3.0

One breaking change: `initialize(..., timeout:)` is removed (it was never applied natively) — drop `timeout:` from your call site. `initialize` gains two optional named parameters (`sslPinning`, `loginUri`). Your response handler may now receive `statusCode: 5004` when you opt in to pinning (see [SSL pinning](#ssl-pinning)).

# Migration from 1.x to 2.0

## Breaking changes

- **`startBackground(callback, config)` is renamed to `startOnetap(callback, config)`.** The old name implied a background OTP flow, but the method actually presents the OneTap / verified-contact sheet. Replace every call site.
- **iOS parity for `startOnetap` and `sendUserAuthEvent`.** These now execute on both platforms instead of silently returning `false` on iOS. If your app relied on iOS being a no-op, add a `Platform.isAndroid` guard on your side.
- **New `responseType` values** may arrive in the callback: `AUTH_TERMINATED`, `MFA_FACTOR_COMPLETED`, `AUTO_FLOW_ACTION` (Android only). Callers that switch exhaustively on `responseType` must add cases.
- **`OtplessAuthConfig` constructor gains an optional `deviceFingerprintMode` parameter** (defaults to `DeviceFingerprintMode.none`). Backwards compatible for positional callers.

## New features

- `setMfaEnabled(bool)` — enable MFA. Watch for `MFA_FACTOR_COMPLETED` in your response handler.
- `initSession(appId)` / `getActiveSession()` / `logoutSession()` — JWT-based session persistence.
- `startInBackground(callback, requestMap)` — Android-only silent variant of `start()` that suppresses `OTP_AUTO_READ` intermediates.
- Android-only: `checkSimBindingStatus()`, `clearSimBinding()`, `setSimBindingEnabled(bool)`, `closeDialogIfOpen()`.
- Extra keys accepted on the `start()` / `startInBackground()` request map: `tid`, `code`, `extras` (Map<String, String>), `requestId`, `deviceFingerprintMode`.

## Bug fix

- `sendUserAuthEvent(...)`: the `providerInfo` optional parameter was previously dropped due to an inverted null check on the plugin side. Fixed in 2.0.0; downstream analytics receive it now.


# Note


For complete documentation and other login feature explore, follow the following guide here:  [installation guide here](https://otpless.tech/docs/frontend-sdks/app-sdks/flutter/new/headless)

## Author

[OTPLESS](https://otpless.com), developer@otpless.com
