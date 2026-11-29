param (
    [Parameter(Mandatory=$true)] $spreadSheetId,
    [switch] ${what-if}
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot 'Common.ps1')

if (!${what-if}) {
    Invoke-ExternalCommand dotnet run "--project" $googleDriveFileControlAppPath `
        "--no-build" `
        "--" "-a" Delete "-i" $spreadSheetId
}
