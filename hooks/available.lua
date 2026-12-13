local http = require("http")

function PLUGIN:Available(ctx)
    local override = os.getenv("KEPLER_VERSION")
    if override and override ~= "" then
        return { { version = override:gsub("^v", "") } }
    end

    local resp, err = http.get({ url = "https://www.gitkraken.com/kepler/download" })
    if err ~= nil then
        error("Failed to query Kepler download page: " .. err)
    end
    if resp.status_code ~= 200 then
        error("Kepler download endpoint returned status " .. resp.status_code)
    end

    local seen = {}
    local versions = {}
    for ver in resp.body:gmatch("[Kk]epler[^%d\"']*(%d+%.%d+%.%d+)") do
        if not seen[ver] then
            seen[ver] = true
            table.insert(versions, { version = ver })
        end
    end

    if #versions == 0 then
        table.insert(versions, { version = "0.25.0" })
    end

    return versions
end