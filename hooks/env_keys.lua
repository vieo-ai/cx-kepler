function PLUGIN:EnvKeys(ctx)
    local mainPath = ctx.path
    local os_type = RUNTIME.osType:lower()

    if os_type == "darwin" then
        return {
            { key = "KEPLER_HOME", value = mainPath },
            { key = "PATH", value = mainPath .. "/Kepler.app/Contents/MacOS" },
        }
    end

    if os_type == "linux" then
        return {
            { key = "KEPLER_HOME", value = mainPath },
            { key = "PATH", value = mainPath .. "/squashfs-root" },
        }
    end

    return {
        { key = "KEPLER_HOME", value = mainPath },
        { key = "PATH", value = mainPath },
    }
end