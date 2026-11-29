---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Test-InkyAPIKey.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Test-InkyAPIKey
---

# Test-InkyAPIKey

## SYNOPSIS

Test the Inky API key

## SYNTAX

### Test (Default)

```
Test-InkyAPIKey [[-BaseUri] <string>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Test-InkyAPIKey cmdlet tests the base URI & API key that are defined
in the Add-InkyBaseURI & Add-InkyAPIKey cmdlets

Helpful when needing to validate general functionality or when using
deployment tools

The Inky /v1/me endpoint is called in this test as it requires a valid
API key (and a valid signature for partner integration keys)

## EXAMPLES

### EXAMPLE 1

```powershell
Test-InkyAPIKey
```

Tests the base URI & API key that are defined in the
Add-InkyBaseURI & Add-InkyAPIKey cmdlets

### EXAMPLE 2

```powershell
Test-InkyAPIKey -BaseUri https://api.eu.inkyphishfence.com
```

Tests the defined base URI & API key that was defined in
the Add-InkyAPIKey cmdlet

The full base uri test path in this example is:
    https://api.eu.inkyphishfence.com/v1/me

## PARAMETERS

### -BaseUri

Define the base URI for the Inky API connection
using Inky's URI or a custom URI

By default the value used is the one defined by the
Add-InkyBaseURI function

```yaml
Type: System.String
DefaultValue: $(if ($InkyModuleBaseUri) { $InkyModuleBaseUri } else { 'https://api.inkyphishfence.com' })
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

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Test-InkyAPIKey.html)
