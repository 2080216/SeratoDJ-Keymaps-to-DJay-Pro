#Requires AutoHotkey v2.0
#SingleInstance Force
; ---------------------------------------------------------------------------
; SeratoDJ Keymaps to DJay Pro
; https://github.com/2080216/SeratoDJ-Keymaps-to-DJay-Pro
; Serato DJ Pro keyboard layout for djay Pro (Windows), US keyboard.
; Translates Serato's default shortcuts into djay Pro 6.0's shortcuts.
; Only active while djay Pro is the focused window.
;
; Ctrl+Alt+K  : turn the translation on/off (tray icon shows state)
; Ctrl+F      : jumps to djay search and pauses translation so you can type;
;               Enter, Esc or Tab turns it back on.
;
; "AltGr" in djay's list = Ctrl+Alt on Windows (sent as LCtrl+RAlt here).
; ---------------------------------------------------------------------------

global Enabled := true
global Typing  := false
A_IconTip := "SeratoDJ Keymaps: ON"

; ---- Start djay with this script, and quit when djay closes ---------------
DjayAppId := "shell:AppsFolder\59BEBC1A.djay_e3tqh12mt5rj6!App"
if !ProcessExist("djayApp.exe")
    Run DjayAppId
if !ProcessWait("djayApp.exe", 60)
    ExitApp                     ; djay didn't start within a minute
SetTimer QuitWithDjay, 3000
QuitWithDjay() {
    if !ProcessExist("djayApp.exe")
        ExitApp
}

DjayActive(*) => Enabled && !Typing && WinActive("ahk_exe djayApp.exe")

; Send a djay "AltGr" chord, e.g. AltGr("3") or AltGr("5", "+") for Shift+AltGr+5
AltGr(key, extra := "") {
    Send extra "{LCtrl down}{RAlt down}{" key "}{RAlt up}{LCtrl up}"
}

; Hold-style keys (pitch bend): press chord on key down, release on key up
HoldDown(key) {
    Send "{LCtrl down}{RAlt down}{" key " down}"
}
HoldUp(key) {
    Send "{" key " up}{RAlt up}{LCtrl up}"
}

; ---- toggles --------------------------------------------------------------
^!k:: {
    global Enabled := !Enabled
    A_IconTip := "SeratoDJ Keymaps: " (Enabled ? "ON" : "OFF")
    ToolTip "Serato keys for djay: " (Enabled ? "ON" : "OFF")
    SetTimer () => ToolTip(), -1500
}

#HotIf WinActive("ahk_exe djayApp.exe")
~^f:: {
    global Typing := true
    ToolTip "Typing in search (Serato keys paused)"
    SetTimer () => ToolTip(), -1500
}
#HotIf WinActive("ahk_exe djayApp.exe") && Typing
~Enter::
~Esc::
~Tab:: {
    global Typing := false
}

#HotIf DjayActive()

; ---- Playback --------------------------------------------------------------
$w::Send "{1}"                ; Play/Pause         deck 1
$s::Send "{0}"                ; Play/Pause         deck 2
$q::AltGr("1")                ; Reverse            deck 1
$a::AltGr("0")                ; Reverse            deck 2
$i::Send "{q}"                ; Temp cue -> jump to start point deck 1
$k::Send "{p}"                ; Temp cue -> jump to start point deck 2
$!e::Send "{3}"               ; Rewind  -> skip backward deck 1
$!r::Send "{4}"               ; FF      -> skip forward  deck 1
$!d::Send "{7}"               ; Rewind  -> skip backward deck 2
$!f::Send "{8}"               ; FF      -> skip forward  deck 2
$F5::AltGr("5", "+")          ; Keylock deck 1
$F10::AltGr("6", "+")         ; Keylock deck 2

; Pitch bend (hold): T/Y deck 1, G/H deck 2
$t::HoldDown("3")
$t up::HoldUp("3")
$y::HoldDown("4")
$y up::HoldUp("4")
$g::HoldDown("7")
$g up::HoldUp("7")
$h::HoldDown("8")
$h up::HoldUp("8")

; ---- Hot cues (djay has 4 per deck) ----------------------------------------
; The key is held down in djay for as long as you hold it, like holding the
; on-screen cue button: on a paused deck the track plays from the cue while
; held and returns to the cue when you let go. Windows' key auto-repeat is
; filtered out so a held key doesn't re-trigger the cue over and over.
global CueHeld := Map()
CueDown(djayKey) {
    if CueHeld.Has(djayKey) && CueHeld[djayKey]
        return
    CueHeld[djayKey] := true
    Send "{" djayKey " down}"
}
CueUp(djayKey) {
    CueHeld[djayKey] := false
    Send "{" djayKey " up}"
}
$1::CueDown("w")
$1 up::CueUp("w")
$2::CueDown("e")
$2 up::CueUp("e")
$3::CueDown("r")
$3 up::CueUp("r")
$4::CueDown("t")
$4 up::CueUp("t")
$6::CueDown("o")
$6 up::CueUp("o")
$7::CueDown("i")
$7 up::CueUp("i")
$8::CueDown("u")
$8 up::CueUp("u")
$9::CueDown("y")
$9 up::CueUp("y")
$^1::Send "!w"                ; set cue 1 deck 1
$^2::Send "!e"
$^3::Send "!r"
$^4::Send "!t"
$^6::Send "!o"                ; set cue 1 deck 2
$^7::Send "!i"
$^8::Send "!u"
$^9::Send "!y"

; ---- Loading ---------------------------------------------------------------
$+Left::Send "^{Left}"        ; load selected track to deck 1
$+Right::Send "^{Right}"      ; load selected track to deck 2
$^+Left::Send "^+d"           ; instant double -> duplicate song deck 1
$^+Right::Send "^+j"          ; instant double -> duplicate song deck 2

; ---- Loops -----------------------------------------------------------------
$[::Send "{a}"                ; loop on/off -> autoloop deck 1
$'::Send "{l}"                ; loop on/off -> autoloop deck 2
$![::AltGr("a")               ; reloop/exit deck 1
$!'::AltGr("l")               ; reloop/exit deck 2
$o::Send "{s}"                ; loop in  deck 1
$p::Send "{d}"                ; loop out deck 1
$l::Send "{j}"                ; loop in  deck 2
$SC027::Send "{k}"            ; ";" loop out deck 2
$!1::
$!2::
$!3::
$!4::
$!5::Send "{a}"               ; autoloop (djay uses its current loop length)
$!6::
$!7::
$!8::
$!9::
$!0::Send "{l}"

; ---- Sample player (djay: 6 slots) ---------------------------------------
$z::Send "{x}"
$x::Send "{c}"
$c::Send "{v}"
$v::Send "{b}"
$b::Send "{n}"
$n::Send "{m}"

; ---- Serato keys with no djay equivalent: swallowed so they don't trigger
;      a different djay action (hot cue 5, censor, extra sample slots, zoom)
$5::return
$0::return
$u::return
$j::return
$m::return
$,::return
$-::return                    ; Serato zoom out (djay: volume down)
$=::return                    ; Serato zoom in  (djay: volume up)

#HotIf
