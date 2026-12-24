On Windows, append the quoted path to your project after `-project` before running the command in Command Prompt. Adjust the installation path for your After Effects version.
`"C:/Program Files/Adobe/Adobe After Effects 2025/Support Files/aerender.exe" -project`

On macOS, adjust the application path for your installed version.
Save the following code into the user directory and name it “aerender"
    #! /bin/bash
    /Applications/Adobe\ After\ Effects\ CC\ 2019/aerender -project "$1"

Open Terminal and type 
    ls -l

You should see your “aerender” file at the end of the list. Now type:
    chmod +x aerender

And your file is now executable. Launch a render just run the Terminal and execute the code:
	./aerender /your/file/path/project.aep