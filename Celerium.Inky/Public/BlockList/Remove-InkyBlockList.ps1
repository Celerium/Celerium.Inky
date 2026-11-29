function Remove-InkyBlockList {
<#
    .SYNOPSIS
        Removes an Inky block-list entry from a team

    .DESCRIPTION
        The Remove-InkyBlockList cmdlet removes a single block-list rule from a team

        The API returns no content when the entry is removed successfully

    .PARAMETER TeamId
        The id of the team to remove the block-list entry from

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the block-list entry to remove

    .EXAMPLE
        Remove-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123'

        Removes the block-list entry from the team

    .EXAMPLE
        Remove-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123' -WhatIf

        Shows what would happen without removing the block-list entry

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            DELETE /beta/teams/{team_id}/block_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/BlockList/Remove-InkyBlockList.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Delete', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Delete' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Delete' )]
        [ValidateNotNullOrEmpty()]
        [string]$EntryId
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/block_list/$([System.Uri]::EscapeDataString($EntryId))"

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("DELETE $ResourceUri")) {
            return Invoke-InkyRequest -Method DELETE -ResourceURI $ResourceUri
        }

    }

    end {}

}
