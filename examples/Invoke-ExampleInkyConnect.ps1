<#
.SYNOPSIS
    Connects to the Inky API & validates the connection

.DESCRIPTION
    Shows how to define the API key & data center, test the connection, check the
    health of the API, & inspect the API key

    The API key is read from the INKY_API_KEY environment variable or prompted for.
    Never hard code API keys in scripts

.PARAMETER DataCenter
    The Inky data center to use

    Allowed values: US, EU

.EXAMPLE
    .\Invoke-ExampleInkyConnect.ps1

    Connects to the US data center & prints the API key details

.EXAMPLE
    .\Invoke-ExampleInkyConnect.ps1 -DataCenter EU -Verbose

    Connects to the EU data center

.NOTES
    Read-only example. No data is changed

.LINK
    https://docs.inkyphishfence.com/api
#>

#Requires -Version 5.1

[CmdletBinding()]
param (
    [Parameter()]
    [ValidateSet('US', 'EU')]
    [string]$DataCenter = 'US'
)

Import-Module Celerium.Inky -ErrorAction Stop

Add-InkyBaseURI -DataCenter $DataCenter

if ($env:INKY_API_KEY) { Add-InkyAPIKey -ApiKey $env:INKY_API_KEY }
else                   { Add-InkyAPIKey }

# Optional: partner integration keys must also sign reads with the shared platform secret
# Add-InkyAPIKey -ApiKeySecureString (Read-Host -AsSecureString) -PlatformSecret (Read-Host -AsSecureString)

Test-InkyAPIKey

Get-InkyStatus

Get-InkyMe

# Optional: save the settings for the current user so they load automatically next time
# Export-InkyModuleSettings
