local function install_paths(root)
    local file = require("file")
    if RUNTIME.osType:lower() == "windows" then
        return file.join_path(root, "bin", "blood.exe"),
            file.join_path(root, "share", "blood", "std-store", "sysroot.k2")
    end
    return file.join_path(root, "blood"), file.join_path(root, "std-store", "sysroot.k2")
end

local function smoke_test(binary, root, expected_version)
    local cmd = require("cmd")
    local command
    local options = {
        cwd = root,
        env = {
            BLOOD_TOOLCHAIN = "local",
            BLOOD_TOOLCHAIN_AUTO = "0",
        },
        timeout = 30,
    }

    if RUNTIME.osType:lower() == "windows" then
        command = '"%BLOOD_PLUGIN_BINARY%" --version'
        options.env.BLOOD_PLUGIN_BINARY = binary
    else
        command = '"$BLOOD_PLUGIN_BINARY" --version'
        options.env.BLOOD_PLUGIN_BINARY = binary
    end

    local ok, output = pcall(cmd.exec, command, options)
    if not ok then
        error("Installed Blood compiler failed its --version check: " .. tostring(output))
    end

    local actual_version = output:match("^blood%s+(%d+%.%d+%.%d+)")
    if actual_version ~= expected_version then
        error(
            "Installed Blood compiler reported version "
                .. (actual_version or "<unknown>")
                .. ", expected "
                .. expected_version
        )
    end
end

--- Validates the extracted Blood toolchain and checks that its compiler runs.
--- @param ctx PostInstallCtx
function PLUGIN:PostInstall(ctx)
    local file = require("file")
    local binary, sysroot = install_paths(ctx.rootPath)

    if not file.exists(binary) then
        error("Blood release archive is missing its compiler executable")
    end
    if not file.exists(sysroot) then
        error("Blood release archive is missing its std-store/sysroot.k2")
    end

    smoke_test(binary, ctx.rootPath, ctx.runtimeVersion:gsub("^v", ""))
end
