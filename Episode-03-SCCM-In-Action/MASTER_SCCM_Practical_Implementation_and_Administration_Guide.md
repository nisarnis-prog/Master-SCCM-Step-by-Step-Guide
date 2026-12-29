# MASTER SCCM

**Practical Implementation & Administration Guide**

Episode 03 — SCCM IN ACTION

Application Deployment | Windows Patch Management | Operating System Deployment | Monitoring & Troubleshooting

**Nisar Muhammad · IT ADMINISTRATOR TRICKS**

> Independent training material. Microsoft Configuration Manager current branch 2609 is the reference. Documentation verified 29 December 2026. The examples use fictional infrastructure and were reviewed against vendor documentation. They were not executed in a live lab.

## Contents

- [Part A — Getting started with practical SCCM](#part-a--getting-started-with-practical-sccm)
- [01. Introduction to EP03](#01-introduction-to-ep03)
- [02. Training lab readiness checklist](#02-training-lab-readiness-checklist)
- [03. Device collections](#03-device-collections)
- [Part B — Application deployment](#part-b--application-deployment)
- [04. Understand the application model](#04-understand-the-application-model)
- [05. Prepare application sources](#05-prepare-application-sources)
- [06. Create and deploy VLC Media Player](#06-create-and-deploy-vlc-media-player)
- [07. Required and Available deployments](#07-required-and-available-deployments)
- [08. Additional application exercises](#08-additional-application-exercises)
- [09. Application monitoring and troubleshooting](#09-application-monitoring-and-troubleshooting)
- [Part C — Windows patch management](#part-c--windows-patch-management)
- [10. Understand metadata, scans and content](#10-understand-metadata-scans-and-content)
- [11. Configure update synchronization](#11-configure-update-synchronization)
- [12. Create a Software Update Group](#12-create-a-software-update-group)
- [13. Deploy Windows updates to the pilot](#13-deploy-windows-updates-to-the-pilot)
- [14. Configure an Automatic Deployment Rule](#14-configure-an-automatic-deployment-rule)
- [15. Plan the monthly patch cycle](#15-plan-the-monthly-patch-cycle)
- [16. Troubleshoot software updates by stage](#16-troubleshoot-software-updates-by-stage)
- [Part D — Operating system deployment](#part-d--operating-system-deployment)
- [17. Choose the deployment scenario](#17-choose-the-deployment-scenario)
- [18. Prepare Windows 11 images](#18-prepare-windows-11-images)
- [19. Organize drivers by device model](#19-organize-drivers-by-device-model)
- [20. Configure controlled PXE](#20-configure-controlled-pxe)
- [21. Build a Windows 11 task sequence](#21-build-a-windows-11-task-sequence)
- [22. Deploy Windows 11 through PXE](#22-deploy-windows-11-through-pxe)
- [23. Investigate a failed OSD by phase](#23-investigate-a-failed-osd-by-phase)
- [Part E — Monitoring, reporting and troubleshooting](#part-e--monitoring-reporting-and-troubleshooting)
- [24. Navigate Monitoring](#24-navigate-monitoring)
- [25. Read CMTrace logs with a timeline](#25-read-cmtrace-logs-with-a-timeline)
- [26. Reporting and evidence](#26-reporting-and-evidence)
- [27. Client health and routine work](#27-client-health-and-routine-work)
- [28. Configuration Manager PowerShell](#28-configuration-manager-powershell)
- [Part F — Enterprise best practices](#part-f--enterprise-best-practices)
- [29. Secure administration and deployment safeguards](#29-secure-administration-and-deployment-safeguards)
- [30. Daily, weekly and monthly administration](#30-daily-weekly-and-monthly-administration)
- [31. Complete practical lab exercises](#31-complete-practical-lab-exercises)
- [32. Practical interview questions and answers](#32-practical-interview-questions-and-answers)
- [Appendices](#appendices)

## Part A — Getting started with practical SCCM

### 01. Introduction to EP03

[EP01](../Episode-01-What-Is-SCCM/README.md) covers terminology and architecture. [EP02](../Episode-02-Build-Your-Own-SCCM/README.md) builds the site. EP03 starts with a functioning site and teaches an operational loop: choose a target, distribute content, deploy policy, confirm results and investigate exceptions. The 100-device VLC and 50-device imaging scenarios illustrate scale. Use PC01–PC03 for these exercises.

- **Application rollout.** Publish VLC in Software Center, then test automatic enforcement on a separate device.
- **Patch rollout.** Build a reviewed update group before automating a monthly pilot.
- **Bare metal.** Image a disposable VM through a restricted PXE deployment. Prove disk, network, client and application results independently.
- **Operations.** Build an evidence trail that records the collection, intent, timestamps, outcomes and owner of exceptions.

Microsoft lists **2609** as a supported baseline and in-console update, with site build **5.00.9152.1000** and support through March 28, 2028. EP02's installation guide uses **2509** (site build **5.00.9141**). EP03's videos use 2609 and retain the same fictional lab topology. [Supported versions](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/updates)

#### Important: Configuration Manager 2609 Servicing Advisory

Microsoft withdrew the **October 26, 2026** update on **November 11** after finding that group discovery could remove collection members. The replacement shipped **December 11, 2026**. [Release history and fixes](https://learn.microsoft.com/en-us/intune/configmgr/hotfix/2609/2377842)

- **New site:** Use Microsoft's latest supported 2609 baseline media, then check for applicable in-console updates.
- **Earlier 2609:** Check **Version** in **Administration > Site Configuration > Sites**. In **Updates and Servicing**, show **Package GUID** and match it against the original GA and early-ring entries in **KB39838027**. If affected, check whether the catch-up update is offered or installed. It performs a site reset and updates the client to **5.00.9152.1007**. Recheck group discovery and collection membership. The KB lists component security fixes and HTTPS content and management point fallback fixes. [KB39838027](https://learn.microsoft.com/en-us/intune/configmgr/hotfix/2609/39838027)
- **Upgrading from 2509:** Install the December replacement in-console at the top-level site. Back up the site database for recovery and run prerequisite checks to catch blockers. Verify supported SQL, avoid ODBC **18.7.1.1** before upgrading, and enable enhanced security on any existing cloud management gateway. The catch-up hotfix does not enable it. Check updated site and console versions, then validate pilot clients before broad rollout to limit deployment regressions.

[2609 checklist](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/checklist-for-installing-update-2609) · [In-console update procedure](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/install-in-console-updates) · [Known issues](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/release-notes)

### 02. Training lab readiness checklist

| Component | EP02 lab value | Verify before deploying |
|---|---|---|
| DC01 | 192.168.56.10, AD DS and DNS | Domain members resolve DC01 and CM01 and obtain time from the domain |
| CM01 | 192.168.56.20, LAB standalone primary, CM_LAB | Site and components healthy, SQL Server 2022 serviced and reachable |
| PC01 / PC02 / PC03 | 192.168.56.101 / .102 / .103 | Approved Windows 11 edition, LAB client assignment, current activity |
| Lab network | LAB-Internal, 192.168.56.0/24 | IP-range boundary .101–.103 in the lab boundary group with CM01 assigned as appropriate |
| DNS and egress | corp.example.test, client DNS 192.168.56.10 | Use the approved NAT or proxy for update downloads. Leave gateway blank on an isolated unrouted lab |
| Site roles | Management Point, Distribution Point, Software Update Point on CM01 | Check policy, content and scan health separately |

1. From a lab client, resolve CM01 and the domain's LDAP SRV record. Check a healthy signed-in client before diagnosing a deployment.
2. In Monitoring, check System Status > Site Status and Component Status. Investigate active critical messages. Check SQL connectivity using authorized read-only access and the configured instance. Record backup status and free space for SQL, site content and update storage.
3. In Assets and Compliance > Devices, confirm LAB site assignment and recent activity. In Control Panel > Configuration Manager, check assigned site and available actions. Review LocationServices.log and PolicyAgent.log for MP discovery and policy activity.
4. Distribute a small known package to CM01, confirm Content Status, and initiate an update scan on a pilot. SUP synchronization alone does not prove the client can reach WSUS.
5. Verify evaluation expiry, applicable support for the Windows 11 release and current SQL/ADK matrices. EP02's topology and boundary values remain in force. [Boundaries](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/define-site-boundaries-and-boundary-groups) · [SQL support](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-sql-server-versions) · [Windows 11 support](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-windows-11)

### 03. Device collections

1. In Assets and Compliance > Device Collections, create **LAB Windows 11 Clients** limited to an authorized collection containing the three training clients. Add direct membership for PC01, PC02 and PC03. Verify each resource identity and site before saving.
2. Create **LAB VLC Available** (PC01), **LAB VLC Required** (PC02), **LAB Windows Update Pilot** (PC01), and **LAB Windows Update Broad** (PC02 and PC03). Limit each to LAB Windows 11 Clients. Keep the OSD collection separate and limited through an authorized collection that contains only disposable imaging targets.
3. For a query exercise, create a test collection with the same lab-only limiter. Use the query builder to filter by an approved device attribute, such as an OS name captured from inventory. Compare the preview with known PCs before assigning any deployment.
4. Include collections to combine approved rings and exclude collections to protect exceptions. Update membership and wait for evaluation. In Show Members, verify the exact IDs and count, including exclusions and newly discovered or duplicate records.
5. Review incremental and full evaluation schedules and dependencies. An updated collection does not mean the client has received policy. Recheck targeting before each deadline or destructive task. [Create collections](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/collections/create-collections)

## Part B — Application deployment

### 04. Understand the application model

An application models desired state. Each deployment type defines an installer, detection, requirements, dependencies and user experience. A package and program run a command on a schedule and remain useful for legacy scripts. Choose MSI where the vendor provides supported metadata. For EXE installers, use vendor-documented silent syntax and explicit detection. Test as the actual account and with the same architecture, working directory and network assumptions as the deployment.

- **Detection** answers whether the intended state exists. **Requirements** decide applicability. **Dependencies** install prerequisites. **Supersedence** coordinates replacement with an explicit uninstall decision.
- Choose System for machine-wide VLC and leave organization-specific notification decisions in the deployment policy. User-context installs may depend on a signed-in user and their permissions. Avoid accessible writable source directories for System-context execution.
- Verify fresh install, already installed, upgrade, restart and uninstall states on snapshots. Record returns of 0 (success), 3010 (success, restart required for MSI), 1641 (restart initiated), 1603 (generic fatal error), and 1618 (another installation in progress). Reconcile vendor returns with the deployment type return-code mappings. [Create applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/create-applications)

![Application deployment architecture](Diagrams/application-architecture.svg)

*Workflow: Application deployment architecture.*

### 05. Prepare application sources

1. Download only from the vendor or an approved mirror. Record the version, format, architecture, URL, published hash, signature status and acquisition date. Investigate discrepancies or untrusted signatures before import.
2. Use immutable version folders, for example `\\CM01\Sources\Applications\VLC\3.0.23\x64`. The source share and NTFS ACL must grant only the required read access to the site server computer account and approved operators. Limit write access to package maintainers.
3. Preserve the vendor filename and record any transform. Ordinary clients obtain content from the DP according to policy and boundaries. They do not need write access to the application source. Keep vendor terms and redistribution rights separate from lab download instructions.
4. Compare `Get-FileHash -Algorithm SHA256` with the vendor record. Check `Get-AuthenticodeSignature` where applicable and record trust and publisher. Do not execute an installer to inspect its metadata. [Content management](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/fundamental-concepts-for-content-management)

### 06. Create and deploy VLC Media Player

**Reference artifact:** VideoLAN VLC **3.0.23 x64 MSI**, file `vlc-3.0.23-win64.msi`. VideoLAN lists SHA-256 `bc4b902a480b98a4a5479327a7f210f06369a59bf727649e320faba5b4ef1f5e`. Verify the exact downloaded file. Later versions require a new hash and imported product code. [Versioned VideoLAN download](https://get.videolan.org/vlc/3.0.23/win64/vlc-3.0.23-win64.msi) · [Microsoft msiexec syntax](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/msiexec)

1. Stage the verified MSI in the read-only versioned UNC source. Open Software Library > Application Management > Applications > Create Application. Select automatically detected information and **Windows Installer (*.msi file)**. Browse to the MSI on the UNC path.
2. Review imported name, version and publisher. Open the VLC application properties > Deployment Types > Edit. Confirm Content location points at the exact version folder and review the installation and uninstall commands on Programs.
3. Use the MSI install command below. For uninstall, retain the imported `msiexec /x` command using the **ProductCode imported from that MSI**, adding quiet/restart suppression as shown. ProductCode is version-specific. Confirm it on Detection Method or in the vendor MSI Property table and retain the braces. The ProductCode in the command below was read directly from the checksum-verified MSI Property table without running the installer. The table reports ProductVersion 3.0.23.0.
4. Keep MSI ProductCode detection tied to the same package. For a controlled upgrade choose a separate application revision or version and assess supersedence. Set installation behavior to System and test the documented x64 Windows 11 requirement in the Requirements tab. Confirm all intended clients actually qualify.
5. Select VLC > Distribute Content. Add CM01 DP and complete the wizard. In Monitoring > Distribution Status > Content Status, verify success for this content version.
6. Select VLC > Deploy. Choose **LAB VLC Available** and verify members. Confirm DP content, Action Install and Purpose Available. Configure availability and user experience, review Summary and finish. Use the configured policy retrieval cycle. On PC01 open Software Center > Applications > VLC Media Player > Install. Verify its Installed state, executable version and the deployment result.
7. For Required, create a separate deployment to **LAB VLC Required** and review Chapter 07. Confirm PC02 completes unattended. Check AppDiscovery.log and AppEnforce.log for detection before and after enforcement. Record time, device, version and returned status.

```cmd
msiexec.exe /i "vlc-3.0.23-win64.msi" /qn /norestart
msiexec.exe /x {5DFCA3BF-178E-42E2-9CEF-37A44B9FF90A} /qn /norestart
```

> Lab checkpoint: If the downloaded artifact is an EXE, stop this walkthrough and get the MSI. MSI flags do not validate silent EXE installation. No installer has been executed as part of this publication.

[Application wizard and deployment types](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/create-applications) · [Deploy applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/deploy-applications)

![Application creation and deployment workflow](Diagrams/application-workflow.svg)

*Workflow: Application creation and deployment workflow.*

![Application deployment type](Diagrams/application-config.svg)

*Illustrative console: Application deployment type.*

### 07. Required and Available deployments

| Purpose | Trigger | Recommended lab evidence |
|---|---|---|
| Available | User selects Install in Software Center once policy is available | PC01 displays correct version and installs on demand |
| Required | Policy is available and client enforces at deadline or eligible maintenance window | PC02 receives policy, caches content and installs unattended |
| Uninstall action | Targeted removal of a detected app, subject to configured enforcement | Dedicated removal collection and tested uninstall/detection |

1. Confirm approved target members and DP status before setting Required. Choose available time, enforcement deadline, time basis, notifications and restart behavior.
2. Check collection Properties > Maintenance Windows and deployment settings for installation/restart outside the window. A powered-off device or an insufficient window can defer enforcement. Ensure the deployment type's maximum run time fits the intended window.
3. Verify policy and application intent on the client, then review the monitoring result. Software Center presence is not enforcement proof. Do not place the same client in conflicting Install and Uninstall pilots. Deleting an install deployment does not automatically remove software. [Maintenance windows](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/collections/use-maintenance-windows)

![Required and Available deployment](Diagrams/deployment-purposes.svg)

*Workflow: Required and Available deployment.*

![Deploy Software Wizard](Diagrams/purpose-scheduling.svg)

*Illustrative console: Deploy Software Wizard.*

### 08. Additional application exercises

- **MSI and file detection.** Clone the lab VLC application to a disposable detection exercise. Compare MSI ProductCode detection with a file rule for the installed executable and verified version. Obtain the exact installation path from your pilot and select the correct 32-bit or 64-bit context. A directory alone can survive uninstall.
- **EXE.** Download the official x64 7-Zip EXE from the vendor. Pin the selected release, verify its checksum/signature and package it as a Script Installer deployment type. The 7-Zip FAQ documents case-sensitive `/S` for the EXE. Pair it with a verified version rule for `7z.exe` in the actual install path. Validate silent and restart behavior on a snapshot. [7-Zip FAQ](https://www.7-zip.org/faq.html)
- **Supersedence.** Package two vendor-provided versions with distinct content and detection. Select Supersedence in the newer application and reference the old deployment type. Choose uninstall-first only if required by the vendor and verified in the lab. Test a new device and an already-installed device before wider deployment.
- **Removal.** On a dedicated test device, retire conflicting install intent, use supported MSI uninstall, deploy Uninstall where offered and confirm file/ProductCode absence. Restore the snapshot or redeploy the prior verified version if needed.

### 09. Application monitoring and troubleshooting

Open Monitoring > Deployments, select the VLC deployment and choose View Status. Distinguish Success, In Progress, Error, Requirements Not Met and Unknown where reported. Unknown on Required usually means no usable state has arrived. It is not a generic failure code. Available deployments do not use Unknown in the same way. Review subcategories and the last contact before taking action.

1. **Missing policy.** Confirm the collection and client assignment. Check PolicyAgent.log and LocationServices.log. Refresh policy once after correcting scope. Avoid repetitive client repair that hides the original problem.
2. **Missing content.** Verify the DP content version then trace location, cache and transfer in LocationServices.log, CAS.log, ContentTransferManager.log and DataTransferService.log.
3. **Installer error.** Read AppEnforce.log for command, context, return and timing. For an MSI failure enable vendor-appropriate verbose logging only in the lab and protect the output.
4. **Detection error.** Compare AppDiscovery.log before and after AppEnforce.log. With 0x87D00324, check detection against actual installed state. AppIntentEval.log explains intent, applicability and dependencies. See Appendix B for locations. [Application monitoring](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/monitor-applications-from-the-console) · [Error reference](https://learn.microsoft.com/en-us/intune/configmgr/tenant-attach/app-install-error-reference)

## Part C — Windows patch management

### 10. Understand metadata, scans and content

The SUP integrates WSUS and Configuration Manager. The top-level site synchronizes eligible **metadata** using configured products and classifications. Windows Update Agent scans against the assigned SUP and produces applicability information. A Software Update Group is a logical set of updates. A Deployment Package holds selected **installation files** copied to DPs for clients that need content. Approved Microsoft Update fallback, if enabled and reachable, follows deployment policy. A successful synchronization does not mean files have downloaded or clients have patched. [Software updates overview](https://learn.microsoft.com/en-us/intune/configmgr/sum/understand/software-updates-introduction)

![SUP and WSUS communication](Diagrams/sup-wsus.svg)

*Workflow: SUP and WSUS communication.*

### 11. Configure update synchronization

1. In Administration > Site Configuration > Sites, select LAB and open Configure Site Components > Software Update Point. Confirm the sync source and approved proxy, products and classifications. Select only inventory-relevant Windows 11 products and needed Security/Critical classifications for the lab.
2. Set a schedule appropriate to the site. From Software Library > Software Updates > All Software Updates, choose Synchronize Software Updates. Use Monitoring > Software Update Point Synchronization Status to check completion.
3. Review WCM.log for configuration and WSUS connectivity, WSUSCtrl.log for WSUS health, and wsyncmgr.log for synchronization. Resolve upstream connectivity and database issues before repeating sync.
4. Confirm Windows 11 entries and run a client scan. Review supersedence and expiration policy. Search current and applicable releases, not a copied KB list. Assess replaced updates before removal from an existing group. [Synchronization](https://learn.microsoft.com/en-us/intune/configmgr/sum/get-started/synchronize-software-updates)

### 12. Create a Software Update Group

1. In All Software Updates choose Add Criteria. Start with Windows 11, approved classifications, supported release and recent release/revision dates. Exclude expired updates. Check Required counts after pilot scans and validate supersedence against the target OS.
2. Select a small validated set > Create Software Update Group. Give it a descriptive lab name such as **LAB Monthly Windows 11 Updates**. Open it under Software Update Groups and confirm membership. Record article identifiers selected from the actual catalog.
3. Choose Download. Create/select **LAB Windows 11 Monthly Updates** as the Deployment Package. Use a unique approved package source UNC and verify the account performing download and the site system have the required share/NTFS access. Select a supported download location and languages.
4. Distribute the package to CM01 DP, verify content version and Success in Content Status, then deploy the group. Use PatchDownloader.log for download failures and distribution logs for DP failures. [Download updates](https://learn.microsoft.com/en-us/intune/configmgr/sum/deploy-use/download-software-updates) · [Manual deployment](https://learn.microsoft.com/en-us/intune/configmgr/sum/deploy-use/manually-deploy-software-updates)

![Software Update Group workflow](Diagrams/update-group.svg)

*Workflow: Software Update Group workflow.*

![All Software Updates](Diagrams/software-updates.svg)

*Illustrative console: All Software Updates.*

### 13. Deploy Windows updates to the pilot

1. Right-click the reviewed group > Deploy. Confirm group name, exactly one expected member of LAB Windows Update Pilot and the template only if already checked. Choose intended deployment type, time basis, availability and deadline.
2. On User Experience, set notifications and deadline behavior. Review restart suppression and outside-window install/restart exceptions independently. In the collection properties create a suitable updates maintenance window and allow enough time for the update maximum runtime.
3. Set download behavior consistent with boundary groups and approved fallback. Review Summary, finish and confirm the pilot assignment. On PC01 retrieve policy, scan and check Software Center > Updates when applicable.
4. Verify handling and reboot completion using UpdatesDeployment.log, UpdatesHandler.log and RebootCoordinator.log. Check Monitoring > Deployments and scan again when appropriate. Record installed, required, unknown/offline and errors separately. Offline and window-constrained devices may report after the target date. [Update deployment](https://learn.microsoft.com/en-us/intune/configmgr/sum/deploy-use/deploy-software-updates)

### 14. Configure an Automatic Deployment Rule

1. Open Software Library > Software Updates > Automatic Deployment Rules > Create Automatic Deployment Rule. Name **LAB Monthly Security Updates**, select LAB Windows Update Pilot and choose a new group per monthly cycle for auditable snapshots unless an approved reused-group design is needed.
2. Set criteria for Windows 11, Security Updates and an approved release/revision window. Review supersedence and architecture relevance. Use Preview before enabling automatic enforcement. Avoid broad criteria that include unrelated products or unexpected updates.
3. Schedule evaluation after successful SUP sync and catalog review. Choose package, source and supported download location/languages. Set availability and deadline relative to evaluation, and confirm notifications, window and restart settings.
4. Confirm evaluation results and ruleengine.log. Inspect the generated group membership, content distribution and pilot deployment before accepting results.
5. Add a separate later broad-ring deployment to the rule only after pilot evidence and authorization. Verify collection disjointness, deadline and exceptions on every run. If selection is wrong, stop future rule runs and separately review existing deployments and client enforcement. Disabling the rule alone does not undo already-installed patches. [Automatically deploy updates](https://learn.microsoft.com/en-us/intune/configmgr/sum/deploy-use/automatically-deploy-software-updates)

![Automatic Deployment Rule workflow](Diagrams/adr.svg)

*Workflow: Automatic Deployment Rule workflow.*

![Create Automatic Deployment Rule Wizard](Diagrams/adr-criteria.svg)

*Illustrative console: Create Automatic Deployment Rule Wizard.*

### 15. Plan the monthly patch cycle

| Relative day | Activity | Exit gate |
|---|---|---|
| Day 0 | Sync, triage advisories, confirm affected inventory | Supported release and approved update selection |
| Days 1–3 | Patch PC01, restart, run smoke tests | No critical app/service regression |
| Days 4–7 | Release to PC02/PC03 lab broad ring | Valid windows, notifications and rollback owner |
| Days 8–14 | Chase errors and inactive devices | Remediation tickets and tracked exceptions |
| End of cycle | Publish compliance and carry-forward list | Metrics, approved exceptions and next owner |

For urgent issues use the emergency change process, scope exposure and document the approved expedited pilot. Track a policy-defined compliance target (for example ≥95% of active managed devices by day 14), with unreported devices visible separately. For rollback, confirm vendor uninstallability and recovery guidance, pilot any removal and reassess exposure. A deployment deletion does not uninstall updates. Coordinate restart owners, support windows and business approval.

![Pilot-to-production patching](Diagrams/patch-rings.svg)

*Workflow: Pilot-to-production patching.*

### 16. Troubleshoot software updates by stage

1. **Server config or sync:** correlate WCM.log, WSUSCtrl.log and wsyncmgr.log on the applicable site system. Check upstream reachability, categories and SUP role status.
2. **ADR or files:** correlate ruleengine.log on the site server with PatchDownloader.log in the download context. Manual console download commonly logs in that operator's temp directory. ADR download logging belongs on the site server in the service context. Confirm content in distmgr.log and PkgXferMgr.log where applicable.
3. **Client scan:** ScanAgent.log explains scanning requests and WSUS location. WUAHandler.log records Windows Update Agent scan activity and errors. Compare results with UpdatesStore.log and investigate policy/WSUS conflicts.
4. **Enforcement:** correlate UpdatesDeployment.log with UpdatesHandler.log and RebootCoordinator.log. Confirm applicable windows, cached content, enforcement and reboot. Record exact update/article ID and error before clearing anything. [Log reference](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/log-files)

## Part D — Operating system deployment

### 17. Choose the deployment scenario

| Scenario | Typical Configuration Manager approach | Protect |
|---|---|---|
| Bare metal | Boot to WinPE using approved PXE or boot media and apply an OS image | Confirm disk and device identity |
| Refresh | Redeploy on the same device with a tested state migration plan if needed | User data, recovery keys and inventory |
| Replacement | Capture approved state from old hardware and restore to replacement | Backups, ownership and retention |
| In-place upgrade | Use supported upgrade task sequence/media and compatibility assessment | Applications, rollback window and disk capacity |

The lab exercises use **bare metal on a disposable VM only**. The boot image starts Windows PE. The OS image contains the Windows edition to apply. Drivers enable network/storage access or hardware use. The task sequence orchestrates steps, content and reboot. The PXE-enabled DP supplies boot support. Configuration Manager policy still determines whether the device can run a sequence. [OSD introduction](https://learn.microsoft.com/en-us/intune/configmgr/osd/understand/introduction-to-operating-system-deployment)

![Operating system deployment architecture](Diagrams/osd-architecture.svg)

*Workflow: Operating system deployment architecture.*

### 18. Prepare Windows 11 images

1. Verify supported Windows 11 release and licensing, eligible 64-bit CPU (1 GHz or faster with at least two cores), at least 4 GB RAM and 64 GB storage, UEFI with Secure Boot capability, TPM 2.0, suitable graphics and display and an approved x64 disk layout. EP02 uses Generation 2 VMs. Enable Secure Boot and vTPM for eligible lab VMs. Never bypass hardware or security checks.
2. For 2509 and 2609 Microsoft lists ADK 10.1.26100.x including 10.1.26100.9457. Use the associated WinPE add-on, as in EP02, and confirm the current matrix before changing the kit. Keep the Windows deployment toolset, PE and boot image servicing configuration documented.
3. Acquire authorized Windows 11 Enterprise media. Put the source WIM in a versioned UNC folder. Verify with DISM `/Get-WimInfo /WimFile:` against the real path and select the licensed edition index. If media differs, follow Microsoft deployment-tool guidance for exporting the required edition.
4. In Software Library > Operating Systems > Operating System Images choose Add Operating System Image and supply the WIM path. Record version and index. Select the supported x64 boot image under Boot Images, confirm PE drivers and enable deployment from a PXE-enabled DP if using network boot.
5. Distribute both image and boot image to CM01, verify content, and check that WinPE recognizes the disposable VM's storage and reaches the lab network. [Windows 11 specs](https://learn.microsoft.com/en-us/windows/whats-new/windows-11-requirements) · [ADK support](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-windows-adk) · [OS images](https://learn.microsoft.com/en-us/intune/configmgr/osd/get-started/manage-operating-system-images)

### 19. Organize drivers by device model

1. Obtain signed, model/OS/architecture-appropriate drivers from the OEM. Extract supported INF files to a versioned source. Separate a model's full driver set from essential WinPE network/storage drivers.
2. Under Software Library > Operating Systems > Drivers, use Import Driver for the approved INF set and assign a model category. Use Driver Packages to create a package with a unique source share and add the approved model drivers. Distribute it and validate its content.
3. In the task sequence, use Apply Driver Package and condition it on a verified model where different models exist. Confirm model/architecture on a known device. Avoid uncontrolled broad matching for mixed hardware.
4. Only inject boot-critical signed network/storage drivers into the x64 boot image. Update the DPs after changing the boot image. Verify network and disks from WinPE. Investigate PnP/driver logs and smsts.log before adding more drivers. [Driver management](https://learn.microsoft.com/en-us/intune/configmgr/osd/get-started/manage-drivers)

### 20. Configure controlled PXE

> Keep PXE on the isolated lab segment. Use the disposable VM's identity and an Available deployment. Review existing PXE services and network approvals before enabling any responder.

1. In Administration > Distribution Points, open CM01 Properties > PXE. Enable PXE support for clients and permit responses for the intended segment. Choose the Configuration Manager PXE responder without WDS or use WDS according to the site's supported design. If DHCP and the responder are co-hosted, apply the Microsoft guidance for that exact topology.
2. Keep unknown computer support disabled for this known-client lab. Require a PXE password if appropriate and store it securely. This is one layer of protection. Also restrict network reach and deployment collection.
3. Verify DHCP leases and approved relay/IP-helper behavior. For routed subnets, coordinate forwarding to the DHCP service and PXE-enabled DP with network administrators. Fixed DHCP options 66/67 are not a general mixed-architecture solution because boot files are architecture-dependent and relay design matters.
4. Select the boot image's option to deploy it from the PXE-enabled DP. Update/distribute and verify content. Confirm eligible UEFI network boot and SMSPXE.log before choosing a task sequence. [Use PXE](https://learn.microsoft.com/en-us/intune/configmgr/osd/deploy-use/use-pxe-to-deploy-windows-over-the-network) · [PXE troubleshooting](https://learn.microsoft.com/en-us/troubleshoot/mem/configmgr/os-deployment/troubleshoot-pxe-boot-issues)

![PXE boot sequence](Diagrams/pxe-boot.svg)

*Workflow: PXE boot sequence.*

![Distribution Point Properties](Diagrams/dp-pxe.svg)

*Illustrative console: Distribution Point Properties.*

### 21. Build a Windows 11 task sequence

1. In Software Library > Operating Systems > Task Sequences > Create Task Sequence, choose Install an existing image package. Name it **LAB Windows 11 Enterprise**, select the validated x64 boot image, exact WIM edition index and client installation package.
2. Review the generated deployment sequence in the editor. Maintain the supported dependency order below. Set a delegated account scoped to the lab OU for domain joining where needed, and follow organizational credential and reuse policy. Avoid Domain Admin and real credentials in published material.
3. Verify step groups and conditions. Restrict model-specific drivers to matching hardware. Decide whether to install initial apps and updates in the sequence or on first boot through separate deployments. Verify the referenced Application can be used in a task sequence under your deployment design.
4. Distribute referenced packages, validate boot and content IDs, and peer-check the disk number and collection before deployment.

| Step | Function and validation |
|---|---|
| Format and Partition Disk | Create approved UEFI/GPT partitions on the independently identified disposable disk |
| Apply Operating System Image | Apply the approved WIM and image index |
| Apply Windows Settings | Set locale, time zone and organization policy settings |
| Apply Network Settings | Stage lab domain/OU information for Windows Setup |
| Apply Driver Package | Stage drivers for the verified model |
| Setup Windows and ConfigMgr | Restart into the installed OS, run setup and install the client |
| Install Application | Install VLC using its validated System configuration |
| Optional Install Software Updates | Apply approved available/required updates using the selected task settings and a verified SUP |
| Restart/completion | Finish setup and record health, policy and state after restart |

[Create a task sequence for an existing image](https://learn.microsoft.com/en-us/intune/configmgr/osd/deploy-use/create-a-task-sequence-to-install-an-operating-system) · [Task sequence steps](https://learn.microsoft.com/en-us/intune/configmgr/osd/understand/task-sequence-steps)

![Task sequence execution](Diagrams/task-sequence.svg)

*Workflow: Task sequence execution.*

![Task Sequence Editor](Diagrams/task-editor.svg)

*Illustrative console: Task Sequence Editor.*

### 22. Deploy Windows 11 through PXE

> **Disk formatting destroys data.** Use an isolated, disposable lab VM with a recoverable snapshot and no mounted production disks. Confirm the firmware identity, correct disk and exact one-device collection. Never scope destructive OSD to All Systems.

1. Use Assets and Compliance > Devices > Import Computer Information to register the disposable VM by its validated supported identifier (SMBIOS GUID or MAC as appropriate). Preserve an existing resource when appropriate and resolve duplicate identities securely. Unknown computers use a separate workflow and are excluded here.
2. Place the identity in **LAB OSD Pilot**, verify one member and verify all referenced content. In Task Sequences choose Deploy, select that collection, Purpose Available, and **Only media and PXE** for this lab workflow. Confirm summary, safeguards and content.
3. Boot the disposable VM using UEFI network boot. Confirm SMSPXE.log identifies the expected client. Authenticate as configured, choose only LAB Windows 11 Enterprise in WinPE and stop at any identity or disk mismatch.
4. Watch disk and image steps, then Windows Setup, domain join, client setup and application installation. Verify domain membership, LAB site assignment, Software Center and VLC detection after first boot. Confirm final state in Monitoring and record evidence.
5. Retire the lab deployment after the exercise, disable any lab-only response changes if required and restore the snapshot when repeating. [Deploy a task sequence](https://learn.microsoft.com/en-us/intune/configmgr/osd/deploy-use/deploy-a-task-sequence)

![Windows PE to completed Windows 11](Diagrams/winpe-workflow.svg)

*Workflow: Windows PE to completed Windows 11.*

### 23. Investigate a failed OSD by phase

Start with the last completed stage. Before WinPE, check DHCP/relay, response eligibility and SMSPXE.log. In WinPE check adapter, disk, task policy, and DP content before changing drivers or boot images. During setup check Apply Network Settings and NetSetup.log. For client setup use ccmsetup.log. For application failure after full OS, use AppEnforce.log and AppDiscovery.log. Save original logs and identify the failing instruction and exit code before retrying.

| Phase | Typical smsts.log folder or path |
|---|---|
| WinPE before disk format | X:\Windows\Temp\SMSTSLog\smsts.log |
| WinPE after format | X:\SMSTSLog\smsts.log, then copied under C:\_SMSTaskSequence\Logs\SMSTSLog |
| Full OS before client install | C:\_SMSTaskSequence\Logs\SMSTSLog\smsts.log |
| Full OS while client and sequence are running | C:\Windows\CCM\Logs\SMSTSLog\smsts.log |
| After completion | C:\Windows\CCM\Logs\smsts.log |

Paths are defaults with C: as the installed Windows volume. Read `_SMSTSLogPath` during the task sequence when available. SMSPXE.log is on the PXE-enabled DP. distmgr.log is on the site server and PkgXferMgr.log records transfers from the site to remote DPs when used. ccmsetup.log is normally under %WinDir%\ccmsetup\Logs. NetSetup.log is under %WinDir%\debug. [About log files](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/about-log-files)

## Part E — Monitoring, reporting and troubleshooting

### 24. Navigate Monitoring

1. Use Deployments to select the exact assignment and collection. View Status and inspect individual devices, category and last event. Use the status categories for that workload. Application compliance, update compliance and task sequence execution represent different outcomes.
2. In Distribution Status > Content Status, check package ID, version and target DP. Check Distribution Point Configuration Status for role configuration. Interpret site/component alerts in System Status and correlate with site logs.
3. Review Client Status for activity and evaluation, and Software Update Point Synchronization Status for metadata sync. Compare run time and scope to policy retrieval and scan times. Save a timestamped export or notes before making changes.

![Monitoring and incident workflow](Diagrams/monitoring.svg)

*Workflow: Monitoring and incident workflow.*

![Monitoring > Deployments](Diagrams/deploy-status.svg)

*Illustrative console: Monitoring > Deployments.*

### 25. Read CMTrace logs with a timeline

CMTrace is available in Configuration Manager tools and commonly in the installed client folder, such as %WinDir%\CCM\CMTrace.exe. Open a copy of the log when preserving evidence. Read component, time and thread, then search for the application, assignment, package or correlation identifier. Start before the visible error and compare adjacent logs in the same device clock. Confirm timezone and clock skew when tracing across systems.

**Illustrative entries** (fictional, paraphrased for training):

```text
22:04:28  AppEnforce    Started installation for VLC Media Player
22:04:30  AppEnforce    Installer returned 0
22:04:31  AppDiscovery  Expected Windows Installer product not detected
22:04:31  AppEnforce    Enforcement reported 0x87D00324
```

Interpret the last line as a detection issue after installation. Check installed metadata and the configured ProductCode before changing detection. Treat a successful process exit as one evidence point, not proof of compliance. Preserve relevant timestamps and redact identifying details before sharing. [CMTrace](https://learn.microsoft.com/en-us/intune/configmgr/core/support/cmtrace)

### 26. Reporting and evidence

Console monitoring is available with the site. Built-in reports depend on a configured Reporting Services Point, a supported SQL Server Reporting Services configuration and appropriately scoped permissions. Have the site administrator verify role health and access before promising report availability.

1. In Monitoring > Reporting > Reports, choose a relevant Application Monitoring, Software Updates Compliance, Client Status or Operating System Deployment category as available in the installed report catalog.
2. Select the actual deployment/collection and time range, run the report and check its as-of time. Compare to a known device before interpreting summary counts.
3. Export using supported SSRS export formats, apply access controls and include scope, denominator and exclusions. For patch updates, present compliant, noncompliant and unknown/offline counts separately. For OSD include last step and failure evidence.
4. Track actions assigned to a person and due date. Retain masked reports and release evidence per policy. [Reporting setup](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/configuring-reporting)

### 27. Client health and routine work

1. Confirm device identity, power/network, last activity, site assignment and client version. In the Configuration Manager control panel trigger the appropriate cycle only after checking that the client has the expected policy context.
2. Treat machine policy, hardware inventory, software inventory, software updates scan and deployment evaluation as separate signals. Hardware inventory can collect installed application data via configured classes. Software inventory optionally inventories files and is not the same operation.
3. Review CcmEval.log for health evaluation and relevant policy/location logs. Check BITS, cache capacity and boundary assignments for content. Use supported cache management in Configuration Manager and avoid deleting the cache folder manually.
4. Use repair/reinstall only with evidence of agent health failure and proper authorization. Capture setup logs and confirm client site assignment and state afterwards. [Client health checks](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/client-health-checks)

### 28. Configuration Manager PowerShell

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

## Part F — Enterprise best practices

### 29. Secure administration and deployment safeguards

- Assign minimum roles and security scopes. Separate content authors, approvers and deployers where possible. Verify collection permissions. Review assignments when administrators change roles.
- Keep installer source shares immutable to clients and restrict service-account use. Delegate only permitted join OU rights to the join account. Protect credentials, recovery keys, reports and diagnostic logs.
- Select the supported secure client communication design and keep certificates and endpoints current. Review HTTPS/enhanced HTTP role support and organizational PKI requirements. Avoid broad firewall changes during troubleshooting.
- Restrict PXE networks, require controlled Available OSD and confirm identity and disk. Use pilot and broad deployment rings, window planning, peer review and rollback criteria.
- Record who changed what, when, scope, outcome and evidence. Review maintenance access, endpoint health and exceptions periodically. [Role-based administration](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/configure-role-based-administration)

### 30. Daily, weekly and monthly administration

| Cadence | Checks | Action record |
|---|---|---|
| Daily | Site/component health, DP errors, failed deployments, SUP sync, key client activity | Assign an owner and linked error evidence |
| Weekly | Boundary reachability, aged Unknown results, inventory, storage headroom and content version | Review exceptions and close or escalate recurring failures |
| Monthly | Patch ring gates, compliance, restart follow-up, SQL/site/DP capacity, backup evidence, supported versions | Sign off patched scope and exception list |
| Scheduled recovery test | Validate backups and rehearse restore in isolation under the recovery plan | Record outcomes and remediation owners |

Review site maintenance tasks, service windows and planned updates. Confirm a recoverable backup using the organization's test process rather than treating a green scheduled task as sufficient. Retain anonymized reports according to change and retention policy.

### 31. Complete practical lab exercises

#### L01. Deploy VLC as Available
**Objective and prerequisites.** Validate user-initiated installation on PC01. Use the verified VLC MSI, healthy PC01, installed SCCM client and distributed content.
1. Confirm LAB VLC Available contains PC01 only. Deploy VLC Install/Available and set a current available time.
2. Retrieve policy, open Software Center and choose Install. Record start and result.
3. Verify the installed version and MSI detection, then compare console status.
**Expected result.** PC01 reports the expected version and Installed. **Troubleshooting.** Check assignment, policy, DP and AppDiscovery in that order. **Cleanup.** Retire the pilot deployment separately from uninstalling the app.

#### L02. Deploy VLC as Required
**Objective and prerequisites.** Verify automatic enforcement on PC02 with an eligible window.
1. Verify the required collection has PC02 and does not intersect the Available/uninstall exercises.
2. Set Install/Required, a near-term lab deadline and a suitable maintenance window. Review Summary.
3. Leave the client online and inspect enforcement, reboot status if applicable, and final app detection.
**Expected result.** Automatic installation reaches Success. **Troubleshooting.** Check deadline, policy, window length and max run time. **Cleanup.** Remove the assignment after evidence. Uninstall under a separate approved action if needed.

#### L03. Compare detection states
**Objective and prerequisites.** Understand exact-state detection using PC01 and the verified MSI.
1. Record product version before installation. Find the imported ProductCode in the deployment type.
2. Install and match the resulting AppDiscovery status against the actual installed ProductCode/version.
3. Compare with a separate file/version rule on a cloned lab deployment type.
**Expected result.** The rule tracks the intended version. **Troubleshooting.** Check file path, 32-bit context and MSI metadata. **Cleanup.** Remove the cloned exercise or restore the snapshot.

#### L04. Investigate a controlled detection mismatch
**Objective and prerequisites.** Observe incorrect detection without leaving a recurring Required error. Use a disposable PC01 snapshot and a cloned app.
1. Configure a file detection path that is absent in the snapshot, using a lab-only cloned deployment.
2. Deploy Available, initiate installation once and compare successful installer exit with failed post-install detection.
3. Read AppEnforce and AppDiscovery, then correct the rule and confirm reevaluation.
**Expected result.** Evidence explains the detection discrepancy, often 0x87D00324. **Troubleshooting.** If the installer fails first, fix the actual installer outcome before diagnosing detection. **Cleanup.** Remove the cloned deployment and restore the snapshot.

#### L05. Build an update group
**Objective and prerequisites.** Confirm metadata, applicability and content at separate checkpoints. SUP sync and PC01 scan must be healthy.
1. Filter approved Windows 11 security updates by actual inventory and release date.
2. Select a small set, create LAB Monthly Windows 11 Updates, then download into the lab package and distribute.
3. Check group membership and CM01 Content Status separately.
**Expected result.** Reviewed group and successful DP package status. **Troubleshooting.** Check wsyncmgr, PatchDownloader and distmgr as appropriate. **Cleanup.** Keep evidence. Remove the test group/package only after confirming no dependencies.

#### L06. Patch the pilot
**Objective and prerequisites.** Install the reviewed update group on PC01. Confirm backup and window.
1. Target LAB Windows Update Pilot, confirm PC01, set availability and deadline, and review restart behavior.
2. Allow policy and scanning, install in the window and restart according to policy.
3. Check post-reboot compliance and compare actual OS/build as applicable.
**Expected result.** PC01 reports the expected update result. **Troubleshooting.** Read WUAHandler, UpdatesDeployment and UpdatesHandler. **Cleanup.** Retire the assignment after approval. Use vendor rollback guidance or snapshot restoration when required.

#### L07. Configure a narrowly scoped ADR
**Objective and prerequisites.** Practice safe selection and pilot deployment. Use a synchronized SUP.
1. Create LAB Monthly Security Updates with Windows 11, approved classification and a recent revision interval.
2. Preview the matches. Choose the lab pilot group, deployment package and delayed deadline.
3. Evaluate within the lab change window and review ruleengine and group membership before enforcement.
**Expected result.** Rule targets only approved pilot updates. **Troubleshooting.** Compare criteria and evaluation timestamps with synchronization. **Cleanup.** Disable future tests and separately retire any test deployments that were created.

#### L08. Stage OSD content
**Objective and prerequisites.** Prepare safe and supported imaging content. Use licensed Windows media and matching ADK/PE.
1. Verify the WIM edition/index, import it and validate the x64 boot image.
2. Import verified network/storage drivers only where required and distribute references to CM01.
3. Verify DP Content Status and collect package IDs.
**Expected result.** WIM, boot image and relevant drivers are available. **Troubleshooting.** Compare package versions and review distribution logs. **Cleanup.** Remove only test revisions without dependents.

#### L09. Build and review a task sequence
**Objective and prerequisites.** Create a reusable lab OS sequence. Use L08 content, delegated join permissions and confirmed disk layout.
1. Use the existing image template and add the reviewed steps in Chapter 21.
2. Verify UEFI/GPT target, image index, OS settings, driver conditions, correct OU and VLC application.
3. Review all references and distribute content. Do not deploy until the separate targeting gate passes.
**Expected result.** A peer can trace all steps and content. **Troubleshooting.** Verify each reference and condition independently. **Cleanup.** Archive the approved settings and remove unpublished test copies.

#### L10. Perform one controlled PXE deployment
**Objective and prerequisites.** Image one disposable VM. Ensure a snapshot, no attached production disk and the exact known identity in LAB OSD Pilot.
1. Enable approved lab-only PXE and verify DHCP/relay configuration and boot image.
2. Deploy Available for media/PXE only to the one-member lab collection and recheck disk identity.
3. In WinPE select the authorized task sequence. Confirm Windows, domain join, LAB client and VLC after reboot.
**Expected result.** Windows 11 joins the lab and reports task success. **Troubleshooting.** Start with SMSPXE pre-boot, smsts in sequence and NetSetup/ccmsetup at setup. **Cleanup.** Retire deployment and restore the VM or snapshot.

#### L11. Reconcile deployment monitoring
**Objective and prerequisites.** Differentiate state, policy and content. Use completed lab assignments.
1. Select one app deployment and one update deployment in Monitoring, then check each device's category and last timestamp.
2. Compare one successful and one still-unreported or failed case against actual client evidence.
3. Record collection scope, time basis and evidence without exporting identifiers beyond fictional PCs.
**Expected result.** Reports distinguish stale or unreported status from actual failure. **Troubleshooting.** Recheck policy state and boundaries before retrying. **Cleanup.** Close the issue log with evidence, without deleting useful status records.

#### L12. Trace a failure in CMTrace
**Objective and prerequisites.** Build an incident timeline. Use lab copies of logs from L04, L06 or L10.
1. Start with the first visible error and note time/component.
2. Compare the prior stage, then correlate the same object ID or device across applicable server and client logs.
3. Write a diagnosis, least-impact test and a verification point. Compare the next run with the original.
**Expected result.** One defensible root-cause hypothesis supported by evidence. **Troubleshooting.** Reconcile clock/timezone and rolling log files. **Cleanup.** Retain redacted copies under lab retention and remove temporary copies.

### 32. Practical interview questions and answers

1. **VLC is missing in Software Center. What first?** Confirm Available deployment, collection membership, available time and received policy. Then check requirements and client status.
2. **An installer returns 0, but deployment is Error. Why?** Post-install detection or return handling can fail. Compare AppEnforce with AppDiscovery before reinstalling.
3. **The package downloads but never installs. Where do you look?** Check policy intent, deadline, maintenance window and applicability before blaming content.
4. **How do you select MSI versus EXE?** Prefer vendor-supported packaging. Verify exact format, detection, command, architecture and unattended behavior under the deployment context.
5. **Why did detection work before uninstall but remain true afterwards?** A loose folder rule can match leftovers. Use exact ProductCode or a verified executable/registry version rule.
6. **Can deleting a deployment uninstall the application?** No. Use an approved uninstall deployment or supported removal procedure and verify the post-state.
7. **What does Available prove when displayed?** The client sees an offer. Verify user initiation and installation/detection before reporting success.
8. **A Required application is overdue on an offline PC. What next?** Check last contact, received policy and next eligible window once it reconnects.
9. **How do you handle 3010?** Treat it as MSI success with restart required according to deployment type settings. Verify reboot and final state.
10. **How do you remove an unwanted supersedence?** Investigate current intent and affected versions, remove conflicting policy safely, and approve a corrective deployment if needed.
11. **How can a compromised source folder produce a System-context incident?** Writable source can alter what the site distributes. Restrict writes, verify artifact provenance and review distribution changes.
12. **Why does one office fail while headquarters works?** Compare boundary group, MP/DP location, content version and route before changing the installer.
13. **Content Status is green but the client cannot download. What now?** Check returned content locations, authenticated reachability, cache capacity and transfer logs.
14. **How do you handle a wrong collection member?** Stop the affected change, verify evaluation and identities, correct rules and assess policy already delivered.
15. **What should a good pilot contain?** Representative supported devices, ownership, scoped rollback and defined acceptance criteria. Check exact members before deployment.
16. **The SUP synchronized but no updates are in the DP. Why?** Sync retrieves metadata. Download and distribute update package content separately.
17. **Why is Required count stale?** Applicability counts depend on client scans and state messages. Check scan times, eligibility and reporting health.
18. **An update does not appear after sync. What do you check?** Product/classification settings, sync errors, supersedence or expiration and catalog/release applicability.
19. **What is the difference between an update group and a package?** A group organizes policy targets by update metadata. A package stores the associated files for content distribution.
20. **How do you handle an unexpected ADR match?** Stop future evaluations, review existing deployments and inspect preview criteria, package state and group membership.
21. **Can disabling an ADR roll back previous updates?** No. Handle prior deployments and supported update removal in a separate approved workflow.
22. **What if the window is shorter than the declared update runtime?** Enforcement may wait. Arrange a longer suitable window or an approved exception with restart coordination.
23. **How do you prove a reboot completed patch enforcement?** Compare reboot logs, post-boot applicability and deployment state with actual installed update evidence.
24. **Why separate pilot and broad deadlines?** The pilot must produce acceptance evidence before broad deployment begins. Avoid automatic promotion without an approved gate.
25. **How should compliance metrics count unknown devices?** Show them separately, state scope and timestamps and avoid counting unreported clients as compliant.
26. **A device PXE boots but gets no task sequence. What first?** Confirm its known identity, collection membership, PXE availability setting and SMSPXE evidence.
27. **What if WinPE has no network address?** Verify driver, cable/virtual switch, DHCP relay and lab network. Use the correct signed NIC driver only if missing.
28. **What if WinPE cannot see a disk?** Check controller and storage driver, VM disk attachments and firmware. Stop rather than formatting an unidentified device.
29. **Why avoid fixed DHCP options 66/67 for mixed PXE clients?** Firmware and architecture may require different boot files. Use the documented relay topology with the network team.
30. **Can Secure Boot or TPM be bypassed for convenience?** No. Use supported hardware or Generation 2 VM configuration with the required security settings.
31. **What distinguishes the boot image and the OS image?** Boot image runs WinPE. OS image provides the Windows installation target.
32. **How do you investigate domain join failure after image application?** Check NetSetup.log, DNS/time, OU delegation and existing computer account rules.
33. **Where does smsts.log move?** It shifts from WinPE RAM to staged disk, then client log folders. Use the phase table and _SMSTSLogPath when available.
34. **OSD succeeds but the client is unmanaged. What next?** Verify client setup, registration, LAB assignment, boundary and policy. Check ccmsetup and location evidence.
35. **Why insert VLC after Setup Windows and ConfigMgr?** The Install Application task relies on the installed OS and Configuration Manager client.
36. **What before deploying a sequence with Format and Partition Disk?** Validate exact disposable identity, disk and one-member scoped collection. Confirm snapshot and Available-only choice.
37. **How do you use CMTrace to identify the first error?** Start at the failure time and read backwards to the first relevant cause. Correlate IDs and components across logs.
38. **Why might two logs disagree on timestamps?** Clock skew, timezones and delayed state reporting. Normalize time before correlating.
39. **Monitoring shows Unknown after assignment. Should you reinstall immediately?** No. Check policy, last contact and state messages first.
40. **Can you use Monitoring without SSRS?** Yes. Built-in report execution requires the reporting infrastructure and appropriate scopes.
41. **Activity is healthy but inventory looks stale. How do you proceed?** Confirm the applicable inventory cycle, classes and state processing rather than assuming all client functions share one timer.
42. **What supports a decision to repair the client?** Concrete agent health evidence after checking connectivity, assignment, policy and relevant logs.
43. **How do you choose a PowerShell scope for deployment review?** Use an approved read-only account, the LAB site drive and named objects/collections, and avoid bulk mutation.
44. **How do you close a deployment incident?** Capture root cause, smallest successful fix, verified device/collection state, timestamps, exceptions and a prevention action.

## Appendices

### A. Console navigation cheat sheet

| Task | Console workspace and node |
|---|---|
| Devices and targeting | Assets and Compliance > Devices or Device Collections |
| App and deployment types | Software Library > Application Management > Applications |
| Updates and ADR | Software Library > Software Updates > All Software Updates, Groups, Deployment Packages or Automatic Deployment Rules |
| Imaging content and sequence | Software Library > Operating Systems > Images, Drivers, Driver Packages or Task Sequences |
| PXE configuration | Administration > Distribution Points > CM01 Properties > PXE |
| SUP settings | Administration > Site Configuration > Sites > Configure Site Components > Software Update Point |
| Outcome and content | Monitoring > Deployments or Distribution Status > Content Status |
| Reporting | Monitoring > Reporting > Reports, when the reporting role is ready |

### B. Server and client log quick reference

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

### C. Deployment quick checks

- **Applications.** Verify vendor source, immutable version folder, silent commands, detection, context, dependencies, DP, pilot scope, schedule and observed installation/removal.
- **Updates.** Verify SUP sync, client scans, selected updates, package and distribution, ring scope, deadlines/windows, restart evidence and exceptions.
- **OSD.** Verify supported hardware and ADK, licensed media, WIM index, PE/driver readiness, restricted PXE and disk identity, referenced content, least-privileged join, client registration and recovery plan.
- **PowerShell.** Run the read-only Chapter 28 commands from LAB: under an authorized read scope. Confirm site and object names first. Keep configuration-changing commands in separately approved runbooks.
- **Terms.** MP = management point (policy). DP = distribution point (content). SUP = software update point (WSUS integration). ADR = automatic deployment rule. OSD = operating system deployment. PXE = Preboot Execution Environment. WinPE = Windows Preinstallation Environment. RBAC = role-based administration.


![PXE troubleshooting decision tree](Diagrams/pxe-decision.svg)

*Workflow: PXE troubleshooting decision tree.*

![Application troubleshooting decision tree](Diagrams/app-decision.svg)

*Workflow: Application troubleshooting decision tree.*

![Update troubleshooting decision tree](Diagrams/updates-decision.svg)

*Workflow: Update troubleshooting decision tree.*

### D. Roadmap completion

- [ ] Explain core architecture and deployment terminology from EP01.
- [ ] Build or validate the fictional EP02 lab and record boundaries.
- [ ] Deploy an application with verified detection and inspect enforcement logs.
- [ ] Patch a pilot and document compliance and restart behavior.
- [ ] Review or safely perform one disposable PXE deployment.
- [ ] Prepare an evidence-backed incident summary and monthly checklist.
- [ ] Revisit supported versions, vendor sources and authorization before enterprise use.

### E. Official technical sources

- **Site compatibility and administration.** [Updates and servicing](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/updates), [site prerequisites](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/site-and-site-system-prerequisites), [SQL support](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-sql-server-versions).
- **Application, updates and maintenance.** [Application deployment](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/deploy-applications), [ADR procedures](https://learn.microsoft.com/en-us/intune/configmgr/sum/deploy-use/automatically-deploy-software-updates), [maintenance windows](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/collections/use-maintenance-windows).
- **Imaging and diagnostics.** [ADK and PE compatibility](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-windows-adk), [task sequence steps](https://learn.microsoft.com/en-us/intune/configmgr/osd/understand/task-sequence-steps), [Configuration Manager log reference](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/log-files).
- **Read-only PowerShell.** [Get-CMDevice](https://learn.microsoft.com/en-us/powershell/module/configurationmanager/get-cmdevice?view=sccm-ps), [Get-CMDeviceCollection](https://learn.microsoft.com/en-us/powershell/module/configurationmanager/get-cmdevicecollection?view=sccm-ps), [Get-CMApplication](https://learn.microsoft.com/en-us/powershell/module/configurationmanager/get-cmapplication?view=sccm-ps), [Get-CMSoftwareUpdateGroup](https://learn.microsoft.com/en-us/powershell/module/configurationmanager/get-cmsoftwareupdategroup?view=sccm-ps), [Get-CMTaskSequence](https://learn.microsoft.com/en-us/powershell/module/configurationmanager/get-cmtasksequence?view=sccm-ps).

Verification date: 29 December 2026. [Complete reference list](References.md).
