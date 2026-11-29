---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyPlatformSignature.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyPlatformSignature
---

# Get-InkyPlatformSignature

## SYNOPSIS

Builds the Inky platform signature headers for a request

## SYNTAX

### Index (Default)

```
Get-InkyPlatformSignature [-Method] <string> [-Uri] <string> [[-Body] <byte[]>]
 [[-PlatformSecret] <securestring>] [[-Timestamp] <long>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyPlatformSignature cmdlet builds the X-Inky-Timestamp &
X-Inky-Signature headers which are required when an API key whose role
is suffixed with _integration (partner integration keys) reads data

The signature is a lowercase hex HMAC-SHA256 of the canonical string below
keyed with the shared platform secret.
Fields are joined by a single LF (0x0A)

    v1 <LF> timestamp <LF> METHOD <LF> url-decoded-path[?raw-query] <LF> sha256_hex(raw_body)

This is an internal helper function used by Get-InkyRequestHeader

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyPlatformSignature -Method GET -Uri 'https://api.inkyphishfence.com/v1/me'
```

Returns a hashtable containing the X-Inky-Timestamp & X-Inky-Signature headers

## PARAMETERS

### -Body

The exact body bytes which will be sent with the request

If not defined an empty body is used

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

### -PlatformSecret

The shared platform secret as a SecureString

By default the value defined by Add-InkyAPIKey is used

```yaml
Type: System.Security.SecureString
DefaultValue: $InkyModulePlatformSecret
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

### -Timestamp

Unix time in seconds to sign with

By default the current time is used

```yaml
Type: System.Int64
DefaultValue: '[System.DateTimeOffset]::UtcNow.ToUnixTimeSeconds()'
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

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyPlatformSignature.html)
