import memfiles, os
import std/[syncio, compilesettings]

# Per-test nimcache (private to this test/variant/target), so parallel
# runs don't collide on a fixed cwd file name. On wasip1 the baked host
# path is unreachable (wasmtime only preopens "."), so use a relative
# file in testament's per-test work dir instead.
const fn =
  when defined(wasi):
    "tmemfiles1.mmap"
  else:
    querySetting(nimcacheDir) & "/" & "tmemfiles1.mmap"

block:
  defer:
    if fileExists(fn): removeFile(fn)
  var mm: MemFile
  # Create a new file
  mm = memfiles.open(fn, mode = fmReadWrite, newFileSize = 20)
  mm.close()
  # mm.close()
