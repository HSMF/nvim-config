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

local function makefile(opts)
    return {
        t(opts.cc_var .. " := "),
        i(1, opts.cc),
        t({ "", opts.flags_var .. " := " }),
        i(2, opts.flags),
        t({ "", "LDFLAGS :=", "LDLIBS := " }),
        i(3),
        t({ "", "", "TARGET := " }),
        i(4, "main"),
        t({
            "",
            "SRC := $(wildcard *." .. opts.ext .. ")",
            "OBJ := $(SRC:." .. opts.ext .. "=.o)",
            "DEP := $(OBJ:.o=.d)",
            "",
            ".PHONY: all clean",
            "",
            "all: $(TARGET)",
            "",
            "$(TARGET): $(OBJ)",
            "\t$(" .. opts.cc_var .. ") $(" .. opts.flags_var .. ") -o $@ $^ $(LDFLAGS) $(LDLIBS)",
            "",
            "%.o: %." .. opts.ext,
            "\t$(" .. opts.cc_var .. ") $(" .. opts.flags_var .. ") -MMD -MP -c -o $@ $<",
            "",
            "clean:",
            "\trm -f $(TARGET) $(OBJ) $(DEP)",
            "",
            "-include $(DEP)",
        }),
        i(0),
    }
end

return {
    s(
        "makec",
        makefile({
            cc_var = "CC",
            cc = "gcc",
            flags_var = "CFLAGS",
            flags = "-Wall -Wextra -std=c17 -g -march=native",
            ext = "c",
        })
    ),
    s(
        "makecpp",
        makefile({
            cc_var = "CXX",
            cc = "g++",
            flags_var = "CXXFLAGS",
            flags = "-Wall -Wextra -std=c++20 -g -march=native",
            ext = "cpp",
        })
    ),
}
