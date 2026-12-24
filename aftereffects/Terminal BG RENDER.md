# Background rendering

Save the project with the desired compositions queued for rendering. Update the installation and project paths for your machine.

## Render from Windows Command Prompt

Run the renderer directly with the full path to the queued project. Keep both paths in quotes.

```bat
"C:\Program Files\Adobe\Adobe After Effects 2025\Support Files\aerender.exe" -project "C:\Projects\Example.aep"
```

## Render from macOS Terminal

### Create the wrapper

Save this wrapper as `~/aerender`. It passes the first argument to the renderer and preserves spaces in the project path.

```bash
#!/bin/bash
exec "/Applications/Adobe After Effects CC 2019/aerender" -project "$1"
```

### Run the wrapper

The first line makes the wrapper executable. Run it once. Use the second line for each project you want to render.

```bash
chmod +x ~/aerender
~/aerender "/path/to/Example.aep"
```
