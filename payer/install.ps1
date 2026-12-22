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

    $Version = '1.1.5'
    $Tag = 'payer-v1.1.5'
    $Repo = 'acgshop/acgshop.github.io'
    $Asset = 'ACG-Payer-1.1.5-Windows-x64-setup.exe'
    $Sha256 = '06a2db91ce971749925c9518fcbb3249196782ea4bfb782e7ebc2e868f19aa8c'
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
    $T = ([Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('ewogImVuIjogewogICJEb3dubG9hZGluZyI6ICJEb3dubG9hZGluZyBQYXlvdXQgRGVzayIsCiAgIlZlcmlmeWluZyI6ICJDaGVja2luZyB0aGUgZmlsZSBmaW5nZXJwcmludCIsCiAgIkluc3RhbGxpbmciOiAiSW5zdGFsbGluZyIsCiAgIkRvbmUiOiAiSW5zdGFsbGVkIiwKICAiTGF1bmNoZWQiOiAiUGF5b3V0IERlc2sgaXMgb3Blbi4iLAogICJVcGRhdGVIaW50IjogIldoZW4gYSBuZXcgdmVyc2lvbiBpcyBvdXQsIHJ1biB0aGUgc2FtZSBjb21tYW5kIGFnYWluIHRvIHVwZGF0ZTsgeW91ciB3YWxsZXQgYW5kIHNldHRpbmdzIHN0YXkuIiwKICAiVW5pbnN0YWxsaW5nIjogIlJlbW92aW5nIFBheW91dCBEZXNrIiwKICAiVW5pbnN0YWxsZWQiOiAiUmVtb3ZlZCIsCiAgIk5vdEluc3RhbGxlZCI6ICJQYXlvdXQgRGVzayBpcyBub3QgaW5zdGFsbGVkIiwKICAiRGF0YUtlcHQiOiAiVGhlIGVuY3J5cHRlZCB3YWxsZXQgYW5kIHNldHRpbmdzIGFyZSBrZXB0IGluOiIsCiAgIk9sZFdpbmRvd3MiOiAiV2luZG93cyAxMCBvciAxMSAoNjQtYml0KSBpcyByZXF1aXJlZCIsCiAgIkRvd25sb2FkRmFpbGVkIjogIkRvd25sb2FkIGZhaWxlZCIsCiAgIkJhZENoZWNrc3VtIjogIkZpbGUgZmluZ2VycHJpbnQgbWlzbWF0Y2gsIGluc3RhbGxhdGlvbiBzdG9wcGVkIiwKICAiSW5zdGFsbEZhaWxlZCI6ICJUaGUgaW5zdGFsbGVyIHN0b3BwZWQgd2l0aCBjb2RlIHswfSIsCiAgIlJldHJ5aW5nIjogIlRoZSBkb3dubG9hZCB3YXMgaW5jb21wbGV0ZSwgdHJ5aW5nIGFnYWlu4oCmIiwKICAiTWlycm9ySGludCI6ICJJZiBHaXRIdWIgaXMgc2xvdyBvbiB5b3VyIG5ldHdvcmssIHNldCBBQ0dQQVlfRE9XTkxPQURfQkFTRSB0byBhIG1pcnJvciBvZiB0aGUgcmVsZWFzZSBmaWxlcyAodGhlIGZpbmdlcnByaW50IGlzIHN0aWxsIGNoZWNrZWQpLiIsCiAgIlN0aWxsUnVubmluZyI6ICJQYXlvdXQgRGVzayBpcyBzdGlsbCBydW5uaW5nIChpdCBtYXkgYmUgcGF5aW5nKS4gUXVpdCBpdCBpbiB0aGUgYXBwLCB0aGVuIHJ1biB0aGlzIGNvbW1hbmQgYWdhaW4uIiwKICAiVW5pbnN0YWxsRmFpbGVkIjogIlRoZSB1bmluc3RhbGxlciBlbmRlZCB3aXRoIGNvZGUgezB9IgogfSwKICJ6aC1UVyI6IHsKICAiRG93bmxvYWRpbmciOiAi5LiL6LyJ5omT5qy+5Y+wIiwKICAiVmVyaWZ5aW5nIjogIuaguOWwjeaqlOahiOaMh+e0iyIsCiAgIkluc3RhbGxpbmciOiAi5a6J6KOdIiwKICAiRG9uZSI6ICLlronoo53lrozmiJAiLAogICJMYXVuY2hlZCI6ICLmiZPmrL7lj7Dlt7LplovllZ/jgIIiLAogICJVcGRhdGVIaW50IjogIuacieaWsOeJiOacrOaZgu+8jOmHjeaWsOWft+ihjOWQjOS4gOihjOaMh+S7pOWNs+WPr+abtOaWsO+8m+mMouWMheiIh+ioreWumuacg+S/neeVmeOAgiIsCiAgIlVuaW5zdGFsbGluZyI6ICLnp7vpmaTmiZPmrL7lj7AiLAogICJVbmluc3RhbGxlZCI6ICLlt7Lnp7vpmaQiLAogICJOb3RJbnN0YWxsZWQiOiAi5rKS5pyJ5om+5Yiw5bey5a6J6KOd55qE5omT5qy+5Y+wIiwKICAiRGF0YUtlcHQiOiAi5Yqg5a+G55qE6Yyi5YyF6IiH6Kit5a6a5LuN5L+d55WZ5Zyo77yaIiwKICAiT2xkV2luZG93cyI6ICLpnIDopoEgV2luZG93cyAxMCDmiJYgMTHvvIg2NCDkvY3lhYPvvIkiLAogICJEb3dubG9hZEZhaWxlZCI6ICLkuIvovInlpLHmlZciLAogICJCYWRDaGVja3N1bSI6ICLmqpTmoYjmjIfntIvkuI3nrKbvvIzlt7LkuK3mraLlronoo50iLAogICJJbnN0YWxsRmFpbGVkIjogIuWuieijneeoi+W8j+e1kOadn+S7o+eivCB7MH0iLAogICJSZXRyeWluZyI6ICLkuIvovInkuI3lrozmlbTvvIzph43mlrDkuIvovInigKYiLAogICJNaXJyb3JIaW50IjogIuiLpSBHaXRIdWIg5Zyo5L2g55qE57ay6Lev5b6I5oWi77yM5Y+v5oqKIEFDR1BBWV9ET1dOTE9BRF9CQVNFIOioreeCuueZvOS9iOaqlOahiOeahOmPoeWDj+e2suWdgO+8iOaqlOahiOaMh+e0i+S7jeacg+aguOWwje+8ieOAgiIsCiAgIlN0aWxsUnVubmluZyI6ICLmiZPmrL7lj7DpgoTlnKjln7fooYzvvIjlj6/og73mraPlnKjmiZPmrL7vvInvvIzoq4vlhYjlnKggQXBwIOijoee1kOadn+Wug++8jOWGjemHjeaWsOWft+ihjOmAmeihjOaMh+S7pOOAgiIsCiAgIlVuaW5zdGFsbEZhaWxlZCI6ICLnp7vpmaTnqIvlvI/ntZDmnZ/ku6PnorwgezB9IgogfSwKICJ6aC1DTiI6IHsKICAiRG93bmxvYWRpbmciOiAi5LiL6L295omT5qy+5Y+wIiwKICAiVmVyaWZ5aW5nIjogIuaguOWvueaWh+S7tuaMh+e6uSIsCiAgIkluc3RhbGxpbmciOiAi5a6J6KOFIiwKICAiRG9uZSI6ICLlronoo4XlrozmiJAiLAogICJMYXVuY2hlZCI6ICLmiZPmrL7lj7Dlt7LmiZPlvIDjgIIiLAogICJVcGRhdGVIaW50IjogIuacieaWsOeJiOacrOaXtu+8jOmHjeaWsOi/kOihjOWQjOS4gOihjOWRveS7pOWNs+WPr+abtOaWsO+8m+mSseWMheS4juiuvue9ruS8muS/neeVmeOAgiIsCiAgIlVuaW5zdGFsbGluZyI6ICLljbjovb3miZPmrL7lj7AiLAogICJVbmluc3RhbGxlZCI6ICLlt7Lljbjovb0iLAogICJOb3RJbnN0YWxsZWQiOiAi5rKh5pyJ5om+5Yiw5bey5a6J6KOF55qE5omT5qy+5Y+wIiwKICAiRGF0YUtlcHQiOiAi5Yqg5a+G55qE6ZKx5YyF5LiO6K6+572u5LuN5L+d55WZ5Zyo77yaIiwKICAiT2xkV2luZG93cyI6ICLpnIDopoEgV2luZG93cyAxMCDmiJYgMTHvvIg2NCDkvY3vvIkiLAogICJEb3dubG9hZEZhaWxlZCI6ICLkuIvovb3lpLHotKUiLAogICJCYWRDaGVja3N1bSI6ICLmlofku7bmjIfnurnkuI3nrKbvvIzlt7LkuK3mraLlronoo4UiLAogICJJbnN0YWxsRmFpbGVkIjogIuWuieijheeoi+W6j+e7k+adn+S7o+eggSB7MH0iLAogICJSZXRyeWluZyI6ICLkuIvovb3kuI3lrozmlbTvvIzph43mlrDkuIvovb3igKYiLAogICJNaXJyb3JIaW50IjogIuiLpSBHaXRIdWIg5Zyo5L2g55qE572R57uc5b6I5oWi77yM5Y+v5bCGIEFDR1BBWV9ET1dOTE9BRF9CQVNFIOiuvuS4uuWPkeW4g+aWh+S7tueahOmVnOWDj+WcsOWdgO+8iOaWh+S7tuaMh+e6ueS7jeS8muaguOWvue+8ieOAgiIsCiAgIlN0aWxsUnVubmluZyI6ICLmiZPmrL7lj7Dov5jlnKjov5DooYzvvIjlj6/og73mraPlnKjmiZPmrL7vvInvvIzor7flhYjlnKggQXBwIOmHjOmAgOWHuu+8jOWGjemHjeaWsOi/kOihjOi/meihjOWRveS7pOOAgiIsCiAgIlVuaW5zdGFsbEZhaWxlZCI6ICLljbjovb3nqIvluo/nu5PmnZ/ku6PnoIEgezB9IgogfSwKICJqYSI6IHsKICAiRG93bmxvYWRpbmciOiAi6YCB6YeR44OH44K544Kv44KS44OA44Km44Oz44Ot44O844OJIiwKICAiVmVyaWZ5aW5nIjogIuODleOCoeOCpOODq+OBruaMh+e0i+OCkueiuuiqjSIsCiAgIkluc3RhbGxpbmciOiAi44Kk44Oz44K544OI44O844OrIiwKICAiRG9uZSI6ICLjgqTjg7Pjgrnjg4jjg7zjg6vlrozkuoYiLAogICJMYXVuY2hlZCI6ICLpgIHph5Hjg4fjgrnjgq/jgpLotbfli5XjgZfjgb7jgZfjgZ/jgIIiLAogICJVcGRhdGVIaW50IjogIuaWsOOBl+OBhOODkOODvOOCuOODp+ODs+OBjOWHuuOBn+OCieWQjOOBmOOCs+ODnuODs+ODieOCkuWGjeWun+ihjOOBmeOCi+OBqOabtOaWsOOBp+OBjeOBvuOBmeOAguOCpuOCqeODrOODg+ODiOOBqOioreWumuOBr+aui+OCiuOBvuOBmeOAgiIsCiAgIlVuaW5zdGFsbGluZyI6ICLpgIHph5Hjg4fjgrnjgq/jgpLjgqLjg7PjgqTjg7Pjgrnjg4jjg7zjg6siLAogICJVbmluc3RhbGxlZCI6ICLliYrpmaTjgZfjgb7jgZfjgZ8iLAogICJOb3RJbnN0YWxsZWQiOiAi44Kk44Oz44K544OI44O844Or44GV44KM44Gf6YCB6YeR44OH44K544Kv44GM6KaL44Gk44GL44KK44G+44Gb44KTIiwKICAiRGF0YUtlcHQiOiAi5pqX5Y+35YyW44GV44KM44Gf44Km44Kp44Os44OD44OI44Go6Kit5a6a44Gv44GT44GT44Gr5q6L44Gj44Gm44GE44G+44GZ77yaIiwKICAiT2xkV2luZG93cyI6ICJXaW5kb3dzIDEwIOOBvuOBn+OBryAxMe+8iDY0IOODk+ODg+ODiO+8ieOBjOW/heimgeOBp+OBmSIsCiAgIkRvd25sb2FkRmFpbGVkIjogIuODgOOCpuODs+ODreODvOODieOBq+WkseaVl+OBl+OBvuOBl+OBnyIsCiAgIkJhZENoZWNrc3VtIjogIuODleOCoeOCpOODq+OBruaMh+e0i+OBjOS4gOiHtOOBl+OBquOBhOOBn+OCgeS4reatouOBl+OBvuOBl+OBnyIsCiAgIkluc3RhbGxGYWlsZWQiOiAi44Kk44Oz44K544OI44O844Op44O844GM44Kz44O844OJIHswfSDjgafntYLkuobjgZfjgb7jgZfjgZ8iLAogICJSZXRyeWluZyI6ICLjg4Djgqbjg7Pjg63jg7zjg4njgYzkuI3lrozlhajjgarjgZ/jgoHlho3oqabooYzjgZfjgb7jgZnigKYiLAogICJNaXJyb3JIaW50IjogIkdpdEh1YiDjgYzpgYXjgYTloLTlkIjjga8gQUNHUEFZX0RPV05MT0FEX0JBU0Ug44Gr44Oq44Oq44O844K544OV44Kh44Kk44Or44Gu44Of44Op44O844KS6Kit5a6a44GX44Gm44GP44Gg44GV44GE77yI5oyH57SL44Gv5byV44GN57aa44GN56K66KqN44GV44KM44G+44GZ77yJ44CCIiwKICAiU3RpbGxSdW5uaW5nIjogIumAgemHkeODh+OCueOCr+OBjOOBvuOBoOWLleOBhOOBpuOBhOOBvuOBme+8iOmAgemHkeS4reOBi+OCguOBl+OCjOOBvuOBm+OCk++8ieOAgkFwcCDjgpLntYLkuobjgZfjgabjgYvjgonjgIHjgoLjgYbkuIDluqbjgZPjga7jgrPjg57jg7Pjg4njgpLlrp/ooYzjgZfjgabjgY/jgaDjgZXjgYTjgIIiLAogICJVbmluc3RhbGxGYWlsZWQiOiAi44Ki44Oz44Kk44Oz44K544OI44O844Op44O844Gu57WC5LqG44Kz44O844OJIHswfSIKIH0KfQ==')) | ConvertFrom-Json).$lang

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
    # Asks the app to close and waits for it; never kills it, which could stop it in the middle of a payment. While it pays
    # by itself it answers the first request with a question and the second by closing, so the request is repeated.
    # Of a minimised app Windows names some helper window as the main one, which ignores all this: starting the app a
    # second time only brings back the window of the first.
    function Stop-App([string]$Exe) {
        if (-not $Exe) { return }
        $until = (Get-Date).AddSeconds(45)
        $p = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { try { $_.Path -eq $Exe } catch { $false } })
        $raised = $false
        foreach ($x in $p) {
            while (-not $x.HasExited) {
                if ((Get-Date) -gt $until) { Fail $T.StillRunning }
                try {
                    $x.Refresh()
                    if (-not $raised -and $x.MainWindowTitle -ne $AppName) {
                        $raised = $true
                        Start-Process -FilePath $Exe
                        Start-Sleep -Seconds 1
                        continue
                    }
                    $null = $x.CloseMainWindow()
                } catch { }
                $null = $x.WaitForExit(2000)
            }
        }
    }

    Title
    if ($Uninstall) {
        Step $T.Uninstalling
        $i = Get-Installed
        if ($i -and $i.Uninstaller -and (Test-Path -LiteralPath $i.Uninstaller)) {
            Stop-App $i.Exe
            $u = Start-Process -FilePath $i.Uninstaller -ArgumentList '/S' -Wait -PassThru
            if ($u.ExitCode -ne 0) { Fail ($T.UninstallFailed -f $u.ExitCode) }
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
