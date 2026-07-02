# 박스 수량 검수 앱 (Flutter, Android)

박스 안에 세로로 꽂혀 있는 제품(카드/보드 등)을 사진으로 찍으면
자동으로 개수를 세고 번호를 매겨 저장하는 앱입니다.

- 박스당 기준 수량: **12개**
- 12개면 **양품**, 부족하면 **수량부족** 표시
- 자동 인식이 틀렸을 경우 화면에서 직접 탭해서 보정 가능
  (빈 곳 탭 = 번호 추가, 번호 탭 = 삭제)
- 결과 이미지는 휴대폰 갤러리 + 앱 내부에 저장되고, "검수 기록" 화면에서
  과거 이력을 확인할 수 있습니다.

## 동작 원리 (자동 카운트)

`lib/services/image_counter.dart` 에서:
1. 사진 중앙의 가로 밴드(트레이가 지나가는 부분)를 흑백으로 분석해
   x축 방향 밝기 프로파일을 만듭니다.
2. 제품 상단면은 밝고 제품 사이 틈은 어두운 점을 이용해, 밝기 프로파일에서
   일정 간격 이상 떨어진 "봉우리(peak)"를 제품 개수로 셉니다.

촬영 각도, 조명, 제품 배치에 따라 100% 정확하지 않을 수 있어서
**"검토/보정" 화면에서 사람이 최종 확인 후 저장**하도록 설계했습니다.
현장에서 몇 번 써보면서 `image_counter.dart`의 파라미터
(`bandTop`, `bandBottom`, 최소 간격 등)를 실제 조명/촬영 환경에 맞게
조정하시는 것을 권장합니다.

## 실행 방법

이 폴더는 `lib/`와 `pubspec.yaml`만 포함한 소스 파일입니다.
실제 실행 가능한 프로젝트로 만들려면:

```bash
# 1. Flutter가 설치되어 있어야 합니다 (https://flutter.dev)
flutter --version

# 2. 새 프로젝트 뼈대 생성 (android/ios 등 플랫폼 폴더 자동 생성)
flutter create box_counter_app
cd box_counter_app

# 3. 이 zip 안의 lib/ 폴더와 pubspec.yaml 로 덮어쓰기
#    (기존 lib/main.dart, pubspec.yaml을 이 파일들로 교체)

# 4. 패키지 설치
flutter pub get

# 5. android/app/src/main/AndroidManifest.xml 에 권한 추가 (아래 참고)

# 6. 안드로이드 폰을 USB로 연결하고 개발자 모드 + USB 디버깅 켠 뒤
flutter devices
flutter run
```

## AndroidManifest.xml 에 추가할 권한

`android/app/src/main/AndroidManifest.xml` 의 `<manifest>` 태그 안,
`<application>` 태그 **밖**에 아래를 추가하세요:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"
    android:maxSdkVersion="28" />

<uses-feature android:name="android.hardware.camera" android:required="true" />
```

그리고 `<application>` 태그에 아래 속성이 없다면 추가해주세요 (카메라 사용 시 필요):

```xml
android:requestLegacyExternalStorage="true"
```

`android/app/build.gradle` (또는 `android/app/build.gradle.kts`) 에서
`minSdkVersion` 을 **21 이상**으로 설정해주세요 (`image_picker`, `gal` 요구사항).

## 폴더 구조

```
lib/
  main.dart                     앱 진입점
  screens/
    home_screen.dart            촬영/갤러리선택/기록 진입
    review_screen.dart          자동 인식 결과 확인 + 보정 + 저장
    history_screen.dart         지난 검수 기록 목록
  services/
    image_counter.dart          사진에서 제품 개수 자동 검출
    result_renderer.dart        최종 이미지에 번호/배너 그려서 저장용 JPG 생성
    storage_service.dart        결과 이미지 저장 + 기록(JSON) 관리
  models/
    inspection_result.dart      검수 결과 데이터 모델
  widgets/
    marker_overlay.dart         탭으로 번호 추가/삭제하는 오버레이
    result_badge.dart           양품/수량부족 배지 UI
```

## 기준 수량을 바꾸고 싶다면

`lib/screens/home_screen.dart` 의 `expectedCount` 값을 원하는 개수로 바꾸면 됩니다.
