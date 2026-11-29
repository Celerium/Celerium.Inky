function Get-InkyRequestHeader {
<#
    .SYNOPSIS
        Builds the request headers used to authenticate an Inky API call

    .DESCRIPTION
        The Get-InkyRequestHeader cmdlet builds the headers used to authenticate
        an Inky API call

        The API key is sent in the X-API-Key header. When a platform secret has been
        defined with Add-InkyAPIKey, read (GET) requests are also signed with the
        X-Inky-Timestamp & X-Inky-Signature headers as required by partner
        integration keys. Writes are never signed

        This is an internal helper function used by Invoke-InkyRequest & Test-InkyAPIKey

    .PARAMETER Method
        The HTTP method of the request

    .PARAMETER Uri
        The full request uri including any query string

    .PARAMETER Body
        The exact body bytes which will be sent with the request

    .EXAMPLE
        Get-InkyRequestHeader -Method GET -Uri 'https://api.inkyphishfence.com/v1/me'

        Returns a hashtable of headers to send with the request

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyRequestHeader.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [OutputType([hashtable])]
    Param (
        [Parameter(Mandatory = $true)]
        [ValidateSet('GET', 'POST', 'PATCH', 'PUT', 'DELETE')]
        [string]$Method,

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$Uri,

        [Parameter(Mandatory = $false)]
        [AllowNull()]
        [byte[]]$Body
    )

    begin {}

    process {

        if (-not $InkyModuleApiKey) {
            throw 'The Inky API key is not set. Run Add-InkyAPIKey to set the API key'
        }

        $Headers = @{
            'X-API-Key' = [System.Net.NetworkCredential]::new('', $InkyModuleApiKey).Password
            'Accept'    = 'application/json'
        }

        if ($Method -eq 'GET' -and $InkyModulePlatformSecret) {
            $Signature = Get-InkyPlatformSignature -Method $Method -Uri $Uri -Body $Body
            foreach ($Key in $Signature.Keys) { $Headers[$Key] = $Signature[$Key] }
        }

        return $Headers

    }

    end {}

}
