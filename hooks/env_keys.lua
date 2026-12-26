--- Activates the installed Blood toolchain.
--- @param ctx EnvKeysCtx
--- @return EnvKey[]
function PLUGIN:EnvKeys(ctx)
    local file = require("file")
    local binary_dir = ctx.path
    if RUNTIME.osType:lower() == "windows" then
        binary_dir = file.join_path(ctx.path, "bin")
    end

    return {
        {
            key = "PATH",
            value = binary_dir,
        },
        {
            -- Keep Blood's own dispatcher from replacing mise's selected version
            -- with a toolchain installed under ~/.blood.
            key = "BLOOD_TOOLCHAIN",
            value = "local",
        },
    }
end
