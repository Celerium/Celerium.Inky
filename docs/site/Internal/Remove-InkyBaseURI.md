---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Remove-InkyBaseURI.html
Locale: en-US
Module Name: Celerium.Inky
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-InkyBaseURI
---

# Remove-InkyBaseURI

## SYNOPSIS

Removes the Inky base URI global variable

## SYNTAX

### Destroy (Default)

```
Remove-InkyBaseURI [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-InkyBaseURI cmdlet removes the Inky base URI from
the global variable

Once removed, requests default to the US data center

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-InkyBaseURI
```

Removes the Inky base URI value from the global variable

## PARAMETERS

### -Confirm

Prompts you for confirmation before running the cmdlet.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- cf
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

### -WhatIf

Runs the command in a mode that only reports what would happen without performing the actions.

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: ''
SupportsWildcards: false
Aliases:
- wi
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

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Remove-InkyBaseURI.html)
