import 'dart:async';

import 'package:appium_driver/src/async/mobile.dart';
import 'package:appium_driver/src/common/webdriver_handler.dart';

import 'package:webdriver/src/common/request_client.dart'; // ignore: implementation_imports

class AppManagement {
  final AsyncRequestClient _client;
  final AppiumWebDriverHandler _handler;
  final MobilePlatform? _platform;

  AppManagement(this._client, this._handler, [this._platform]);

  /// activate the app
  Future<void> activate(String appId) => _client.sendMobile(
      _handler,
      'activateApp',
      _platform?.appIdentifier(appId),
      () => _handler.app.buildActivateAppRequest(appId),
      _handler.app.parseActivateAppResponse);

  /// go to background the app
  Future<void> background({Duration? seconds}) => _client.sendMobile(
      _handler,
      'backgroundApp',
      {'seconds': seconds?.inSeconds ?? 0},
      () => _handler.app.buildBackgroundAppRequest(seconds: seconds),
      _handler.app.parseBackgroundAppResponse);

  Future<void> install(String path,
          {bool? replace,
          Duration? timeout,
          bool? allowTestPackage,
          bool? useSdcard,
          bool? grantPermissions}) =>
      _client.sendMobile(
          _handler,
          'installApp',
          switch (_platform) {
            MobilePlatform.android => {
                'appPath': path,
                if (replace != null) 'replace': replace,
                if (timeout != null) 'timeout': timeout.inMilliseconds,
                if (allowTestPackage != null)
                  'allowTestPackages': allowTestPackage,
                if (useSdcard != null) 'useSdcard': useSdcard,
                if (grantPermissions != null)
                  'grantPermissions': grantPermissions
              },
            MobilePlatform.ios
                when replace == null &&
                    allowTestPackage == null &&
                    useSdcard == null &&
                    grantPermissions == null =>
              {
                'app': path,
                if (timeout != null) 'timeoutMs': timeout.inMilliseconds
              },
            _ => null,
          },
          () => _handler.app.buildInstallAppRequest(path,
              replace: replace,
              timeout: timeout,
              allowTestPackage: allowTestPackage,
              useSdcard: useSdcard,
              grantPermissions: grantPermissions),
          _handler.app.parseInstallAppResponse);

  Future<bool> isInstalled(String appId) => _client.sendMobile(
      _handler,
      'isAppInstalled',
      _platform?.appIdentifier(appId),
      () => _handler.app.buildIsAppInstalledRequest(appId),
      _handler.app.parseIsAppInstalledResponse);

  Future<void> remove(String appId, {bool? keepData, Duration? timeout}) =>
      _client.sendMobile(
          _handler,
          'removeApp',
          switch (_platform) {
            MobilePlatform.android => {
                'appId': appId,
                if (keepData != null) 'keepData': keepData,
                if (timeout != null) 'timeout': timeout.inMilliseconds
              },
            MobilePlatform.ios when keepData == null && timeout == null => {
                'bundleId': appId
              },
            _ => null,
          },
          () => _handler.app.buildRemoveAppRequest(appId,
              keepData: keepData, timeout: timeout),
          _handler.app.parseRemoveAppResponse);

  Future<void> terminate(String appId) => _client.sendMobile(
      _handler,
      'terminateApp',
      _platform?.appIdentifier(appId),
      () => _handler.app.buildTerminateAppRequest(appId),
      _handler.app.parseTerminateResponse);

  Future<Map<String, dynamic>> string() => _client.sendMobile(
      _handler,
      'getAppStrings',
      {},
      _handler.app.buildGetStringRequest,
      _handler.app.parseGetStringResponse);

  @override
  int get hashCode => _client.hashCode;

  @override
  bool operator ==(other) =>
      other is AppManagement &&
      other._client == _client &&
      other._platform == _platform &&
      other._handler == _handler;

  @override
  String toString() => '$_handler.appManagemenet($_client)';
}
