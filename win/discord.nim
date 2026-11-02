import std/[json, strformat]
import winim/lean

const ClientId = "1566613316766535700"
const ReplyTimeout = 5_000 # ms

# set on quit to wake the worker and cancel whatever it's waiting on
var stop*: HANDLE

# waits for a pipe read or write, giving up on timeout or quit. false if it failed
proc finish(pipe: HANDLE, overlapped: var OVERLAPPED, started: WINBOOL): bool =
  if started == 0 and GetLastError() != ERROR_IO_PENDING: return false

  var handles = [overlapped.hEvent, stop]
  if WaitForMultipleObjects(2, addr handles[0], FALSE, ReplyTimeout) != WAIT_OBJECT_0:
    CancelIo(pipe)

  # even if cancelled we wait here, as Windows can use our buffers until it's done
  var count: DWORD
  GetOverlappedResult(pipe, addr overlapped, addr count, TRUE) != 0

# sends one message to Discord and waits for the reply, which we don't need to read
# each message is the opcode (0 handshake, 1 command), the length, then the JSON
proc exchange*(pipe: HANDLE, opcode: int, json: string): bool =
  var header = [uint32(opcode), uint32(json.len)]
  var frame = newString(sizeof(header))

  copyMem(addr frame[0], addr header, sizeof(header))
  frame.add json

  var reply: array[65536, byte]
  var overlapped = OVERLAPPED(hEvent: CreateEvent(nil, TRUE, FALSE, nil))
  defer: CloseHandle(overlapped.hEvent)

  finish(pipe, overlapped, WriteFile(pipe, addr frame[0], frame.len.DWORD, nil, addr overlapped)) and
    finish(pipe, overlapped, ReadFile(pipe, addr reply, reply.len.DWORD, nil, addr overlapped))

# see what pipe we can connect to
proc connect*(): HANDLE =
  for i in 0 .. 9:
    result = CreateFile(+$(&"\\\\.\\pipe\\discord-ipc-{i}"),
      GENERIC_READ or GENERIC_WRITE, 0, nil, OPEN_EXISTING, FILE_FLAG_OVERLAPPED, 0)

    if result != INVALID_HANDLE_VALUE:
      discard exchange(result, 0, $(%*{"v": 1, "client_id": ClientId}))
      return
