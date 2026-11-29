---
document type: cmdlet
external help file: Celerium.Inky-Help.xml
grand_parent: Internal
HelpUri: https://celerium.github.io/Celerium.Inky/site/Internal/ConvertTo-InkyQueryString.html
Locale: en-US
Module Name: Celerium.Inky
parent: GET
PlatyPS schema version: 2024-05-01
title: ConvertTo-InkyQueryString
---

# ConvertTo-InkyQueryString

## SYNOPSIS

Converts uri filter parameters

## SYNTAX

### Convert (Default)

```
ConvertTo-InkyQueryString [[-UriFilter] <hashtable>]
```

## ALIASES

This cmdlet has the following aliases,
  - None

## DESCRIPTION

The ConvertTo-InkyQueryString cmdlet converts & formats uri query parameters
from a function which are later used to make the full resource uri for
an API call

This is an internal helper function that ties in directly with the
Invoke-InkyRequest & any public functions that define parameters

Conversion rules:
    - Null or empty values are skipped
    - Arrays are sent as repeated parameters (reason=a&reason=b)
    - Booleans & switches are sent as lowercase true\false
    - DateTime values are sent as UTC ISO-8601 (yyyy-MM-ddTHH:mm:ssZ)
    - Keys are sorted alphabetically so the output is deterministic

## EXAMPLES

### EXAMPLE 1

```powershell
ConvertTo-InkyQueryString -UriFilter $UriParameters
```

Example HashTable:
    $UriParameters = @{
        'limit'     = 50
        'reason'    = 'spam_content','phishing_content'
    }

Returns:
    ?limit=50&reason=spam_content&reason=phishing_content

## PARAMETERS

### -UriFilter

Hashtable of values to combine a functions parameters with
the ResourceUri parameter

This allows for the full uri query to occur

```yaml
Type: System.Collections.Hashtable
DefaultValue: ''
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

### System.String

{{ Fill in the Description }}

## NOTES

N/A


## RELATED LINKS

- [](https://celerium.github.io/Celerium.Inky/site/Internal/ConvertTo-InkyQueryString.html)
