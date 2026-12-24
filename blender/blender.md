# Relative path
`//render/myname/myname_####.jpg`

# BATCH RENDER

- -b: Run Blender in the batch mode (do not open a window)
- file.blend: Open a file called file.blend
- -S Scene1: Switch to Scene1
- -a: Execute the Render > Render Animation command
- -S Scene2: Switch to Scene2
- -a: Execute the Render > Render Animation command

cd "C:\Program Files\Blender Foundation\Blender X.X"
blender -b "C:\Users\TheUser\The Folder\The Blender File 01.blend" -a
blender -b "C:\Users\TheUser\The Folder\The Blender File 02.blend" -a

Render two scenes from one file by selecting each scene before its render command.
blender -b file.blend -S Scene1 -a -S Scene2 -a

cd "C:\Program Files\Blender Foundation\Blender X.X"
blender -b "E:\Project Folder\03_projects\Blend Files\Render Me.blend" -S Scene01 -a -S Scene02 -a

Multiple files with multiple scenes:
blender -b A.blend -S A1 -a -S A2 -a B.blend -S B1 -a -S B2 -a

In windows save the file as .bat