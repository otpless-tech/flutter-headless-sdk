import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:otpless_headless_flutter/models.dart';
import 'dart:async';

import 'package:otpless_headless_flutter/otpless_flutter.dart';

void main() {
  runApp(const MyApp());
}

// Entrypoint for the extra engines spawned by the "Spawn 2nd engine" button.
// Deliberately empty: the engine registers the OTPLESS plugin natively but
// never sets a Dart callback handler, like a host app's background engine.
@pragma('vm:entry-point')
void secondaryEngineMain() {}

const _debugChannel = MethodChannel('otpless_example/debug');

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _dataResponse = 'Unknown';
  final _otplessHeadlessPlugin = Otpless();
  var loaderVisibility = true;
  bool isSimStateListenerAttached = false;
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  String channel = "WHATSAPP";

  String phone = '';
  String email = '';
  String otp = '';

  String deliveryChannel = '';
  String otpLength = "";
  String expiry = "";

  String appId = "YOUR_APP_ID";
  bool _mfaEnabled = false;
  bool _simBindingEnabled = false;
  // SSL pinning is opt-in; leave off unless you are testing the 5004 path.
  bool _sslPinningEnabled = false;
  // Android only: stops the SMS / WhatsApp OTP auto-read receivers.
  bool _otpAutoReadDisabled = false;

  @override
  void initState() {
    super.initState();
    initializeSdk();
    _otplessHeadlessPlugin.initSession(appId);
    _otplessHeadlessPlugin.setDevLogging(true);
    _otplessHeadlessPlugin.setResponseCallback(onHeadlessResult);
  }

  Future<void> initializeSdk() async {
    await _otplessHeadlessPlugin.initialize(
      appId,
      sslPinning: _sslPinningEnabled
          ? OtplessSslPinning.enabled
          : OtplessSslPinning.disabled,
      config: {
        if (_otpAutoReadDisabled) OtplessConfigKey.disableOtpAutoRead: 'true',
      },
    );
  }

  Future<void> toggleOtpAutoReadDisabled(bool disabled) async {
    // Config is fixed at initialize time, so re-initialise the SDK.
    setState(() => _otpAutoReadDisabled = disabled);
    await initializeSdk();
    setState(() {
      _dataResponse =
          "OTP auto-read ${disabled ? 'disabled' : 'enabled'} (SDK re-initialised)\n\n$_dataResponse";
    });
  }

  Future<void> toggleSslPinning(bool enabled) async {
    // Pinning is fixed at initialize time, so re-initialise the SDK.
    setState(() => _sslPinningEnabled = enabled);
    await initializeSdk();
    setState(() {
      _dataResponse =
          "SSL pinning ${enabled ? 'enabled' : 'disabled'} (SDK re-initialised)\n\n$_dataResponse";
    });
  }

  Future<void> startHeadlessForPhoneAndEmail() async {
    Map<String, dynamic> arg = {};
    if (phone.isNotEmpty) {
      arg["phone"] = phone;
      arg["countryCode"] = "91";
    } else if (email.isNotEmpty) {
      arg["email"] = email;
    } else {
      arg["channelType"] = channel.toUpperCase();
    }
    // arg["tid"] = "";

    if (otp.isNotEmpty) {
      arg["otp"] = otp;
    }
    // adding delivery channel, otp length and expiry
    if (deliveryChannel.isNotEmpty) {
      arg["deliveryChannel"] = deliveryChannel;
    }
    if (otpLength.isNotEmpty) {
      arg["otpLength"] = otpLength;
    }
    if (expiry.isNotEmpty) {
      arg["expiry"] = expiry;
    }
    _otplessHeadlessPlugin.start(onHeadlessResult, arg);
  }

  Future<void> startForegroundAuth() async {
    final config = OtplessAuthConfig(true, otp: otp);
    final started =
        await _otplessHeadlessPlugin.startOnetap(onHeadlessResult, config);
    setState(() {
      _dataResponse = "startOnetap: $started\n\n$_dataResponse";
    });
  }

  Future<void> toggleMfa(bool enabled) async {
    await _otplessHeadlessPlugin.setMfaEnabled(enabled);
    setState(() {
      _dataResponse = "MFA enabled: $enabled\n\n$_dataResponse";
    });
  }

  Future<void> toggleSimBinding(bool enabled) async {
    await _otplessHeadlessPlugin.setSimBindingEnabled(enabled);
    setState(() {
      _dataResponse = "SIM binding enabled: $enabled\n\n$_dataResponse";
    });
  }

  Future<void> checkSimBinding() async {
    final status = await _otplessHeadlessPlugin.checkSimBindingStatus();
    setState(() {
      _dataResponse = "SIM binding: $status\n\n$_dataResponse";
    });
  }

  Future<void> clearSimBinding() async {
    await _otplessHeadlessPlugin.clearSimBinding();
    setState(() {
      _dataResponse = "SIM binding cleared\n\n$_dataResponse";
    });
  }

  // Android only: state changes arrive in the callback and are logged below.
  Future<void> startSimBindingMonitor() async {
    await _otplessHeadlessPlugin.setSimBindingMonitorCallback((state) {
      setState(() {
        _dataResponse = "SIM binding state: ${state.name}\n\n$_dataResponse";
      });
    });
    final registered = await _otplessHeadlessPlugin.registerSimBindingMonitor();
    setState(() {
      isSimStateListenerAttached = registered;
      _dataResponse = "SIM binding monitor registered: $registered\n\n$_dataResponse";
    });
  }

  Future<void> stopSimBindingMonitor() async {
    await _otplessHeadlessPlugin.unregisterSimBindingMonitor();
    await _otplessHeadlessPlugin.setSimBindingMonitorCallback(null);
    setState(() {
      isSimStateListenerAttached = false;
      _dataResponse = "SIM binding monitor unregistered\n\n$_dataResponse";
    });
  }

  // Spawns another engine, which re-registers the plugin. A Start / OneTap
  // afterwards must still deliver its response to this engine.
  Future<void> spawnSecondaryEngine() async {
    final count = await _debugChannel.invokeMethod<int>('spawnSecondaryEngine');
    setState(() {
      _dataResponse =
          "Secondary engines spawned: $count (plugin re-registered)\n\n$_dataResponse";
    });
  }

  Future<void> printActiveSession() async {
    final session = await _otplessHeadlessPlugin.getActiveSession();
    setState(() {
      _dataResponse = "active session: $session\n\n$_dataResponse";
    });
  }

  Future<void> cleanupSdk() async {
    final stopwatch = Stopwatch()..start();
    await _otplessHeadlessPlugin.cleanup();
    setState(() {
      _dataResponse =
          "cleanup completed in ${stopwatch.elapsedMilliseconds} ms\n\n$_dataResponse";
    });
  }

  void onHeadlessResult(dynamic result) {
    if (result['responseType'] == 'SDK_READY' && result['statusCode'] == 200) {
      initTrueCaller();
    }
    if (result['statusCode'] == 5004) {
      // SSL pin validation failed: the SDK failed closed and sent nothing to
      // the backend. Typical causes are a debugging proxy (Charles/Proxyman)
      // or a corporate MITM. Turn the pinning switch off to continue testing.
      final message =
          result['response']?['errorMessage'] ?? 'SSL pin validation failed';
      setState(() {
        _dataResponse =
            "SSL PINNING FAILED (5004): $message\n\n$_dataResponse";
      });
    }
    setState(() {
      final newEntry = jsonEncode(result);
      _dataResponse = "$newEntry\n\n$_dataResponse";
      _otplessHeadlessPlugin.commitResponse(result);
      String responseType = result["responseType"];
      if (responseType == "OTP_AUTO_READ") {
        String _otp = result["response"]["otp"];
        otpController.text = _otp;
        otp = _otp;
      } else if (responseType == "ONETAP") {
        final providerInfo = {
          "timestamp": DateTime.now().millisecondsSinceEpoch
        };
        _otplessHeadlessPlugin.sendUserAuthEvent(
            AuthEvent.authSuccess, false, ProviderType.otpless,
            providerInfo: providerInfo);
      }
    });
  }

  Future<void> initTrueCaller() async {
    bool isInit = await _otplessHeadlessPlugin.initTrueCaller(null);
    print("init truecaller result: $isInit");
  }

  @override
  void dispose() {
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SafeArea(
            child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0), // Adjusted margin
            child: Center(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment
                    .stretch, // Makes the buttons fill the width
                children: [
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    onChanged: (value) {
                      setState(() {
                        phone = value;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Enter Phone',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (value) {
                      setState(() {
                        email = value;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Email ID',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: otpController,
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (value) {
                      setState(() {
                        otp = value;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Enter your OTP here',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    onChanged: (value) {
                      setState(() {
                        channel = value;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Enter channel for OAuth',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (value) {
                            deliveryChannel = value;
                          },
                          decoration: const InputDecoration(
                              hintText: "Delivery Channel"),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: TextField(
                          onChanged: (value) {
                            otpLength = value;
                          },
                          decoration:
                              const InputDecoration(hintText: "OTP length"),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: TextField(
                          onChanged: (value) {
                            expiry = value;
                          },
                          decoration: const InputDecoration(hintText: "Expiry"),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // adding delivery channel
                  CupertinoButton.filled(
                    onPressed: startHeadlessForPhoneAndEmail,
                    child: const Text("Start"),
                  ),
                  const SizedBox(height: 16),
                  CupertinoButton.tinted(
                    onPressed: startForegroundAuth,
                    child: const Text("Start OneTap"),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("MFA"),
                      CupertinoSwitch(
                        value: _mfaEnabled,
                        onChanged: (v) {
                          setState(() => _mfaEnabled = v);
                          toggleMfa(v);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("SIM binding"),
                      CupertinoSwitch(
                        value: _simBindingEnabled,
                        onChanged: (v) {
                          setState(() => _simBindingEnabled = v);
                          toggleSimBinding(v);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("SSL pinning"),
                      CupertinoSwitch(
                        value: _sslPinningEnabled,
                        onChanged: toggleSslPinning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Disable OTP auto-read (Android)"),
                      CupertinoSwitch(
                        value: _otpAutoReadDisabled,
                        onChanged: toggleOtpAutoReadDisabled,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CupertinoButton.tinted(
                    onPressed: checkSimBinding,
                    child: const Text("Check SIM binding"),
                  ),
                  const SizedBox(height: 16),
                  CupertinoButton.tinted(
                    onPressed: clearSimBinding,
                    child: const Text("Clear SIM binding"),
                  ),
                  const SizedBox(height: 16),
                  CupertinoButton.tinted(
                    onPressed: isSimStateListenerAttached
                        ? stopSimBindingMonitor
                        : startSimBindingMonitor,
                    child: Text(isSimStateListenerAttached
                        ? "Stop SIM binding monitor"
                        : "Start SIM binding monitor (Android)"),
                  ),
                  const SizedBox(height: 16),
                  CupertinoButton.tinted(
                    onPressed: printActiveSession,
                    child: const Text("Active session"),
                  ),
                  const SizedBox(height: 16),
                  CupertinoButton.tinted(
                    onPressed: spawnSecondaryEngine,
                    child: const Text("Spawn 2nd engine (re-register plugin)"),
                  ),
                  const SizedBox(height: 16),
                  CupertinoButton.tinted(
                    onPressed: cleanupSdk,
                    child: const Text("Cleanup"),
                  ),
                  const SizedBox(height: 16),
                  // response view
                  Text(
                    _dataResponse,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        )),
      ),
    );
  }
}
