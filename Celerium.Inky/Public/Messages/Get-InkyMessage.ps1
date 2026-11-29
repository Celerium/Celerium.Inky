function Get-InkyMessage {
<#
    .SYNOPSIS
        Searches the messages Inky processed for a team

    .DESCRIPTION
        The Get-InkyMessage cmdlet searches the analysis record Inky keeps for every inbound
        message it processed for a team, newest first. It is the programmatic form of the
        console Observations view

        Every row is a message copy, one message delivered to three mailboxes is three rows.
        Filters are exact terms which are ANDed together. There is no free-text or subject search

        Returns the raw API response. The messages are found in the messages property

    .PARAMETER TeamId
        The id of the team to search the messages of

        An organization node can be used to search every team beneath it

        Accepts pipeline input by property name (team_id)

    .PARAMETER Since
        Start of the search window

        Defaults to seven days before Until. The window may not exceed 90 days

    .PARAMETER Until
        End of the search window

        Defaults to now

    .PARAMETER Recipient
        Only messages addressed to this protected mailbox (exact, case-insensitive)

    .PARAMETER Sender
        Only messages whose From address is exactly this (case-insensitive)

    .PARAMETER FromDomain
        Only messages whose From domain is exactly this (case-insensitive)

    .PARAMETER Rfc822MessageId
        Only copies of the message with this RFC822 Message-ID header

        Angle brackets are optional

    .PARAMETER ThreatLevel
        Only messages with this overall Inky verdict

        Allowed Values:
            danger
            caution
            neutral

    .PARAMETER Reason
        Only messages carrying this detection by its message code

        Multiple codes can be defined and match any of them. An unknown code is rejected by the API

    .PARAMETER DeliveryTarget
        Only messages delivered to this location

        Allowed Values:
            inbox
            junk
            user_quarantine
            admin_quarantine

    .PARAMETER ResultCategory
        Only messages with this result category

        Allowed Values:
            neutral
            caution-non-spam
            caution-spam
            caution-hi-spam
            danger
            danger-hi

    .PARAMETER Reported
        Filter on whether a user reported the message

        $true returns only messages at least one user reported, $false returns only messages
        nobody reported. Omit the parameter to not filter

    .PARAMETER Detail
        Return the full record of every message instead of the summary row

        Includes links, attachments, address headers and transport details

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N items

        Allowed Value: 1-100

        Default value: 25

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyMessage -TeamId 'leafcust'

        Gets the first 25 messages of the last seven days for the team

    .EXAMPLE
        Get-InkyMessage -TeamId 'leafcust' -Recipient 'jane@cust.com' -ThreatLevel danger -AllResults

        Gets every dangerous message delivered to a mailbox in the last seven days

    .EXAMPLE
        Get-InkyMessage -TeamId 'leafcust' -Since (Get-Date).AddDays(-30) -Reason 'reason_one','reason_two' -Reported $true -Detail

        Gets the full records of reported messages carrying either detection over 30 days

    .NOTES
        Beta endpoint which may change or be removed without notice

        The endpoint rejects any query parameter it does not declare with a 400 VALIDATION_ERROR

        Passing the team_id of an organization node searches every team beneath it, each row
        carries the team_id which received the message. A node with more than 1000 teams
        beneath it is refused

        Endpoints:
            GET /beta/teams/{team_id}/messages

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Messages/Get-InkyMessage.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [datetime]$Since,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [datetime]$Until,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Recipient,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sender,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Rfc822MessageId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateSet('danger', 'caution', 'neutral')]
        [string]$ThreatLevel,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string[]]$Reason,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateSet('inbox', 'junk', 'user_quarantine', 'admin_quarantine')]
        [string]$DeliveryTarget,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateSet('neutral', 'caution-non-spam', 'caution-spam', 'caution-hi-spam', 'danger', 'danger-hi')]
        [string]$ResultCategory,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [bool]$Reported,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [switch]$Detail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateRange(1, 100)]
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

        $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/messages"

        #Region     [ Parameter Translation ]

        if ($Since)             { $UriParameters['since']               = $Since }
        if ($Until)             { $UriParameters['until']               = $Until }
        if ($Recipient)         { $UriParameters['recipient']           = $Recipient }
        if ($Sender)            { $UriParameters['sender']              = $Sender }
        if ($FromDomain)        { $UriParameters['from_domain']         = $FromDomain }
        if ($Rfc822MessageId)   { $UriParameters['rfc822_message_id']   = $Rfc822MessageId }
        if ($ThreatLevel)       { $UriParameters['threat_level']        = $ThreatLevel }
        if ($Reason)            { $UriParameters['reason']              = @($Reason) }
        if ($DeliveryTarget)    { $UriParameters['delivery_target']     = $DeliveryTarget }
        if ($ResultCategory)    { $UriParameters['result_category']     = $ResultCategory }

        if ($PSBoundParameters.ContainsKey('Reported')) { $UriParameters['reported'] = $Reported }
        if ($Detail)            { $UriParameters['detail'] = $true }

        if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
        if ($Limit)     { $UriParameters['limit']   = $Limit }
        elseif ($AllResults) { $UriParameters['limit'] = 100 }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'messages'

    }

    end {}

}
