discard """
  output: '''string 1
string 2
string 3
'''
"""
# bug #5532
import os, asyncfile, asyncdispatch
import std/compilesettings

# Per-test nimcache (private to this test/variant/target), so parallel
# runs don't collide on a fixed cwd file name. On wasip1 the baked host
# path is unreachable (wasmtime only preopens "."), so use a relative
# file in testament's per-test work dir instead.
const F =
  when defined(wasi):
    "tasyncfilewrite.txt"
  else:
    querySetting(nimcacheDir) & "/" & "tasyncfilewrite.txt"

block:
  if fileExists(F): removeFile(F)
  defer:
    if fileExists(F): removeFile(F)
  let f = openAsync(F, fmWrite)
  var futs = newSeq[Future[void]]()
  for i in 1..3:
    futs.add(f.write("string " & $i & "\n"))
  waitFor(all(futs))
  f.close()
  echo readFile(F)
