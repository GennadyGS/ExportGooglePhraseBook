param (
    [Parameter(Mandatory=$true)] $spreadSheetId,
    [Parameter(Mandatory=$true)] $outputFilePath,
    [switch] ${what-if}
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot 'Common.ps1')

$exportGooglePhraseBookFromSpreadSheetAppPath =
    Join-Path $appPathRoot 'ExportGooglePhraseBookFromSpreadSheet'

$outputPath = Split-Path $outputFilePath -Parent
if (!(Test-Path $outputPath -PathType Container)) {
  New-Item $outputPath -ItemType Directory | Out-Null
}

if (!${what-if}) {
    $credentialFilePath = Join-Path $exportGooglePhraseBookFromSpreadSheetAppPath 'credential.json'
    $credential = Get-Content $credentialFilePath -Raw | ConvertFrom-Json
    Invoke-ExternalCommand dotnet run "--project" $googleDriveFileControlAppPath `
        "--" "-a" Share "-i" $spreadSheetId "-u" $credential.client_email
}

Invoke-ExternalCommand dotnet run "--project" $exportGooglePhraseBookFromSpreadSheetAppPath `
    "--" "-i" $spreadSheetId "-o" $outputFilePath
