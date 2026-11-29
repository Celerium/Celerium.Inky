function Set-InkyVip {
<#
    .SYNOPSIS
        Changes an Inky VIP (protected name) entry on a team

    .DESCRIPTION
        The Set-InkyVip cmdlet changes an existing VIP entry on a team (PATCH)

        Only the properties supplied are sent and at least one of FirstName,
        LastName or Email is required

        Use New-InkyVip to add VIPs to a team

    .PARAMETER TeamId
        The id of the team the VIP is on

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the VIP entry to change

    .PARAMETER FirstName
        The protected first name

    .PARAMETER LastName
        The protected last name

    .PARAMETER Email
        The email address expected to accompany the name

    .EXAMPLE
        Set-InkyVip -TeamId 'leafcust' -EntryId 'abc123' -Email 'jane.d@cust.com'

        Changes only the email address of an existing VIP entry

    .EXAMPLE
        Set-InkyVip -TeamId 'leafcust' -EntryId 'abc123' -FirstName 'Janet' -LastName 'Doe' -WhatIf

        Shows what would happen without changing the VIP entry

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            PATCH /beta/teams/{team_id}/vips/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/VIPs/Set-InkyVip.html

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
        [string]$EntryId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FirstName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$LastName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$Email

    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $ParameterData  = $FunctionName + '_Data'       -replace '-','_'

        $BodyMap = @{
            FirstName   = 'first_name'
            LastName    = 'last_name'
            Email       = 'email'
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $TeamPath = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/vips"

        #Region     [ Data Construction ]

        $Data = @{}
        foreach ($Parameter in $BodyMap.Keys) {
            if ($PSBoundParameters.ContainsKey($Parameter)) { $Data[$BodyMap[$Parameter]] = $PSBoundParameters[$Parameter] }
        }

        if ($Data.Count -eq 0) {
            throw "[ $FunctionName ] - At least one of FirstName, LastName or Email must be supplied when changing a VIP"
        }

        $Method      = 'PATCH'
        $ResourceUri = "$TeamPath/$([System.Uri]::EscapeDataString($EntryId))"

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
