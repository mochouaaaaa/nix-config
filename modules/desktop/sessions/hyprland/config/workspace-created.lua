function(ws)
    if not ws.is_empty then
        return
    end
    local special = ws.name and ws.name:match("^special:")
    local key = special and ws.name or tostring(ws.id or ws.name)
    for _, launch in ipairs(workspaceLaunches) do
        if key == tostring(launch.workspace) then
            hl.exec_cmd(launch.command, { workspace = key .. " silent" })
        end
    end
end
