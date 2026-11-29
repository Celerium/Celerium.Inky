---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Add-InkyAPIKey.html
Locale: en-US
Module Name: Celerium.Inky
parent: POST
PlatyPS schema version: 2024-05-01
title: Add-InkyAPIKey
---

# Add-InkyAPIKey

## SYNOPSIS

Sets your API key used to authenticate all API calls

## SYNTAX

### Prompt (Default)

```
Add-InkyAPIKey [-PlatformSecret <securestring>]
```

### AsPlainText

```
Add-InkyAPIKey -ApiKey <string> [-PlatformSecret <securestring>]
```

### SecureString

```
Add-InkyAPIKey -ApiKeySecureString <securestring> [-PlatformSecret <securestring>]
```

## ALIASES

This cmdlet has the following aliases,
  - Set-InkyAPIKey

## DESCRIPTION

The Add-InkyAPIKey cmdlet sets your API key which is used to
authenticate all API calls made to Inky.
The key is sent in the
X-API-Key header and is stored in the current session as a SecureString

Inky API keys are issued from the Inky admin console

Partner integration keys (roles suffixed with _integration) must also
sign every read request.
Supply the shared platform secret with the
PlatformSecret parameter and requests will be signed automatically

## EXAMPLES

### EXAMPLE 1

```powershell
Add-InkyAPIKey
```

Prompts to enter in the API key which will be stored as a SecureString

### EXAMPLE 2

```powershell
Add-InkyAPIKey -ApiKey '12345'
```

Converts the string to a SecureString and stores it in the global variable

### EXAMPLE 3

```powershell
'12345' | Add-InkyAPIKey
```

Converts the string to a SecureString and stores it in the global variable

### EXAMPLE 4

```powershell
Add-InkyAPIKey -ApiKeySecureString (Read-Host -AsSecureString) -PlatformSecret (Read-Host -AsSecureString)
```

Stores the API key & the platform secret used to sign requests made by partner integration keys

## PARAMETERS

### -ApiKey

Plain text API key

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: AsPlainText
  Position: Named
  IsRequired: true
  ValueFromPipeline: true
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ApiKeySecureString

Input a SecureString object containing the API key

```yaml
Type: System.Security.SecureString
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: SecureString
  Position: Named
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

Only required for partner integration keys

```yaml
Type: System.Security.SecureString
DefaultValue: ''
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Add-InkyAPIKey.html)
