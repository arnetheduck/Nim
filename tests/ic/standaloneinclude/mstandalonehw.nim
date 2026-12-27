import std/bitops

proc exit*(code: cint) {.importc, header: "<stdlib.h>", cdecl.}

proc hwWrite*(x: uint8): uint8 = x.rotateLeftBits(1)
