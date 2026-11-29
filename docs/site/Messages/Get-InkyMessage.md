---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Messages
HelpUri: https://celerium.github.io/Celerium.Inky/site/Messages/Get-InkyMessage.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyMessage
---

# Get-InkyMessage

## SYNOPSIS

Searches the messages Inky processed for a team

## SYNTAX

### Index (Default)

```
Get-InkyMessage -TeamId <string> [-Since <datetime>] [-Until <datetime>] [-Recipient <string>]
 [-Sender <string>] [-FromDomain <string>] [-Rfc822MessageId <string>] [-ThreatLevel <string>]
 [-Reason <string[]>] [-DeliveryTarget <string>] [-ResultCategory <string>] [-Reported <bool>]
 [-Detail] [-Cursor <string>] [-Limit <int>] [-AllResults]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyMessage cmdlet searches the analysis record Inky keeps for every inbound
message it processed for a team, newest first.
It is the programmatic form of the
console Observations view

Every row is a message copy, one message delivered to three mailboxes is three rows.
Filters are exact terms which are ANDed together.
There is no free-text or subject search

Returns the raw API response.
The messages are found in the messages property

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyMessage -TeamId 'leafcust'
```

Gets the first 25 messages of the last seven days for the team

### EXAMPLE 2

```powershell
Get-InkyMessage -TeamId 'leafcust' -Recipient 'jane@cust.com' -ThreatLevel danger -AllResults
```

Gets every dangerous message delivered to a mailbox in the last seven days

### EXAMPLE 3

```powershell
Get-InkyMessage -TeamId 'leafcust' -Since (Get-Date).AddDays(-30) -Reason 'reason_one','reason_two' -Reported $true -Detail
```

Gets the full records of reported messages carrying either detection over 30 days

## PARAMETERS

### -AllResults

Returns all items from an endpoint by following the pagination cursor

Unless defined, the maximum page size is used to reduce the number of API calls

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Cursor

Return items starting from the defined pagination cursor

The cursor is returned in the pagination.next_cursor property of a response

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -DeliveryTarget

Only messages delivered to this location

Allowed Values:
    inbox
    junk
    user_quarantine
    admin_quarantine

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Detail

Return the full record of every message instead of the summary row

Includes links, attachments, address headers and transport details

```yaml
Type: System.Management.Automation.SwitchParameter
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -FromDomain

Only messages whose From domain is exactly this (case-insensitive)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Limit

Return the first N items

Allowed Value: 1-100

Default value: 25

```yaml
Type: System.Int32
DefaultValue: 0
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Reason

Only messages carrying this detection by its message code

Multiple codes can be defined and match any of them.
An unknown code is rejected by the API

```yaml
Type: System.String[]
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Recipient

Only messages addressed to this protected mailbox (exact, case-insensitive)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Reported

Filter on whether a user reported the message

$true returns only messages at least one user reported, $false returns only messages
nobody reported.
Omit the parameter to not filter

```yaml
Type: System.Boolean
DefaultValue: False
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ResultCategory

Only messages with this result category

Allowed Values:
    neutral
    caution-non-spam
    caution-spam
    caution-hi-spam
    danger
    danger-hi

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Rfc822MessageId

Only copies of the message with this RFC822 Message-ID header

Angle brackets are optional

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Sender

Only messages whose From address is exactly this (case-insensitive)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Since

Start of the search window

Defaults to seven days before Until.
The window may not exceed 90 days

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -TeamId

The id of the team to search the messages of

An organization node can be used to search every team beneath it

Accepts pipeline input by property name (team_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- team_id
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -ThreatLevel

Only messages with this overall Inky verdict

Allowed Values:
    danger
    caution
    neutral

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Until

End of the search window

Defaults to now

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: Index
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

The endpoint rejects any query parameter it does not declare with a 400 VALIDATION_ERROR

Passing the team_id of an organization node searches every team beneath it, each row
carries the team_id which received the message.
A node with more than 1000 teams
beneath it is refused

Endpoints:
    GET /beta/teams/{team_id}/messages


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Messages/Get-InkyMessage.html)
- [](https://docs.inkyphishfence.com/api)
