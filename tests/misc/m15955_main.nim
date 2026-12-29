import std/[os, compilesettings]

# t15955.nim passes --nimcache:<scratch> to this compile too, so the
# library is found in the same per-test nimcache it was built into.
const buildLib = querySetting(nimcacheDir) & "/" & "libD20220923T19380"

{.passL: buildLib.}
proc add*(a, b: int):int {.cdecl, importc.}
proc sub*(a, b: int):int {.cdecl, importc.}

echo add(10, 5)
echo sub(10, 5)
