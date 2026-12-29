discard """
output: '''
13
hello humans!
13
'''
"""
import asyncfile, asyncdispatch, os
import std/compilesettings

# Per-test nimcache (private to this test/variant/target), so parallel
# runs don't collide on a fixed temp file name. On wasip1 the baked
# host path is unreachable (wasmtime only preopens "."), so use a
# relative file in testament's per-test work dir instead.
const fn =
  when defined(wasi):
    "tasyncfile_foobar.txt"
  else:
    querySetting(nimcacheDir) & "/" & "tasyncfile_foobar.txt"

proc main() {.async.} =
  defer:
    if fileExists(fn): removeFile(fn)
  if fileExists(fn): removeFile(fn)

  # Simple write/read test.
  block:
    var file = openAsync(fn, fmReadWrite)
    await file.write("testing")
    file.setFilePos(0)
    await file.write("foo")
    file.setFileSize(4)
    file.setFilePos(0)
    let data = await file.readAll()
    doAssert data == "foot"
    file.close()

  # Append test
  block:
    var file = openAsync(fn, fmAppend)
    await file.write("\ntest2")
    let errorTest = file.readAll()
    yield errorTest
    doAssert errorTest.failed
    file.close()
    file = openAsync(fn, fmRead)
    let data = await file.readAll()

    doAssert data == "foot\ntest2"
    file.close()

  # Issue #5531
  block:
    if fileExists(fn): removeFile(fn)
    var file = openAsync(fn, fmWrite)
    await file.write("test2")
    file.close()
    file = openAsync(fn, fmWrite)
    await file.write("t3")
    file.close()
    file = openAsync(fn, fmRead)
    let data = await file.readAll()
    doAssert data == "t3"
    file.close()

  # Issue #7347
  block:
    var file = openAsync( parentDir(currentSourcePath) / "hello.txt")
    echo file.getFileSize()
    echo await file.readAll()
    echo file.getFilePos()

waitFor main()
