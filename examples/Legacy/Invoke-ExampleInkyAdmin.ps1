<############################################################################################
    LEGACY - WRITES DATA

    This example calls functions that change data in Inky (New-, Set-, Remove-). The change
    examples run with -WhatIf, remove -WhatIf only against a test account. Every write function
    uses a High ConfirmImpact & asks for confirmation unless -Confirm:$false is used
############################################################################################>

<#
.SYNOPSIS
    Basic examples for the Inky admin functions

.DESCRIPTION
    Shows how to list admins, & how to add, change, & remove an admin on a team

    The functions which change data support -WhatIf & -Confirm. The change examples
    below run with -WhatIf so nothing is changed unless -WhatIf is removed

    Assumes Add-InkyAPIKey (& optionally Add-InkyBaseURI) has already been run.
    See Invoke-ExampleInkyConnect.ps1

.PARAMETER TeamId
    The id of the team to work with

.PARAMETER Email
    The email address of the admin to add, change, & remove

.EXAMPLE
    .\Invoke-ExampleInkyAdmin.ps1 -TeamId 'leafcust' -Email 'jane@cust.com'

    Lists admins & previews adding, changing, & removing jane@cust.com

.NOTES
    The admin endpoints are Beta endpoints which may change without notice

.LINK
    https://docs.inkyphishfence.com/api
#>

#Requires -Version 5.1

[CmdletBinding()]
param (
    [Parameter(Mandatory = $true)]
    [string]$TeamId,

    [Parameter(Mandatory = $true)]
    [string]$Email
)

Import-Module Celerium.Inky -ErrorAction Stop

# Admins across the estate & on a single team
(Get-InkyAdmin -AllResults).admins | Select-Object -First 10
(Get-InkyAdmin -TeamId $TeamId).admins

# Preview adding, changing, & removing an admin
New-InkyAdmin -TeamId $TeamId -Email $Email -Role analyst -WhatIf
Set-InkyAdmin -TeamId $TeamId -Email $Email -Role policy_admin -WhatIf
Remove-InkyAdmin -TeamId $TeamId -Email $Email -WhatIf
