Option Explicit
Dim fs, sh, folder, exe
Set fs = CreateObject("Scripting.FileSystemObject")
Set sh = CreateObject("WScript.Shell")
folder = fs.GetParentFolderName(WScript.ScriptFullName)
exe = fs.BuildPath(folder, "limitping.exe")
If Not fs.FileExists(exe) Then WScript.Quit 2
sh.CurrentDirectory = folder
WScript.Quit sh.Run(Chr(34) & exe & Chr(34) & " bg start codex", 0, True)
