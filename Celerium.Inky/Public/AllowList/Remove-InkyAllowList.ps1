function Remove-InkyAllowList {
<#
    .SYNOPSIS
        Removes an Inky allow-list entry from a team

    .DESCRIPTION
        The Remove-InkyAllowList cmdlet removes a single allow-list rule from a team

        The API returns no content when the entry is removed successfully

    .PARAMETER TeamId
        The id of the team to remove the allow-list entry from

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the allow-list entry to remove

    .EXAMPLE
        Remove-InkyAllowList -TeamId 'leafcust' -EntryId 'abc123'

        Removes the allow-list entry from the team

    .EXAMPLE
        Remove-InkyAllowList -TeamId 'leafcust' -EntryId 'abc123' -WhatIf

        Shows what would happen without removing the allow-list entry

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            DELETE /beta/teams/{team_id}/allow_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/AllowList/Remove-InkyAllowList.html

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

        $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/allow_list/$([System.Uri]::EscapeDataString($EntryId))"

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("DELETE $ResourceUri")) {
            return Invoke-InkyRequest -Method DELETE -ResourceURI $ResourceUri
        }

    }

    end {}

}
