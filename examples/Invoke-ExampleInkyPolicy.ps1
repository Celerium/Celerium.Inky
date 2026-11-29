<#
.SYNOPSIS
    Read-only examples for the Inky admin, VIP, allow list, & block list functions

.DESCRIPTION
    Shows how to review the console admins, VIPs, allow list, & block list of every team or of a
    single team, & how to count the entries per result type

    Assumes Add-InkyAPIKey (& optionally Add-InkyBaseURI) has already been run.
    See Invoke-ExampleInkyConnect.ps1

    The examples which change these lists are in the Legacy folder

.PARAMETER TeamId
    The id of a team to review

    When it is not defined only the estate wide lists are shown

.EXAMPLE
    .\Invoke-ExampleInkyPolicy.ps1

    Shows the admins, VIPs, allow list, & block list entries of every team

.EXAMPLE
    .\Invoke-ExampleInkyPolicy.ps1 -TeamId 'leafcust'

    Also shows the entries of a single team

.NOTES
    Read-only example. No data is changed

    The admin, VIP, allow list, & block list endpoints are Beta endpoints which may change without notice

.LINK
    https://docs.inkyphishfence.com/api
#>

#Requires -Version 5.1

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$TeamId
)

Import-Module Celerium.Inky -ErrorAction Stop

# The result types used by the allow & block lists
(Get-InkyResultType).result_types | Select-Object -First 10

# Console admins, VIPs, allow & block list entries across the estate (follows the pagination cursor)
$Admins     = (Get-InkyAdmin -AllResults).admins
$Vips       = (Get-InkyVip -AllResults).vips
$AllowList  = (Get-InkyAllowList -AllResults).allow_list
$BlockList  = (Get-InkyBlockList -AllResults).block_list

[PSCustomObject]@{
    Admins      = @($Admins).Count
    Vips        = @($Vips).Count
    AllowList   = @($AllowList).Count
    BlockList   = @($BlockList).Count
}

# Allow & block list entries per result type
$AllowList | Group-Object -Property result_type | Select-Object -Property Count, Name
$BlockList | Group-Object -Property result_type | Select-Object -Property Count, Name

# The same lists for a single team
if ($TeamId) {
    (Get-InkyAdmin -TeamId $TeamId -AllResults).admins
    (Get-InkyVip -TeamId $TeamId -AllResults).vips
    (Get-InkyAllowList -TeamId $TeamId -AllResults).allow_list
    (Get-InkyBlockList -TeamId $TeamId -AllResults).block_list
}
