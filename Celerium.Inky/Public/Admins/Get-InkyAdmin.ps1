function Get-InkyAdmin {
<#
    .SYNOPSIS
        Gets Inky console admins

    .DESCRIPTION
        The Get-InkyAdmin cmdlet gets who holds console roles across the estate,
        on a specific team, or the role of a single admin on a team

        Returns the raw API response. The admins are found in the admins property

    .PARAMETER TeamId
        The id of the team to get admins for

        Accepts pipeline input by property name (team_id)

    .PARAMETER Email
        The email address of the admin

        When used with a TeamId the single admin on that team is returned,
        otherwise the estate wide list is filtered to the email address

    .PARAMETER Inherited
        Include admins inherited from parent organization nodes

        The API default is true

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N items

        Allowed Value: 1-999

        Default value: 50

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyAdmin

        Gets the first 50 admins across the estate

    .EXAMPLE
        Get-InkyAdmin -Email 'jane@cust.com' -AllResults

        Gets every role held by the defined email address across the estate

    .EXAMPLE
        Get-InkyAdmin -TeamId 'leafcust'

        Gets the admins of a team including those inherited from parent nodes

    .EXAMPLE
        Get-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Inherited $false

        Gets a single admin on a team ignoring inherited roles

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            GET /beta/admins
            GET /beta/teams/{team_id}/admins
            GET /beta/teams/{team_id}/admins/{email}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Admins/Get-InkyAdmin.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamList' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamEntry' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'TeamEntry' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Email,

        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamEntry' )]
        [bool]$Inherited,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateRange(1, 999)]
        [int]$Limit,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'Index'     { $ResourceUri = '/beta/admins' }
            'TeamList'  { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/admins" }
            'TeamEntry' { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/admins/$([System.Uri]::EscapeDataString($Email))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -eq 'Index' -and $Email) { $UriParameters['email'] = $Email }

        if ($PSBoundParameters.ContainsKey('Inherited')) { $UriParameters['inherited'] = $Inherited }

        if ($PSCmdlet.ParameterSetName -ne 'TeamEntry') {
            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 999 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'admins'

    }

    end {}

}
