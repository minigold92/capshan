# CapsHan

맥북처럼 **CapsLock으로 한/영을 전환**하는 Windows용 작은 상주 프로그램입니다.

- **짧게 누르기**: 한/영 전환. 키를 **누르는 순간** 바뀌므로 CapsLock을 떼기 전에 친 다음 글자부터 바로 새 언어로 입력됩니다.
- **길게 누르기**(기본 0.25초, 그동안 다른 키 입력 없음): 원래 CapsLock(대문자 고정) 켜기/끄기. 켤 때는 맥처럼 영문 모드로 바뀌어 대문자가 입력됩니다. Windows 한국어 IME는 한글 모드에서 CapsLock을 켜도 대문자를 입력하지 않기 때문입니다.
- 한/영을 바꾸면 켜져 있던 CapsLock은 자동으로 꺼집니다(맥과 같음).
- 바뀐 상태를 텍스트 커서 옆에 `한` / `A`로 잠깐 표시합니다. 끌 수 있습니다.
- 원래 한/영 키(오른쪽 Alt 등)는 그대로 동작하고, 누르면 같은 표시가 뜹니다.

## 설치

1. [Releases](https://github.com/minigold92/capshan/releases)에서 `CapsHan.exe`를 내려받아 원하는 폴더에 둡니다.
2. 실행하면 작업 표시줄 트레이에 아이콘이 생깁니다.
3. 트레이 아이콘을 우클릭하고 **시작 시 자동 실행**을 켭니다.

> 코드 서명이 없는 exe라 처음 실행할 때 SmartScreen 경고가 뜰 수 있습니다(**추가 정보 → 실행**). AutoHotkey로 컴파일한 exe는 일부 백신이 오탐하기도 합니다. 이게 걱정되면 아래처럼 소스로 실행하세요.

### 소스로 실행

1. [AutoHotkey v2](https://www.autohotkey.com/)를 설치합니다.
2. `src/CapsHan.ahk`를 더블클릭합니다.

## 트레이 메뉴

| 메뉴 | 동작 |
|---|---|
| CapsHan vX.Y.Z | 이 페이지 열기 |
| 일시 중지 (기본 키보드로) | CapsLock을 원래 동작으로 되돌림. 트레이 아이콘 더블클릭으로도 켜고 끔 |
| 한/영 표시 (OSD) | 커서 옆 `한` / `A` 표시 켜기/끄기 |
| 시작 시 자동 실행 | 로그인할 때 자동 실행(시작프로그램 폴더에 바로가기 생성) |
| 설정 파일 열기 | 설정 파일을 메모장으로 열기 |
| 다시 시작 / 종료 | |

## 설정

`%APPDATA%\CapsHan\CapsHan.ini` (트레이 메뉴 **설정 파일 열기**). 저장한 뒤 **다시 시작**을 누르면 적용됩니다.

```ini
[Settings]
HoldMs=250      ; 이 시간(ms) 이상 누르고 있으면 CapsLock 토글 (100~2000)
OsdEnabled=1    ; 한/A 표시 (1=켜기, 0=끄기)
OsdMs=900       ; 표시 유지 시간(ms) (100~10000)
```

범위를 벗어나거나 잘못된 값은 기본값으로 처리합니다.

## 알려진 제한

- **Microsoft 한국어 IME**(Windows 기본 한글 입력기)를 기준으로 만들었습니다. 한/영 전환은 한/영 키(`VK_HANGUL`) 입력을 보내는 방식이라 다른 입력기에서는 다르게 동작할 수 있습니다.
- **관리자 권한으로 실행된 창**(작업 관리자, 관리자 터미널 등)에서는 동작하지 않습니다. Windows가 일반 권한 프로그램의 키 입력을 막기 때문입니다(UIPI). 이런 창에서도 쓰려면 CapsHan을 관리자 권한으로 실행하세요.
- 키보드를 직접 읽는 일부 게임이나 원격 데스크톱 창에서는 다르게 동작할 수 있습니다.
- 표시가 뜨는 위치는 앱이 텍스트 커서 위치를 알려주는지에 따라 달라집니다. 알 수 없으면 해당 모니터의 오른쪽 아래에 뜹니다.

## 동작 방식

- CapsLock을 누르는 순간 CapsLock 입력을 가로채고 한/영 키를 대신 보냅니다.
- 다른 키 입력 없이 `HoldMs` 넘게 누르고 있으면 CapsLock을 토글합니다. 켤 때는 영문 모드로 두고(한글이었다면 영문 유지), 끌 때는 방금 한 전환을 되돌려 원래 모드로 돌아갑니다.
- 누르고 있는 동안 다른 키를 치면(빠른 타이핑) 짧게 누른 것으로 봅니다.
- 한/영 상태는 포커스된 컨트롤의 IME 창에 `WM_IME_CONTROL`로 물어서 읽습니다.

## 빌드

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build.ps1
```

`dist\CapsHan.exe`와 `dist\SHA256SUMS.txt`가 만들어집니다. 빌드 도구(AutoHotkey v2, Ahk2Exe)는 고정 버전을 `.tools\`에 자동으로 내려받습니다.

## 릴리즈

1. `src/CapsHan.ahk`의 `APP_VERSION`을 올립니다.
2. 같은 버전으로 태그를 푸시합니다: `git tag v1.2.3 && git push origin v1.2.3`
3. GitHub Actions가 exe를 빌드해 Releases에 올립니다. 태그와 `APP_VERSION`이 다르면 실패합니다.

## License

[MIT](LICENSE)

---

## English

**CapsHan** makes CapsLock switch between Korean and English on Windows, like on a Mac.

- **Tap** CapsLock: toggle Korean/English. The switch happens on key-down, so fast typing right after the tap goes into the new language.
- **Hold** CapsLock (default 250 ms, with no other key pressed): toggle real Caps Lock. Turning it on switches to English so capitals are typed, as on a Mac (the Windows Korean IME does not type capitals in Hangul mode).
- Switching the input language turns Caps Lock off.
- A small `한` / `A` indicator appears next to the text cursor. It can be turned off.

Download `CapsHan.exe` from [Releases](https://github.com/minigold92/capshan/releases), or run `src/CapsHan.ahk` with [AutoHotkey v2](https://www.autohotkey.com/). Settings live in `%APPDATA%\CapsHan\CapsHan.ini`. CapsHan targets the built-in Microsoft Korean IME. It cannot send keys to elevated (admin) windows unless it runs elevated itself.
