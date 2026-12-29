discard """
  cmd: "nim $target --threads:on -d:release -d:useRealtimeGC $options $file"
  joinable:false
"""

#[
was: cmd: "nim $target --debuginfo $options $file"
these dont' seem needed --debuginfo
nor these from the previous main.nim.cfg: --app:console
]#

#[
Test the realtime GC without linking nimrtl.dll/so.

To build by hand and run the test for 35 minutes:
`nim r --threads:on -d:runtimeSecs:2100 tests/realtimeGC/tmain.nim`
]#

import times, os, strformat, strutils
import std/compilesettings
# import threadpool

const runtimeSecs {.intdefine.} = 5

const file = "shared.nim"
# Per-test nimcache (private to this test/variant/target), so
# parallel runs don't collide in the shared buildDir.
const dllname = querySetting(nimcacheDir) & "/" & (DynlibFormat % "shared_D20210524T180506")

static:
  # D20210524T180826:here we compile the dependency on the fly
  # `dllname` is joined with '/' (a host path at compile time), so split
  # on '/' by hand: `parentDir` at compile time uses the target OS
  # separator and turned the whole path into one backslash-named
  # directory in the cwd when cross-compiling for Windows.
  let cacheDir = dllname[0 ..< dllname.rfind('/')]
  createDir(cacheDir)
  let nim = getCurrentCompilerExe()
  # The nested compile must target the same OS/CPU as this build, or the
  # produced `*.dll` is a host ELF and fails to load under Wine.
  # `--passl:-static-libgcc` on Windows: dynlibs are otherwise linked
  # against `libunwind.dll`, which this toolchain does not ship, so the
  # dll fails to load under Wine (ERROR_MOD_NOT_FOUND).
  let targetSwitches =
    when defined(windows): "--os:windows --cpu:amd64 --passl:-static-libgcc "
    else: ""
  let (output, exitCode) = gorgeEx(
    fmt"{nim} c --nimcache:{cacheDir} {targetSwitches}-o:{dllname} --debuginfo --app:lib --threads:on -d:release -d:useRealtimeGC {file}")
  doAssert exitCode == 0, output

proc status() {.importc: "status", dynlib: dllname.}
proc count() {.importc: "count", dynlib: dllname.}
proc checkOccupiedMem() {.importc: "checkOccupiedMem", dynlib: dllname.}

proc process() =
  let startTime = getTime()
  let runTime = cast[Time](runtimeSecs)
  var accumTime: Time
  while accumTime < runTime:
    for i in 0..10:
      count()
    # echo("1. sleeping... ")
    sleep(500)
    for i in 0..10:
      status()
    # echo("2. sleeping... ")
    sleep(500)
    checkOccupiedMem()
    accumTime = cast[Time]((getTime() - startTime))
    # echo("--- Minutes left to run: ", int(int(runTime-accumTime)/60))

proc main() =
  process()
  # parallel:
  #   for i in 0..0:
  #     spawn process()
  # sync()

main()
