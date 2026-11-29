function Get-InkyBlockList {
<#
    .SYNOPSIS
        Gets Inky block-list entries

    .DESCRIPTION
        The Get-InkyBlockList cmdlet gets the block-list rules across the estate,
        for a specific team, or a single block-list entry on a team

        Returns the raw API response. The rules are found in the block_list property

    .PARAMETER TeamId
        The id of the team to get block-list entries for

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the block-list entry to get

    .PARAMETER FromEmail
        Filter entries by the sender email address

    .PARAMETER FromDomain
        Filter entries by the sender domain

    .PARAMETER SenderIp
        Filter entries by the sending IP address

    .PARAMETER UserEmail
        Filter entries by the mailbox the rule is scoped to

    .PARAMETER ResultType
        Filter entries by the verdict the rule forces

        Allowed Values:
            blocked_sender
            spam_content
            graymail
            phishing_content
            potential_sender_risk

    .PARAMETER Enabled
        Filter entries by whether the rule is enabled

    .PARAMETER Inherited
        Include entries inherited from parent organization nodes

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
        Get-InkyBlockList

        Gets the first 50 block-list entries across the estate

    .EXAMPLE
        Get-InkyBlockList -FromDomain 'evil.com' -AllResults

        Gets every block-list entry across the estate for a sender domain

    .EXAMPLE
        Get-InkyBlockList -TeamId 'leafcust' -ResultType phishing_content -Inherited $false

        Gets the phishing_content block-list entries of a team ignoring inherited entries

    .EXAMPLE
        Get-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123'

        Gets a single block-list entry from a team

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            GET /beta/block_list
            GET /beta/teams/{team_id}/block_list
            GET /beta/teams/{team_id}/block_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/BlockList/Get-InkyBlockList.html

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
        [string]$FromEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderIp,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateSet(
        'blocked_sender', 'spam_content', 'graymail', 'phishing_content',
        'potential_sender_risk'
        )]
        [string]$ResultType,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [bool]$Enabled,

        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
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
            'Index'     { $ResourceUri = '/beta/block_list' }
            'TeamList'  { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/block_list" }
            'TeamEntry' { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/block_list/$([System.Uri]::EscapeDataString($EntryId))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -ne 'TeamEntry') {
            if ($FromEmail)     { $UriParameters['from_email']  = $FromEmail }
            if ($FromDomain)    { $UriParameters['from_domain'] = $FromDomain }
            if ($SenderIp)      { $UriParameters['sender_ip']   = $SenderIp }
            if ($UserEmail)     { $UriParameters['user_email']  = $UserEmail }
            if ($ResultType)    { $UriParameters['result_type'] = $ResultType }

            if ($PSBoundParameters.ContainsKey('Enabled'))      { $UriParameters['enabled']     = $Enabled }
            if ($PSBoundParameters.ContainsKey('Inherited'))    { $UriParameters['inherited']   = $Inherited }

            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 999 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'block_list'

    }

    end {}

}
