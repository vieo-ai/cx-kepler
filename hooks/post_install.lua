function PLUGIN:PostInstall(ctx)
    local sdk = ctx.sdkInfo["kepler"]
    local dest = sdk.path
    local os_type = RUNTIME.osType:lower()

    if os_type == "windows" then
        local cmd = string.format(
            'powershell -NoProfile -Command "'
                .. "$dest = '%s'; "
                .. "$pkg = Get-ChildItem -LiteralPath $dest | Where-Object { $_.Extension -in '.nupkg','.exe' } | Select-Object -First 1; "
                .. 'if ($pkg) { '
                .. "  $tmp = Join-Path $env:TEMP ('kepler_' + [guid]::NewGuid().ToString('N')); "
                .. '  New-Item -ItemType Directory -Path $tmp | Out-Null; '
                .. '  tar.exe -xf $pkg.FullName -C $tmp 2>$null; '
                .. "  $nested = Get-ChildItem -LiteralPath $tmp -Filter '*-full.nupkg' | Select-Object -First 1; "
                .. '  if ($nested) { '
                .. "    $tmp2 = Join-Path $tmp 'unpacked'; New-Item -ItemType Directory -Path $tmp2 | Out-Null; "
                .. '    tar.exe -xf $nested.FullName -C $tmp2; '
                .. '    $tmp = $tmp2; '
                .. '  }; '
                .. "  $net45 = Join-Path $tmp 'lib\\net45'; "
                .. "  if (Test-Path $net45) { Copy-Item -Path (Join-Path $net45 '*') -Destination $dest -Recurse -Force } "
                .. '  else { '
                .. '    $env:LOCALAPPDATA = $dest; '
                .. "    Start-Process -FilePath $pkg.FullName -ArgumentList '--silent' -Wait; "
                .. '  }; '
                .. '  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue; '
                .. '  Remove-Item -LiteralPath $pkg.FullName -Force -ErrorAction SilentlyContinue; '
                .. '}"',
            dest
        )
        local ok = os.execute(cmd)
        if not ok then
            error("Failed to install Kepler into " .. dest)
        end
        return
    end

    if os_type == "darwin" then
        local cmd = string.format(
            'set -e; DMG=$(ls "%s"/*.dmg | head -n 1); MNT=$(mktemp -d); '
                .. 'hdiutil attach "$DMG" -nobrowse -quiet -mountpoint "$MNT"; '
                .. 'cp -R "$MNT/Kepler.app" "%s/"; '
                .. 'hdiutil detach "$MNT" -quiet; rmdir "$MNT"; rm -f "$DMG"',
            dest,
            dest
        )
        local ok = os.execute(cmd)
        if not ok then
            error("Failed to extract Kepler.app from DMG into " .. dest)
        end
        return
    end

    local cmd = string.format(
        'set -e; APPIMG=$(ls "%s"/*.AppImage 2>/dev/null | head -n 1 || true); '
            .. 'if [ -n "$APPIMG" ]; then '
            .. '  chmod +x "$APPIMG"; '
            .. '  cd "%s" && "$APPIMG" --appimage-extract >/dev/null; '
            .. '  rm -f "$APPIMG"; '
            .. 'fi',
        dest,
        dest
    )
    local ok = os.execute(cmd)
    if not ok then
        error("Failed to unpack Kepler AppImage into " .. dest)
    end
end