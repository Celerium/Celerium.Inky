---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyModuleSettings.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyModuleSettings
---

# Get-InkyModuleSettings

## SYNOPSIS

Gets the saved Inky configuration settings

## SYNTAX

### Index (Default)

```
Get-InkyModuleSettings [[-InkyConfigPath] <string>] [[-InkyConfigFile] <string>] [-OpenConfigFile]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyModuleSettings cmdlet gets the saved Inky configuration settings
from the local system

By default the configuration file is stored in the following location:
    $env:USERPROFILE\Celerium.Inky

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyModuleSettings
```

Gets the contents of the configuration file that was created with the
Export-InkyModuleSettings

The default location of the Inky configuration file is:
    $env:USERPROFILE\Celerium.Inky\config.psd1

### EXAMPLE 2

```powershell
Get-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -InkyConfigFile MyConfig.psd1 -OpenConfigFile
```

Opens the configuration file from the defined location in the default editor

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

### -OpenConfigFile

Opens the Inky configuration file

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

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Get-InkyModuleSettings.html)
