local ls = require("luasnip")
local shared = require("hyde.snippets")

local s = ls.snippet
local sn = ls.snippet_node
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local c = ls.choice_node
local d = ls.dynamic_node
local r = ls.restore_node
local fmta = require("luasnip.extras.fmt").fmta
local events = require("luasnip.util.events")

local function ensure_import(module, event_args)
    local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    local pat = "%f[%w_]" .. vim.pesc(module) .. "%f[^%w_]"
    for _, line in ipairs(lines) do
        local imports = line:match("^import%s+(.*)")
        if imports and imports:find(pat) then
            return
        end
    end

    local insert_at = 0
    for idx, line in ipairs(lines) do
        if line:match("^#") or line:match("^from%s+__future__%s+import") then
            insert_at = idx
        elseif not line:match("^%s*$") then
            break
        end
    end
    vim.api.nvim_buf_set_lines(0, insert_at, insert_at, false, { "import " .. module })

    local pos = event_args and event_args.expand_pos
    if pos and insert_at <= pos[1] then
        -- the mark has right_gravity=false, so it may not have moved with the
        -- inserted line; place it explicitly one row below its old position.
        vim.api.nvim_buf_set_extmark(0, require("luasnip.session").ns_id, pos[1] + 1, pos[2], {
            id = event_args.expand_pos_mark_id,
            right_gravity = false,
        })
    end
end

local function z3_ints(args)
    local text = args[1][1]
    local ret = ""
    local first = true
    for var in text:gmatch("%S+") do
        vim.print(var)
        if first then
            first = false
        else
            ret = ret .. ", "
        end
        ret = ret .. var
    end
    return ret
end

return {
    s("main", {
        t({ "def main():",
            "\tparser = argparse.ArgumentParser()",
            "\targs = parser.parse_args()",
            "\t"
        }),
        i(0),
        t({ "", "", [[if __name__ == "__main__":]], "    main()" }),
    }, {
        callbacks = {
            [-1] = {
                [events.pre_expand] = function(_, event_args)
                    ensure_import("argparse", event_args)
                end,
            },
        },
    }),
    s("smtmain", fmta([[
    from z3 import *

    s = Solver()
    s.set(auto_config=False, mbqi=False)

    <>

    print(s.check())
    ]], { i(0) })),
    s("forall", fmta([[ForAll([<>], <>, patterns=[<>])]], {
        i(1),
        i(2),
        i(3)
    })),
    s("ints", {
        f(z3_ints, { 1 }, { user_args = {} }),
        t(' = Ints("'),
        i(1, "var"),
        t('")'),
    }),
}
