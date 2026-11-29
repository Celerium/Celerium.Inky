---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: BlockList
HelpUri: https://celerium.github.io/Celerium.Inky/site/BlockList/Remove-InkyBlockList.html
Locale: en-US
Module Name: Celerium.Inky
parent: DELETE
PlatyPS schema version: 2024-05-01
title: Remove-InkyBlockList
---

# Remove-InkyBlockList

## SYNOPSIS

Removes an Inky block-list entry from a team

## SYNTAX

### Delete (Default)

```
Remove-InkyBlockList -TeamId <string> -EntryId <string> [-WhatIf] [-Confirm]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Remove-InkyBlockList cmdlet removes a single block-list rule from a team

The API returns no content when the entry is removed successfully

## EXAMPLES

### EXAMPLE 1

```powershell
Remove-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123'
```

Removes the block-list entry from the team

### EXAMPLE 2

```powershell
Remove-InkyBlockList -TeamId 'leafcust' -EntryId 'abc123' -WhatIf
```

Shows what would happen without removing the block-list entry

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

### -EntryId

The id of the block-list entry to remove

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Delete
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -TeamId

The id of the team to remove the block-list entry from

Accepts pipeline input by property name (team_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- team_id
ParameterSets:
- Name: Delete
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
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

### System.String

{{ Fill in the Description }}

## OUTPUTS

## NOTES

Beta endpoint which may change or be removed without notice

Endpoints:
    DELETE /beta/teams/{team_id}/block_list/{entry_id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/BlockList/Remove-InkyBlockList.html)
- [](https://docs.inkyphishfence.com/api)
