function PLUGIN:PreInstall(ctx)
    local clean_version = tostring(ctx.version or "latest"):gsub("^v", "")
    local override = os.getenv("KEPLER_DOWNLOAD_URL")
    if override and override ~= "" then
        return {
            version = clean_version,
            url = override,
            note = string.format("Seeding Kepler ADE (%s) from mirror...", clean_version),
        }
    end

    local os_type = RUNTIME.osType:lower()
    local arch = RUNTIME.archType == "arm64" and "arm64" or "x64"
    local url

    if os_type == "windows" then
        url = "https://kepler.gitkraken.com/kepler-x64-setup.exe"
    elseif os_type == "darwin" then
        if arch == "arm64" then
            url = "https://kepler.gitkraken.com/kepler-arm64.dmg"
        else
            url = "https://kepler.gitkraken.com/kepler-x64.dmg"
        end
    else
        url = "https://kepler.gitkraken.com/kepler-x64.AppImage"
    end

    return {
        version = clean_version,
        url = url,
        note = string.format("Seeding Kepler ADE (%s)...", clean_version),
    }
end