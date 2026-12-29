import std/[paths, files, dirs, appdirs, os]

from stdtest/specialpaths import buildDir
import std/[syncio, assertions, compilesettings]

# Per-test nimcache (private to this test/variant/target), so parallel
# runs don't collide on fixed cwd/temp file names. On wasip1 the baked
# host path is unreachable (wasmtime only preopens "."), so use a
# relative dir in testament's per-test work dir instead.
when defined(wasi):
  const scratchDir = "tfilesanddirs_scratch"
else:
  const scratchDir = querySetting(nimcacheDir) & "/" & "tfilesanddirs_scratch"

block fileOperations:
  let files = @[Path"these.txt", Path"are.x", Path"testing.r", Path"files.q"]
  let dirs = @[Path"some", Path"created", Path"test", Path"dirs"]

  let dname = Path(scratchDir) / Path"__really_obscure_dir_name"

  createDir(dname.Path)
  defer:
    if dirExists(dname.Path): removeDir(dname.Path)
  doAssert dirExists(Path(dname))

  # Test creating files and dirs
  for dir in dirs:
    createDir(Path(dname/dir))
    doAssert dirExists(Path(dname/dir))

  for file in files:
    let fh = open(string(dname/file), fmReadWrite) # createFile
    fh.close()
    doAssert fileExists(Path(dname/file))

block: # getCacheDir
  doAssert appdirs.getCacheDir().dirExists

block: # moveFile
  let tempDir = Path(scratchDir) / Path"moveFile_test"
  createDir(tempDir)
  defer: removeDir(tempDir)

block: # moveDir
  let tempDir = Path(scratchDir) / Path"moveDir_test"
  createDir(tempDir)
  defer: removeDir(tempDir)
