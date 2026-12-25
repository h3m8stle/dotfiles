-- Migrated from Herdr (~/.config/herdr/config.toml) and Ghostty (~/.config/ghostty/config)

-- Herdr: prefix ctrl+b
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })

rex.bind("ctrl+b>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+b>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+b>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+b>l", "pane.focus", { direction = "right" })

rex.bind("ctrl+b>shift+h", "pane.move", { direction = "left" })
rex.bind("ctrl+b>shift+j", "pane.move", { direction = "down" })
rex.bind("ctrl+b>shift+k", "pane.move", { direction = "up" })
rex.bind("ctrl+b>shift+l", "pane.move", { direction = "right" })

rex.bind("ctrl+b>v", "pane.split", { direction = "right" })
rex.bind("ctrl+b>-", "pane.split", { direction = "down" })

rex.bind("ctrl+b>t", "client.tab.new")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
rex.bind("ctrl+b>shift+x", "client.tab.close")

rex.bind("ctrl+b>f", "pane.zoom")

-- Ghostty: keybind = shift+enter=text:\n  (\n is a line feed, the ctrl+j key)
rex.bind("shift+enter", "pane.send_key", { key = "ctrl+j" })

-- Open the focused pane's directory in another app.
-- Full paths, because the Rex server may not have the shell's PATH.
local function pane_dir(ctx)
  local p, err = rex.block.call("com.superlogical.terminal", "process",
    { block_id = ctx.block_id })
  if err ~= nil then error(err, 0) end
  local dir = p.foreground and p.foreground.cwd
  if dir == nil then error("can't tell which directory this pane is in", 0) end
  return dir
end

local function open_with(program, dir)
  local r, err = rex.exec({ program, dir }, { timeout = 20 })
  if r == nil then error(err, 0) end
  if not r.ok then error(program .. ": " .. r.stderr, 0) end
end

rex.action{
  name  = "open_zed",
  title = "Open Directory in Zed",
  run   = function(ctx) open_with("/usr/local/bin/zed", pane_dir(ctx)) end,
}

rex.action{
  name  = "open_vscode",
  title = "Open Directory in VS Code",
  run   = function(ctx) open_with("/opt/homebrew/bin/code", pane_dir(ctx)) end,
}

rex.action{
  name  = "open_lazygit",
  title = "Open lazygit in New Tab",
  run   = function(ctx)
    local w, err = rex.session.new_window{
      layout = rex.layout.block{
        flavor  = "com.superlogical.terminal.shell",
        options = {
          cwd     = pane_dir(ctx),
          command = { "/opt/homebrew/bin/lazygit" },
        },
      },
    }
    if err ~= nil then error(err, 0) end
    -- The app keeps showing its current tab, so ask it to switch. Wait
    -- first: it ignores a tab it hasn't heard about yet.
    if ctx.client_id ~= nil then
      rex.exec({ "/bin/sleep", "0.3" })
      rex.client.queue("session.select", {
        session_id = ctx.session_id,
        window_id  = w.window_id,
      })
    end
    return { window_id = w.window_id, block_ids = w.block_ids }
  end,
}

rex.action{
  name  = "open_finder",
  title = "Open Directory in Finder",
  run   = function(ctx) open_with("/usr/bin/open", pane_dir(ctx)) end,
}

-- cmd+e, then the app's first letter
rex.bind("cmd+e>z", "open_zed")
rex.bind("cmd+e>v", "open_vscode")
rex.bind("cmd+e>l", "open_lazygit")
rex.bind("cmd+e>f", "open_finder")
