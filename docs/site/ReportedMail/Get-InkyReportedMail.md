---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: ReportedMail
HelpUri: https://celerium.github.io/Celerium.Inky/site/ReportedMail/Get-InkyReportedMail.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: Get-InkyReportedMail
---

# Get-InkyReportedMail

## SYNOPSIS

Gets Inky reported mail

## SYNTAX

### Index (Default)

```
Get-InkyReportedMail [-Search <string>] [-CreatedSince <datetime>] [-CreatedUntil <datetime>]
 [-UpdatedSince <datetime>] [-Rfc822MessageId <string>] [-Sender <string>] [-Severity <string>]
 [-Cursor <string>] [-Limit <int>] [-AllResults]
```

### TeamRecord

```
Get-InkyReportedMail -TeamId <string> -RecordId <string>
```

### TeamList

```
Get-InkyReportedMail -TeamId <string> [-Search <string>] [-CreatedSince <datetime>]
 [-CreatedUntil <datetime>] [-UpdatedSince <datetime>] [-Rfc822MessageId <string>]
 [-Sender <string>] [-Severity <string>] [-Cursor <string>] [-Limit <int>] [-AllResults]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The Get-InkyReportedMail cmdlet gets the inbox of mail users reported that
still needs a decision.
It can list reported mail across the estate, list
the reported mail of a single team, or get a single reported-mail record

By default the list returns the last 7 days of activity.
Using CreatedSince,
CreatedUntil, UpdatedSince or Rfc822MessageId replaces that window.
UpdatedSince
and Rfc822MessageId also return records which are already remediated

Returns the raw API response.
The records are found in the records property.
Every page of a list also returns poll_from, the value to use as UpdatedSince
the next time the collection is read to keep a copy current

## EXAMPLES

### EXAMPLE 1

```powershell
Get-InkyReportedMail
```

Gets the first 25 reported mail records of the last 7 days across the estate

### EXAMPLE 2

```powershell
Get-InkyReportedMail -Severity high -AllResults
```

Gets every high severity reported mail record across the estate

### EXAMPLE 3

```powershell
Get-InkyReportedMail -TeamId 'leafcust' -UpdatedSince (Get-Date).AddHours(-1)
```

Gets the reported mail of a team which changed in the last hour

### EXAMPLE 4

```powershell
Get-InkyReportedMail -TeamId 'leafcust' -RecordId '3f9a1c72-5b84-4e21-9c33-1d7e02a4b8f5'
```

Gets a single reported-mail record including its items and reports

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
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

### -CreatedSince

Only records created at or after this date and time (inclusive)

Replaces the default 7-day window

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

### -CreatedUntil

Only records created at or before this date and time (inclusive)

Replaces the default 7-day window

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

### -RecordId

The id (UUID) of the reported-mail record to get

Accepts pipeline input by property name (record_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- record_id
ParameterSets:
- Name: TeamRecord
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -Rfc822MessageId

Only records containing the message with this RFC822 Message-ID

Surrounding angle brackets are optional.
Already remediated records match too

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

### -Search

Case-insensitive substring match on the record title

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

Refine the Rfc822MessageId filter to the message from this sender

Requires Rfc822MessageId

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

### -Severity

Only records with this severity

Allowed Values:
    informational
    low
    medium
    high
    critical

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

The id of the team to get reported mail for

Accepts pipeline input by property name (team_id)

```yaml
Type: System.String
DefaultValue: ''
SupportsWildcards: false
Aliases:
- team_id
ParameterSets:
- Name: TeamRecord
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
- Name: TeamList
  Position: Named
  IsRequired: true
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: true
  ValueFromRemainingArguments: false
DontShow: false
AcceptedValues: []
HelpMessage: ''
```

### -UpdatedSince

Only records updated at or after this date and time (inclusive)

Use the poll_from value of the previous read to keep a copy current.
Records which left the inbox since then are returned too

```yaml
Type: System.DateTime
DefaultValue: ''
SupportsWildcards: false
Aliases: []
ParameterSets:
- Name: TeamList
  Position: Named
  IsRequired: false
  ValueFromPipeline: false
  ValueFromPipelineByPropertyName: false
  ValueFromRemainingArguments: false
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

Beta endpoints which may change or be removed without notice

Sending the same first page again within 60 seconds is refused with a 429 POLLED_TOO_SOON.
Poll with UpdatedSince instead

Endpoints:
    GET /beta/reported_mail
    GET /beta/teams/{team_id}/reported_mail
    GET /beta/teams/{team_id}/reported_mail/{record_id}


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/ReportedMail/Get-InkyReportedMail.html)
- [](https://docs.inkyphishfence.com/api)
