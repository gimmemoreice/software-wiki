
**Schedule a shutdown in Command Prompt**

Save your work first. A nonzero timeout can force applications to close. Cancel a pending shutdown with `shutdown /a`.

shutdown -s -t 3600
(3600 seconds == 1 hour)

**End a process by ID**

Replace `pid_number` with the target process ID.

taskkill /PID pid_number

**Open the current user’s Startup folder**

Press Win + R and enter the following command.

shell:startup

***POWERSHELL change date and time of file***

File path
$f = Get-Item "C:/Users/<USER>/path/filename.ext"

Set “Created” date/time
$f.CreationTime    = "2025-04-18 11:41:09"

Set “Last modified” date/time
$f.LastWriteTime   = "2025-04-18 14:34:13"

Set “Last accessed” date/time
$f.LastAccessTime  = "2025-04-18 14:34:13"