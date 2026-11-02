import std/[json, os, sequtils, strformat, times]
import winim/lean
import audacity, discord

# audacity events
const ModuleInitialize = 0
const ModuleTerminate = 1
const AppQuiting = 3

# bg worker
proc worker() {.thread.} =
  let start = int64(epochTime() * 1000)
  let audacityVersion = exeVersion()
  var pipe = INVALID_HANDLE_VALUE

  while true:
    try:
      if pipe == INVALID_HANDLE_VALUE: pipe = connect()
      if pipe != INVALID_HANDLE_VALUE:
        let plugins = toSeq(walkFiles(getAppDir() / "Plug-Ins" / "*")).len
        let activity = %*{
          "cmd": "SET_ACTIVITY",
          "nonce": $epochTime(),
          "args": {"pid": int(GetCurrentProcessId()), "activity": {
            "details": details(),
            "state": &"Plugins: {plugins}",
            "assets": {"large_image": "audacity", "large_text": "Audacity " & audacityVersion},
            "timestamps": {"start": start}}}}

        # restart pipe if success
        if not exchange(pipe, 1, $activity):
          CloseHandle(pipe)
          pipe = INVALID_HANDLE_VALUE
    except Exception:
      discard
    if WaitForSingleObject(stop, 15_000) == WAIT_OBJECT_0: break # discord ratelimit

  if pipe != INVALID_HANDLE_VALUE: CloseHandle(pipe)

var thread: Thread[void]
var version: wstring

# audacity version check
proc GetVersionString(): LPCWSTR {.exportc, dynlib, cdecl.} =
  version = +$exeVersion()
  &version

# audacity event caller
proc ModuleDispatch(kind: cint): cint {.exportc, dynlib, cdecl.} =
  case kind
  of ModuleInitialize:
    try:
      stop = CreateEvent(nil, TRUE, FALSE, nil)
      createThread(thread, worker)
    except Exception: discard
  of ModuleTerminate, AppQuiting:
    if running(thread):
      SetEvent(stop)
      joinThread(thread)
  else: discard
  1
