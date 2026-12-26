local REPOSITORY = "anomalyco/blood"

local function normalize_arch(arch)
    arch = arch:lower()
    if arch == "amd64" or arch == "x86_64" or arch == "x64" then
        return "x86_64"
    end
    if arch == "arm64" or arch == "aarch64" then
        return "arm64"
    end
    return nil
end

local function artifact_for(version)
    local os_name = RUNTIME.osType:lower()
    local arch = normalize_arch(RUNTIME.archType)
    local target
    local extension = ".tar.gz"

    if (os_name == "darwin" or os_name == "macos") and arch == "arm64" then
        target = "macos-arm64"
    elseif os_name == "linux" and arch == "x86_64" then
        target = "linux-x86_64"
    elseif os_name == "linux" and arch == "arm64" then
        target = "linux-arm64"
    elseif os_name == "windows" and arch == "x86_64" then
        target = "windows-x86_64"
        extension = ".zip"
    else
        error(
            "Blood does not publish a toolchain for "
                .. RUNTIME.osType
                .. "/"
                .. RUNTIME.archType
                .. ". Supported targets: macOS arm64, Linux x86_64, Linux arm64, and Windows x86_64"
        )
    end

    return "blood-" .. version .. "-" .. target .. extension
end

local function release_asset(version, artifact)
    local http = require("http")
    local json = require("json")
    local api_url = "https://api.github.com/repos/" .. REPOSITORY .. "/releases/tags/v" .. version
    local resp, err = http.get({ url = api_url })

    if err ~= nil then
        error("Failed to fetch Blood release v" .. version .. ": " .. err)
    end
    if resp.status_code ~= 200 then
        error("GitHub API returned status " .. resp.status_code .. " for Blood v" .. version .. ": " .. resp.body)
    end

    local release = json.decode(resp.body)
    if release.draft then
        error("Blood v" .. version .. " is a draft release")
    end

    for _, asset in ipairs(release.assets or {}) do
        if asset.name == artifact then
            return asset
        end
    end

    error("Blood v" .. version .. " does not provide " .. artifact)
end

local function checksum_from_manifest(version, artifact)
    local http = require("http")
    local url = "https://github.com/" .. REPOSITORY .. "/releases/download/v" .. version .. "/SHA256SUMS.txt"
    local resp, err = http.get({ url = url })

    if err ~= nil then
        error("Failed to fetch checksums for Blood v" .. version .. ": " .. err)
    end
    if resp.status_code ~= 200 then
        error("Failed to fetch checksums for Blood v" .. version .. ": HTTP " .. resp.status_code)
    end

    for line in resp.body:gmatch("[^\r\n]+") do
        local digest, filename = line:match("^(%x+)%s+%*?(.-)%s*$")
        if filename ~= nil then
            filename = filename:gsub("^%./", "")
        end
        if filename == artifact and #digest == 64 then
            return digest:lower()
        end
    end

    error("SHA256SUMS.txt has no valid checksum for " .. artifact)
end

local function asset_checksum(asset, version, artifact)
    if type(asset.digest) == "string" then
        local digest = asset.digest:match("^sha256:(%x+)$")
        if digest ~= nil and #digest == 64 then
            return digest:lower()
        end
    end
    return checksum_from_manifest(version, artifact)
end

--- Selects and verifies the official Blood release archive for this platform.
--- @param ctx PreInstallCtx
--- @return PreInstallResult
function PLUGIN:PreInstall(ctx)
    local version = ctx.version:gsub("^v", "")
    if not version:match("^%d+%.%d+%.%d+$") then
        error("Invalid Blood version '" .. ctx.version .. "': expected X.Y.Z")
    end

    local artifact = artifact_for(version)
    local asset = release_asset(version, artifact)

    return {
        version = version,
        url = asset.browser_download_url,
        sha256 = asset_checksum(asset, version, artifact),
    }
end
