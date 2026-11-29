---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyAPIKey.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyAPIKey
---

# Get-InkyAPIKey

## SYNOPSIS

Gets the Inky API key

## SYNTAX

### Index (Default)

```
Get-InkyAPIKey [-AsPlainText]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyAPIKey cmdlet gets the Inky API key from
the global variable and returns it as an object

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyAPIKey
```

Gets the API key & platform secret and returns them as an object.
Both
values are returned as secure strings

### EXAMPLE 2

```powershell
Get-InkyAPIKey -AsPlainText
```

Gets the API key & platform secret and returns them as an object.
Both
values are returned as plain text

## PARAMETERS

### -AsPlainText

Decrypt and return the API key & platform secret in plain text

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

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyAPIKey.html)
