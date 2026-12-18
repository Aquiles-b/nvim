local M = {}

-- Window lazygit was launched from; files opened with `e` are edited there.
local origin_win = nil

function M.open()
    origin_win = vim.api.nvim_get_current_win()
    Snacks.lazygit()
end

-- Called from inside lazygit (via --remote-send) before the file is opened.
function M.focus_origin()
    if origin_win and vim.api.nvim_win_is_valid(origin_win) then
        pcall(vim.api.nvim_set_current_win, origin_win)
    end
end

-- $NVIM is the RPC socket of the nvim instance that launched lazygit.
-- `nvim` may not be on PATH (e.g. AppImage), so use the running binary.
local nvim_bin = vim.fn.shellescape(vim.v.progpath)
local nvim_server = nvim_bin .. ' --server "$NVIM"'
local focus_launch_pane = nvim_server
    .. [[ --remote-send '<Cmd>lua require("lazygit").focus_origin()<CR>']]

-- Builds a lazygit `os.edit`/`os.editAtLine` command (POSIX sh syntax).
function M.edit_command(opts)
    local at_line = opts and opts.at_line

    -- Launched outside neovim: edit directly.
    local outside_neovim = at_line and nvim_bin .. " +{{line}} -- {{filename}}" or nvim_bin .. " -- {{filename}}"

    -- Inside neovim: quit lazygit, refocus the launch window, open the file there.
    local inside_neovim = {
        nvim_server .. ' --remote-send "q"',
        focus_launch_pane,
        nvim_server .. " --remote {{filename}}",
    }
    if at_line then
        inside_neovim[#inside_neovim + 1] = nvim_server .. ' --remote-send ":{{line}}<CR>"'
    end

    return ('if [ -z "$NVIM" ]; then %s; else %s; fi'):format(
        outside_neovim,
        table.concat(inside_neovim, "; ")
    )
end

return M
