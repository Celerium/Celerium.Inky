function New-InkyBlockList {
<#
    .SYNOPSIS
        Adds Inky block-list entries to a team

    .DESCRIPTION
        The New-InkyBlockList cmdlet adds a block-list rule to a team (Create) or adds many
        rules in a single call (Batch)

        A block-list rule forces a verdict (ResultType) for matching mail. A new rule needs at
        least one of FromEmail, FromDomain or SenderIp

        Subdomain coverage is automatic for a FromDomain on a registered domain, there is no flag for it

        The Batch parameter set accepts 1 to 500 entries per call. Each entry is a hashtable or object
        using the API's snake_case body field names (result_type, from_email, from_domain, sender_ip,
        if_unauthenticated, user_email, enabled). The PascalCase parameter names are also accepted.
        A row which fails API validation causes the whole call to be rejected with a 400

        Only the properties supplied are sent to the API, null values are never sent

        Use Set-InkyBlockList to change an existing rule

    .PARAMETER TeamId
        The id of the team to add the block-list entry to

        Accepts pipeline input by property name (team_id)

    .PARAMETER ResultType
        The verdict this rule forces for matching mail

        Immutable once created

        Allowed Values:
            blocked_sender
            spam_content
            graymail
            phishing_content
            potential_sender_risk

    .PARAMETER FromEmail
        The sender email address to match

    .PARAMETER FromDomain
        The sender domain to match

        A registered domain (evil.com) also matches all of its subdomains

    .PARAMETER SenderIp
        The sending IP address to match

        A single IP address, not a CIDR block

    .PARAMETER IfUnauthenticated
        When true, the rule only applies to mail that failed sender authentication (SPF/DKIM/DMARC)

    .PARAMETER UserEmail
        The mailbox to scope this rule to

        Omit for a team-wide rule. A per-user rule is rejected at organization nodes

    .PARAMETER Enabled
        Whether the rule affects mail

        The API default for a new rule is true. Use $false to create or change a rule to the off position

    .PARAMETER Entry
        An array of 1 to 500 block-list rules to add in a single call

        Each item is a hashtable or object using the API's snake_case body field names
        and requires a result_type value

    .EXAMPLE
        New-InkyBlockList -TeamId 'leafcust' -ResultType phishing_content -FromDomain 'evil.com'

        Blocks mail from evil.com and its subdomains with a phishing_content verdict

    .EXAMPLE
        New-InkyBlockList -TeamId 'leafcust' -Entry @{ result_type = 'spam_content'; from_email = 'bad@evil.com' }, @{ result_type = 'blocked_sender'; sender_ip = '203.0.113.10' }

        Adds multiple block-list rules to the team in a single call

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            POST  /beta/teams/{team_id}/block_list
            POST  /beta/teams/{team_id}/block_list:batch

    .LINK
        https://celerium.github.io/Celerium.Inky/site/BlockList/New-InkyBlockList.html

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
        'blocked_sender', 'spam_content', 'graymail', 'phishing_content',
        'potential_sender_risk'
        )]
        [string]$ResultType,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderIp,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [bool]$IfUnauthenticated,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [bool]$Enabled,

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
            FromEmail           = 'from_email'
            FromDomain          = 'from_domain'
            SenderIp            = 'sender_ip'
            IfUnauthenticated   = 'if_unauthenticated'
            UserEmail           = 'user_email'
            Enabled             = 'enabled'
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $TeamPath = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/block_list"

        #Region     [ Data Construction ]

        switch ($PSCmdlet.ParameterSetName) {

            'Create' {

                $Body = @{}
                foreach ($Parameter in $BodyMap.Keys) {
                    if ($PSBoundParameters.ContainsKey($Parameter)) { $Body[$BodyMap[$Parameter]] = $PSBoundParameters[$Parameter] }
                }

                                if (-not ($Body.ContainsKey('from_email') -or $Body.ContainsKey('from_domain') -or $Body.ContainsKey('sender_ip'))) {
                    throw "[ $FunctionName ] - At least one of FromEmail, FromDomain or SenderIp must be supplied when creating a block-list entry"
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
                            throw "[ $FunctionName ] - Unknown block-list property [ $($Pair.Name) ]. Use the snake_case field names of the API"
                        }
                        if ($null -ne $Pair.Value) { $EntryBody[$Normalized[$Key]] = $Pair.Value }
                    }

                    if (-not $EntryBody.ContainsKey('result_type')) {
                        throw "[ $FunctionName ] - Every entry requires a value for [ result_type ]"
                    }
                    if (-not ($EntryBody.ContainsKey('from_email') -or $EntryBody.ContainsKey('from_domain') -or $EntryBody.ContainsKey('sender_ip'))) {
                        throw "[ $FunctionName ] - Every entry requires at least one of [ from_email, from_domain, sender_ip ]"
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
