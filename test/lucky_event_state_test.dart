import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revup_flutter_plugin/adiscope_compat.dart';
import 'package:revup_flutter_plugin/revup_flutter_plugin.dart';
import 'package:revup_flutter_plugin/revup_flutter_plugin_method_channel.dart';

/// 혜택(복권) 화면 열림 여부 조회와 열림·닫힘 콜백 (ADX2-3110).
///
/// 네이티브(Android RevupFlutterPlugin.kt · iOS RevupFlutterPlugin.swift)는
/// `revupLuckyEventListener` 채널로 `onLuckyEventOpened` / `onLuckyEventClosed` 를,
/// `revup_flutter_plugin` 채널의 `isLuckyEventShowing` 으로 열림 여부를 주고받는다.
/// 메서드 이름이 한쪽만 바뀌면 콜백이 조용히 사라지므로 이름을 고정한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('revup_flutter_plugin');
  final MethodChannelRevupFlutterPlugin platform =
      MethodChannelRevupFlutterPlugin();
  final List<MethodCall> calls = <MethodCall>[];
  bool showing = false;

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      calls.add(methodCall);
      if (methodCall.method == 'isLuckyEventShowing') return showing;
      return true;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Future<void> sendFromNative(String method) {
    return TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
      'revupLuckyEventListener',
      const StandardMethodCodec().encodeMethodCall(MethodCall(method)),
      (_) {},
    );
  }

  test('isLuckyEventShowing 은 네이티브 값을 그대로 돌려준다', () async {
    showing = true;
    expect(await platform.isLuckyEventShowing(), isTrue);
    showing = false;
    expect(await platform.isLuckyEventShowing(), isFalse);
    expect(calls.map((c) => c.method),
        <String>['isLuckyEventShowing', 'isLuckyEventShowing']);
    expect(calls.first.arguments, isNull);
  });

  test('열림·닫힘 콜백을 네이티브가 보낸 순서대로 받는다', () async {
    final List<String> events = <String>[];
    await RevupListener.setupLuckyEventListener(
      onLuckyEventOpened: () => events.add('opened'),
      onLuckyEventClosed: () => events.add('closed'),
    );

    // 열린 상태에서 다시 show → 이전 화면 닫힘 → 새 화면 열림
    await sendFromNative('onLuckyEventOpened');
    await sendFromNative('onLuckyEventClosed');
    await sendFromNative('onLuckyEventOpened');

    expect(events, <String>['opened', 'closed', 'opened']);
  });

  test('콜백을 넘기지 않아도 기존 luckyEventWebViewNavigated 는 그대로 동작한다', () async {
    String? navigated;
    await RevupListener.setupLuckyEventListener(
      luckyEventWebViewNavigated: (url) => navigated = url,
    );

    await sendFromNative('onLuckyEventOpened'); // 받을 콜백이 없어도 예외 없이 무시
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
      'revupLuckyEventListener',
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('luckyEventWebViewNavigated', 'tnkscheme://x'),
      ),
      (_) {},
    );

    expect(navigated, 'tnkscheme://x');
  });

  test('adiscope 호환 리스너도 열림·닫힘 콜백을 전달한다', () async {
    final List<String> events = <String>[];
    await AdiscopeListener.setupLuckyEventListener(
      onLuckyEventOpened: () => events.add('opened'),
      onLuckyEventClosed: () => events.add('closed'),
    );

    await sendFromNative('onLuckyEventOpened');
    await sendFromNative('onLuckyEventClosed');

    expect(events, <String>['opened', 'closed']);
  });
}
