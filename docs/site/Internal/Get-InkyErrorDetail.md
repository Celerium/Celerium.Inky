---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyErrorDetail.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyErrorDetail
---

# Get-InkyErrorDetail

## SYNOPSIS

Extracts the details of a failed Inky API call

## SYNTAX

### Index (Default)

```
Get-InkyErrorDetail [-ErrorRecord] <Object>
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyErrorDetail cmdlet extracts the HTTP status code, Inky error code,
error message, request id, & retry timing from an ErrorRecord created by a
failed web request

Works with the exceptions thrown by both Windows PowerShell 5.1
(System.Net.WebException) & PowerShell 7+ (HttpResponseException)

This is an internal helper function used by Invoke-InkyRequest

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyErrorDetail -ErrorRecord $_
```

Returns an object describing the failed API call

## PARAMETERS

### -ErrorRecord

The ErrorRecord ($_) caught from a failed Invoke-RestMethod call

```yaml
Type: System.Object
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

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

### System.Management.Automation.PSObject

{{ Fill in the Description }}

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyErrorDetail.html)
