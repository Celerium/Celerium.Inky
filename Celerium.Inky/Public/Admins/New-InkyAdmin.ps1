function New-InkyAdmin {
<#
    .SYNOPSIS
        Adds an Inky console admin to a team

    .DESCRIPTION
        The New-InkyAdmin cmdlet adds an admin to a team (POST)

        An admin holds exactly one primary console role on a team. Whether the API key
        may grant a role at a team depends on the scope of the key. super_admin can only
        be granted at teams below the scope root of the key

        Use Set-InkyAdmin to change the role of an existing admin

    .PARAMETER TeamId
        The id of the team to add the admin to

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
        New-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role analyst

        Adds jane@cust.com to the team as an analyst

    .EXAMPLE
        New-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role viewer -WhatIf

        Shows what would happen without adding the admin

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            POST  /beta/teams/{team_id}/admins

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Admins/New-InkyAdmin.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$Email,

        [Parameter( Mandatory = $true, ParameterSetName = 'Create' )]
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

        $Method         = 'POST'
        $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/admins"

        #Region     [ Data Construction ]

        $Data = @{
            principal   = @{ type = 'email'; email = $Email }
            roles       = @($Role)
        }

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
