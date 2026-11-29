---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Reference
HelpUri: https://celerium.github.io/Celerium.Inky/site/Reference/Get-InkyResultType.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyResultType
---

# Get-InkyResultType

## SYNOPSIS

Gets the Inky verdict types

## SYNTAX

### Index (Default)

```
Get-InkyResultType
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyResultType cmdlet gets every result_type the allow-list and block-list
can return, with the name the Inky console shows for it, what it means, which criterion
fields an allow-list verdict takes and where a rule carrying it can be authored

The code is the identifier, the label is not.
Two codes can resolve to the same label,
so key on code.
Labels and descriptions are EN-US

The response is not paginated and the endpoint takes no parameters.
The vocabulary is
small and static, so the result is safe to cache

Returns the raw API response

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyResultType
```

Gets every verdict type

### EXAMPLE 2

```powershell
$ResultTypes = Get-InkyResultType
```

Stores the vocabulary so it can be reused without calling the API again

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Beta endpoint which may change or be removed without notice

Endpoints:
    GET /beta/result_types


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Reference/Get-InkyResultType.html)
- [](https://docs.inkyphishfence.com/api)
