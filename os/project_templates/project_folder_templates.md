# Project Folder Templates

Save the chosen `.bat` file in the folder where you keep your projects and double-click it. The script creates a project folder beside itself. Running it again adds missing folders and leaves existing files alone.

## Solo project

Run [file_structure_solo.bat](file_structure_solo.bat) to create `000_newproject_solo`. Keep source assets in `00_source`, Houdini and Resolve projects in `01_work`, review versions in `02_review` and approved deliverables in `03_publish`.

## Post-production project

Run [file_structure_post.bat](file_structure_post.bat) to create `000_newproject_post`. This template was designed for a post house. It separates preproduction, postproduction and final delivery. Use `CLIENT-IN` for incoming assets and rename the `yyyymmdd` folder in `CLIENT-OUT` for each delivery date.

## Animation project

Run [file_structure_animation.bat](file_structure_animation.bat) to create `000_blankproject_animation`. This template was tailored for a 2D animation pipeline. It organizes production documents, storyboards, animatics, design, animation, color, compositing, edit, sound, dailies and masters by department. Rename the `artist_name` and `sh010_shotname` placeholders for your team and shots.
