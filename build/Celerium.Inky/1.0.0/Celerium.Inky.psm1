#Region '.\Private\ApiCalls\ConvertTo-InkyQueryString.ps1' -1

function ConvertTo-InkyQueryString {
<#
    .SYNOPSIS
        Converts uri filter parameters

    .DESCRIPTION
        The ConvertTo-InkyQueryString cmdlet converts & formats uri query parameters
        from a function which are later used to make the full resource uri for
        an API call

        This is an internal helper function that ties in directly with the
        Invoke-InkyRequest & any public functions that define parameters

        Conversion rules:
            - Null or empty values are skipped
            - Arrays are sent as repeated parameters (reason=a&reason=b)
            - Booleans & switches are sent as lowercase true\false
            - DateTime values are sent as UTC ISO-8601 (yyyy-MM-ddTHH:mm:ssZ)
            - Keys are sorted alphabetically so the output is deterministic

    .PARAMETER UriFilter
        Hashtable of values to combine a functions parameters with
        the ResourceUri parameter

        This allows for the full uri query to occur

    .EXAMPLE
        ConvertTo-InkyQueryString -UriFilter $UriParameters

        Example HashTable:
            $UriParameters = @{
                'limit'     = 50
                'reason'    = 'spam_content','phishing_content'
            }

        Returns:
            ?limit=50&reason=spam_content&reason=phishing_content

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/ConvertTo-InkyQueryString.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Convert')]
    [OutputType([string])]
    Param (
        [Parameter(Mandatory = $false)]
        [hashtable]$UriFilter
    )

    begin {}

    process {

        if (-not $UriFilter -or $UriFilter.Count -eq 0) {
            return ''
        }

        $QueryParts = [System.Collections.Generic.List[string]]::new()

        foreach ($Key in ($UriFilter.Keys | Sort-Object)) {

            foreach ($Item in @($UriFilter[$Key])) {

                if ($null -eq $Item -or ($Item -is [string] -and $Item -eq '')) { continue }

                switch ($Item) {
                    { $_ -is [bool] }       { $Value = $Item.ToString().ToLowerInvariant() }
                    { $_ -is [switch] }     { $Value = ([bool]$Item).ToString().ToLowerInvariant() }
                    { $_ -is [datetime] }   { $Value = $Item.ToUniversalTime().ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [System.Globalization.CultureInfo]::InvariantCulture) }
                    default                 { $Value = [string]$Item }
                }

                $QueryParts.Add( ('{0}={1}' -f [System.Uri]::EscapeDataString($Key), [System.Uri]::EscapeDataString($Value)) ) > $null

            }

        }

        if ($QueryParts.Count -eq 0) { return '' }

        return '?' + ($QueryParts -join '&')

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\ConvertTo-InkyQueryString.ps1' 91
#Region '.\Private\ApiCalls\Get-InkyErrorDetail.ps1' -1

function Get-InkyErrorDetail {
<#
    .SYNOPSIS
        Extracts the details of a failed Inky API call

    .DESCRIPTION
        The Get-InkyErrorDetail cmdlet extracts the HTTP status code, Inky error code,
        error message, request id, & retry timing from an ErrorRecord created by a
        failed web request

        Works with the exceptions thrown by both Windows PowerShell 5.1
        (System.Net.WebException) & PowerShell 7+ (HttpResponseException)

        This is an internal helper function used by Invoke-InkyRequest

    .PARAMETER ErrorRecord
        The ErrorRecord ($_) caught from a failed Invoke-RestMethod call

    .EXAMPLE
        Get-InkyErrorDetail -ErrorRecord $_

        Returns an object describing the failed API call

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyErrorDetail.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [OutputType([PSCustomObject])]
    Param (
        [Parameter(Mandatory = $true)]
        $ErrorRecord
    )

    begin {

        # Reads a header from either an HttpHeaders (PowerShell 7+) or WebHeaderCollection (Windows PowerShell)
        function Read-Header {
            param ($Headers, [string]$Name)

            if ($null -eq $Headers) { return $null }

            if ($Headers.PSObject.Methods.Name -contains 'TryGetValues') {
                $Values = $null
                if ($Headers.TryGetValues($Name, [ref]$Values)) { return ($Values | Select-Object -First 1) }
                return $null
            }

            return $Headers[$Name]
        }

    }

    process {

        $Response   = $ErrorRecord.Exception.Response
        $StatusCode = $null
        $Headers    = $null

        if ($Response) {
            if ($null -ne $Response.StatusCode) { $StatusCode = [int]$Response.StatusCode }
            $Headers = $Response.Headers
        }

        $Body = $null
        if ($ErrorRecord.ErrorDetails -and $ErrorRecord.ErrorDetails.Message) {
            $Body = $ErrorRecord.ErrorDetails.Message
        }
        elseif ($Response -and ($Response | Get-Member -Name GetResponseStream -MemberType Method -ErrorAction SilentlyContinue)) {
            try {
                $Reader = [System.IO.StreamReader]::new( $Response.GetResponseStream() )
                $Body   = $Reader.ReadToEnd()
                $Reader.Dispose()
            }
            catch { $Body = $null }
        }

        $ErrorCode  = $null
        $Message    = $ErrorRecord.Exception.Message
        $Details    = $null

        if ($Body) {
            try {
                $Parsed = $Body | ConvertFrom-Json -ErrorAction Stop
                if ($Parsed.error) {
                    $ErrorCode  = $Parsed.error.code
                    $Message    = $Parsed.error.message
                    $Details    = $Parsed.error.details
                }
            }
            catch { Write-Verbose "The error response body was not valid JSON: $Body" }
        }

        # Seconds to wait before retrying, preferring Retry-After then the rate limit reset time
        $RetryAfter = $null
        $RetryAfterHeader = Read-Header -Headers $Headers -Name 'Retry-After'
        $ResetHeader      = Read-Header -Headers $Headers -Name 'X-RateLimit-Reset'

        if ($RetryAfterHeader -and ($RetryAfterHeader -as [double])) {
            $RetryAfter = [int][math]::Ceiling([double]$RetryAfterHeader)
        }
        elseif ($ResetHeader -and ($ResetHeader -as [int64])) {
            $Now        = [System.DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
            $RetryAfter = [int][math]::Max( ([int64]$ResetHeader - $Now), 1 )
        }

        [PSCustomObject]@{
            StatusCode  = $StatusCode
            ErrorCode   = $ErrorCode
            Message     = $Message
            Details     = $Details
            RequestId   = Read-Header -Headers $Headers -Name 'X-Request-Id'
            RetryAfter  = $RetryAfter
        }

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Get-InkyErrorDetail.ps1' 124
#Region '.\Private\ApiCalls\Get-InkyPlatformSignature.ps1' -1

function Get-InkyPlatformSignature {
<#
    .SYNOPSIS
        Builds the Inky platform signature headers for a request

    .DESCRIPTION
        The Get-InkyPlatformSignature cmdlet builds the X-Inky-Timestamp &
        X-Inky-Signature headers which are required when an API key whose role
        is suffixed with _integration (partner integration keys) reads data

        The signature is a lowercase hex HMAC-SHA256 of the canonical string below
        keyed with the shared platform secret. Fields are joined by a single LF (0x0A)

            v1 <LF> timestamp <LF> METHOD <LF> url-decoded-path[?raw-query] <LF> sha256_hex(raw_body)

        This is an internal helper function used by Get-InkyRequestHeader

    .PARAMETER Method
        The HTTP method of the request

    .PARAMETER Uri
        The full request uri including any query string

    .PARAMETER Body
        The exact body bytes which will be sent with the request

        If not defined an empty body is used

    .PARAMETER PlatformSecret
        The shared platform secret as a SecureString

        By default the value defined by Add-InkyAPIKey is used

    .PARAMETER Timestamp
        Unix time in seconds to sign with

        By default the current time is used

    .EXAMPLE
        Get-InkyPlatformSignature -Method GET -Uri 'https://api.inkyphishfence.com/v1/me'

        Returns a hashtable containing the X-Inky-Timestamp & X-Inky-Signature headers

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyPlatformSignature.html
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
        [byte[]]$Body,

        [Parameter(Mandatory = $false)]
        [securestring]$PlatformSecret = $InkyModulePlatformSecret,

        [Parameter(Mandatory = $false)]
        [int64]$Timestamp = [System.DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    )

    begin {}

    process {

        if (-not $PlatformSecret) {
            throw 'The Inky platform secret is not set. Run Add-InkyAPIKey -PlatformSecret to set the platform secret'
        }

        if ($null -eq $Body) { $Body = [byte[]]::new(0) }

        # Everything after scheme + host, kept raw so the query string is not re-encoded
        $SchemeEnd      = $Uri.IndexOf('://') + 3
        $PathStart      = $Uri.IndexOf('/', $SchemeEnd)
        $PathAndQuery   = $Uri.Substring($PathStart)

        $QueryStart = $PathAndQuery.IndexOf('?')
        if ($QueryStart -ge 0) {
            $Path   = [System.Uri]::UnescapeDataString( $PathAndQuery.Substring(0, $QueryStart) )
            $Target = $Path + $PathAndQuery.Substring($QueryStart)
        }
        else {
            $Target = [System.Uri]::UnescapeDataString($PathAndQuery)
        }

        $Sha256 = [System.Security.Cryptography.SHA256]::Create()
        try   { $BodyHash = ( $Sha256.ComputeHash($Body) | ForEach-Object { $_.ToString('x2') } ) -join '' }
        finally { $Sha256.Dispose() }

        $Canonical = (@('v1', $Timestamp, $Method.ToUpperInvariant(), $Target, $BodyHash) -join "`n")

        $Secret = [System.Net.NetworkCredential]::new('', $PlatformSecret).Password
        $Hmac   = [System.Security.Cryptography.HMACSHA256]::new( [System.Text.Encoding]::UTF8.GetBytes($Secret) )
        try   { $Signature = ( $Hmac.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($Canonical)) | ForEach-Object { $_.ToString('x2') } ) -join '' }
        finally { $Hmac.Dispose() }

        return @{
            'X-Inky-Timestamp'  = [string]$Timestamp
            'X-Inky-Signature'  = "v1=$Signature"
        }

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Get-InkyPlatformSignature.ps1' 118
#Region '.\Private\ApiCalls\Get-InkyRequestHeader.ps1' -1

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
#EndRegion '.\Private\ApiCalls\Get-InkyRequestHeader.ps1' 79
#Region '.\Private\ApiCalls\Invoke-InkyRequest.ps1' -1

function Invoke-InkyRequest {
<#
    .SYNOPSIS
        Makes an API request to Inky

    .DESCRIPTION
        The Invoke-InkyRequest cmdlet invokes an API request to the Inky API

        This is an internal function that is used by all public functions

        Authentication is handled with the X-API-Key header & partner integration
        keys are signed automatically when a platform secret has been defined

        Rate limited (429) & unavailable (503) responses of GET requests are retried
        automatically honoring the Retry-After & X-RateLimit-Reset headers. Write requests
        (POST, PATCH, DELETE) are never retried so that a change is never applied twice

    .PARAMETER Method
        Defines the type of API method to use

        Allowed values:
        'GET', 'POST', 'PATCH', 'DELETE'

    .PARAMETER ResourceURI
        Defines the resource uri (url) to use when creating the API call

        The resource uri includes the API stability prefix such as /v1 or /beta

    .PARAMETER UriFilter
        Hashtable of values to combine a functions parameters with
        the ResourceUri parameter

        This allows for the full uri query to occur

        The full resource path is made with the following data
        $InkyModuleBaseUri + $ResourceURI + ConvertTo-InkyQueryString

    .PARAMETER Data
        Object containing supported Inky method schemas

        Commonly used when creating or adjusting Inky data. Objects are converted
        to JSON, strings are assumed to already be JSON

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        The items from every page are merged into the response of the first page

    .PARAMETER DataProperty
        The name of the response properties which hold the paginated items

        If not defined the array property of the first response is used

    .PARAMETER NoAuthentication
        Do not send the API key with the request

        Used by endpoints which do not require authentication such as /v1/status

    .PARAMETER MaxRetry
        The maximum number of attempts made when a GET request is rate limited

        Write requests (POST, PATCH, DELETE) are only attempted once

        Default value: 3

    .EXAMPLE
        Invoke-InkyRequest -Method GET -ResourceURI '/v1/teams' -UriFilter $UriFilter

        Invoke a rest method against the defined resource using the provided parameters

        Example HashTable:
            $UriFilter = @{
                'limit'     = 50
            }

    .EXAMPLE
        Invoke-InkyRequest -Method GET -ResourceURI '/v1/teams' -AllResults -DataProperty teams

        Returns every team by following the pagination cursor

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Invoke-InkyRequest.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Invoke')]
    Param (
        [Parameter()]
        [ValidateSet('GET', 'POST', 'PATCH', 'DELETE')]
        [string]$Method = 'GET',

        [Parameter(Mandatory = $true)]
        [ValidateNotNullOrEmpty()]
        [string]$ResourceURI,

        [Parameter()]
        [hashtable]$UriFilter,

        [Parameter()]
        $Data,

        [Parameter()]
        [switch]$AllResults,

        [Parameter()]
        [string[]]$DataProperty,

        [Parameter()]
        [switch]$NoAuthentication,

        [Parameter()]
        [ValidateRange(1, 10)]
        [int]$MaxRetry = 3
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

        $MaxWaitSeconds = 120

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        if ($InkyModuleBaseUri) { $BaseUri = $InkyModuleBaseUri }
        else                    { $BaseUri = 'https://api.inkyphishfence.com' }

        $JsonDepth = if ($InkyModuleJSONConversionDepth) { [int]$InkyModuleJSONConversionDepth } else { 100 }

        # Body is converted once so the exact bytes sent are also the bytes that get signed
        [byte[]]$Body = $null
        if ($PSBoundParameters.ContainsKey('Data') -and $null -ne $Data) {
            if ($Data -is [string]) { $DataToJson = $Data }
            else                    { $DataToJson = ConvertTo-Json -InputObject $Data -Depth $JsonDepth -Compress }

            $Body = [System.Text.Encoding]::UTF8.GetBytes($DataToJson)
        }

        $Filter = @{}
        if ($UriFilter) { foreach ($Key in $UriFilter.Keys) { $Filter[$Key] = $UriFilter[$Key] } }

        Set-Variable -Name $QueryParameterName -Value $Filter -Scope Global -Force -Confirm:$false -WhatIf:$false

        $Collections = @{}
        $FirstResponse = $null
        $Page = 0

        do {

            $Page++
            $Uri = $BaseUri + $ResourceURI + (ConvertTo-InkyQueryString -UriFilter $Filter)

            $Attempt  = 0
            $Response = $null
            $Success  = $false

            do {

                $Attempt++

                $Headers = @{ 'Accept' = 'application/json' }
                if (-not $NoAuthentication) { $Headers = Get-InkyRequestHeader -Method $Method -Uri $Uri -Body $Body }

                $Parameters = @{
                    'Method'    = $Method
                    'Uri'       = $Uri
                    'Headers'   = $Headers
                }
                if ($InkyModuleUserAgent)   { $Parameters['UserAgent']      = $InkyModuleUserAgent }
                if ($null -ne $Body)        { $Parameters['Body']           = $Body
                                              $Parameters['ContentType']    = 'application/json; charset=utf-8' }

                # Store the request for troubleshooting without exposing secrets
                $MaskedParameters = $Parameters.Clone()
                $MaskedHeaders    = @{}
                foreach ($Key in $Headers.Keys) { $MaskedHeaders[$Key] = $Headers[$Key] }
                foreach ($Secret in 'X-API-Key', 'X-Inky-Signature') {
                    if ($MaskedHeaders.ContainsKey($Secret)) {
                        $MaskedHeaders[$Secret] = $MaskedHeaders[$Secret].Substring( 0, [Math]::Min($MaskedHeaders[$Secret].Length, 4) ) + '*******'
                    }
                }
                $MaskedParameters['Headers'] = $MaskedHeaders
                Set-Variable -Name $ParameterName -Value $MaskedParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

                try {

                    Write-Verbose "[ $FunctionName ] - $Method $Uri (page $Page, attempt $Attempt)"

                    $Response = Invoke-RestMethod @Parameters -ErrorAction Stop
                    $Success  = $true

                }
                catch {

                    $ErrorRecord = $_
                    $Detail      = Get-InkyErrorDetail -ErrorRecord $ErrorRecord

                    # Write requests are never retried
                    $CanRetry = $Method -eq 'GET' -and $Detail.StatusCode -in 429, 503 -and $Attempt -lt $MaxRetry

                    if ($CanRetry) {

                        $Wait = if ($Detail.RetryAfter) { $Detail.RetryAfter } else { [math]::Pow(2, $Attempt) * 2 }

                        if ($Wait -le $MaxWaitSeconds) {
                            Write-Warning "[ $FunctionName ] - $($Detail.StatusCode) $($Detail.ErrorCode) - waiting $Wait seconds before retry [ $Attempt/$MaxRetry ]"
                            Start-Sleep -Seconds $Wait
                            continue
                        }

                    }

                    $ErrorMessage = "Inky API error [ $($Detail.StatusCode) $($Detail.ErrorCode) ] - $($Detail.Message)"
                    if ($Detail.RequestId) { $ErrorMessage += " (X-Request-Id: $($Detail.RequestId))" }
                    $ErrorMessage += " - $Method $ResourceURI"

                    Write-Warning 'The [ Invoke_InkyRequest_Parameters, Invoke_InkyRequest_ParametersQuery, & CmdletName_Parameters ] variables can provide extra details'

                    $ErrorId = if ($Detail.ErrorCode) { $Detail.ErrorCode } else { 'InkyApiError' }
                    $NewError = [System.Management.Automation.ErrorRecord]::new(
                        [System.Exception]::new($ErrorMessage, $ErrorRecord.Exception),
                        $ErrorId,
                        [System.Management.Automation.ErrorCategory]::InvalidOperation,
                        $Uri
                    )

                    $PSCmdlet.ThrowTerminatingError($NewError)

                }

            }
            until ($Success)

            if (-not $AllResults) { return $Response }

            #Region     [ Pagination ]

            if ($null -eq $FirstResponse) {

                $FirstResponse = $Response

                if (-not $DataProperty) {
                    $DataProperty = @( $Response.PSObject.Properties | Where-Object { $_.Name -ne 'pagination' -and $_.Value -is [array] } | Select-Object -ExpandProperty Name )
                }

                if ($DataProperty.Count -eq 0) {
                    Write-Warning "[ $FunctionName ] - No paginated items were found in the response"
                }

                foreach ($Property in $DataProperty) { $Collections[$Property] = [System.Collections.Generic.List[object]]::new() }

            }

            foreach ($Property in $DataProperty) {
                foreach ($Item in @($Response.$Property)) { $Collections[$Property].Add($Item) > $null }
            }

            $NextCursor = $null
            if ($Response.PSObject.Properties.Name -contains 'pagination') { $NextCursor = $Response.pagination.next_cursor }

            Write-Verbose "[ $FunctionName ] - Processed page [ $Page ] - next cursor [ $NextCursor ]"

            if ($NextCursor) { $Filter['cursor'] = $NextCursor }

            #EndRegion  [ Pagination ]

        }
        while ($NextCursor)

        foreach ($Property in $DataProperty) { $FirstResponse.$Property = $Collections[$Property].ToArray() }

        if ($FirstResponse.PSObject.Properties.Name -contains 'pagination') { $FirstResponse.pagination.next_cursor = $null }

        return $FirstResponse

    }

    end {}

}
#EndRegion '.\Private\ApiCalls\Invoke-InkyRequest.ps1' 288
#Region '.\Private\ApiKeys\Add-InkyAPIKey.ps1' -1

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
#EndRegion '.\Private\ApiKeys\Add-InkyAPIKey.ps1' 93
#Region '.\Private\ApiKeys\Get-InkyAPIKey.ps1' -1

function Get-InkyAPIKey {
<#
    .SYNOPSIS
        Gets the Inky API key

    .DESCRIPTION
        The Get-InkyAPIKey cmdlet gets the Inky API key from
        the global variable and returns it as an object

    .PARAMETER AsPlainText
        Decrypt and return the API key & platform secret in plain text

    .EXAMPLE
        Get-InkyAPIKey

        Gets the API key & platform secret and returns them as an object. Both
        values are returned as secure strings

    .EXAMPLE
        Get-InkyAPIKey -AsPlainText

        Gets the API key & platform secret and returns them as an object. Both
        values are returned as plain text

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter(Mandatory = $false)]
        [switch]$AsPlainText
    )

    begin {}

    process {

        if (-not $InkyModuleApiKey) {
            Write-Warning 'The Inky API key is not set. Run Add-InkyAPIKey to set the API key'
            return
        }

        if ($AsPlainText) {

            [PSCustomObject]@{
                ApiKey          = [System.Net.NetworkCredential]::new('', $InkyModuleApiKey).Password
                PlatformSecret  = if ($InkyModulePlatformSecret) { [System.Net.NetworkCredential]::new('', $InkyModulePlatformSecret).Password } else { $null }
            }

        }
        else {

            [PSCustomObject]@{
                ApiKey          = $InkyModuleApiKey
                PlatformSecret  = $InkyModulePlatformSecret
            }

        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Get-InkyAPIKey.ps1' 69
#Region '.\Private\ApiKeys\Remove-InkyAPIKey.ps1' -1

function Remove-InkyAPIKey {
<#
    .SYNOPSIS
        Removes the API key & platform secret from the global variables

    .DESCRIPTION
        The Remove-InkyAPIKey cmdlet removes the API key & platform secret
        from the global variables

        This only affects the current session. Saved configuration files
        are removed with Remove-InkyModuleSettings

    .EXAMPLE
        Remove-InkyAPIKey

        Removes the API key & platform secret from the global variables

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Remove-InkyAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        switch ([bool]$InkyModuleApiKey) {
            $true   {
                if ($PSCmdlet.ShouldProcess('InkyModuleApiKey')) {
                    Remove-Variable -Name 'InkyModuleApiKey' -Scope Global -Force
                }
            }
            $false  { Write-Warning 'The Inky API key is not set. Nothing to remove' }
        }

        if ($InkyModulePlatformSecret) {
            if ($PSCmdlet.ShouldProcess('InkyModulePlatformSecret')) {
                Remove-Variable -Name 'InkyModulePlatformSecret' -Scope Global -Force
            }
        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Remove-InkyAPIKey.ps1' 52
#Region '.\Private\ApiKeys\Test-InkyAPIKey.ps1' -1

function Test-InkyAPIKey {
<#
    .SYNOPSIS
        Test the Inky API key

    .DESCRIPTION
        The Test-InkyAPIKey cmdlet tests the base URI & API key that are defined
        in the Add-InkyBaseURI & Add-InkyAPIKey cmdlets

        Helpful when needing to validate general functionality or when using
        deployment tools

        The Inky /v1/me endpoint is called in this test as it requires a valid
        API key (and a valid signature for partner integration keys)

    .PARAMETER BaseUri
        Define the base URI for the Inky API connection
        using Inky's URI or a custom URI

        By default the value used is the one defined by the
        Add-InkyBaseURI function

    .EXAMPLE
        Test-InkyAPIKey

        Tests the base URI & API key that are defined in the
        Add-InkyBaseURI & Add-InkyAPIKey cmdlets

    .EXAMPLE
        Test-InkyAPIKey -BaseUri https://api.eu.inkyphishfence.com

        Tests the defined base URI & API key that was defined in
        the Add-InkyAPIKey cmdlet

        The full base uri test path in this example is:
            https://api.eu.inkyphishfence.com/v1/me

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Test-InkyAPIKey.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Test')]
    Param (
        [Parameter(Mandatory = $false)]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri = $(if ($InkyModuleBaseUri) { $InkyModuleBaseUri } else { 'https://api.inkyphishfence.com' })
    )

    begin { $ResourceUri = '/v1/me' }

    process {

        $Uri = $BaseUri + $ResourceUri

        Write-Verbose "Testing API key against [ $Uri ]"

        try {

            $Headers = Get-InkyRequestHeader -Method GET -Uri $Uri

            $Parameters = @{
                'Method'            = 'GET'
                'Uri'               = $Uri
                'Headers'           = $Headers
                'UseBasicParsing'   = $true
            }
            if ($InkyModuleUserAgent) { $Parameters['UserAgent'] = $InkyModuleUserAgent }

            $Response = Invoke-WebRequest @Parameters -ErrorAction Stop

            [PSCustomObject]@{
                StatusCode          = [int]$Response.StatusCode
                StatusDescription   = $Response.StatusDescription
                URI                 = $Uri
            }

        }
        catch {

            $Detail = Get-InkyErrorDetail -ErrorRecord $_

            [PSCustomObject]@{
                Method              = 'GET'
                StatusCode          = $Detail.StatusCode
                ErrorCode           = $Detail.ErrorCode
                Message             = $Detail.Message
                URI                 = $Uri
            }

        }
        finally {
            if ($Headers) { $Headers.Clear() }
        }

    }

    end {}

}
#EndRegion '.\Private\ApiKeys\Test-InkyAPIKey.ps1' 103
#Region '.\Private\BaseUri\Add-InkyBaseURI.ps1' -1

function Add-InkyBaseURI {
<#
    .SYNOPSIS
        Sets the base URI for the Inky API connection

    .DESCRIPTION
        The Add-InkyBaseURI cmdlet sets the base URI which is used
        to construct the full URI for all API calls

        The API stability prefix (/v1 or /beta) is part of each endpoint
        and is not part of the base URI

    .PARAMETER BaseUri
        Sets the base URI for the Inky API connection. Helpful
        if using a custom API gateway

    .PARAMETER DataCenter
        Defines the data center (region) to use which in turn defines which
        base API URL is used

        Allowed values:
        'US', 'EU'

            'US'    = 'https://api.inkyphishfence.com'
            'EU'    = 'https://api.eu.inkyphishfence.com'

        Default value: US

    .EXAMPLE
        Add-InkyBaseURI

        The base URI will use https://api.inkyphishfence.com

    .EXAMPLE
        Add-InkyBaseURI -DataCenter EU

        The base URI will use https://api.eu.inkyphishfence.com

    .EXAMPLE
        Add-InkyBaseURI -BaseUri 'https://gateway.celerium.org'

        The base URI will use https://gateway.celerium.org

    .EXAMPLE
        'https://gateway.celerium.org' | Add-InkyBaseURI

        The base URI will use https://gateway.celerium.org

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Add-InkyBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'PreDefinedUri')]
    [Alias('Set-InkyBaseURI')]
    Param (
        [Parameter(Mandatory = $true, ValueFromPipeline = $true, ParameterSetName = 'CustomUri')]
        [ValidateNotNullOrEmpty()]
        [string]$BaseUri,

        [Parameter(Mandatory = $false, ParameterSetName = 'PreDefinedUri')]
        [ValidateSet('US', 'EU')]
        [Alias('Region')]
        [string]$DataCenter = 'US'
    )

    begin {}

    process {

        switch ($PSCmdlet.ParameterSetName) {
            'PreDefinedUri' {
                switch ($DataCenter) {
                    'US'    { $BaseUri = 'https://api.inkyphishfence.com'    }
                    'EU'    { $BaseUri = 'https://api.eu.inkyphishfence.com' }
                }
            }
            'CustomUri'     { $BaseUri = $BaseUri.TrimEnd('/', '\') }
        }

        Set-Variable -Name 'InkyModuleBaseUri' -Value $BaseUri -Option ReadOnly -Scope Global -Force

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Add-InkyBaseURI.ps1' 90
#Region '.\Private\BaseUri\Get-InkyBaseURI.ps1' -1

function Get-InkyBaseURI {
<#
    .SYNOPSIS
        Shows the Inky base URI

    .DESCRIPTION
        The Get-InkyBaseURI cmdlet shows the Inky base URI from
        the global variable

    .EXAMPLE
        Get-InkyBaseURI

        Shows the Inky base URI value defined in the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param ()

    begin {}

    process {

        switch ([bool]$InkyModuleBaseUri) {
            $true   { $InkyModuleBaseUri }
            $false  { Write-Warning 'The Inky base URI is not set. Run Add-InkyBaseURI to set the base URI. Requests default to https://api.inkyphishfence.com' }
        }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Get-InkyBaseURI.ps1' 39
#Region '.\Private\BaseUri\Remove-InkyBaseURI.ps1' -1

function Remove-InkyBaseURI {
<#
    .SYNOPSIS
        Removes the Inky base URI global variable

    .DESCRIPTION
        The Remove-InkyBaseURI cmdlet removes the Inky base URI from
        the global variable

        Once removed, requests default to the US data center

    .EXAMPLE
        Remove-InkyBaseURI

        Removes the Inky base URI value from the global variable

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Remove-InkyBaseURI.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy', SupportsShouldProcess, ConfirmImpact = 'None')]
    Param ()

    begin {}

    process {

        switch ([bool]$InkyModuleBaseUri) {

            $true   {
                if ($PSCmdlet.ShouldProcess('InkyModuleBaseUri')) {
                    Remove-Variable -Name 'InkyModuleBaseUri' -Scope Global -Force
                }
            }
            $false  { Write-Warning 'The Inky base URI variable is not set. Nothing to remove' }

        }

    }

    end {}

}
#EndRegion '.\Private\BaseUri\Remove-InkyBaseURI.ps1' 47
#Region '.\Private\ModuleSettings\Export-InkyModuleSettings.ps1' -1

function Export-InkyModuleSettings {
<#
    .SYNOPSIS
        Exports the Inky BaseURI, API, & JSON configuration information to file

    .DESCRIPTION
        The Export-InkyModuleSettings cmdlet exports the Inky BaseURI, API, & JSON configuration information to file

        Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API key in a format
        that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
        This means that you cannot copy your configuration file to another computer or user account and expect it to work

        The contents of a SecureString are NOT encrypted on Linux & macOS. It is recommended to use a more secure
        & cross-platform storage method on those platforms

    .PARAMETER InkyConfigPath
        Define the location to store the Inky configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Inky

    .PARAMETER InkyConfigFile
        Define the name of the Inky configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Export-InkyModuleSettings

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's Inky configuration file located at:
            $env:USERPROFILE\Celerium.Inky\config.psd1

    .EXAMPLE
        Export-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -InkyConfigFile MyConfig.psd1

        Validates that the BaseURI, API, and JSON depth are set then exports their values
        to the current user's Inky configuration file located at:
            C:\Celerium.Inky\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Export-InkyModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [string]$InkyConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Inky"}else{".Celerium.Inky"}) ),

        [Parameter()]
        [string]$InkyConfigFile = 'config.psd1'
    )

    begin {}

    process {

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            Write-Verbose 'Secrets are stored using Windows Data Protection API (DPAPI)'
        }
        else {
            Write-Warning 'DPAPI provides user context encryption in Windows but NOT in other operating systems like Linux or macOS. It is recommended to use a more secure & cross-platform storage method'
        }

        $InkyConfig = Join-Path -Path $InkyConfigPath -ChildPath $InkyConfigFile

        $RequiredVariables = 'InkyModuleBaseUri', 'InkyModuleApiKey', 'InkyModuleUserAgent', 'InkyModuleJSONConversionDepth'
        $MissingVariables  = $RequiredVariables | Where-Object { -not (Get-Variable -Name $_ -Scope Global -ErrorAction SilentlyContinue) }

        if ($MissingVariables) {
            Write-Error "The required module variable(s) [ $($MissingVariables -join ', ') ] are not set. Failed to export Inky Module settings to [ $InkyConfig ]" -ErrorAction Stop
        }

        $ApiKey         = $InkyModuleApiKey | ConvertFrom-SecureString
        $PlatformSecret = if ($InkyModulePlatformSecret) { $InkyModulePlatformSecret | ConvertFrom-SecureString } else { '' }

        if ($IsWindows -or $PSEdition -eq 'Desktop') {
            New-Item -Path $InkyConfigPath -ItemType Directory -Force | ForEach-Object { $_.Attributes = $_.Attributes -bor 'Hidden' }
        }
        else{
            New-Item -Path $InkyConfigPath -ItemType Directory -Force > $null
        }

        # Single quotes are doubled so values can never break out of the psd1 string
        $Settings = [ordered]@{
            InkyModuleBaseUri               = $InkyModuleBaseUri
            InkyModuleApiKey                = $ApiKey
            InkyModulePlatformSecret        = $PlatformSecret
            InkyModuleUserAgent             = $InkyModuleUserAgent
            InkyModuleJSONConversionDepth   = $InkyModuleJSONConversionDepth
        }

        $Content = "@{`n"
        foreach ($Key in $Settings.Keys) {
            $Content += "    {0,-31} = '{1}'`n" -f $Key, ([string]$Settings[$Key]).Replace("'", "''")
        }
        $Content += '}'

        $Content | Out-File -FilePath $InkyConfig -Force

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Export-InkyModuleSettings.ps1' 110
#Region '.\Private\ModuleSettings\Get-InkyModuleSettings.ps1' -1

function Get-InkyModuleSettings {
<#
    .SYNOPSIS
        Gets the saved Inky configuration settings

    .DESCRIPTION
        The Get-InkyModuleSettings cmdlet gets the saved Inky configuration settings
        from the local system

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Inky

    .PARAMETER InkyConfigPath
        Define the location to store the Inky configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Inky

    .PARAMETER InkyConfigFile
        Define the name of the Inky configuration file

        By default the configuration file is named:
            config.psd1

    .PARAMETER OpenConfigFile
        Opens the Inky configuration file

    .EXAMPLE
        Get-InkyModuleSettings

        Gets the contents of the configuration file that was created with the
        Export-InkyModuleSettings

        The default location of the Inky configuration file is:
            $env:USERPROFILE\Celerium.Inky\config.psd1

    .EXAMPLE
        Get-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -InkyConfigFile MyConfig.psd1 -OpenConfigFile

        Opens the configuration file from the defined location in the default editor

        The location of the Inky configuration file in this example is:
            C:\Celerium.Inky\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter()]
        [string]$InkyConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Inky"}else{".Celerium.Inky"}) ),

        [Parameter()]
        [string]$InkyConfigFile = 'config.psd1',

        [Parameter()]
        [switch]$OpenConfigFile
    )

    begin {
        $InkyConfig = Join-Path -Path $InkyConfigPath -ChildPath $InkyConfigFile
    }

    process {

        if (Test-Path -Path $InkyConfig) {

            if($OpenConfigFile) {
                Invoke-Item -Path $InkyConfig
            }
            else{
                Import-LocalizedData -BaseDirectory $InkyConfigPath -FileName $InkyConfigFile
            }

        }
        else{
            Write-Verbose "No configuration file found at [ $InkyConfig ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Get-InkyModuleSettings.ps1' 89
#Region '.\Private\ModuleSettings\Import-InkyModuleSettings.ps1' -1

function Import-InkyModuleSettings {
<#
    .SYNOPSIS
        Imports the Inky BaseURI, API, & JSON configuration information to the current session

    .DESCRIPTION
        The Import-InkyModuleSettings cmdlet imports the Inky BaseURI, API, & JSON configuration
        information stored in the Inky configuration file to the users current session

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Inky

        If no configuration file exists baseline settings are loaded (US data center,
        user agent, & JSON depth)

        The INKY_BASE_URI, INKY_API_KEY, & INKY_PLATFORM_SECRET environment variables
        are also supported and take precedence over the values stored in the configuration file

    .PARAMETER InkyConfigPath
        Define the location to store the Inky configuration file

        By default the configuration file is stored in the following location:
            $env:USERPROFILE\Celerium.Inky

    .PARAMETER InkyConfigFile
        Define the name of the Inky configuration file

        By default the configuration file is named:
            config.psd1

    .EXAMPLE
        Import-InkyModuleSettings

        Validates that the configuration file created with the Export-InkyModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The default location of the Inky configuration file is:
            $env:USERPROFILE\Celerium.Inky\config.psd1

    .EXAMPLE
        Import-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -InkyConfigFile MyConfig.psd1

        Validates that the configuration file created with the Export-InkyModuleSettings cmdlet exists
        then imports the stored data into the current users session

        The location of the Inky configuration file in this example is:
            C:\Celerium.Inky\MyConfig.psd1

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Import-InkyModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Set')]
    Param (
        [Parameter()]
        [string]$InkyConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Inky"}else{".Celerium.Inky"}) ),

        [Parameter()]
        [string]$InkyConfigFile = 'config.psd1'
    )

    begin {
        $InkyConfig = Join-Path -Path $InkyConfigPath -ChildPath $InkyConfigFile

        # The module version is not always populated while the module is still loading (Windows PowerShell) so the manifest is used as a fallback
        $ModuleVersion = $null
        if ($MyInvocation.MyCommand.Module) { $ModuleVersion = $MyInvocation.MyCommand.Module.Version }

        if (-not $ModuleVersion -or $ModuleVersion -eq [version]'0.0') {
            $ManifestFolder = $PSScriptRoot
            while ($ManifestFolder -and -not (Test-Path -Path (Join-Path -Path $ManifestFolder -ChildPath 'Celerium.Inky.psd1'))) {
                $ManifestFolder = Split-Path -Path $ManifestFolder -Parent
            }

            if ($ManifestFolder) { $ModuleVersion = (Import-PowerShellDataFile -Path (Join-Path -Path $ManifestFolder -ChildPath 'Celerium.Inky.psd1')).ModuleVersion }
            else                 { $ModuleVersion = '0.0.0' }
        }

        $ModuleVersion = $ModuleVersion.ToString()

        switch ($PSVersionTable.PSEdition){
            'Core'      { $UserAgent = "Celerium.Inky/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.Platform) $($PSVersionTable.OS))" }
            'Desktop'   { $UserAgent = "Celerium.Inky/$ModuleVersion - WindowsPowerShell/$($PSVersionTable.PSVersion) ($($PSVersionTable.BuildVersion))" }
            default     { $UserAgent = "Celerium.Inky/$ModuleVersion - PowerShell/$($PSVersionTable.PSVersion)" }
        }

        # Windows PowerShell does not negotiate TLS 1.2 by default
        if ($PSVersionTable.PSEdition -eq 'Desktop') {
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        }
    }

    process {

        # Baseline settings are always refreshed so the user agent matches the loaded module version
        Set-Variable -Name 'InkyModuleUserAgent' -Value $UserAgent -Scope Global -Force
        Set-Variable -Name 'InkyModuleJSONConversionDepth' -Value 100 -Scope Global -Force

        if (Test-Path -Path $InkyConfig) {

            $TempConfig = Import-LocalizedData -BaseDirectory $InkyConfigPath -FileName $InkyConfigFile

            Set-Variable -Name 'InkyModuleBaseUri' -Value $TempConfig.InkyModuleBaseUri -Option ReadOnly -Scope Global -Force

            if ($TempConfig.InkyModuleApiKey) {
                $ApiKey = ConvertTo-SecureString $TempConfig.InkyModuleApiKey
                Set-Variable -Name 'InkyModuleApiKey' -Value $ApiKey -Option ReadOnly -Scope Global -Force
            }

            if ($TempConfig.InkyModulePlatformSecret) {
                $PlatformSecret = ConvertTo-SecureString $TempConfig.InkyModulePlatformSecret
                Set-Variable -Name 'InkyModulePlatformSecret' -Value $PlatformSecret -Option ReadOnly -Scope Global -Force
            }

            if ($TempConfig.InkyModuleJSONConversionDepth) {
                Set-Variable -Name 'InkyModuleJSONConversionDepth' -Value ([int]$TempConfig.InkyModuleJSONConversionDepth) -Scope Global -Force
            }

            Write-Verbose "Celerium.Inky Module configuration loaded successfully from [ $InkyConfig ]"

            Remove-Variable -Name 'TempConfig'

        }
        else {
            Write-Verbose "No configuration file found at [ $InkyConfig ] run Add-InkyAPIKey & Add-InkyBaseUri to get started"
        }

        # Environment variables take precedence & are the recommended method for CI\CD, Linux, & macOS
        if ($env:INKY_BASE_URI) {
            try { Add-InkyBaseURI -BaseUri $env:INKY_BASE_URI }
            catch { Write-Warning "The INKY_BASE_URI environment variable is not valid - $($_.Exception.Message)" }
        }

        if ($env:INKY_API_KEY) {
            $EnvironmentApiKey = @{ ApiKey = $env:INKY_API_KEY }
            if ($env:INKY_PLATFORM_SECRET) { $EnvironmentApiKey['PlatformSecret'] = ConvertTo-SecureString -String $env:INKY_PLATFORM_SECRET -AsPlainText -Force }
            Add-InkyAPIKey @EnvironmentApiKey
            Remove-Variable -Name 'EnvironmentApiKey' -ErrorAction SilentlyContinue
        }
        elseif ($env:INKY_PLATFORM_SECRET) {
            Write-Warning 'The INKY_PLATFORM_SECRET environment variable requires the INKY_API_KEY environment variable, the platform secret was not loaded from the environment'
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Import-InkyModuleSettings.ps1' 152
#Region '.\Private\ModuleSettings\Initialize-InkyModuleSettings.ps1' -1

#Used to auto load either baseline settings or saved configurations when the module is imported
Import-InkyModuleSettings -Verbose:$false
#EndRegion '.\Private\ModuleSettings\Initialize-InkyModuleSettings.ps1' 3
#Region '.\Private\ModuleSettings\Remove-InkyModuleSettings.ps1' -1

function Remove-InkyModuleSettings {
<#
    .SYNOPSIS
        Removes the stored Inky configuration folder

    .DESCRIPTION
        The Remove-InkyModuleSettings cmdlet removes the Inky folder and its files
        This cmdlet also has the option to remove sensitive Inky variables as well

        By default configuration files are stored in the following location and will be removed:
            $env:USERPROFILE\Celerium.Inky

        This cmdlet only removes the defined configuration folder. Use -WhatIf to preview the change

    .PARAMETER InkyConfigPath
        Define the location of the Inky configuration folder

        By default the configuration folder is located at:
            $env:USERPROFILE\Celerium.Inky

    .PARAMETER AndVariables
        Define if sensitive Inky variables should be removed as well

        By default the variables are not removed

    .EXAMPLE
        Remove-InkyModuleSettings

        Checks to see if the default configuration folder exists and removes it if it does

        The default location of the Inky configuration folder is:
            $env:USERPROFILE\Celerium.Inky

    .EXAMPLE
        Remove-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -AndVariables

        Checks to see if the defined configuration folder exists and removes it if it does
        If sensitive Inky variables exist then they are removed as well

        The location of the Inky configuration folder in this example is:
            C:\Celerium.Inky

    .NOTES
        N/A

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Internal/Remove-InkyModuleSettings.html
#>

    [CmdletBinding(DefaultParameterSetName = 'Destroy',SupportsShouldProcess, ConfirmImpact = 'None')]
    Param (
        [Parameter()]
        [string]$InkyConfigPath = $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Inky"}else{".Celerium.Inky"}) ),

        [Parameter()]
        [switch]$AndVariables
    )

    begin {}

    process {

        if(Test-Path $InkyConfigPath)  {

            if ($PSCmdlet.ShouldProcess($InkyConfigPath, 'Remove Celerium.Inky configuration folder')) {

                Remove-Item -Path $InkyConfigPath -Recurse -Force

                if (!(Test-Path $InkyConfigPath)) {
                    Write-Verbose "The Celerium.Inky configuration folder has been removed successfully from [ $InkyConfigPath ]"
                }
                else {
                    Write-Error "The Celerium.Inky configuration folder could not be removed from [ $InkyConfigPath ]"
                }

            }

            If ($AndVariables) {
                Remove-InkyAPIKey -WhatIf:$WhatIfPreference
                Remove-InkyBaseURI -WhatIf:$WhatIfPreference
            }

        }
        else {
            Write-Warning "No configuration folder found at [ $InkyConfigPath ]"
        }

    }

    end {}

}
#EndRegion '.\Private\ModuleSettings\Remove-InkyModuleSettings.ps1' 93
#Region '.\Public\Admins\Get-InkyAdmin.ps1' -1

function Get-InkyAdmin {
<#
    .SYNOPSIS
        Gets Inky console admins

    .DESCRIPTION
        The Get-InkyAdmin cmdlet gets who holds console roles across the estate,
        on a specific team, or the role of a single admin on a team

        Returns the raw API response. The admins are found in the admins property

    .PARAMETER TeamId
        The id of the team to get admins for

        Accepts pipeline input by property name (team_id)

    .PARAMETER Email
        The email address of the admin

        When used with a TeamId the single admin on that team is returned,
        otherwise the estate wide list is filtered to the email address

    .PARAMETER Inherited
        Include admins inherited from parent organization nodes

        The API default is true

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N items

        Allowed Value: 1-999

        Default value: 50

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyAdmin

        Gets the first 50 admins across the estate

    .EXAMPLE
        Get-InkyAdmin -Email 'jane@cust.com' -AllResults

        Gets every role held by the defined email address across the estate

    .EXAMPLE
        Get-InkyAdmin -TeamId 'leafcust'

        Gets the admins of a team including those inherited from parent nodes

    .EXAMPLE
        Get-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Inherited $false

        Gets a single admin on a team ignoring inherited roles

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            GET /beta/admins
            GET /beta/teams/{team_id}/admins
            GET /beta/teams/{team_id}/admins/{email}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Admins/Get-InkyAdmin.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamList' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamEntry' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'TeamEntry' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Email,

        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamEntry' )]
        [bool]$Inherited,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateRange(1, 999)]
        [int]$Limit,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'Index'     { $ResourceUri = '/beta/admins' }
            'TeamList'  { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/admins" }
            'TeamEntry' { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/admins/$([System.Uri]::EscapeDataString($Email))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -eq 'Index' -and $Email) { $UriParameters['email'] = $Email }

        if ($PSBoundParameters.ContainsKey('Inherited')) { $UriParameters['inherited'] = $Inherited }

        if ($PSCmdlet.ParameterSetName -ne 'TeamEntry') {
            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 999 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'admins'

    }

    end {}

}
#EndRegion '.\Public\Admins\Get-InkyAdmin.ps1' 156
#Region '.\Public\Admins\New-InkyAdmin.ps1' -1

function New-InkyAdmin {
<#
    .SYNOPSIS
        Adds an Inky console admin to a team

    .DESCRIPTION
        The New-InkyAdmin cmdlet adds an admin to a team (POST)

        An admin holds exactly one primary console role on a team. Whether the API key
        may grant a role at a team depends on the scope of the key. super_admin can only
        be granted at teams below the scope root of the key

        Use Set-InkyAdmin to change the role of an existing admin

    .PARAMETER TeamId
        The id of the team to add the admin to

        Accepts pipeline input by property name (team_id)

    .PARAMETER Email
        The email address of the admin

    .PARAMETER Role
        The console role to grant

        Allowed Values:
            viewer
            analyst
            policy_admin
            super_admin

    .EXAMPLE
        New-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role analyst

        Adds jane@cust.com to the team as an analyst

    .EXAMPLE
        New-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role viewer -WhatIf

        Shows what would happen without adding the admin

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            POST  /beta/teams/{team_id}/admins

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Admins/New-InkyAdmin.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Create', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$Email,

        [Parameter( Mandatory = $true, ParameterSetName = 'Create' )]
        [ValidateSet('viewer', 'analyst', 'policy_admin', 'super_admin')]
        [string]$Role
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $ParameterData      = $FunctionName + '_Data'            -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Method         = 'POST'
        $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/admins"

        #Region     [ Data Construction ]

        $Data = @{
            principal   = @{ type = 'email'; email = $Email }
            roles       = @($Role)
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
#EndRegion '.\Public\Admins\New-InkyAdmin.ps1' 107
#Region '.\Public\Admins\Remove-InkyAdmin.ps1' -1

function Remove-InkyAdmin {
<#
    .SYNOPSIS
        Removes an Inky console admin from a team

    .DESCRIPTION
        The Remove-InkyAdmin cmdlet removes an admin from a team

        The API returns no content when the admin is removed successfully

    .PARAMETER TeamId
        The id of the team to remove the admin from

        Accepts pipeline input by property name (team_id)

    .PARAMETER Email
        The email address of the admin to remove

    .EXAMPLE
        Remove-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com'

        Removes jane@cust.com from the team

    .EXAMPLE
        Remove-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -WhatIf

        Shows what would happen without removing the admin

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            DELETE /beta/teams/{team_id}/admins/{email}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Admins/Remove-InkyAdmin.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Delete', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true )]
        [ValidateNotNullOrEmpty()]
        [string]$Email
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/admins/$([System.Uri]::EscapeDataString($Email))"

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("DELETE $ResourceUri")) {
            return Invoke-InkyRequest -Method DELETE -ResourceURI $ResourceUri
        }

    }

    end {}

}
#EndRegion '.\Public\Admins\Remove-InkyAdmin.ps1' 78
#Region '.\Public\Admins\Set-InkyAdmin.ps1' -1

function Set-InkyAdmin {
<#
    .SYNOPSIS
        Changes the role of an Inky console admin on a team

    .DESCRIPTION
        The Set-InkyAdmin cmdlet changes the role of an existing admin on a team (PATCH)

        An admin holds exactly one primary console role on a team. The new role replaces
        the current role. Whether the API key may grant a role at a team depends on the
        scope of the key. super_admin can only be granted at teams below the scope root
        of the key

        Use New-InkyAdmin to add an admin to a team

    .PARAMETER TeamId
        The id of the team the admin is on

        Accepts pipeline input by property name (team_id)

    .PARAMETER Email
        The email address of the admin

    .PARAMETER Role
        The console role to grant

        Allowed Values:
            viewer
            analyst
            policy_admin
            super_admin

    .EXAMPLE
        Set-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role policy_admin

        Changes the role of the existing admin to policy_admin

    .EXAMPLE
        Set-InkyAdmin -TeamId 'leafcust' -Email 'jane@cust.com' -Role viewer -WhatIf

        Shows what would happen without changing the role

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            PATCH /beta/teams/{team_id}/admins/{email}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Admins/Set-InkyAdmin.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Modify', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$Email,

        [Parameter( Mandatory = $true, ParameterSetName = 'Modify' )]
        [ValidateSet('viewer', 'analyst', 'policy_admin', 'super_admin')]
        [string]$Role
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $ParameterData      = $FunctionName + '_Data'            -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Method         = 'PATCH'
        $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/admins/$([System.Uri]::EscapeDataString($Email))"

        #Region     [ Data Construction ]

        $Data = @{ roles = @($Role) }

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
#EndRegion '.\Public\Admins\Set-InkyAdmin.ps1' 105
#Region '.\Public\AllowList\Get-InkyAllowList.ps1' -1

function Get-InkyAllowList {
<#
    .SYNOPSIS
        Gets Inky allow-list entries

    .DESCRIPTION
        The Get-InkyAllowList cmdlet gets the allow-list rules across the estate,
        for a specific team, or a single allow-list entry on a team

        Returns the raw API response. The rules are found in the allow_list property

        Use Get-InkyResultType (GET /beta/result_types) to see which verdicts
        can be allowed and which criteria fields each verdict takes

    .PARAMETER TeamId
        The id of the team to get allow-list entries for

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the allow-list entry to get

    .PARAMETER Sender
        Filter entries by sender, either an email address or a domain

    .PARAMETER Domain
        Filter entries by domain

    .PARAMETER ResultType
        Filter entries by the verdict the rule suppresses

        Use * to filter to rules which suppress every verdict

    .PARAMETER UserEmail
        Filter entries by the mailbox the rule is scoped to

    .PARAMETER Enabled
        Filter entries by whether the rule is enabled

    .PARAMETER Inherited
        Include entries inherited from parent organization nodes

        The API default is true

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N items

        Allowed Value: 1-999

        Default value: 50

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyAllowList

        Gets the first 50 allow-list entries across the estate

    .EXAMPLE
        Get-InkyAllowList -ResultType spam_content -Enabled $true -AllResults

        Gets every enabled spam_content allow-list entry across the estate

    .EXAMPLE
        Get-InkyAllowList -TeamId 'leafcust' -Sender 'partner.com' -Inherited $false

        Gets the allow-list entries of a team for a sender ignoring inherited entries

    .EXAMPLE
        Get-InkyAllowList -TeamId 'leafcust' -EntryId 'abc123'

        Gets a single allow-list entry from a team

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            GET /beta/allow_list
            GET /beta/teams/{team_id}/allow_list
            GET /beta/teams/{team_id}/allow_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/AllowList/Get-InkyAllowList.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamList' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamEntry' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'TeamEntry' )]
        [ValidateNotNullOrEmpty()]
        [string]$EntryId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sender,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Domain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateSet(
        '*', 'IP_URL', 'abused_service', 'advance_fee_scam',
        'auto_released_from_quarantine', 'bad_attachment', 'bad_attachment_alt', 'bitcoin_blackmail_scam',
        'blackhost_domain', 'blocked_sender_location', 'blocked_tld', 'blocked_tld_alt',
        'brand_impersonation', 'brand_impersonation_site', 'burst_detected', 'confusable_display_name',
        'confusable_domain', 'executable_file', 'first_time_sender', 'free_web_host_URL',
        'free_web_host_URL_alt', 'graymail', 'high_html_sanitization_loss', 'internal_name_match',
        'internal_name_match_alt', 'invalid_from_header', 'javascript_detected', 'macro_enabled_document',
        'misleading_link', 'misleading_replyto', 'misleading_replyto_alt', 'netcraft_URL',
        'netcraft_URL_alt', 'newly_registered_domain', 'openphish_URL', 'openphish_URL_alt',
        'phishing_content', 'phishing_site', 'phishing_site_alt', 'phishtank_URL',
        'phishtank_URL_alt', 'phone_scam', 'possible_banner_interference', 'possible_spoofed_VIP',
        'potential_conversation_hijack', 'potential_exploit', 'potential_fake_conversation', 'protected_file',
        'qr_code', 'qr_code_alt', 'released_from_quarantine', 'reply_bait',
        'safebrowsing_URL', 'safebrowsing_URL_alt', 'similar_to_reported_phish', 'similar_to_reported_spam',
        'spam_content', 'spammy_tld', 'spammy_tld_alt', 'spoofed_VIP',
        'spoofed_internal_sender', 'spoofed_internal_sender_recognized', 'suspicious_URL', 'suspicious_URL_alt',
        'suspicious_sender', 'unauthenticated_known_external_sender', 'unsigned_sensitive_content', 'webrisk_URL',
        'webrisk_URL_alt'
        )]
        [string]$ResultType,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [bool]$Enabled,

        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [bool]$Inherited,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateRange(1, 999)]
        [int]$Limit,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'Index'     { $ResourceUri = '/beta/allow_list' }
            'TeamList'  { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/allow_list" }
            'TeamEntry' { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/allow_list/$([System.Uri]::EscapeDataString($EntryId))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -ne 'TeamEntry') {
            if ($Sender)        { $UriParameters['sender']      = $Sender }
            if ($Domain)        { $UriParameters['domain']      = $Domain }
            if ($ResultType)    { $UriParameters['result_type'] = $ResultType }
            if ($UserEmail)     { $UriParameters['user_email']  = $UserEmail }

            if ($PSBoundParameters.ContainsKey('Enabled'))      { $UriParameters['enabled']     = $Enabled }
            if ($PSBoundParameters.ContainsKey('Inherited'))    { $UriParameters['inherited']   = $Inherited }

            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 999 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'allow_list'

    }

    end {}

}
#EndRegion '.\Public\AllowList\Get-InkyAllowList.ps1' 218
#Region '.\Public\AllowList\New-InkyAllowList.ps1' -1

function New-InkyAllowList {
<#
    .SYNOPSIS
        Adds Inky allow-list entries to a team

    .DESCRIPTION
        The New-InkyAllowList cmdlet adds an allow-list rule to a team (Create) or adds many
        rules in a single call (Batch)

        An allow-list rule suppresses a verdict (ResultType) for matching mail. Supply
        exactly the criteria parameters the ResultType takes, for example Sender for a
        sender-shaped verdict, Domain for newly_registered_domain, or the verdict's own
        named fields for a structured one

        GET /beta/result_types (Get-InkyResultType) lists which criteria fields each
        verdict takes

        The verdicts brand_impersonation, brand_impersonation_site & unauthenticated_known_external_sender
        cannot be created here as they are DETECTION_DERIVED. A ResultType of * suppresses every verdict
        for the sender and requires the allow_list.execute permission

        The Batch parameter set accepts 1 to 500 entries per call and is processed best-effort
        by the API, the response reports each entry as created, a conflict, or an error. Each
        entry is a hashtable or object using the API's snake_case body field names (result_type,
        sender, include_subdomains, ...). The PascalCase parameter names (ResultType, Sender,
        IncludeSubdomains, ...) are also accepted

        Only the properties supplied are sent to the API, null values are never sent

        Use Set-InkyAllowList to change an existing rule

    .PARAMETER TeamId
        The id of the team to add the allow-list entry to

        Accepts pipeline input by property name (team_id)

    .PARAMETER ResultType
        The verdict this rule suppresses for matching mail

        Use * to suppress every verdict for the sender (requires the allow_list.execute permission)

        Immutable once created

    .PARAMETER Sender
        For a sender-shaped ResultType, the sender to allow

        An email address (ceo@partner.com) or a domain (partner.com)

    .PARAMETER Domain
        For newly_registered_domain or blackhost_domain, the bare domain to allow

        For blocked_tld or spammy_tld, the domain of the URL that used the flagged top-level domain

    .PARAMETER ObservedDomain
        For confusable_domain or potential_conversation_hijack, the domain observed in the mail

    .PARAMETER ConfusedWithDomain
        For confusable_domain or potential_conversation_hijack, the legitimate domain it was confused with

    .PARAMETER TargetDomain
        For misleading_link, the actual link target domain

    .PARAMETER VisibleDomain
        For misleading_link, the domain shown to the recipient

    .PARAMETER ReplytoDomain
        For misleading_replyto, the Reply-To domain

    .PARAMETER SenderDomain
        For misleading_replyto, the From (sender) domain

    .PARAMETER DisplayName
        For the display name verdicts (confusable_display_name, internal_name_match_alt, suspicious_sender, possible_spoofed_VIP), the display name to match

    .PARAMETER EmailAddress
        For the display name verdicts, the email address the display name appeared with

    .PARAMETER IncludeSubdomains
        When true and the criterion is a domain, the rule also matches subdomains of that domain

        The API default is false

    .PARAMETER IfAuthenticated
        When true, the rule only applies to mail that passed sender authentication (SPF/DKIM/DMARC)

    .PARAMETER UserEmail
        The mailbox to scope this rule to

        Omit for a team-wide rule. A per-user rule is rejected at organization nodes

    .PARAMETER Enabled
        Whether the rule affects mail

        The API default for a new rule is true. Use $false to create or change a rule to the off position

    .PARAMETER FullUrl
        For the *_URL_alt and qr_code_alt verdicts, the whole URL to allow

        When supplied, UrlDomain must be its host

    .PARAMETER UrlDomain
        For the *_URL_alt and qr_code_alt verdicts, the URL's host exactly as it appears in the URL

        * is refused

    .PARAMETER TopLevelDomain
        For blocked_tld or spammy_tld, the flagged top-level domain without a leading dot (xyz or co.uk)

    .PARAMETER ReplytoEmail
        For misleading_replyto_alt, the Reply-To address

    .PARAMETER SenderAddress
        For misleading_replyto_alt, the From (sender) address

    .PARAMETER FirstFromAddress
        For invalid_from_header, the first value in the From header as it arrived

    .PARAMETER SecondFromAddress
        For invalid_from_header, the second value in the From header as it arrived

    .PARAMETER Sha256Hash
        For bad_attachment_alt, the attachment's SHA-256 checksum (64 hexadecimal characters)

    .PARAMETER FileName
        For bad_attachment_alt, the attachment filename exactly as the sender named it

    .PARAMETER FromEmail
        For spoofed_internal_sender and spoofed_internal_sender_recognized, the sender address to match

    .PARAMETER SenderIp
        For spoofed_internal_sender and spoofed_internal_sender_recognized, the sending IP address to match

    .PARAMETER Entry
        An array of 1 to 500 allow-list rules to add in a single call

        Each item is a hashtable or object using the API's snake_case body field names
        and requires a result_type value

    .EXAMPLE
        New-InkyAllowList -TeamId 'leafcust' -ResultType spam_content -Sender 'partner.com' -IncludeSubdomains $true

        Allows spam_content verdicts from partner.com and its subdomains

    .EXAMPLE
        New-InkyAllowList -TeamId 'leafcust' -Entry @{ result_type = 'graymail'; sender = 'news@partner.com' }, @{ result_type = 'newly_registered_domain'; domain = 'partner.org' }

        Adds multiple allow-list rules to the team in a single call

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            POST  /beta/teams/{team_id}/allow_list
            POST  /beta/teams/{team_id}/allow_list:batch

    .LINK
        https://celerium.github.io/Celerium.Inky/site/AllowList/New-InkyAllowList.html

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
        [ValidateSet(
        '*', 'IP_URL', 'abused_service', 'advance_fee_scam',
        'auto_released_from_quarantine', 'bad_attachment', 'bad_attachment_alt', 'bitcoin_blackmail_scam',
        'blackhost_domain', 'blocked_sender_location', 'blocked_tld', 'blocked_tld_alt',
        'burst_detected', 'confusable_display_name', 'confusable_domain', 'executable_file',
        'first_time_sender', 'free_web_host_URL', 'free_web_host_URL_alt', 'graymail',
        'high_html_sanitization_loss', 'internal_name_match', 'internal_name_match_alt', 'invalid_from_header',
        'javascript_detected', 'macro_enabled_document', 'misleading_link', 'misleading_replyto',
        'misleading_replyto_alt', 'netcraft_URL', 'netcraft_URL_alt', 'newly_registered_domain',
        'openphish_URL', 'openphish_URL_alt', 'phishing_content', 'phishing_site',
        'phishing_site_alt', 'phishtank_URL', 'phishtank_URL_alt', 'phone_scam',
        'possible_banner_interference', 'possible_spoofed_VIP', 'potential_conversation_hijack', 'potential_exploit',
        'potential_fake_conversation', 'protected_file', 'qr_code', 'qr_code_alt',
        'released_from_quarantine', 'reply_bait', 'safebrowsing_URL', 'safebrowsing_URL_alt',
        'similar_to_reported_phish', 'similar_to_reported_spam', 'spam_content', 'spammy_tld',
        'spammy_tld_alt', 'spoofed_VIP', 'spoofed_internal_sender', 'spoofed_internal_sender_recognized',
        'suspicious_URL', 'suspicious_URL_alt', 'suspicious_sender', 'unsigned_sensitive_content',
        'webrisk_URL', 'webrisk_URL_alt'
        )]
        [string]$ResultType,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sender,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$Domain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$ObservedDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$ConfusedWithDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$TargetDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$VisibleDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$ReplytoDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$DisplayName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$EmailAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [bool]$IncludeSubdomains,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [bool]$IfAuthenticated,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [bool]$Enabled,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FullUrl,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$UrlDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$TopLevelDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$ReplytoEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FirstFromAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$SecondFromAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sha256Hash,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FileName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderIp,

        [Parameter( Mandatory = $true, ParameterSetName = 'Batch' )]
        [ValidateNotNullOrEmpty()]
        [ValidateCount(1, 500)]
        [object[]]$Entry
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $ParameterData  = $FunctionName + '_Data'       -replace '-','_'

        $BodyMap = @{
            ResultType          = 'result_type'
            Sender              = 'sender'
            Domain              = 'domain'
            ObservedDomain      = 'observed_domain'
            ConfusedWithDomain  = 'confused_with_domain'
            TargetDomain        = 'target_domain'
            VisibleDomain       = 'visible_domain'
            ReplytoDomain       = 'replyto_domain'
            SenderDomain        = 'sender_domain'
            DisplayName         = 'display_name'
            EmailAddress        = 'email_address'
            IncludeSubdomains   = 'include_subdomains'
            IfAuthenticated     = 'if_authenticated'
            UserEmail           = 'user_email'
            Enabled             = 'enabled'
            FullUrl             = 'full_url'
            UrlDomain           = 'url_domain'
            TopLevelDomain      = 'top_level_domain'
            ReplytoEmail        = 'replyto_email'
            SenderAddress       = 'sender_address'
            FirstFromAddress    = 'first_from_address'
            SecondFromAddress   = 'second_from_address'
            Sha256Hash          = 'sha256_hash'
            FileName            = 'filename'
            FromEmail           = 'from_email'
            SenderIp            = 'sender_ip'
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $TeamPath = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/allow_list"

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
                foreach ($Name in $BodyMap.Keys) {
                    $Normalized[$Name.ToLowerInvariant()]                   = $BodyMap[$Name]
                    $Normalized[$BodyMap[$Name].Replace('_','')]            = $BodyMap[$Name]
                }

                $Items = foreach ($Item in $Entry) {

                    if ($Item -is [System.Collections.IDictionary]) {
                        $Pairs = foreach ($Key in $Item.Keys) { [pscustomobject]@{ Name = [string]$Key; Value = $Item[$Key] } }
                    }
                    else {
                        $Pairs = foreach ($Property in $Item.PSObject.Properties) { [pscustomobject]@{ Name = $Property.Name; Value = $Property.Value } }
                    }

                    $EntryBody = @{}
                    foreach ($Pair in $Pairs) {
                        $Key = $Pair.Name.ToLowerInvariant().Replace('_','')
                        if (-not $Normalized.ContainsKey($Key)) {
                            throw "[ $FunctionName ] - Unknown allow-list property [ $($Pair.Name) ]. Use the snake_case field names of the API"
                        }
                        if ($null -ne $Pair.Value) { $EntryBody[$Normalized[$Key]] = $Pair.Value }
                    }

                    if (-not $EntryBody.ContainsKey('result_type')) {
                        throw "[ $FunctionName ] - Every entry requires a value for [ result_type ]"
                    }

                    $EntryBody

                }

                $Data = @{ entries = @($Items) }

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
#EndRegion '.\Public\AllowList\New-InkyAllowList.ps1' 414
#Region '.\Public\AllowList\Remove-InkyAllowList.ps1' -1

function Remove-InkyAllowList {
<#
    .SYNOPSIS
        Removes an Inky allow-list entry from a team

    .DESCRIPTION
        The Remove-InkyAllowList cmdlet removes a single allow-list rule from a team

        The API returns no content when the entry is removed successfully

    .PARAMETER TeamId
        The id of the team to remove the allow-list entry from

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the allow-list entry to remove

    .EXAMPLE
        Remove-InkyAllowList -TeamId 'leafcust' -EntryId 'abc123'

        Removes the allow-list entry from the team

    .EXAMPLE
        Remove-InkyAllowList -TeamId 'leafcust' -EntryId 'abc123' -WhatIf

        Shows what would happen without removing the allow-list entry

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            DELETE /beta/teams/{team_id}/allow_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/AllowList/Remove-InkyAllowList.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Delete', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Delete' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Delete' )]
        [ValidateNotNullOrEmpty()]
        [string]$EntryId
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/allow_list/$([System.Uri]::EscapeDataString($EntryId))"

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("DELETE $ResourceUri")) {
            return Invoke-InkyRequest -Method DELETE -ResourceURI $ResourceUri
        }

    }

    end {}

}
#EndRegion '.\Public\AllowList\Remove-InkyAllowList.ps1' 78
#Region '.\Public\AllowList\Set-InkyAllowList.ps1' -1

function Set-InkyAllowList {
<#
    .SYNOPSIS
        Changes an Inky allow-list entry on a team

    .DESCRIPTION
        The Set-InkyAllowList cmdlet changes an existing allow-list rule on a team (PATCH)

        Only the properties supplied are sent and at least one is required. Null values
        are never sent. A supplied criterion replaces the whole criterion so send every
        field the rule matches on

        ResultType is immutable, delete the entry and create a new one with
        New-InkyAllowList to change the verdict

        GET /beta/result_types (Get-InkyResultType) lists which criteria fields each
        verdict takes

    .PARAMETER TeamId
        The id of the team the allow-list entry is on

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the allow-list entry to change

    .PARAMETER Sender
        For a sender-shaped ResultType, the sender to allow

        An email address (ceo@partner.com) or a domain (partner.com)

    .PARAMETER Domain
        For newly_registered_domain or blackhost_domain, the bare domain to allow

        For blocked_tld or spammy_tld, the domain of the URL that used the flagged top-level domain

    .PARAMETER ObservedDomain
        For confusable_domain or potential_conversation_hijack, the domain observed in the mail

    .PARAMETER ConfusedWithDomain
        For confusable_domain or potential_conversation_hijack, the legitimate domain it was confused with

    .PARAMETER TargetDomain
        For misleading_link, the actual link target domain

    .PARAMETER VisibleDomain
        For misleading_link, the domain shown to the recipient

    .PARAMETER ReplytoDomain
        For misleading_replyto, the Reply-To domain

    .PARAMETER SenderDomain
        For misleading_replyto, the From (sender) domain

    .PARAMETER DisplayName
        For the display name verdicts (confusable_display_name, internal_name_match_alt, suspicious_sender, possible_spoofed_VIP), the display name to match

    .PARAMETER EmailAddress
        For the display name verdicts, the email address the display name appeared with

    .PARAMETER IncludeSubdomains
        When true and the criterion is a domain, the rule also matches subdomains of that domain

        The API default is false

    .PARAMETER IfAuthenticated
        When true, the rule only applies to mail that passed sender authentication (SPF/DKIM/DMARC)

    .PARAMETER UserEmail
        The mailbox to scope this rule to

        Omit for a team-wide rule. A per-user rule is rejected at organization nodes

    .PARAMETER Enabled
        Whether the rule affects mail

        The API default for a new rule is true. Use $false to create or change a rule to the off position

    .PARAMETER FullUrl
        For the *_URL_alt and qr_code_alt verdicts, the whole URL to allow

        When supplied, UrlDomain must be its host

    .PARAMETER UrlDomain
        For the *_URL_alt and qr_code_alt verdicts, the URL's host exactly as it appears in the URL

        * is refused

    .PARAMETER TopLevelDomain
        For blocked_tld or spammy_tld, the flagged top-level domain without a leading dot (xyz or co.uk)

    .PARAMETER ReplytoEmail
        For misleading_replyto_alt, the Reply-To address

    .PARAMETER SenderAddress
        For misleading_replyto_alt, the From (sender) address

    .PARAMETER FirstFromAddress
        For invalid_from_header, the first value in the From header as it arrived

    .PARAMETER SecondFromAddress
        For invalid_from_header, the second value in the From header as it arrived

    .PARAMETER Sha256Hash
        For bad_attachment_alt, the attachment's SHA-256 checksum (64 hexadecimal characters)

    .PARAMETER FileName
        For bad_attachment_alt, the attachment filename exactly as the sender named it

    .PARAMETER FromEmail
        For spoofed_internal_sender and spoofed_internal_sender_recognized, the sender address to match

    .PARAMETER SenderIp
        For spoofed_internal_sender and spoofed_internal_sender_recognized, the sending IP address to match

    .EXAMPLE
        Set-InkyAllowList -TeamId 'leafcust' -EntryId 'abc123' -Enabled $false

        Disables an existing allow-list rule without deleting it

    .EXAMPLE
        Set-InkyAllowList -TeamId 'leafcust' -EntryId 'abc123' -Sender 'partner.org' -IncludeSubdomains $true -WhatIf

        Shows what would happen without changing the rule

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            PATCH /beta/teams/{team_id}/allow_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/AllowList/Set-InkyAllowList.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Modify', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$EntryId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sender,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$Domain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$ObservedDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$ConfusedWithDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$TargetDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$VisibleDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$ReplytoDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$DisplayName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$EmailAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [bool]$IncludeSubdomains,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [bool]$IfAuthenticated,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [bool]$Enabled,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FullUrl,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$UrlDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$TopLevelDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$ReplytoEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FirstFromAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$SecondFromAddress,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sha256Hash,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FileName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderIp

    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $ParameterData  = $FunctionName + '_Data'       -replace '-','_'

        $BodyMap = @{
            ResultType          = 'result_type'
            Sender              = 'sender'
            Domain              = 'domain'
            ObservedDomain      = 'observed_domain'
            ConfusedWithDomain  = 'confused_with_domain'
            TargetDomain        = 'target_domain'
            VisibleDomain       = 'visible_domain'
            ReplytoDomain       = 'replyto_domain'
            SenderDomain        = 'sender_domain'
            DisplayName         = 'display_name'
            EmailAddress        = 'email_address'
            IncludeSubdomains   = 'include_subdomains'
            IfAuthenticated     = 'if_authenticated'
            UserEmail           = 'user_email'
            Enabled             = 'enabled'
            FullUrl             = 'full_url'
            UrlDomain           = 'url_domain'
            TopLevelDomain      = 'top_level_domain'
            ReplytoEmail        = 'replyto_email'
            SenderAddress       = 'sender_address'
            FirstFromAddress    = 'first_from_address'
            SecondFromAddress   = 'second_from_address'
            Sha256Hash          = 'sha256_hash'
            FileName            = 'filename'
            FromEmail           = 'from_email'
            SenderIp            = 'sender_ip'
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $TeamPath = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/allow_list"

        #Region     [ Data Construction ]

        $Data = @{}
        foreach ($Parameter in $BodyMap.Keys) {
            if ($PSBoundParameters.ContainsKey($Parameter)) { $Data[$BodyMap[$Parameter]] = $PSBoundParameters[$Parameter] }
        }

        if ($Data.Count -eq 0) {
            throw "[ $FunctionName ] - At least one property to change must be supplied when changing an allow-list entry"
        }

        $Method      = 'PATCH'
        $ResourceUri = "$TeamPath/$([System.Uri]::EscapeDataString($EntryId))"

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
#EndRegion '.\Public\AllowList\Set-InkyAllowList.ps1' 320
#Region '.\Public\Authentication\Get-InkyMe.ps1' -1

function Get-InkyMe {
<#
    .SYNOPSIS
        Gets information about the current API key

    .DESCRIPTION
        The Get-InkyMe cmdlet gets metadata about the authenticated API key including
        its scope, permissions, lifecycle state, & expiration

        Useful as an integration health check. A successful response means the key works
        and the status property reports if it will keep working

            active  = normal state
            rotated = the key was replaced in the admin console & stops being accepted
                      at grace_expires_at

    .EXAMPLE
        Get-InkyMe

        Returns the metadata of the API key defined with Add-InkyAPIKey

    .EXAMPLE
        (Get-InkyMe).status

        Returns only the lifecycle status of the API key

    .NOTES
        Endpoints:
            GET /v1/me

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Authentication/Get-InkyMe.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param ()

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/v1/me'

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri

    }

    end {}

}
#EndRegion '.\Public\Authentication\Get-InkyMe.ps1' 63
#Region '.\Public\BlockList\Get-InkyBlockList.ps1' -1

function Get-InkyBlockList {
<#
    .SYNOPSIS
        Gets Inky block-list entries

    .DESCRIPTION
        The Get-InkyBlockList cmdlet gets the block-list rules across the estate,
        for a specific team, or a single block-list entry on a team

        Returns the raw API response. The rules are found in the block_list property

    .PARAMETER TeamId
        The id of the team to get block-list entries for

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the block-list entry to get

    .PARAMETER FromEmail
        Filter entries by the sender email address

    .PARAMETER FromDomain
        Filter entries by the sender domain

    .PARAMETER SenderIp
        Filter entries by the sending IP address

    .PARAMETER UserEmail
        Filter entries by the mailbox the rule is scoped to

    .PARAMETER ResultType
        Filter entries by the verdict the rule forces

        Allowed Values:
            blocked_sender
            spam_content
            graymail
            phishing_content
            potential_sender_risk

    .PARAMETER Enabled
        Filter entries by whether the rule is enabled

    .PARAMETER Inherited
        Include entries inherited from parent organization nodes

        The API default is true

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N items

        Allowed Value: 1-999

        Default value: 50

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyBlockList

        Gets the first 50 block-list entries across the estate

    .EXAMPLE
        Get-InkyBlockList -FromDomain 'evil.com' -AllResults

        Gets every block-list entry across the estate for a sender domain

    .EXAMPLE
        Get-InkyBlockList -TeamId 'leafcust' -ResultType phishing_content -Inherited $false

        Gets the phishing_content block-list entries of a team ignoring inherited entries

    .EXAMPLE
        Get-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123'

        Gets a single block-list entry from a team

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            GET /beta/block_list
            GET /beta/teams/{team_id}/block_list
            GET /beta/teams/{team_id}/block_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/BlockList/Get-InkyBlockList.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamList' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamEntry' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'TeamEntry' )]
        [ValidateNotNullOrEmpty()]
        [string]$EntryId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderIp,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateSet(
        'blocked_sender', 'spam_content', 'graymail', 'phishing_content',
        'potential_sender_risk'
        )]
        [string]$ResultType,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [bool]$Enabled,

        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [bool]$Inherited,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateRange(1, 999)]
        [int]$Limit,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'Index'     { $ResourceUri = '/beta/block_list' }
            'TeamList'  { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/block_list" }
            'TeamEntry' { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/block_list/$([System.Uri]::EscapeDataString($EntryId))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -ne 'TeamEntry') {
            if ($FromEmail)     { $UriParameters['from_email']  = $FromEmail }
            if ($FromDomain)    { $UriParameters['from_domain'] = $FromDomain }
            if ($SenderIp)      { $UriParameters['sender_ip']   = $SenderIp }
            if ($UserEmail)     { $UriParameters['user_email']  = $UserEmail }
            if ($ResultType)    { $UriParameters['result_type'] = $ResultType }

            if ($PSBoundParameters.ContainsKey('Enabled'))      { $UriParameters['enabled']     = $Enabled }
            if ($PSBoundParameters.ContainsKey('Inherited'))    { $UriParameters['inherited']   = $Inherited }

            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 999 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'block_list'

    }

    end {}

}
#EndRegion '.\Public\BlockList\Get-InkyBlockList.ps1' 213
#Region '.\Public\BlockList\New-InkyBlockList.ps1' -1

function New-InkyBlockList {
<#
    .SYNOPSIS
        Adds Inky block-list entries to a team

    .DESCRIPTION
        The New-InkyBlockList cmdlet adds a block-list rule to a team (Create) or adds many
        rules in a single call (Batch)

        A block-list rule forces a verdict (ResultType) for matching mail. A new rule needs at
        least one of FromEmail, FromDomain or SenderIp

        Subdomain coverage is automatic for a FromDomain on a registered domain, there is no flag for it

        The Batch parameter set accepts 1 to 500 entries per call. Each entry is a hashtable or object
        using the API's snake_case body field names (result_type, from_email, from_domain, sender_ip,
        if_unauthenticated, user_email, enabled). The PascalCase parameter names are also accepted.
        A row which fails API validation causes the whole call to be rejected with a 400

        Only the properties supplied are sent to the API, null values are never sent

        Use Set-InkyBlockList to change an existing rule

    .PARAMETER TeamId
        The id of the team to add the block-list entry to

        Accepts pipeline input by property name (team_id)

    .PARAMETER ResultType
        The verdict this rule forces for matching mail

        Immutable once created

        Allowed Values:
            blocked_sender
            spam_content
            graymail
            phishing_content
            potential_sender_risk

    .PARAMETER FromEmail
        The sender email address to match

    .PARAMETER FromDomain
        The sender domain to match

        A registered domain (evil.com) also matches all of its subdomains

    .PARAMETER SenderIp
        The sending IP address to match

        A single IP address, not a CIDR block

    .PARAMETER IfUnauthenticated
        When true, the rule only applies to mail that failed sender authentication (SPF/DKIM/DMARC)

    .PARAMETER UserEmail
        The mailbox to scope this rule to

        Omit for a team-wide rule. A per-user rule is rejected at organization nodes

    .PARAMETER Enabled
        Whether the rule affects mail

        The API default for a new rule is true. Use $false to create or change a rule to the off position

    .PARAMETER Entry
        An array of 1 to 500 block-list rules to add in a single call

        Each item is a hashtable or object using the API's snake_case body field names
        and requires a result_type value

    .EXAMPLE
        New-InkyBlockList -TeamId 'leafcust' -ResultType phishing_content -FromDomain 'evil.com'

        Blocks mail from evil.com and its subdomains with a phishing_content verdict

    .EXAMPLE
        New-InkyBlockList -TeamId 'leafcust' -Entry @{ result_type = 'spam_content'; from_email = 'bad@evil.com' }, @{ result_type = 'blocked_sender'; sender_ip = '203.0.113.10' }

        Adds multiple block-list rules to the team in a single call

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            POST  /beta/teams/{team_id}/block_list
            POST  /beta/teams/{team_id}/block_list:batch

    .LINK
        https://celerium.github.io/Celerium.Inky/site/BlockList/New-InkyBlockList.html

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
        [ValidateSet(
        'blocked_sender', 'spam_content', 'graymail', 'phishing_content',
        'potential_sender_risk'
        )]
        [string]$ResultType,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderIp,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [bool]$IfUnauthenticated,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Create' )]
        [bool]$Enabled,

        [Parameter( Mandatory = $true, ParameterSetName = 'Batch' )]
        [ValidateNotNullOrEmpty()]
        [ValidateCount(1, 500)]
        [object[]]$Entry
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $ParameterData  = $FunctionName + '_Data'       -replace '-','_'

        $BodyMap = @{
            ResultType          = 'result_type'
            FromEmail           = 'from_email'
            FromDomain          = 'from_domain'
            SenderIp            = 'sender_ip'
            IfUnauthenticated   = 'if_unauthenticated'
            UserEmail           = 'user_email'
            Enabled             = 'enabled'
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $TeamPath = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/block_list"

        #Region     [ Data Construction ]

        switch ($PSCmdlet.ParameterSetName) {

            'Create' {

                $Body = @{}
                foreach ($Parameter in $BodyMap.Keys) {
                    if ($PSBoundParameters.ContainsKey($Parameter)) { $Body[$BodyMap[$Parameter]] = $PSBoundParameters[$Parameter] }
                }

                                if (-not ($Body.ContainsKey('from_email') -or $Body.ContainsKey('from_domain') -or $Body.ContainsKey('sender_ip'))) {
                    throw "[ $FunctionName ] - At least one of FromEmail, FromDomain or SenderIp must be supplied when creating a block-list entry"
                }
                $Method      = 'POST'
                $ResourceUri = $TeamPath

                $Data = $Body

            }

            'Batch' {

                $Method      = 'POST'
                $ResourceUri = "${TeamPath}:batch"

                $Normalized = @{}
                foreach ($Name in $BodyMap.Keys) {
                    $Normalized[$Name.ToLowerInvariant()]                   = $BodyMap[$Name]
                    $Normalized[$BodyMap[$Name].Replace('_','')]            = $BodyMap[$Name]
                }

                $Items = foreach ($Item in $Entry) {

                    if ($Item -is [System.Collections.IDictionary]) {
                        $Pairs = foreach ($Key in $Item.Keys) { [pscustomobject]@{ Name = [string]$Key; Value = $Item[$Key] } }
                    }
                    else {
                        $Pairs = foreach ($Property in $Item.PSObject.Properties) { [pscustomobject]@{ Name = $Property.Name; Value = $Property.Value } }
                    }

                    $EntryBody = @{}
                    foreach ($Pair in $Pairs) {
                        $Key = $Pair.Name.ToLowerInvariant().Replace('_','')
                        if (-not $Normalized.ContainsKey($Key)) {
                            throw "[ $FunctionName ] - Unknown block-list property [ $($Pair.Name) ]. Use the snake_case field names of the API"
                        }
                        if ($null -ne $Pair.Value) { $EntryBody[$Normalized[$Key]] = $Pair.Value }
                    }

                    if (-not $EntryBody.ContainsKey('result_type')) {
                        throw "[ $FunctionName ] - Every entry requires a value for [ result_type ]"
                    }
                    if (-not ($EntryBody.ContainsKey('from_email') -or $EntryBody.ContainsKey('from_domain') -or $EntryBody.ContainsKey('sender_ip'))) {
                        throw "[ $FunctionName ] - Every entry requires at least one of [ from_email, from_domain, sender_ip ]"
                    }

                    $EntryBody

                }

                $Data = @{ entries = @($Items) }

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
#EndRegion '.\Public\BlockList\New-InkyBlockList.ps1' 245
#Region '.\Public\BlockList\Remove-InkyBlockList.ps1' -1

function Remove-InkyBlockList {
<#
    .SYNOPSIS
        Removes an Inky block-list entry from a team

    .DESCRIPTION
        The Remove-InkyBlockList cmdlet removes a single block-list rule from a team

        The API returns no content when the entry is removed successfully

    .PARAMETER TeamId
        The id of the team to remove the block-list entry from

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the block-list entry to remove

    .EXAMPLE
        Remove-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123'

        Removes the block-list entry from the team

    .EXAMPLE
        Remove-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123' -WhatIf

        Shows what would happen without removing the block-list entry

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            DELETE /beta/teams/{team_id}/block_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/BlockList/Remove-InkyBlockList.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Delete', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Delete' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Delete' )]
        [ValidateNotNullOrEmpty()]
        [string]$EntryId
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/block_list/$([System.Uri]::EscapeDataString($EntryId))"

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("DELETE $ResourceUri")) {
            return Invoke-InkyRequest -Method DELETE -ResourceURI $ResourceUri
        }

    }

    end {}

}
#EndRegion '.\Public\BlockList\Remove-InkyBlockList.ps1' 78
#Region '.\Public\BlockList\Set-InkyBlockList.ps1' -1

function Set-InkyBlockList {
<#
    .SYNOPSIS
        Changes an Inky block-list entry on a team

    .DESCRIPTION
        The Set-InkyBlockList cmdlet changes an existing block-list rule on a team (PATCH)

        Only the properties supplied are sent and at least one is required. Null values
        are never sent. ResultType is immutable, delete the entry and create a new one
        with New-InkyBlockList to change the verdict

    .PARAMETER TeamId
        The id of the team the block-list entry is on

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the block-list entry to change

    .PARAMETER FromEmail
        The sender email address to match

    .PARAMETER FromDomain
        The sender domain to match

        A registered domain (evil.com) also matches all of its subdomains

    .PARAMETER SenderIp
        The sending IP address to match

        A single IP address, not a CIDR block

    .PARAMETER IfUnauthenticated
        When true, the rule only applies to mail that failed sender authentication (SPF/DKIM/DMARC)

    .PARAMETER UserEmail
        The mailbox to scope this rule to

        Omit for a team-wide rule. A per-user rule is rejected at organization nodes

    .PARAMETER Enabled
        Whether the rule affects mail

        The API default for a new rule is true. Use $false to change a rule to the off position

    .EXAMPLE
        Set-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123' -Enabled $false

        Disables an existing block-list rule without deleting it

    .EXAMPLE
        Set-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123' -FromDomain 'evil.org' -WhatIf

        Shows what would happen without changing the rule

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            PATCH /beta/teams/{team_id}/block_list/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/BlockList/Set-InkyBlockList.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Modify', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$EntryId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$SenderIp,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [bool]$IfUnauthenticated,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$UserEmail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [bool]$Enabled

    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'
        $ParameterData  = $FunctionName + '_Data'       -replace '-','_'

        $BodyMap = @{
            ResultType          = 'result_type'
            FromEmail           = 'from_email'
            FromDomain          = 'from_domain'
            SenderIp            = 'sender_ip'
            IfUnauthenticated   = 'if_unauthenticated'
            UserEmail           = 'user_email'
            Enabled             = 'enabled'
        }

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $TeamPath = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/block_list"

        #Region     [ Data Construction ]

        $Data = @{}
        foreach ($Parameter in $BodyMap.Keys) {
            if ($PSBoundParameters.ContainsKey($Parameter)) { $Data[$BodyMap[$Parameter]] = $PSBoundParameters[$Parameter] }
        }

        if ($Data.Count -eq 0) {
            throw "[ $FunctionName ] - At least one property to change must be supplied when changing a block-list entry"
        }

        $Method      = 'PATCH'
        $ResourceUri = "$TeamPath/$([System.Uri]::EscapeDataString($EntryId))"

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
#EndRegion '.\Public\BlockList\Set-InkyBlockList.ps1' 157
#Region '.\Public\Messages\Get-InkyMessage.ps1' -1

function Get-InkyMessage {
<#
    .SYNOPSIS
        Searches the messages Inky processed for a team

    .DESCRIPTION
        The Get-InkyMessage cmdlet searches the analysis record Inky keeps for every inbound
        message it processed for a team, newest first. It is the programmatic form of the
        console Observations view

        Every row is a message copy, one message delivered to three mailboxes is three rows.
        Filters are exact terms which are ANDed together. There is no free-text or subject search

        Returns the raw API response. The messages are found in the messages property

    .PARAMETER TeamId
        The id of the team to search the messages of

        An organization node can be used to search every team beneath it

        Accepts pipeline input by property name (team_id)

    .PARAMETER Since
        Start of the search window

        Defaults to seven days before Until. The window may not exceed 90 days

    .PARAMETER Until
        End of the search window

        Defaults to now

    .PARAMETER Recipient
        Only messages addressed to this protected mailbox (exact, case-insensitive)

    .PARAMETER Sender
        Only messages whose From address is exactly this (case-insensitive)

    .PARAMETER FromDomain
        Only messages whose From domain is exactly this (case-insensitive)

    .PARAMETER Rfc822MessageId
        Only copies of the message with this RFC822 Message-ID header

        Angle brackets are optional

    .PARAMETER ThreatLevel
        Only messages with this overall Inky verdict

        Allowed Values:
            danger
            caution
            neutral

    .PARAMETER Reason
        Only messages carrying this detection by its message code

        Multiple codes can be defined and match any of them. An unknown code is rejected by the API

    .PARAMETER DeliveryTarget
        Only messages delivered to this location

        Allowed Values:
            inbox
            junk
            user_quarantine
            admin_quarantine

    .PARAMETER ResultCategory
        Only messages with this result category

        Allowed Values:
            neutral
            caution-non-spam
            caution-spam
            caution-hi-spam
            danger
            danger-hi

    .PARAMETER Reported
        Filter on whether a user reported the message

        $true returns only messages at least one user reported, $false returns only messages
        nobody reported. Omit the parameter to not filter

    .PARAMETER Detail
        Return the full record of every message instead of the summary row

        Includes links, attachments, address headers and transport details

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N items

        Allowed Value: 1-100

        Default value: 25

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyMessage -TeamId 'leafcust'

        Gets the first 25 messages of the last seven days for the team

    .EXAMPLE
        Get-InkyMessage -TeamId 'leafcust' -Recipient 'jane@cust.com' -ThreatLevel danger -AllResults

        Gets every dangerous message delivered to a mailbox in the last seven days

    .EXAMPLE
        Get-InkyMessage -TeamId 'leafcust' -Since (Get-Date).AddDays(-30) -Reason 'reason_one','reason_two' -Reported $true -Detail

        Gets the full records of reported messages carrying either detection over 30 days

    .NOTES
        Beta endpoint which may change or be removed without notice

        The endpoint rejects any query parameter it does not declare with a 400 VALIDATION_ERROR

        Passing the team_id of an organization node searches every team beneath it, each row
        carries the team_id which received the message. A node with more than 1000 teams
        beneath it is refused

        Endpoints:
            GET /beta/teams/{team_id}/messages

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Messages/Get-InkyMessage.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [datetime]$Since,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [datetime]$Until,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Recipient,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sender,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$FromDomain,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Rfc822MessageId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateSet('danger', 'caution', 'neutral')]
        [string]$ThreatLevel,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string[]]$Reason,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateSet('inbox', 'junk', 'user_quarantine', 'admin_quarantine')]
        [string]$DeliveryTarget,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateSet('neutral', 'caution-non-spam', 'caution-spam', 'caution-hi-spam', 'danger', 'danger-hi')]
        [string]$ResultCategory,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [bool]$Reported,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [switch]$Detail,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateRange(1, 100)]
        [int]$Limit,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/messages"

        #Region     [ Parameter Translation ]

        if ($Since)             { $UriParameters['since']               = $Since }
        if ($Until)             { $UriParameters['until']               = $Until }
        if ($Recipient)         { $UriParameters['recipient']           = $Recipient }
        if ($Sender)            { $UriParameters['sender']              = $Sender }
        if ($FromDomain)        { $UriParameters['from_domain']         = $FromDomain }
        if ($Rfc822MessageId)   { $UriParameters['rfc822_message_id']   = $Rfc822MessageId }
        if ($ThreatLevel)       { $UriParameters['threat_level']        = $ThreatLevel }
        if ($Reason)            { $UriParameters['reason']              = @($Reason) }
        if ($DeliveryTarget)    { $UriParameters['delivery_target']     = $DeliveryTarget }
        if ($ResultCategory)    { $UriParameters['result_category']     = $ResultCategory }

        if ($PSBoundParameters.ContainsKey('Reported')) { $UriParameters['reported'] = $Reported }
        if ($Detail)            { $UriParameters['detail'] = $true }

        if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
        if ($Limit)     { $UriParameters['limit']   = $Limit }
        elseif ($AllResults) { $UriParameters['limit'] = 100 }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'messages'

    }

    end {}

}
#EndRegion '.\Public\Messages\Get-InkyMessage.ps1' 253
#Region '.\Public\Reference\Get-InkyResultType.ps1' -1

function Get-InkyResultType {
<#
    .SYNOPSIS
        Gets the Inky verdict types

    .DESCRIPTION
        The Get-InkyResultType cmdlet gets every result_type the allow-list and block-list
        can return, with the name the Inky console shows for it, what it means, which criterion
        fields an allow-list verdict takes and where a rule carrying it can be authored

        The code is the identifier, the label is not. Two codes can resolve to the same label,
        so key on code. Labels and descriptions are EN-US

        The response is not paginated and the endpoint takes no parameters. The vocabulary is
        small and static, so the result is safe to cache

        Returns the raw API response

    .EXAMPLE
        Get-InkyResultType

        Gets every verdict type

    .EXAMPLE
        $ResultTypes = Get-InkyResultType

        Stores the vocabulary so it can be reused without calling the API again

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            GET /beta/result_types

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Reference/Get-InkyResultType.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param ()

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        $ResourceUri = '/beta/result_types'

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters

    }

    end {}

}
#EndRegion '.\Public\Reference\Get-InkyResultType.ps1' 71
#Region '.\Public\ReportedMail\Get-InkyReportedMail.ps1' -1

function Get-InkyReportedMail {
<#
    .SYNOPSIS
        Gets Inky reported mail

    .DESCRIPTION
        The Get-InkyReportedMail cmdlet gets the inbox of mail users reported that
        still needs a decision. It can list reported mail across the estate, list
        the reported mail of a single team, or get a single reported-mail record

        By default the list returns the last 7 days of activity. Using CreatedSince,
        CreatedUntil, UpdatedSince or Rfc822MessageId replaces that window. UpdatedSince
        and Rfc822MessageId also return records which are already remediated

        Returns the raw API response. The records are found in the records property.
        Every page of a list also returns poll_from, the value to use as UpdatedSince
        the next time the collection is read to keep a copy current

    .PARAMETER TeamId
        The id of the team to get reported mail for

        Accepts pipeline input by property name (team_id)

    .PARAMETER RecordId
        The id (UUID) of the reported-mail record to get

        Accepts pipeline input by property name (record_id)

    .PARAMETER Search
        Case-insensitive substring match on the record title

    .PARAMETER CreatedSince
        Only records created at or after this date and time (inclusive)

        Replaces the default 7-day window

    .PARAMETER CreatedUntil
        Only records created at or before this date and time (inclusive)

        Replaces the default 7-day window

    .PARAMETER UpdatedSince
        Only records updated at or after this date and time (inclusive)

        Use the poll_from value of the previous read to keep a copy current.
        Records which left the inbox since then are returned too

    .PARAMETER Rfc822MessageId
        Only records containing the message with this RFC822 Message-ID

        Surrounding angle brackets are optional. Already remediated records match too

    .PARAMETER Sender
        Refine the Rfc822MessageId filter to the message from this sender

        Requires Rfc822MessageId

    .PARAMETER Severity
        Only records with this severity

        Allowed Values:
            informational
            low
            medium
            high
            critical

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N items

        Allowed Value: 1-100

        Default value: 25

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyReportedMail

        Gets the first 25 reported mail records of the last 7 days across the estate

    .EXAMPLE
        Get-InkyReportedMail -Severity high -AllResults

        Gets every high severity reported mail record across the estate

    .EXAMPLE
        Get-InkyReportedMail -TeamId 'leafcust' -UpdatedSince (Get-Date).AddHours(-1)

        Gets the reported mail of a team which changed in the last hour

    .EXAMPLE
        Get-InkyReportedMail -TeamId 'leafcust' -RecordId '3f9a1c72-5b84-4e21-9c33-1d7e02a4b8f5'

        Gets a single reported-mail record including its items and reports

    .NOTES
        Beta endpoints which may change or be removed without notice

        Sending the same first page again within 60 seconds is refused with a 429 POLLED_TOO_SOON.
        Poll with UpdatedSince instead

        Endpoints:
            GET /beta/reported_mail
            GET /beta/teams/{team_id}/reported_mail
            GET /beta/teams/{team_id}/reported_mail/{record_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/ReportedMail/Get-InkyReportedMail.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamList' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamRecord' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamRecord' )]
        [ValidateNotNullOrEmpty()]
        [Alias('record_id')]
        [string]$RecordId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Search,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [datetime]$CreatedSince,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [datetime]$CreatedUntil,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [datetime]$UpdatedSince,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Rfc822MessageId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Sender,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateSet('informational', 'low', 'medium', 'high', 'critical')]
        [string]$Severity,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateRange(1, 100)]
        [int]$Limit,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'Index'      { $ResourceUri = '/beta/reported_mail' }
            'TeamList'   { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail" }
            'TeamRecord' { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -ne 'TeamRecord') {
            if ($Search)            { $UriParameters['search']              = $Search }
            if ($CreatedSince)      { $UriParameters['created_since']       = $CreatedSince }
            if ($CreatedUntil)      { $UriParameters['created_until']       = $CreatedUntil }
            if ($UpdatedSince)      { $UriParameters['updated_since']       = $UpdatedSince }
            if ($Rfc822MessageId)   { $UriParameters['rfc822_message_id']   = $Rfc822MessageId }
            if ($Sender)            { $UriParameters['sender']              = $Sender }
            if ($Severity)          { $UriParameters['severity']            = $Severity }

            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 100 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'records'

    }

    end {}

}
#EndRegion '.\Public\ReportedMail\Get-InkyReportedMail.ps1' 231
#Region '.\Public\ReportedMail\Get-InkyReportedMailAction.ps1' -1

function Get-InkyReportedMailAction {
<#
    .SYNOPSIS
        Gets the actions available for a reported-mail item

    .DESCRIPTION
        The Get-InkyReportedMailAction cmdlet gets the allow-list and block-list options
        available for the message of a reported-mail item

        Each option carries a stable action_id and the exact criteria the rule would match.
        Options whose rule is already active on the team carry already_exists = true.
        Use the action_id with New-InkyReportedMailAction to apply an option

        Returns the raw API response. The options are found in the actions property

    .PARAMETER TeamId
        The id of the team the reported mail belongs to

        Accepts pipeline input by property name (team_id)

    .PARAMETER RecordId
        The id (UUID) of the reported-mail record

        Accepts pipeline input by property name (record_id)

    .PARAMETER ItemId
        The id (UUID) of the item on the record, as returned in the items of the record

        Accepts pipeline input by property name (item_id)

    .EXAMPLE
        Get-InkyReportedMailAction -TeamId 'leafcust' -RecordId '3f9a1c72-5b84-4e21-9c33-1d7e02a4b8f5' -ItemId '8c1d4e60-2a97-4b13-8f52-6e0b93d7a1c4'

        Gets the allow-list and block-list options for the item

    .EXAMPLE
        (Get-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId).actions | Where-Object { -not $_.already_exists }

        Gets only the options whose rule does not exist yet on the team

    .NOTES
        Beta endpoint which may change or be removed without notice

        This read requires the reported_mail.execute permission, a key holding only
        reported_mail.read receives a 403

        Endpoints:
            GET /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/actions

    .LINK
        https://celerium.github.io/Celerium.Inky/site/ReportedMail/Get-InkyReportedMailAction.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [Alias('record_id')]
        [string]$RecordId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [Alias('item_id')]
        [string]$ItemId
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId))/items/$([System.Uri]::EscapeDataString($ItemId))/actions"

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters

    }

    end {}

}
#EndRegion '.\Public\ReportedMail\Get-InkyReportedMailAction.ps1' 101
#Region '.\Public\ReportedMail\New-InkyReportedMail.ps1' -1

function New-InkyReportedMail {
<#
    .SYNOPSIS
        Remediates or dismisses Inky reported mail

    .DESCRIPTION
        The New-InkyReportedMail cmdlet applies a verdict to reported mail (POST) or clears it
        from the reported-mail collection without a verdict

        Record      Applies a verdict to every open item of a single record
        Item        Applies a verdict to a single message copy of a record
        BulkRemediate   Applies one verdict to many records, or selected items within them
        BulkDismiss     Clears many records, or selected items within them, without a verdict.
                        The user reports are left untouched and the record closes with a no_action resolution

        User reports matching the verdict are confirmed and the rest are rejected

        Each target of a bulk call is applied independently and the API returns 200 whenever the
        request itself was valid, read the summary and results properties of the response to see
        what actually landed. A single target is a normal call, send a one-element array

    .PARAMETER TeamId
        The id of the team the reported mail belongs to

        Accepts pipeline input by property name (team_id)

    .PARAMETER RecordId
        The id (UUID) of the reported-mail record

        Accepts pipeline input by property name (record_id)

    .PARAMETER ItemId
        The id (UUID) of the item on the record

        Accepts pipeline input by property name (item_id)

    .PARAMETER Verdict
        The verdict to apply

        Allowed Values:
            safe
            spam
            phish

    .PARAMETER Target
        The records, or specific items within them, to act on

        Each target is a hashtable or object with a record_id (RecordId is also accepted) and an
        optional item_ids (ItemIds is also accepted) list. When item_ids is omitted every open
        item of the record is used

        A maximum of 200 targets is allowed per request and a record may only appear once

    .PARAMETER Dismiss
        Dismiss the targets without rendering a verdict

    .EXAMPLE
        New-InkyReportedMail -TeamId 'leafcust' -RecordId '3f9a1c72-5b84-4e21-9c33-1d7e02a4b8f5' -Verdict phish

        Closes the record as phish, a 409 is returned when the record already has a resolution

    .EXAMPLE
        New-InkyReportedMail -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -Verdict safe

        Resolves a single message copy of the record as safe

    .EXAMPLE
        New-InkyReportedMail -Target @{ record_id = $RecordId; item_ids = @($ItemId) } -Verdict spam

        Remediates the selected item of one record as spam using the bulk endpoint

    .EXAMPLE
        New-InkyReportedMail -Target @( @{ record_id = $RecordIdOne }, @{ record_id = $RecordIdTwo } ) -Dismiss

        Dismisses two records without a verdict

    .NOTES
        Beta endpoints which may change or be removed without notice

        The cmdlet uses a ConfirmImpact of High because remediation can affect many mailboxes.
        Use -Confirm:$false to suppress the prompt in automation

        Requires the reported_mail.execute permission

        Endpoints:
            POST /beta/teams/{team_id}/reported_mail/{record_id}:remediate
            POST /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}:remediate
            POST /beta/reported_mail:remediate
            POST /beta/reported_mail:dismiss

    .LINK
        https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMail.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Record', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Record' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Item' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Record' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Item' )]
        [ValidateNotNullOrEmpty()]
        [Alias('record_id')]
        [string]$RecordId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Item' )]
        [ValidateNotNullOrEmpty()]
        [Alias('item_id')]
        [string]$ItemId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Record' )]
        [Parameter( Mandatory = $true, ParameterSetName = 'Item' )]
        [Parameter( Mandatory = $true, ParameterSetName = 'BulkRemediate' )]
        [ValidateSet('safe', 'spam', 'phish')]
        [string]$Verdict,

        [Parameter( Mandatory = $true, ParameterSetName = 'BulkRemediate' )]
        [Parameter( Mandatory = $true, ParameterSetName = 'BulkDismiss' )]
        [ValidateNotNullOrEmpty()]
        [object[]]$Target,

        [Parameter( Mandatory = $true, ParameterSetName = 'BulkDismiss' )]
        [switch]$Dismiss
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $ParameterData      = $FunctionName + '_Data'            -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Method = 'POST'

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -in 'BulkRemediate', 'BulkDismiss') {

            if (@($Target).Count -gt 200) {
                $ErrorRecord = [System.Management.Automation.ErrorRecord]::new(
                    [System.ArgumentException]::new("A maximum of 200 targets is allowed per request, [ $(@($Target).Count) ] were supplied"),
                    'TooManyTargets',
                    [System.Management.Automation.ErrorCategory]::InvalidArgument,
                    $Target
                )
                $PSCmdlet.ThrowTerminatingError($ErrorRecord)
            }

            $Targets = [System.Collections.Generic.List[object]]::new()

            foreach ($Entry in @($Target)) {

                $RecordValue = $null
                $ItemValue   = $null

                if ($Entry -is [System.Collections.IDictionary]) {
                    foreach ($Key in $Entry.Keys) {
                        if ($Key -in 'record_id', 'RecordId') { $RecordValue = $Entry[$Key] }
                        if ($Key -in 'item_ids', 'ItemIds')   { $ItemValue   = $Entry[$Key] }
                    }
                }
                else {
                    foreach ($Property in $Entry.PSObject.Properties) {
                        if ($Property.Name -in 'record_id', 'RecordId') { $RecordValue = $Property.Value }
                        if ($Property.Name -in 'item_ids', 'ItemIds')   { $ItemValue   = $Property.Value }
                    }
                }

                if ([string]::IsNullOrWhiteSpace([string]$RecordValue)) {
                    $ErrorRecord = [System.Management.Automation.ErrorRecord]::new(
                        [System.ArgumentException]::new('Each target requires a record_id (or RecordId) value'),
                        'TargetMissingRecordId',
                        [System.Management.Automation.ErrorCategory]::InvalidArgument,
                        $Entry
                    )
                    $PSCmdlet.ThrowTerminatingError($ErrorRecord)
                }

                $TargetData = [ordered]@{ record_id = [string]$RecordValue }

                $ItemList = @($ItemValue | Where-Object { $null -ne $_ -and "$_" -ne '' } | ForEach-Object { [string]$_ })
                if ($ItemList.Count -gt 0) { $TargetData['item_ids'] = $ItemList }

                $Targets.Add($TargetData)

            }

        }

        #EndRegion  [ Parameter Translation ]

        #Region     [ Data Construction ]

        switch ($PSCmdlet.ParameterSetName) {

            'Record' {
                $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId)):remediate"
                $Data           = @{ verdict = $Verdict }
            }

            'Item' {
                $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId))/items/$([System.Uri]::EscapeDataString($ItemId)):remediate"
                $Data           = @{ verdict = $Verdict }
            }

            'BulkRemediate' {
                $ResourceUri    = '/beta/reported_mail:remediate'
                $Data           = [ordered]@{ targets = @($Targets); verdict = $Verdict }
            }

            'BulkDismiss' {
                $ResourceUri    = '/beta/reported_mail:dismiss'
                $Data           = @{ targets = @($Targets) }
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
#EndRegion '.\Public\ReportedMail\New-InkyReportedMail.ps1' 243
#Region '.\Public\ReportedMail\New-InkyReportedMailAction.ps1' -1

function New-InkyReportedMailAction {
<#
    .SYNOPSIS
        Applies an allow-list or block-list action to a reported-mail item

    .DESCRIPTION
        The New-InkyReportedMailAction cmdlet applies one option from the actions listing of a
        reported-mail item, addressed by its action_id

        The server recomputes the current options and matches the id, the request never carries
        match criteria. The matched rule is written to the allow-list or block-list of the team
        of the record and the response carries the id of the created entry

        Valid action ids are returned by Get-InkyReportedMailAction

    .PARAMETER TeamId
        The id of the team the reported mail belongs to

        Accepts pipeline input by property name (team_id)

    .PARAMETER RecordId
        The id (UUID) of the reported-mail record

        Accepts pipeline input by property name (record_id)

    .PARAMETER ItemId
        The id (UUID) of the item on the record

        Accepts pipeline input by property name (item_id)

    .PARAMETER ActionId
        The action_id of one option returned by Get-InkyReportedMailAction

        Maximum length: 64 characters

        Accepts pipeline input by property name (action_id)

    .EXAMPLE
        New-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -ActionId 'a1b2c3d4e5f60718'

        Applies the option to the allow-list or block-list of the team

    .EXAMPLE
        Get-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId | Select-Object -ExpandProperty actions | Select-Object -First 1 | New-InkyReportedMailAction -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId

        Applies the first available option returned for the item

    .NOTES
        Beta endpoint which may change or be removed without notice

        Requires reported_mail.execute plus the create permission of the target list
        (allow_list.create or block_list.create). A privileged allow option also requires
        allow_list.execute. A 409 is returned when an equivalent rule is already active

        Endpoints:
            POST /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/actions:apply

    .LINK
        https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMailAction.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Apply', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Apply' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Apply' )]
        [ValidateNotNullOrEmpty()]
        [Alias('record_id')]
        [string]$RecordId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Apply' )]
        [ValidateNotNullOrEmpty()]
        [Alias('item_id')]
        [string]$ItemId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Apply' )]
        [ValidateNotNullOrEmpty()]
        [ValidateLength(1, 64)]
        [Alias('action_id')]
        [string]$ActionId
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $ParameterData      = $FunctionName + '_Data'            -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Method         = 'POST'
        $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId))/items/$([System.Uri]::EscapeDataString($ItemId))/actions:apply"

        #Region     [ Data Construction ]

        $Data = @{ action_id = $ActionId }

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
#EndRegion '.\Public\ReportedMail\New-InkyReportedMailAction.ps1' 122
#Region '.\Public\ReportedMail\New-InkyReportedMailReport.ps1' -1

function New-InkyReportedMailReport {
<#
    .SYNOPSIS
        Reviews a user report on a reported-mail item

    .DESCRIPTION
        The New-InkyReportedMailReport cmdlet records the review outcome of one user report
        under an item of a reported-mail record: confirm the judgment of the reporter or reject it

        The report is addressed through its record and item. A report which is not on the item,
        or an item which is not on the record, returns a 404

        Returns the full record

    .PARAMETER TeamId
        The id of the team the reported mail belongs to

        Accepts pipeline input by property name (team_id)

    .PARAMETER RecordId
        The id (UUID) of the reported-mail record

        Accepts pipeline input by property name (record_id)

    .PARAMETER ItemId
        The id (UUID) of the item on the record

        Accepts pipeline input by property name (item_id)

    .PARAMETER ReportId
        The id of the user report, as carried on each report inside the record detail

        Accepts pipeline input by property name (report_id)

    .PARAMETER Status
        The review outcome

        Allowed Values:
            confirmed
            rejected

    .EXAMPLE
        New-InkyReportedMailReport -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -ReportId 1234 -Status confirmed

        Confirms the judgment of the reporter

    .EXAMPLE
        New-InkyReportedMailReport -TeamId 'leafcust' -RecordId $RecordId -ItemId $ItemId -ReportId 1234 -Status rejected

        Rejects the judgment of the reporter

    .NOTES
        Beta endpoint which may change or be removed without notice

        Requires the reported_mail.execute permission

        Endpoints:
            POST /beta/teams/{team_id}/reported_mail/{record_id}/items/{item_id}/reports/{report_id}:review

    .LINK
        https://celerium.github.io/Celerium.Inky/site/ReportedMail/New-InkyReportedMailReport.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Review', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Review' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Review' )]
        [ValidateNotNullOrEmpty()]
        [Alias('record_id')]
        [string]$RecordId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Review' )]
        [ValidateNotNullOrEmpty()]
        [Alias('item_id')]
        [string]$ItemId,

        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Review' )]
        [Alias('report_id')]
        [int]$ReportId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Review' )]
        [ValidateSet('confirmed', 'rejected')]
        [string]$Status
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $ParameterData      = $FunctionName + '_Data'            -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $Method         = 'POST'
        $ResourceUri    = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/reported_mail/$([System.Uri]::EscapeDataString($RecordId))/items/$([System.Uri]::EscapeDataString($ItemId))/reports/$ReportId`:review"

        #Region     [ Data Construction ]

        $Data = @{ status = $Status }

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
#EndRegion '.\Public\ReportedMail\New-InkyReportedMailReport.ps1' 126
#Region '.\Public\Statistics\Get-InkyStatistic.ps1' -1

function Get-InkyStatistic {
<#
    .SYNOPSIS
        Gets the daily message counts of an Inky team

    .DESCRIPTION
        The Get-InkyStatistic cmdlet gets the daily counts of the inbound mail Inky analysed
        for a single team. Every day of the window has an entry, a zero is a count and not a gap

        Verdict         Daily counts by verdict (neutral, caution and danger)
        Reason          Daily counts by the detections behind the verdicts
        ResultCategory  Daily counts by result category, the finer cut of the verdict

        The window is made of whole UTC days that have closed. It defaults to the last 30 days
        ending yesterday, may span at most 90 days and may reach back at most 179 days.
        The whole window is returned in one response, the statistics are not paginated

        Returns the raw API response

    .PARAMETER TeamId
        The id of the team to get statistics for

        Organization nodes are refused by the API. Read the estate team by team

        Accepts pipeline input by property name (team_id)

    .PARAMETER Since
        First UTC day of the window (inclusive)

        Only the date part is used. Defaults to 29 days before Until

    .PARAMETER Until
        Last UTC day of the window (inclusive)

        Only the date part is used. Defaults to yesterday (UTC), today or later is refused

    .PARAMETER ByReason
        Get the daily counts by reason instead of by verdict

    .PARAMETER Reason
        Narrow the rows to this reason by its message code

        Multiple codes can be defined. An unknown code is rejected by the API

    .PARAMETER ByResultCategory
        Get the daily counts by result category instead of by verdict

    .EXAMPLE
        Get-InkyStatistic -TeamId 'leafcust'

        Gets the daily verdict counts of the last 30 days

    .EXAMPLE
        Get-InkyStatistic -TeamId 'leafcust' -Since (Get-Date).AddDays(-14) -Until (Get-Date).AddDays(-1)

        Gets the daily verdict counts of the last 14 closed days

    .EXAMPLE
        Get-InkyStatistic -TeamId 'leafcust' -ByReason -Reason 'reason_one'

        Gets the daily counts of a single detection

    .EXAMPLE
        Get-InkyStatistic -TeamId 'leafcust' -ByResultCategory

        Gets the daily counts by result category

    .NOTES
        Beta endpoints which may change or be removed without notice

        The endpoints reject any query parameter they do not declare with a 400 VALIDATION_ERROR

        Endpoints:
            GET /beta/teams/{team_id}/statistics
            GET /beta/teams/{team_id}/statistics/reasons
            GET /beta/teams/{team_id}/statistics/result_categories

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Statistics/Get-InkyStatistic.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Verdict')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Verdict' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Reason' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'ResultCategory' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Verdict' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'Reason' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'ResultCategory' )]
        [datetime]$Since,

        [Parameter( Mandatory = $false, ParameterSetName = 'Verdict' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'Reason' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'ResultCategory' )]
        [datetime]$Until,

        [Parameter( Mandatory = $true, ParameterSetName = 'Reason' )]
        [switch]$ByReason,

        [Parameter( Mandatory = $false, ParameterSetName = 'Reason' )]
        [ValidateNotNullOrEmpty()]
        [string[]]$Reason,

        [Parameter( Mandatory = $true, ParameterSetName = 'ResultCategory' )]
        [switch]$ByResultCategory
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        $TeamPath = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/statistics"

        switch ($PSCmdlet.ParameterSetName) {
            'Verdict'           { $ResourceUri = $TeamPath }
            'Reason'            { $ResourceUri = "$TeamPath/reasons" }
            'ResultCategory'    { $ResourceUri = "$TeamPath/result_categories" }
        }

        #Region     [ Parameter Translation ]

        if ($PSBoundParameters.ContainsKey('Since')) { $UriParameters['since'] = $Since.ToString('yyyy-MM-dd') }
        if ($PSBoundParameters.ContainsKey('Until')) { $UriParameters['until'] = $Until.ToString('yyyy-MM-dd') }

        if ($PSCmdlet.ParameterSetName -eq 'Reason' -and $Reason) { $UriParameters['reason'] = @($Reason) }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters

    }

    end {}

}
#EndRegion '.\Public\Statistics\Get-InkyStatistic.ps1' 156
#Region '.\Public\Status\Get-InkyStatus.ps1' -1

function Get-InkyStatus {
<#
    .SYNOPSIS
        Gets the Inky API health status

    .DESCRIPTION
        The Get-InkyStatus cmdlet performs the Inky API health check

        This endpoint is a static health check which does not require
        authentication and reaches no dependencies

    .EXAMPLE
        Get-InkyStatus

        Returns the health status of the Inky API

    .EXAMPLE
        Get-InkyStatus | Select-Object -ExpandProperty status

        Returns only the status value (ok when the API is healthy)

    .NOTES
        Endpoints:
            GET /v1/status

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Status/Get-InkyStatus.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param ()

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/v1/status'

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -NoAuthentication

    }

    end {}

}
#EndRegion '.\Public\Status\Get-InkyStatus.ps1' 58
#Region '.\Public\Teams\Get-InkyTeam.ps1' -1

function Get-InkyTeam {
<#
    .SYNOPSIS
        Gets Inky teams

    .DESCRIPTION
        The Get-InkyTeam cmdlet gets the teams (customers & organization nodes) which
        are visible to the API key, or the details of a specific team

        Returns the raw API response. The teams are found in the teams property
        when listing and the team details are returned directly when a TeamId is defined

    .PARAMETER TeamId
        The id of the team to get

        Accepts pipeline input by property name (team_id)

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N items

        Allowed Value: 1-999

        Default value: 50

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyTeam

        Gets the first 50 teams visible to the API key

    .EXAMPLE
        Get-InkyTeam -AllResults

        Gets every team visible to the API key

    .EXAMPLE
        Get-InkyTeam -TeamId 'leafcust'

        Gets the details of a specific team

    .NOTES
        Endpoints:
            GET /v1/teams
            GET /v1/teams/{team_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Teams/Get-InkyTeam.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    [Alias('Get-InkyTeams')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Id' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [ValidateRange(1, 999)]
        [int]$Limit,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'Index' { $ResourceUri = '/v1/teams' }
            'Id'    { $ResourceUri = "/v1/teams/$([System.Uri]::EscapeDataString($TeamId))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -eq 'Index') {
            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 999 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'teams'

    }

    end {}

}
#EndRegion '.\Public\Teams\Get-InkyTeam.ps1' 121
#Region '.\Public\Usage\Get-InkyUsage.ps1' -1

function Get-InkyUsage {
<#
    .SYNOPSIS
        Gets the current billable mailbox usage

    .DESCRIPTION
        The Get-InkyUsage cmdlet gets the most recent billable mailbox usage
        snapshot, broken down by team

        Returns the raw API response. The per team usage is found in the teams
        property and the aggregate in the summary property

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N items

        Allowed Value: 1-999

        Default value: 50

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyUsage

        Gets the first 50 teams of the current usage snapshot

    .EXAMPLE
        Get-InkyUsage -AllResults

        Gets the usage of every team in scope

    .NOTES
        Endpoints:
            GET /v1/usage

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Usage/Get-InkyUsage.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $false )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false )]
        [ValidateRange(1, 999)]
        [int]$Limit,

        [Parameter( Mandatory = $false )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/v1/usage'

        $UriParameters = @{}

        #Region     [ Parameter Translation ]

        if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
        if ($Limit)     { $UriParameters['limit']   = $Limit }
        elseif ($AllResults) { $UriParameters['limit'] = 999 }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'teams'

    }

    end {}

}
#EndRegion '.\Public\Usage\Get-InkyUsage.ps1' 99
#Region '.\Public\Usage\Get-InkyUsageHistory.ps1' -1

function Get-InkyUsageHistory {
<#
    .SYNOPSIS
        Gets the billable mailbox usage history

    .DESCRIPTION
        The Get-InkyUsageHistory cmdlet gets the per team daily mailbox counts over a
        window plus an aggregate daily series across all teams in scope

        The window is defined either by the most recent N snapshots (Days) or by an
        explicit inclusive date range (StartDate & EndDate). The two modes are
        mutually exclusive

        Pagination is over the teams property. The daily_totals property is always
        returned in full

    .PARAMETER Days
        Return the N most recent snapshot days

        Allowed Value: 1-90

        Default value: 30

    .PARAMETER StartDate
        The first day of an explicit inclusive date range

        The range can be a maximum of 365 days

    .PARAMETER EndDate
        The last day of an explicit inclusive date range

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N teams

        Allowed Value: 1-999

        Default value: 50

    .PARAMETER AllResults
        Returns all teams from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyUsageHistory

        Gets the usage of the 30 most recent snapshot days

    .EXAMPLE
        Get-InkyUsageHistory -Days 7 -AllResults

        Gets the usage of the 7 most recent snapshot days for every team

    .EXAMPLE
        Get-InkyUsageHistory -StartDate '2026-01-01' -EndDate '2026-01-31'

        Gets the usage for January 2026

    .NOTES
        Endpoints:
            GET /v1/usage/history

    .LINK
        https://celerium.github.io/Celerium.Inky/site/Usage/Get-InkyUsageHistory.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Days')]
    Param (
        [Parameter( Mandatory = $false, ParameterSetName = 'Days' )]
        [ValidateRange(1, 90)]
        [int]$Days,

        [Parameter( Mandatory = $true, ParameterSetName = 'DateRange' )]
        [datetime]$StartDate,

        [Parameter( Mandatory = $true, ParameterSetName = 'DateRange' )]
        [datetime]$EndDate,

        [Parameter( Mandatory = $false, ParameterSetName = 'Days' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'DateRange' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Days' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'DateRange' )]
        [ValidateRange(1, 999)]
        [int]$Limit,

        [Parameter( Mandatory = $false, ParameterSetName = 'Days' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'DateRange' )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = '/v1/usage/history'

        $UriParameters = @{}

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -eq 'Days' -and $Days) { $UriParameters['days'] = $Days }

        if ($PSCmdlet.ParameterSetName -eq 'DateRange') {
            $UriParameters['start_date']    = $StartDate.ToString('yyyy-MM-dd')
            $UriParameters['end_date']      = $EndDate.ToString('yyyy-MM-dd')
        }

        if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
        if ($Limit)     { $UriParameters['limit']   = $Limit }
        elseif ($AllResults) { $UriParameters['limit'] = 999 }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'teams'

    }

    end {}

}
#EndRegion '.\Public\Usage\Get-InkyUsageHistory.ps1' 143
#Region '.\Public\VIPs\Get-InkyVip.ps1' -1

function Get-InkyVip {
<#
    .SYNOPSIS
        Gets Inky VIP (protected name) entries

    .DESCRIPTION
        The Get-InkyVip cmdlet gets the protected names (VIPs) across the estate,
        for a specific team, or a single VIP entry on a team

        Returns the raw API response. The VIPs are found in the vips property

    .PARAMETER TeamId
        The id of the team to get VIPs for

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the VIP entry to get

    .PARAMETER Email
        Filter VIPs by the email address expected to accompany the name

    .PARAMETER FirstName
        Filter VIPs by the protected first name

    .PARAMETER LastName
        Filter VIPs by the protected last name

    .PARAMETER Cursor
        Return items starting from the defined pagination cursor

        The cursor is returned in the pagination.next_cursor property of a response

    .PARAMETER Limit
        Return the first N items

        Allowed Value: 1-999

        Default value: 50

    .PARAMETER AllResults
        Returns all items from an endpoint by following the pagination cursor

        Unless defined, the maximum page size is used to reduce the number of API calls

    .EXAMPLE
        Get-InkyVip

        Gets the first 50 VIPs across the estate

    .EXAMPLE
        Get-InkyVip -LastName 'Doe' -AllResults

        Gets every VIP across the estate with the last name Doe

    .EXAMPLE
        Get-InkyVip -TeamId 'leafcust' -Email 'jane.doe@cust.com'

        Gets the VIPs of a team filtered to an email address

    .EXAMPLE
        Get-InkyVip -TeamId 'leafcust' -EntryId 'abc123'

        Gets a single VIP entry from a team

    .NOTES
        Beta endpoints which may change or be removed without notice

        Endpoints:
            GET /beta/vips
            GET /beta/teams/{team_id}/vips
            GET /beta/teams/{team_id}/vips/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/VIPs/Get-InkyVip.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Index')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamList' )]
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'TeamEntry' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'TeamEntry' )]
        [ValidateNotNullOrEmpty()]
        [string]$EntryId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Email,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$FirstName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$LastName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateNotNullOrEmpty()]
        [string]$Cursor,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [ValidateRange(1, 999)]
        [int]$Limit,

        [Parameter( Mandatory = $false, ParameterSetName = 'Index' )]
        [Parameter( Mandatory = $false, ParameterSetName = 'TeamList' )]
        [switch]$AllResults
    )

    begin {

        $FunctionName       = $MyInvocation.InvocationName
        $ParameterName      = $FunctionName + '_Parameters'      -replace '-','_'
        $QueryParameterName = $FunctionName + '_ParametersQuery' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $UriParameters = @{}

        switch ($PSCmdlet.ParameterSetName) {
            'Index'     { $ResourceUri = '/beta/vips' }
            'TeamList'  { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/vips" }
            'TeamEntry' { $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/vips/$([System.Uri]::EscapeDataString($EntryId))" }
        }

        #Region     [ Parameter Translation ]

        if ($PSCmdlet.ParameterSetName -ne 'TeamEntry') {
            if ($Email)     { $UriParameters['email']       = $Email }
            if ($FirstName) { $UriParameters['first_name']  = $FirstName }
            if ($LastName)  { $UriParameters['last_name']   = $LastName }

            if ($Cursor)    { $UriParameters['cursor']  = $Cursor }
            if ($Limit)     { $UriParameters['limit']   = $Limit }
            elseif ($AllResults) { $UriParameters['limit'] = 999 }
        }

        #EndRegion  [ Parameter Translation ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $QueryParameterName -Value $UriParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        return Invoke-InkyRequest -Method GET -ResourceURI $ResourceUri -UriFilter $UriParameters -AllResults:$AllResults -DataProperty 'vips'

    }

    end {}

}
#EndRegion '.\Public\VIPs\Get-InkyVip.ps1' 167
#Region '.\Public\VIPs\New-InkyVip.ps1' -1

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
#EndRegion '.\Public\VIPs\New-InkyVip.ps1' 183
#Region '.\Public\VIPs\Remove-InkyVip.ps1' -1

function Remove-InkyVip {
<#
    .SYNOPSIS
        Removes an Inky VIP (protected name) entry from a team

    .DESCRIPTION
        The Remove-InkyVip cmdlet removes a single VIP entry from a team

        The API returns no content when the entry is removed successfully

    .PARAMETER TeamId
        The id of the team to remove the VIP from

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the VIP entry to remove

    .EXAMPLE
        Remove-InkyVip -TeamId 'leafcust' -EntryId 'abc123'

        Removes the VIP entry from the team

    .EXAMPLE
        Remove-InkyVip -TeamId 'leafcust' -EntryId 'abc123' -WhatIf

        Shows what would happen without removing the VIP entry

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            DELETE /beta/teams/{team_id}/vips/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/VIPs/Remove-InkyVip.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Delete', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Delete' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Delete' )]
        [ValidateNotNullOrEmpty()]
        [string]$EntryId
    )

    begin {

        $FunctionName   = $MyInvocation.InvocationName
        $ParameterName  = $FunctionName + '_Parameters' -replace '-','_'

    }

    process {

        Write-Verbose "[ $FunctionName ] - Running the [ $($PSCmdlet.ParameterSetName) ] parameterSet"

        $ResourceUri = "/beta/teams/$([System.Uri]::EscapeDataString($TeamId))/vips/$([System.Uri]::EscapeDataString($EntryId))"

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("DELETE $ResourceUri")) {
            return Invoke-InkyRequest -Method DELETE -ResourceURI $ResourceUri
        }

    }

    end {}

}
#EndRegion '.\Public\VIPs\Remove-InkyVip.ps1' 78
#Region '.\Public\VIPs\Set-InkyVip.ps1' -1

function Set-InkyVip {
<#
    .SYNOPSIS
        Changes an Inky VIP (protected name) entry on a team

    .DESCRIPTION
        The Set-InkyVip cmdlet changes an existing VIP entry on a team (PATCH)

        Only the properties supplied are sent and at least one of FirstName,
        LastName or Email is required

        Use New-InkyVip to add VIPs to a team

    .PARAMETER TeamId
        The id of the team the VIP is on

        Accepts pipeline input by property name (team_id)

    .PARAMETER EntryId
        The id of the VIP entry to change

    .PARAMETER FirstName
        The protected first name

    .PARAMETER LastName
        The protected last name

    .PARAMETER Email
        The email address expected to accompany the name

    .EXAMPLE
        Set-InkyVip -TeamId 'leafcust' -EntryId 'abc123' -Email 'jane.d@cust.com'

        Changes only the email address of an existing VIP entry

    .EXAMPLE
        Set-InkyVip -TeamId 'leafcust' -EntryId 'abc123' -FirstName 'Janet' -LastName 'Doe' -WhatIf

        Shows what would happen without changing the VIP entry

    .NOTES
        Beta endpoint which may change or be removed without notice

        Endpoints:
            PATCH /beta/teams/{team_id}/vips/{entry_id}

    .LINK
        https://celerium.github.io/Celerium.Inky/site/VIPs/Set-InkyVip.html

    .LINK
        https://docs.inkyphishfence.com/api
#>

    [CmdletBinding(DefaultParameterSetName = 'Modify', SupportsShouldProcess, ConfirmImpact = 'High')]
    Param (
        [Parameter( Mandatory = $true, ValueFromPipelineByPropertyName = $true, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [Alias('team_id')]
        [string]$TeamId,

        [Parameter( Mandatory = $true, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$EntryId,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$FirstName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$LastName,

        [Parameter( Mandatory = $false, ParameterSetName = 'Modify' )]
        [ValidateNotNullOrEmpty()]
        [string]$Email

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

        $Data = @{}
        foreach ($Parameter in $BodyMap.Keys) {
            if ($PSBoundParameters.ContainsKey($Parameter)) { $Data[$BodyMap[$Parameter]] = $PSBoundParameters[$Parameter] }
        }

        if ($Data.Count -eq 0) {
            throw "[ $FunctionName ] - At least one of FirstName, LastName or Email must be supplied when changing a VIP"
        }

        $Method      = 'PATCH'
        $ResourceUri = "$TeamPath/$([System.Uri]::EscapeDataString($EntryId))"

        #EndRegion  [ Data Construction ]

        Set-Variable -Name $ParameterName -Value $PSBoundParameters -Scope Global -Force -Confirm:$false -WhatIf:$false
        Set-Variable -Name $ParameterData -Value $Data -Scope Global -Force -Confirm:$false -WhatIf:$false

        if ($PSCmdlet.ShouldProcess("$Method $ResourceUri")) {
            return Invoke-InkyRequest -Method $Method -ResourceURI $ResourceUri -Data $Data
        }

    }

    end {}

}
#EndRegion '.\Public\VIPs\Set-InkyVip.ps1' 127

