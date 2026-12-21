<#
ACG Payer (Payout Desk) installer for Windows 10/11 (64-bit).

    irm https://acgshop.github.io/payer/install.ps1 | iex

Remove (the encrypted wallet and settings are kept):

    & ([scriptblock]::Create((irm https://acgshop.github.io/payer/install.ps1))) -Uninstall

Files fetched by PowerShell carry no "downloaded from the internet" mark, so Windows runs the installer without the
SmartScreen prompt; integrity comes from the SHA-256 pinned in this script, served from the same GitHub Pages site as
the instructions. Installs for the current user only: no administrator approval.
Environment: ACGPAY_DOWNLOAD_BASE (mirror of the release files; the SHA-256 is still enforced)
#>
[CmdletBinding()]
param([switch]$Uninstall, [switch]$NoLaunch)

& {
    Set-StrictMode -Version 3.0
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'

    $Version = '1.0.0'
    $Tag = 'payer-v1.0.0'
    $Repo = 'acgshop/acgshop.github.io'
    $Asset = 'ACG-Payer-1.0.0-Windows-x64-setup.exe'
    $Sha256 = '5a2e2cf13d5eee3d34cd146703ff29d90a9e697da522875782bedc4d7ddd113e'
    $AppName = 'ACG Payer'
    $UninstallKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\$AppName"
    $DataDir = Join-Path $env:APPDATA 'net.acgshop.payer'

    # display language first, then the regional format (English Windows set to a Chinese region reads Chinese)
    $lang = 'en'
    foreach ($c in @([System.Globalization.CultureInfo]::CurrentUICulture.Name, (Get-Culture).Name)) {
        if ($c -match '^zh-(TW|HK|MO)|^zh-Hant') { $lang = 'zh-TW'; break }
        if ($c -match '^zh') { $lang = 'zh-CN'; break }
        if ($c -match '^ja') { $lang = 'ja'; break }
    }
    # messages are UTF-8 JSON in base64 so this file stays ASCII however it is served
    $T = ([Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('ewogImVuIjogewogICJEb3dubG9hZGluZyI6ICJEb3dubG9hZGluZyBQYXlvdXQgRGVzayIsCiAgIlZlcmlmeWluZyI6ICJDaGVja2luZyB0aGUgZmlsZSBmaW5nZXJwcmludCIsCiAgIkluc3RhbGxpbmciOiAiSW5zdGFsbGluZyIsCiAgIkRvbmUiOiAiSW5zdGFsbGVkIiwKICAiTGF1bmNoZWQiOiAiUGF5b3V0IERlc2sgaXMgb3Blbi4iLAogICJVcGRhdGVIaW50IjogIldoZW4gYSBuZXcgdmVyc2lvbiBpcyBvdXQsIHJ1biB0aGUgc2FtZSBjb21tYW5kIGFnYWluIHRvIHVwZGF0ZTsgeW91ciB3YWxsZXQgYW5kIHNldHRpbmdzIHN0YXkuIiwKICAiVW5pbnN0YWxsaW5nIjogIlJlbW92aW5nIFBheW91dCBEZXNrIiwKICAiVW5pbnN0YWxsZWQiOiAiUmVtb3ZlZCIsCiAgIk5vdEluc3RhbGxlZCI6ICJQYXlvdXQgRGVzayBpcyBub3QgaW5zdGFsbGVkIiwKICAiRGF0YUtlcHQiOiAiVGhlIGVuY3J5cHRlZCB3YWxsZXQgYW5kIHNldHRpbmdzIGFyZSBrZXB0IGluOiIsCiAgIk9sZFdpbmRvd3MiOiAiV2luZG93cyAxMCBvciAxMSAoNjQtYml0KSBpcyByZXF1aXJlZCIsCiAgIkRvd25sb2FkRmFpbGVkIjogIkRvd25sb2FkIGZhaWxlZCIsCiAgIkJhZENoZWNrc3VtIjogIkZpbGUgZmluZ2VycHJpbnQgbWlzbWF0Y2gsIGluc3RhbGxhdGlvbiBzdG9wcGVkIiwKICAiSW5zdGFsbEZhaWxlZCI6ICJUaGUgaW5zdGFsbGVyIHN0b3BwZWQgd2l0aCBjb2RlIHswfSIsCiAgIlJldHJ5aW5nIjogIlRoZSBkb3dubG9hZCB3YXMgaW5jb21wbGV0ZSwgdHJ5aW5nIGFnYWlu4oCmIiwKICAiTWlycm9ySGludCI6ICJJZiBHaXRIdWIgaXMgc2xvdyBvbiB5b3VyIG5ldHdvcmssIHNldCBBQ0dQQVlfRE9XTkxPQURfQkFTRSB0byBhIG1pcnJvciBvZiB0aGUgcmVsZWFzZSBmaWxlcyAodGhlIGZpbmdlcnByaW50IGlzIHN0aWxsIGNoZWNrZWQpLiIKIH0sCiAiemgtVFciOiB7CiAgIkRvd25sb2FkaW5nIjogIuS4i+i8ieaJk+asvuWPsCIsCiAgIlZlcmlmeWluZyI6ICLmoLjlsI3mqpTmoYjmjIfntIsiLAogICJJbnN0YWxsaW5nIjogIuWuieijnSIsCiAgIkRvbmUiOiAi5a6J6KOd5a6M5oiQIiwKICAiTGF1bmNoZWQiOiAi5omT5qy+5Y+w5bey6ZaL5ZWf44CCIiwKICAiVXBkYXRlSGludCI6ICLmnInmlrDniYjmnKzmmYLvvIzph43mlrDln7fooYzlkIzkuIDooYzmjIfku6TljbPlj6/mm7TmlrDvvJvpjKLljIXoiIfoqK3lrprmnIPkv53nlZnjgIIiLAogICJVbmluc3RhbGxpbmciOiAi56e76Zmk5omT5qy+5Y+wIiwKICAiVW5pbnN0YWxsZWQiOiAi5bey56e76ZmkIiwKICAiTm90SW5zdGFsbGVkIjogIuaykuacieaJvuWIsOW3suWuieijneeahOaJk+asvuWPsCIsCiAgIkRhdGFLZXB0IjogIuWKoOWvhueahOmMouWMheiIh+ioreWumuS7jeS/neeVmeWcqO+8miIsCiAgIk9sZFdpbmRvd3MiOiAi6ZyA6KaBIFdpbmRvd3MgMTAg5oiWIDEx77yINjQg5L2N5YWD77yJIiwKICAiRG93bmxvYWRGYWlsZWQiOiAi5LiL6LyJ5aSx5pWXIiwKICAiQmFkQ2hlY2tzdW0iOiAi5qqU5qGI5oyH57SL5LiN56ym77yM5bey5Lit5q2i5a6J6KOdIiwKICAiSW5zdGFsbEZhaWxlZCI6ICLlronoo53nqIvlvI/ntZDmnZ/ku6PnorwgezB9IiwKICAiUmV0cnlpbmciOiAi5LiL6LyJ5LiN5a6M5pW077yM6YeN5paw5LiL6LyJ4oCmIiwKICAiTWlycm9ySGludCI6ICLoi6UgR2l0SHViIOWcqOS9oOeahOe2sui3r+W+iOaFou+8jOWPr+aKiiBBQ0dQQVlfRE9XTkxPQURfQkFTRSDoqK3ngrrnmbzkvYjmqpTmoYjnmoTpj6Hlg4/ntrLlnYDvvIjmqpTmoYjmjIfntIvku43mnIPmoLjlsI3vvInjgIIiCiB9LAogInpoLUNOIjogewogICJEb3dubG9hZGluZyI6ICLkuIvovb3miZPmrL7lj7AiLAogICJWZXJpZnlpbmciOiAi5qC45a+55paH5Lu25oyH57q5IiwKICAiSW5zdGFsbGluZyI6ICLlronoo4UiLAogICJEb25lIjogIuWuieijheWujOaIkCIsCiAgIkxhdW5jaGVkIjogIuaJk+asvuWPsOW3suaJk+W8gOOAgiIsCiAgIlVwZGF0ZUhpbnQiOiAi5pyJ5paw54mI5pys5pe277yM6YeN5paw6L+Q6KGM5ZCM5LiA6KGM5ZG95Luk5Y2z5Y+v5pu05paw77yb6ZKx5YyF5LiO6K6+572u5Lya5L+d55WZ44CCIiwKICAiVW5pbnN0YWxsaW5nIjogIuWNuOi9veaJk+asvuWPsCIsCiAgIlVuaW5zdGFsbGVkIjogIuW3suWNuOi9vSIsCiAgIk5vdEluc3RhbGxlZCI6ICLmsqHmnInmib7liLDlt7Llronoo4XnmoTmiZPmrL7lj7AiLAogICJEYXRhS2VwdCI6ICLliqDlr4bnmoTpkrHljIXkuI7orr7nva7ku43kv53nlZnlnKjvvJoiLAogICJPbGRXaW5kb3dzIjogIumcgOimgSBXaW5kb3dzIDEwIOaIliAxMe+8iDY0IOS9je+8iSIsCiAgIkRvd25sb2FkRmFpbGVkIjogIuS4i+i9veWksei0pSIsCiAgIkJhZENoZWNrc3VtIjogIuaWh+S7tuaMh+e6ueS4jeespu+8jOW3suS4reatouWuieijhSIsCiAgIkluc3RhbGxGYWlsZWQiOiAi5a6J6KOF56iL5bqP57uT5p2f5Luj56CBIHswfSIsCiAgIlJldHJ5aW5nIjogIuS4i+i9veS4jeWujOaVtO+8jOmHjeaWsOS4i+i9veKApiIsCiAgIk1pcnJvckhpbnQiOiAi6IulIEdpdEh1YiDlnKjkvaDnmoTnvZHnu5zlvojmhaLvvIzlj6/lsIYgQUNHUEFZX0RPV05MT0FEX0JBU0Ug6K6+5Li65Y+R5biD5paH5Lu255qE6ZWc5YOP5Zyw5Z2A77yI5paH5Lu25oyH57q55LuN5Lya5qC45a+577yJ44CCIgogfSwKICJqYSI6IHsKICAiRG93bmxvYWRpbmciOiAi6YCB6YeR44OH44K544Kv44KS44OA44Km44Oz44Ot44O844OJIiwKICAiVmVyaWZ5aW5nIjogIuODleOCoeOCpOODq+OBruaMh+e0i+OCkueiuuiqjSIsCiAgIkluc3RhbGxpbmciOiAi44Kk44Oz44K544OI44O844OrIiwKICAiRG9uZSI6ICLjgqTjg7Pjgrnjg4jjg7zjg6vlrozkuoYiLAogICJMYXVuY2hlZCI6ICLpgIHph5Hjg4fjgrnjgq/jgpLotbfli5XjgZfjgb7jgZfjgZ/jgIIiLAogICJVcGRhdGVIaW50IjogIuaWsOOBl+OBhOODkOODvOOCuOODp+ODs+OBjOWHuuOBn+OCieWQjOOBmOOCs+ODnuODs+ODieOCkuWGjeWun+ihjOOBmeOCi+OBqOabtOaWsOOBp+OBjeOBvuOBmeOAguOCpuOCqeODrOODg+ODiOOBqOioreWumuOBr+aui+OCiuOBvuOBmeOAgiIsCiAgIlVuaW5zdGFsbGluZyI6ICLpgIHph5Hjg4fjgrnjgq/jgpLjgqLjg7PjgqTjg7Pjgrnjg4jjg7zjg6siLAogICJVbmluc3RhbGxlZCI6ICLliYrpmaTjgZfjgb7jgZfjgZ8iLAogICJOb3RJbnN0YWxsZWQiOiAi44Kk44Oz44K544OI44O844Or44GV44KM44Gf6YCB6YeR44OH44K544Kv44GM6KaL44Gk44GL44KK44G+44Gb44KTIiwKICAiRGF0YUtlcHQiOiAi5pqX5Y+35YyW44GV44KM44Gf44Km44Kp44Os44OD44OI44Go6Kit5a6a44Gv44GT44GT44Gr5q6L44Gj44Gm44GE44G+44GZ77yaIiwKICAiT2xkV2luZG93cyI6ICJXaW5kb3dzIDEwIOOBvuOBn+OBryAxMe+8iDY0IOODk+ODg+ODiO+8ieOBjOW/heimgeOBp+OBmSIsCiAgIkRvd25sb2FkRmFpbGVkIjogIuODgOOCpuODs+ODreODvOODieOBq+WkseaVl+OBl+OBvuOBl+OBnyIsCiAgIkJhZENoZWNrc3VtIjogIuODleOCoeOCpOODq+OBruaMh+e0i+OBjOS4gOiHtOOBl+OBquOBhOOBn+OCgeS4reatouOBl+OBvuOBl+OBnyIsCiAgIkluc3RhbGxGYWlsZWQiOiAi44Kk44Oz44K544OI44O844Op44O844GM44Kz44O844OJIHswfSDjgafntYLkuobjgZfjgb7jgZfjgZ8iLAogICJSZXRyeWluZyI6ICLjg4Djgqbjg7Pjg63jg7zjg4njgYzkuI3lrozlhajjgarjgZ/jgoHlho3oqabooYzjgZfjgb7jgZnigKYiLAogICJNaXJyb3JIaW50IjogIkdpdEh1YiDjgYzpgYXjgYTloLTlkIjjga8gQUNHUEFZX0RPV05MT0FEX0JBU0Ug44Gr44Oq44Oq44O844K544OV44Kh44Kk44Or44Gu44Of44Op44O844KS6Kit5a6a44GX44Gm44GP44Gg44GV44GE77yI5oyH57SL44Gv5byV44GN57aa44GN56K66KqN44GV44KM44G+44GZ77yJ44CCIgogfQp9')) | ConvertFrom-Json).$lang

    function Title { Write-Host ''; Write-Host ([string][char]0x25C6 + ' ACG Payer') -ForegroundColor Blue; Write-Host '' }
    function Step([string]$s) { Write-Host ('  ' + [char]0x203A + ' ') -ForegroundColor Blue -NoNewline; Write-Host $s }
    function Done([string]$s) { Write-Host ''; Write-Host ('  ' + [char]0x2713 + ' ') -ForegroundColor Green -NoNewline; Write-Host $s }
    function Hint([string]$s) { Write-Host "    $s" -ForegroundColor DarkGray }
    function Fail([string]$s) { Write-Host ''; Write-Host ("  " + [char]0x2717 + " $s") -ForegroundColor Red; Write-Host ''; throw $s }

    function Get-Installed {
        if (-not (Test-Path $UninstallKey)) { return $null }
        $k = Get-ItemProperty $UninstallKey
        $exe = ''
        if ($k.PSObject.Properties['DisplayIcon']) { $exe = ($k.DisplayIcon -replace '"', '') -replace ',\d+$', '' }
        $un = ''
        if ($k.PSObject.Properties['UninstallString']) { $un = ($k.UninstallString -replace '"', '') -replace '\s+/.*$', '' }
        return [pscustomobject]@{ Exe = $exe; Uninstaller = $un }
    }
    function Stop-App([string]$Exe) {
        if (-not $Exe) { return }
        $p = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { try { $_.Path -eq $Exe } catch { $false } })
        foreach ($x in $p) { $null = $x.CloseMainWindow() }
        Start-Sleep -Milliseconds 800
        foreach ($x in $p) { if (-not $x.HasExited) { Stop-Process -Id $x.Id -Force -ErrorAction SilentlyContinue } }
    }

    Title
    if ($Uninstall) {
        Step $T.Uninstalling
        $i = Get-Installed
        if ($i -and $i.Uninstaller -and (Test-Path -LiteralPath $i.Uninstaller)) {
            Stop-App $i.Exe
            $u = Start-Process -FilePath $i.Uninstaller -ArgumentList '/S' -Wait -PassThru
            Done $T.Uninstalled
        }
        else { Done $T.NotInstalled }
        if (Test-Path -LiteralPath $DataDir) { Hint "$($T.DataKept) $DataDir" }
        return
    }

    if (-not [Environment]::Is64BitOperatingSystem -or [Environment]::OSVersion.Version.Major -lt 10) { Fail $T.OldWindows }
    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }

    $base = $env:ACGPAY_DOWNLOAD_BASE
    if (-not $base) { $base = "https://github.com/$Repo/releases/download/$Tag" }
    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('acg-payer-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    try {
        $file = Join-Path $tmp $Asset
        Step "$($T.Downloading) $Version"
        $ok = $false
        for ($n = 1; $n -le 3 -and -not $ok; $n++) {
            try { Invoke-WebRequest -Uri "$base/$Asset" -OutFile $file -UseBasicParsing } catch { if ($n -eq 3) { Fail "$($T.DownloadFailed): $base/$Asset`n    $($T.MirrorHint)" } ; continue }
            if ($n -eq 1) { Step $T.Verifying }
            $ok = ((Get-FileHash -Algorithm SHA256 -LiteralPath $file).Hash.ToLowerInvariant() -eq $Sha256)
            if (-not $ok) { if ($n -eq 3) { Fail $T.BadChecksum }; Hint $T.Retrying }
        }
        Step $T.Installing
        $before = Get-Installed
        if ($before) { Stop-App $before.Exe }
        Unblock-File -LiteralPath $file -ErrorAction SilentlyContinue
        $p = Start-Process -FilePath $file -ArgumentList '/S' -Wait -PassThru
        if ($p.ExitCode -ne 0) { Fail ($T.InstallFailed -f $p.ExitCode) }
        $i = Get-Installed
        Done "$($T.Done) $Version"
        if (-not $NoLaunch -and $i -and $i.Exe -and (Test-Path -LiteralPath $i.Exe)) {
            Start-Process -FilePath $i.Exe
            Hint $T.Launched
        }
        Hint $T.UpdateHint
    }
    finally {
        Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}
