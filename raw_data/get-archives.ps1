<#
  get-archives.ps1  -  Download PDFs from the City of Green Bay Archive Center.

  List every archive on the site (to find the budget one's AMID number):
      .\get-archives.ps1 -List

  Download one or more archives (folder is created for each):
      .\get-archives.ps1 -Amid 38
      .\get-archives.ps1 -Amid 38,12

  Files that are already downloaded are skipped, so it is safe to run again.
#>
param(
    [int[]]$Amid = @(38),
    [string]$Out = ".",
    [switch]$List,
    [switch]$Flat      # put every file straight into -Out, no subfolders
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$base = "https://www.greenbaywi.gov"

function Strip([string]$html) {
    $t = [regex]::Replace($html, '<[^>]+>', '')
    $t = [System.Net.WebUtility]::HtmlDecode($t)
    return ($t -replace '\s+', ' ').Trim()
}

function SafeName([string]$name) {
    $n = $name -replace '\(PDF\)', '' -replace '[\\/:*?"<>|]', '-'
    $n = ($n -replace '\s+', ' ').Trim(' ', '-', '.')
    if (-not $n) { $n = "file" }
    return $n
}

# ---- List mode: show every archive module and its AMID ----
if ($List) {
    $page = Invoke-WebRequest "$base/Archive.aspx" -UseBasicParsing
    $rx = [regex]'(?is)<a[^>]+href="[^"]*Archive\.aspx\?AMID=(\d+)[^"]*"[^>]*>(.*?)</a>'
    $seen = @{}
    foreach ($m in $rx.Matches($page.Content)) {
        $id = $m.Groups[1].Value
        $name = Strip $m.Groups[2].Value
        if ($name -and -not $seen.ContainsKey($id)) {
            $seen[$id] = $true
            "{0,5}  {1}" -f $id, $name
        }
    }
    return
}

# ---- Download mode ----
foreach ($id in $Amid) {
    $url = "$base/Archive.aspx?AMID=$id"
    Write-Host "`nReading $url" -ForegroundColor Cyan
    $page = Invoke-WebRequest $url -UseBasicParsing

    # Archive title becomes the folder name
    $title = "archive-$id"
    $tm = [regex]::Match($page.Content, '(?is)<title>(.*?)</title>')
    if ($tm.Success) {
        $t = Strip $tm.Groups[1].Value
        $t = ($t -split '\s[\u2022|-]\s')[-1]   # drop "Archive Center •" style prefixes
        if ($t) { $title = SafeName $t }
    }
    $dir = if ($Flat) { $Out } else { Join-Path $Out $title }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null

    $rx = [regex]'(?is)<a[^>]+href="([^"]*Archive\.aspx\?ADID=(\d+))"[^>]*>(.*?)</a>'
    $items = @{}
    foreach ($m in $rx.Matches($page.Content)) {
        $adid = $m.Groups[2].Value
        $name = Strip $m.Groups[3].Value
        if ($name -and -not $items.ContainsKey($adid)) { $items[$adid] = $name }
    }
    Write-Host ("Found {0} files -> {1}" -f $items.Count, $dir)

    $ok = 0; $skip = 0; $fail = 0
    foreach ($adid in $items.Keys) {
        $file = Join-Path $dir ((SafeName $items[$adid]) + ".pdf")
        if (Test-Path $file) { $skip++; continue }
        try {
            Invoke-WebRequest "$base/Archive.aspx?ADID=$adid" -UseBasicParsing -OutFile $file
            Write-Host "  got  $(Split-Path $file -Leaf)"
            $ok++
            Start-Sleep -Milliseconds 700   # be polite to the city's server
        } catch {
            Write-Host "  FAIL $($items[$adid]): $($_.Exception.Message)" -ForegroundColor Yellow
            $fail++
        }
    }
    Write-Host ("Done: {0} downloaded, {1} already had, {2} failed" -f $ok, $skip, $fail) -ForegroundColor Green
}
