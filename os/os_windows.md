# Windows

[Command-line snippets](#command-line-snippets) · [Windows batch files](#windows-batch-files)

## Command-line snippets

### Schedule a shutdown

Run in Command Prompt to shut down in one hour (3,600 seconds). Save your work first because Windows can force applications to close. To cancel a pending shutdown, run `shutdown /a`.

```bat
shutdown -s -t 3600
```

### End a process by ID

In Command Prompt, replace `pid_number` with the target process ID from Task Manager.

```bat
taskkill /PID pid_number
```

### Open the Startup folder

Press **Win + R**, enter the following command and press **Enter** to open the current user’s Startup folder.

```text
shell:startup
```

### Select a file in PowerShell

Replace the example path with your file’s path. Run this once, then use any of the timestamp commands below in the same PowerShell session.

```powershell
$f = Get-Item "C:/Users/<USER>/path/filename.ext"
```

### Set the creation time

Change the selected file’s **Created** timestamp. Replace the example date and time with your own.

```powershell
$f.CreationTime    = "2025-04-18 11:41:09"
```

### Set the last modified time

Change the selected file’s **Modified** timestamp. Replace the example date and time with your own.

```powershell
$f.LastWriteTime   = "2025-04-18 14:34:13"
```

### Set the last accessed time

Change the selected file’s **Accessed** timestamp. Replace the example date and time with your own.

```powershell
$f.LastAccessTime  = "2025-04-18 14:34:13"
```

## Windows batch files

<a name="project-folder-templates"></a>

Save the chosen `.bat` file in the folder where you keep your projects and double-click it. The script creates a project folder beside itself. Running it again adds missing folders and leaves existing files alone.

### Solo project

Run [file_structure_solo.bat](file_structure_solo.bat) to create `000_newproject_solo`. Keep working files in `work`, previews in `review` and deliverables in `publish`. Duplicate the `SH000` folders under animation and compositing for each shot.

### Studio project

Run [file_structure_studio.bat](file_structure_studio.bat) to create `000_newproject_studio`. It separates preproduction, postproduction and final delivery. Use `CLIENT-IN` for incoming assets and rename the `yyyymmdd` folder in `CLIENT-OUT` for each delivery date.

### BRUT project

Run [file_structure_brut.bat](file_structure_brut.bat) to create `000_blankproject_brut`. It organizes production documents, storyboards, animatics, design, animation, color, compositing, edit, sound, dailies and masters by department. Rename the `artist_name` and `sh010_shotname` placeholders for your team and shots.
