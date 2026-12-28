# SCCM log file reference

Standard client logs are under %WinDir%\CCM\Logs. Site logs are under the Configuration Manager installation's Logs folder (default C:\Program Files\Microsoft Configuration Manager\Logs). A remote role can log in its own install directory. Use the actual configured location.

| Log | Host/context | First diagnostic question |
|---|---|---|
| AppDiscovery.log | Client | Which detection rule evaluated true or false? |
| AppEnforce.log | Client | Which command, context and exit code were used? |
| AppIntentEval.log | Client | Which revision, intent, dependencies and requirements applied? |
| CAS.log | Client | Was the correct content located and cached? |
| ContentTransferManager.log | Client | Which content transfer job was scheduled? |
| DataTransferService.log | Client | Did the BITS/content transfer complete? |
| LocationServices.log | Client | Which MP, DP or SUP locations were returned? |
| PolicyAgent.log | Client | Did policy retrieval and evaluation occur? |
| wsyncmgr.log | Site | Did metadata synchronization finish? |
| WCM.log | Site | Was the SUP/WSUS configuration applied? |
| WSUSCtrl.log | SUP/site context | Is WSUS healthy and reachable? |
| ruleengine.log | Site | Which ADR, criteria and result were processed? |
| PatchDownloader.log | Console operator TEMP for manual download, site server for ADR | Which file, URL or verification failed? |
| WUAHandler.log | Client | How did the Windows Update Agent scan complete? |
| ScanAgent.log | Client | Which update scan was requested and through which source? |
| UpdatesDeployment.log | Client | Which update assignment and deadline applied? |
| UpdatesHandler.log | Client | Which update download or installation failed? |
| UpdatesStore.log | Client | What compliance state is known locally? |
| RebootCoordinator.log | Client | Did restart policy schedule or defer a reboot? |
| SMSPXE.log | PXE-enabled DP | Did the device request PXE and match a policy? |
| smsts.log | Client/WinPE, see Chapter 23 | Which step ran last and with what result? |
| distmgr.log | Site | Was the content processed/distributed to the intended DP? |
| PkgXferMgr.log | Site, remote DP transfer | Was the remote DP content transfer successful? |
| ccmsetup.log | Client %WinDir%\ccmsetup\Logs | Did client installation and prerequisite checks finish? |
| NetSetup.log | Client %WinDir%\debug | Which domain join phase failed? |
| CcmEval.log | Client | Which health evaluation result needs remediation? |

[Microsoft log reference](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/log-files) · [Default log paths](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/about-log-files)

## OSD phase locations

Start with the last completed stage. Before WinPE, check DHCP/relay, response eligibility and SMSPXE.log. In WinPE check adapter, disk, task policy, and DP content before changing drivers or boot images. During setup check Apply Network Settings and NetSetup.log. For client setup use ccmsetup.log. For application failure after full OS, use AppEnforce.log and AppDiscovery.log. Save original logs and identify the failing instruction and exit code before retrying.

| Phase | Typical smsts.log folder or path |
|---|---|
| WinPE before disk format | X:\Windows\Temp\SMSTSLog\smsts.log |
| WinPE after format | X:\SMSTSLog\smsts.log, then copied under C:\_SMSTaskSequence\Logs\SMSTSLog |
| Full OS before client install | C:\_SMSTaskSequence\Logs\SMSTSLog\smsts.log |
| Full OS while client and sequence are running | C:\Windows\CCM\Logs\SMSTSLog\smsts.log |
| After completion | C:\Windows\CCM\Logs\smsts.log |

Paths are defaults with C: as the installed Windows volume. Read `_SMSTSLogPath` during the task sequence when available. SMSPXE.log is on the PXE-enabled DP. distmgr.log is on the site server and PkgXferMgr.log records transfers from the site to remote DPs when used. ccmsetup.log is normally under %WinDir%\ccmsetup\Logs. NetSetup.log is under %WinDir%\debug. [About log files](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/about-log-files)
