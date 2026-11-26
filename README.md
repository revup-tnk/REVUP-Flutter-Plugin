# Revup Flutter Plugin
[![pub package](https://img.shields.io/badge/Flutter-1.4.0-blue)](./CHANGELOG.md)
[![Android](https://img.shields.io/badge/Android-1.0.12-blue)](https://github.com/tnkfactory/REVUP-ANDROID-SDK)
[![iOS](https://img.shields.io/badge/iOS-1.2.2-blue)](https://github.com/revup-tnk/REVUP-iOS-SDK)

- Flutter Minimum Version : 3.44 (Dart 3.12) — 1.2.0 부터. 그보다 낮은 Flutter 에서는 pub 이 1.1.0 을 고른다
- Android Target API Level : 31+
- Android Minimum API Level : 24
- iOS Minimum Version : 15.0
- Xcode Minimum Version : Xcode 16.0
<details>
<summary>Networks Version</summary>
<div markdown="1">  

| Ad Network          | Android Version | iOS Version |
|---------------------|-----------------|-------------|
| AdMob               | 25.5.0          | 13.11.0     |
| AppLovin            | 13.6.4          | 13.6.4      |
| BidMachine          | 3.8.0           | 3.8.2       |
| Bigo                | 6.1.0           | 6.1.0       |
| Chartboost          | 9.14.1          | 9.14.2      |
| DT Exchange         | 8.4.7           | 8.5.0       |
| InMobi              | 11.4.1          | 11.5.0      |
| Ironsource          | 9.6.0           | 9.6.1.0     |
| Liftoff(Vungle)     | 7.7.8           | 7.7.8       |
| Line                | 3000.1.1        | 3.1.1       |
| Meta(Fan)           | 6.22.0          | 6.22.0      |
| Mintegral(Mobvista) | 17.1.81         | 8.1.7       |
| Moloco              | 4.12.0          | 4.11.1      |
| Ogury               | 6.3.1           | 5.3.1       |
| Pangle              | 8.3.0.4         | 8.3.0.9     |
| PubMatic            | 5.4.1           | 5.4.1       |
| TnkPub              | 7.25.19         | 1.25        |
| Unity Ads           | 4.20.1          | 4.21.0      |
| Verve               | 3.9.2           | 없음          |


</div>
</details>
<br/>

## Contents
#### [Add the Revup package to Your Project](#add-the-revup-package-to-your-project-1)
- [Installation](#1-installation)
- [Setup Android](#2-setup-android)
- [Setup iOS](#3-setup-ios)
#### [Revup Overview](#revup-overview-1)
- [Import](#1-import)
- [RevupFlutterPlugin 생성](#2-revupflutterplugin-생성)
- [Initialize](#3-initialize)
- [사용자 정보 설정](#4-사용자-정보-설정)
- [Lucky Event](#5-lucky-event)
- [RewardedVideo](#6-rewardedvideo)
- [Interstitial](#7-interstitial)
- [RewardedInterstitial](#8-rewardedinterstitial)
- [Etc](#9-etc)
#### [웹사이트 필수 등록](#웹사이트-필수-등록-android-전용)
#### [Revup Server 연동하기](./doc/reward_callback_info.md)
#### [Privacy Manifest 정책 적용](#privacy-manifest-정책-적용-ios-전용)
#### [Revup Error Information](./doc/error_info.md)
#### [Adiscope에서 마이그레이션하기](./doc/migration_from_adiscope.md)
#### etc
- [Sample App 폴더 이동](./example)
- [Releases](./CHANGELOG.md)
- [LICENSE](./LICENSE)
<br/>


## Add the Revup package to Your Project
### 1. Installation
#### A. Latest version Installation
```ruby
flutter pub add revup_flutter_plugin
```
- 프로젝트의 IDE루트 경로에서 터미널을 열고 위과 같이 실행하여 플러그인을 설치
<br/>

#### B. Specific version Installation
```ruby
flutter pub add revup_flutter_plugin:1.4.0
```
- 프로젝트의 IDE루트 경로에서 터미널을 열고 위과 같이 특정 버전을 추가로 실행하여 플러그인을 설치    
<br/><br/><br/>

### 2. Setup Android
#### A. Setup AndroidManifest
```xml
<application>
    <meta-data android:name="adiscope_media_id" android:value="${adiscope_media_id}"/>
    <meta-data android:name="adiscope_media_secret" android:value="${adiscope_media_secret}"/>
    <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="${revup_admob_id}"/>
</application>
```
- Android 프로젝트의 `AndroidManifest.xml`파일에 다음과 같은 설정
- meta-data 복사해서 변경 없이 추가 (아래 B - 나의 Module Gradle의 변수 값을 참조 함)
<br/>

#### B. Setup Gradle
##### 가. Setup Project Gradle
```gradle
allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url "https://repository.tnkad.net/repository/public/" }   // [필수] Revup
    }
}
```
- Revup SDK는 Maven Central이 아니라 자체 Maven 저장소에 배포됩니다. **저장소 추가는 필수입니다.**
- 이 저장소 하나로 충분합니다. 미러링·그룹 설정이 되어 있어 네트워크 어댑터가 쓰는 SDK
  (applovin · bytedance · chartboost · bidmachine · ogury · mintegral · ironsource · pubmatic · verve 등)도
  이 경로로 함께 받습니다. 예전 안내대로 네트워크별 저장소를 나열해 두었다면 지워도 됩니다
- 프로젝트 파일 내에 {projectroot}/android/build.gradle 파일에 `maven` 추가

최근 Flutter 템플릿처럼 `android/build.gradle.kts` (Kotlin DSL) 를 쓰는 프로젝트는 문법이 다르다.
위 Groovy 예시를 그대로 붙이면 빌드 스크립트 오류가 난다.
```kotlin
allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://repository.tnkad.net/repository/public/") }   // [필수] Revup
    }
}
```
<br/>

##### 나. Setup Module Gradle
```gradle
android {
    defaultConfig {
        manifestPlaceholders = [
                adiscope_media_id    : "media id 기입 필요",
                adiscope_media_secret: "media secret 기입 필요",
                adiscope_sub_domain  : "sub domain 기입 필요",		// 옵션값 (오퍼월 상세페이지 이동 기능, 필요시 담당자 전달 예정)
                revup_admob_id    : "admob_app_id 기입 필요"           // Admob 사용 시 필요
        ]
    }
}
dependencies {
    // BOM 으로 연동하면 어댑터 버전을 개별로 명시할 필요가 없다
    implementation platform('com.tnkfactory.revup:revup-bom:1.0.12')

    implementation 'com.tnkfactory.revup:revupCore'
    implementation 'com.tnkfactory.revup:revupAndroid'
    implementation 'com.tnkfactory.revup:revupLuckyEvent'                   // 복권(Lucky Event) 사용 시

    implementation 'com.tnkfactory.revup:adapter.chartboost'                // chartboost
    implementation 'com.tnkfactory.revup:adapter.max'                       // max
    implementation 'com.tnkfactory.revup:adapter.admob'                     // admob
    implementation 'com.tnkfactory.revup:adapter.pangle'                    // pangle
    implementation 'com.tnkfactory.revup:adapter.vungle'                    // vungle
    implementation 'com.tnkfactory.revup:adapter.tnkpub'                    // tnkpub
}
```
`android/app/build.gradle.kts` (Kotlin DSL) 에서는 이렇게 쓴다.
```kotlin
android {
    defaultConfig {
        manifestPlaceholders += mapOf(
            "adiscope_media_id" to "media id 기입 필요",
            "adiscope_media_secret" to "media secret 기입 필요",
            "adiscope_sub_domain" to "sub domain 기입 필요",   // 옵션값
            "revup_admob_id" to "admob_app_id 기입 필요",      // Admob 사용 시 필요
        )
    }
}
dependencies {
    implementation(platform("com.tnkfactory.revup:revup-bom:1.0.12"))

    implementation("com.tnkfactory.revup:revupCore")
    implementation("com.tnkfactory.revup:revupAndroid")
    implementation("com.tnkfactory.revup:revupLuckyEvent")                 // 복권(Lucky Event) 사용 시

    implementation("com.tnkfactory.revup:adapter.chartboost")              // chartboost
    implementation("com.tnkfactory.revup:adapter.max")                     // max
    implementation("com.tnkfactory.revup:adapter.admob")                   // admob
    implementation("com.tnkfactory.revup:adapter.pangle")                  // pangle
    implementation("com.tnkfactory.revup:adapter.vungle")                  // vungle
    implementation("com.tnkfactory.revup:adapter.tnkpub")                  // tnkpub
}
```
- 애디스콥 측에 media_id 와 media_secret, sub_domain 문의!
- adiscope_media_id: 매체 아이디
- adiscope_media_secret: 매체 시크릿키
- adiscope_sub_domain: 옵션값 (오퍼월 상세페이지 이동 기능, 필요시 담당자 전달 예정)
- revup_admob_id: admob을 접속 하기 위한 키
- 프로젝트 파일 내에 {projectroot}/android/app/build.gradle 파일에 `manifestPlaceholders`, `implementation` 추가
- Third Party 네트워크사들을 확인 후 필요한 네트워크사들만 추가
- 특정 버전의 adapter들 버전을 확인 방법
  - `Releases`에서 `Source Code` 파일 다운로드 후 `README.md` 파일 확인
- Adapter Version이 상이할 경우 Initialize시 Log를 통해 확인 가능<br/>
<br/><br/><br/>

### 3. Setup iOS
#### A. Setup Podfile
```ruby
platform :ios, '15.0'  # iOS 최소 지원 15.0 (Xcode 27 대응)

target 'Runner' do
  # REVUP.xcframework 는 정적 라이브러리이므로 static linkage 가 필요하다
  use_frameworks! :linkage => :static
  use_modular_headers!

  # REVUP 은 단일 pod + subspec 구조다. 필요한 subspec 만 골라 추가한다.
  # (umbrella 인 pod 'REVUP' 를 쓰면 default_subspecs 로 모든 광고 네트워크가 딸려온다)
  pod 'REVUP/Core', '1.2.2'
  pod 'REVUP/LuckyEvent', '1.2.2'
  pod 'REVUP/AdManager', '1.2.2'
  pod 'REVUP/AdMob', '1.2.2'
  pod 'REVUP/ChartBoost', '1.2.2'
  pod 'REVUP/MobVista', '1.2.2'
  pod 'REVUP/Pangle', '1.2.2'
  pod 'REVUP/Vungle', '1.2.2'
  pod 'REVUP/TnkPub', '1.2.2'
  pod 'REVUP/Max', '1.2.2'
  pod 'REVUP/MaxMediaAdManager', '1.2.2'
  pod 'REVUP/MaxMediaAdMob', '1.2.2'
  pod 'REVUP/MaxMediaBidMachine', '1.2.2'
  pod 'REVUP/MaxMediaBigo', '1.2.2'
  pod 'REVUP/MaxMediaChartBoost', '1.2.2'
  pod 'REVUP/MaxMediaDTExchange', '1.2.2'
  pod 'REVUP/MaxMediaFan', '1.2.2'
  pod 'REVUP/MaxMediaInMobi', '1.2.2'
  pod 'REVUP/MaxMediaIronSource', '1.2.2'
  pod 'REVUP/MaxMediaLine', '1.2.2'
  pod 'REVUP/MaxMediaMobVista', '1.2.2'
  pod 'REVUP/MaxMediaMoloco', '1.2.2'
  pod 'REVUP/MaxMediaOgury', '1.2.2'
  pod 'REVUP/MaxMediaPangle', '1.2.2'
  pod 'REVUP/MaxMediaPubMatic', '1.2.2'
  pod 'REVUP/MaxMediaUnityAds', '1.2.2'
  pod 'REVUP/MaxMediaVungle', '1.2.2'
end

post_install do |installer|
  # Apple Silicon 시뮬레이터 대응 — 아래 "Apple Silicon 시뮬레이터에서 빌드가 안 될 때" 참고
  support = File.join(installer.sandbox.root, 'Target Support Files')
  bigo_key = /\AEXCLUDED_ARCHS__EFFECTIVE_PLATFORM_SUFFIX_simulator__NATIVE_ARCH_64_BIT_x86_64/
  Dir.glob(File.join(support, 'BigoADS*', '*.xcconfig')).each do |path|
    content = File.read(path)
    cleaned = content.lines.reject { |l| l =~ bigo_key }.join
    File.write(path, cleaned) if cleaned != content
  end
  installer.pods_project.targets.select { |t| t.name.start_with?('BigoADS') }.each do |target|
    target.build_configurations.each do |config|
      config.build_settings.delete_if { |key, _| key =~ bigo_key }
    end
  end
  Dir.glob(File.join(support, 'IronSourceAdQualitySDK*', '*.xcconfig')).each do |path|
    content = File.read(path)
    cleaned = content.gsub(/^(EXCLUDED_ARCHS\[sdk=iphonesimulator\*\] = .*?)\barm64e\b ?/) { $1 }
    File.write(path, cleaned) if cleaned != content
  end

  # Xcode 27 대응 — Pods 타겟의 deployment target 을 15.0 이상으로 맞춘다
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      # Xcode 27 은 15.0 미만 deployment target 을 지원하지 않는다
      current = config.build_settings['IPHONEOS_DEPLOYMENT_TARGET']
      if current.nil? || current.to_f < 15.0
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
      end
    end
  end
end
```
- 프로젝트 파일 내에 {projectroot}/ios/Podfile 파일에 `pod` 추가
- Third Party 네트워크사들을 확인 후 필요한 네트워크사들만 추가
- Adapter Version이 상이할 경우 Initialize시 Xcode Log를 통해 확인 가능<br/>

##### Apple Silicon 시뮬레이터에서 빌드가 안 될 때
`Unable to find a destination … iOS Simulator platform doesn't match Runner.app's supported platforms`
로 시뮬레이터 빌드가 실패하면 앱에서 arm64 가 빠진 것이다. iOS 26+ 시뮬레이터는 arm64 로만 돈다.
- Flutter 는 Pods 빌드 설정에 `EXCLUDED_ARCHS … arm64` 문자열이 보이면 "arm64 미지원"으로 판정해 앱에서도 arm64 를 뺀다
- `REVUP/MaxMediaBigo` 가 가져오는 BigoADS 의 옛 설정(Xcode 12 + Intel Mac 전용)과,
  IronSourceAdQualitySDK 의 `arm64e`(Flutter 3.47 미만에서만) 가 이 판정에 잘못 걸린다
- 위 `post_install` 의 앞부분이 그 설정만 걷어낸다. 실기기 빌드에는 영향이 없다
- 적용 후에도 이전 빌드가 남긴 설정 때문에 한 번 더 실패하면, 아래로 Xcode 설정을 다시 만든 뒤 실행한다
```bash
flutter build ios --config-only --simulator
```
<br/>

#### B. Setup Plist
- 프로젝트 파일 내에 {projectroot}/ios/Runner/Info.plist 파일에 추가

##### 가. REVUPMediaId, REVUPMediaSecret 추가
```xml
<key>REVUPMediaId</key>
<string>{media id 기입 필요}</string>
<key>REVUPMediaSecret</key>
<string>{media secret 기입 필요}</string>
```
<br/>

##### 나. App Tracking Permission 추가
```xml
<key>NSUserTrackingUsageDescription</key>
<string></string>
```
- ex : Some ad content may require access to the user tracking.
<br/>

##### 다. SKAdNetwork 추가 ([Download](https://github.com/revup-tnk/REVUP-iOS-SDK/releases/download/1.0.0/REVUPSkAdNetworks.plist))
```xml
<dict>
    <key>SKAdNetworkItems</key>
    <array>
	<dict>
	    <key>SKAdNetworkIdentifier</key>
	    <string></string>
	</dict>
    </array>
</dict>
```
- SKAdNetwork Download File 내용 추가 ([Download](https://github.com/revup-tnk/REVUP-iOS-SDK/releases/download/1.0.0/REVUPSkAdNetworks.plist))
<br/>

##### 라. Admob, Max의 Admob 사용 시 추가
```xml
<key>GADIsAdManagerApp</key>
<true/>
<key>GADApplicationIdentifier</key>
<string>{admob_app_id 기입 필요}</string>
```
- "GADIsAdManagerApp" 설정 및 "GADApplicationIdentifier"의 Key 설정
<br/><br/><br/><br/>

## Revup Overview
### 1. Import
```dart
import 'package:revup_flutter_plugin/revup_flutter_plugin.dart';
```
- Revup을 사용하기 위해서 추가    
<br/><br/><br/>

### 2. RevupFlutterPlugin 생성
```dart
final _revupFlutterPlugin = RevupFlutterPlugin();
```
- Revup을 사용하기 위해서 추가    
<br/><br/><br/>

### 3. Initialize
#### A. Code에서 Media 없이 Initialize 방법
```dart
Future<void> initialize() async {
    bool result = await _revupFlutterPlugin.initialize() ?? false;
    if (result) {
        // Initialize Call Back
    } else {
        // Initialize Fail
    }
}
```
- Android는 [AndroidManifest](#a-setup-androidmanifest) 파일과 [Module Gradle](#나-setup-module-gradle) 파일 세팅 필요
- iOS는 [Plist](#가-revupmediaid-revupmediasecret-추가) 파일 세팅 필요
- App 실행 시 1회 설정 권장
- Revup에서는 Google Play 가족 정책을 준수해야 함 (Android 전용 - [Revup Google Play 가족 정책 확인](./doc/familiespolicy.md))
  - ${정책\ {\color{red}미준수시}}\ 광고에\ 제한이\ 생김$ (광고 물량 축소 및 오퍼월 진입 불가)
<br/>

#### B. Code에서 직접 Media 넣어서 Initialize 방법
```dart
Future<void> initialize() async {
    var mediaId = "";        // 관리자를 통해 발급
    var mediaSecret = "";    // 관리자를 통해 발급
    var callbackTag = "";    // 관리자를 통해 발급, 기본 ""
    var childYN = "";        // 어린이 여부를 설정 해주는 값(Google GMA에 세팅)
    bool result = await _revupFlutterPlugin.initialize(mediaId, mediaSecret, callbackTag, childYN) ?? false;
    if (result) {
        // Initialize Call Back
    } else {
        // Initialize Fail
    }
}
```
- App 실행 시 1회 설정 권장
- Revup에서는 Google Play 가족 정책을 준수해야 함 (Android 전용 - [Revup Google Play 가족 정책 확인](./doc/familiespolicy.md))
  - ${정책\ {\color{red}미준수시}}\ 광고에\ 제한이\ 생김$ (광고 물량 축소 및 오퍼월 진입 불가) 
<br/><br/><br/>

### 4. 사용자 정보 설정
```dart
Future<void> setUserId() async {
    var userId = "";        // set unique user id to identify the user in reward information
    bool result =  await _revupFlutterPlugin.setUserId(userId) ?? false;
}
```
- `RewardedVideo`, `RewardedInterstitial`를 사용하기 위해 ${\color{red}필수}$ 설정
- 64자까지 설정 가능 
<br/><br/><br/>

### 5. Lucky Event
복권 등 서드파티 이벤트 웹 페이지를 노출합니다. 이벤트 아이디와 키값은 매체 영업팀을 통해 발급받습니다.

Android 는 `revupLuckyEvent` 모듈, iOS 는 `REVUP/LuckyEvent` subspec 이 연동되어 있어야 합니다.

#### A. Settings
```dart
Future<void> setLuckyEventAppId() async {
    var eventId = "";       // 이벤트 식별 키값 (관리자를 통해 발급)
    var pubId = "";         // 이벤트 매체 식별 키값 (관리자를 통해 발급)
    bool result = await _revupFlutterPlugin.setLuckyEventAppId(eventId, pubId) ?? false;
}
```
- **사용자 정보 설정(setUserId)** 완료 후 호출
<br/>

#### B. Theme
```dart
Future<void> setLuckyEventTheme() async {
    // light : 단말 설정과 무관하게 항상 라이트
    // dark  : 단말 설정과 무관하게 항상 다크
    // system: 단말의 다크모드 설정을 따름 (기본값)
    bool result = await _revupFlutterPlugin
        .setLuckyEventTheme(RevupLuckyEventTheme.system) ?? false;
}
```
- 적용 범위는 SDK 가 그리는 ${\color{red}네이티브\ 영역}$ 입니다 — 화면 배경, 상태바·내비게이션바 아이콘 대비, SDK 안내 팝업
- 이벤트 웹 페이지 자체는 웹에서 정한 대로 표시됩니다
- **Show 호출 전** 에 설정해야 하며, 이미 떠 있는 화면에는 반영되지 않음
- 기본값이 `system` 이므로, 별도 설정이 없으면 다크모드 단말에서 화면이 다크로 표시됨
- Android `1.0.9` / iOS `1.1.9` 이상 필요
<br/>

#### C. Show
```dart
Future<void> showLuckyEvent() async {
    bool result = await _revupFlutterPlugin.showLuckyEvent() ?? false;
}
```
- 혜택(복권) 화면이 이미 열려 있어도 앱에서 먼저 닫을 필요가 없습니다. 다른 이벤트로(같은 이벤트 포함)
  `setLuckyEventAppId` 후 `showLuckyEvent` 를 호출하면 SDK 가 기존 화면을 닫고 새 화면을 띄웁니다
  (푸시·딥링크로 다른 혜택 화면에 진입하는 경우)
- 짧은 시간에 여러 번 호출하면 마지막 요청만 반영됩니다
- 광고를 보던 중 화면이 바뀌면, 새 화면에서 같은 종류의 광고 버튼을 눌렀을 때 보던 광고가 이어서 재생되고
  새 화면에서 보상이 지급됩니다. 일부 광고 네트워크는 화면이 가려질 때 광고를 스스로 종료하며, 이 경우에는 새 광고가 재생됩니다
- 앱에서 혜택 화면을 직접 닫지(Activity finish / dismiss) 마세요. SDK 내부 상태가 맞지 않게 됩니다
<br/>

#### C-1. 열림 여부 확인 (1.4.0 부터)
```dart
bool isShowing = await _revupFlutterPlugin.isLuckyEventShowing() ?? false;
```
- 혜택(복권) 화면이 열려 있으면 `true`. 화면 교체에는 필요 없고, 앱이 상태를 알아야 할 때 사용합니다
<br/>

#### D. 부가 옵션
```dart
// 이벤트 URL 뒤에 붙일 해시마크 (#page-1 등)
await _revupFlutterPlugin.setLuckyEventHashMark("page-1");

// 이벤트 URL 에 추가할 커스텀 쿼리 파라미터
await _revupFlutterPlugin.setLuckyEventExtraParam("key", "value");

// 이벤트 base URL 변경 (테스트 서버 연동 등, 협의 후 사용)
await _revupFlutterPlugin.setLuckyEventBaseUrl("https://...");

// [iOS 전용] 웹뷰에 safe area 적용
await _revupFlutterPlugin.setLuckyEventUseSafeAreaWebView(true);

// [iOS 전용] 웹뷰 edge swipe 제스처로 뒤로가기
await _revupFlutterPlugin.setLuckyEventEdgeGesture(true);
```
- iOS 전용 옵션은 Android 에서 호출해도 동작하지 않고 `false` 를 반환합니다
<br/>

#### E. Callback
```dart
RevupListener.setupLuckyEventListener(
    luckyEventWebViewNavigated: (url) {
        // 이벤트 웹뷰에서 발생한 scheme URL 수신
    },
    onLuckyEventOpened: () {
        // 혜택(복권) 화면이 열림 (1.4.0 부터)
    },
    onLuckyEventClosed: () {
        // 혜택(복권) 화면이 닫힘 (1.4.0 부터)
    },
);
```
- `luckyEventWebViewNavigated` — 이벤트 웹뷰에서 발생하는 Scheme URL 을 전달받아 매체가 직접 처리할 때 사용
- `onLuckyEventOpened` / `onLuckyEventClosed` — 혜택 화면의 열림·닫힘. 닫힘은 닫기 버튼, 뒤로 가기, 화면 교체 등
  닫힌 경로와 관계없이 화면 하나당 1회 호출됩니다
- 열린 상태에서 다시 `showLuckyEvent` 를 호출하면 순서는 항상 `onLuckyEventClosed`(이전 화면) → `onLuckyEventOpened`(새 화면) 입니다
<br/><br/><br/>

### 6. RewardedVideo
#### A. Load
```dart
Future<void> rewardedVideoLoad() async {
    var unitId = "";      // 관리자를 통해 발급
    bool result = await _revupFlutterPlugin.rewardedVideoLoad(unitId) ?? false;
}
```
- 해당 유닛에 속한 ad 네크워크들의 광고를 Load
- `onRewardedVideoAdLoaded` callback이 호출되면 Load가 완료
- `Load`가 실행되면 `onRewardedVideoAdLoaded` 와 `onRewardedVideoAdFailedToLoad` 중 하나의 callback은 항상 호출
- Rewarded Video Ad의 `Load`와 `Show`는 pair로 호출
- Load를 한 후 Show를 하고, 광고를 Show한 후에는 다시 Load를 하여 다음 번 Show를 준비
- Load & Show 후 다시 Load를 하려 할 때 Load 는 Show 이후 언제든 호출가능
  - 광고가 Show되는 동안 다음 광고를 Load를 할 수도 있지만 이는 사용하는 mediation ad network company의 종류에 따라 달라질 수 있으므로 항상 보장되는 동작은 아님
- Show의 callback 인 `onRewardedVideoAdClosed`에서 다시 Load를 하는 것을 권장 
  - Abusing 방지를 위해 Rewarded Video Ad를 연속으로 보여주는 것을 제한하여 한번 광고를 보고 나면 일정 시간이 지난 후에 다시 Show를 할 수 있도로록 Admin page에서 서비스 설정 가능
- Load 동작 수행 중에 Load를 여러 번 호출할 수 없음
- (**Optional**) Load의 시간이 필요해 ProgressBar 노출 추천
<br/>

#### B. IsLoaded
```dart
Future<void> rewardedVideoIsLoad() async {
    var unitId = "";      // 관리자를 통해 발급
    bool result = await _revupFlutterPlugin.rewardedVideoIsLoad(unitId) ?? false;
    if (result) {
        // show ad here
    } else {
        // do something else
    }
}
```
- 광고가 Load 되었는지 상태를 확인
<br/>

#### C. Show
```dart
Future<void> rewardedVideoShow() async {
    var unitId = "";      // 관리자를 통해 발급
    bool result = await _revupFlutterPlugin.rewardedVideoIsLoad(unitId) ?? false;
    if (result) {
        bool resultShow = await _revupFlutterPlugin.rewardedVideoShow() ?? false;
        if (resultShow) {
            // Success
        } else {
            // This Show request is duplicated
        }
    } else {
        // ad is not loaded
    }
}
```
- 마지막으로 Load된 광고를 사용자에게 보여줌
- Show 호출 후에는 다시 Load를 호출 할 수 있음
- Show method는 중복하여 호출 할 수 없음
- `Show`가 실행되면 (return값이 True일 경우) `onRewardedVideoAdOpened`와 `onRewardedVideoAdFailedToShow` 중 하나가 항상 호출되고, `onRewardedVideoAdOpened`가 호출되었다면 이후 `onRewardedVideoAdClosed`가 항상 호출
- Rewarded Video Ad의 `Load`와 `Show`는 pair로 호출
    - Load를 한 후 Show를 하고, 광고를 Show한 후에는 다시 Load를 하여 다음번 Show를 준비
<br/>

#### D. Callback Reward
```dart
RevupListener.setupRewardedVideoListener(
    onRewarded: (unitId, currencyUnit, amount) {
	// unitId - 해당 rewarded video ad의 unitId (rewardedVideoShow 시 입력한 값)
    	// currencyUnit - 보상 type
    	// amount - 보상의 양
    },
);
```
- [Initialize](#3-initialize)를 실행 해야 Callbacks 호출
- 보상이 주어져야 할 경우 `onRewarded`가 호출되며 그 parameter로 관련 정보가 전달
- 이 보상 정보를 바탕으로 게임 내에서 보상을 지급
- `onRewarded`는 보통 `onRewardedVideoAdOpened` 와 `onRewardedVideoAdClosed` 사이에 호출되는 경우가 많으나 광고 System의 상황에 따라 달라 질 수 있음
- `onRewarded`가 호출되지 않는 경우도 존재할 수 있음(Reward 설정을 Server-to-server로 하였다면, Video 시청 후에는 `OnRewarded`가 호출되지 않음)
- Reward 정보는 abusing 방지를 위해서 Server-to-server 방식으로 전달 받는 것을 권장
- Server-to-server 방식을 선택하더라도 보상이 전달 될 시에는 `onRewarded`가 호출
  - 이때는 Server를 통해 전달받은 정보를 기준으로 처리하고, `onRewarded`를 통해 전달받은 정보는 검증용으로 사용하거나 무시하도록 함
<br/>

#### D. Callback Others
```dart
RevupListener.setupRewardedVideoListener(
    onRewardedVideoAdLoaded: (unitId) {
    },
    onRewardedVideoAdFailedToLoad: (unitId, errorDescription, errorXB3TraceID) {
    },
    onRewardedVideoAdOpened: (unitId) {
    },
    onRewardedVideoAdClosed: (unitId) {
    },
    onRewardedVideoAdFailedToShow: (unitId, errorDescription, errorXB3TraceID) {
    }
);
```
- [Initialize](#3-initialize)를 실행 해야 Callbacks 호출
- `Load` 성공 시 `onRewardedVideoAdLoaded`, 실패 시 `onRewardedVideoAdFailedToLoad`가 호출
- `Show` 성공 시 `onRewardedVideoAdOpened`, `onRewardedVideoAdClosed`가 순차적으로 호출되고, 실패시 `onRewardedVideoAdFailedToShow`가 호출
- `onRewardedVideoAdFailedToLoad`, `onRewardedVideoAdFailedToShow`시 [RevupError 참고](./doc/error_info.md) 
<br/><br/><br/>

### 7. Interstitial
#### A. Load
```dart
Future<void> interstitialLoad() async {
    var unitId = "";      // 관리자를 통해 발급
    bool result = await _revupFlutterPlugin.interstitialLoad(unitId) ?? false;
}
```
- 해당 유닛에 속한 ad 네크워크들의 광고를 Load
- `onInterstitialAdLoaded` callback이 호출되면 Load가 완료
- Interstitial의 `Load`와 `Show`는 pair로 호출
- Load를 한 후 Show를 하고, 광고를 Show한 후에는 다시 Load를 하여 다음 번 Show를 준비
- 광고가 Show되는 동안 다음 광고를 load를 할 수도 있지만 이는 사용하는 mediation ad network company의 종류에 따라 달라질 수 있으므로 항상 보장되는 동작은 아님
- Load 동작 수행 중에 Load를 여러 번 호출할 수 없음
- (**Optional**) Load의 시간이 필요해 ProgressBar 노출 추천
<br/>

#### B. IsLoaded
```dart
Future<void> interstitialIsLoad() async {
    var unitId = "";      // 관리자를 통해 발급
    bool result = await _revupFlutterPlugin.interstitialIsLoad(unitId) ?? false;
    if (result) {
        // show ad here
    } else {
        // do something else
    }
}
```
- 광고가 Load 되었는지 상태를 확인
<br/>

#### C. Show
```dart
Future<void> interstitialShow() async {
    var unitId = "";      // 관리자를 통해 발급
    bool result = await _revupFlutterPlugin.interstitialIsLoad(unitId) ?? false;
    if (result) {
        bool resultShow = await _revupFlutterPlugin.interstitialShow() ?? false;
        if (interstitialAd.Show()) {
            // Success
        } else {
            // This Show request is duplicated
        }
    } else {
        // ad is not loaded
    }
}
```
- 마지막으로 Load된 광고를 사용자에게 보여줌
- Show 호출 후에는 다시 Load를 호출 할 수 있음
- Show method는 중복하여 호출 할 수 없음
- `Show`가 실행되면 (return값이 True일 경우) `onInterstitialAdLoaded`와 `onInterstitialAdFailedToLoad` 중 하나가 항상 호출되고, `onInterstitialAdOpened`가 호출되었다면 이후 `onInterstitialAdClosed`가 항상 호출
- Rewarded Video Ad의 `Load`와 `Show`는 pair로 호출
    - Load를 한 후 Show를 하고, 광고를 Show한 후에는 다시 Load를 하여 다음번 Show를 준비
<br/>

#### D. Callback
```dart
RevupListener.setupInterstitialListener(
    onInterstitialAdLoaded: (unitId) {
    },
    onInterstitialAdFailedToLoad: (unitId, errorDescription, errorXB3TraceID) {
    },
    onInterstitialAdOpened: (unitId) {
    },
    onInterstitialAdClosed: (unitId) {
    },
    onInterstitialAdFailedToShow: (unitId, errorDescription, errorXB3TraceID) {
    }
);
```
- [Initialize](#3-initialize)를 실행 해야 Callbacks 호출
- `Load` 성공 시 `onInterstitialAdLoaded`, 실패 시 `onInterstitialAdFailedToLoad`가 호출
- `Show` 성공 시 `onInterstitialAdOpened`, `onInterstitialAdClosed`가 순차적으로 호출되고, 실패 시 `onInterstitialAdFailedToShow`가 호출 
- `onInterstitialAdFailedToLoad`, `onInterstitialAdFailedToShow`시 [RevupError 참고](./doc/error_info.md) 
<br/><br/><br/>

### 8. RewardedInterstitial
#### A. PreLoadAll
```dart
Future<void> preLoadAllRewardedInterstitial() async {
    bool result = await _revupFlutterPlugin.preLoadAllRewardedInterstitial() ?? false;
}
```
- Initialize Call Back 후 1회 설정 권장
- 관리자가 설정된 활성화된 모든 유닛들을 Load 진행
<br/>

#### B. Unit 지정 PreLoad
```dart
Future<void> preLoadRewardedInterstitial() async {
    var unitIds = List<String>.empty(growable : true);
    unitIds.add(unitId1);
    unitIds.add(unitId2);
    bool result = await _revupFlutterPlugin.preLoadRewardedInterstitial(unitIds) ?? false;
}
```
- Initialize Call Back 후 1회 설정 권장
- 입력된 유닛들을 Load 진행
<br/>

#### C. Show
```dart
Future<void> showRewardedInterstitial(String unitId) async {
    var unitId = "";      // 관리자를 통해 발급
    bool result = await _revupFlutterPlugin.showRewardedInterstitial(unitId) ?? false;
}
```
- 해당 유닛이 Load되어 있으면 안내 팝업을 보여 준 뒤 해당 광고를 사용자에게 보여줌
- showRewardedInterstitial method는 중복하여 호출 할 수 없음
- `showRewardedInterstitial`가 실행되면 (return값이 True일 경우) `onRewardedInterstitialAdSkip`와 `onRewardedInterstitialAdOpened`와 `onRewardedInterstitialAdFailedToShow` 중 하나가 항상 호출되고, `onRewardedInterstitialAdOpened`가 호출되었다면 이후 `onRewardedInterstitialAdClosed`가 항상 호출
- `onRewardedInterstitialAdClosed`와 `onRewardedInterstitialAdFailedToShow`가 호출 되면 내부에서 해당 유닛을 자동 Load 시킴
<br/>

#### D. Callbacks Reward
```dart
RevupListener.setupRewardedInterstitialListener(
    onRewardedInterstitialRewarded: (unitId, currencyUnit, amount) {
	// unitId - 해당 rewarded video ad의 unitId (ShowRewardedInterstitial 시 입력한 값)
    	// currencyUnit - 보상 type
    	// amount - 보상의 양
    },
);
```
- [Initialize](#3-initialize)를 실행 해야 Callbacks 호출
- 보상이 주어져야 할 경우 `onRewardedInterstitialRewarded`가 호출되며 그 parameter로 관련 정보가 전달
- 이 보상 정보를 바탕으로 게임 내에서 보상을 지급
- `onRewardedInterstitialRewarded`는 보통 `onRewardedInterstitialAdOpened` 와 `onRewardedInterstitialAdClosed` 사이에 호출되는 경우가 많으나 광고 System의 상황에 따라 달라 질 수 있음
- `onRewardedInterstitialRewarded`가 호출되지 않는 경우도 존재할 수 있음(Reward 설정을 Server-to-server로 하였다면, Video 시청 후에는 `OnRewarded`가 호출되지 않음)
- Reward 정보는 abusing 방지를 위해서 Server-to-server 방식으로 전달 받는 것을 권장
- Server-to-server 방식을 선택하더라도 보상이 전달 될 시에는 `onRewardedInterstitialRewarded`가 호출
  - 이때는 Server를 통해 전달받은 정보를 기준으로 처리하고, `onRewardedInterstitialRewarded`를 통해 전달받은 정보는 검증용으로 사용하거나 무시하도록 함
<br/>

#### D. Callbacks Others
```dart
RevupListener.setupRewardedInterstitialListener(
    onRewardedInterstitialAdSkip: (unitId) {
    },
    onRewardedInterstitialAdOpened: (unitId) {
    },
    onRewardedInterstitialAdClosed: (unitId) {
    },
    onRewardedInterstitialAdFailedToShow: (unitId, errorDescription, errorXB3TraceID) {
    }
);
```
- [Initialize](#3-initialize)를 실행 해야 Callbacks 호출
- Show 성공 후 Skip 시 `onRewardedInterstitialAdSkip`가 호출
- Show 성공 후 영상 시청 시 `onRewardedInterstitialAdOpened`, `onRewardedInterstitialAdClosed`가 순차적으로 호출되고, 실패 시 `onRewardedInterstitialAdFailedToShow`가 호출 
- `onRewardedInterstitialAdFailedToShow`시 [RevupError 참고](./doc/error_info.md) 
<br/><br/><br/>

### 9. Etc
#### A. Revup SDK Version
```dart
Future<void> getSDKVersion() async {
    String result = await _revupFlutterPlugin.getSDKVersion() ?? "";
}
```
- Android와 iOS의 Core SDK Version 확인
<br/>

#### B. Revup Network Versions
```dart
Future<void> getNetworkVersions() async {
    String result = await _revupFlutterPlugin.getNetworkVersions() ?? "";
}
```
- Android와 iOS의 Third Party SDK Versions 확인
<br/>

#### C. Set Rewarded Check Param
```dart
Future<void> setRewardedCheckParam(String param) async {
    await _revupFlutterPlugin.setRewardedCheckParam(param);
}
```
- Rewarded callback 시 parameters을 추가
- 해당 정보는 Rewarded 지급 등에 있어 구분하는데 사용 할 수 있음
- 내부 설정 후 사용 가능 ( 담당자에게 요청 부탁 )
- param은 Base64 Encoded(UTF8)를 처리 후 1000자내로 설정
<br/>

#### D. Volume
```dart
Future<void> setVolumeOff() async {
    bool isOff = true;  // Ad Sound Off
    bool isOff = false; // Ad Sound On (Default)
    await _revupFlutterPlugin.setVolumeOff(isOff);
    if (isOff) {
      pushLog("Ad Sound Off");
    } else {
      pushLog("Ad Sound On");
    }
}
```
- `Admob`, `AppLovin`, `Mintegral`, `Verve` 만 적용 가능 
<br/><br/><br/>

## 웹사이트 필수 등록 (Android 전용)
- 관리자에게 전달받은 `app-ads.txt`를 웹사이트에 등록
> - [app-ads.txt 등록 방법 및 정보](https://github.com/tnkfactory/REVUP-ANDROID-SDK/blob/master/docs/app-ads.txt.md)
<br/><br/>

## Revup Server 연동하기
> - [연동하기](./doc/reward_callback_info.md)
<br/><br/>

## Privacy Manifest 정책 적용 (iOS 전용)
- 2024년 5월 1일부터 출시/업데이트 되는 앱에 대해 3rd Party Framework의 개인정보 추가
> - [참고](https://developer.apple.com/videos/play/wwdc2023/10060)
<br/><br/>

## Revup Error Information
> - [Error 정보](./doc/error_info.md)
<br/><br/>

## Revup Sample App
> - [Sample App 폴더 이동](./example)
<br/><br/>

## Releases
> - [Releases](./CHANGELOG.md)
<br/><br/>

## LICENSE
> - [LICENSE](./LICENSE)
