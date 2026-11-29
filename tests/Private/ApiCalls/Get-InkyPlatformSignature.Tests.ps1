<#
    .SYNOPSIS
        Pester tests for the Celerium.Inky Get-InkyPlatformSignature, Get-InkyRequestHeader, & Get-InkyErrorDetail functions

    .DESCRIPTION
        Pester tests for the Celerium.Inky Get-InkyPlatformSignature, Get-InkyRequestHeader, & Get-InkyErrorDetail functions

    .PARAMETER ModuleName
        The name of the local module to import

    .PARAMETER Version
        The version of the local module to import

    .PARAMETER BuildTarget
        Which version of the module to run tests against

        Allowed values:
            'built', 'notBuilt'

    .EXAMPLE
        Invoke-Pester -Path .\tests\Private\ApiCalls\Get-InkyPlatformSignature.Tests.ps1 -Output Detailed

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

    if (Get-Module -Name $ModuleName) { Remove-Module -Name $ModuleName -Force }
}

BeforeDiscovery {
    $PesterTestName = (Get-Item -Path $PSCommandPath).Name
}

#EndRegion  [ Prerequisites ]

Describe "Testing the request authentication helpers with [ $PesterTestName ]" -Tag @('signature','apiCalls') {

    BeforeAll {
        # Safety net: a unit test must never reach a real API, every request has to be mocked
        Mock Invoke-RestMethod -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
        Mock Invoke-WebRequest -ModuleName $ModuleName { throw "Unexpected HTTP request [ $Method $Uri ] - every API call must be mocked" }
    }

    Context "[ Get-InkyPlatformSignature ] testing function" {

        BeforeAll {

            # Independent implementation of the documented canonical string used to verify the signature
            function Get-ExpectedSignature {
                param ([string]$Secret, [long]$Timestamp, [string]$Method, [string]$Target, [string]$Body)

                $Sha256     = [System.Security.Cryptography.SHA256]::Create()
                $BodyHash   = ($Sha256.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($Body)) | ForEach-Object { $_.ToString('x2') }) -join ''
                $Canonical  = "v1`n$Timestamp`n$Method`n$Target`n$BodyHash"
                $Hmac       = [System.Security.Cryptography.HMACSHA256]::new([System.Text.Encoding]::UTF8.GetBytes($Secret))
                'v1=' + (($Hmac.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($Canonical)) | ForEach-Object { $_.ToString('x2') }) -join '')
            }

            $Secret = ConvertTo-SecureString 'shared-secret' -AsPlainText -Force

        }

        It "Should sign a request without a query or body" {
            $Result = Get-InkyPlatformSignature -Method GET -Uri 'https://api.inkyphishfence.com/v1/me' -PlatformSecret $Secret -Timestamp 1700000000

            $Result['X-Inky-Timestamp'] | Should -Be '1700000000'
            $Result['X-Inky-Signature'] | Should -Be (Get-ExpectedSignature -Secret 'shared-secret' -Timestamp 1700000000 -Method 'GET' -Target '/v1/me' -Body '')
        }

        It "Should keep the raw query string & decode the path" {
            $Uri = 'https://api.inkyphishfence.com/beta/teams/a%20b/admins?email=a%40b.com&limit=5'
            $Result = Get-InkyPlatformSignature -Method GET -Uri $Uri -PlatformSecret $Secret -Timestamp 1700000000

            $Result['X-Inky-Signature'] | Should -Be (Get-ExpectedSignature -Secret 'shared-secret' -Timestamp 1700000000 -Method 'GET' -Target '/beta/teams/a b/admins?email=a%40b.com&limit=5' -Body '')
        }

        It "Should include the hash of the body" {
            $Body   = [System.Text.Encoding]::UTF8.GetBytes('{"a":1}')
            $Result = Get-InkyPlatformSignature -Method POST -Uri 'https://api.inkyphishfence.com/beta/teams/t/vips' -Body $Body -PlatformSecret $Secret -Timestamp 1700000000

            $Result['X-Inky-Signature'] | Should -Be (Get-ExpectedSignature -Secret 'shared-secret' -Timestamp 1700000000 -Method 'POST' -Target '/beta/teams/t/vips' -Body '{"a":1}')
        }

        It "Should use the current time when no timestamp is defined" {
            $Result = Get-InkyPlatformSignature -Method GET -Uri 'https://api.inkyphishfence.com/v1/me' -PlatformSecret $Secret

            [int64]$Result['X-Inky-Timestamp'] | Should -BeGreaterThan 1700000000
            $Result['X-Inky-Signature'] | Should -Match '^v1=[0-9a-f]{64}$'
        }

        It "Should throw when there is no platform secret" {
            Remove-InkyAPIKey -WarningAction SilentlyContinue

            { Get-InkyPlatformSignature -Method GET -Uri 'https://api.inkyphishfence.com/v1/me' } | Should -Throw '*platform secret is not set*'
        }

    }

    Context "[ Get-InkyRequestHeader ] testing function" {

        It "Should throw when there is no API key" {
            Remove-InkyAPIKey -WarningAction SilentlyContinue

            { Get-InkyRequestHeader -Method GET -Uri 'https://api.inkyphishfence.com/v1/me' } | Should -Throw '*API key is not set*'
        }

        It "Should return the API key header without signature headers by default" {
            Add-InkyAPIKey -ApiKey 'abc123'

            $Result = Get-InkyRequestHeader -Method GET -Uri 'https://api.inkyphishfence.com/v1/me'
            $Result['X-API-Key'] | Should -Be 'abc123'
            $Result.ContainsKey('X-Inky-Signature') | Should -BeFalse
        }

        It "Should only sign GET requests" {
            Add-InkyAPIKey -ApiKey 'abc123' -PlatformSecret (ConvertTo-SecureString 'shared-secret' -AsPlainText -Force)

            (Get-InkyRequestHeader -Method GET -Uri 'https://api.inkyphishfence.com/v1/me').ContainsKey('X-Inky-Signature') | Should -BeTrue
            (Get-InkyRequestHeader -Method POST -Uri 'https://api.inkyphishfence.com/v1/me').ContainsKey('X-Inky-Signature') | Should -BeFalse
            (Get-InkyRequestHeader -Method DELETE -Uri 'https://api.inkyphishfence.com/v1/me').ContainsKey('X-Inky-Signature') | Should -BeFalse
        }

    }

    Context "[ Get-InkyErrorDetail ] testing function" {

        It "Should parse the Inky error body & headers" {
            $ErrorRecord = [PSCustomObject]@{
                Exception       = [PSCustomObject]@{
                    Message     = 'Response status code does not indicate success'
                    Response    = [PSCustomObject]@{
                        StatusCode  = 404
                        Headers     = @{ 'X-Request-Id' = 'req-1' }
                    }
                }
                ErrorDetails    = [PSCustomObject]@{ Message = '{"error":{"code":"NOT_FOUND","message":"Team not found.","details":{"team":"x"}}}' }
            }

            $Result = Get-InkyErrorDetail -ErrorRecord $ErrorRecord

            $Result.StatusCode  | Should -Be 404
            $Result.ErrorCode   | Should -Be 'NOT_FOUND'
            $Result.Message     | Should -Be 'Team not found.'
            $Result.RequestId   | Should -Be 'req-1'
            $Result.RetryAfter  | Should -BeNullOrEmpty
        }

        It "Should prefer Retry-After for the retry time" {
            $ErrorRecord = [PSCustomObject]@{
                Exception       = [PSCustomObject]@{
                    Message     = 'rate limited'
                    Response    = [PSCustomObject]@{
                        StatusCode  = 429
                        Headers     = @{ 'Retry-After' = '7'; 'X-RateLimit-Reset' = '1' }
                    }
                }
                ErrorDetails    = [PSCustomObject]@{ Message = '{"error":{"code":"RATE_LIMITED","message":"Slow down"}}' }
            }

            (Get-InkyErrorDetail -ErrorRecord $ErrorRecord).RetryAfter | Should -Be 7
        }

        It "Should calculate the retry time from the rate limit reset" {
            $Reset = [System.DateTimeOffset]::UtcNow.ToUnixTimeSeconds() + 30
            $ErrorRecord = [PSCustomObject]@{
                Exception       = [PSCustomObject]@{
                    Message     = 'rate limited'
                    Response    = [PSCustomObject]@{
                        StatusCode  = 429
                        Headers     = @{ 'X-RateLimit-Reset' = [string]$Reset }
                    }
                }
                ErrorDetails    = $null
            }

            $RetryAfter = (Get-InkyErrorDetail -ErrorRecord $ErrorRecord).RetryAfter
            $RetryAfter | Should -BeGreaterOrEqual 28
            $RetryAfter | Should -BeLessOrEqual 31
        }

        It "Should fall back to the exception message when the body is not JSON" {
            $ErrorRecord = [PSCustomObject]@{
                Exception       = [PSCustomObject]@{ Message = 'The operation timed out'; Response = $null }
                ErrorDetails    = $null
            }

            $Result = Get-InkyErrorDetail -ErrorRecord $ErrorRecord

            $Result.StatusCode | Should -BeNullOrEmpty
            $Result.Message    | Should -Be 'The operation timed out'
        }

    }

}
