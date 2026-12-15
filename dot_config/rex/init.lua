rex.action{
  name = "project_session",
  title = "Open Project Session",
  args = { dir = "string", name = "string?" },
  run = function(ctx, args)
    -- Expand a leading "~" if the shell passed the path unexpanded
    local dir = args.dir
    local home = os.getenv("HOME")
    if home and dir:sub(1, 1) == "~" then
      dir = home .. dir:sub(2)
    end
    dir = dir:gsub("/+$", "")
    if dir == "" then dir = "/" end

    -- Default the session label to the directory's basename unless overridden
    local label = (args.name and args.name ~= "") and args.name
      or dir:match("([^/]+)$")
      or "project"

    -- Reuse and switch to an existing session if the label already exists
    local list, list_err = rex.call("session.list")
    if list_err ~= nil then error(list_err, 0) end

    for _, s in ipairs(list.sessions or {}) do
      if s.label == label then
        rex.client.queue("session.select", { session_id = s.session_id })
        return { session_id = s.session_id, created = false }
      end
    end

    -- 65% left primary pane; right side split 50/50 top and bottom
    local shell = "com.superlogical.terminal.shell"
    local layout = rex.layout.horizontal(
      0.65,
      rex.layout.block{
        flavor = shell,
        options = { cwd = dir, command = { "ms", "." } },
      },
      rex.layout.vertical(
        0.5,
        rex.layout.block{
          flavor = shell,
          options = { cwd = dir, command = { "copilot" } },
        },
        rex.layout.block{
          flavor = shell,
          options = { cwd = dir },
        }
      )
    )

    local created, err = rex.call("session.create", {
      label = label,
      initial_windows = {
        {
          window_label = "main",
          layout = layout,
        },
      },
    })
    if err ~= nil then error(err, 0) end

    -- rex.client.queue("session.select", { session_id = created.session_id })
    return { session_id = created.session_id, created = true }
  end,
}
