# Project Folder Templates

Save the chosen `.bat` file in the folder where you keep your projects and double-click it. The script creates a project folder beside itself. Running it again adds missing folders and leaves existing files alone.

## Solo project

Run [file_structure_solo.bat](file_structure_solo.bat) to create `000_newproject_solo`. Link your software directly to the files in `00_source` so the same assets can be used across applications.

```text
000_newproject_solo/
├── 00_source/
│   ├── audio/
│   ├── docs/
│   ├── footage/
│   ├── graphics/
│   ├── images/
│   └── reference/
├── 01_work/
│   ├── houdini/
│   │   ├── flipbook/
│   │   ├── geo/
│   │   ├── render/
│   │   └── tex/
│   └── resolve/
├── 02_review/
└── 03_publish/
```

- Save master scenes in `01_work/houdini`. Use `$HIP/flipbook` for viewport previews, `$HIP/geo` for geometry caches, `$HIP/render` for renders and `$HIP/tex` for textures. Create shot and version folders under `render` as needed.
- Keep Resolve project exports in `01_work/resolve`. Add other software folders under `01_work` as needed.
- Save versioned files shared for feedback directly in `02_review`.
- Keep approved masters and deliverables in `03_publish`.

## Post-production project

Run [file_structure_post.bat](file_structure_post.bat) to create `000_newproject_post`. This template was designed for a post house. It separates preproduction, postproduction and final delivery. Use `CLIENT-IN` for incoming assets and rename the `yyyymmdd` folder in `CLIENT-OUT` for each delivery date.

## Animation project

Run [file_structure_animation.bat](file_structure_animation.bat) to create `000_blankproject_animation`. This template was tailored for a 2D animation pipeline. It organizes production documents, storyboards, animatics, design, animation, color, compositing, edit, sound, dailies and masters by department. Rename the `artist_name` and `sh010_shotname` placeholders for your team and shots.
