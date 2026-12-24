# List Renamer

Attach a Python tag to the parent object. The tag renames up to 999 direct children in Object Manager order, starting at `Hello 0`. Change the prefix before enabling it. **Existing names are overwritten on every evaluation.** Disable the tag after renaming to keep later manual edits.

```python
import c4d


def main():
    obj = op.GetObject().GetDown()

    for i in range(999):
        if obj is None:
            break

        obj[c4d.ID_BASELIST_NAME] = "Hello " + str(i)
        obj = obj.GetNext()
```
