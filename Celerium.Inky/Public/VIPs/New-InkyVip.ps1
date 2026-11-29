function New-InkyVip {
<#
    .SYNOPSIS
        Adds Inky VIP (protected name) entries to a team

    .DESCRIPTION
        The New-InkyVip cmdlet adds a VIP to a team (Create) or adds many VIPs in
        a single call (Batch)

        The Batch parameter set accepts 1 to 500 VIPs per call. Each item can be a hashtable
        or object with first_name, last_name & email properties (FirstName, LastName & Email
        are also accepted). Batch requests are processed best-effort by the API and the
        response reports each entry as created, a conflict, or an error

        Use Set-InkyVip to change an existing VIP entry

    .PARAMETER TeamId
        The id of the team to add the VIP to

        Accepts pipeline input by property name (team_id)

    .PARAMETER FirstName
        The protected first name

    .PARAMETER LastName
        The protected last name

    .PARAMETER Email
        The email address expected to accompany the name

    .PARAMETER Vip
        An array of 1 to 500 VIPs to add in a single call

        Each item needs first_name, last_name & email values
        FirstName, LastName & Email are also accepted as property names

    .EXAMPLE
        New-InkyVip -TeamId 'leafcust' -FirstName 'Jane' -LastName 'Doe' -Email 'jane.doe@cust.com'

        Adds a single VIP to the team

    .EXAMPLE
        New-InkyVip -TeamId 'leafcust' -Vip @{ FirstName = 'Jane'; LastName = 'Doe'; Email = 'jane.doe@cust.com' }, @{ first_name = 'John'; last_name = 'Doe'; email = 'john.doe@cust.com' }

        Adds multiple VIPs to the team in a single call

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            POST  /beta/teams/{team_id}/vips
            POST  /beta/teams/{team_id}/vips:batch

    .LINK
        https://celerium.github.io/Celerium.Inky/site/VIPs/New-InkyVip.html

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
        [ValidateNotNullOrEmpty()]
        [string]$FirstName,

        [Parameter( Mandatory = $true, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$LastName,

        [Parameter( Mandatory = $true, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$Email,

        [Parameter( Mandatory = $true, ParameterSetName = 'Batch' )]
        [ValidateNotNullOrEmpty()]
        [ValidateCount(1, 500)]
        [object[]]$Vip
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $ParameterData  = $FunctionName + '_Data'       -replace '-','_'

        $BodyMap = @{
            FirstName   = 'first_name'
            LastName    = 'last_name'
            Email       = 'email'
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $TeamPath = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/vips"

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
                foreach ($Name in $BodyMap.Keys) { $Normalized[$Name.ToLowerInvariant()] = $BodyMap[$Name] }
                $Normalized['first_name'] = 'first_name'
                $Normalized['last_name']  = 'last_name'

                $Items = foreach ($Item in $Vip) {

                    if ($Item -is [System.Collections.IDictionary]) {
                        $Pairs = foreach ($Key in $Item.Keys) { [pscustomobject]@{ Name = [string]$Key; Value = $Item[$Key] } }
                    }
                    else {
                        $Pairs = foreach ($Property in $Item.PSObject.Properties) { [pscustomobject]@{ Name = $Property.Name; Value = $Property.Value } }
                    }

                    $VipBody = @{}
                    foreach ($Pair in $Pairs) {
                        $Key = $Pair.Name.ToLowerInvariant()
                        if (-not $Normalized.ContainsKey($Key)) {
                            throw "[ $FunctionName ] - Unknown VIP property [ $($Pair.Name) ]. Allowed properties are first_name, last_name & email"
                        }
                        $VipBody[$Normalized[$Key]] = $Pair.Value
                    }

                    foreach ($Required in 'first_name','last_name','email') {
                        if (-not $VipBody.ContainsKey($Required) -or [string]::IsNullOrEmpty([string]$VipBody[$Required])) {
                            throw "[ $FunctionName ] - Every VIP requires a value for [ $Required ]"
                        }
                    }

                    $VipBody

                }

                $Data = @{ vips = @($Items) }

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
