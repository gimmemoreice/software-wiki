# Windows

## Schedule a shutdown

Run in Command Prompt to shut down in one hour (3,600 seconds). Save your work first because Windows can force applications to close. To cancel a pending shutdown, run `shutdown /a`.

```bat
shutdown -s -t 3600
```

## End a process by ID

In Command Prompt, replace `pid_number` with the target process ID from Task Manager.

```bat
taskkill /PID pid_number
```

## Open the Startup folder

Press **Win + R**, enter the following command and press **Enter** to open the current user’s Startup folder.

```text
shell:startup
```

## Select a file in PowerShell

Replace the example path with your file’s path. Run this once, then use any of the timestamp commands below in the same PowerShell session.

```powershell
$f = Get-Item "C:/Users/<USER>/path/filename.ext"
```

## Set the creation time

Change the selected file’s **Created timestamp. Replace the example date and time with your own.

```powershell
$f.CreationTime    = "2025-04-18 11:41:09"
```

## Set the last modified time

Change the selected file’s **Modified timestamp. Replace the example date and time with your own.

```powershell
$f.LastWriteTime   = "2025-04-18 14:34:13"
```

## Set the last accessed time

Change the selected file’s **Accessed timestamp. Replace the example date and time with your own.

```powershell
$f.LastAccessTime  = "2025-04-18 14:34:13"
```
