-- Firefox sets the extension title after opening the window.
function(w)
    local title = w.title or ""
    if w.class ~= "firefox" or not title:find("Bitwarden Password Manager", 1, true) then
        return
    end
    if not (title:match("^扩展：") or title:match("^扩展:") or title:match("^Extension:")) then
        return
    end
    hl.dispatch(hl.dsp.window.float({ action = "set", window = w }))
    hl.dispatch(hl.dsp.window.resize({ x = 800, y = 600, window = w }))
    hl.dispatch(hl.dsp.window.center({ window = w }))
end
