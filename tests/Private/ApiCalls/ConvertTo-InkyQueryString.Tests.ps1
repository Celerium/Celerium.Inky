<#
    .SYNOPSIS
        Pester tests for the Celerium.Inky ConvertTo-InkyQueryString function

    .DESCRIPTION
        Pester tests for the Celerium.Inky ConvertTo-InkyQueryString function

    .PARAMETER ModuleName
        The name of the local module to import

    .PARAMETER Version
        The version of the local module to import

    .PARAMETER BuildTarget
        Which version of the module to run tests against

        Allowed values:
            'built', 'notBuilt'

    .EXAMPLE
        Invoke-Pester -Path .\tests\Private\ApiCalls\ConvertTo-InkyQueryString.Tests.ps1 -Output Detailed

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
    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
    $CommandName = $PesterTestName -replace '.Tests.ps1',''
}

#EndRegion  [ Prerequisites ]

Describe "Testing [ $CommandName ] function with [ $PesterTestName ]" -Tag @('queryString','apiCalls') {

    BeforeAll {
        # Safety net: a unit test must never reach a real API, every request has to be mocked
        Mock Invoke-RestMethod -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
        Mock Invoke-WebRequest -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
    }

    Context "[ $CommandName ] testing function" {

        It "Should return an empty string when there is no filter" {
            ConvertTo-InkyQueryString | Should -BeExactly ''
            ConvertTo-InkyQueryString -UriFilter @{} | Should -BeExactly ''
        }

        It "Should format a single value" {
            ConvertTo-InkyQueryString -UriFilter @{ limit = 50 } | Should -BeExactly '?limit=50'
        }

        It "Should sort keys so the output is deterministic" {
            ConvertTo-InkyQueryString -UriFilter @{ z = 1; a = 2; m = 3 } | Should -BeExactly '?a=2&m=3&z=1'
        }

        It "Should repeat the key for arrays" {
            ConvertTo-InkyQueryString -UriFilter @{ reason = 'spam_content','phishing_content' } | Should -BeExactly '?reason=spam_content&reason=phishing_content'
        }

        It "Should convert booleans to lowercase" {
            ConvertTo-InkyQueryString -UriFilter @{ enabled = $true; reported = $false } | Should -BeExactly '?enabled=true&reported=false'
        }

        It "Should convert dates to UTC ISO-8601" {
            $Date = [datetime]::SpecifyKind([datetime]'2026-01-02T03:04:05', [System.DateTimeKind]::Utc)
            ConvertTo-InkyQueryString -UriFilter @{ since = $Date } | Should -BeExactly '?since=2026-01-02T03%3A04%3A05Z'
        }

        It "Should url encode values" {
            ConvertTo-InkyQueryString -UriFilter @{ email = 'a+b@c.com'; search = 'two words' } | Should -BeExactly '?email=a%2Bb%40c.com&search=two%20words'
        }

        It "Should skip null & empty values" {
            ConvertTo-InkyQueryString -UriFilter @{ a = $null; b = ''; c = 1 } | Should -BeExactly '?c=1'
            ConvertTo-InkyQueryString -UriFilter @{ a = $null } | Should -BeExactly ''
        }

    }

}
