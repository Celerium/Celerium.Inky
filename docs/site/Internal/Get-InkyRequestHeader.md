---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyRequestHeader.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyRequestHeader
---

# Get-InkyRequestHeader

## SYNOPSIS

Builds the request headers used to authenticate an Inky API call

## SYNTAX

### Index (Default)

```
Get-InkyRequestHeader [-Method] <string> [-Uri] <string> [[-Body] <byte[]>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyRequestHeader cmdlet builds the headers used to authenticate
an Inky API call

The API key is sent in the X-API-Key header.
When a platform secret has been
defined with Add-InkyAPIKey, read (GET) requests are also signed with the
X-Inky-Timestamp & X-Inky-Signature headers as required by partner
integration keys.
Writes are never signed

This is an internal helper function used by Invoke-InkyRequest & Test-InkyAPIKey

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyRequestHeader -Method GET -Uri 'https://api.inkyphishfence.com/v1/me'
```

Returns a hashtable of headers to send with the request

## PARAMETERS

### -Body

The exact body bytes which will be sent with the request

```yaml
Type: System.Byte[]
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

### -Method

The HTTP method of the request

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 0
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Uri

The full request uri including any query string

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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

### System.Collections.Hashtable

{{ Fill in the Description }}

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyRequestHeader.html)
