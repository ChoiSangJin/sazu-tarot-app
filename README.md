# 별빛 타로

오늘의 운세 · 타로 · 별자리. Android ARM64 앱입니다. 오늘의 운세, 타로 한 장, 별자리 운세는 API 키 없이 볼 수 있습니다. 별자리는 한 번 고르면 기기에 저장되며 맞춤형 타로 기록은 타로 탭에서 열 수 있습니다. 카드를 모두 뒤집으면 기본 풀이가 바로 표시됩니다. **내 질문으로 더 자세히 보기**를 선택하면 질문과 카드 정보가 Gemini로 전송되고, 맞춤 풀이가 같은 화면에 추가됩니다. 설정은 기기 SharedPreferences에, 풀이 기록은 SQLite에 저장됩니다.

## 프로젝트 구조

```text
lib/
  main.dart
  app/theme.dart
  features/
    zodiac/      # 별자리 선택과 오프라인 별자리 운세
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

의존성과 폰트 및 아이콘 설정은 [pubspec.yaml](pubspec.yaml)에서 확인할 수 있습니다.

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


## 타로 카드 그림

오늘의 타로에 쓰이는 22장의 라이더–웨이트–스미스 그림은 앱에 포함합니다. 맞춤형 카드 그림은 공개 이미지 서버에서 불러와 기기 캐시에 저장합니다. 이미지를 불러오지 못해도 카드 이름과 방향, 풀이를 계속 볼 수 있습니다. 이미지 요청에는 Gemini API 키나 질문을 보내지 않습니다.

그림 Pamela Colman Smith, Rider & Company(1909). 스캔 복원 Steve P. 이미지 출처 [mixvlad/TarotCards](https://github.com/mixvlad/TarotCards/blob/840b84d012c6b74dc1634fa2d00d1b21f5b28093/SOURCES.md).


## 별자리·띠별 운세

운세 탭에서 별자리와 띠별 운세를 전환할 수 있습니다. 별자리와 띠는 각각 기기에 저장됩니다. 띠는 직접 선택하거나 출생연도로 찾을 수 있습니다. 간편 계산은 양력 1월 1일 기준이며, 출생연도는 계산에만 쓰이고 저장되지 않습니다. 오늘의 운세·별자리·띠별 운세 각각에 총운, 일·학업, 재물, 관계 풀이가 표시됩니다. GitHub Actions는 매일 한국 시간 23시 23분에 날짜별 한국어 풀이를 미리 만들어 공개 데이터 브랜치에 발행합니다. 앱은 날짜가 바뀔 때 공개 JSON을 한 번 조회하며, 연결이 없거나 해당 날짜 데이터가 없으면 기기에 있는 같은 규칙과 문구로 즉시 풀이를 표시합니다. 운세 조회에 Gemini 키나 생년월일을 보내지 않습니다.

- 별자리 SVG는 [Tabler Icons 3.34.1](https://github.com/tabler/tabler-icons/tree/v3.34.1) (MIT)입니다.
- 띠 SVG는 Twitter, Inc. 및 기여자의 [Twemoji 16.0.1](https://github.com/jdecked/twemoji/tree/v16.0.1) 그래픽입니다. [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)이며 SVG 원본을 사용했습니다.
