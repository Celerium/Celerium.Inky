<#
    .SYNOPSIS
        Pester tests for the Celerium.Inky Invoke-InkyRequest function

    .DESCRIPTION
        Pester tests for the Celerium.Inky Invoke-InkyRequest function. Invoke-RestMethod is
        mocked so no API calls are made

    .PARAMETER ModuleName
        The name of the local module to import

    .PARAMETER Version
        The version of the local module to import

    .PARAMETER BuildTarget
        Which version of the module to run tests against

        Allowed values:
            'built', 'notBuilt'

    .EXAMPLE
        Invoke-Pester -Path .\tests\Private\ApiCalls\Invoke-InkyRequest.Tests.ps1 -Output Detailed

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

BeforeAll {

    $RootPath = ($PSCommandPath -split '[\\/]tests[\\/]')[0]

    if (-not $Version) { $Version = (Import-PowerShellDataFile -Path (Join-Path -Path $RootPath -ChildPath "$ModuleName/$ModuleName.psd1")).ModuleVersion }

    switch ($BuildTarget) {
        'built'     { $ModulePath = Join-Path -Path $RootPath -ChildPath "build/$ModuleName/$Version" }
        'notBuilt'  { $ModulePath = Join-Path -Path $RootPath -ChildPath "$ModuleName" }
    }

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }

    Import-Module -Name (Join-Path -Path $ModulePath -ChildPath "$ModuleName.psd1") -ErrorAction Stop *> $null

}

AfterAll {
    Remove-InkyAPIKey -WarningAction SilentlyContinue
    Remove-InkyBaseURI -WarningAction SilentlyContinue

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

#EndRegion  [ Prerequisites ]

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('invokeRequest','apiCalls') {

    BeforeAll {
        # Safety net: a unit test must never reach a real API, every request has to be mocked
        Mock Invoke-RestMethod -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
        Mock Invoke-WebRequest -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
    }

    BeforeEach {
        Add-InkyAPIKey -ApiKey 'unit-test-key'
        Add-InkyBaseURI -DataCenter US
    }

    Context "[ $CommandName ] request construction" {

        It "Should send a GET to the base uri with the API key header" {
            Mock Invoke-RestMethod -ModuleName $ModuleName { [PSCustomObject]@{ status = 'ok' } }

            $Result = Invoke-InkyRequest -Method GET -ResourceURI '/v1/me' -WarningAction SilentlyContinue

            $Result.status | Should -Be 'ok'
            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and
                $Uri -eq 'https://api.inkyphishfence.com/v1/me' -and
                $Headers['X-API-Key'] -eq 'unit-test-key' -and
                $null -eq $Body
            }
        }

        It "Should use the defined base uri" {
            Mock Invoke-RestMethod -ModuleName $ModuleName { [PSCustomObject]@{ status = 'ok' } }
            Add-InkyBaseURI -DataCenter EU

            Invoke-InkyRequest -Method GET -ResourceURI '/v1/me' > $null

            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Uri -eq 'https://api.eu.inkyphishfence.com/v1/me'
            }
        }

        It "Should append the query string" {
            Mock Invoke-RestMethod -ModuleName $ModuleName { [PSCustomObject]@{ status = 'ok' } }

            Invoke-InkyRequest -Method GET -ResourceURI '/v1/teams' -UriFilter @{ limit = 5; cursor = 'abc' } > $null

            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Uri -eq 'https://api.inkyphishfence.com/v1/teams?cursor=abc&limit=5'
            }
        }

        It "Should send a JSON body for POST requests" {
            Mock Invoke-RestMethod -ModuleName $ModuleName { [PSCustomObject]@{ status = 'ok' } }

            Invoke-InkyRequest -Method POST -ResourceURI '/beta/teams/t/vips' -Data @{ first_name = 'Jane'; email = 'jane@cust.com' } > $null

            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and
                $ContentType -like 'application/json*' -and
                ([System.Text.Encoding]::UTF8.GetString($Body) | ConvertFrom-Json).email -eq 'jane@cust.com'
            }
        }

        It "Should not send the API key when NoAuthentication is used" {
            Mock Invoke-RestMethod -ModuleName $ModuleName { [PSCustomObject]@{ status = 'ok' } }

            Invoke-InkyRequest -Method GET -ResourceURI '/v1/status' -NoAuthentication > $null

            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                -not $Headers.ContainsKey('X-API-Key')
            }
        }

        It "Should sign GET requests when a platform secret is defined" {
            Mock Invoke-RestMethod -ModuleName $ModuleName { [PSCustomObject]@{ status = 'ok' } }
            Add-InkyAPIKey -ApiKey 'unit-test-key' -PlatformSecret (ConvertTo-SecureString 'secret' -AsPlainText -Force)

            Invoke-InkyRequest -Method GET -ResourceURI '/v1/me' > $null
            Invoke-InkyRequest -Method POST -ResourceURI '/beta/teams/t/vips' -Data @{ a = 1 } > $null

            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'GET' -and $Headers['X-Inky-Signature'] -match '^v1=[0-9a-f]{64}$' -and $Headers['X-Inky-Timestamp'] -match '^\d+$'
            }
            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter {
                $Method -eq 'POST' -and -not $Headers.ContainsKey('X-Inky-Signature')
            }
        }

        It "Should throw when the API key is not set" {
            Mock Invoke-RestMethod -ModuleName $ModuleName { [PSCustomObject]@{ status = 'ok' } }
            Remove-InkyAPIKey -WarningAction SilentlyContinue

            { Invoke-InkyRequest -Method GET -ResourceURI '/v1/me' } | Should -Throw '*API key is not set*'
            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 0 -Exactly
        }

    }

    Context "[ $CommandName ] pagination" {

        It "Should follow the cursor & merge every page" {
            $global:InkyTestPage = 0
            Mock Invoke-RestMethod -ModuleName $ModuleName {
                $global:InkyTestPage++
                switch ($global:InkyTestPage) {
                    1 { [PSCustomObject]@{ pagination = [PSCustomObject]@{ next_cursor = 'c2'; limit = 2 }; teams = @('a','b') } }
                    2 { [PSCustomObject]@{ pagination = [PSCustomObject]@{ next_cursor = 'c3'; limit = 2 }; teams = @('c','d') } }
                    3 { [PSCustomObject]@{ pagination = [PSCustomObject]@{ next_cursor = $null; limit = 2 }; teams = @('e') } }
                }
            }

            $Result = Invoke-InkyRequest -Method GET -ResourceURI '/v1/teams' -AllResults -DataProperty teams

            $Result.teams | Should -Be @('a','b','c','d','e')
            $Result.pagination.next_cursor | Should -BeNullOrEmpty
            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 3 -Exactly
            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Uri -like '*cursor=c3*' }

            Remove-Variable -Name InkyTestPage -Scope Global
        }

        It "Should detect the paginated property when DataProperty is not defined" {
            Mock Invoke-RestMethod -ModuleName $ModuleName {
                [PSCustomObject]@{ pagination = [PSCustomObject]@{ next_cursor = $null; limit = 2 }; admins = @('a','b') }
            }

            (Invoke-InkyRequest -Method GET -ResourceURI '/beta/admins' -AllResults).admins | Should -Be @('a','b')
        }

        It "Should only call the API once without AllResults" {
            Mock Invoke-RestMethod -ModuleName $ModuleName {
                [PSCustomObject]@{ pagination = [PSCustomObject]@{ next_cursor = 'more'; limit = 1 }; teams = @('a') }
            }

            $Result = Invoke-InkyRequest -Method GET -ResourceURI '/v1/teams'

            $Result.pagination.next_cursor | Should -Be 'more'
            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly
        }

    }

    Context "[ $CommandName ] error handling" {

        It "Should throw the Inky error details" {
            Mock Invoke-RestMethod -ModuleName $ModuleName { throw 'boom' }
            Mock Get-InkyErrorDetail -ModuleName $ModuleName {
                [PSCustomObject]@{ StatusCode = 404; ErrorCode = 'NOT_FOUND'; Message = 'Team not found.'; Details = $null; RequestId = 'abc123'; RetryAfter = $null }
            }

            { Invoke-InkyRequest -Method GET -ResourceURI '/v1/teams/x' -WarningAction SilentlyContinue } |
                Should -Throw '*404 NOT_FOUND*Team not found.*abc123*'
            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly
        }

        It "Should retry rate limited requests" {
            $global:InkyTestCall = 0
            Mock Invoke-RestMethod -ModuleName $ModuleName {
                $global:InkyTestCall++
                if ($global:InkyTestCall -eq 1) { throw 'rate limited' }
                [PSCustomObject]@{ status = 'ok' }
            }
            Mock Get-InkyErrorDetail -ModuleName $ModuleName {
                [PSCustomObject]@{ StatusCode = 429; ErrorCode = 'RATE_LIMITED'; Message = 'Slow down'; Details = $null; RequestId = 'r1'; RetryAfter = 1 }
            }
            Mock Start-Sleep -ModuleName $ModuleName {}

            (Invoke-InkyRequest -Method GET -ResourceURI '/v1/me' -WarningAction SilentlyContinue).status | Should -Be 'ok'

            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 2 -Exactly
            Should -Invoke -CommandName Start-Sleep -ModuleName $ModuleName -Times 1 -Exactly -ParameterFilter { $Seconds -eq 1 }

            Remove-Variable -Name InkyTestCall -Scope Global
        }

        It "Should stop retrying after the maximum attempts" {
            Mock Invoke-RestMethod -ModuleName $ModuleName { throw 'unavailable' }
            Mock Get-InkyErrorDetail -ModuleName $ModuleName {
                [PSCustomObject]@{ StatusCode = 503; ErrorCode = 'SERVICE_OVERLOADED'; Message = 'Busy'; Details = $null; RequestId = 'r2'; RetryAfter = 1 }
            }
            Mock Start-Sleep -ModuleName $ModuleName {}

            { Invoke-InkyRequest -Method GET -ResourceURI '/v1/me' -MaxRetry 2 -WarningAction SilentlyContinue } | Should -Throw '*503*'
            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 2 -Exactly
        }

        It "Should never retry a [ <Method> ] write request" -ForEach @( @{ Method = 'POST' }, @{ Method = 'PATCH' }, @{ Method = 'DELETE' } ) {
            Mock Invoke-RestMethod -ModuleName $ModuleName { throw 'rate limited' }
            Mock Get-InkyErrorDetail -ModuleName $ModuleName {
                [PSCustomObject]@{ StatusCode = 429; ErrorCode = 'RATE_LIMITED'; Message = 'Slow down'; Details = $null; RequestId = 'r4'; RetryAfter = 1 }
            }
            Mock Start-Sleep -ModuleName $ModuleName {}

            { Invoke-InkyRequest -Method $Method -ResourceURI '/beta/teams/t1/vips' -Data @{ email = 'a@b.com' } -WarningAction SilentlyContinue } | Should -Throw '*429*'
            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly
            Should -Invoke -CommandName Start-Sleep -ModuleName $ModuleName -Times 0 -Exactly
        }

        It "Should not retry other errors" {
            Mock Invoke-RestMethod -ModuleName $ModuleName { throw 'bad' }
            Mock Get-InkyErrorDetail -ModuleName $ModuleName {
                [PSCustomObject]@{ StatusCode = 400; ErrorCode = 'VALIDATION_ERROR'; Message = 'Bad'; Details = $null; RequestId = 'r3'; RetryAfter = $null }
            }

            { Invoke-InkyRequest -Method GET -ResourceURI '/v1/me' -WarningAction SilentlyContinue } | Should -Throw '*VALIDATION_ERROR*'
            Should -Invoke -CommandName Invoke-RestMethod -ModuleName $ModuleName -Times 1 -Exactly
        }

    }

}
