function Remove-InkyAdmin {
<#
    .SYNOPSIS
        Removes an Inky console admin from a team

    .DESCRIPTION
        The Remove-InkyAdmin cmdlet removes an admin from a team

        The API returns no content when the admin is removed successfully

    .PARAMETER TeamId
        The id of the team to remove the admin from

        Accepts pipeline input by property name (team_id)

    .PARAMETER Email
        The email address of the admin to remove

    .EXAMPLE
        Remove-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com'

        Removes jane@cust.com from the team

    .EXAMPLE
        Remove-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -WhatIf

        Shows what would happen without removing the admin

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            DELETE /beta/teams/{team_id}/admins/{email}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Admins/Remove-InkyAdmin.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Delete', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true )]
        [ValidateNotNullOrEmpty()]
        [string]$Email
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/admins/$([System.Uri]::EscapeDataString($Email))"

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("DELETE $ResourceUri")) {
            return Invoke-InkyRequest -Method DELETE -ResourceURI $ResourceUri
        }

    }

    end {}

}
