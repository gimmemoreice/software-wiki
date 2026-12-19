
**CMD shutdown**
shutdown -s -t 3600
(3600 seconds == 1 hour)

**CMD Kill Task**
taskkill /PID pid_number

**Win + R**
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