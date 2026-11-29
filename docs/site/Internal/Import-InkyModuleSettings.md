---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Import-InkyModuleSettings.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Import-InkyModuleSettings
---

# Import-InkyModuleSettings

## SYNOPSIS

Imports the Inky BaseURI, API, & JSON configuration information to the current session

## SYNTAX

### Set (Default)

```
Import-InkyModuleSettings [[-InkyConfigPath] <string>] [[-InkyConfigFile] <string>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Import-InkyModuleSettings cmdlet imports the Inky BaseURI, API, & JSON configuration
information stored in the Inky configuration file to the users current session

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.Inky

If no configuration file exists baseline settings are loaded (US data center,
user agent, & JSON depth)

The INKY_BASE_URI, INKY_API_KEY, & INKY_PLATFORM_SECRET environment variables
are also supported and take precedence over the values stored in the configuration file

## EXAMPLES

### EXAMPLE 1

```powershell
Import-InkyModuleSettings
```

Validates that the configuration file created with the Export-InkyModuleSettings cmdlet exists
then imports the stored data into the current users session

The default location of the Inky configuration file is:
    $env:USERPROFILE\Celerium.Inky\config.psd1

### EXAMPLE 2

```powershell
Import-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -InkyConfigFile MyConfig.psd1
```

Validates that the configuration file created with the Export-InkyModuleSettings cmdlet exists
then imports the stored data into the current users session

The location of the Inky configuration file in this example is:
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

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Import-InkyModuleSettings.html)
