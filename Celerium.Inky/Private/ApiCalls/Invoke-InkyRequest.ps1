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
