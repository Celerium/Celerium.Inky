<############################################################################################
    LEGACY - WRITES DATA

    This example calls functions that change data in Inky (New-, Set-, Remove-). The change
    examples run with -WhatIf, remove -WhatIf only against a test account. Every write function
    uses a High ConfirmImpact & asks for confirmation unless -Confirm:$false is used
############################################################################################>

<#
.SYNOPSIS
    Basic examples for the Inky allow-list, block-list, & result type functions

.DESCRIPTION
    Shows how to list, add, change, & remove allow & block list rules

    The functions which change data support -WhatIf & -Confirm. The change examples
    below run with -WhatIf so nothing is changed unless -WhatIf is removed

    Assumes Add-InkyAPIKey (& optionally Add-InkyBaseURI) has already been run.
    See Invoke-ExampleInkyConnect.ps1

.PARAMETER TeamId
    The id of the team (or organization node) to work with

.EXAMPLE
    .\Invoke-ExampleInkyAllowBlockList.ps1 -TeamId 'leafcust'

    Lists the allow & block list rules of the team & previews adding, changing, & removing rules

.NOTES
    The allow & block list endpoints are Beta endpoints which may change without notice

    A rule written to an organization node applies to every team beneath it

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

# The verdicts & which criterion fields each verdict takes
(Get-InkyResultType).result_types | Select-Object -First 5

# Current rules (inherited rules from parent organization nodes are included by default)
(Get-InkyAllowList -TeamId $TeamId -AllResults).allow_list
(Get-InkyBlockList -TeamId $TeamId -Inherited $false -AllResults).block_list

# Preview adding allow-list rules
New-InkyAllowList -TeamId $TeamId -ResultType first_time_sender -Sender 'partner@vendor.com' -WhatIf
New-InkyAllowList -TeamId $TeamId -ResultType newly_registered_domain -Domain 'vendor.com' -IncludeSubdomains $true -WhatIf

# Preview adding a batch of block-list rules (up to 500)
$Rules = @(
    @{ result_type = 'blocked_sender'; from_domain = 'evil.example' }
    @{ result_type = 'blocked_sender'; from_email = 'bad@evil.example' }
)
New-InkyBlockList -TeamId $TeamId -Entry $Rules -WhatIf

# Preview disabling & removing a rule (the EntryId comes from the id property of a rule)
Set-InkyAllowList -TeamId $TeamId -EntryId 7 -Enabled $false -WhatIf
Remove-InkyBlockList -TeamId $TeamId -EntryId 9 -WhatIf
