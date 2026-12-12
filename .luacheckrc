-- Standalone tests use Lua 5.1; WoW additions are scoped to addon directories.
std = "lua51"
jobs = 1
cache = false
codes = true
max_line_length = 120
self = false

include_files = { "CraftArmy/**/*.lua", "CraftArmy_Diagnostics/**/*.lua", "CraftArmy_GuideProbe/**/*.lua", "tests/**/*.lua" }
exclude_files = {
    "tests/vendor/**",
    "**/artifacts/**",
    "**/backups/**",
    "**/captures/**",
    "**/exports/**",
    "**/tmp/**",
    "**/dist/**",
    "**/WTF/**",
    "**/SavedVariables/**",
    "**/.git/**",
    "**/.opencode/**",
    "**/.cache/**",
    "**/__pycache__/**",
}

stds.craftarmy_wow = {
    read_globals = {
        CreateFrame = {},
        UIParent = { other_fields = true },
        SlashCmdList = {
            fields = {
                CRAFTARMY = {},
                CRAFTARMYDIAGNOSTICS = {},
                CRAFTARMYGUIDEPROBE = {},
            },
        },
    },
}

local host_globals = { "arg", "io", "os", "package", "require", "dofile", "loadfile", "debug" }
local profiles = {
    { "CraftArmy", "CraftArmyDB", "SLASH_CRAFTARMY1", "CRAFTARMY" },
    { "CraftArmy_Diagnostics", "CraftArmyDiagnosticsDB", "SLASH_CRAFTARMYDIAGNOSTICS1", "CRAFTARMYDIAGNOSTICS" },
    { "CraftArmy_GuideProbe", false, "SLASH_CRAFTARMYGUIDEPROBE1", "CRAFTARMYGUIDEPROBE" },
}

for _, profile in ipairs(profiles) do
    local root, saved, slash, registration = unpack(profile)
    local readable = { [slash] = {} }
    if saved then
        readable[saved] = { other_fields = true }
    end
    files[root] = {
        std = "lua51+craftarmy_wow",
        not_globals = host_globals,
        read_globals = readable,
    }

    local writable = {
        [slash] = { read_only = false },
        SlashCmdList = {
            read_only = true,
            fields = { [registration] = { read_only = false } },
        },
    }
    if saved then
        writable[saved] = { read_only = false, other_fields = true }
    end
    files[root .. "/Commands.lua"] = { globals = writable }
end
