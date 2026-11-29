function Get-InkyAllowList {
<#
    .SYNOPSIS
        Gets Inky allow-list entries

    .DESCRIPTION
        The Get-InkyAllowList cmdlet gets the allow-list rules across the estate,
        for a specific team, or a single allow-list entry on a team

        Returns the raw API response. The rules are found in the allow_list property

        Use Get-InkyResultType (GET /beta/result_types) to see which verdicts
        can be allowed and which criteria fields each verdict takes

    .PARAMETER TeamId
        The id of the team to get allow-list entries for

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the allow-list entry to get

    .PARAMETER Sender
        Filter entries by sender, either an email address or a domain

    .PARAMETER Domain
        Filter entries by domain

    .PARAMETER ResultType
        Filter entries by the verdict the rule suppresses

        Use * to filter to rules which suppress every verdict

    .PARAMETER UserEmail
        Filter entries by the mailbox the rule is scoped to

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
        Get-InkyAllowList

        Gets the first 50 allow-list entries across the estate

    .EXAMPLE
        Get-InkyAllowList -ResultType spam_content -Enabled $true -AllResults

        Gets every enabled spam_content allow-list entry across the estate

    .EXAMPLE
        Get-InkyAllowList -TeamId 'leafcust' -Sender 'partner.com' -Inherited $false

        Gets the allow-list entries of a team for a sender ignoring inherited entries

    .EXAMPLE
        Get-InkyAllowList -TeamId 'leafcust' -EntryId 'abc123'

        Gets a single allow-list entry from a team

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            GET /beta/allow_list
            GET /beta/teams/{team_id}/allow_list
            GET /beta/teams/{team_id}/allow_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/AllowList/Get-InkyAllowList.html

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
        [string]$Sender,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Domain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateSet(
        '*', 'IP_URL', 'abused_service', 'advance_fee_scam',
        'auto_released_from_quarantine', 'bad_attachment', 'bad_attachment_alt', 'bitcoin_blackmail_scam',
        'blackhost_domain', 'blocked_sender_location', 'blocked_tld', 'blocked_tld_alt',
        'brand_impersonation', 'brand_impersonation_site', 'burst_detected', 'confusable_display_name',
        'confusable_domain', 'executable_file', 'first_time_sender', 'free_web_host_URL',
        'free_web_host_URL_alt', 'graymail', 'high_html_sanitization_loss', 'internal_name_match',
        'internal_name_match_alt', 'invalid_from_header', 'javascript_detected', 'macro_enabled_document',
        'misleading_link', 'misleading_replyto', 'misleading_replyto_alt', 'netcraft_URL',
        'netcraft_URL_alt', 'newly_registered_domain', 'openphish_URL', 'openphish_URL_alt',
        'phishing_content', 'phishing_site', 'phishing_site_alt', 'phishtank_URL',
        'phishtank_URL_alt', 'phone_scam', 'possible_banner_interference', 'possible_spoofed_VIP',
        'potential_conversation_hijack', 'potential_exploit', 'potential_fake_conversation', 'protected_file',
        'qr_code', 'qr_code_alt', 'released_from_quarantine', 'reply_bait',
        'safebrowsing_URL', 'safebrowsing_URL_alt', 'similar_to_reported_phish', 'similar_to_reported_spam',
        'spam_content', 'spammy_tld', 'spammy_tld_alt', 'spoofed_VIP',
        'spoofed_internal_sender', 'spoofed_internal_sender_recognized', 'suspicious_URL', 'suspicious_URL_alt',
        'suspicious_sender', 'unauthenticated_known_external_sender', 'unsigned_sensitive_content', 'webrisk_URL',
        'webrisk_URL_alt'
        )]
        [string]$ResultType,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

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
            'Index'     { $ResourceUri = '/beta/allow_list' }
            'TeamList'  { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/allow_list" }
            'TeamEntry' { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/allow_list/$([System.Uri]::EscapeDataString($EntryId))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -ne 'TeamEntry') {
            if ($Sender)        { $UriParameters['sender']      = $Sender }
            if ($Domain)        { $UriParameters['domain']      = $Domain }
            if ($ResultType)    { $UriParameters['result_type'] = $ResultType }
            if ($UserEmail)     { $UriParameters['user_email']  = $UserEmail }

            if ($PSBoundParameters.ContainsKey('Enabled'))      { $UriParameters['enabled']     = $Enabled }
            if ($PSBoundParameters.ContainsKey('Inherited'))    { $UriParameters['inherited']   = $Inherited }

            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 999 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'allow_list'

    }

    end {}

}
