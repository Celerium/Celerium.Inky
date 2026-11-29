<#
.SYNOPSIS
    Basic examples for the Inky message & statistic functions

.DESCRIPTION
    Shows how to search the messages INKY analyzed for a team & how to get a
    team's daily statistics

    Assumes Add-InkyAPIKey (& optionally Add-InkyBaseURI) has already been run.
    See Invoke-ExampleInkyConnect.ps1

.PARAMETER TeamId
    The id of the team (or organization node) to search

.EXAMPLE
    .\Invoke-ExampleInkyMessage.ps1 -TeamId 'leafcust'

    Prints dangerous messages from the last 7 days & the daily statistics

.NOTES
    Read-only example. The message & statistic endpoints are Beta endpoints
    which may change without notice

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

# Dangerous messages received in the last 7 days
Get-InkyMessage -TeamId $TeamId -ThreatLevel danger -Since (Get-Date).AddDays(-7) -Limit 25

# Every message sent to a mailbox with the full record of each message
Get-InkyMessage -TeamId $TeamId -Recipient 'jane@cust.com' -Detail -AllResults

# Daily counts by verdict, by reason, & by result category
Get-InkyStatistic -TeamId $TeamId -Since (Get-Date).AddDays(-30)
Get-InkyStatistic -TeamId $TeamId -ByReason
Get-InkyStatistic -TeamId $TeamId -ByResultCategory
