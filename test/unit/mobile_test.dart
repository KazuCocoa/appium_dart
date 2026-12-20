import 'dart:convert';

import 'package:appium_driver/async_core.dart' as core;
import 'package:test/test.dart';
import 'package:webdriver/src/common/request.dart'; // ignore: implementation_imports

import 'support/recording_client.dart';

void main() {
  late RecordingClient client;
  core.AppiumWebDriver driverFor(
      String? platform, WebDriverResponse Function(WebDriverRequest) respond) {
    client = RecordingClient(core.defaultUri.resolve('session/abc/'), respond);
    return core.AppiumWebDriver(
        core.defaultUri,
        'abc',
        {if (platform != null) 'platformName': platform},
        client,
        core.WebDriverSpec.W3c);
  }

  void check(String name, [Map<String, dynamic>? args]) {
    final request = client.requests.last;
    expect(request.method, HttpMethod.httpPost);
    expect(request.uri, 'execute/sync');
    expect(jsonDecode(request.body!), {
      'script': 'mobile: $name',
      'args': [if (args != null) args],
    });
  }

  for (final platform in ['ANDROID', 'iOS', 'tvOS']) {
    test('app commands on $platform', () async {
      final driver = driverFor(
          platform,
          (request) =>
              response(request.body!.contains('queryAppState') ? 4 : true));
      final android = platform == 'ANDROID';
      final id = {(android ? 'appId' : 'bundleId'): 'com.example'};
      await driver.app.activate('com.example');
      check('activateApp', id);
      expect(await driver.app.isInstalled('com.example'), isTrue);
      check('isAppInstalled', id);
      expect(await driver.appState.get('com.example'),
          core.AppState.RunningInForeground);
      check('queryAppState', id);
      await driver.app.terminate('com.example');
      check('terminateApp', id);
      await driver.app.remove('com.example');
      check('removeApp', id);
      await driver.app.install('file', timeout: const Duration(seconds: 2));
      check(
          'installApp',
          android
              ? {'appPath': 'file', 'timeout': 2000}
              : {'app': 'file', 'timeoutMs': 2000});
    });
  }

  test('Android installation options are flat and preserve false and zero',
      () async {
    final driver = driverFor('Android', (_) => response(null));
    await driver.app.install('app.apk',
        replace: false,
        grantPermissions: true,
        allowTestPackage: false,
        useSdcard: true);
    check('installApp', {
      'appPath': 'app.apk',
      'replace': false,
      'grantPermissions': true,
      'allowTestPackages': false,
      'useSdcard': true
    });
    await driver.app.remove('pkg', keepData: false, timeout: Duration.zero);
    check('removeApp', {'appId': 'pkg', 'keepData': false, 'timeout': 0});
  });

  test('legacy routes preserve options or unknown platform identifiers',
      () async {
    await driverFor(null, (_) => response(null)).app.activate('pkg');
    expect(client.requests.single.uri, 'appium/device/activate_app');
    await driverFor('iOS', (_) => response(null))
        .app
        .remove('pkg', keepData: true);
    expect(client.requests.single.uri, 'appium/device/remove_app');
    expect(jsonDecode(client.requests.single.body!), {
      'appId': 'pkg',
      'options': {'keepData': true}
    });
  });

  test('device, keyboard and app commands preserve typed results', () async {
    Object? result;
    final driver = driverFor('Android', (_) => response(result));
    await driver.device.lock();
    check('lock', {'seconds': 0});
    await driver.device.lock(seconds: const Duration(milliseconds: 2400));
    check('lock', {'seconds': 2});
    await driver.device.unlock();
    check('unlock');
    await driver.keyboard.hide();
    check('hideKeyboard');
    await driver.device.openNotification();
    check('openNotifications');
    await driver.app.background(seconds: const Duration(seconds: -1));
    check('backgroundApp', {'seconds': -1});
    result = false;
    expect(await driver.keyboard.isShown(), isFalse);
    check('isKeyboardShown');
    expect(await driver.device.isLocked(), isFalse);
    check('isLocked');
    result = 420;
    expect(await driver.device.getDisplayDensity(), 420);
    check('getDisplayDensity');
    result = {'key': 'value'};
    expect(await driver.device.getSystemBars(), result);
    check('getSystemBars');
    expect(await driver.app.string(), result);
    check('getAppStrings');
    result = 'text';
    expect(await driver.device.getCurrentActivity(), result);
    check('getCurrentActivity');
    expect(await driver.device.getCurrentPackage(), result);
    check('getCurrentPackage');
    expect(await driver.device.getSystemTime(), result);
    check('getDeviceTime');
    await driver.device.setClipboard('YQ==', label: 'note');
    check('setClipboard',
        {'content': 'YQ==', 'contentType': 'plaintext', 'label': 'note'});
    await driver.device.getClipboard();
    check('getClipboard');
  });

  test('iOS clipboard and file commands preserve Base64 data', () async {
    final driver = driverFor('iOS', (_) => response('YQ=='));
    await driver.device.shake();
    check('shake');
    await driver.device.setClipboard('YQ==', contentType: 'image');
    check('setClipboard', {'content': 'YQ==', 'contentType': 'image'});
    expect(await driver.device.getClipboard(contentType: 'image'), 'YQ==');
    check('getClipboard', {'contentType': 'image'});
    await driver.device.pushFile('/file', 'YQ==');
    check('pushFile', {'remotePath': '/file', 'payload': 'YQ=='});
    expect(await driver.device.pullFile('/file'), 'YQ==');
    check('pullFile', {'remotePath': '/file'});
    expect(await driver.device.pullFolder('/dir'), 'YQ==');
    check('pullFolder', {'remotePath': '/dir'});
  });

  test('legacy file and clipboard requests use their original arguments',
      () async {
    final driver = driverFor(
        'Android',
        (request) => request.uri == 'execute/sync'
            ? errorResponse('unknown command')
            : response('YQ=='));
    await driver.device.pushFile('/file', 'YQ==');
    expect(await driver.device.getClipboard(), 'YQ==');
    expect(client.requests.map((r) => r.uri), [
      'execute/sync',
      'appium/device/push_file',
      'execute/sync',
      'appium/device/get_clipboard',
    ]);
    expect(jsonDecode(client.requests[1].body!),
        {'path': '/file', 'data': 'YQ=='});
    expect(
        jsonDecode(client.requests.last.body!), {'contentType': 'plaintext'});
  });

  test('unsupported clipboard types are preserved on the legacy route',
      () async {
    final driver = driverFor('Android', (_) => response('YQ=='));
    await driver.device.getClipboard(contentType: 'image');
    expect(client.requests.single.uri, 'appium/device/get_clipboard');
    expect(jsonDecode(client.requests.single.body!), {'contentType': 'image'});
  });

  test('a different unsupported execute method does not trigger a retry',
      () async {
    final driver = driverFor(
        'Android',
        (_) => errorResponse('unsupported operation',
            message: "Unsupported execute method 'mobile: unlock'."));
    await expectLater(driver.device.lock(),
        throwsA(isA<core.UnsupportedOperationException>()));
    expect(client.requests.single.uri, 'execute/sync');
  });

  for (final error in [
    'unknown method',
    'unknown command',
    'unsupported operation'
  ]) {
    test('falls back once for missing pressKey ($error)', () async {
      final driver = driverFor(
          'Android',
          (r) => r.uri == 'execute/sync'
              ? errorResponse(error,
                  message: "Unsupported execute method 'mobile: pressKey'.")
              : response(null));
      await driver.device.longPressKeycodeWithBitmasks(66, flags: 0);
      expect(client.requests.map((r) => r.uri),
          ['execute/sync', 'appium/device/long_press_keycode']);
      expect(
          jsonDecode(client.requests.last.body!), {'keycode': 66, 'flags': 0});
    });
  }

  for (final error in [
    'unsupported operation',
    'invalid argument',
    'invalid session id',
    'unknown error'
  ]) {
    test('does not repeat a failed operation on $error', () async {
      final driver = driverFor('Android', (_) => errorResponse(error));
      await expectLater(
          driver.device.lock(), throwsA(isA<core.WebDriverException>()));
      expect(client.requests.single.uri, 'execute/sync');
    });
  }
}
