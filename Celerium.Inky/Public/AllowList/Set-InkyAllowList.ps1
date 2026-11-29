function Set-InkyAllowList {
<#
    .SYNOPSIS
        Changes an Inky allow-list entry on a team

    .DESCRIPTION
        The Set-InkyAllowList cmdlet changes an existing allow-list rule on a team (PATCH)

        Only the properties supplied are sent and at least one is required. Null values
        are never sent. A supplied criterion replaces the whole criterion so send every
        field the rule matches on

        ResultType is immutable, delete the entry and create a new one with
        New-InkyAllowList to change the verdict

        GET /beta/result_types (Get-InkyResultType) lists which criteria fields each
        verdict takes

    .PARAMETER TeamId
        The id of the team the allow-list entry is on

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the allow-list entry to change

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

    .EXAMPLE
        Set-InkyAllowList -TeamId 'leafcust' -EntryId 'abc123' -Enabled $false

        Disables an existing allow-list rule without deleting it

    .EXAMPLE
        Set-InkyAllowList -TeamId 'leafcust' -EntryId 'abc123' -Sender 'partner.org' -IncludeSubdomains $true -WhatIf

        Shows what would happen without changing the rule

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            PATCH /beta/teams/{team_id}/allow_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/AllowList/Set-InkyAllowList.html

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
        [string]$Sender,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$Domain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$ObservedDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$ConfusedWithDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$TargetDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$VisibleDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$ReplytoDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$DisplayName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$EmailAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [bool]$IncludeSubdomains,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [bool]$IfAuthenticated,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [bool]$Enabled,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FullUrl,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$UrlDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$TopLevelDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$ReplytoEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FirstFromAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$SecondFromAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sha256Hash,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FileName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderIp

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

        $Data = @{}
        foreach ($Parameter in $BodyMap.Keys) {
            if ($PSBoundParameters.ContainsKey($Parameter)) { $Data[$BodyMap[$Parameter]] = $PSBoundParameters[$Parameter] }
        }

        if ($Data.Count -eq 0) {
            throw "[ $FunctionName ] - At least one property to change must be supplied when changing an allow-list entry"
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
