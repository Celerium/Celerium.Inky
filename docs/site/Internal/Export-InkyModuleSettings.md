---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Export-InkyModuleSettings.html
Locale: en-US
Module Name: Celerium.Inky
parent: POST
PlatyPS schema version: 2024-05-01
title: Export-InkyModuleSettings
---

# Export-InkyModuleSettings

## SYNOPSIS

Exports the Inky BaseURI, API, & JSON configuration information to file

## SYNTAX

### Set (Default)

```
Export-InkyModuleSettings [[-InkyConfigPath] <string>] [[-InkyConfigFile] <string>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Export-InkyModuleSettings cmdlet exports the Inky BaseURI, API, & JSON configuration information to file

Making use of PowerShell's System.Security.SecureString type, exporting module settings encrypts your API key in a format
that can only be unencrypted with the your Windows account as this encryption is tied to your user principal
This means that you cannot copy your configuration file to another computer or user account and expect it to work

The contents of a SecureString are NOT encrypted on Linux & macOS.
It is recommended to use a more secure
& cross-platform storage method on those platforms

## EXAMPLES

### EXAMPLE 1

```powershell
Export-InkyModuleSettings
```

Validates that the BaseURI, API, and JSON depth are set then exports their values
to the current user's Inky configuration file located at:
    $env:USERPROFILE\Celerium.Inky\config.psd1

### EXAMPLE 2

```powershell
Export-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -InkyConfigFile MyConfig.psd1
```

Validates that the BaseURI, API, and JSON depth are set then exports their values
to the current user's Inky configuration file located at:
    C:\Celerium.Inky\MyConfig.psd1

## PARAMETERS

### -InkyConfigFile

Define the name of the Inky configuration file

By default the configuration file is named:
    config.psd1

```yaml
Type: System.String
DefaultValue: config.psd1
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: (All)
  Position: 1
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -InkyConfigPath

Define the location to store the Inky configuration file

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.Inky

```yaml
Type: System.String
DefaultValue: $(Join-Path -Path $home -ChildPath $(if ($IsWindows -or $PSEdition -eq 'Desktop') {"Celerium.Inky"}else{".Celerium.Inky"}) )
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

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Export-InkyModuleSettings.html)
