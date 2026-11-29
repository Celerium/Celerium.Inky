<#
.SYNOPSIS
    Read-only live tests for the Celerium.Inky module

.DESCRIPTION
    The live tests make a small number of real GET requests (about 15, spaced 500 ms apart) against the
    Inky API to confirm that the read-only functions work with a real account

    The tests are tagged 'Live' & are skipped unless the INKY_API_KEY environment variable is set. The
    INKY_BASE_URI environment variable is optional (the US data center is used by default)

    No write function (New-, Set-, Remove-) is ever called. Messages & reported mail can contain email
    content so only the shape of the responses (property names, counts, & types) is checked & no response
    body is ever written to the output

    Team scoped tests are skipped when the account does not return a team, they are never run unscoped

.PARAMETER ModuleName
    The name of the local module to import

.PARAMETER Version
    The version of the local module to import

.PARAMETER BuildTarget
    Which version of the module to run tests against

    Allowed values:
        'built', 'notBuilt'

.EXAMPLE
    $env:INKY_API_KEY = '<key>'
    .\build\Invoke-PesterTests.ps1 -Version 2.0.0 -BuildTarget built -IncludeTag Live -ExcludeTag Online

    Runs the live tests against the built module

.INPUTS
    N/A

.OUTPUTS
    N/A

.LINK
    https://celerium.org

#>

#Requires -Version 5.1
#Requires -Modules @{ ModuleName='Pester'; ModuleVersion='6.0.0' }

[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [ValidateNotNullOrEmpty()]
    [string]$ModuleName = 'Celerium.Inky',

    [Parameter(Mandatory=$true)]
    [ValidateNotNullOrEmpty()]
    [string]$Version,

    [Parameter(Mandatory=$true)]
    [ValidateSet('built','notBuilt')]
    [string]$BuildTarget
)

BeforeDiscovery {
    $PesterTestName     = (Get-Item -Path $PSCommandPath).Name
    $LiveConfigured     = [bool]$env:INKY_API_KEY
}

BeforeAll {

    $TestsPath = $PSScriptRoot
    while ($TestsPath -and -not (Test-Path -Path (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1'))) { $TestsPath = Split-Path -Path $TestsPath -Parent }
    . (Join-Path -Path $TestsPath -ChildPath 'TestHelper.ps1')

    function Invoke-LiveRead {
        # Runs one read-only request, a missing permission (403) skips the test instead of failing it
        param ([scriptblock]$Request)

        Start-Sleep -Milliseconds 500

        try { return (& $Request) }
        catch {
            if ($_.Exception.Message -match '\b403\b') { Set-ItResult -Skipped -Because 'the API key does not have the permission for this endpoint'; return }
            throw
        }
    }

    if ($env:INKY_API_KEY) {

        Import-TestModule -ModuleName $ModuleName -Version $Version -BuildTarget $BuildTarget -KeepEnvironment
        if (-not $env:INKY_BASE_URI) { Add-InkyBaseURI }

        # The first team & the first leaf team (kind team, organization nodes hold no mailboxes) are used by the
        # team scoped tests, they are $null when the account does not return one & those tests are then skipped
        Start-Sleep -Milliseconds 500
        $Teams = @()
        try { $Teams = @((Get-InkyTeam -Limit 25).teams) }
        catch { Write-Warning "Unable to list the teams - $($_.Exception.Message)" }
        $FirstTeam      = $Teams | Select-Object -First 1
        $FirstTeamId    = if ($FirstTeam) { $FirstTeam.team_id } else { $null }
        $LeafTeamId     = $Teams | Where-Object { $_.kind -eq 'team' } | Select-Object -First 1 -ExpandProperty team_id

    }

}

AfterAll {
    Remove-TestModule -ModuleName $ModuleName
}

Describe "Testing the live read-only functions of [ $ModuleName ] with [ $PesterTestName ]" -Tag @('Live') -Skip:(-not $LiveConfigured) {

    Context "Status & Authentication" {

        It "Get-InkyStatus returns the API status without authentication" {
            $Response = Invoke-LiveRead { Get-InkyStatus }
            $Response.status | Should -BeOfType [string]
        }

        It "Get-InkyMe returns the API key details" {
            $Response = Invoke-LiveRead { Get-InkyMe }
            $Response.PSObject.Properties.Name | Should -Contain 'teamid'
            $Response.PSObject.Properties.Name | Should -Contain 'permissions'
        }

        It "Rejects an invalid API key with a 401 status code" {
            $Saved = $InkyModuleApiKey
            try {
                Add-InkyAPIKey -ApiKey 'celerium-invalid-key'
                Start-Sleep -Milliseconds 500
                { Get-InkyMe -WarningAction SilentlyContinue } | Should -Throw '*401*'
            }
            finally { Add-InkyAPIKey -ApiKeySecureString $Saved }
        }

    }

    Context "Teams & Usage" {

        It "Get-InkyTeam returns the teams" {
            if (-not $FirstTeam) { Set-ItResult -Skipped -Because 'the account did not return a team'; return }
            $Teams.Count | Should -BeLessOrEqual 25
            $FirstTeamId | Should -BeOfType [string]
            $FirstTeam.kind | Should -BeIn @('org', 'team')
        }

        It "Get-InkyTeam gets a single team" {
            if (-not $FirstTeamId) { Set-ItResult -Skipped -Because 'the account did not return a team'; return }
            $Response = Invoke-LiveRead { Get-InkyTeam -TeamId $FirstTeamId }
            $Response.team_id | Should -Be $FirstTeamId
        }

        It "Get-InkyUsage returns the usage summary" {
            $Response = Invoke-LiveRead { Get-InkyUsage -Limit 1 }
            if ($null -eq $Response) { return }
            $Response.PSObject.Properties.Name | Should -Contain 'teams'
            @($Response.teams).Count | Should -BeLessOrEqual 1
        }

    }

    Context "Beta read-only endpoints" {

        It "Get-InkyResultType returns the result types" {
            $Response = Invoke-LiveRead { Get-InkyResultType }
            if ($null -eq $Response) { return }
            @($Response.result_types).Count | Should -BeGreaterThan 0
        }

        It "Get-InkyAdmin returns at most the requested page size" {
            $Response = Invoke-LiveRead { Get-InkyAdmin -Limit 1 }
            if ($null -eq $Response) { return }
            $Response.PSObject.Properties.Name | Should -Contain 'admins'
            @($Response.admins).Count | Should -BeLessOrEqual 1
        }

        It "Get-InkyVip returns at most the requested page size" {
            $Response = Invoke-LiveRead { Get-InkyVip -Limit 1 }
            if ($null -eq $Response) { return }
            $Response.PSObject.Properties.Name | Should -Contain 'vips'
            @($Response.vips).Count | Should -BeLessOrEqual 1
        }

        It "Get-InkyAllowList returns at most the requested page size" {
            $Response = Invoke-LiveRead { Get-InkyAllowList -Limit 1 }
            if ($null -eq $Response) { return }
            $Response.PSObject.Properties.Name | Should -Contain 'allow_list'
            @($Response.allow_list).Count | Should -BeLessOrEqual 1
        }

        It "Get-InkyBlockList returns at most the requested page size" {
            $Response = Invoke-LiveRead { Get-InkyBlockList -Limit 1 }
            if ($null -eq $Response) { return }
            $Response.PSObject.Properties.Name | Should -Contain 'block_list'
            @($Response.block_list).Count | Should -BeLessOrEqual 1
        }

        It "Get-InkyStatistic returns the daily statistics of a team" {
            if (-not $LeafTeamId) { Set-ItResult -Skipped -Because 'the account did not return a leaf team (kind team)'; return }
            $Response = Invoke-LiveRead { Get-InkyStatistic -TeamId $LeafTeamId }
            if ($null -eq $Response) { return }
            $Response.PSObject.Properties.Name | Should -Contain 'days'
        }

        It "Get-InkyReportedMail returns at most the requested page size (shape only)" {
            $Response = Invoke-LiveRead { Get-InkyReportedMail -Limit 1 }
            if ($null -eq $Response) { return }
            $Response.PSObject.Properties.Name | Should -Contain 'records'
            @($Response.records).Count | Should -BeLessOrEqual 1
        }

        It "Get-InkyMessage returns at most the requested page size of a team (shape only)" {
            if (-not $LeafTeamId) { Set-ItResult -Skipped -Because 'the account did not return a leaf team (kind team)'; return }
            $Response = Invoke-LiveRead { Get-InkyMessage -TeamId $LeafTeamId -Limit 1 }
            if ($null -eq $Response) { return }
            $Response.PSObject.Properties.Name | Should -Contain 'messages'
            @($Response.messages).Count | Should -BeLessOrEqual 1
        }

    }

}
