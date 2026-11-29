function Add-InkyAPIKey {
<#
    .SYNOPSIS
        Sets your API key used to authenticate all API calls

    .DESCRIPTION
        The Add-InkyAPIKey cmdlet sets your API key which is used to
        authenticate all API calls made to Inky. The key is sent in the
        X-API-Key header and is stored in the current session as a SecureString

        Inky API keys are issued from the Inky admin console

        Partner integration keys (roles suffixed with _integration) must also
        sign every read request. Supply the shared platform secret with the
        PlatformSecret parameter and requests will be signed automatically

    .PARAMETER ApiKey
        Plain text API key

    .PARAMETER ApiKeySecureString
        Input a SecureString object containing the API key

    .PARAMETER PlatformSecret
        The shared platform secret as a SecureString

        Only required for partner integration keys

    .EXAMPLE
        Add-InkyAPIKey

        Prompts to enter in the API key which will be stored as a SecureString

    .EXAMPLE
        Add-InkyAPIKey -ApiKey '12345'

        Converts the string to a SecureString and stores it in the global variable

    .EXAMPLE
        '12345' | Add-InkyAPIKey

        Converts the string to a SecureString and stores it in the global variable

    .EXAMPLE
        Add-InkyAPIKey -ApiKeySecureString (Read-Host -AsSecureString) -PlatformSecret (Read-Host -AsSecureString)

        Stores the API key & the platform secret used to sign requests made by partner integration keys

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Add-InkyAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Prompt')]
    [Alias('Set-InkyAPIKey')]
    Param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ParameterSetName = 'AsPlainText')]
        [ValidateNotNullOrEmpty()]
        [string]$ApiKey,

        [Parameter(Mandatory = $true, ParameterSetName = 'SecureString')]
        [ValidateNotNullOrEmpty()]
        [securestring]$ApiKeySecureString,

        [Parameter(Mandatory = $false)]
        [securestring]$PlatformSecret
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {

            'AsPlainText'   { $SecureString = ConvertTo-SecureString -String $ApiKey -AsPlainText -Force }
            'SecureString'  { $SecureString = $ApiKeySecureString }
            'Prompt'        { $SecureString = Read-Host -Prompt 'Please enter your API key' -AsSecureString }

        }

        Set-Variable -Name 'InkyModuleApiKey' -Value $SecureString -Option ReadOnly -Scope Global -Force

        if ($PlatformSecret) {
            Set-Variable -Name 'InkyModulePlatformSecret' -Value $PlatformSecret -Option ReadOnly -Scope Global -Force
        }

    }

    end {}

}
