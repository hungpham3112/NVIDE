return {
    "rcarriga/nvim-notify",
    event = "VeryLazy",
    config = function()
        local notify = require("notify")
        local stages = require("notify.stages.fade_in_slide_out")("bottom_up")
        for i, stage in ipairs(stages) do
            stages[i] = function(...)
                local opts = stage(...)
                if opts then
                    opts.col = 0
                    if opts.anchor then opts.anchor = "NW" end
                end
                return opts
            end
        end
        
        notify.setup({
            background_colour = "#000000",
            fps = 60,
            icons = {
                ERROR = "",
                WARN  = "",
                INFO  = "",
                DEBUG = "",
                TRACE = "✎",
            },
            level = 0, -- Hiện TẤT CẢ từ Trace, Debug cho đến Error
            minimum_width = 50,
            render = "default",
            stages = stages,
            timeout = 7000,
            top_down = false,
        })

        vim.notify = notify
    end
}
