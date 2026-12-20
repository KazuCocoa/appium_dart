import 'package:webdriver/src/common/exception.dart'; // ignore: implementation_imports
import 'package:webdriver/src/common/request.dart'; // ignore: implementation_imports
import 'package:webdriver/src/common/request_client.dart'; // ignore: implementation_imports

/// Retry a renamed endpoint only when the server does not recognize it.
/// Authentication, permission, session and other server errors are preserved.
Future<T> sendWithLegacyFallback<T>(
    AsyncRequestClient client,
    WebDriverRequest request,
    WebDriverRequest Function() legacyRequest,
    T Function(WebDriverResponse) parse,
    {String? executeMethod}) async {
  try {
    return await client.send(request, parse);
  } on WebDriverException catch (error) {
    final missingExtension = executeMethod != null &&
        error is UnsupportedOperationException &&
        (error.message
                ?.contains("Unsupported execute method '$executeMethod'") ??
            false);
    if (error is! UnknownCommandException &&
        error is! UnknownMethodException &&
        !missingExtension) {
      rethrow;
    }
    return client.send(legacyRequest(), parse);
  }
}
