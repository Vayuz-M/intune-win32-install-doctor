<#
.SYNOPSIS
    Lists install-related entries from Intune Management Extension logs.
.DESCRIPTION
    Read-only. Makes no changes and no network calls.
    Matches keywords, so it can miss entries if Microsoft changes the log wording.
.EXAMPLE
    .\Get-ImeInstallEvents.ps1 -AppId '00000000-0000-0000-0000-000000000000'
#>
[CmdletBinding()]
param(
    [string]$LogFolder = 'C:\ProgramData\Microsoft\IntuneManagementExtension\Logs',
    [string]$AppId,
    [ValidateRange(1, 5000)]
    [int]$Last = 60
)

if (-not (Test-Path -LiteralPath $LogFolder -PathType Container)) {
    Write-Error "Log folder not found: $LogFolder"
    exit 1
}

$files = @(Get-ChildItem -LiteralPath $LogFolder -File |
    Where-Object { $_.Name -match '^(AppWorkload|AppActionProcessor|IntuneManagementExtension).*\.log$' })
if ($files.Count -eq 0) {
    Write-Error "No Intune Management Extension logs in: $LogFolder"
    exit 1
}

$entryPattern = '(?s)<!\[LOG\[(?<msg>.*?)\]LOG\]!><time="(?<time>\d+:\d+:\d+)[^"]*" date="(?<date>\d+-\d+-\d+)"'
$keywords = 'exitcode|exit code|applicationDetected|detection|not applicable|applicability|retry|fail|error|download'
$culture = [Globalization.CultureInfo]::InvariantCulture

$events = foreach ($file in $files) {
    # The agent keeps its log open, so allow shared read and write access.
    $stream = [IO.File]::Open($file.FullName, 'Open', 'Read', 'ReadWrite')
    try {
        $reader = New-Object IO.StreamReader($stream)
        $text = $reader.ReadToEnd()
    }
    finally {
        $stream.Dispose()
    }

    foreach ($entry in [regex]::Matches($text, $entryPattern)) {
        $message = $entry.Groups['msg'].Value.Trim()

        # Exit code lines often omit the app GUID, so they are always kept.
        $isExitCode = $message -match 'lpExitCode'
        if ($AppId -and -not $isExitCode -and $message -notmatch [regex]::Escape($AppId)) { continue }
        if ($message -notmatch $keywords) { continue }

        $stamp = '{0} {1}' -f $entry.Groups['date'].Value, $entry.Groups['time'].Value
        [pscustomobject]@{
            Time    = [datetime]::ParseExact($stamp, 'M-d-yyyy H:m:s', $culture)
            Log     = $file.Name
            Message = if ($message.Length -gt 400) { $message.Substring(0, 400) + '...' } else { $message }
        }
    }
}

if (-not $events) {
    Write-Warning 'No matching entries. Read AppWorkload.log directly around the failure time.'
    exit 0
}

if ($AppId) {
    Write-Warning 'Exit code lines may belong to other apps. Match them to this app by time.'
}

# Plain strings, so the output does not depend on the console width.
$events | Sort-Object Time | Select-Object -Last $Last | ForEach-Object {
    '{0:yyyy-MM-dd HH:mm:ss} [{1}] {2}' -f $_.Time, $_.Log, $_.Message
}
