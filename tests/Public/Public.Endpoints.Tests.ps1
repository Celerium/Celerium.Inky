<#
    .SYNOPSIS
        Pester tests for every public Celerium.Inky function

    .DESCRIPTION
        Data driven Pester tests which validate that every public function calls the expected
        endpoint with the expected method, query string, & body

        Invoke-InkyRequest is mocked so no API calls are made

    .PARAMETER ModuleName
        The name of the local module to import

    .PARAMETER Version
        The version of the local module to import

    .PARAMETER BuildTarget
        Which version of the module to run tests against

        Allowed values:
            'built', 'notBuilt'

    .EXAMPLE
        Invoke-Pester -Path .\tests\Public\Public.Endpoints.Tests.ps1 -Output Detailed

        Runs a pester test and outputs detailed results

    .INPUTS
        N/A

    .OUTPUTS
        N/A

    .NOTES
        N/A

    .LINK
        https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='5.6.1' }

#Region     [ Parameters ]

#Available in Discovery & Run
[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.Inky',

    [Parameter(Mandatory = $false)]
    [string]$Version,

    [Parameter(Mandatory = $false)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget = 'notBuilt'
)

#EndRegion  [ Parameters ]

#Region     [ Prerequisites ]

BeforeDiscovery {

    $PesterTestName = (Get-Item -Path $PSCommandPath).Name

    $Utc = { param ([string]$Value) [datetime]::SpecifyKind([datetime]$Value, [System.DateTimeKind]::Utc) }

    # Each case: function, parameters, expected method, expected resource uri, expected query string, expected body (hashtable or $null)
    $Cases = @(

        #Status & Authentication
        @{ Function = 'Get-InkyStatus';   Params = @{};                                   Method = 'GET'; Uri = '/v1/status'; Query = '' }
        @{ Function = 'Get-InkyMe';       Params = @{};                                   Method = 'GET'; Uri = '/v1/me';     Query = '' }

        #Teams
        @{ Function = 'Get-InkyTeam';     Params = @{};                                   Method = 'GET'; Uri = '/v1/teams';          Query = '' }
        @{ Function = 'Get-InkyTeam';     Params = @{ Limit = 5; Cursor = 'abc' };        Method = 'GET'; Uri = '/v1/teams';          Query = '?cursor=abc&limit=5' }
        @{ Function = 'Get-InkyTeam';     Params = @{ AllResults = $true };               Method = 'GET'; Uri = '/v1/teams';          Query = '?limit=999'; AllResults = $true; DataProperty = 'teams' }
        @{ Function = 'Get-InkyTeam';     Params = @{ TeamId = 'a b' };                   Method = 'GET'; Uri = '/v1/teams/a%20b';    Query = '' }
        @{ Function = 'Get-InkyTeams';    Params = @{};                                   Method = 'GET'; Uri = '/v1/teams';          Query = '' }

        #Usage
        @{ Function = 'Get-InkyUsage';        Params = @{ AllResults = $true };           Method = 'GET'; Uri = '/v1/usage';          Query = '?limit=999'; AllResults = $true; DataProperty = 'teams' }
        @{ Function = 'Get-InkyUsageHistory'; Params = @{ Days = 7 };                     Method = 'GET'; Uri = '/v1/usage/history';  Query = '?days=7' }
        @{ Function = 'Get-InkyUsageHistory'; Params = @{ StartDate = '2026-01-01'; EndDate = '2026-01-31'; Limit = 10 }; Method = 'GET'; Uri = '/v1/usage/history'; Query = '?end_date=2026-01-31&limit=10&start_date=2026-01-01' }

        #Admins
        @{ Function = 'Get-InkyAdmin';    Params = @{ Email = 'a@b.com'; Limit = 5 };                 Method = 'GET';    Uri = '/beta/admins';                            Query = '?email=a%40b.com&limit=5' }
        @{ Function = 'Get-InkyAdmin';    Params = @{ TeamId = 't1'; Inherited = $false };            Method = 'GET';    Uri = '/beta/teams/t1/admins';                   Query = '?inherited=false' }
        @{ Function = 'Get-InkyAdmin';    Params = @{ TeamId = 't1'; Email = 'a@b.com' };             Method = 'GET';    Uri = '/beta/teams/t1/admins/a%40b.com';         Query = '' }
        @{ Function = 'New-InkyAdmin';    Params = @{ TeamId = 't1'; Email = 'a@b.com'; Role = 'analyst' };           Method = 'POST';   Uri = '/beta/teams/t1/admins';           Query = ''; Body = @{ principal = @{ type = 'email'; email = 'a@b.com' }; roles = @('analyst') } }
        @{ Function = 'Set-InkyAdmin';    Params = @{ TeamId = 't1'; Email = 'a@b.com'; Role = 'viewer' }; Method = 'PATCH';  Uri = '/beta/teams/t1/admins/a%40b.com'; Query = ''; Body = @{ roles = @('viewer') } }
        @{ Function = 'Remove-InkyAdmin'; Params = @{ TeamId = 't1'; Email = 'a@b.com' };             Method = 'DELETE'; Uri = '/beta/teams/t1/admins/a%40b.com';         Query = '' }

        #VIPs
        @{ Function = 'Get-InkyVip';      Params = @{ Email = 'a@b.com' };                            Method = 'GET';    Uri = '/beta/vips';                              Query = '?email=a%40b.com' }
        @{ Function = 'Get-InkyVip';      Params = @{ TeamId = 't1'; FirstName = 'Jane'; LastName = 'Doe' }; Method = 'GET'; Uri = '/beta/teams/t1/vips';                Query = '?first_name=Jane&last_name=Doe' }
        @{ Function = 'Get-InkyVip';      Params = @{ TeamId = 't1'; EntryId = '42' };                Method = 'GET';    Uri = '/beta/teams/t1/vips/42';                  Query = '' }
        @{ Function = 'New-InkyVip';      Params = @{ TeamId = 't1'; FirstName = 'Jane'; LastName = 'Doe'; Email = 'jane@cust.com' }; Method = 'POST'; Uri = '/beta/teams/t1/vips'; Query = ''; Body = @{ first_name = 'Jane'; last_name = 'Doe'; email = 'jane@cust.com' } }
        @{ Function = 'New-InkyVip';      Params = @{ TeamId = 't1'; Vip = @(@{ FirstName = 'Jane'; LastName = 'Doe'; Email = 'jane@cust.com' }) }; Method = 'POST'; Uri = '/beta/teams/t1/vips:batch'; Query = ''; Body = @{ vips = @(@{ first_name = 'Jane'; last_name = 'Doe'; email = 'jane@cust.com' }) } }
        @{ Function = 'Set-InkyVip';      Params = @{ TeamId = 't1'; EntryId = '42'; Email = 'new@cust.com' }; Method = 'PATCH'; Uri = '/beta/teams/t1/vips/42';          Query = ''; Body = @{ email = 'new@cust.com' } }
        @{ Function = 'Remove-InkyVip';   Params = @{ TeamId = 't1'; EntryId = '42' };                Method = 'DELETE'; Uri = '/beta/teams/t1/vips/42';                  Query = '' }

        #Allow list
        @{ Function = 'Get-InkyAllowList';    Params = @{ Sender = 'a@b.com'; Enabled = $false };     Method = 'GET';    Uri = '/beta/allow_list';                        Query = '?enabled=false&sender=a%40b.com' }
        @{ Function = 'Get-InkyAllowList';    Params = @{ TeamId = 't1'; Inherited = $false; Domain = 'b.com' }; Method = 'GET'; Uri = '/beta/teams/t1/allow_list';        Query = '?domain=b.com&inherited=false' }
        @{ Function = 'Get-InkyAllowList';    Params = @{ TeamId = 't1'; EntryId = '7' };             Method = 'GET';    Uri = '/beta/teams/t1/allow_list/7';             Query = '' }
        @{ Function = 'New-InkyAllowList';    Params = @{ TeamId = 't1'; ResultType = 'newly_registered_domain'; Domain = 'b.com'; IncludeSubdomains = $false }; Method = 'POST'; Uri = '/beta/teams/t1/allow_list'; Query = ''; Body = @{ result_type = 'newly_registered_domain'; domain = 'b.com'; include_subdomains = $false } }
        @{ Function = 'New-InkyAllowList';    Params = @{ TeamId = 't1'; Entry = @(@{ result_type = 'spam_content'; sender = 'a@b.com' }) }; Method = 'POST'; Uri = '/beta/teams/t1/allow_list:batch'; Query = ''; Body = @{ entries = @(@{ result_type = 'spam_content'; sender = 'a@b.com' }) } }
        @{ Function = 'Set-InkyAllowList';    Params = @{ TeamId = 't1'; EntryId = '7'; Enabled = $false }; Method = 'PATCH'; Uri = '/beta/teams/t1/allow_list/7';        Query = ''; Body = @{ enabled = $false } }
        @{ Function = 'Remove-InkyAllowList'; Params = @{ TeamId = 't1'; EntryId = '7' };             Method = 'DELETE'; Uri = '/beta/teams/t1/allow_list/7';             Query = '' }

        #Block list
        @{ Function = 'Get-InkyBlockList';    Params = @{ FromDomain = 'evil.com'; ResultType = 'phishing_content' }; Method = 'GET'; Uri = '/beta/block_list';             Query = '?from_domain=evil.com&result_type=phishing_content' }
        @{ Function = 'Get-InkyBlockList';    Params = @{ TeamId = 't1'; Inherited = $true };         Method = 'GET';    Uri = '/beta/teams/t1/block_list';               Query = '?inherited=true' }
        @{ Function = 'Get-InkyBlockList';    Params = @{ TeamId = 't1'; EntryId = '9' };             Method = 'GET';    Uri = '/beta/teams/t1/block_list/9';             Query = '' }
        @{ Function = 'New-InkyBlockList';    Params = @{ TeamId = 't1'; ResultType = 'blocked_sender'; FromEmail = 'x@evil.com' }; Method = 'POST'; Uri = '/beta/teams/t1/block_list'; Query = ''; Body = @{ result_type = 'blocked_sender'; from_email = 'x@evil.com' } }
        @{ Function = 'New-InkyBlockList';    Params = @{ TeamId = 't1'; Entry = @(@{ result_type = 'blocked_sender'; from_domain = 'evil.com' }) }; Method = 'POST'; Uri = '/beta/teams/t1/block_list:batch'; Query = ''; Body = @{ entries = @(@{ result_type = 'blocked_sender'; from_domain = 'evil.com' }) } }
        @{ Function = 'Set-InkyBlockList';    Params = @{ TeamId = 't1'; EntryId = '9'; Enabled = $false }; Method = 'PATCH'; Uri = '/beta/teams/t1/block_list/9';        Query = ''; Body = @{ enabled = $false } }
        @{ Function = 'Remove-InkyBlockList'; Params = @{ TeamId = 't1'; EntryId = '9' };             Method = 'DELETE'; Uri = '/beta/teams/t1/block_list/9';             Query = '' }

        #Reported mail
        @{ Function = 'Get-InkyReportedMail'; Params = @{ Severity = 'high'; Limit = 5; Sender = 'a@evil.com' }; Method = 'GET'; Uri = '/beta/reported_mail';             Query = '?limit=5&sender=a%40evil.com&severity=high' }
        @{ Function = 'Get-InkyReportedMail'; Params = @{ TeamId = 't1'; AllResults = $true };        Method = 'GET';    Uri = '/beta/teams/t1/reported_mail';            Query = '?limit=100'; AllResults = $true; DataProperty = 'records' }
        @{ Function = 'Get-InkyReportedMail'; Params = @{ TeamId = 't1'; RecordId = 'r1' };           Method = 'GET';    Uri = '/beta/teams/t1/reported_mail/r1';         Query = '' }
        @{ Function = 'Get-InkyReportedMailAction'; Params = @{ TeamId = 't1'; RecordId = 'r1'; ItemId = 'i1' }; Method = 'GET'; Uri = '/beta/teams/t1/reported_mail/r1/items/i1/actions'; Query = '' }
        @{ Function = 'New-InkyReportedMail'; Params = @{ TeamId = 't1'; RecordId = 'r1'; Verdict = 'phish' }; Method = 'POST'; Uri = '/beta/teams/t1/reported_mail/r1:remediate'; Query = ''; Body = @{ verdict = 'phish' } }
        @{ Function = 'New-InkyReportedMail'; Params = @{ TeamId = 't1'; RecordId = 'r1'; ItemId = 'i1'; Verdict = 'safe' }; Method = 'POST'; Uri = '/beta/teams/t1/reported_mail/r1/items/i1:remediate'; Query = ''; Body = @{ verdict = 'safe' } }
        @{ Function = 'New-InkyReportedMail'; Params = @{ Target = @(@{ RecordId = 'r1' }, @{ record_id = 'r2'; item_ids = @('i1') }); Verdict = 'spam' }; Method = 'POST'; Uri = '/beta/reported_mail:remediate'; Query = ''; Body = @{ targets = @(@{ record_id = 'r1' }, @{ record_id = 'r2'; item_ids = @('i1') }); verdict = 'spam' } }
        @{ Function = 'New-InkyReportedMail'; Params = @{ Target = @(@{ RecordId = 'r1' }); Dismiss = $true }; Method = 'POST'; Uri = '/beta/reported_mail:dismiss'; Query = ''; Body = @{ targets = @(@{ record_id = 'r1' }) } }
        @{ Function = 'New-InkyReportedMailAction'; Params = @{ TeamId = 't1'; RecordId = 'r1'; ItemId = 'i1'; ActionId = 'allow_sender' }; Method = 'POST'; Uri = '/beta/teams/t1/reported_mail/r1/items/i1/actions:apply'; Query = ''; Body = @{ action_id = 'allow_sender' } }
        @{ Function = 'New-InkyReportedMailReport'; Params = @{ TeamId = 't1'; RecordId = 'r1'; ItemId = 'i1'; ReportId = 5; Status = 'confirmed' }; Method = 'POST'; Uri = '/beta/teams/t1/reported_mail/r1/items/i1/reports/5:review'; Query = ''; Body = @{ status = 'confirmed' } }

        #Messages, statistics, & reference
        @{ Function = 'Get-InkyMessage';   Params = @{ TeamId = 't1'; Reason = 'a','b'; Detail = $true; ThreatLevel = 'danger'; Reported = $false; Since = (& $Utc '2026-01-02T03:04:05') }; Method = 'GET'; Uri = '/beta/teams/t1/messages'; Query = '?detail=true&reason=a&reason=b&reported=false&since=2026-01-02T03%3A04%3A05Z&threat_level=danger' }
        @{ Function = 'Get-InkyMessage';   Params = @{ TeamId = 't1'; AllResults = $true };           Method = 'GET';    Uri = '/beta/teams/t1/messages';                 Query = '?limit=100'; AllResults = $true; DataProperty = 'messages' }
        @{ Function = 'Get-InkyStatistic'; Params = @{ TeamId = 't1'; Since = [datetime]'2026-01-01'; Until = [datetime]'2026-01-31' }; Method = 'GET'; Uri = '/beta/teams/t1/statistics'; Query = '?since=2026-01-01&until=2026-01-31' }
        @{ Function = 'Get-InkyStatistic'; Params = @{ TeamId = 't1'; ByReason = $true; Reason = 'x','y' }; Method = 'GET'; Uri = '/beta/teams/t1/statistics/reasons'; Query = '?reason=x&reason=y' }
        @{ Function = 'Get-InkyStatistic'; Params = @{ TeamId = 't1'; ByResultCategory = $true };     Method = 'GET';    Uri = '/beta/teams/t1/statistics/result_categories'; Query = '' }
        @{ Function = 'Get-InkyResultType'; Params = @{};                                             Method = 'GET';    Uri = '/beta/result_types';                      Query = '' }

    )

}

BeforeAll {

    $RootPath = ($PSCommandPath -split '[\\/]tests[\\/]')[0]

    if (-not $Version) { $Version = (Import-PowerShellDataFile -Path (Join-Path -Path $RootPath -ChildPath "$ModuleName/$ModuleName.psd1")).ModuleVersion }

    switch ($BuildTarget) {
        'built'     { $ModulePath = Join-Path -Path $RootPath -ChildPath "build/$ModuleName/$Version" }
        'notBuilt'  { $ModulePath = Join-Path -Path $RootPath -ChildPath "$ModuleName" }
    }

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }

    Import-Module -Name (Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1") -ErrorAction Stop *> $null

    # Key order of hashtables is not stable between PowerShell versions so bodies are compared as key sorted JSON
    function ConvertTo-SortedJson {
        param ($InputObject)

        if ($null -eq $InputObject) { return 'null' }

        if ($InputObject -is [System.Collections.IDictionary] -or $InputObject -is [System.Management.Automation.PSCustomObject]) {
            $Pairs = if ($InputObject -is [System.Collections.IDictionary]) { $InputObject.Keys } else { $InputObject.PSObject.Properties.Name }
            $Items = foreach ($Key in ($Pairs | Sort-Object)) { '"{0}":{1}' -f $Key, (ConvertTo-SortedJson -InputObject $InputObject.$Key) }
            return '{' + ($Items -join ',') + '}'
        }

        if ($InputObject -is [System.Collections.IEnumerable] -and $InputObject -isnot [string]) {
            return '[' + ((@($InputObject) | ForEach-Object { ConvertTo-SortedJson -InputObject $_ }) -join ',') + ']'
        }

        return ConvertTo-Json -InputObject $InputObject -Compress
    }

}

AfterAll {
    Remove-Variable -Name InkyTestCall -Scope Global -ErrorAction SilentlyContinue

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] public functions with [ $PesterTestName ]" -Tag @('public','endpoints') {

    BeforeAll {
        # Safety net: a unit test must never reach a real API, every request has to be mocked
        Mock Invoke-RestMethod -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
        Mock Invoke-WebRequest -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
    }

    Context "Calls the expected endpoint" {

        BeforeEach {
            $global:InkyTestCall = $null

            Mock Invoke-InkyRequest -ModuleName $ModuleName {
                $global:InkyTestCall = [PSCustomObject]@{
                    Method          = $Method
                    ResourceURI     = $ResourceURI
                    UriFilter       = $UriFilter
                    Data            = $Data
                    AllResults      = [bool]$AllResults
                    DataProperty    = $DataProperty
                    NoAuth          = [bool]$NoAuthentication
                }
            }
        }

        It "[ <Function> ] <Method> <Uri><Query>" -ForEach $Cases {

            $Parameters = $Params
            if ($Method -ne 'GET') { $Parameters = @{ Confirm = $false } + $Params }

            & $Function @Parameters

            $Call = $global:InkyTestCall
            $Call                   | Should -Not -BeNullOrEmpty
            $Call.Method            | Should -Be $Method
            $Call.ResourceURI       | Should -Be $Uri
            ConvertTo-InkyQueryString -UriFilter $Call.UriFilter | Should -Be $Query

            if ($AllResults)    { $Call.AllResults | Should -BeTrue; $Call.DataProperty | Should -Be $DataProperty }

            if ($Body)                                  { ConvertTo-SortedJson -InputObject $Call.Data | Should -Be (ConvertTo-SortedJson -InputObject $Body) }
            elseif ($Method -in 'GET', 'DELETE')        { $Call.Data | Should -BeNullOrEmpty }

        }

        It "[ Get-InkyStatus ] Should not send the API key" {
            Get-InkyStatus

            $global:InkyTestCall.NoAuth | Should -BeTrue
        }

    }

    Context "Does not call the API with WhatIf" {

        BeforeEach {
            $global:InkyTestCall = $null
            Mock Invoke-InkyRequest -ModuleName $ModuleName { $global:InkyTestCall = 'called' }
        }

        It "[ <Function> ] Should not call the API with WhatIf" -ForEach ($Cases | Where-Object { $_.Method -ne 'GET' }) {
            & $Function @Params -WhatIf 6>$null

            $global:InkyTestCall | Should -BeNullOrEmpty
        }

    }

    Context "Write safety" {

        BeforeAll {
            $CsvRows        = @(Import-Csv -Path (Join-Path -Path (Join-Path -Path $RootPath -ChildPath 'docs') -ChildPath 'endpoints.csv'))
            $WriteFunctions = @($CsvRows | Where-Object { $_.EndpointUri -and $_.Method -ne 'GET' } | Select-Object -ExpandProperty Function -Unique)
            $ReadFunctions  = @($CsvRows | Where-Object { $_.EndpointUri -and $_.Method -eq 'GET' } | Select-Object -ExpandProperty Function -Unique)
        }

        It "Every write function supports ShouldProcess with a High ConfirmImpact" {
            $WriteFunctions.Count | Should -BeGreaterThan 0
            foreach ($FunctionName in $WriteFunctions) {
                $Binding = (Get-Command -Name $FunctionName -Module $ModuleName).ScriptBlock.Attributes | Where-Object { $_ -is [System.Management.Automation.CmdletBindingAttribute] }
                $Binding.SupportsShouldProcess  | Should -BeTrue -Because "$FunctionName changes data"
                $Binding.ConfirmImpact          | Should -Be 'High' -Because "$FunctionName changes data"
            }
        }

        It "Read functions never change data" {
            foreach ($FunctionName in $ReadFunctions) { $FunctionName | Should -Not -BeIn $WriteFunctions }
        }

        It "Every endpoint in the tracking CSV has a test case" -ForEach @{ TestedFunctions = @($Cases | ForEach-Object { $_.Function }) } {
            $CsvRows | Where-Object { $_.EndpointUri -and $_.Function -notin $TestedFunctions } | Select-Object -ExpandProperty Function | Should -BeNullOrEmpty
        }

    }

    Context "Validates parameters" {

        BeforeEach { Mock Invoke-InkyRequest -ModuleName $ModuleName {} }

        It "Should only allow the documented roles for [ Set-InkyAdmin ]" {
            { Set-InkyAdmin -TeamId t1 -Email a@b.com -Role 'god' -Confirm:$false } | Should -Throw
        }

        It "Should not mix the Days & DateRange parameter sets of [ Get-InkyUsageHistory ]" {
            { Get-InkyUsageHistory -Days 7 -StartDate '2026-01-01' -EndDate '2026-01-31' } | Should -Throw
        }

        It "Should require at least one field to modify a VIP" {
            { Set-InkyVip -TeamId t1 -EntryId 42 -Confirm:$false } | Should -Throw
        }

        It "Should require at least one field to modify an allow-list entry" {
            { Set-InkyAllowList -TeamId t1 -EntryId 7 -Confirm:$false } | Should -Throw
        }

        It "Should not allow the detection derived verdicts for [ New-InkyAllowList ]" {
            { New-InkyAllowList -TeamId t1 -ResultType 'brand_impersonation' -Sender 'a@b.com' -Confirm:$false } | Should -Throw
        }

        It "Should not allow more than 200 targets for [ New-InkyReportedMail ]" {
            $Targets = 1..201 | ForEach-Object { @{ RecordId = "r$_" } }
            { New-InkyReportedMail -Target $Targets -Verdict safe -Confirm:$false } | Should -Throw
        }

        It "Should require at least one criterion for [ New-InkyBlockList ]" {
            { New-InkyBlockList -TeamId t1 -ResultType blocked_sender -Confirm:$false } | Should -Throw
        }

        It "Should only allow valid reported mail verdicts" {
            { New-InkyReportedMail -TeamId t1 -RecordId r1 -Verdict 'maybe' -Confirm:$false } | Should -Throw
        }

    }

}
