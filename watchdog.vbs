' CCLimitPing watchdog: restart the hidden background watcher if it is not running.
' Meant to be run periodically by Task Scheduler (task: "CCLimitPing Watchdog").
Option Explicit

Dim shell, fso, logPath, folder, exe, result
Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
folder = fso.GetParentFolderName(WScript.ScriptFullName)
exe = fso.BuildPath(folder, "limitping.exe")
If Not fso.FileExists(exe) Then WScript.Quit 2
logPath = shell.ExpandEnvironmentStrings("%USERPROFILE%") & "\.config\limitping\watchdog.log"

Sub LogLine(msg)
  On Error Resume Next
  Dim f
  Set f = fso.OpenTextFile(logPath, 8, True)
  f.WriteLine Now & " " & msg
  f.Close
End Sub

Function WatcherRunning()
  Dim wmi, procs, p
  WatcherRunning = False
  On Error Resume Next
  Set wmi = GetObject("winmgmts:\\.\root\cimv2")
  Set procs = wmi.ExecQuery("SELECT CommandLine FROM Win32_Process WHERE Name='limitping.exe'")
  For Each p In procs
    If InStr(1, Trim(p.CommandLine & "") & " ", " watch codex ", vbTextCompare) > 0 Then WatcherRunning = True
  Next
  On Error GoTo 0
End Function

If WatcherRunning() Then
  WScript.Quit 0
End If

shell.CurrentDirectory = folder
result = shell.Run(Chr(34) & exe & Chr(34) & " bg start codex", 0, True)
LogLine "watcher not found - limitping bg start codex exit code: " & result
WScript.Quit result
