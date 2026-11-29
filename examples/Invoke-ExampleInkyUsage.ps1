<#
.SYNOPSIS
    Basic examples for the Inky usage functions

.DESCRIPTION
    Shows how to get the current billable usage & the usage history

    Assumes Add-InkyAPIKey (& optionally Add-InkyBaseURI) has already been run.
    See Invoke-ExampleInkyConnect.ps1

.EXAMPLE
    .\Invoke-ExampleInkyUsage.ps1

    Prints the current usage & the last 30 days of usage

.NOTES
    Read-only example. No data is changed

.LINK
    https://docs.inkyphishfence.com/api
#>

#Requires -Version 5.1

[CmdletBinding()]
param ()

Import-Module Celerium.Inky -ErrorAction Stop

# Current usage broken down by team
$Usage = Get-InkyUsage -AllResults
$Usage.summary
$Usage.teams | Select-Object -First 10

# Last 7 snapshot days
(Get-InkyUsageHistory -Days 7).daily_totals

# An explicit date range (inclusive)
Get-InkyUsageHistory -StartDate (Get-Date).AddDays(-14) -EndDate (Get-Date) -AllResults
