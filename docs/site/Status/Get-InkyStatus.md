---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Status
HelpUri: https://celerium.github.io/Celerium.Inky/site/Status/Get-InkyStatus.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyStatus
---

# Get-InkyStatus

## SYNOPSIS

Gets the Inky API health status

## SYNTAX

### Index (Default)

```
Get-InkyStatus
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyStatus cmdlet performs the Inky API health check

This endpoint is a static health check which does not require
authentication and reaches no dependencies

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyStatus
```

Returns the health status of the Inky API

### EXAMPLE 2

```powershell
Get-InkyStatus | Select-Object -ExpandProperty status
```

Returns only the status value (ok when the API is healthy)

## PARAMETERS

### CommonParameters

This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable,
-InformationAction, -InformationVariable, -OutBuffer, -OutVariable, -PipelineVariable,
-ProgressAction, -Verbose, -WarningAction, and -WarningVariable. For more information, see
[about_CommonParameters](https://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

## NOTES

Endpoints:
    GET /v1/status


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Status/Get-InkyStatus.html)
- [](https://docs.inkyphishfence.com/api)
