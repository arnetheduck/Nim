discard """
  matrix: "--mm:refc; --mm:orc"
"""

include parsecsv
import strutils, os
import std/[assertions, compilesettings]

# Per-test nimcache (private to this test/variant/target), so parallel
# runs don't collide on a fixed cwd file name. On wasip1 the baked host
# path is unreachable (wasmtime only preopens "."), so use a relative
# file in testament's per-test work dir instead.
const csvFile =
  when defined(wasi):
    "tparsecsv_temp.csv"
  else:
    querySetting(nimcacheDir) & "/" & "tparsecsv_temp.csv"

block: # Tests for reading the header row
  defer:
    if fileExists(csvFile): removeFile(csvFile)
  let content = "\nOne,Two,Three,Four\n1,2,3,4\n10,20,30,40,\n100,200,300,400\n"
  writeFile(csvFile, content)

  var p: CsvParser
  p.open(csvFile)
  p.readHeaderRow()
  while p.readRow():
    let zeros = repeat('0', p.currRow-2)
    doAssert p.rowEntry("One") == "1" & zeros
    doAssert p.rowEntry("Two") == "2" & zeros
    doAssert p.rowEntry("Three") == "3" & zeros
    doAssert p.rowEntry("Four") == "4" & zeros
  p.close()

  when not defined(testing):
    var parser: CsvParser
    parser.open(csvFile)
    parser.readHeaderRow()
    while parser.readRow():
      echo "new row: "
      for col in items(parser.headers):
        echo "##", col, ":", parser.rowEntry(col), "##"
    parser.close()

  # Tidy up (also covered by the defer above, which runs on failure too)
  if fileExists(csvFile): removeFile(csvFile)

block: # Reopening a parser resets its state
  var p: CsvParser

  var first = newStringStream("A,B\n1,2\n")
  p.open(first, "first.csv")
  p.readHeaderRow()
  doAssert p.readRow()
  doAssert p.processedRows() == 2
  p.close()
  first.close()

  var second = newStringStream("")
  p.open(second, "second.csv")
  doAssert p.processedRows() == 0
  doAssert p.row.len == 0
  doAssert p.headers.len == 0
  p.readHeaderRow()
  doAssert p.headers.len == 0
  p.close()
  second.close()
