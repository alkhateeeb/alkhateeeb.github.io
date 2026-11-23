# Cache-busting: run this BEFORE every upload/push to GitHub.
# It adds/updates ?v=<timestamp> on every local CSS/JS link in all HTML pages,
# so browsers download the new files instead of using their cached copies.
#
# Usage (from the project folder):  powershell -ExecutionPolicy Bypass -File .\bump-version.ps1

$version = Get-Date -Format 'yyyyMMddHHmm'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$pattern = '((?:src|href)="[^"]*assets/[^"?]+\.(?:css|js))(?:\?v=[^"]*)?"'

Get-ChildItem -Path $PSScriptRoot -Recurse -Filter *.html | ForEach-Object {
    $text = [System.IO.File]::ReadAllText($_.FullName)
    $new  = [regex]::Replace($text, $pattern, ('$1?v=' + $version + '"'))
    if ($new -ne $text) {
        [System.IO.File]::WriteAllText($_.FullName, $new, $utf8NoBom)
        Write-Host "Updated $($_.FullName)"
    }
}
Write-Host "Asset version set to $version"
