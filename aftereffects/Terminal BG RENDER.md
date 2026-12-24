# Background rendering

Save the project with the desired compositions queued for rendering. Update the installation and project paths for your machine.

## Windows Command Prompt

```bat
"C:\Program Files\Adobe\Adobe After Effects 2025\Support Files\aerender.exe" -project "C:\Projects\Example.aep"
```

## macOS

Save this wrapper as `~/aerender`. It passes the first argument to the renderer and preserves spaces in the project path.

```bash
#!/bin/bash
exec "/Applications/Adobe After Effects CC 2019/aerender" -project "$1"
```

Make it executable once, then run it with the path to your project.

```bash
chmod +x ~/aerender
~/aerender "/path/to/Example.aep"
```
