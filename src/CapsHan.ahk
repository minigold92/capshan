#Requires AutoHotkey v2.0
#SingleInstance Force
InstallKeybdHook
SetStoreCapsLockMode false   ; Send가 (낡은 상태로 판단해) CapsLock을 건드리지 않게
CoordMode "Caret", "Screen"

APP_NAME := "CapsHan"
APP_VERSION := "1.0.1"
;@Ahk2Exe-Let U_version = %A_PriorLine~U)^(.+"){1}(.+)".*$~$2%
;@Ahk2Exe-SetVersion %U_version%
;@Ahk2Exe-SetName CapsHan
;@Ahk2Exe-SetDescription CapsHan - CapsLock 한/영 전환
;@Ahk2Exe-SetCopyright Copyright (c) 2026 minigold92 - MIT License
;@Ahk2Exe-SetOrigFilename CapsHan.exe
APP_URL := "https://github.com/minigold92/capshan"

; ===== 중복 실행 방지 (스크립트/exe 어떤 조합이든 나중 실행이 기존 것을 대체) =====
MSG_TAKEOVER := DllCall("RegisterWindowMessage", "str", "CapsHan.Takeover", "uint")
DllCall("SendNotifyMessage", "ptr", 0xFFFF, "uint", MSG_TAKEOVER, "ptr", DllCall("GetCurrentProcessId", "uint"), "ptr", 0)
Sleep 200   ; 기존 인스턴스가 종료할 시간
OnMessage(MSG_TAKEOVER, TakeoverHandler)
TakeoverHandler(wParam, *) {
    if (wParam != DllCall("GetCurrentProcessId", "uint"))
        ExitApp
}

; ================= 설정 (%APPDATA%\CapsHan\CapsHan.ini) =================
CONFIG_DIR  := A_AppData "\" APP_NAME
CONFIG_FILE := CONFIG_DIR "\" APP_NAME ".ini"
HOLD_MS     := ReadIntSetting("HoldMs", 250, 100, 2000)    ; 다른 키 입력 없이 이만큼 누르면 CapsLock 토글
OSD_ENABLED := ReadIntSetting("OsdEnabled", 1, 0, 1)       ; 한/영 전환 시 캐럿 옆 표시
OSD_MS      := ReadIntSetting("OsdMs", 900, 100, 10000)    ; 표시 유지 시간
OSD_GUI := 0, OSD_TXT := 0, OSD_SHOWN := ""

ReadIntSetting(key, default, lo, hi) {
    global CONFIG_FILE
    v := Trim(IniRead(CONFIG_FILE, "Settings", key, default))
    return (IsInteger(v) && v >= lo && v <= hi) ? Integer(v) : default
}

EnsureConfigFile() {
    global CONFIG_DIR, CONFIG_FILE
    if FileExist(CONFIG_FILE)
        return
    DirCreate CONFIG_DIR
    FileAppend "
    (
; CapsHan 설정: 저장한 뒤 트레이 메뉴의 '다시 시작'을 누르면 적용됩니다.
[Settings]
; 다른 키 입력 없이 이 시간(ms) 이상 누르고 있으면 CapsLock 토글 (100~2000)
HoldMs=250
; 한/영 전환 시 텍스트 커서 옆에 한/A 표시 (1=켜기, 0=끄기)
OsdEnabled=1
; 표시 유지 시간(ms) (100~10000)
OsdMs=900
    )", CONFIG_FILE, "UTF-16"
}

; ============== 트레이 메뉴 ==============
STARTUP_LNK := A_Startup "\" APP_NAME ".lnk"
MENU_TITLE   := APP_NAME " v" APP_VERSION
MENU_SUSPEND := "일시 중지 (기본 키보드로)"
MENU_OSD     := "한/영 표시 (OSD)"
MENU_STARTUP := "시작 시 자동 실행"
tm := A_TrayMenu
tm.Delete()
tm.Add(MENU_TITLE, (*) => Run(APP_URL))
tm.Add()
tm.Add(MENU_SUSPEND, ToggleSuspend)
tm.Add(MENU_OSD, ToggleOsd)
tm.Add(MENU_STARTUP, ToggleStartup)
tm.Add("설정 파일 열기", OpenConfig)
tm.Add()
tm.Add("다시 시작", (*) => Reload())
tm.Add("종료", (*) => ExitApp())
tm.Default := MENU_SUSPEND   ; 트레이 아이콘 더블클릭 = 켜기/끄기
if OSD_ENABLED
    tm.Check(MENU_OSD)
if FileExist(STARTUP_LNK) {
    tm.Check(MENU_STARTUP)
    RefreshStartupShortcut()   ; 실행 파일을 옮겼으면 바로가기도 따라가게
}
UpdateTip()

UpdateTip() {
    global APP_NAME, HOLD_MS
    A_IconTip := A_IsSuspended
        ? APP_NAME " [일시 중지됨]"
        : APP_NAME ": CapsLock 짧게 = 한/영, 길게(" HOLD_MS "ms) = CapsLock"
}

ToggleSuspend(name, pos, menu) {
    Suspend -1
    if A_IsSuspended
        menu.Check(name)
    else
        menu.Uncheck(name)
    UpdateTip()
}

ToggleOsd(name, pos, menu) {
    global OSD_ENABLED, CONFIG_FILE
    OSD_ENABLED := !OSD_ENABLED
    EnsureConfigFile()
    IniWrite OSD_ENABLED ? 1 : 0, CONFIG_FILE, "Settings", "OsdEnabled"
    if OSD_ENABLED
        menu.Check(name)
    else {
        menu.Uncheck(name)
        HideOsd()
    }
}

OpenConfig(*) {
    global CONFIG_FILE
    EnsureConfigFile()
    Run 'notepad.exe "' CONFIG_FILE '"'
}

StartupTarget(&target, &args) {
    if A_IsCompiled
        target := A_ScriptFullPath, args := ""
    else
        target := A_AhkPath, args := '"' A_ScriptFullPath '"'
}

ToggleStartup(name, pos, menu) {
    global STARTUP_LNK
    if FileExist(STARTUP_LNK) {
        FileDelete STARTUP_LNK
        menu.Uncheck(name)
    } else {
        StartupTarget(&target, &args)
        FileCreateShortcut target, STARTUP_LNK, , args
        menu.Check(name)
    }
}

RefreshStartupShortcut() {
    global STARTUP_LNK
    StartupTarget(&target, &args)
    try FileGetShortcut STARTUP_LNK, &curTarget, , &curArgs
    catch
        curTarget := "", curArgs := ""
    if (curTarget != target || curArgs != args)
        FileCreateShortcut target, STARTUP_LNK, , args
}

; ============== 키 동작 ==============
; CapsLock: 누르는 순간 한/영 전환(+CapsLock 해제) → 떼기 전에 친 다음 글자부터 바로 반영
;           다른 키 입력 없이 HOLD_MS 이상 누르고 있으면 CapsLock 토글 (켤 때는 영문 모드로, 끌 때는 원래 모드로)
*CapsLock:: {
    global HOLD_MS, OSD_ENABLED
    ; CapsLock을 누른 채 다른 키를 치면(빠른 타이핑 롤오버) 길게 누름으로 보지 않음
    ; (아래 작업 중에 들어온 키도 놓치지 않도록 가장 먼저 시작)
    ih := InputHook("L0 I")
    ih.KeyOpt("{All}", "EV")
    ih.KeyOpt("{CapsLock}", "-E")
    ih.Start()

    capsWas := CapsOn()
    wasKo := OSD_ENABLED ? IsKoreanMode(30) : -1   ; 전환 전 상태 (OSD 즉시 표시용, 최대 30ms)
    if capsWas                            ; 맥처럼 한/영 전환 시 CapsLock 해제
        Send "{Blind}{CapsLock}"
    Send "{vk15}"
    if OSD_ENABLED {
        if (wasKo != -1)
            ShowOsd(wasKo ? "A" : "한")   ; 예측값으로 즉시 표시
        SetTimer ShowImeOsd, -150         ; 실제 상태로 보정
    }

    released := KeyWait("CapsLock", "T" (HOLD_MS / 1000.0))
    typed := !ih.InProgress
    ih.Stop()
    if released
        return
    if !typed {
        ; 길게 누름 → CapsLock 토글
        SetTimer ShowImeOsd, 0
        HideOsd()
        if capsWas {
            Send "{vk15}"                 ; CapsLock 끄기: 한/영 전환을 되돌려 원래 모드로
        } else {
            ; CapsLock 켜기: 한국어 IME는 한글 모드에서 CapsLock을 켜도 대문자가 입력되지 않으므로
            ; 맥처럼 영문 모드에서 켬 (한글이었다면 영문으로 바뀐 채 유지, 상태를 모르면 되돌림)
            if (IsKoreanMode() != 0)
                Send "{vk15}"
            Send "{Blind}{CapsLock}"
        }
    }
    KeyWait "CapsLock"                    ; 떼기 전까지 대기 (자동 반복으로 재발동 방지)
}

; 원래 한/영 키(오른쪽 Alt 등)도 동일하게: 키는 그대로 통과 + CapsLock 해제 + OSD 표시
~*vk15:: {
    global OSD_ENABLED
    if CapsOn()
        Send "{Blind}{CapsLock}"
    if OSD_ENABLED
        SetTimer ShowImeOsd, -150
}

; 실제 CapsLock 토글 상태. 백그라운드 스크립트 스레드의 GetKeyState는 낡은 값을 주므로
; (SetCapsLockState도 그 값으로 판단해 무시됨) 포그라운드 스레드 입력 상태에 잠깐 붙어서 읽음
CapsOn() {
    fg := DllCall("GetWindowThreadProcessId", "ptr", DllCall("GetForegroundWindow", "ptr"), "ptr", 0, "uint")
    me := DllCall("GetCurrentThreadId", "uint")
    att := fg && fg != me && DllCall("AttachThreadInput", "uint", me, "uint", fg, "int", true)
    on := DllCall("GetKeyState", "int", 0x14, "short") & 1
    if att
        DllCall("AttachThreadInput", "uint", me, "uint", fg, "int", false)
    return on
}

; 포커스된 컨트롤의 IME 한/영 상태 읽기: 1 = 한글, 0 = 영문, -1 = 알 수 없음
; (Win11: 최상위 창이 아닌 '포커스된 컨트롤'의 기본 IME 윈도우에 물어봐야 정확함)
IsKoreanMode(timeoutMs := 200) {
    try
        hwndA := WinGetID("A")
    catch
        return -1
    tid := DllCall("GetWindowThreadProcessId", "ptr", hwndA, "ptr", 0, "uint")
    gti := Buffer(72, 0)
    NumPut("uint", 72, gti)
    DllCall("GetGUIThreadInfo", "uint", tid, "ptr", gti)
    hwndF := NumGet(gti, 16, "ptr")       ; GUITHREADINFO.hwndFocus
    if !hwndF
        hwndF := hwndA
    ime := DllCall("imm32\ImmGetDefaultIMEWnd", "ptr", hwndF, "ptr")
    if !ime
        return -1
    ; WM_IME_CONTROL(0x283) + IMC_GETCONVERSIONMODE(0x001), 멈춘 앱에 막히지 않게 SMTO_ABORTIFHUNG
    if !DllCall("SendMessageTimeout", "ptr", ime, "uint", 0x283, "ptr", 0x001, "ptr", 0
            , "uint", 0x2, "uint", timeoutMs, "ptr*", &res := 0, "ptr")
        return -1
    return (res & 1) ? 1 : 0              ; IME_CMODE_NATIVE = 한글
}

; ============== OSD ==============
ShowImeOsd() {
    global OSD_SHOWN
    txt := IsKoreanMode() = 1 ? "한" : "A"
    if (txt != OSD_SHOWN)                 ; 예측이 맞았으면 다시 그리지 않음
        ShowOsd(txt)
}

; 맥처럼 텍스트 커서(캐럿) 옆에 작게 떴다 사라지는 표시
; 캐럿 위치를 알 수 없는 앱에서는 활성 창이 있는 모니터의 작업 영역 오른쪽 아래에 표시
ShowOsd(txt) {
    global OSD_MS, OSD_GUI, OSD_TXT, OSD_SHOWN
    if !OSD_GUI {
        OSD_GUI := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20")
        OSD_GUI.BackColor := "1E1E1E"
        OSD_GUI.SetFont("s12 bold cWhite", "Malgun Gothic")
        OSD_GUI.MarginX := 9, OSD_GUI.MarginY := 5
        OSD_TXT := OSD_GUI.Add("Text", "Center w26", "한")
    }
    OSD_TXT.Text := txt
    OSD_GUI.Show("NoActivate AutoSize Hide")
    OSD_GUI.GetPos(, , &w, &h)
    if CaretGetPos(&cx, &cy) {
        ; MONITOR_DEFAULTTONEAREST(2): 캐럿이 있는 모니터 기준으로 화면 밖 보정
        WorkArea(DllCall("MonitorFromPoint", "int64", (cy << 32) | (cx & 0xFFFFFFFF), "uint", 2, "ptr")
            , &left, &top, &right, &bottom)
        x := cx + 4
        y := cy + 26
        if (x + w > right)
            x := right - w - 4
        if (x < left)
            x := left + 4
        if (y + h > bottom)
            y := cy - h - 8
    } else {
        WorkArea(DllCall("MonitorFromWindow", "ptr", WinExist("A"), "uint", 2, "ptr")
            , &left, &top, &right, &bottom)
        x := right - w - 8
        y := bottom - h - 8
    }
    OSD_GUI.Show("NoActivate x" x " y" y)
    WinSetTransparent(235, OSD_GUI)
    OSD_SHOWN := txt
    SetTimer HideOsd, -OSD_MS
}

; 모니터 작업 영역(작업 표시줄 제외): MONITORINFO.rcWork
WorkArea(hMon, &left, &top, &right, &bottom) {
    mi := Buffer(40, 0)
    NumPut("uint", 40, mi)
    DllCall("GetMonitorInfo", "ptr", hMon, "ptr", mi)
    left := NumGet(mi, 20, "int"), top := NumGet(mi, 24, "int")
    right := NumGet(mi, 28, "int"), bottom := NumGet(mi, 32, "int")
}

HideOsd() {
    global OSD_GUI, OSD_SHOWN
    OSD_SHOWN := ""
    if OSD_GUI
        OSD_GUI.Hide()
}
