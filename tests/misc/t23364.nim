discard """
  joinable: false
  output: "ok"
"""

# bug #23364: an empty or truncated `.sha1` footprint of a `{.compile.}`d file
# (left behind by an interrupted build) crashed the compiler

import std/[os, osproc, compilesettings]

when defined(nimPreviewSlimSystem):
  import std/assertions

const nim = getCurrentCompilerExe()
# Per-test nimcache subdir (private to this test/variant/target),
# so parallel runs don't collide in the shared buildDir.
when defined(wasi):
  const dir = "t23364_scratch"
else:
  const dir = querySetting(nimcacheDir) & "/" & "t23364"
let nimcache = dir / "nimcache"
removeDir(dir)
createDir(dir)
writeFile(dir / "foo.c", "int foo23364(void) { return 0; }\n")
writeFile(dir / "a.nim", "{.compile: \"foo.c\".}\n")

proc build() =
  let (outp, code) = execCmdEx(quoteShell(nim) & " c --hints:off --nimcache:" &
    quoteShell(nimcache) & " " & quoteShell(dir / "a.nim"))
  doAssert code == 0, outp

build()
var footprints = 0
for content in ["", "12AB"]:
  for f in walkFiles(nimcache / "*.sha1"):
    writeFile(f, content)
    inc footprints
  build()
doAssert footprints > 0
removeDir(dir)
echo "ok"
