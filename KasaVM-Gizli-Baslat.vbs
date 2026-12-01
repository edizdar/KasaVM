Set WshShell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
If Right(scriptDir, 1) = "\" Then scriptDir = Left(scriptDir, Len(scriptDir) - 1)
uiScript = fso.BuildPath(scriptDir, "src\KasaVM-UI.ps1")

WshShell.Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -STA -File """ & uiScript & """", 0, False
