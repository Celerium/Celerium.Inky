---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Add-InkyBaseURI.html
Locale: en-US
Module Name: Celerium.Inky
parent: POST
PlatyPS schema version: 2024-05-01
title: Add-InkyBaseURI
---

# Add-InkyBaseURI

## SYNOPSIS

Sets the base URI for the Inky API connection

## SYNTAX

### PreDefinedUri (Default)

```
Add-InkyBaseURI [-DataCenter <string>]
```

### CustomUri

```
Add-InkyBaseURI -BaseUri <string>
```

## ALIASES

This cmdlet has the following aliases,
  - Set-InkyBaseURI

## DESCRIPTION

The Add-InkyBaseURI cmdlet sets the base URI which is used
to construct the full URI for all API calls

The API stability prefix (/v1 or /beta) is part of each endpoint
and is not part of the base URI

## EXAMPLES

### EXAMPLE 1

```powershell
Add-InkyBaseURI
```

The base URI will use https://api.inkyphishfence.com

### EXAMPLE 2

```powershell
Add-InkyBaseURI -DataCenter EU
```

The base URI will use https://api.eu.inkyphishfence.com

### EXAMPLE 3

```powershell
Add-InkyBaseURI -BaseUri 'https://gateway.celerium.org'
```

The base URI will use https://gateway.celerium.org

### EXAMPLE 4

```powershell
'https://gateway.celerium.org' | Add-InkyBaseURI
```

The base URI will use https://gateway.celerium.org

## PARAMETERS

### -BaseUri

Sets the base URI for the Inky API connection.
Helpful
if using a custom API gateway

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: CustomUri
  Position: Named
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -DataCenter

Defines the data center (region) to use which in turn defines which
base API URL is used

Allowed values:
'US', 'EU'

    'US'    = 'https://api.inkyphishfence.com'
    'EU'    = 'https://api.eu.inkyphishfence.com'

Default value: US

```yaml
Type: System.String
DefaultValue: US
SupportsWildcards: false
Aliases:
- Region
ParameterSets:
- Name: PreDefinedUri
  Position: Named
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Add-InkyBaseURI.html)
