function Set-InkyAdmin {
<#
    .SYNOPSIS
        Changes the role of an Inky console admin on a team

    .DESCRIPTION
        The Set-InkyAdmin cmdlet changes the role of an existing admin on a team (PATCH)

        An admin holds exactly one primary console role on a team. The new role replaces
        the current role. Whether the API key may grant a role at a team depends on the
        scope of the key. super_admin can only be granted at teams below the scope root
        of the key

        Use New-InkyAdmin to add an admin to a team

    .PARAMETER TeamId
        The id of the team the admin is on

        Accepts pipeline input by property name (team_id)

    .PARAMETER Email
        The email address of the admin

    .PARAMETER Role
        The console role to grant

        Allowed Values:
            viewer
            analyst
            policy_admin
            super_admin

    .EXAMPLE
        Set-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role policy_admin

        Changes the role of the existing admin to policy_admin

    .EXAMPLE
        Set-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role viewer -WhatIf

        Shows what would happen without changing the role

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            PATCH /beta/teams/{team_id}/admins/{email}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Admins/Set-InkyAdmin.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Modify', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$Email,

        [Parameter( Mandatory = $true, ParameterSetName = 'Modify' )]
        [ValidateSet('viewer', 'analyst', 'policy_admin', 'super_admin')]
        [string]$Role
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $ParameterData      = $FunctionName + '_Data'            -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Method         = 'PATCH'
        $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/admins/$([System.Uri]::EscapeDataString($Email))"

        #Region     [ Data Construction ]

        $Data = @{ roles = @($Role) }

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
