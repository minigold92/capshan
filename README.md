<div align="center">

# CapsHan

**맥북처럼, CapsLock 한 번으로 한/영 전환.**<br>
Windows에서 쓰는 가벼운 한/영 전환 도우미

[![Release](https://img.shields.io/github/v/release/minigold92/capshan?style=flat-square&label=release)](https://github.com/minigold92/capshan/releases/latest)
[![Build](https://img.shields.io/github/actions/workflow/status/minigold92/capshan/build.yml?branch=main&style=flat-square)](https://github.com/minigold92/capshan/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue?style=flat-square)](LICENSE)
![Windows 10/11](https://img.shields.io/badge/Windows-10%20%7C%2011-0078D4?style=flat-square)
![AutoHotkey v2](https://img.shields.io/badge/AutoHotkey-v2-334455?style=flat-square)

<img src="docs/hero.svg" alt="CapsLock을 짧게 누르면 한/영이 바뀌고 커서 옆에 A가 표시되며, 길게 누르면 원래 CapsLock이 켜진다" width="840">

</div>

맥에서 넘어오면 손이 먼저 CapsLock을 찾습니다. CapsHan은 그 습관을 Windows에 그대로 옮겨 줍니다. 짧게 누르면 한/영 전환, 길게 누르면 원래 CapsLock입니다. 설치할 것도 따로 없는 exe 하나라서 트레이에 조용히 머물러 있습니다.

## 특징

- **누르는 순간 전환**: 키를 뗄 때가 아니라 누를 때 바꿉니다. CapsLock을 누른 채로 다음 글자를 쳐도 새 언어로 입력되니, 빠르게 칠 때 첫 글자가 엉뚱한 언어로 나오지 않습니다.
- **길게 누르면 원래 CapsLock**: 다른 키 입력 없이 0.25초 넘게 누르면 대문자 고정을 켜거나 끕니다. 한/영 상태는 그대로 둡니다.
- **맥과 같은 CapsLock 해제**: 한/영을 바꾸면 켜져 있던 CapsLock이 자동으로 꺼집니다.
- **커서 옆 표시**: 바뀐 상태를 텍스트 커서 옆에 `한` / `A`로 잠깐 보여 줍니다. 모니터가 여러 대여도 커서가 있는 화면에 뜹니다.
- **원래 한/영 키도 그대로**: 오른쪽 Alt 같은 기존 한/영 키도 평소처럼 쓰면 되고, 누르면 같은 표시가 뜹니다.
- **가볍고 투명하게**: 1 MB 남짓한 exe 하나이고 네트워크를 쓰지 않습니다. 소스는 300줄 정도라 직접 읽어 볼 수 있습니다.

## 시작하기

1. [Releases](https://github.com/minigold92/capshan/releases/latest)에서 `CapsHan.exe`를 내려받아 원하는 폴더에 둡니다.
   예: `%LOCALAPPDATA%\Programs\CapsHan`
2. 실행하면 작업 표시줄 트레이에 아이콘이 생깁니다. 바로 CapsLock을 눌러 보세요.
3. 트레이 아이콘을 우클릭해 **시작 시 자동 실행**을 켜 두면 로그인할 때마다 함께 켜집니다.

> [!NOTE]
> 코드 서명이 없어서 처음 실행할 때 SmartScreen 경고가 뜰 수 있습니다(**추가 정보 → 실행**). AutoHotkey로 만든 exe를 일부 백신이 오탐하기도 합니다. 걱정되면 내려받은 파일을 아래처럼 `SHA256SUMS.txt`와 비교하거나, [소스로 실행](#소스로-실행)하세요.
>
> ```powershell
> (Get-FileHash .\CapsHan.exe -Algorithm SHA256).Hash.ToLower()
> ```

### 소스로 실행

[AutoHotkey v2](https://www.autohotkey.com/)를 설치한 뒤 `src/CapsHan.ahk`를 더블클릭하면 됩니다. 동작은 exe와 같습니다.

## 사용법

| 이렇게 하면 | 이렇게 됩니다 |
|---|---|
| CapsLock **짧게** | 한/영 전환. 켜져 있던 CapsLock은 꺼짐 |
| CapsLock을 누른 채 다음 글자 입력 | 짧게 누른 것으로 처리. 그 글자부터 새 언어로 입력 |
| CapsLock **길게** (0.25초 이상, 다른 키 없이) | 원래 CapsLock 켜기/끄기. 한/영은 그대로 |
| 기존 한/영 키 | 평소처럼 전환. CapsLock 해제와 표시는 똑같이 |
| 트레이 아이콘 더블클릭 | CapsHan 일시 중지/다시 켜기 |

### 트레이 메뉴

| 메뉴 | 동작 |
|---|---|
| CapsHan vX.Y.Z | 이 페이지 열기 |
| 일시 중지 (기본 키보드로) | CapsLock을 원래 동작으로 되돌림 |
| 한/영 표시 (OSD) | 커서 옆 `한` / `A` 표시 켜기/끄기 |
| 시작 시 자동 실행 | 시작프로그램 폴더에 바로가기를 만들거나 지움 |
| 설정 파일 열기 | 설정 파일을 메모장으로 열기 |
| 다시 시작 / 종료 | |

## 설정

설정 파일은 `%APPDATA%\CapsHan\CapsHan.ini`입니다. 트레이 메뉴의 **설정 파일 열기**로 열 수 있고, 저장한 뒤 **다시 시작**을 누르면 적용됩니다.

```ini
[Settings]
; 다른 키 입력 없이 이 시간(ms) 이상 누르고 있으면 CapsLock 토글 (100~2000)
HoldMs=250
; 한/영 전환 시 텍스트 커서 옆에 한/A 표시 (1=켜기, 0=끄기)
OsdEnabled=1
; 표시 유지 시간(ms) (100~10000)
OsdMs=900
```

> [!TIP]
> 주석은 위처럼 **따로 한 줄**에 적어 주세요. `HoldMs=250 ; 주석`처럼 값 뒤에 붙이면 그 줄은 잘못된 값으로 읽혀 기본값이 쓰입니다. 범위를 벗어난 값도 기본값으로 처리합니다.

## 개인정보

CapsHan은 CapsLock을 가로채기 위해 키보드 훅을 씁니다. 그래서 어떤 키를 읽는지 분명히 적어 둡니다.

- 읽는 것은 **CapsLock을 누르고 있는 동안 다른 키가 눌렸는지 여부**뿐입니다. 길게 누름과 빠른 타이핑을 구분하는 데만 씁니다.
- 키 입력을 저장하거나 기록하지 않고, 네트워크로 아무것도 보내지 않습니다. 트레이 메뉴에서 이 페이지를 열 때만 브라우저가 실행됩니다.
- 파일은 설정 파일(`%APPDATA%\CapsHan\CapsHan.ini`)과, 직접 켰을 때의 시작프로그램 바로가기만 씁니다.

## 지원 환경과 알려진 제한

- **Windows 10/11**과 **Microsoft 한국어 IME**(Windows 기본 한글 입력기)용입니다. Windows 11 25H2에서 테스트했습니다. 한/영 전환은 한/영 키(`VK_HANGUL`) 입력을 보내는 방식이라 다른 입력기에서는 다르게 동작할 수 있습니다.
- **관리자 권한으로 실행된 창**(작업 관리자, 관리자 터미널 등)에서는 동작하지 않습니다. Windows가 일반 권한 프로그램이 관리자 창에 키 입력을 보내지 못하게 막기 때문입니다(UIPI). CapsHan을 관리자 권한으로 실행하면 되지만, 그러면 CapsHan도 관리자 권한을 갖게 되니 필요할 때만 그렇게 하세요.
- 한글 모드에서 CapsLock을 켰을 때 무엇이 입력될지는 IME가 정합니다. 기본 한국어 IME에서는 대문자 대신 한글이 그대로 입력됩니다.
- 키보드를 직접 읽는 일부 게임이나 원격 데스크톱 창에서는 다르게 동작할 수 있습니다.
- `한` / `A` 표시는 앱이 텍스트 커서 위치를 알려줘야 커서 옆에 뜹니다. 알 수 없으면 그 모니터의 오른쪽 아래에 뜨고, 한/영 상태를 읽을 수 없는 창에서는 뜨지 않습니다.

## 제거

1. 트레이 메뉴에서 **시작 시 자동 실행**을 끄고 **종료**합니다.
2. `CapsHan.exe`를 지웁니다.
3. 설정까지 지우려면 `%APPDATA%\CapsHan` 폴더를 지웁니다.

레지스트리는 건드리지 않으므로 이것으로 끝입니다.

## 동작 원리

<details>
<summary>펼쳐 보기</summary>

- CapsLock을 누르는 순간 CapsLock 입력을 가로채고, 한/영 키를 대신 보냅니다.
- 누르고 있는 동안 다른 키가 눌리면 빠른 타이핑으로 보고 전환을 그대로 둡니다.
- 다른 키 입력 없이 `HoldMs` 넘게 누르고 있으면 방금 한 전환을 되돌리고 CapsLock을 토글합니다.
- CapsLock 상태는 포그라운드 창의 입력 상태를 기준으로 읽습니다. 백그라운드 프로그램이 읽는 키 상태는 오래된 값일 수 있어서입니다.
- 한/영 상태는 포커스된 컨트롤의 IME 창에 `WM_IME_CONTROL`로 물어 읽습니다. 응답하지 않는 앱 때문에 멈추지 않도록 시간 제한을 둡니다.

</details>

## 문제 제보

[Issues](https://github.com/minigold92/capshan/issues)에 다음 내용을 적어 주시면 원인을 찾기 쉽습니다.

- Windows 버전(`winver`), CapsHan 버전(트레이 메뉴 맨 위)
- 문제가 생긴 앱, 그리고 그때 한/영과 CapsLock 상태
- 재현 순서

스크린샷이나 로그를 올릴 때는 입력한 내용이나 개인정보가 담기지 않았는지 한 번 확인해 주세요.

## 개발

```powershell
powershell -ExecutionPolicy Bypass -File scripts\build.ps1
```

`dist\`에 `CapsHan.exe`, `SHA256SUMS.txt`, 라이선스 파일이 만들어집니다. 빌드 도구(AutoHotkey v2.0.33, Ahk2Exe)는 고정 버전을 `.tools\`에 내려받고, 공식 릴리즈의 SHA-256과 맞는지 매번 확인합니다.

릴리즈는 `src/CapsHan.ahk`의 `APP_VERSION`을 올리고, 같은 버전의 태그(`v1.2.3`)를 푸시하면 GitHub Actions가 빌드해 Releases에 올립니다. 태그와 `APP_VERSION`이 다르면 실패합니다.

## 라이선스

- CapsHan 소스: [MIT](LICENSE)
- 릴리즈의 `CapsHan.exe`에는 [AutoHotkey](https://www.autohotkey.com/) v2 런타임(GPL-2.0)이 들어 있습니다. 자세한 내용은 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)를 보세요.

CapsHan은 [AutoHotkey](https://www.autohotkey.com/) 덕분에 만들 수 있었습니다.

---

<details>
<summary><b>English</b></summary>

**CapsHan** brings the Mac habit of switching between Korean and English with Caps Lock to Windows.

- **Tap** Caps Lock to toggle Korean/English. The switch happens on key-down, so letters typed while Caps Lock is still held already use the new language.
- **Hold** Caps Lock (250 ms by default, no other key pressed) to toggle real Caps Lock. The input language stays as it was.
- Switching the input language turns Caps Lock off, as on a Mac.
- A small `한` / `A` indicator appears next to the text cursor. It can be turned off.

Download `CapsHan.exe` from [Releases](https://github.com/minigold92/capshan/releases/latest), or run `src/CapsHan.ahk` with [AutoHotkey v2](https://www.autohotkey.com/). Settings live in `%APPDATA%\CapsHan\CapsHan.ini`.

CapsHan targets the built-in Microsoft Korean IME on Windows 10/11. It uses a keyboard hook only to tell whether another key is pressed while Caps Lock is held. It does not record keystrokes or use the network. It cannot send keys to elevated (admin) windows unless it runs elevated itself.

The CapsHan source is MIT-licensed. The released exe bundles the AutoHotkey v2 runtime (GPL-2.0); see [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

</details>
