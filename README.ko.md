<!-- translated-from: 2a61ce67e40d7748 -->
<!-- LANGUAGES:START -->
[English](README.md) · [繁體中文](README.zh-TW.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md) · **한국어** · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md)
<!-- LANGUAGES:END -->

# KeynoteWebpage — Keynote 슬라이드에 실시간 웹 페이지 넣기

KeynoteWebpage는 Keynote 슬라이드에 실시간으로 클릭할 수 있는 웹 페이지를 넣어 주는 작은 macOS
메뉴 막대 앱입니다. 슬라이드에서 원하는 자리에 웹 주소를 적은 자리 표시자를 두기만 하면 됩니다.
슬라이드쇼가 재생되는 동안 KeynoteWebpage가 그 자리에 실제 페이지를 보여 주며, 슬라이드를
넘기면 사라집니다.

## 설치

**다운로드:** `Release/KeynoteWebpage.dmg`를 열고 KeynoteWebpage를 응용 프로그램 폴더로
드래그합니다.

**직접 빌드하기.** macOS 13 이상과 Xcode 또는 Command Line Tools(`xcode-select --install`)가
필요합니다:

```bash
git clone https://github.com/hungweitseng/KeynoteWebpagePlugin.git
cd KeynoteWebpagePlugin
./build.sh
open KeynoteWebpage.app
```

메뉴 막대에 KeynoteWebpage 아이콘(지구본이 있는 화면)이 나타납니다. Xcode에서 코드를 편집하려면
`Package.swift`를 여십시오.

**Keynote 제어 허용하기.** KeynoteWebpage가 처음으로 Keynote와 통신할 때, macOS가 KeynoteWebpage에
Keynote 제어를 허용할지 묻습니다. **확인**을 클릭하십시오. 놓쳤다면 시스템 설정 → 개인정보 보호 및
보안 → 자동화 → KeynoteWebpage → Keynote에서 켜십시오.

## 슬라이드에 웹 페이지 넣기

다음 중 하나를 사용하십시오:

- **메뉴:** KeynoteWebpage 메뉴에서 *현재 슬라이드에 웹 객체 삽입…*을 선택하고 주소를 입력합니다.
  `web: <주소>`라고 표시된 상자가 추가됩니다. 페이지가 나타날 위치와 크기에 맞게 이동하고 크기를
  조절하십시오.
- **도형 또는 텍스트 상자:** 텍스트가 `web:`로 시작하는 것을 만듭니다. 예:
  `web: https://www.ece.ucr.edu`. `https://`는 생략할 수 있습니다.
- **이미지:** 페이지의 스크린샷을 자리 표시자로 쓰면 KeynoteWebpage 없이도 슬라이드가 제대로
  보입니다. 이미지 설명에 `web: <주소>`를 넣으십시오(포맷 → 이미지 → 설명).
- **발표자 노트:** `web: <주소>` 한 줄을 쓰면 페이지가 **슬라이드 전체**를 채웁니다.

슬라이드 하나에 웹 페이지를 여러 개 넣을 수 있습니다.

### 투명한 배경

주소 뒤에 `transparent`를 붙이거나(예: `web: https://example.com transparent`), 삽입 대화상자에서
*투명한 배경*을 선택하십시오. 페이지 자체의 배경이 지워져 슬라이드가 비쳐 보입니다. 패널이나 도구
막대처럼 사이트가 직접 그리는 부분은 색이 유지되므로, 얼마나 비쳐 보이는지는 사이트에 따라
다릅니다.

메뉴에서 삽입한 투명한 상자는 페이지를 통해 보이지 않도록 보이지 않게(불투명도 0) 설정됩니다.
나중에 선택하려면 그 위치를 클릭하거나 슬라이드에서 ⌘A를 누르십시오. 다시 보이게 하려면 포맷 →
스타일에서 불투명도를 높이십시오.

## 발표하기

평소처럼 슬라이드쇼를 재생하십시오. 전체 화면이나 재생 → 윈도우에서 모두 됩니다. 태그가 있는
슬라이드에서는 자리 표시자 위치에 페이지가 나타납니다.

- **마우스:** 슬라이드에서 바로 링크를 클릭하고, 스크롤하고, 양식을 입력할 수 있습니다. Keynote는
  전체 화면 재생 중에 포인터를 숨기므로 KeynoteWebpage가 웹 페이지 위에 자체 포인터를 그립니다.
  모든 슬라이드에서 포인터를 보려면 Keynote → 설정 → 슬라이드쇼 → "마우스나 트랙패드를 사용할 때
  포인터 보기"를 켜십시오.
- **프레젠터 리모컨, Page Up, Page Down, Esc**는 페이지 안을 클릭한 뒤에도 항상 Keynote를
  제어합니다.
- **화살표 키와 스페이스 바**는 페이지 안을 클릭한 뒤에는 페이지를 스크롤합니다. 다음으로 넘어가려면
  리모컨이나 Page Down을 사용하십시오.
- **페이지는 계속 로드된 상태**로 유지되므로, 슬라이드로 돌아오면 떠날 때의 상태 그대로 보입니다.
  메뉴의 *페이지 새로 고침*으로 처음부터 다시 불러올 수 있습니다.
- **로그인 상태가 기억됩니다.** 한 번 로그인한 사이트는 계속 로그인된 상태로 남습니다.
- **여러 디스플레이:** KeynoteWebpage가 슬라이드쇼를 표시하는 화면을 알아냅니다. 잘못 선택했다면
  메뉴의 *슬라이드쇼 화면*에서 화면을 고르십시오.

## 언어

앱은 Mac의 언어를 따릅니다: English, 繁體中文, 简体中文, 日本語, 한국어, Español, Français, Deutsch.
Mac과 다른 언어로 실행하려면 시스템 설정 → 일반 → 언어 및 지역 → 응용 프로그램에서
KeynoteWebpage의 언어를 선택하십시오.

이 README와 앱의 텍스트는 자동으로 번역됩니다. `main`의 `README.md` 또는 `Localization/en.lproj`가
바뀌면 GitHub Action(`.github/workflows/translate.yml`)이 `scripts/translate.py`를 실행해 Claude API로
바뀐 부분만 업데이트하고 결과를 커밋합니다. `ANTHROPIC_API_KEY`라는 저장소 시크릿이 필요합니다.
직접 실행할 수도 있습니다:

```bash
ANTHROPIC_API_KEY=... python3 scripts/translate.py
```

언어를 추가하려면 `scripts/translate.py`의 `LANGS`에 추가하고 `--force`로 스크립트를 실행하십시오.
`build.sh`는 `Localization/`의 모든 폴더를 앱에 포함합니다. 앱 번역 문자열을 직접 고친 내용은 해당
영어 텍스트가 바뀔 때까지 유지됩니다.

## 문제 해결

- 메뉴의 첫 줄에 KeynoteWebpage가 파악한 상태(슬라이드쇼 재생 여부와 현재 슬라이드의 웹 페이지 수)가
  표시됩니다.
- *오버레이 테스트*는 화면 가운데에 예제 페이지를 5초 동안 보여 주어, KeynoteWebpage가 다른 앱 위에
  그릴 수 있는지 확인합니다.
- *로그 열기*는 `~/Library/Logs/KeynoteWebpage.log`를 엽니다. 슬라이드쇼, 찾은 자리 표시자,
  슬라이드쇼 윈도우, 각 페이지가 놓인 위치 등 각 단계가 기록되어 있습니다.

## 알려진 제한 사항

- **그룹** 안의 자리 표시자는 찾지 못합니다. 그룹을 해제하십시오.
- **회전**은 무시됩니다. 페이지는 항상 똑바로 선 직사각형입니다.
- 자리 표시자의 **빌드 애니메이션**은 무시됩니다. 슬라이드가 나타나면 페이지도 바로 나타납니다.
- 재생 → 윈도우에서 모드에서는 윈도우 제목 막대에 따라 페이지가 몇 포인트 어긋날 수 있습니다.
- 페이지는 슬라이드에서 자리 표시자보다 위에 있는 것을 가립니다.

## 작동 방식

`KeynoteBridge.swift`는 AppleScript로 1초에 약 세 번 Keynote에 슬라이드쇼가 재생 중인지, 어떤
슬라이드가 표시되고 있는지 묻습니다. 슬라이드가 바뀌면 슬라이드 크기와 `web:` 태그가 붙은 모든
도형, 텍스트 상자, 이미지, 발표자 노트를 읽습니다. `SlideLocator.swift`는 슬라이드쇼 윈도우를 찾아
Keynote와 같은 방식으로 슬라이드를 윈도우에 맞추고, 각 자리 표시자의 위치를 화면 좌표로 바꿉니다.
`WebPanel.swift`는 테두리 없는 WebKit 윈도우로, 포커스를 가져가지 않고 슬라이드쇼 위에 떠 있기 때문에
Keynote가 계속 리모컨에 반응합니다.
