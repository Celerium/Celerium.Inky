---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/Remove-InkyModuleSettings.html
Locale: en-US
Module Name: Celerium.Inky
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-InkyModuleSettings
---

# Remove-InkyModuleSettings

## SYNOPSIS

Removes the stored Inky configuration folder

## SYNTAX

### Destroy (Default)

```
Remove-InkyModuleSettings [[-InkyConfigPath] <string>] [-AndVariables] [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-InkyModuleSettings cmdlet removes the Inky folder and its files
This cmdlet also has the option to remove sensitive Inky variables as well

By default configuration files are stored in the following location and will be removed:
    $env:USERPROFILE\Celerium.Inky

This cmdlet only removes the defined configuration folder.
Use -WhatIf to preview the change

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-InkyModuleSettings
```

Checks to see if the default configuration folder exists and removes it if it does

The default location of the Inky configuration folder is:
    $env:USERPROFILE\Celerium.Inky

### EXAMPLE 2

```powershell
Remove-InkyModuleSettings -InkyConfigPath C:\Celerium.Inky -AndVariables
```

Checks to see if the defined configuration folder exists and removes it if it does
If sensitive Inky variables exist then they are removed as well

The location of the Inky configuration folder in this example is:
    C:\Celerium.Inky

## PARAMETERS

### -AndVariables

Define if sensitive Inky variables should be removed as well

By default the variables are not removed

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

### -InkyConfigPath

Define the location of the Inky configuration folder

By default the configuration folder is located at:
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

- [](https://celerium.github.io/Celerium.Inky/site/Internal/Remove-InkyModuleSettings.html)
