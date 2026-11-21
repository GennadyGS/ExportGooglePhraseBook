[System.Diagnostics.CodeAnalysis.SuppressMessageAttribute(
    'PSUseDeclaredVarsMoreThanAssignments', 'googleDriveFileControlAppPath',
    Justification = 'Used by scripts that dot-source this file.')]
param()

$appPathRoot = Join-Path $PSScriptRoot '..\src'
$googleDriveFileControlAppPath = Join-Path $appPathRoot 'GoogleDriveFileControl'

function Invoke-ExternalCommand {
    param(
        [Parameter(Mandatory=$true, Position=0)]
        [string]$Command,

        [Parameter(ValueFromRemainingArguments=$true)]
        [string[]]$Arguments
    )

    & $Command @Arguments
    if ($LastExitCode -ne 0) {
        throw "Command '$Command' failed with exit code $LastExitCode"
    }
}
