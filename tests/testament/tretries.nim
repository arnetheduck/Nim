discard """
  retries: 2
"""

import os
import std/compilesettings

# The retry state must survive between attempts, but parallel runs must
# not share it: keep it in the per-test nimcache (testament reuses the
# same nimcache for retries of a test). On wasip1 the baked host path
# is unreachable, so use a relative file in the work dir instead; the
# success path still removes it.
const tempFile =
  when defined(wasi):
    "tretries_temp"
  else:
    querySetting(nimcacheDir) & "/" & "tretries_temp"

if not fileExists(tempFile):
  writeFile(tempFile, "abc")
  quit(1)
else:
  let content = readFile(tempFile)
  if content == "abc":
    writeFile(tempFile, "def")
    quit(1)
  else:
    # success
    removeFile(tempFile)
    discard
