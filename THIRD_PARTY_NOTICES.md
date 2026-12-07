# Third-party notices

## CapsHan 소스

`src/`, `scripts/`, 문서 등 이 저장소의 CapsHan 코드는 [MIT License](LICENSE)를 따릅니다.

## CapsHan.exe에 포함된 AutoHotkey 런타임

릴리즈의 `CapsHan.exe`는 `src/CapsHan.ahk`를 **AutoHotkey v2.0.33** 런타임(`AutoHotkey64.exe`)에 담아 컴파일한 파일입니다. 이 런타임에는 AutoHotkey의 라이선스가 적용됩니다.

- 라이선스: GNU General Public License v2 ([licenses/AutoHotkey-GPL-2.0.txt](licenses/AutoHotkey-GPL-2.0.txt))
- 저작권: AutoHotkey 기여자들 (Chris Mallett, Steve Gray 외)
- 대응 소스: <https://github.com/AutoHotkey/AutoHotkey/tree/v2.0.33>
- 사용한 바이너리: <https://github.com/AutoHotkey/AutoHotkey/releases/tag/v2.0.33> 의 `AutoHotkey_2.0.33.zip`
  (SHA-256 `6764462eef507850500c372453841512da503d9bfdabe0130f8fb6ddc8af6b49`)

exe에 들어간 스크립트의 소스는 이 저장소에 있고, [`scripts/build.ps1`](scripts/build.ps1)로 같은 런타임과 컴파일러를 써서 다시 빌드할 수 있습니다. 빌드 환경에 따라 결과 파일이 비트 단위로 똑같지는 않을 수 있습니다.

## 빌드 도구 (배포물에는 포함되지 않음)

- **Ahk2Exe 1.1.37.02a2**: 스크립트를 exe로 묶는 컴파일러. WTFPL. <https://github.com/AutoHotkey/Ahk2Exe>
  (SHA-256 `c29b8c3a5124850d79fc9e66e2ca79677c377d7f31631ad3022ba159c5d9e3be`)
