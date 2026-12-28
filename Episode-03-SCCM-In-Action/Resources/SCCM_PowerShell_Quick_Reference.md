# SCCM PowerShell quick reference

Use the Configuration Manager console's **Connect via Windows PowerShell** option with the installed console and an account that has read access to the needed scopes. Verify the CMSite drive resolves to CM01 and switch to LAB. The following reads site objects. Set-Location changes only the current shell location. It does not change site configuration.

```powershell
Get-PSDrive -PSProvider CMSite
Set-Location LAB:
Get-CMDevice -Name 'PC01'
Get-CMDeviceCollection -Name 'LAB Windows 11 Clients'
Get-CMApplication -Name 'VLC Media Player'
Get-CMDeployment -CollectionName 'LAB Windows Update Pilot'
$vlc = Get-CMApplication -Name 'VLC Media Player'
Get-CMDistributionStatus -InputObject $vlc
Get-CMSoftwareUpdateGroup -Name 'LAB Monthly Windows 11 Updates'
Get-CMTaskSequence -Name 'LAB Windows 11 Enterprise'
```

Expect the named device, collection, app, deployment summaries, content status objects, update group and task sequence if present and within scope. Scope broad query output before exporting. A missing object can reflect RBAC rather than absence. Use Monitoring > Content Status to cross-check distribution. No bulk remediation, automation job or live site command was executed for this guide. [PowerShell module](https://learn.microsoft.com/en-us/powershell/sccm/overview) · [Get-CMDeployment](https://learn.microsoft.com/en-us/powershell/module/configurationmanager/get-cmdeployment?view=sccm-ps) · [Distribution status](https://learn.microsoft.com/en-us/powershell/module/configurationmanager/get-cmdistributionstatus?view=sccm-ps)
