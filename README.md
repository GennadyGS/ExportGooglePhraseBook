# Export Google Phrasebook

## Repository layout

- [ExportGooglePhraseBook.slnx](ExportGooglePhraseBook.slnx): solution entry point.
- [src](src): .NET libraries, command-line applications, and browser extension.
- [scripts](scripts): export, spreadsheet deletion, and custom URL protocol scripts.
- [.editorconfig](.editorconfig): analyzer severities for source and tests.
- [Directory.Build.props](Directory.Build.props) and [Directory.Packages.props](Directory.Packages.props): repository-wide build settings and centrally managed package versions.

Install .NET SDK 10.0.404 or a newer .NET 10 SDK. [global.json](global.json) keeps builds on .NET 10 even when .NET 11 is installed. Build from the repository root:

```powershell
dotnet build .\ExportGooglePhraseBook.slnx --configuration Release
```

The browser extension output is generated under `src\ExportGooglePhraseBookExtension\bin\Release\<target-framework>\browserextension`. Build output, local configuration, and credentials are ignored by Git.

## Code analysis

This repository owns its analyzer policy and can be built independently of its consumers. [.editorconfig](.editorconfig) aligns with the synchronization application's Sonar and .NET rule severities. Builds use the SDK's .NET 10 recommended analysis baseline, Sonar C# analyzers, and threading analyzers; the separate .NET analyzer package, Menees suite, and legacy ruleset/settings files have been removed.

Sonar line-length (`S103`) and method-length (`S138`) warnings remain build blockers because warnings are treated as errors. Magic numbers (`S109`) and selected performance/style checks are suggestions. Disposal and cancellation-token checks remain build-blocking warnings. `CA2007` await guidance is advisory for libraries only, and the existing Blazor `BL0016` exception is retained for the extension.

With PowerShell 7 or later, install the pinned analyzer and run the same check used by [CI](.github/workflows/code-analysis.yml):

```powershell
Install-Module PSScriptAnalyzer -RequiredVersion 1.24.0 -Scope CurrentUser
.\scripts\Test-CodeAnalysis.ps1
```

[PSScriptAnalyzerSettings.psd1](PSScriptAnalyzerSettings.psd1) uses the same warnings/errors policy as the synchronization application while preserving existing script entry-point contracts. Analysis does not execute the export or protocol-registration scripts, access credentials, or call Google. Formatting verification remains deferred until a baseline is established.

## Browser extension troubleshooting

WebAssembly Hot Reload is disabled in the [extension project](src/ExportGooglePhraseBookExtension/ExportGooglePhraseBookExtension.csproj). Its Manifest V3 background service worker has no DOM, and the Blazor browser-extension DOM proxy incorrectly handles the Hot Reload module's browser-refresh script lookup, logging `Unexpected selector script[src*='aspnetcore-browser-refresh']`.

Clean and rebuild the extension once to remove stale Hot Reload artifacts:

```powershell
dotnet clean .\src\ExportGooglePhraseBookExtension\ExportGooglePhraseBookExtension.csproj --configuration Debug
dotnet build .\src\ExportGooglePhraseBookExtension\ExportGooglePhraseBookExtension.csproj --configuration Debug
```

Reload the unpacked extension from the matching `browserextension` output directory in your browser's extension management page and clear the previously recorded errors. Debug builds remain available, but applying code changes requires rebuilding and reloading the extension.

If a tab has no content-script listener (for example, an already-open tab after an extension reload or a page-load timing race), tab messaging now injects the content script and retries once. Injection requires host access to `translate.google.com` and `docs.google.com`; allow that access when loading the updated extension. Repeated injection does not register duplicate listeners. Other messaging errors, injection failures, and failed retries remain visible instead of being suppressed.

Run the browser messaging tests without launching a browser or contacting Google:

```powershell
node --test .\tests\browser-extension-messaging.test.cjs
```

## Configuration

1. Generate `credential.json` (service account key) and put it in [src/ExportGooglePhraseBookFromSpreadSheet](src/ExportGooglePhraseBookFromSpreadSheet):
   - Go to <https://console.cloud.google.com/iam-admin/serviceaccounts>, select the project.
   - Pick the service account (or create one) -> Actions (⋮) -> Manage keys -> Add key -> Create new key -> JSON.
   - Download the file, rename it to `credential.json`, and place it in the folder above.
2. Generate `client_secret.json` (OAuth client) and put it in [src/GoogleDriveFileControl](src/GoogleDriveFileControl):
   - Go to <https://console.cloud.google.com/apis/credentials>, select the project.
   - Ensure the Google Drive API is enabled (APIs & Services -> Library -> Google Drive API -> Enable).
   - Configure the OAuth consent screen if not already done (add your account as a test user if in "Testing" mode).
   - Create Credentials -> OAuth client ID -> Application type: Desktop app -> Create.
   - Download the JSON, rename it to `client_secret.json`, and place it in the folder above.

Both files contain secrets and must never be committed to source control (already covered by `.gitignore`).

## Running scripts

Export a spreadsheet from the repository root:

```powershell
.\scripts\ExportGooglePhrasebook.ps1 -spreadSheetId '<spreadsheet-id>' -outputFilePath '.\Output\GooglePhrasebook.json'
```

Pass `-what-if` to [ExportGooglePhrasebook.ps1](scripts/ExportGooglePhrasebook.ps1) to export an already-shared spreadsheet without changing its sharing permissions. The local export and build output are still written. [DeleteSpreadSheet.ps1](scripts/DeleteSpreadSheet.ps1) also accepts `-what-if` and skips deletion.

To register the custom URL protocol, run:

```powershell
.\scripts\CustomUrlProtocol\RegisterCustomUrlProtocol.ps1
```

After updating from the old layout, move existing local credentials from `src\src\<project>` to `src\<project>` and rerun protocol registration to replace the stored script path. The URL handler still writes to the repository-root `Output` directory. Consumers must update project references and script invocations to the new paths, and replace imports of the removed analyzer targets with their own analyzer policy.
