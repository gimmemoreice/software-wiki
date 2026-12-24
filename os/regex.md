# Regular Expressions

## Match text between parentheses

Capture group 1 contains the text between the opening parenthesis and the next closing parenthesis. For `shot (v03)`, it returns `v03`.

```regex
[(]([^)]*)[)]
```

## Match text after a colon

Capture group 1 contains the rest of the line after the first colon, including any leading spaces. For `shot:v03`, it returns `v03`.

```regex
:(.*)
```
