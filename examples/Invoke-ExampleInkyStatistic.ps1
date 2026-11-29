<#
.SYNOPSIS
    Basic examples for the Inky statistic functions

.DESCRIPTION
    Shows how to get a team's daily message counts by verdict, by reason, & by
    result category

    Assumes Add-InkyAPIKey (& optionally Add-InkyBaseURI) has already been run.
    See Invoke-ExampleInkyConnect.ps1

.PARAMETER TeamId
    The id of the team to get statistics for

.PARAMETER Days
    The number of days of statistics to get

.EXAMPLE
    .\Invoke-ExampleInkyStatistic.ps1 -TeamId 'leafcust' -Days 14

    Prints the last 14 days of statistics

.NOTES
    Read-only example. The statistics endpoints are Beta endpoints
    which may change without notice

.LINK
    https://docs.inkyphishfence.com/api
#>

#Requires -Version 5.1

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$TeamId,

    [Parameter()]
    [ValidateRange(1, 365)]
    [int]$Days = 30
)

Import-Module Celerium.Inky -ErrorAction Stop

$Since = (Get-Date).AddDays(-$Days)

(Get-InkyStatistic -TeamId $TeamId -Since $Since).days
(Get-InkyStatistic -TeamId $TeamId -Since $Since -ByReason).reasons
(Get-InkyStatistic -TeamId $TeamId -Since $Since -ByResultCategory).result_categories
