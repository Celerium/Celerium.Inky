# Automation & Samples

A place for Inky's user community to learn ways of automating their email security workflows

Inky API documentation:

- [Developer Documentation](https://docs.inkyphishfence.com/api)

## Examples

The examples in this folder are read-only, they never change data in Inky.

|Script|Description|
|------|-----------|
|[Invoke-ExampleInkyConnect.ps1](./Invoke-ExampleInkyConnect.ps1)|Configure the API key & data center, test the connection, & inspect the API key|
|[Invoke-ExampleInkyTeam.ps1](./Invoke-ExampleInkyTeam.ps1)|List teams & pipe teams into other functions|
|[Invoke-ExampleInkyUsage.ps1](./Invoke-ExampleInkyUsage.ps1)|Billable usage & usage history|
|[Invoke-ExampleInkyPolicy.ps1](./Invoke-ExampleInkyPolicy.ps1)|Review console admins, VIPs, allow list, & block list entries|
|[Invoke-ExampleInkyMessage.ps1](./Invoke-ExampleInkyMessage.ps1)|Search the messages INKY analyzed|
|[Invoke-ExampleInkyStatistic.ps1](./Invoke-ExampleInkyStatistic.ps1)|Daily statistics by verdict, reason, & result category|

## Legacy examples (write data)

The examples in the [Legacy](./Legacy) folder call functions that **change data** in Inky (`New-`, `Set-`, `Remove-`).
Each script starts with a `LEGACY - WRITES DATA` banner. The change examples run with `-WhatIf`, only remove `-WhatIf`
against a test account. Every write function uses a High ConfirmImpact & asks for confirmation unless `-Confirm:$false` is used.

|Script|Description|
|------|-----------|
|[Legacy/Invoke-ExampleInkyAdmin.ps1](./Legacy/Invoke-ExampleInkyAdmin.ps1)|List, add, change, & remove console admins|
|[Legacy/Invoke-ExampleInkyVip.ps1](./Legacy/Invoke-ExampleInkyVip.ps1)|Manage a team's VIP list|
|[Legacy/Invoke-ExampleInkyAllowBlockList.ps1](./Legacy/Invoke-ExampleInkyAllowBlockList.ps1)|Manage allow & block list rules|
|[Legacy/Invoke-ExampleInkyReportedMail.ps1](./Legacy/Invoke-ExampleInkyReportedMail.ps1)|Work the reported mail inbox|
