# Blender

[Relative render path](#relative-render-path) · [Batch rendering on Windows](#batch-rendering-on-windows)

## Relative render path

In Output Properties, use `//` for the folder containing the saved blend file. The four hashes pad the frame number to four digits.

```text
//render/myname/myname_####.jpg
```

## Batch rendering on Windows

Run these commands in Command Prompt or save them in a `.bat` file. Replace the version, paths and scene names with your own. When using relative paths, run from the project folder with Blender on your PATH.

| Option | Purpose |
| --- | --- |
| `-b` | Open the file in background mode. |
| `-S` | Select a scene by name. |
| `-a` | Render the active scene’s animation. |

### Render two files

Change to the Blender installation folder and render each file in sequence.

```bat
cd "C:\Program Files\Blender Foundation\Blender X.X"
blender -b "C:\Users\TheUser\The Folder\The Blender File 01.blend" -a
blender -b "C:\Users\TheUser\The Folder\The Blender File 02.blend" -a
```

### Render two scenes from one file

Select each scene immediately before its render command.

```bat
blender -b file.blend -S Scene1 -a -S Scene2 -a
```

### Render scenes using an absolute path

Use a quoted project path when the file is outside the Blender installation folder or contains spaces.

```bat
cd "C:\Program Files\Blender Foundation\Blender X.X"
blender -b "E:\Project Folder\03_projects\Blend Files\Render Me.blend" -S Scene01 -a -S Scene02 -a
```

### Render multiple scenes across files

Render A1 and A2 from the first file, then B1 and B2 from the second.

```bat
blender -b A.blend -S A1 -a -S A2 -a B.blend -S B1 -a -S B2 -a
```
