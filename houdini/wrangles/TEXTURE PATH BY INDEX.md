# Texture Path by Index

Builds a numbered EXR path in `tex` beside the HIP file. Index 0 produces `mytexture_0001.exr`. The result is stored in `texpath`.

```c
string folder = "$HIP/tex/";
string filename = "mytexture_";
string filenumber = sprintf("%04d", @index + 1);
string extension = ".exr";

s@texpath = folder + filename + filenumber + extension;
```
