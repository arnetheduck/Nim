import std/[assertions, net, os, osproc, compilesettings, tempfiles]

# XXX: Make this test run on Windows too when we add support for Unix sockets on Windows
when defined(posix) and not defined(nimNetLite):
  const nim = getCurrentCompilerExe()
  # Per-test nimcache (private to this test/variant/target), so parallel
  # runs don't collide on a source-dir executable / socket file.
  const scratchDir =
    when defined(wasi): "tunixsocket_scratch"
    else: querySetting(nimcacheDir) & "/" & "tunixsocket"
  createDir(scratchDir)
  let
    dir = currentSourcePath().parentDir()
    serverPath = scratchDir / "unixsockettest".addFileExt(ExeExt)

  let (_, err) = execCmdEx(nim & " c --nimcache:" & scratchDir.quoteShell &
                           " -o:" & serverPath.quoteShell & " " &
                           quoteShell(dir / "unixsockettest.nim"))
  doAssert err == 0

  # The socket path itself must stay short: AF_UNIX caps paths at
  # ~108 bytes, which a nimcache path exceeds. Use a unique short
  # temp dir for the socket (the executable stays in the nimcache).
  let sockDir = createTempDir("tunixsocket_", "")
  let svproc = startProcess(serverPath, workingDir = sockDir)
  doAssert svproc.running()
  # Wait for the server to open the socket and listen from it
  sleep(400)

  block unixSocketSendRecv:
    let
      unixSocketPath = sockDir / "usox"
      socket = newSocket(AF_UNIX, SOCK_STREAM, IPPROTO_NONE)

    socket.connectUnix(unixSocketPath)
    # for a blocking Unix socket this should never fail
    socket.send("data sent through the socket\c\l", maxRetries = 0)
    var resp: string
    socket.readLine(resp)
    doAssert resp == "Hello from server"

    socket.send("bye\c\l")
    socket.readLine(resp)
    doAssert resp == "bye"
    socket.close()

  svproc.close()
  removeDir(sockDir)
