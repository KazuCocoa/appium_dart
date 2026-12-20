# appium_driver

![Dart CI](https://github.com/KazuCocoa/appium_dart/workflows/Dart%20CI/badge.svg?branch=main)

An Appium client for writing UI tests in Dart, including interactions outside
Flutter views.

- [Getting started](#getting-started)
- [Appium compatibility](#appium-compatibility)
- [API notes and migration](#api-notes-and-migration)
- [Supported commands](#supported-commands)
- [Development](#development)
- [Release](#release)

## Getting started

### Requirements and installation

Requires Dart 3.4 or later (before Dart 4).

Add the package to your Dart project:

```sh
dart pub add appium_driver
```

### Server URL

The default server URL is `http://127.0.0.1:4723/`, matching Appium 2 and 3.
For a server configured with another base path, pass its URL explicitly,
including the trailing slash (for example, `http://127.0.0.1:4723/wd/hub/`).

### Examples and session cleanup

See the [example](./example/main.dart) and [functional tests](./test/functional)
for usage.

Call `driver.quit()` to end the session and close the client's connection, or
`driver.quit(closeSession: false)` to disconnect while keeping the server session.

## Appium compatibility

### Protocol

The client uses the W3C protocol (`WebDriverSpec.W3c` or `Auto`).
`WebDriverSpec.JsonWire` is unsupported and throws `UnsupportedError`.

### Session discovery and logs

Session discovery and log retrieval use `/appium/sessions`, `/se/log/types`,
and `/se/log`, with fallback to the older endpoints only when the server reports
an unknown command or method. Appium 3 session discovery requires starting the
server with `--allow-insecure='*:session_discovery'`.

### Mobile commands

The Dart methods listed below use W3C `execute/sync` with a `mobile:` script.
Existing calls such as `await driver.device.pressKeycodeWithBitmasks(66)`
continue to work. Long presses use the same script with `isLongPress: true`.

The client retries the legacy endpoint once for an unknown command, an
unknown method, or an explicit report that the requested execute method is
unsupported. Other errors propagate to the caller.

For app identifiers and installation options, the client uses the session's
`platformName` to select Android (`appId`) or iOS/tvOS (`bundleId`) arguments.
When attaching to an existing session, supply `platformName` in the capabilities
to enable these mappings. If the mapping is unknown or cannot express the
requested app options, the client uses the legacy endpoint directly.

### Legacy device endpoints

`driver.device.startActivity()` keeps the legacy route because its wait options
have no direct equivalent in `mobile: startActivity`. To use the new argument
format directly, call `driver.execute('mobile: startActivity', [{'component': 'com.example/.MainActivity'}])`.

Other legacy device endpoints depend on the installed Appium driver and version.
Appium 3 removed several of these endpoints; use the corresponding driver
`mobile:` execute methods where needed, for example:

```dart
await driver.execute('mobile: pressKey', [{'keycode': 66}]);
```

See the [Appium 3 endpoint migration guide](https://appium.io/docs/en/latest/guides/migrating-2-to-3/#endpoint-changes).

## API notes and migration

### Activity restart behavior

`driver.device.startActivity` accepts the boolean `dontStopAppOnResetEnabled`:

```dart
await driver.device.startActivity(
  appPackage: 'com.example',
  appActivity: '.MainActivity',
  dontStopAppOnResetEnabled: false,
);
```

The original `dontStopAppOnReset: 'true'` / `'false'` calls remain supported
but are deprecated. These strings are converted to JSON booleans; other strings
throw `FormatException`. The new boolean argument takes precedence when both
are supplied. Omitting both arguments, or passing null, leaves the server
default unchanged.

### Nullable attributes

Element attribute lookups return `String?`: an absent attribute is `null`,
distinct from the literal string `'null'`.

### Android keycode modifiers

`pressKeycodeWithBitmasks` and `longPressKeycodeWithBitmasks` accept integer
`metastate` and `flags` bitmasks:

```dart
await driver.device.pressKeycodeWithBitmasks(66, metastate: 1 | 2, flags: 32);
```

The original `pressKeycode` and `longPressKeycode` methods still accept lists,
but are deprecated. Existing calls remain valid:

```dart
await driver.device.pressKeycode(66, metastate: [1, 2], flags: [32]);
```

List entries are combined with bitwise OR before sending. Empty lists produce
zero, and omitted or null arguments are not sent.

## Supported commands

### WebDriver commands

See the [webdriver.dart API reference](https://pub.dev/documentation/webdriver/latest).

- Some W3C actions
    - https://pub.dev/documentation/webdriver/latest/webdriver.io/Mouse-class.html
    - https://github.com/google/webdriver.dart/blob/6d7943ef098d3c938b1f4da5a8590fe827f3dd80/lib/src/handler/w3c/mouse.dart

### Appium actions

The client supports W3C commands such as finding elements, clicking, and sending
keys. The list below tracks client implementations; availability on the server
depends on the Appium version and installed driver. See
[Appium compatibility](#appium-compatibility) for limitations.

#### Sessions and contexts

- [x] directConnectXxxx
- [x] batch command
- [x] CDP command: `[HttpMethod.httpPost, 'session/:session_id/goog/cdp/execute']`
- [x] `[HttpMethod.httpGet, 'appium/sessions']` (legacy fallback: `sessions`)
- [x] `[HttpMethod.httpGet, 'session/:session_id/contexts']`
- [x] `[HttpMethod.httpPost, 'session/:session_id/context']`
- [x] `[HttpMethod.httpGet, 'session/:session_id/context']`

#### Legacy element and application commands

- ~~[x] `[HttpMethod.httpPost, 'session/:session_id/appium/element/:id/value']`~~ Deprecated.
- ~~[x] `[HttpMethod.httpPost, 'session/:session_id/appium/element/:id/replace_value']`~~ Deprecated.
- ~~[x] `[HttpMethod.httpPost, 'session/:session_id/appium/app/launch']`~~ Deprecated
- ~~[x] `[HttpMethod.httpPost, 'session/:session_id/appium/app/close']`~~ Deprecated
- ~~[x] `[HttpMethod.httpPost, 'session/:session_id/appium/app/reset']`~~ Deprecated
- [x] `mobile: backgroundApp` (legacy fallback `background`)
- [x] `mobile: getAppStrings` (legacy fallback `strings`)

#### Device and application control

- [x] `mobile: isLocked` (legacy fallback `is_locked`)
- [x] `mobile: unlock` (legacy fallback `unlock`)
- [x] `mobile: lock` (legacy fallback `lock`)
- [x] `mobile: getDeviceTime` (legacy fallback `system_time`)
- [x] `mobile: installApp` (legacy fallback `install_app`)
- [x] `mobile: removeApp` (legacy fallback `remove_app`)
- [x] `mobile: isAppInstalled` (legacy fallback `app_installed`)
- [x] `mobile: activateApp` (legacy fallback `activate_app`)
- [x] `mobile: terminateApp` (legacy fallback `terminate_app`)
- [x] `mobile: queryAppState` (legacy fallback `app_state`)
- [x] `mobile: shake` (legacy fallback `shake`)
- [x] `mobile: hideKeyboard` (legacy fallback `hide_keyboard`)
- [x] `mobile: pressKey` (legacy fallback `press_keycode`)
- [x] `mobile: pressKey` with `isLongPress: true` (legacy fallback `long_press_keycode`)

#### Files and clipboard

- [x] `mobile: pushFile` (legacy fallback `push_file`)
- [x] `mobile: pullFile` (legacy fallback `pull_file`)
- [x] `mobile: pullFolder` (legacy fallback `pull_folder`)
- [x] `mobile: getClipboard` (legacy fallback `get_clipboard`)
- [x] `mobile: setClipboard` (legacy fallback `set_clipboard`)

#### Settings and device information

- [x] `[HttpMethod.httpGet, 'session/:session_id/appium/settings']`
- [x] `[HttpMethod.httpPost, 'session/:session_id/appium/settings']`
- [x] `mobile: isKeyboardShown` (legacy fallback `is_keyboard_shown`)
- [x] `mobile: openNotifications` (legacy fallback `open_notifications`)
- [x] `[HttpMethod.httpPost, 'session/:session_id/appium/device/start_activity']`
- [x] `mobile: getCurrentActivity` (legacy fallback `current_activity`)
- [x] `mobile: getCurrentPackage` (legacy fallback `current_package`)
- [x] `mobile: getSystemBars` (legacy fallback `system_bars`)
- [x] `mobile: getDisplayDensity` (legacy fallback `display_density`)

#### Screen recording

- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/stop_recording_screen']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/start_recording_screen']`

#### Status, elements, and location

- [x] `[HttpMethod.httpGet, 'status']`
- [x] `[HttpMethod.httpGet, 'session/:session_id/element/:id/displayed']`
- [x] `[HttpMethod.httpGet, 'session/:session_id']`
- [x] `[HttpMethod.httpGet, 'session/:session_id/location']`
- [x] `[HttpMethod.httpPost, 'session/:session_id/location']`

#### Input methods

- [x] `[HttpMethod.httpGet, 'session/:session_id/ime/available_engines']`
- [x] `[HttpMethod.httpGet, 'session/:session_id/ime/active_engine']`
- [x] `[HttpMethod.httpGet, 'session/:session_id/ime/activated']`
- [x] `[HttpMethod.httpPost, 'session/:session_id/ime/deactivate']`
- [x] `[HttpMethod.httpPost, 'session/:session_id/ime/activate']`

#### Logs and events

- [x] `[HttpMethod.httpGet, 'session/:session_id/se/log/types']` (legacy fallback: `log/types`)
- [x] `[HttpMethod.httpPost, 'session/:session_id/se/log']` (legacy fallback: `log`)
- [x] `[HttpMethod.httpGet, 'session/:session_id/appium/events']`
- [x] `[HttpMethod.httpPost, 'session/:session_id/appium/log_event']`

#### Orientation and Flutter finders

- [x] `[HttpMethod.httpGet, 'session/:session_id/orientation']`
- [x] `[HttpMethod.httpPost, 'session/:session_id/orientation']`
- [x] Add finder for https://github.com/truongsinh/appium-flutter-driver

### Not planned or low priority

Most of the commands below are available via extension commands, starting with `mobile:` in https://github.com/appium/appium-uiautomator2-driver, for example. Thus, they would not be implemented.

- ~~[ ] `[HttpMethod.httpPost, 'session/:session_id/touch/perform']`~~ # W3C actions should be an alternative
- ~~[ ] `[HttpMethod.httpPost, 'session/:session_id/touch/multi/perform']`~~ # W3C actions should be an alternative
- ~~[ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/keyevent']`~~ # Only for Selendroid
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/finger_print']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/compare_images']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/toggle_airplane_mode']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/toggle_wifi']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/toggle_data']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/toggle_location_services']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/app/end_test_coverage']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/performanceData/types']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/getPerformanceData']`
- [ ] `[HttpMethod.httpGet, 'session/:session_id/network_connection']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/network_connection']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/send_sms']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/gsm_call']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/gsm_signal']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/gsm_voice']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/network_speed']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/power_capacity']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/device/power_ac']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/simulator/touch_id']`
- [ ] `[HttpMethod.httpPost, 'session/:session_id/appium/simulator/toggle_touch_id_enrollment']`
- ~~[ ] `[HttpMethod.httpGet, 'session/:session_id/timeouts']`~~ <= already has
- ~~[ ] `[HttpMethod.httpPost, 'session/:session_id/keys']`~~ <= will be deprecated in W3C. Use W3C actions instead.

## Development

### Install dependencies

```sh
dart pub get
```

### Analyze and format

```sh
dart analyze
dart format .
```

### Run tests

Unit tests:

```sh
dart test test/unit
```

Functional tests require a running Appium server and a configured device or
emulator. See the setup in [test/functional](./test/functional).

```sh
dart test test/functional
```

### Check package quality

```sh
dart run pana .
```

## Release

### Publish a release

1. Bump the version in `pubspec.yaml`.
2. Move the changes under `Unreleased` in `CHANGELOG.md`
   to a section with the release version and date.
3. Verify CI passes on the minimum supported Dart SDK and stable.
4. Run `dart pub publish --dry-run` and review files and warnings.
5. Commit and push the release changes, including the publishing workflow.
6. Tag that commit with the exact version in `pubspec.yaml` and push the tag.
   For example, for version `0.9.0`:

   ```sh
   git tag 0.9.0
   git push origin 0.9.0
   ```

7. Check the [publishing workflow run](https://github.com/KazuCocoa/appium_dart/actions/workflows/publish.yml)
   and confirm the new version appears on [pub.dev](https://pub.dev/packages/appium_driver).

Pushing a stable version tag (`major.minor.patch`) triggers a dry run and then
publishes the package automatically. Branch pushes and pull requests do not
trigger publishing.
