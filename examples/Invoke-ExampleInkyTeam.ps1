<#
.SYNOPSIS
    Basic examples for the Inky team functions

.DESCRIPTION
    Shows how to list teams, get a single team, & pipe teams into other functions

    Assumes Add-InkyAPIKey (& optionally Add-InkyBaseURI) has already been run.
    See Invoke-ExampleInkyConnect.ps1

.EXAMPLE
    .\Invoke-ExampleInkyTeam.ps1

    Lists every team visible to the API key

.NOTES
    Read-only example. No data is changed

.LINK
    https://docs.inkyphishfence.com/api
#>

#Requires -Version 5.1

[CmdletBinding()]
param ()

Import-Module Celerium.Inky -ErrorAction Stop

# Every team the API key can see (follows the pagination cursor)
$Teams = Get-InkyTeam -AllResults
$Teams.teams | Select-Object team_id, kind, team_label, disabled

# A single team
$TeamId = $Teams.teams | Select-Object -First 1 -ExpandProperty team_id
Get-InkyTeam -TeamId $TeamId

# Team objects can be piped into any function with a TeamId parameter
$Teams.teams | Select-Object -First 1 | Get-InkyAdmin
