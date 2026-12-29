discard """
  output: '''ÄhmÖÜ
abasdfdsmÄhmaИ
Иnastystring
A你好
ИnastystringA你好
ÖÜhmabasdfdsmÄhmaИOK'''
  disabled: "posix"
  joinable: "false"
"""

import winlean

echo "ÄhmÖÜ"
echo "abasdfdsmÄhmaИ"
echo "Иnastystring"
echo "A你好"

write stdout, "Иnastystring"
writeLine stdout, "A你好"
stdout.flushFile()

let handle = getOsFileHandle(stdout)
var a = "ÖÜhmabasdfdsmÄhmaИ"
var ac = 0'i32
discard writeFile(handle, addr a[0], int32(len(a)), addr ac, nil)
stdout.flushFile()

import os
import std/compilesettings

let str = "some nulls: \0\0\0 (three of them)"

# Per-test nimcache (private to this test/variant/target), so parallel
# runs don't collide on a fixed temp file name. On wasip1 the baked
# host path is unreachable (wasmtime only preopens "."), so use a
# relative file in testament's per-test work dir instead.
block:
  let fpath =
    when defined(wasi):
      "techo_unicode_file_with_nulls.bin"
    else:
      querySetting(nimcacheDir) & "/" & "techo_unicode_file_with_nulls.bin"

  defer:
    if fileExists(fpath): removeFile(fpath)

  writeFile(fpath, str)

  doAssert(getFileSize(fpath) == 31)
  doAssert(readFile(fpath) == str)

echo "OK"
