# test file read write in vm

import std/[os, strutils, compilesettings]

# Write the fixture into the per-test nimcache instead of next to the
# source: `currentSourcePath` is converted to the target OS separator
# when cross-compiling, so a static write to it creates a backslash-named
# file in the cwd on the host compiler and then fails `staticRead`.
# `querySetting(nimcacheDir)` is a host path at compile time (all the
# reads below are `static`/`const`), and the nimcache is private to
# this test, so parallel runs don't collide.
const filename = querySetting(nimcacheDir) & "/" & "tfile_rw.txt"

const mytext = "line1\nline2\nline3"
static:
  # `parentDir` at compile time uses the target OS separator; split
  # on '/' by hand (the nimcache dir may not exist yet).
  createDir(filename[0 ..< filename.rfind('/')])
  writeFile(filename, mytext)
const myfile_str = staticRead(filename)
const myfile_str2 = readFile(filename)
const myfile_str_seq = readLines(filename, 3)

static:
  doAssert myfile_str == mytext
  doAssert myfile_str2 == mytext
  doAssert myfile_str_seq[0] == "line1"
  doAssert myfile_str_seq[1] == "line2"
  doAssert myfile_str_seq.join("\n") == mytext


when not defined(wasi):
  # On wasip1 the baked host path is unreachable at runtime; the file
  # lives in the (gitignored, per-test) nimcache, so there is nothing
  # to clean up there.
  removeFile(filename)
