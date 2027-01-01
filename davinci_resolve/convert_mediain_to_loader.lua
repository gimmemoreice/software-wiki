-- Convert Selected Media Nodes to Loaders and Auto-Rename
-- Converts MediaIn/MediaOut nodes to Loaders and renames them to filename

local comp = fu:GetCurrentComp()

if not comp then
    print("Error: No active composition found")
    return
end

-- Get selected tools
local selectedTools = comp:GetToolList(true)

if not selectedTools then
    print("Error: No tools selected")
    return
end

local convertedCount = 0
local failedCount = 0
local createdLoaders = {}  -- Track newly created loaders

comp:StartUndo("Convert Media to Loaders and Rename")

for i, tool in pairs(selectedTools) do
    local toolType = tool:GetAttrs().TOOLS_RegID
    
    -- Check if it's a MediaIn or MediaOut node
    if toolType == "MediaIn" or toolType == "MediaOut" then
        local toolName = tool:GetAttrs().TOOLS_Name
        
        -- Get the file path from TOOLS_Clip_Path attribute
        local attrs = tool:GetAttrs()
        local clipPath = attrs.TOOLS_Clip_Path
        
        -- Convert sequence notation [0001-0116] to actual first frame 0001
        if clipPath then
            clipPath = clipPath:gsub("%[(%d+)%-(%d+)%]", "%1")
        end
        
        if clipPath and clipPath ~= "" then
            comp:Lock()
            
            -- Get tool position
            local xpos = attrs.TOOLNT_Position_X or attrs.TOOLB_NamePosition_X or 0
            local ypos = attrs.TOOLNT_Position_Y or attrs.TOOLB_NamePosition_Y or 0
            
            -- Store output connections before deleting
            local outputs = {}
            local mainOutput = tool:FindMainOutput(1)
            if mainOutput then
                local connectedInputs = mainOutput:GetConnectedInputs()
                if connectedInputs then
                    for j, input in pairs(connectedInputs) do
                        table.insert(outputs, {
                            tool = input:GetTool(),
                            inputID = input:GetAttrs().INPS_ID
                        })
                    end
                end
            end
            
            -- Extract clean name from filename
            local filename = clipPath:match("([^/\\]+)$")
            local newName = toolName .. "_Loader"  -- Default name
            
            if filename then
                -- Remove file extension
                local nameWithoutExt = filename:match("(.+)%..+$") or filename
                -- Remove frame number padding (e.g., _0001, 0001, etc.)
                newName = nameWithoutExt:gsub("_?%d+$", "")
            end
            
            -- Create new Loader with temporary name
            local loader = comp:AddTool("Loader", -32768, -32768)
            
            -- Set the clip path at time 0 FIRST
            loader.Clip[0] = clipPath
            
            -- Position the loader at the same location
            loader:SetAttrs({TOOLB_PosX = xpos, TOOLB_PosY = ypos})
            
            -- Reconnect outputs
            if #outputs > 0 then
                local loaderOutput = loader:FindMainOutput(1)
                if loaderOutput then
                    for j, connection in ipairs(outputs) do
                        local targetInput = connection.tool:FindMainInput(connection.inputID)
                        if targetInput then
                            targetInput:ConnectTo(loaderOutput)
                        end
                    end
                end
            end
            
            -- Store loader and its desired name for renaming later
            table.insert(createdLoaders, {loader = loader, name = newName})
            
            -- Delete the original tool
            tool:Delete()
            
            comp:Unlock()
            
            convertedCount = convertedCount + 1
            print("Converted: " .. toolName)
        else
            print("Skipped: " .. toolName .. " (no file path found)")
            failedCount = failedCount + 1
        end
    else
        print("Skipped: " .. tool:GetAttrs().TOOLS_Name .. " (not a Media node)")
        failedCount = failedCount + 1
    end
end

comp:EndUndo()

print("\n=== Conversion complete! ===")
print("Converted: " .. convertedCount .. " node(s)")
print("Failed: " .. failedCount .. " node(s)")

-- Now rename all the created loaders
print("\n=== Renaming loaders... ===")
for i, item in ipairs(createdLoaders) do
    item.loader:SetAttrs({
        TOOLS_Name = item.name,
        TOOLB_NameSet = true
    })
    print("Renamed: " .. item.name)
end
print("=== Done! ===")