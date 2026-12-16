return {
    "yannvanhalewyn/jujutsu.nvim",
    dependencies = { "sindrets/diffview.nvim" },
    cmd = { "JJ", "JJDiffMain", "JJDiffBookmark", "JJDiffRemoteBookmark" },
    keys = {
        { "<leader>jj", "<cmd>JJ<cr>",                   desc = "Jujutsu Log" },
        { "<leader>jd", "<cmd>JJDiffMain<cr>",           desc = "Jujutsu Diff vs main" },
        { "<leader>jb", "<cmd>JJDiffBookmark<cr>",       desc = "Jujutsu Diff vs local bookmark" },
        { "<leader>jr", "<cmd>JJDiffRemoteBookmark<cr>", desc = "Jujutsu Diff vs remote/untracked bookmark" },
    },
    opts = {
        diff_preset = "diffview",
    },
    config = function(_, opts)
        require("jujutsu-nvim").setup(opts)

        local function open_jj_diff(target)
            local revset = string.format("fork_point(%s | @)", target)
            local base = vim.fn.system({ "jj", "log", "-r", revset, "-T", "commit_id", "--no-graph" }):gsub("%s+", "")
            local head = vim.fn.system({ "jj", "log", "-r", "@", "-T", "commit_id", "--no-graph" }):gsub("%s+", "")

            if vim.v.shell_error == 0 and base ~= "" and head ~= "" then
                vim.cmd("DiffviewOpen " .. base .. ".." .. head)
            else
                vim.notify("Could not resolve " .. revset, vim.log.levels.ERROR)
            end
        end

        local function pick_bookmark(args, prompt)
            local raw = vim.fn.systemlist(args)
            if vim.v.shell_error ~= 0 then
                vim.notify("Failed to list jj bookmarks", vim.log.levels.ERROR)
                return
            end

            local seen, bookmarks = {}, {}
            for _, line in ipairs(raw) do
                local ref = vim.trim(line)
                if ref ~= "" and not seen[ref] then
                    seen[ref] = true
                    table.insert(bookmarks, ref)
                end
            end

            if #bookmarks == 0 then
                vim.notify("No matching bookmarks found", vim.log.levels.WARN)
                return
            end

            vim.ui.select(bookmarks, { prompt = prompt }, function(choice)
                if choice then
                    open_jj_diff(choice)
                end
            end)
        end

        -- 1. Diff against main
        vim.api.nvim_create_user_command("JJDiffMain", function()
            open_jj_diff("main")
        end, {})

        -- 2. Diff against local/tracked bookmarks
        vim.api.nvim_create_user_command("JJDiffBookmark", function()
            pick_bookmark(
                { "jj", "bookmark", "list", "-T", 'name ++ "\\n"' },
                "Diff @ against local bookmark:"
            )
        end, {})

        -- 3. Diff against all remote bookmarks (including untracked ones like feat@origin)
        vim.api.nvim_create_user_command("JJDiffRemoteBookmark", function()
            pick_bookmark(
                {
                    "jj",
                    "bookmark",
                    "list",
                    "--all-remotes",
                    "-T",
                    'if(remote, name ++ "@" ++ remote ++ "\\n", "")',
                },
                "Diff @ against remote bookmark:"
            )
        end, {})
    end,
}
