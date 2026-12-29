import std/[strformat,os,osproc,assertions,compilesettings]
import stdtest/unittest_light

proc main(opt: string, expected: string) =
  const nim = getCurrentCompilerExe()
  const file = currentSourcePath().parentDir / "mstackframes.nim"
  # Per-test nimcache (private to this test/variant/target), so parallel
  # runs don't collide on a source-dir executable / shared default cache.
  const scratchDir =
    when defined(wasi): "tstackframes_scratch"
    else: querySetting(nimcacheDir) & "/" & "tstackframes"
  createDir(scratchDir)
  let exe = scratchDir / "mstackframes".addFileExt(ExeExt)
  let cmd = fmt"{nim} c -r --nimcache:{scratchDir} -o:{exe} --excessiveStackTrace:off --stacktraceMsgs:{opt} --hints:off {file}"
  let (output, exitCode) = execCmdEx(cmd)
  assertEquals output, expected
  doAssert exitCode == 0

main("on"): """
mstackframes.nim(38)     mstackframes
mstackframes.nim(29)     main
  z: 0
  z: 1
mstackframes.nim(20)     main2 ("main2", 5, 1)
mstackframes.nim(20)     main2 ("main2", 4, 2)
mstackframes.nim(20)     main2 ("main2", 3, 3)
mstackframes.nim(19)     main2 ("main2", 2, 4)
mstackframes.nim(18)     bar ("bar ",)

"""

main("off"): """
mstackframes.nim(38)     mstackframes
mstackframes.nim(29)     main
mstackframes.nim(20)     main2
mstackframes.nim(20)     main2
mstackframes.nim(20)     main2
mstackframes.nim(19)     main2
mstackframes.nim(18)     bar

"""
