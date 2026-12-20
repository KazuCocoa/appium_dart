import 'dart:async';

import 'package:appium_driver/src/async/mobile.dart';
import 'package:appium_driver/src/common/clipboard.dart';
import 'package:appium_driver/src/common/orientation.dart';
import 'package:appium_driver/src/common/utils.dart';
import 'package:appium_driver/src/common/webdriver_handler.dart';

import 'package:webdriver/src/common/request_client.dart'; // ignore: implementation_imports

class Device {
  final AsyncRequestClient _client;
  final AppiumWebDriverHandler _handler;
  final MobilePlatform? _platform;

  Device(this._client, this._handler, [this._platform]);

  /// Get the device lock status.
  ///
  /// Returns true if the device under test was locked.
  ///
  /// For example:
  ///
  ///     await driver.device.isLocked();
  ///
  Future<bool> isLocked() => _client.sendMobile(
      _handler,
      'isLocked',
      {},
      _handler.device.buildDeviceIsLockedRequest,
      _handler.device.parseDeviceIsLockedResponse);

  /// Lock the device under test.
  ///
  /// For example:
  ///
  ///     await driver.device.lock(seconds: const Duration(seconds: 2));
  ///
  Future<void> lock({Duration? seconds}) => _client.sendMobile(
      _handler,
      'lock',
      {'seconds': seconds?.inSeconds ?? 0},
      () => _handler.device.buildLockDeviceRequest(seconds: seconds),
      _handler.device.parseLockDeviceResponse);

  /// Unlock the device under test
  ///
  /// For example:
  ///
  ///     await driver.device.unlock();
  ///
  Future<void> unlock() => _client.sendMobile(
      _handler,
      'unlock',
      {},
      _handler.device.buildUnlockDeviceRequest,
      _handler.device.parseUnlockDeviceResponse);

  /// Get the time of the device under test.
  ///
  /// Returns current device time as string
  ///
  /// For example:
  ///
  ///     var time = await driver.device.getSystemTime();
  ///     expect(DateTime.parse(time) is DateTime, true);
  ///
  Future<String> getSystemTime() => _client.sendMobile(
      _handler,
      'getDeviceTime',
      {},
      _handler.device.buildDeviceSystemTimeRequest,
      _handler.device.parseDeviceSystemTimeResponse);

  /// Shake the device under test
  ///
  /// For example:
  ///
  ///     await driver.device.shake();
  ///
  Future<void> shake() => _client.sendMobile(
      _handler,
      'shake',
      {},
      _handler.device.buildShakeDeviceRequest,
      _handler.device.parseShakeDeviceResponse);

  /// Press an Android keycode using legacy lists of modifier bits.
  ///
  /// List entries are combined with bitwise OR. Empty lists produce zero;
  /// omitted or null lists leave the corresponding modifier unspecified.
  @Deprecated('Use pressKeycodeWithBitmasks with integer bitmasks instead.')
  Future<void> pressKeycode(int keycode,
          {List<int>? metastate, List<int>? flags}) =>
      pressKeycodeWithBitmasks(keycode,
          metastate: _combineBitmasks(metastate),
          flags: _combineBitmasks(flags));

  /// Press an Android keycode using integer modifier bitmasks.
  ///
  /// For example:
  ///
  ///     await driver.device.pressKeycodeWithBitmasks(66, metastate: 1 | 2, flags: 32);
  ///
  Future<void> pressKeycodeWithBitmasks(int keycode,
          {int? metastate, int? flags}) =>
      _client.sendMobile(
          _handler,
          'pressKey',
          {
            'keycode': keycode,
            if (metastate != null) 'metastate': metastate,
            if (flags != null) 'flags': flags,
          },
          () => _handler.device.buildPressKeycodeRequest(keycode,
              metastate: metastate, flags: flags),
          _handler.device.parsePressKeycodeResponse);

  /// Long press an Android keycode using legacy lists of modifier bits.
  ///
  /// List entries are combined with bitwise OR. Empty lists produce zero;
  /// omitted or null lists leave the corresponding modifier unspecified.
  @Deprecated('Use longPressKeycodeWithBitmasks with integer bitmasks instead.')
  Future<void> longPressKeycode(int keycode,
          {List<int>? metastate, List<int>? flags}) =>
      longPressKeycodeWithBitmasks(keycode,
          metastate: _combineBitmasks(metastate),
          flags: _combineBitmasks(flags));

  static int? _combineBitmasks(List<int>? values) =>
      values?.fold<int>(0, (mask, value) => mask | value);

  /// Long press an Android keycode using integer modifier bitmasks.
  ///
  /// For example:
  ///
  ///     await driver.device.longPressKeycodeWithBitmasks(66, metastate: 1 | 2, flags: 32);
  ///
  Future<void> longPressKeycodeWithBitmasks(int keycode,
          {int? metastate, int? flags}) =>
      _client.sendMobile(
          _handler,
          'pressKey',
          {
            'keycode': keycode,
            if (metastate != null) 'metastate': metastate,
            if (flags != null) 'flags': flags,
            'isLongPress': true
          },
          () => _handler.device.buildLongPressKeycodeRequest(keycode,
              metastate: metastate, flags: flags),
          _handler.device.parseLongPressKeycodeResponse);

  /// Push the base 64 encoded file to the device under test
  ///
  /// For example:
  ///
  ///     await driver.device.pushFile('asPng.png', base64EncodedPngFile);
  ///
  Future<void> pushFile(String path, String base64EncodedData) =>
      _client.sendMobile(
          _handler,
          'pushFile',
          {'remotePath': path, 'payload': base64EncodedData},
          () => _handler.device.buildPushFileRequest(path, base64EncodedData),
          _handler.device.parseLPushFileResponse);

  /// Pull a file as base 64 encoded string
  ///
  /// For example:
  ///
  ///     var pulledFile = await driver.device
  ///         .pullFile('Library/AddressBook/AddressBook.sqlitedb');
  ///     expect(pulledFile.isNotEmpty, true);
  ///
  Future<String> pullFile(String path) => _client.sendMobile(
      _handler,
      'pullFile',
      {'remotePath': path},
      () => _handler.device.buildPullFileRequest(path),
      _handler.device.parsePullFileResponse);

  /// Pull a folder as base 64 encoded string
  ///
  /// For example:
  ///
  ///     var pulFolder = await driver.device.pullFolder('Library/AddressBook');
  ///     expect(pulFolder.isNotEmpty, true);
  ///
  Future<String> pullFolder(String path) => _client.sendMobile(
      _handler,
      'pullFolder',
      {'remotePath': path},
      () => _handler.device.buildPullFolderRequest(path),
      _handler.device.parsePullFolderResponse);

  /// Get clipboard
  ///
  /// Returns base64 encoded string. You must decode it properly.
  ///
  /// For example:
  ///
  ///     // Returns a string which is base64 encoded
  ///     utf8.decode(base64.decode(await driver.device.getClipboard()))
  ///
  Future<String> getClipboard({String contentType = ContentType.plaintext}) =>
      _client.sendMobile(
          _handler,
          'getClipboard',
          switch (_platform) {
            MobilePlatform.android when contentType == ContentType.plaintext =>
              {},
            MobilePlatform.android => null,
            _ => {'contentType': contentType},
          },
          () => _handler.device
              .buildGetClipboardRequest(contentType: contentType),
          _handler.device.parseGetClipboardResponse);

  /// Set clipboard
  /// Sends base64 encoded string. You must decode it properly as the 1st argument.
  ///
  /// `label` argument is only for Android like `'Note'`
  ///
  /// For example:
  ///
  ///     // Gives base64 encoded string
  ///     await driver.device.setClipboard(
  ///         base64.encode(utf8.encode('happy testing')));
  ///
  Future<void> setClipboard(String base64encoded,
          {String contentType = ContentType.plaintext, String? label}) =>
      _client.sendMobile(
          _handler,
          'setClipboard',
          {
            'content': base64encoded,
            'contentType': contentType,
            if (label != null && _platform != MobilePlatform.ios) 'label': label
          },
          () => _handler.device.buildSetClipboardRequest(base64encoded,
              contentType: contentType, label: label),
          _handler.device.parseSetClipboardResponse);

  /// Open notification
  /// Only for Android.
  ///
  /// For example:
  ///
  ///     await driver.device.openNotification()
  ///
  Future<void> openNotification() => _client.sendMobile(
      _handler,
      'openNotifications',
      {},
      _handler.device.buildOpenNotificationRequest,
      _handler.device.parseOpenNotificationResponse);

  /// Start Activity
  /// Only for Android.
  ///
  /// Use [dontStopAppOnResetEnabled] for a boolean restart option. The legacy
  /// [dontStopAppOnReset] accepts 'true' or 'false'; other strings throw a
  /// [FormatException]. The boolean option takes precedence when both are set.
  ///
  /// For example:
  ///
  ///     await driver.device.startActivity(
  ///       appPackage: 'io.appium.android.apis',
  ///       appActivity: 'io.appium.android.apis.ApiDemos');
  ///
  Future<void> startActivity(
          {String? appPackage,
          String? appActivity,
          String? appWaitPackage,
          String? appWaitActivity,
          String? intentAction,
          String? intentCategory,
          String? intentFlags,
          String? optionalIntentArguments,
          @Deprecated('Use dontStopAppOnResetEnabled instead.')
          String? dontStopAppOnReset,
          bool? dontStopAppOnResetEnabled}) =>
      _client.send(
          _handler.device.buildStartActivityRequest(
              appPackage: appPackage,
              appActivity: appActivity,
              appWaitPackage: appWaitPackage,
              appWaitActivity: appWaitActivity,
              intentAction: intentAction,
              intentCategory: intentCategory,
              intentFlags: intentFlags,
              optionalIntentArguments: optionalIntentArguments,
              // ignore: deprecated_member_use_from_same_package
              dontStopAppOnReset: dontStopAppOnReset,
              dontStopAppOnResetEnabled: dontStopAppOnResetEnabled),
          _handler.device.parseStartActivityResponse);

  /// Get current activity
  /// Only for Android.
  ///
  /// For example:
  ///
  ///     await driver.device.getCurrentActivity()
  ///
  Future<String> getCurrentActivity() => _client.sendMobile(
      _handler,
      'getCurrentActivity',
      {},
      _handler.device.buildGetCurrentActivityRequest,
      _handler.device.parseGetCurrentActivityResponse);

  /// Get current package.
  /// Only for Android.
  ///
  /// For example:
  ///
  ///     await driver.device.getCurrentPackage()
  ///
  Future<String> getCurrentPackage() => _client.sendMobile(
      _handler,
      'getCurrentPackage',
      {},
      _handler.device.buildGetCurrentPackageRequest,
      _handler.device.parseGetCurrentPackageResponse);

  /// Set location.
  ///
  /// For example:
  ///
  ///     await driver.device.setLocation(Location(100.0, 30.0, 0.0));
  ///
  Future<void> setLocation(Location location) => _client.send(
      _handler.device.buildSetLocationRequest(location),
      _handler.device.parseSetLocationResponse);

  /// Get current location.
  ///
  /// Returns Location.
  ///
  /// For example:
  ///
  ///     Location l = await driver.device.getLocation();
  ///     expect(l.longitude != null, true);
  ///     expect(l.longitude != null, true);
  ///     expect(l.longitude != null, true);
  ///
  Future<Location> getLocation() => _client.send(
      _handler.device.buildGetLocationRequest(),
      _handler.device.parseGetLocationResponse);

  /// Get the system bar.
  /// For Android
  ///
  /// Example:
  ///
  ///     var systemBar = await driver.device.getSystemBars();
  ///     expect(systemBar['statusBar'] != null, true);
  ///     expect(systemBar['navigationBar'] != null, true);
  ///
  Future<Map<String, dynamic>> getSystemBars() => _client.sendMobile(
      _handler,
      'getSystemBars',
      {},
      _handler.device.buildGetSystemBarsRequest,
      _handler.device.parseGetSystemBarsResponse);

  /// Get the display density.
  /// For Android
  ///
  /// Example:
  ///
  ///     await driver.device.getDisplayDensity();
  ///
  Future<int> getDisplayDensity() => _client.sendMobile(
      _handler,
      'getDisplayDensity',
      {},
      _handler.device.buildGetDisplayDensityRequest,
      _handler.device.parseGetDisplayDensityResponse);

  /// Set the device orientation.
  ///
  /// Example:
  ///
  ///     await driver.device.setOrientation(Orientation.LANDSCAPE);
  ///
  Future<void> setOrientation(Orientation orientation) => _client.send(
      _handler.device.buildSetOrientationRequest(orientation),
      _handler.device.parseSetOrientationResponse);

  /// Get the device orientation.
  ///
  /// Returns Orientation.
  ///
  /// Example:
  ///
  ///     await driver.device.getOrientation();
  ///
  Future<Orientation> getOrientation() => _client.send(
      _handler.device.buildGetOrientationRequest(),
      _handler.device.parseGetOrientationResponse);

  @override
  int get hashCode => _client.hashCode;

  @override
  bool operator ==(other) =>
      other is Device &&
      other._client == _client &&
      other._platform == _platform &&
      other._handler == _handler;

  @override
  String toString() => '$_handler.appState($_client)';
}
