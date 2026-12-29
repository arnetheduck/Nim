discard """
joinable: false
"""

import std/[osproc, strformat, os, compilesettings]

const
  nim = getCurrentCompilerExe()
  # Per-test nimcache (private to this test/variant/target), so
  # parallel runs don't collide in the shared buildDir. The same
  # --nimcache is passed to both compiles below, so m15955_main.nim
  # finds the library at querySetting(nimcacheDir) / <name>.
  scratchDir =
    when defined(wasi): "t15955_scratch"
    else: querySetting(nimcacheDir) & "/" & "t15955"
  buildLib = scratchDir / "libD20220923T19380"
  currentDir = splitFile(currentSourcePath).dir
  file = currentDir / "m15955.nim"
  main = currentDir / "m15955_main.nim"


proc runCmd(cmd: string) =
  let (msg, code) = execCmdEx(cmd)
  doAssert code == 0, msg


createDir(scratchDir)
block:
  defer:
    if fileExists(buildLib): removeFile(buildLib)
  runCmd fmt"{nim} c --nimcache:{scratchDir} -o:{buildLib} --nomain --nimMainPrefix:libA -f --app:staticlib {file}"
  runCmd fmt"{nim} c --nimcache:{scratchDir} -r {main}"
