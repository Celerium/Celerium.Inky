function Set-InkyBlockList {
<#
    .SYNOPSIS
        Changes an Inky block-list entry on a team

    .DESCRIPTION
        The Set-InkyBlockList cmdlet changes an existing block-list rule on a team (PATCH)

        Only the properties supplied are sent and at least one is required. Null values
        are never sent. ResultType is immutable, delete the entry and create a new one
        with New-InkyBlockList to change the verdict

    .PARAMETER TeamId
        The id of the team the block-list entry is on

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the block-list entry to change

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

        The API default for a new rule is true. Use $false to change a rule to the off position

    .EXAMPLE
        Set-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123' -Enabled $false

        Disables an existing block-list rule without deleting it

    .EXAMPLE
        Set-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123' -FromDomain 'evil.org' -WhatIf

        Shows what would happen without changing the rule

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            PATCH /beta/teams/{team_id}/block_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/BlockList/Set-InkyBlockList.html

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
        [string]$FromEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderIp,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [bool]$IfUnauthenticated,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [bool]$Enabled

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

        $Data = @{}
        foreach ($Parameter in $BodyMap.Keys) {
            if ($PSBoundParameters.ContainsKey($Parameter)) { $Data[$BodyMap[$Parameter]] = $PSBoundParameters[$Parameter] }
        }

        if ($Data.Count -eq 0) {
            throw "[ $FunctionName ] - At least one property to change must be supplied when changing a block-list entry"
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
