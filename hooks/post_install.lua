function PLUGIN:PostInstall(ctx)
    local sdk = ctx.sdkInfo["kepler"]
    local dest = sdk.path
    local os_type = RUNTIME.osType:lower()

    if os_type == "windows" then
        local exe = dest .. "\\kepler-x64-setup.exe"
        local cmd = string.format(
            'powershell -NoProfile -Command "'
                .. "$dest = '%s'.TrimEnd('\\'); "
                .. "$exe = '%s'; "
                .. "if (-not (Test-Path -LiteralPath $exe)) { "
                .. "  $f = Get-ChildItem -LiteralPath $dest -File | Select-Object -First 1; "
                .. "  if ($f) { $exe = $f.FullName }; "
                .. "}; "
                .. "if (Test-Path -LiteralPath $exe) { "
                .. "  $tmp = Join-Path $env:TEMP ('kepler_' + [guid]::NewGuid().ToString('N')); "
                .. "  New-Item -ItemType Directory -Path $tmp | Out-Null; "
                .. "  tar.exe -xf $exe -C $tmp 2>$null; "
                .. "  $nested = Get-ChildItem -LiteralPath $tmp -Filter '*-full.nupkg' -Recurse | Select-Object -First 1; "
                .. "  if ($nested) { "
                .. "    $tmp2 = Join-Path $tmp 'unpacked'; New-Item -ItemType Directory -Path $tmp2 | Out-Null; "
                .. "    tar.exe -xf $nested.FullName -C $tmp2; "
                .. "    $net45 = Get-ChildItem -LiteralPath $tmp2 -Directory -Filter 'net45' -Recurse | Select-Object -First 1; "
                .. "    if ($net45) { Copy-Item -Path (Join-Path $net45.FullName '*') -Destination $dest -Recurse -Force }; "
                .. "  } else { "
                .. "    Start-Process -FilePath $exe -ArgumentList ('/S /D=' + $dest) -Wait; "
                .. "  }; "
                .. "  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue; "
                .. "  Remove-Item -LiteralPath $exe -Force -ErrorAction SilentlyContinue; "
                .. "}"
                .. '"',
            dest,
            exe
        )
        local ok = os.execute(cmd)
        if not ok then
            error("Failed to unpack Kepler into " .. dest)
        end
        return
    end

    if os_type == "darwin" then
        local arch = RUNTIME.archType == "arm64" and "arm64" or "x64"
        local dmg = dest .. "/kepler-" .. arch .. ".dmg"
        local cmd = string.format(
            'set -e; MNT=$(mktemp -d); '
                .. 'hdiutil attach "%s" -nobrowse -quiet -mountpoint "$MNT"; '
                .. 'APP=$(find "$MNT" -maxdepth 1 -name "*.app" | head -n 1); '
                .. 'cp -R "$APP" "%s/Kepler.app"; '
                .. 'hdiutil detach "$MNT" -quiet; rmdir "$MNT"; rm -f "%s"',
            dmg,
            dest,
            dmg
        )
        local ok = os.execute(cmd)
        if not ok then
            error("Failed to extract Kepler.app from DMG into " .. dest)
        end
        return
    end

    -- Linux: extract AppImage and expose a clean bin/kepler entrypoint
    local cmd = string.format(
        'set -e; cd "%s"; '
            .. 'APPIMG=$(find . -maxdepth 1 -type f | head -n 1); '
            .. 'if [ -n "$APPIMG" ]; then '
            .. '  chmod +x "$APPIMG"; '
            .. '  "$APPIMG" --appimage-extract >/dev/null; '
            .. '  rm -f "$APPIMG"; '
            .. '  mkdir -p bin; '
            .. '  ln -sf ../squashfs-root/AppRun bin/kepler; '
            .. 'fi',
        dest
    )
    local ok = os.execute(cmd)
    if not ok then
        error("Failed to unpack Kepler AppImage into " .. dest)
    end
end