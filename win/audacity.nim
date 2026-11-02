import std/[os, strformat, unicode]
import winim/lean, winim/inc/winver

const MaxTitle = 114 # discord limit
const HideTitleVar = "AUDACITY_RPC_HIDE_TITLE"

# find pid
proc findProjectWindow(window: HWND, title: LPARAM): WINBOOL {.stdcall.} =
  var pid: DWORD
  GetWindowThreadProcessId(window, addr pid)
  if pid != GetCurrentProcessId() or IsWindowVisible(window) == 0 or GetWindow(window, GW_OWNER) != 0:
    return TRUE

  var text = newWString(512)
  # not GetWindowText, that waits on the main thread which could be joining us on quit
  if InternalGetWindowText(window, &text, 512) == 0: return TRUE
  text.nullTerminate
  cast[ptr string](title)[] = $text

# details status line
proc details*(): string =
  if existsEnv(HideTitleVar): return "Working on a project"

  var title: string
  EnumWindows(findProjectWindow, cast[LPARAM](addr title))

  if title in ["", "Audacity"]: return "Working on a project"
  "Working on " & (if title.runeLen > MaxTitle: title.runeSubStr(0, MaxTitle) & "..." else: title)

# audacity version or empty
proc exeVersion*(): string =
  let path = +$getAppFilename()
  var data = newSeq[byte](GetFileVersionInfoSize(path, nil))
  var info: ptr VS_FIXEDFILEINFO
  var size: UINT

  if data.len > 0 and GetFileVersionInfo(path, 0, data.len.DWORD, addr data[0]) != 0 and
      VerQueryValue(addr data[0], L"\\", cast[ptr LPVOID](addr info), addr size) != 0:
    result = &"{HIWORD(info.dwFileVersionMS)}.{LOWORD(info.dwFileVersionMS)}.{HIWORD(info.dwFileVersionLS)}"
