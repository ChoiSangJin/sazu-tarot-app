# 사주 타로

Flutter로 만든 Android ARM64 타로 앱입니다. 오늘의 타로는 API 키 없이 하루 한 장의 카드와 운세를 보여 줍니다. 질문과 카드 정보는 풀이를 요청할 때 Gemini에 전송됩니다. 설정은 기기 SharedPreferences에, 풀이 기록은 SQLite에 저장됩니다.

## 프로젝트 구조

```text
lib/
  main.dart
  app/theme.dart
  features/
    daily/       # 키 없이 보는 오늘의 타로·운세
    tarot/       # 카드 덱, Gemini REST, 질문·뽑기·풀이 화면
    history/     # SQLite 기록, 목록과 삭제
    settings/    # Gemini 키와 모델
assets/
  data/tarot_cards.json
  fonts/         # Pretendard 4종 및 SIL Open Font License
  icon/          # SVG 원본과 아이콘 생성 입력 PNG
android/         # Android 앱 및 릴리즈 서명 설정
test/            # 덱 및 Gemini 서비스 검증
```

사주와 오늘의 운세는 `lib/features/`에 각 기능을 추가하고 `lib/main.dart`의 탐색 메뉴에 연결할 수 있습니다. 의존성과 폰트 및 아이콘 설정은 [pubspec.yaml](pubspec.yaml)에서 확인할 수 있습니다.

## 개발 실행

Flutter 3.38.5, JDK 17, Android SDK가 필요합니다.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

앱 설정에서 **Gemini API 키 발급**을 누르면 브라우저에 Google AI Studio 키 관리 페이지가 열립니다. 발급한 키를 앱에 붙여 넣고 **설정 저장**을 누르세요. 기본 모델은 `gemini-4-hydrogen`입니다. 키에서 해당 모델을 사용할 수 없으면 **내 키로 사용 가능한 모델 찾기**를 누르거나 **직접 입력**을 선택해 모델 ID를 저장하세요. 목록은 Gemini API가 현재 키에 대해 반환한 생성 모델을 표시합니다.

## 서명된 ARM64 APK

로컬 릴리즈는 keystore를 준비하고 `android/key.properties`를 작성합니다. `storeFile`의 상대 경로는 `android/app`을 기준으로 합니다. 아래 항목에는 실제 로컬 값이 필요합니다.

```properties
storeFile=release-keystore.jks
storePassword=...
keyAlias=...
keyPassword=...
```

```sh
flutter build apk --release --target-platform android-arm64
```

출력은 `build/app/outputs/flutter-apk/app-release.apk`입니다.

GitHub Actions는 `main` 푸시 또는 수동 실행으로 서명된 APK를 빌드합니다. GitHub Repository secrets의 `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`를 사용합니다. 검증을 통과한 APK와 SHA-256 파일은 해당 커밋의 GitHub Release에 첨부되며 Actions 아티팩트에도 14일간 보관됩니다.

## 폰트와 아이콘

Pretendard 1.3.9 TTF 네 파일을 `assets/fonts/`에 포함했습니다. `pubspec.yaml`의 400, 500, 600, 700 매핑과 앱 테마가 이 파일을 사용합니다.

아이콘 원본은 `assets/icon/app_icon.svg`입니다. 변경 시 512px PNG 두 장을 다시 준비합니다. `app_icon.png`는 전체 SVG, `app_icon_foreground.png`는 배경 사각형을 제거한 투명 PNG입니다. 아래 명령으로 Android 일반 및 Adaptive Icon 리소스를 재생성합니다.

```sh
flutter pub get
dart run flutter_launcher_icons
```
