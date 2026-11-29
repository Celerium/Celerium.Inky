---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Invoke-InkyRequest.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Invoke-InkyRequest
---

# Invoke-InkyRequest

## SYNOPSIS

Makes an API request to Inky

## SYNTAX

### Invoke (Default)

```
Invoke-InkyRequest [[-Method] <string>] [-ResourceURI] <string> [[-UriFilter] <hashtable>]
 [[-Data] <Object>] [[-DataProperty] <string[]>] [[-MaxRetry] <int>] [-AllResults]
 [-NoAuthentication]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Invoke-InkyRequest cmdlet invokes an API request to the Inky API

This is an internal function that is used by all public functions

Authentication is handled with the X-API-Key header & partner integration
keys are signed automatically when a platform secret has been defined

Rate limited (429) & unavailable (503) responses of GET requests are retried
automatically honoring the Retry-After & X-RateLimit-Reset headers.
Write requests
(POST, PATCH, DELETE) are never retried so that a change is never applied twice

## EXAMPLES

### EXAMPLE 1

```powershell
Invoke-InkyRequest -Method GET -ResourceURI '/v1/teams' -UriFilter $UriFilter
```

Invoke a rest method against the defined resource using the provided parameters

Example HashTable:
    $UriFilter = @{
        'limit'     = 50
    }

### EXAMPLE 2

```powershell
Invoke-InkyRequest -Method GET -ResourceURI '/v1/teams' -AllResults -DataProperty teams
```

Returns every team by following the pagination cursor

## PARAMETERS

### -AllResults

Returns all items from an endpoint by following the pagination cursor

The items from every page are merged into the response of the first page

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Data

Object containing supported Inky method schemas

Commonly used when creating or adjusting Inky data.
Objects are converted
to JSON, strings are assumed to already be JSON

```yaml
Type: System.Object
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 3
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -DataProperty

The name of the response properties which hold the paginated items

If not defined the array property of the first response is used

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 4
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -MaxRetry

The maximum number of attempts made when a GET request is rate limited

Write requests (POST, PATCH, DELETE) are only attempted once

Default value: 3

```yaml
Type: System.Int32
DefaultValue: 3
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 5
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Method

Defines the type of API method to use

Allowed values:
'GET', 'POST', 'PATCH', 'DELETE'

```yaml
Type: System.String
DefaultValue: GET
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -NoAuthentication

Do not send the API key with the request

Used by endpoints which do not require authentication such as /v1/status

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ResourceURI

Defines the resource uri (url) to use when creating the API call

The resource uri includes the API stability prefix such as /v1 or /beta

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -UriFilter

Hashtable of values to combine a functions parameters with
the ResourceUri parameter

This allows for the full uri query to occur

The full resource path is made with the following data
$InkyModuleBaseUri + $ResourceURI + ConvertTo-InkyQueryString

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 2
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Invoke-InkyRequest.html)
