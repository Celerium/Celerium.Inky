function Get-InkyReportedMail {
<#
    .SYNOPSIS
        Gets Inky reported mail

    .DESCRIPTION
        The Get-InkyReportedMail cmdlet gets the inbox of mail users reported that
        still needs a decision. It can list reported mail across the estate, list
        the reported mail of a single team, or get a single reported-mail record

        By default the list returns the last 7 days of activity. Using CreatedSince,
        CreatedUntil, UpdatedSince or Rfc822MessageId replaces that window. UpdatedSince
        and Rfc822MessageId also return records which are already remediated

        Returns the raw API response. The records are found in the records property.
        Every page of a list also returns poll_from, the value to use as UpdatedSince
        the next time the collection is read to keep a copy current

    .PARAMETER TeamId
        The id of the team to get reported mail for

        Accepts pipeline input by property name (team_id)

    .PARAMETER RecordId
        The id (UUID) of the reported-mail record to get

        Accepts pipeline input by property name (record_id)

    .PARAMETER Search
        Case-insensitive substring match on the record title

    .PARAMETER CreatedSince
        Only records created at or after this date and time (inclusive)

        Replaces the default 7-day window

    .PARAMETER CreatedUntil
        Only records created at or before this date and time (inclusive)

        Replaces the default 7-day window

    .PARAMETER UpdatedSince
        Only records updated at or after this date and time (inclusive)

        Use the poll_from value of the previous read to keep a copy current.
        Records which left the inbox since then are returned too

    .PARAMETER Rfc822MessageId
        Only records containing the message with this RFC822 Message-ID

        Surrounding angle brackets are optional. Already remediated records match too

    .PARAMETER Sender
        Refine the Rfc822MessageId filter to the message from this sender

        Requires Rfc822MessageId

    .PARAMETER Severity
        Only records with this severity

        Allowed Values:
            informational
            low
            medium
            high
            critical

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
        Get-InkyReportedMail

        Gets the first 25 reported mail records of the last 7 days across the estate

    .EXAMPLE
        Get-InkyReportedMail -Severity high -AllResults

        Gets every high severity reported mail record across the estate

    .EXAMPLE
        Get-InkyReportedMail -TeamId 'leafcust' -UpdatedSince (Get-Date).AddHours(-1)

        Gets the reported mail of a team which changed in the last hour

    .EXAMPLE
        Get-InkyReportedMail -TeamId 'leafcust' -RecordId '3f9a1c72-5b84-4e21-9c33-1d7e02a4b8f5'

        Gets a single reported-mail record including its items and reports

    .NOTES
        Beta endpoints which may change or be removed without notice

        Sending the same first page again within 60 seconds is refused with a 429 POLLED_TOO_SOON.
        Poll with UpdatedSince instead

        Endpoints:
            GET /beta/reported_mail
            GET /beta/teams/{team_id}/reported_mail
            GET /beta/teams/{team_id}/reported_mail/{record_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/ReportedMail/Get-InkyReportedMail.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamList' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamRecord' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamRecord' )]
        [ValidateNotNullOrEmpty()]
        [Alias('record_id')]
        [string]$RecordId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Search,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [datetime]$CreatedSince,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [datetime]$CreatedUntil,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [datetime]$UpdatedSince,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Rfc822MessageId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sender,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateSet('informational', 'low', 'medium', 'high', 'critical')]
        [string]$Severity,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateRange(1, 100)]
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
            'Index'      { $ResourceUri = '/beta/reported_mail' }
            'TeamList'   { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail" }
            'TeamRecord' { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -ne 'TeamRecord') {
            if ($Search)            { $UriParameters['search']              = $Search }
            if ($CreatedSince)      { $UriParameters['created_since']       = $CreatedSince }
            if ($CreatedUntil)      { $UriParameters['created_until']       = $CreatedUntil }
            if ($UpdatedSince)      { $UriParameters['updated_since']       = $UpdatedSince }
            if ($Rfc822MessageId)   { $UriParameters['rfc822_message_id']   = $Rfc822MessageId }
            if ($Sender)            { $UriParameters['sender']              = $Sender }
            if ($Severity)          { $UriParameters['severity']            = $Severity }

            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 100 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'records'

    }

    end {}

}
