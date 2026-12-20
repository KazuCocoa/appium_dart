import 'package:appium_driver/src/async/legacy_request.dart';
import 'package:appium_driver/src/common/webdriver_handler.dart';
import 'package:webdriver/src/common/request.dart'; // ignore: implementation_imports
import 'package:webdriver/src/common/request_client.dart'; // ignore: implementation_imports

enum MobilePlatform {
  android,
  ios;

  static MobilePlatform? fromCapabilities(Map<String, dynamic> capabilities) {
    switch (capabilities['platformName']?.toString().toLowerCase()) {
      case 'android':
        return android;
      case 'ios':
      case 'tvos':
        return ios;
      default:
        return null;
    }
  }

  Map<String, String> appIdentifier(String id) =>
      this == android ? {'appId': id} : {'bundleId': id};
}

extension MobileCommands on AsyncRequestClient {
  /// A null argument map selects the legacy route when the platform or
  /// requested options have no known equivalent in the execute method.
  Future<T> sendMobile<T>(
      AppiumWebDriverHandler handler,
      String command,
      Map<String, dynamic>? arguments,
      WebDriverRequest Function() legacy,
      T Function(WebDriverResponse) parse) {
    if (arguments == null) return send(legacy(), parse);
    final script = 'mobile: $command';
    final request = handler.core
        .buildExecuteRequest(script, arguments.isEmpty ? [] : [arguments]);
    return sendWithLegacyFallback(this, request, legacy, parse,
        executeMethod: script);
  }
}
