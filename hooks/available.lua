local RELEASES_URL = "https://api.github.com/repos/anomalyco/blood/releases?per_page=100"

local function header(headers, name)
    for key, value in pairs(headers or {}) do
        if key:lower() == name then
            return value
        end
    end
    return nil
end

local function next_page(headers)
    local link = header(headers, "link")
    if link == nil then
        return nil
    end
    return link:match('<([^>]+)>;%s*rel="next"')
end

local function blood_version(tag)
    if type(tag) ~= "string" then
        return nil
    end

    local version = tag:gsub("^v", "")
    if version:match("^%d+%.%d+%.%d+$") then
        return version
    end
    return nil
end

--- Returns published Blood releases, newest first.
--- @param ctx AvailableCtx
--- @return AvailableVersion[]
function PLUGIN:Available(ctx)
    local http = require("http")
    local json = require("json")
    local result = {}
    --- @type string|nil
    local url = RELEASES_URL

    while url ~= nil do
        local resp, err = http.get({ url = url })
        if err ~= nil then
            error("Failed to fetch Blood releases: " .. err)
        end
        if resp.status_code ~= 200 then
            error("GitHub API returned status " .. resp.status_code .. ": " .. resp.body)
        end

        for _, release in ipairs(json.decode(resp.body)) do
            local version = blood_version(release.tag_name)
            if not release.draft and not release.prerelease and version ~= nil then
                table.insert(result, {
                    version = version,
                    created_at = release.published_at or release.created_at,
                })
            end
        end

        url = next_page(resp.headers)
    end

    return result
end
