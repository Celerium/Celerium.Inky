function Get-InkyVip {
<#
    .SYNOPSIS
        Gets Inky VIP (protected name) entries

    .DESCRIPTION
        The Get-InkyVip cmdlet gets the protected names (VIPs) across the estate,
        for a specific team, or a single VIP entry on a team

        Returns the raw API response. The VIPs are found in the vips property

    .PARAMETER TeamId
        The id of the team to get VIPs for

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the VIP entry to get

    .PARAMETER Email
        Filter VIPs by the email address expected to accompany the name

    .PARAMETER FirstName
        Filter VIPs by the protected first name

    .PARAMETER LastName
        Filter VIPs by the protected last name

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
        Get-InkyVip

        Gets the first 50 VIPs across the estate

    .EXAMPLE
        Get-InkyVip -LastName 'Doe' -AllResults

        Gets every VIP across the estate with the last name Doe

    .EXAMPLE
        Get-InkyVip -TeamId 'leafcust' -Email 'jane.doe@cust.com'

        Gets the VIPs of a team filtered to an email address

    .EXAMPLE
        Get-InkyVip -TeamId 'leafcust' -EntryId 'abc123'

        Gets a single VIP entry from a team

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            GET /beta/vips
            GET /beta/teams/{team_id}/vips
            GET /beta/teams/{team_id}/vips/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/VIPs/Get-InkyVip.html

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
        [ValidateNotNullOrEmpty()]
        [string]$EntryId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Email,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$FirstName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$LastName,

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
            'Index'     { $ResourceUri = '/beta/vips' }
            'TeamList'  { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/vips" }
            'TeamEntry' { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/vips/$([System.Uri]::EscapeDataString($EntryId))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -ne 'TeamEntry') {
            if ($Email)     { $UriParameters['email']       = $Email }
            if ($FirstName) { $UriParameters['first_name']  = $FirstName }
            if ($LastName)  { $UriParameters['last_name']   = $LastName }

            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 999 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'vips'

    }

    end {}

}
