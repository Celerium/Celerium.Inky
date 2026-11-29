<############################################################################################
    LEGACY - WRITES DATA

    This example calls functions that change data in Inky (New-, Set-, Remove-). The change
    examples run with -WhatIf, remove -WhatIf only against a test account. Every write function
    uses a High ConfirmImpact & asks for confirmation unless -Confirm:$false is used
############################################################################################>

<#
.SYNOPSIS
    Basic examples for the Inky reported mail functions

.DESCRIPTION
    Shows how to list the mail users reported & how to render verdicts

    The functions which change data support -WhatIf & -Confirm. The change examples
    below run with -WhatIf so nothing is changed unless -WhatIf is removed

    Assumes Add-InkyAPIKey (& optionally Add-InkyBaseURI) has already been run.
    See Invoke-ExampleInkyConnect.ps1

.PARAMETER TeamId
    The id of the team to work with

.EXAMPLE
    .\Invoke-ExampleInkyReportedMail.ps1 -TeamId 'leafcust'

    Lists the team's reported mail & previews rendering verdicts

.NOTES
    The reported mail endpoints are Beta endpoints which may change without notice

    Remediation affects mailboxes. Review the -WhatIf output before removing -WhatIf

.LINK
    https://docs.inkyphishfence.com/api
#>

#Requires -Version 5.1

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$TeamId
)

Import-Module Celerium.Inky -ErrorAction Stop

# High severity reports across the estate in the last 7 days
Get-InkyReportedMail -Severity high -CreatedSince (Get-Date).AddDays(-7) -AllResults

# A team's reported mail & a single record
$Records = (Get-InkyReportedMail -TeamId $TeamId -AllResults).records
$Record  = $Records | Select-Object -First 1
if (-not $Record) { return }

Get-InkyReportedMail -TeamId $TeamId -RecordId $Record.id

# Preview rendering a verdict for the whole record (safe, spam, or phish)
New-InkyReportedMail -TeamId $TeamId -RecordId $Record.id -Verdict phish -WhatIf

# Preview rendering verdicts in bulk across the estate (up to 200 targets)
New-InkyReportedMail -Target @(@{ RecordId = $Record.id }) -Verdict spam -WhatIf
New-InkyReportedMail -Target @(@{ RecordId = $Record.id }) -Dismiss -WhatIf

# Item level actions & user report reviews (ItemId, ActionId, & ReportId come from the record)
# Get-InkyReportedMailAction -TeamId $TeamId -RecordId $Record.id -ItemId $ItemId
# New-InkyReportedMailAction -TeamId $TeamId -RecordId $Record.id -ItemId $ItemId -ActionId $ActionId -WhatIf
# New-InkyReportedMailReport -TeamId $TeamId -RecordId $Record.id -ItemId $ItemId -ReportId $ReportId -Status confirmed -WhatIf
