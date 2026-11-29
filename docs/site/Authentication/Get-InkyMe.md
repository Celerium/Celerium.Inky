---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Authentication
HelpUri: https://celerium.github.io/Celerium.Inky/site/Authentication/Get-InkyMe.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyMe
---

# Get-InkyMe

## SYNOPSIS

Gets information about the current API key

## SYNTAX

### Index (Default)

```
Get-InkyMe
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyMe cmdlet gets metadata about the authenticated API key including
its scope, permissions, lifecycle state, & expiration

Useful as an integration health check.
A successful response means the key works
and the status property reports if it will keep working

    active  = normal state
    rotated = the key was replaced in the admin console & stops being accepted
              at grace_expires_at

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyMe
```

Returns the metadata of the API key defined with Add-InkyAPIKey

### EXAMPLE 2

```powershell
(Get-InkyMe).status
```

Returns only the lifecycle status of the API key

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
    GET /v1/me


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Authentication/Get-InkyMe.html)
- [](https://docs.inkyphishfence.com/api)
