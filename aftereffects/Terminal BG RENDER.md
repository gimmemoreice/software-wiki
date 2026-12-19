In Windows run this in the CMD:
`"C:/Program Files/Adobe/Adobe After Effects 2025/Support Files/aerender.exe" -project`

In macOS
Save the following code into the user directory and name it “aerender"
    #! /bin/bash
    /Applications/Adobe\ After\ Effects\ CC\ 2019/aerender -project "$1"

Open Terminal and type 
    ls -l

You should see your “aerender” file at the end of the list. Now type:
    chmod +x aerender

And your file is now executable. Launch a render just run the Terminal and execute the code:
	./aerender /your/file/path/project.aep