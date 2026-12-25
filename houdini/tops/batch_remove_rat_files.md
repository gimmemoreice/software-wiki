# Batch Removal of RAT Files

In a TOP network, wire the output of **File Pattern** directly into **File Remove**. Each matching file becomes an upstream output that File Remove can delete.

```text
filepattern1 (File Pattern)
│   Pattern = D:/*.rat
│   Recursive = On
│
└── fileremove1 (File Remove)
        File = Upstream Output Files
```

1. **File Pattern**<br>Set **Pattern** to `D:/*.rat` and enable **Recursive** to include subfolders. To limit the search to a cache folder, replace `D:/` with its path and keep `*.rat`. Cook this node alone and inspect the matched paths.
2. **File Remove**<br>Set **File** to **Upstream Output Files**. Cook this node only when every matched file is safe to delete.

> **Warning**
>
> With **Recursive** enabled, `D:/*.rat` searches the entire D drive. Cooking **File Remove** deletes every match.
