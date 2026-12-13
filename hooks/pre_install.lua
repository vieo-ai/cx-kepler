local http = require("http")

local function resolve_kepler_url(version, os_type, arch)
    local override = os.getenv("KEPLER_DOWNLOAD_URL")
    if override and override ~= "" then
        return override
    end

    local resp, err = http.get({ url = "https://www.gitkraken.com/kepler/download" })
    if err == nil and resp.status_code == 200 then
        local patterns = {}
        if os_type == "windows" then
            patterns = {
                "https://[^\"'%s]+windows[^\"'%s]+%.nupkg",
                "https://[^\"'%s]+win32[^\"'%s]+%.exe",
                "https://[^\"'%s]+Kepler[^\"'%s]+%.exe",
            }
        elseif os_type == "darwin" then
            if arch == "arm64" then
                patterns = { "https://[^\"'%s]+arm64[^\"'%s]+%.dmg", "https://[^\"'%s]+Kepler[^\"'%s]+%.dmg" }
            else
                patterns = { "https://[^\"'%s]+x64[^\"'%s]+%.dmg", "https://[^\"'%s]+Kepler[^\"'%s]+%.dmg" }
            end
        else
            if arch == "arm64" then
                patterns = {
                    "https://[^\"'%s]+arm64[^\"'%s]+%.AppImage",
                    "https://[^\"'%s]+aarch64[^\"'%s]+%.AppImage",
                }
            else
                patterns = {
                    "https://[^\"'%s]+x86_64[^\"'%s]+%.AppImage",
                    "https://[^\"'%s]+amd64[^\"'%s]+%.AppImage",
                    "https://[^\"'%s]+Kepler[^\"'%s]+%.AppImage",
                }
            end
        end

        for _, pat in ipairs(patterns) do
            local match = resp.body:match(pat)
            if match then
                return match
            end
        end
    end

    if os_type == "windows" then
        return "https://api.gitkraken.dev/kepler/releases/production/windows/"
            .. arch
            .. "/"
            .. version
            .. "/kepler-"
            .. version
            .. "-full.nupkg"
    elseif os_type == "darwin" then
        return "https://api.gitkraken.dev/kepler/releases/production/darwin/"
            .. arch
            .. "/"
            .. version
            .. "/Kepler-"
            .. version
            .. "-"
            .. arch
            .. ".dmg"
    end

    local linux_arch = arch == "arm64" and "arm64" or "x86_64"
    return "https://api.gitkraken.dev/kepler/releases/production/linux/"
        .. linux_arch
        .. "/"
        .. version
        .. "/Kepler-"
        .. version
        .. "-"
        .. linux_arch
        .. ".AppImage"
end

function PLUGIN:PreInstall(ctx)
    local version = tostring(ctx.version):gsub("^v", "")
    local os_type = RUNTIME.osType:lower()
    local arch = RUNTIME.archType == "arm64" and "arm64" or "x64"

    return {
        version = version,
        url = resolve_kepler_url(version, os_type, arch),
    }
end