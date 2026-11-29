function New-InkyAllowList {
<#
    .SYNOPSIS
        Adds Inky allow-list entries to a team

    .DESCRIPTION
        The New-InkyAllowList cmdlet adds an allow-list rule to a team (Create) or adds many
        rules in a single call (Batch)

        An allow-list rule suppresses a verdict (ResultType) for matching mail. Supply
        exactly the criteria parameters the ResultType takes, for example Sender for a
        sender-shaped verdict, Domain for newly_registered_domain, or the verdict's own
        named fields for a structured one

        GET /beta/result_types (Get-InkyResultType) lists which criteria fields each
        verdict takes

        The verdicts brand_impersonation, brand_impersonation_site & unauthenticated_known_external_sender
        cannot be created here as they are DETECTION_DERIVED. A ResultType of * suppresses every verdict
        for the sender and requires the allow_list.execute permission

        The Batch parameter set accepts 1 to 500 entries per call and is processed best-effort
        by the API, the response reports each entry as created, a conflict, or an error. Each
        entry is a hashtable or object using the API's snake_case body field names (result_type,
        sender, include_subdomains, ...). The PascalCase parameter names (ResultType, Sender,
        IncludeSubdomains, ...) are also accepted

        Only the properties supplied are sent to the API, null values are never sent

        Use Set-InkyAllowList to change an existing rule

    .PARAMETER TeamId
        The id of the team to add the allow-list entry to

        Accepts pipeline input by property name (team_id)

    .PARAMETER ResultType
        The verdict this rule suppresses for matching mail

        Use * to suppress every verdict for the sender (requires the allow_list.execute permission)

        Immutable once created

    .PARAMETER Sender
        For a sender-shaped ResultType, the sender to allow

        An email address (ceo@partner.com) or a domain (partner.com)

    .PARAMETER Domain
        For newly_registered_domain or blackhost_domain, the bare domain to allow

        For blocked_tld or spammy_tld, the domain of the URL that used the flagged top-level domain

    .PARAMETER ObservedDomain
        For confusable_domain or potential_conversation_hijack, the domain observed in the mail

    .PARAMETER ConfusedWithDomain
        For confusable_domain or potential_conversation_hijack, the legitimate domain it was confused with

    .PARAMETER TargetDomain
        For misleading_link, the actual link target domain

    .PARAMETER VisibleDomain
        For misleading_link, the domain shown to the recipient

    .PARAMETER ReplytoDomain
        For misleading_replyto, the Reply-To domain

    .PARAMETER SenderDomain
        For misleading_replyto, the From (sender) domain

    .PARAMETER DisplayName
        For the display name verdicts (confusable_display_name, internal_name_match_alt, suspicious_sender, possible_spoofed_VIP), the display name to match

    .PARAMETER EmailAddress
        For the display name verdicts, the email address the display name appeared with

    .PARAMETER IncludeSubdomains
        When true and the criterion is a domain, the rule also matches subdomains of that domain

        The API default is false

    .PARAMETER IfAuthenticated
        When true, the rule only applies to mail that passed sender authentication (SPF/DKIM/DMARC)

    .PARAMETER UserEmail
        The mailbox to scope this rule to

        Omit for a team-wide rule. A per-user rule is rejected at organization nodes

    .PARAMETER Enabled
        Whether the rule affects mail

        The API default for a new rule is true. Use $false to create or change a rule to the off position

    .PARAMETER FullUrl
        For the *_URL_alt and qr_code_alt verdicts, the whole URL to allow

        When supplied, UrlDomain must be its host

    .PARAMETER UrlDomain
        For the *_URL_alt and qr_code_alt verdicts, the URL's host exactly as it appears in the URL

        * is refused

    .PARAMETER TopLevelDomain
        For blocked_tld or spammy_tld, the flagged top-level domain without a leading dot (xyz or co.uk)

    .PARAMETER ReplytoEmail
        For misleading_replyto_alt, the Reply-To address

    .PARAMETER SenderAddress
        For misleading_replyto_alt, the From (sender) address

    .PARAMETER FirstFromAddress
        For invalid_from_header, the first value in the From header as it arrived

    .PARAMETER SecondFromAddress
        For invalid_from_header, the second value in the From header as it arrived

    .PARAMETER Sha256Hash
        For bad_attachment_alt, the attachment's SHA-256 checksum (64 hexadecimal characters)

    .PARAMETER FileName
        For bad_attachment_alt, the attachment filename exactly as the sender named it

    .PARAMETER FromEmail
        For spoofed_internal_sender and spoofed_internal_sender_recognized, the sender address to match

    .PARAMETER SenderIp
        For spoofed_internal_sender and spoofed_internal_sender_recognized, the sending IP address to match

    .PARAMETER Entry
        An array of 1 to 500 allow-list rules to add in a single call

        Each item is a hashtable or object using the API's snake_case body field names
        and requires a result_type value

    .EXAMPLE
        New-InkyAllowList -TeamId 'leafcust' -ResultType spam_content -Sender 'partner.com' -IncludeSubdomains $true

        Allows spam_content verdicts from partner.com and its subdomains

    .EXAMPLE
        New-InkyAllowList -TeamId 'leafcust' -Entry @{ result_type = 'graymail'; sender = 'news@partner.com' }, @{ result_type = 'newly_registered_domain'; domain = 'partner.org' }

        Adds multiple allow-list rules to the team in a single call

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            POST  /beta/teams/{team_id}/allow_list
            POST  /beta/teams/{team_id}/allow_list:batch

    .LINK
        https://celerium.github.io/Celerium.Inky/site/AllowList/New-InkyAllowList.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Create' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Batch' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Create' )]
        [ValidateSet(
        '*', 'IP_URL', 'abused_service', 'advance_fee_scam',
        'auto_released_from_quarantine', 'bad_attachment', 'bad_attachment_alt', 'bitcoin_blackmail_scam',
        'blackhost_domain', 'blocked_sender_location', 'blocked_tld', 'blocked_tld_alt',
        'burst_detected', 'confusable_display_name', 'confusable_domain', 'executable_file',
        'first_time_sender', 'free_web_host_URL', 'free_web_host_URL_alt', 'graymail',
        'high_html_sanitization_loss', 'internal_name_match', 'internal_name_match_alt', 'invalid_from_header',
        'javascript_detected', 'macro_enabled_document', 'misleading_link', 'misleading_replyto',
        'misleading_replyto_alt', 'netcraft_URL', 'netcraft_URL_alt', 'newly_registered_domain',
        'openphish_URL', 'openphish_URL_alt', 'phishing_content', 'phishing_site',
        'phishing_site_alt', 'phishtank_URL', 'phishtank_URL_alt', 'phone_scam',
        'possible_banner_interference', 'possible_spoofed_VIP', 'potential_conversation_hijack', 'potential_exploit',
        'potential_fake_conversation', 'protected_file', 'qr_code', 'qr_code_alt',
        'released_from_quarantine', 'reply_bait', 'safebrowsing_URL', 'safebrowsing_URL_alt',
        'similar_to_reported_phish', 'similar_to_reported_spam', 'spam_content', 'spammy_tld',
        'spammy_tld_alt', 'spoofed_VIP', 'spoofed_internal_sender', 'spoofed_internal_sender_recognized',
        'suspicious_URL', 'suspicious_URL_alt', 'suspicious_sender', 'unsigned_sensitive_content',
        'webrisk_URL', 'webrisk_URL_alt'
        )]
        [string]$ResultType,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sender,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$Domain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$ObservedDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$ConfusedWithDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$TargetDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$VisibleDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$ReplytoDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$DisplayName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$EmailAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [bool]$IncludeSubdomains,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [bool]$IfAuthenticated,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [bool]$Enabled,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FullUrl,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$UrlDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$TopLevelDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$ReplytoEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FirstFromAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$SecondFromAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sha256Hash,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FileName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderIp,

        [Parameter( Mandatory = $true, ParameterSetName = 'Batch' )]
        [ValidateNotNullOrEmpty()]
        [ValidateCount(1, 500)]
        [object[]]$Entry
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $ParameterData  = $FunctionName + '_Data'       -replace '-','_'

        $BodyMap = @{
            ResultType          = 'result_type'
            Sender              = 'sender'
            Domain              = 'domain'
            ObservedDomain      = 'observed_domain'
            ConfusedWithDomain  = 'confused_with_domain'
            TargetDomain        = 'target_domain'
            VisibleDomain       = 'visible_domain'
            ReplytoDomain       = 'replyto_domain'
            SenderDomain        = 'sender_domain'
            DisplayName         = 'display_name'
            EmailAddress        = 'email_address'
            IncludeSubdomains   = 'include_subdomains'
            IfAuthenticated     = 'if_authenticated'
            UserEmail           = 'user_email'
            Enabled             = 'enabled'
            FullUrl             = 'full_url'
            UrlDomain           = 'url_domain'
            TopLevelDomain      = 'top_level_domain'
            ReplytoEmail        = 'replyto_email'
            SenderAddress       = 'sender_address'
            FirstFromAddress    = 'first_from_address'
            SecondFromAddress   = 'second_from_address'
            Sha256Hash          = 'sha256_hash'
            FileName            = 'filename'
            FromEmail           = 'from_email'
            SenderIp            = 'sender_ip'
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $TeamPath = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/allow_list"

        #Region     [ Data Construction ]

        switch ($PSCmdlet.ParameterSetName) {

            'Create' {

                $Body = @{}
                foreach ($Parameter in $BodyMap.Keys) {
                    if ($PSBoundParameters.ContainsKey($Parameter)) { $Body[$BodyMap[$Parameter]] = $PSBoundParameters[$Parameter] }
                }

                                $Method      = 'POST'
                $ResourceUri = $TeamPath

                $Data = $Body

            }

            'Batch' {

                $Method      = 'POST'
                $ResourceUri = "${TeamPath}:batch"

                $Normalized = @{}
                foreach ($Name in $BodyMap.Keys) {
                    $Normalized[$Name.ToLowerInvariant()]                   = $BodyMap[$Name]
                    $Normalized[$BodyMap[$Name].Replace('_','')]            = $BodyMap[$Name]
                }

                $Items = foreach ($Item in $Entry) {

                    if ($Item -is [System.Collections.IDictionary]) {
                        $Pairs = foreach ($Key in $Item.Keys) { [pscustomobject]@{ Name = [string]$Key; Value = $Item[$Key] } }
                    }
                    else {
                        $Pairs = foreach ($Property in $Item.PSObject.Properties) { [pscustomobject]@{ Name = $Property.Name; Value = $Property.Value } }
                    }

                    $EntryBody = @{}
                    foreach ($Pair in $Pairs) {
                        $Key = $Pair.Name.ToLowerInvariant().Replace('_','')
                        if (-not $Normalized.ContainsKey($Key)) {
                            throw "[ $FunctionName ] - Unknown allow-list property [ $($Pair.Name) ]. Use the snake_case field names of the API"
                        }
                        if ($null -ne $Pair.Value) { $EntryBody[$Normalized[$Key]] = $Pair.Value }
                    }

                    if (-not $EntryBody.ContainsKey('result_type')) {
                        throw "[ $FunctionName ] - Every entry requires a value for [ result_type ]"
                    }

                    $EntryBody

                }

                $Data = @{ entries = @($Items) }

            }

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
