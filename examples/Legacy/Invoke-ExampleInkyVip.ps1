<############################################################################################
    LEGACY - WRITES DATA

    This example calls functions that change data in Inky (New-, Set-, Remove-). The change
    examples run with -WhatIf, remove -WhatIf only against a test account. Every write function
    uses a High ConfirmImpact & asks for confirmation unless -Confirm:$false is used
############################################################################################>

<#
.SYNOPSIS
    Basic examples for the Inky VIP functions

.DESCRIPTION
    Shows how to list a team's VIPs, & how to add, bulk add, change, & remove VIPs

    The functions which change data support -WhatIf & -Confirm. The change examples
    below run with -WhatIf so nothing is changed unless -WhatIf is removed

    Assumes Add-InkyAPIKey (& optionally Add-InkyBaseURI) has already been run.
    See Invoke-ExampleInkyConnect.ps1

.PARAMETER TeamId
    The id of the team to work with

.EXAMPLE
    .\Invoke-ExampleInkyVip.ps1 -TeamId 'leafcust'

    Lists the VIPs of the team & previews adding, changing, & removing VIPs

.NOTES
    The VIP endpoints are Beta endpoints which may change without notice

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

# VIPs across the estate & on a single team
(Get-InkyVip -AllResults).vips | Select-Object -First 10
(Get-InkyVip -TeamId $TeamId -AllResults).vips

# Preview adding one VIP & a batch of VIPs (up to 500)
New-InkyVip -TeamId $TeamId -FirstName 'Jane' -LastName 'Doe' -Email 'jane@cust.com' -WhatIf

$Vips = @(
    @{ first_name = 'John'; last_name = 'Smith'; email = 'john@cust.com' }
    @{ first_name = 'Mary'; last_name = 'Jones'; email = 'mary@cust.com' }
)
New-InkyVip -TeamId $TeamId -Vip $Vips -WhatIf

# Preview changing & removing a VIP (the EntryId comes from the id property of a VIP)
Set-InkyVip -TeamId $TeamId -EntryId 42 -Email 'jane.doe@cust.com' -WhatIf
Remove-InkyVip -TeamId $TeamId -EntryId 42 -WhatIf
