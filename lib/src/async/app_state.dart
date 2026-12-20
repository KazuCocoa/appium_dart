import 'dart:async';

import 'package:appium_driver/src/async/mobile.dart';
import 'package:appium_driver/src/common/webdriver_handler.dart';
import 'package:appium_driver/src/common/app_state.dart' as app_state_enum;

import 'package:webdriver/src/common/request_client.dart'; // ignore: implementation_imports

class AppState {
  final AsyncRequestClient _client;
  final AppiumWebDriverHandler _handler;
  final MobilePlatform? _platform;

  AppState(this._client, this._handler, [this._platform]);

  /// Get app state
  Future<app_state_enum.AppState> get(String appId) => _client.sendMobile(
      _handler,
      'queryAppState',
      _platform?.appIdentifier(appId),
      () => _handler.appState.buildGetAppStateRequest(appId),
      _handler.appState.parseGetAppState);

  @override
  int get hashCode => _client.hashCode;

  @override
  bool operator ==(other) =>
      other is AppState &&
      other._client == _client &&
      other._platform == _platform &&
      other._handler == _handler;

  @override
  String toString() => '$_handler.appState($_client)';
}
