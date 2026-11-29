function Get-InkyTeam {
<#
    .SYNOPSIS
        Gets Inky teams

    .DESCRIPTION
        The Get-InkyTeam cmdlet gets the teams (customers & organization nodes) which
        are visible to the API key, or the details of a specific team

        Returns the raw API response. The teams are found in the teams property
        when listing and the team details are returned directly when a TeamId is defined

    .PARAMETER TeamId
        The id of the team to get

        Accepts pipeline input by property name (team_id)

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
        Get-InkyTeam

        Gets the first 50 teams visible to the API key

    .EXAMPLE
        Get-InkyTeam -AllResults

        Gets every team visible to the API key

    .EXAMPLE
        Get-InkyTeam -TeamId 'leafcust'

        Gets the details of a specific team

    .NOTES
        Endpoints:
            GET /v1/teams
            GET /v1/teams/{team_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Teams/Get-InkyTeam.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-InkyTeams')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Id' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateRange(1, 999)]
        [int]$Limit,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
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
            'Index' { $ResourceUri = '/v1/teams' }
            'Id'    { $ResourceUri = "/v1/teams/$([System.Uri]::EscapeDataString($TeamId))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -eq 'Index') {
            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 999 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'teams'

    }

    end {}

}
