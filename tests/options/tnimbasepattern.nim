discard """
  cmd: "nim cpp --nimbasepattern:test.h --cincludes:./tests/options $file "
  output:'''
(a: 1)
'''
"""
const header = """
#pragma once
#include "nimbase.h"
struct Foo {
  int a;
};
"""

import os
import std/[compilesettings, strutils]
static:
  # `currentSourcePath` is converted to the target OS separator when
  # cross-compiling, so a static write to it creates a backslash-named
  # file in the cwd. `querySetting(projectFull)` is a host path at
  # compile time, so the header lands next to the source as before.
  # Split on '/' by hand: `parentDir` at compile time uses the
  # target OS separator and would not recognise the forward slashes
  # in the host path.
  let proj = querySetting(projectFull)
  let dir = proj[0 ..< proj.rfind('/') ]
  doAssert dir.len > 0
  createDir(dir)
  # tests/options/test.h is a tracked fixture; writing identical content
  # is harmless, and the file must stay in place for the build.
  writeFile(dir & "/" & "test.h", header)

type 
  Foo {.importc.} = object
    a: int32 = 1
  

echo $Foo()

