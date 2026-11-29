<#
    .SYNOPSIS
        Pester tests for the Celerium.Inky ApiKeys & BaseUri functions

    .DESCRIPTION
        Pester tests for the Celerium.Inky Add-InkyAPIKey, Get-InkyAPIKey, Remove-InkyAPIKey, Test-InkyAPIKey,
        Add-InkyBaseURI, Get-InkyBaseURI, & Remove-InkyBaseURI functions

    .PARAMETER ModuleName
        The name of the local module to import

    .PARAMETER Version
        The version of the local module to import

    .PARAMETER BuildTarget
        Which version of the module to run tests against

        Allowed values:
            'built', 'notBuilt'

    .EXAMPLE
        Invoke-Pester -Path .\tests\Private\ApiKeys\ApiKeys.Tests.ps1 -Output Detailed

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
}

#EndRegion  [ Prerequisites ]

Describe "Testing the [ $BuildTarget ] ApiKeys & BaseUri functions with [ $PesterTestName ]" -Tag @('apiKeys','baseUri') {

    BeforeAll {
        # Safety net: a unit test must never reach a real API, every request has to be mocked
        Mock Invoke-RestMethod -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
        Mock Invoke-WebRequest -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
    }

    Context "[ Add-InkyAPIKey ] testing function" {

        AfterEach { Remove-InkyAPIKey -WarningAction SilentlyContinue }

        It "Should have an alias of [ Set-InkyAPIKey ]" {
            Get-Alias -Name Set-InkyAPIKey | Should -Not -BeNullOrEmpty
        }

        It "Should store the API key as a SecureString" {
            Add-InkyAPIKey -ApiKey 'plain-key'

            $InkyModuleApiKey | Should -BeOfType [securestring]
        }

        It "Should accept a value from the pipeline" {
            'pipeline-key' | Add-InkyAPIKey

            (Get-InkyAPIKey -AsPlainText).ApiKey | Should -Be 'pipeline-key'
        }

        It "Should accept a SecureString" {
            Add-InkyAPIKey -ApiKeySecureString (ConvertTo-SecureString 'secure-key' -AsPlainText -Force)

            (Get-InkyAPIKey -AsPlainText).ApiKey | Should -Be 'secure-key'
        }

        It "Should store the platform secret when defined" {
            Add-InkyAPIKey -ApiKey 'plain-key' -PlatformSecret (ConvertTo-SecureString 'platform' -AsPlainText -Force)

            (Get-InkyAPIKey -AsPlainText).PlatformSecret | Should -Be 'platform'
        }

        It "Should not accept an empty API key" {
            { Add-InkyAPIKey -ApiKey '' } | Should -Throw
        }

    }

    Context "[ Get-InkyAPIKey ] testing function" {

        AfterEach { Remove-InkyAPIKey -WarningAction SilentlyContinue }

        It "Should warn when the API key is not set" {
            Remove-InkyAPIKey -WarningAction SilentlyContinue

            Get-InkyAPIKey -WarningVariable KeyWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $KeyWarning | Should -Not -BeNullOrEmpty
        }

        It "Should return SecureStrings by default" {
            Add-InkyAPIKey -ApiKey 'plain-key'

            (Get-InkyAPIKey).ApiKey | Should -BeOfType [securestring]
        }

        It "Should return plain text with AsPlainText" {
            Add-InkyAPIKey -ApiKey 'plain-key'

            $Result = Get-InkyAPIKey -AsPlainText
            $Result.ApiKey          | Should -Be 'plain-key'
            $Result.PlatformSecret  | Should -BeNullOrEmpty
        }

    }

    Context "[ Remove-InkyAPIKey ] testing function" {

        It "Should remove the API key & platform secret" {
            Add-InkyAPIKey -ApiKey 'plain-key' -PlatformSecret (ConvertTo-SecureString 'platform' -AsPlainText -Force)

            Remove-InkyAPIKey

            Get-Variable -Name InkyModuleApiKey -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            Get-Variable -Name InkyModulePlatformSecret -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Should not remove anything with WhatIf" {
            Add-InkyAPIKey -ApiKey 'plain-key'

            Remove-InkyAPIKey -WhatIf

            Get-Variable -Name InkyModuleApiKey -Scope Global -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty

            Remove-InkyAPIKey
        }

        It "Should warn when there is nothing to remove" {
            Remove-InkyAPIKey -WarningAction SilentlyContinue

            Remove-InkyAPIKey -WarningVariable RemoveWarning -WarningAction SilentlyContinue
            $RemoveWarning | Should -Not -BeNullOrEmpty
        }

    }

    Context "[ Test-InkyAPIKey ] testing function" {

        BeforeEach {
            Add-InkyAPIKey -ApiKey 'plain-key'
            Add-InkyBaseURI -DataCenter US
        }

        AfterEach { Remove-InkyAPIKey -WarningAction SilentlyContinue }

        It "Should return the status code of a successful call" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { $global:InkyTestApiKey = $Headers['X-API-Key']; [PSCustomObject]@{ StatusCode = 200; StatusDescription = 'OK' } }

            $Result = Test-InkyAPIKey

            $Result.StatusCode  | Should -Be 200
            $Result.URI         | Should -Be 'https://api.inkyphishfence.com/v1/me'
            # The headers are cleared after the call so the key is captured while the mock runs
            $global:InkyTestApiKey | Should -Be 'plain-key'
            Remove-Variable -Name InkyTestApiKey -Scope Global
        }

        It "Should return the error details of a failed call" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { throw 'unauthorized' }
            Mock Get-InkyErrorDetail -ModuleName $ModuleName {
                [PSCustomObject]@{ StatusCode = 401; ErrorCode = 'INVALID_API_KEY'; Message = 'Invalid or revoked API key'; Details = $null; RequestId = 'r'; RetryAfter = $null }
            }

            $Result = Test-InkyAPIKey

            $Result.StatusCode  | Should -Be 401
            $Result.ErrorCode   | Should -Be 'INVALID_API_KEY'
        }

        It "Should use a custom base uri" {
            Mock Invoke-WebRequest -ModuleName $ModuleName { [PSCustomObject]@{ StatusCode = 200; StatusDescription = 'OK' } }

            (Test-InkyAPIKey -BaseUri 'https://gateway.celerium.org').URI | Should -Be 'https://gateway.celerium.org/v1/me'
        }

    }

    Context "[ Add-InkyBaseURI ] testing function" {

        AfterEach { Remove-InkyBaseURI -WarningAction SilentlyContinue }

        It "Should have an alias of [ Set-InkyBaseURI ]" {
            Get-Alias -Name Set-InkyBaseURI | Should -Not -BeNullOrEmpty
        }

        It "Should default to the US data center" {
            Add-InkyBaseURI

            Get-InkyBaseURI | Should -Be 'https://api.inkyphishfence.com'
        }

        It "Should support the EU data center" {
            Add-InkyBaseURI -DataCenter EU

            Get-InkyBaseURI | Should -Be 'https://api.eu.inkyphishfence.com'
        }

        It "Should accept a custom uri & trim trailing slashes" {
            Add-InkyBaseURI -BaseUri 'https://gateway.celerium.org/'

            Get-InkyBaseURI | Should -Be 'https://gateway.celerium.org'
        }

        It "Should accept a value from the pipeline" {
            'https://gateway.celerium.org' | Add-InkyBaseURI

            Get-InkyBaseURI | Should -Be 'https://gateway.celerium.org'
        }

        It "Should not accept an unknown data center" {
            { Add-InkyBaseURI -DataCenter 'Mars' } | Should -Throw
        }

    }

    Context "[ Get-InkyBaseURI & Remove-InkyBaseURI ] testing functions" {

        It "Should warn when the base uri is not set" {
            Remove-InkyBaseURI -WarningAction SilentlyContinue

            Get-InkyBaseURI -WarningVariable UriWarning -WarningAction SilentlyContinue | Should -BeNullOrEmpty
            $UriWarning | Should -Not -BeNullOrEmpty
        }

        It "Should remove the base uri" {
            Add-InkyBaseURI -DataCenter US

            Remove-InkyBaseURI

            Get-Variable -Name InkyModuleBaseUri -Scope Global -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        }

        It "Should not remove the base uri with WhatIf" {
            Add-InkyBaseURI -DataCenter US

            Remove-InkyBaseURI -WhatIf

            Get-Variable -Name InkyModuleBaseUri -Scope Global -ErrorAction SilentlyContinue | Should -Not -BeNullOrEmpty

            Remove-InkyBaseURI
        }

    }

}
