# Project Folder Templates

[Windows](#windows) · [Linux](#linux) · [Solo](#solo-project) · [Post-production](#post-production-project) · [Animation](#animation-project)

Choose a template and click **Download raw file** on GitHub. Save the script where you keep your projects. It creates the project folder beside the script, even if you launch it from another directory.

| Template | Windows | Linux | Project folder |
| --- | --- | --- | --- |
| [Solo](#solo-project) | [file_structure_solo.bat](windows/file_structure_solo.bat) | [file_structure_solo.sh](linux/file_structure_solo.sh) | `000_newproject_solo` |
| [Post-production](#post-production-project) | [file_structure_post.bat](windows/file_structure_post.bat) | [file_structure_post.sh](linux/file_structure_post.sh) | `000_newproject_post` |
| [Animation](#animation-project) | [file_structure_animation.bat](windows/file_structure_animation.bat) | [file_structure_animation.sh](linux/file_structure_animation.sh) | `000_blankproject_animation` |

Run the script again to restore missing folders. Existing files stay in place. To start another project, rename the folder you just created before running the script again.

## Windows

Double-click the downloaded `.bat` file. Press any key to close the window when the script finishes.

## Linux

Open a terminal in the folder containing the downloaded script and run the command for your template.

| Template | Command |
| --- | --- |
| Solo | `bash file_structure_solo.sh` |
| Post-production | `bash file_structure_post.sh` |
| Animation | `bash file_structure_animation.sh` |

You can also type `bash` followed by a space, drag the script into Terminal and press **Enter**. Neither method requires `sudo` or a change to file permissions.

## Solo project

Creates `000_newproject_solo`. Keep source assets in `00_source`, Houdini and Resolve projects in `01_work`, review versions in `02_review` and approved deliverables in `03_publish`.

## Post-production project

Creates `000_newproject_post`. This template was designed for a post house. It separates preproduction, postproduction and final delivery. Use `CLIENT-IN` for incoming assets and rename the `yyyymmdd` folder in `CLIENT-OUT` for each delivery date.

## Animation project

Creates `000_blankproject_animation`. This template was tailored for a 2D animation pipeline. It organizes production documents, storyboards, animatics, design, animation, color, compositing, edit, sound, dailies and masters by department. Rename the `artist_name` and `sh010_shotname` placeholders for your team and shots.
