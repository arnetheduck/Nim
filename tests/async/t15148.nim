import asyncdispatch, asyncfile, os
import std/compilesettings

# Per-test nimcache (private to this test/variant/target), so parallel
# runs don't collide on a fixed cwd file name. On wasip1 the baked host
# path is unreachable (wasmtime only preopens "."), so use a relative
# file in testament's per-test work dir instead.
const Filename =
  when defined(wasi):
    "t15148.txt"
  else:
    querySetting(nimcacheDir) & "/" & "t15148.txt"

proc saveEmpty() {.async.} =
  let
    text = ""
    file = openAsync(Filename, fmWrite)
  await file.write(text)
  file.close()

block:
  defer:
    if fileExists(Filename): removeFile(Filename)
  waitFor saveEmpty()
