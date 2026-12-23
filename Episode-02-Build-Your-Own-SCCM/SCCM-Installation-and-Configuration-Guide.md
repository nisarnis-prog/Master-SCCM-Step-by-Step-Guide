# Build Your Own SCCM

**Step-by-Step Installation and Configuration Guide**

MASTER SCCM · Episode 02  
Prepared by Nisar Muhammad

## 01. Introduction and learning objectives
Build one standalone primary site on a single Hyper-V host. DC01 supplies Active Directory and DNS. CM01 hosts the site, database and lab site roles. Three Windows 11 VMs supply targets for discovery, client installation and collections. Familiarity with basic Windows administration, IPv4, DNS and virtual machines is assumed.

Follow the checks in order. A computer object discovered from AD is not yet a managed client. By the end, all three clients should be installed, assigned to LAB and present in a narrowly scoped collection. This is a documentation-verified design, with expected outcomes for you to validate as you build it.

## 02. Hardware requirements
Use a 64-bit host with hardware virtualization, SLAT, DEP and virtualization enabled in firmware. Run `systeminfo.exe` before enabling Hyper-V and verify the feature afterward. Microsoft publishes site-sizing guidance separately from OS and virtualization minimums. [Hyper-V host requirements](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements) · [Configuration Manager hardware sizing](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/recommended-hardware)

| System | vCPU | RAM | Disk plan |
|---|---|---|---|
| Physical host | 8 or more logical processors | 64 GB recommended | 1 TB SSD or NVMe recommended |
| DC01 | 2 | 4 GB | 80 GB OS |
| CM01 | 6–8 | 24 GB static | 120 GB OS plus 200 GB data |
| PC01–PC03 | 2 each | 4–6 GB each | 80 GB each dynamically allocated |

These are lab recommendations. Reserve host RAM and space for the real growth of dynamic disks, updates, SQL logs and checkpoints. On 32 GB, start with a single client VM at a time and keep CM01 at 24 GB if practical. Skip large WSUS product selections and avoid concurrent installation tasks. Never assume that a dynamic virtual disk consumes only its current footprint.

## 03. Software requirements and compatibility matrix
Pin the following versions before downloading any media. Record actual builds, file names and verification results in the worksheet. Keep packages separate so the SQL download cannot silently become a different major version.

| Component | Selected lab version | Gate and official reference |
|---|---|---|
| Host virtualization | Hyper-V on licensed Windows 11 Pro or Enterprise, or Windows Server 2022 | Enable role or feature on a supported OS. [Hyper-V requirements](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements) |
| DC01 and CM01 | Windows Server 2022 Standard Evaluation with Desktop Experience | Patch both VMs and verify supported site-system roles. [Supported site operating systems](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/supported-operating-systems-for-site-system-servers) |
| Configuration Manager | Current Branch 2509 Evaluation, standalone primary | Install from 2509 baseline media. [Download](https://www.microsoft.com/en-us/evalcenter/download-microsoft-endpoint-configuration-manager) · [Baseline table](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/updates) · [2509 checklist](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/checklist-for-installing-update-2509) |
| Site database engine | SQL Server 2022 x64 Enterprise Evaluation, default Database Engine instance | SQL 2022 RTM is the floor in the SQL matrix. Use serviced 16.x media and patch to CU28, build 16.0.4325.4, KB5125472, or a later applicable supported CU/security build after checking release notes. [SQL matrix](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-sql-server-versions) · [Build table](https://learn.microsoft.com/en-us/troubleshoot/sql/releases/sqlserver-2022/build-versions) |
| Site database | CM_LAB, compatibility level 150 | Use SQL_Latin1_General_CP1_CI_AS for both instance and database. Compatibility level 160 starts with Configuration Manager 2603. [SQL configuration](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/supported-configurations-for-sql-server) |
| SQL client components | ODBC Driver 18 x64, 18.4.1.1 or later supported build; SQL Server 2012 Native Client 11 SP4 or later TLS-1.2-capable build | Prefer validated ODBC 18.6.2.1 per release notes; avoid 18.7.1.1 for 2509. Use prerequisite media or Microsoft downloads. [Prerequisite checks](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/list-of-prerequisite-checks) · [Release notes](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/release-notes) |
| Client OS | Windows 11 Enterprise 24H2 Evaluation, x64 | Confirm the download is 24H2; Evaluation Center can change its offered release. Obtain version-specific entitled Microsoft media when needed; do not substitute silently. [Windows 11 support](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-windows-11) |
| Deployment kit | Windows ADK 10.1.26100.9457 plus corresponding Windows PE add-on | Same supported release family. WinPE binary version may be 10.1.26100.1 although the kit revision differs. [Support matrix](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-windows-adk) · [Downloads](https://learn.microsoft.com/en-us/windows-hardware/get-started/adk-install) |
| Updates infrastructure | WSUS role on Windows Server 2022, local WID and WSUS content volume | Prepare WSUS first; add SUP and synchronize through Configuration Manager after site setup. [SUP installation](https://learn.microsoft.com/en-us/intune/configmgr/sum/get-started/install-a-software-update-point) |

SQL Server 2025 support starts with Configuration Manager 2603. SQL Express is restricted to secondary sites in this context. Neither is part of this primary-site build. Microsoft describes the evaluation download as Enterprise Evaluation; its production Configuration Manager SQL support table names Standard and Enterprise. Treat Enterprise Evaluation as time-limited lab media and confirm the actual edition returned by SQL Setup. [SQL Evaluation](https://www.microsoft.com/en-us/evalcenter/evaluate-sql-server-2022) · [SQL editions and patch support](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-sql-server-versions)

## 04. Software Licensing and Evaluation
### Evaluation and training use
Use a disposable, isolated training lab. Track activation and expiry per VM and product. Evaluation terms do not grant perpetual rights or permission to run production workloads. Use official media and keep the applicable license terms with your worksheet.

| Product | Evaluation access and operating limits |
|---|---|
| Configuration Manager Current Branch | [Evaluation Center](https://www.microsoft.com/en-us/evalcenter/download-microsoft-endpoint-configuration-manager) supplies 2509 baseline media. Plan for 180 days using the [branch licensing documentation](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/learn-more-editions) and [product evaluation overview](https://www.microsoft.com/en-us/evalcenter/evaluate-microsoft-endpoint-configuration-manager). Microsoft's download landing page and evaluation-upgrade documentation list 360 days. Treat 180 days as the conservative planning limit. Record the installed expiration and follow the terms accompanying your media. [Evaluation conversion documentation](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/upgrade-an-evaluation-install-to-a-full-install) |
| SQL Server 2022 | [64-bit Evaluation ISO](https://www.microsoft.com/en-us/evalcenter/evaluate-sql-server-2022) supplies Enterprise Evaluation for 180 days. Restrict use to evaluation and perform any supported edition conversion before expiry when possible. |
| Windows Server 2022 | [Evaluation ISO](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-server-2022) is valid for 180 days. Activate over the internet within the first 10 days to avoid automatic shutdown. Use Desktop Experience for the walkthrough. |
| Windows 11 Enterprise | [Evaluation Center](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-11-enterprise) offers a 90-day evaluation. At expiry the evaluation may shut down hourly. Export lab artifacts and plan a clean install with entitled media if continuing. |
| Hyper-V | Use the role or feature included with an eligible host OS. There is no separate Hyper-V trial clock in this design. The host OS and each guest retain their own terms and expiry. [Host requirements](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements) |
| Microsoft Intune | Optional [Intune trial](https://learn.microsoft.com/en-us/intune/fundamentals/free-trial-sign-up) is 30 days under Microsoft's signup documentation. Check tenant eligibility and any billing or renewal terms shown during signup. The core on-premises build requires no Intune tenant. |
| Co-management | There is no separate lab installer or independent trial duration. Evaluation is bounded by the Configuration Manager and Intune rights in use and by relevant Windows and Microsoft Entra prerequisites. [Co-management prerequisites](https://learn.microsoft.com/en-us/intune/configmgr/comanage/overview) |

### Production licensing and conversion
- Configuration Manager. Obtain current branch rights under the applicable agreement or qualifying subscription/Software Assurance. Use Configuration Manager Setup > Perform site maintenance or reset this site > Upgrade the evaluation edition to a licensed edition and enter an entitled key. Check coverage for managed endpoints separately. Dedicated SQL use rights, where included, are limited to eligible Configuration Manager databases. Review the terms before adding unrelated workloads. [Licensing FAQ](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/product-and-licensing-faq) · [Upgrade options](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/upgrade-an-evaluation-install-to-a-full-install)
- SQL Server. License Enterprise or Standard as appropriate. Enterprise normally uses core licensing; Standard may be licensed per core or Server + CAL under eligible contracts. Use SQL Server Installation Center > Maintenance > Edition Upgrade if the source-to-target path and installation type are supported. Back up and test before switching. [SQL licensing guide](https://download.microsoft.com/download/9/3/d/93d32de6-f268-45ed-ba25-2f9a6756b6af/SQL_Server_2022_Licensing_guide.pdf) · [Edition-upgrade matrix](https://learn.microsoft.com/en-us/sql/database-engine/install-windows/supported-version-and-edition-upgrades-2022)
- Windows Server and Hyper-V. Apply host core licensing and access licenses as required by the applicable agreement. Virtualization rights depend on edition and licensing model. Guest operating systems still require valid rights. On a member server check `DISM /Online /Get-TargetEditions` and convert to an offered target with entitled media/key and Microsoft's procedure. An evaluation domain controller cannot be converted in place to retail. Introduce a licensed DC, transfer roles and retire the evaluation DC. [Server licensing](https://www.microsoft.com/en-us/licensing/product-licensing/windows-server) · [Conversion guide](https://learn.microsoft.com/en-us/windows-server/get-started/upgrade-conversion-options)
- Windows 11 Enterprise. Use a qualifying base OS and applicable Enterprise subscription or volume rights, including virtualization rights for your use case. Plan a clean install of licensed media for an evaluation client. Use Windows edition upgrade guidance only for a qualifying licensed starting edition. [Windows licensing](https://learn.microsoft.com/en-us/windows/whats-new/windows-licensing) · [Edition upgrade](https://learn.microsoft.com/en-us/windows/deployment/upgrade/windows-edition-upgrades)
- Intune and co-management. Purchase and assign appropriate Intune entitlements before the trial ends. Co-management requires supported Configuration Manager and Windows, eligible Microsoft Entra ID P1/P2, correct identity/enrollment setup and at least one Intune-licensed administrator for admin-center access. Eligible Configuration Manager customers can have limited co-management rights without individual Intune assignments for that scenario. Intune-only devices and additional services require separate entitlement review. [Intune licenses](https://learn.microsoft.com/en-us/intune/fundamentals/licensing) · [Co-management](https://learn.microsoft.com/en-us/intune/configmgr/comanage/overview) · [Product Terms](https://www.microsoft.com/licensing/terms/)

## 05. Complete lab architecture
![Build order and handoff checks](Diagrams/build-order.svg)
![Lab architecture](Diagrams/lab-architecture.svg)

| Node | Name or address | Purpose |
|---|---|---|
| Host | HYPERV01 | One physical host; LAB-Internal switch |
| Domain controller | DC01 / 192.168.56.10 | AD DS, DNS, corp.example.test |
| Site server | CM01 / 192.168.56.20 | LAB standalone primary, CM_LAB, MP, DP and SUP |
| Clients | PC01 .101, PC02 .102, PC03 .103 | Windows 11 Enterprise 24H2, LabClients OU |
| Lab subnet | 192.168.56.0/24 | DNS on all domain members points to 192.168.56.10 |

Use an isolated virtual network. If official media, activation, prerequisite downloads or WSUS require internet access, use a controlled NAT/proxy or other approved temporary egress with a documented default gateway. Keep clients on the lab DNS resolver and configure DNS forwarding where authorized. Verify the subnet does not overlap with a host VPN or LAN.


## 06. Hyper-V configuration and clean operating system installations
### Prepare the host and official ISO media
1. On the physical host, check virtualization in firmware and verify Hyper-V availability. On Windows 11 Pro or Enterprise open Turn Windows features on or off, select Hyper-V Platform and Management Tools, and restart. On Windows Server use Server Manager > Add Roles and Features > Hyper-V and include management tools. Use a local administrative identity.
2. Download the [Windows Server 2022 x64 ISO](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-server-2022) and the [Windows 11 Enterprise x64 evaluation ISO](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-11-enterprise) from Microsoft. Verify the actual client release against the matrix. If the current public download has changed, use eligible Microsoft-supplied version-specific media or the [Microsoft Evaluation Lab Kit](https://www.microsoft.com/en-us/evalcenter/evaluate-mem-evaluation-lab-kit) as a separate alternative. The kit provides prebuilt VMs and is a different path from the clean ISO installation below. Keep this guide’s manually built topology separate.
3. Compare `Get-FileHash -Algorithm SHA256` output with Microsoft's published value when supplied, and record the file name and hash. Store the ISO files outside the guest VHDX paths.
4. Hyper-V Manager > Virtual Switch Manager > New virtual network switch > Internal > Create Virtual Switch. Name it `LAB-Internal`. Internal gives host-to-VM and VM-to-VM connectivity. It does not provide internet access by itself. If using controlled NAT for updates and activation, reserve 192.168.56.1/24 on the host lab adapter, confirm no subnet overlap, and document the gateway. Leave guest gateway blank when no routed network exists.
5. New > Virtual Machine > Specify Name and Location > Generation 2 > Assign Memory > Configure Networking > Connect Virtual Hard Disk > Installation Options. Set the name and resources from chapter 2, select LAB-Internal, create a dedicated dynamically expanding VHDX, and choose Install an operating system from a bootable image file. After creating each VM, set the vCPU count in Settings > Processor. Reuse the steps below for each VM, keeping a separate VHDX.

### Verify host readiness and configure the internal adapter
1. On the host, open an elevated PowerShell window. Run `systeminfo.exe`. If Windows reports that a hypervisor is already detected, check Hyper-V Manager and run `Get-VMHost`. Otherwise check the Hyper-V requirements under System Information and enable virtualization in firmware if needed.
2. On Windows 11 Pro or Enterprise, the PowerShell equivalent to the Windows Features dialog is `Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All`. On Windows Server run `Install-WindowsFeature -Name Hyper-V -IncludeManagementTools`. Run only the command for your host and restart when prompted.
3. Create LAB-Internal once, using the GUI procedure above or `New-VMSwitch -Name 'LAB-Internal' -SwitchType Internal`. Verify that `Get-VMSwitch -Name 'LAB-Internal'` reports Internal and that all VM adapters are connected to it.
4. Select one networking mode. For an offline lab, use static guest addresses and leave the gateway blank. For activation, patching or update synchronization, use an approved NAT or proxy. The following NAT example applies only when the host has no conflicting 192.168.56.0/24 route or existing NAT configuration. Inspect `Get-NetRoute -AddressFamily IPv4` and `Get-NetNat` first. Use a different approved subnet consistently throughout the worksheet if this example overlaps. WinNAT does not provide DHCP.
5. On a suitable NAT host run these two commands once in elevated PowerShell. Set guest default gateway to 192.168.56.1. For domain members set DNS to DC01, then configure DC01 to forward external requests to an approved upstream DNS server.

```powershell
New-NetIPAddress -InterfaceAlias 'vEthernet (LAB-Internal)' -IPAddress 192.168.56.1 -PrefixLength 24
New-NetNat -Name 'SCCM-LAB-NAT' -InternalIPInterfaceAddressPrefix '192.168.56.0/24'
```

6. In each VM run `ncpa.cpl`, open the lab Ethernet adapter properties, select Internet Protocol Version 4 and enter the address, mask, gateway and preferred DNS for that VM. Leave alternative DNS blank in this single-DC topology. Do not configure a public resolver as fallback on domain clients.
7. On the host run `Get-VMNetworkAdapter -VMName DC01,CM01,PC01,PC02,PC03 | Select-Object VMName,SwitchName`. After the guests boot, run `ipconfig /all` in each and compare with the worksheet. When NAT is configured, verify outbound HTTPS with `Test-NetConnection www.microsoft.com -Port 443` from a guest with working DNS. No inbound port forwarding is needed. [Microsoft Hyper-V NAT setup](https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/user-guide/setup-nat-network)

**Build order.** You can install all five OS instances now. Stop before joining CM01 and the PCs until chapter 07 has created and verified the domain. Installing Windows and creating a domain are separate checkpoints.

### Install Windows Server 2022 on DC01
1. Create the Generation 2 VM `DC01` with 2 vCPU, 4 GB RAM and an 80 GB disk. Attach the Server 2022 ISO. In Settings > Firmware place DVD first for the initial boot. In Security retain Secure Boot with the Microsoft Windows template.
2. Select Connect > Start. Press a key when asked to boot from DVD. Choose language and keyboard, select Install now, then choose **Windows Server 2022 Standard Evaluation (Desktop Experience)**. Accept the applicable terms, choose Custom installation, select the blank virtual disk and proceed.
3. Allow the first restart to boot from the virtual disk. Set a unique local Administrator password, sign in, then eject the ISO or put the virtual disk first. In Server Manager > Local Server rename to DC01 and restart. Confirm time and time zone.
4. In Network Connections open the lab adapter IPv4 properties. Assign 192.168.56.10, prefix 24 (255.255.255.0), and the documented gateway only if the lab has routed egress. Use approved temporary name resolution for activation updates before role setup if necessary. Prepare DNS to point to DC01 for AD promotion as described in chapter 7.
5. Complete Microsoft evaluation activation and updates using approved egress. Check `winver`, `hostname`, `ipconfig /all` and `slmgr.vbs /xpr`. Expect Server 2022 Standard Evaluation, DC01, and .10. The machine is now ready for AD DS. It becomes the domain controller when you carry out chapter 7.

### Install Windows Server 2022 on CM01
1. Create `CM01` with 6–8 vCPU, 24 GB static RAM, a 120 GB boot disk and a separate data VHDX. Attach the same Server 2022 ISO, use Generation 2 with Microsoft Windows Secure Boot and start from the DVD.
2. In Windows Setup choose language, Install now and **Windows Server 2022 Standard Evaluation (Desktop Experience)**. Accept the terms and choose Custom. Select the intended boot disk by size. Leave the data disk untouched until Windows is installed.
3. Set a unique local Administrator password after the first reboot. Eject the ISO, sign in, rename CM01 and restart. In Disk Management initialize the separate lab data disk as GPT, create an NTFS volume and record the assigned drive letter; the example uses D:.
4. Assign 192.168.56.20/24 and the documented gateway if in use. After DC01 promotion, set preferred DNS to 192.168.56.10. Verify `Resolve-DnsName DC01.corp.example.test` before attempting the domain join. Complete updates and activate the evaluation via approved egress.
5. In System Properties > Computer Name > Change select Domain and type `corp.example.test`. Enter an identity delegated to join the lab computer, restart, and verify domain membership using `Test-ComputerSecureChannel`. Confirm `hostname` reports CM01 and forward lookup returns .20. If DC01 is not promoted yet, complete chapter 7 before joining CM01.

### Install Windows 11 Enterprise on PC01, PC02 and PC03
1. Create each VM separately as Generation 2 with 2 vCPU, 4–6 GB RAM and an 80 GB virtual disk. Connect LAB-Internal, attach the Microsoft Windows 11 x64 ISO and place the DVD first for initial boot.
2. In Hyper-V Settings > Security select Enable Secure Boot and the Microsoft Windows template. Under Encryption Support select Enable Trusted Platform Module. Choose Apply and confirm the VM is off when changing these settings.
3. Connect and boot the ISO. Choose language and keyboard, select Windows 11 installation, accept the evaluation terms and choose the Windows 11 Enterprise Evaluation edition when the media offers a selection. Install to the blank virtual disk. After reboot, remove the ISO and complete the supported out-of-box setup, including any required network/account steps through approved egress.
4. In Settings > System > About rename the VM to PC01, PC02 or PC03 and restart. Assign .101, .102 or .103 respectively with prefix 24 and the documented gateway if routed. When DC01 is ready set DNS to 192.168.56.10. Patch Windows and verify the evaluation status and actual client release with `winver` and `slmgr.vbs /xpr`.
5. Verify guest security using `Get-Tpm` and `Confirm-SecureBootUEFI` as administrator. Expect a present TPM and Secure Boot enabled. Check access to the domain DNS SRV record before joining.
6. Join the on-premises domain using System Properties > Computer Name > Change > Domain, then restart and verify `Test-ComputerSecureChannel`. Move the three computer objects into LabClients in AD Users and Computers. Sign in with a scoped domain account. Verify `Resolve-DnsName CM01.corp.example.test` and check that the device appears in the correct OU. Seeing the device in AD does not establish Configuration Manager client installation.

### Checkpoints and recovery
Use supported production checkpoints sparingly on workloads that support them. Keep role-aware backups for DC01 and SQL, avoid uncoordinated rollbacks, and remove checkpoints when the change window closes. Expected result: the five freshly installed VMs boot from their virtual disks, use the intended network, and are ready for or have completed the appropriate AD configuration. [Create VMs](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/create-a-virtual-machine-in-hyper-v) · [Generation 2 security](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/learn-more/generation-2-virtual-machine-security-settings-for-hyper-v) · [Checkpoints](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/checkpoints)


## 07. Active Directory and DNS
1. Assign DC01 192.168.56.10/24. Set its DNS client to itself. In Server Manager add Active Directory Domain Services and its management tools.
2. Select Promote this server to a domain controller, add a new forest and enter `corp.example.test`. Keep DNS selected and create a unique DSRM password stored outside this guide.
3. After restart, verify AD DS, AD-integrated DNS and SRV records. Create the LabClients OU and a distinct OU for lab servers if desired.
4. On CM01 and PC01–PC03 set DNS to 192.168.56.10. Join the domain with a delegated domain-join identity and restart. Move PC01–PC03 into LabClients.
5. Verify name resolution from CM01 and one client. Check the secure channel with `Test-ComputerSecureChannel` on a domain member.

```powershell
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.corp.example.test
Resolve-DnsName CM01.corp.example.test
Test-ComputerSecureChannel
```

Expected result: forward lookup resolves CM01 to .20 and PC01 to .101, and domain members locate DC01. Use appropriate DNS forwarders for internet names if egress is configured. [Install AD DS](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-)

### Promote and verify the first domain controller
1. On DC01 in Server Manager open Manage > Add Roles and Features. Choose Role-based or feature-based installation, select DC01, check Active Directory Domain Services, choose Add Features and finish Install.
2. Select the notification flag > Promote this server to a domain controller. Choose Add a new forest and enter corp.example.test. Accept the DNS server and Global Catalog selections. Use a unique DSRM password. Review the suggested CORP NetBIOS name and accept the default database, log and SYSVOL paths for this small lab.
3. Review the prerequisite check. A DNS delegation warning can be expected for a new isolated forest with no parent DNS delegation. Resolve actual configuration errors before Install. Let the server restart, then sign in with the lab domain administrator for initial setup only.
4. Open Tools > DNS. Under Forward Lookup Zones confirm corp.example.test and _msdcs.corp.example.test. Check that DC01 resolves to 192.168.56.10. If you configured NAT, open the DNS server Properties > Forwarders and add your approved upstream resolver. Keep domain members pointed only at DC01 for DNS.
5. Open Tools > Active Directory Users and Computers. Right-click corp.example.test > New > Organizational Unit; enter LabClients. Join CM01 and PC01–PC03 using the steps in chapter 06, restart each, and move the three client objects from Computers to LabClients.
6. Run the following on DC01 and from a domain member as appropriate. Expect the SRV query to return DC01, the host lookup to return .20, and the member secure-channel result to be True. If CM01 does not register, run `ipconfig /registerdns` on CM01 and check AD DNS before changing firewalls or attempting another join.

```powershell
Get-ADDomain | Select-Object DNSRoot,NetBIOSName
Get-ADDomainController -Identity DC01
Resolve-DnsName -Type SRV _ldap._tcp.dc._msdcs.corp.example.test -Server 192.168.56.10
Resolve-DnsName CM01.corp.example.test -Server 192.168.56.10
```

The first two commands use the AD module available on DC01. Run `Test-ComputerSecureChannel` only on a domain member, not on DC01.

## 08. SCCM server preparation
1. Patch CM01 and resolve pending restarts. Use a supported domain member server, with .NET Framework 4.8 and Windows servicing current.
2. In Server Manager add BITS, Remote Differential Compression and the IIS role services required by the management and distribution points. Include Windows Authentication, ASP.NET 4.x and IIS 6 management compatibility components where specified by role. Check the Microsoft role list for the exact feature inventory. Add WSUS as described in chapter 12.
3. Install the SQL clients in the matrix. Confirm the ODBC x64 build, SQL Native Client 11 SP4 or later TLS-1.2-capable build, and the VC++ Redistributable requirements. [ODBC download](https://learn.microsoft.com/en-us/sql/connect/odbc/download-odbc-driver-for-sql-server) · [Native Client TLS guidance](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/security/enable-tls-1-2-server) Allow Configuration Manager Setup to stage its prescribed components.
4. Assign temporary setup rights. For a local SQL deployment, the setup identity needs local administrator and SQL sysadmin during setup, plus permissions to install the site. CM01$ is the computer identity used in AD publishing. The client push identity is separate and has local administrator rights on selected client VMs only.
5. Apply scoped firewall rules using Microsoft’s port tables. Verify SQL TCP 1433 for this default static setup and SMS Provider/client-push RPC and SMB requirements only where needed. Use HTTPS or enhanced HTTP according to site configuration. Keep domain firewalls enabled.
6. Run prerequisite checks using the 2509 media and remediate blocking failures. Review warnings individually and document each disposition.

Expected result: OS roles, SQL clients, DNS and connectivity meet the named roles’ prerequisites. [Site-system prerequisites](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/site-and-site-system-prerequisites) · [Ports](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/ports) · [Prerequisite checker](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/prerequisite-checker)

### Record the Windows Server feature set and perform preflight checks
1. On CM01 add roles through Server Manager > Manage > Add Roles and Features. For an IIS-based MP and DP, select Web Server (IIS) and use Microsoft’s role prerequisite list to select the required services. Check Common HTTP Features (Default Document and Static Content), Application Development (ASP.NET 4.x, .NET Extensibility 4.x, ISAPI Extensions and Filters), Security (Windows Authentication and Request Filtering), and IIS 6 Management Compatibility where required. Add BITS and Remote Differential Compression under Features. Keep the WID/WSUS role installation separate in chapter 12.
2. Before proceeding verify that CM01 is a domain member, time is synchronized, no reboot is pending, and the role services are installed. Record what is already present rather than reinstalling blindly. The following read-only checks enumerate the relevant feature families.

```powershell
Get-WindowsFeature Web-*,BITS,RDC,NET-Framework-45-Core |
  Where-Object Installed | Select-Object Name,DisplayName
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' |
  Select-Object Release
Get-OdbcDriver -Name 'ODBC Driver 18 for SQL Server' -Platform '64-bit'
```

3. From CM01 verify DNS and SQL TCP. Open Windows Defender Firewall with Advanced Security to scope any inbound exception to the correct lab source and profile. Do not open SQL to the internet or enable SMB/RPC on all networks. Check the official port table against the site roles rather than applying a generic port list.
4. Before using a push identity, add it to local Administrators on the pilot client only, using Computer Management > Local Users and Groups > Groups. After validation, grant it access only to other intended lab clients and remove temporary permissions when no longer required.

## 09. SQL Server 2022 installation
1. Mount the official SQL Server 2022 x64 Evaluation ISO on CM01. Open SQL Server Installation Center > Installation > New SQL Server stand-alone installation. Choose Evaluation and install Database Engine Services. Use the default instance `MSSQLSERVER`.
2. Record the service identity configured by SQL Setup. Use Windows authentication and add a distinct approved administrator. In Server Configuration > Collation select `SQL_Latin1_General_CP1_CI_AS` before installation.
3. Put data, logs and backups on planned volumes, separate where practical. Configure SQL TCP/IP in SQL Server Configuration Manager with static TCP 1433 for this lab. Restart the engine after changing network settings and verify authentication and firewall scope.
4. Apply SQL Server 2022 CU28 (KB5125472, 16.0.4325.4) or a later applicable supported servicing build. Check the installed update branch rather than comparing GDR and CU build numbers as if they were interchangeable.
5. Configure memory. Microsoft recommends 50–80% of available addressable memory for a co-located instance and at least 8 GB reserved for primary-site SQL. On a static 24 GB VM, use 8,192 MB minimum and 12,288 MB maximum as a lab starting point. Monitor OS and site headroom and reassess for any different VM size. The SQL max setting does not cap every allocation.
6. Install SSMS from Microsoft if desired. Connect to the default instance with Windows authentication and verify the edition, engine build and instance collation. Do not pre-create CM_LAB. Configuration Manager Setup creates it.
7. After site setup, verify the site database has collation `SQL_Latin1_General_CP1_CI_AS` and compatibility level 150. If an existing lab database is at a different level, stop and follow Microsoft’s compatibility procedure with a backup and change approval before modifying it.

```sql
SELECT SERVERPROPERTY('Edition') AS Edition,
       SERVERPROPERTY('ProductVersion') AS EngineBuild,
       SERVERPROPERTY('Collation') AS InstanceCollation;
SELECT name, compatibility_level, collation_name
FROM sys.databases WHERE name = N'CM_LAB';
SELECT name, value_in_use FROM sys.configurations
WHERE name IN ('min server memory (MB)', 'max server memory (MB)');
```

No primary installation log or SQL build output was available to establish the cause of the earlier implementation problem. Avoid the documented traps by checking edition, major version, CU, collation, drivers and the distinct database compatibility level before retrying. SQL 2025 and compatibility level 160 are outside the 2509 design. [SQL configuration](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/supported-configurations-for-sql-server) · [SQL builds](https://learn.microsoft.com/en-us/troubleshoot/sql/releases/sqlserver-2022/build-versions) · [SSMS download](https://learn.microsoft.com/en-us/ssms/install/install)

### Verify the installer selections and SQL listening port
1. On the Setup Feature Selection page select Database Engine Services. Leave unrelated services unselected for this lab. On Instance Configuration choose Default instance; confirm the service name is MSSQLSERVER. On Server Configuration keep the documented service identity and inspect the Collation tab. On Database Engine Configuration choose Windows authentication and add the designated SQL administrator.
2. In SQL Server Configuration Manager go to SQL Server Network Configuration > Protocols for MSSQLSERVER. Enable TCP/IP. Open TCP/IP Properties > IP Addresses. For this static-port default instance, remove any dynamic port value under IPAll and set TCP Port to 1433. Apply and restart SQL Server (MSSQLSERVER) from SQL Server Services.
3. Use SSMS to connect explicitly to `tcp:CM01.corp.example.test,1433` with Windows Authentication. Use certificate trust consistent with your lab plan. Investigate TLS or certificate-name errors instead of disabling validation fleet-wide.
4. In SSMS Object Explorer right-click the server > Properties > Memory. Set Minimum server memory to 8192 MB and Maximum server memory to 12288 MB, then run the read-only validation queries above. Record both results. Confirm TCP reachability separately using `Test-NetConnection CM01.corp.example.test -Port 1433`.
5. After site install confirm the query returns exactly CM_LAB with compatibility 150. If engine version reports 17.x, you installed SQL Server 2025. If engine version begins 16.x but database compatibility shows 160, those are two different settings. Resolve with the 2509 support matrix before moving on.

## 10. Active Directory publishing preparation
1. Decide whether to publish site data to AD. Schema extension is optional for site installation. If using publishing, obtain forest-level change approval and use the documented extension process with qualified Schema Admin rights and replication health verified.
2. Run the media’s documented schema extension method. Inspect `ExtADSch.log` on the root of the system drive. Do not re-extend a forest already extended for Configuration Manager without a valid reason.
3. In ADSI Edit connect to the default naming context. Under CN=System create a container named System Management if it does not exist.
4. Grant `CORP\CM01$` Full Control on the System Management container and its descendants. In Advanced Security verify the scope is This object and all descendant objects. Do not grant domain-wide Full Control.
5. After site installation configure publishing for the forest/site and verify the resulting objects and `hman.log`.

Expected result: the intended computer account can publish only to the scoped container. [Publishing and schema guidance](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/network/extend-the-active-directory-schema)

## 11. Windows ADK and Windows PE
1. Download ADK 10.1.26100.9457 and the corresponding Windows PE add-on from the same listed release. Check the 2509 support matrix before installing.
2. Install the ADK first and select Deployment Tools and User State Migration Tool for this lab. Then run the separate WinPE installer and select Windows Preinstallation Environment.
3. Verify the installed products and reboot if required. Confirm default boot image availability after primary site setup. The kit supports OS deployment preparation; actual imaging is reserved for the next episode.
4. When servicing the kits later, keep the pair supported, review the release notes, update boot images according to Microsoft documentation and redistribute only after a pilot.

Expected result: both the supported deployment kit and matching WinPE add-on are present. [ADK downloads](https://learn.microsoft.com/en-us/windows-hardware/get-started/adk-install) · [Configuration Manager ADK matrix](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-windows-adk)

## 12. WSUS installation
1. Add Windows Server Update Services in Server Manager. Choose WSUS Services and WID Connectivity for the local-WID design. Keep WID distinct from CM_LAB and do not use both database paths.
2. Set content storage to a suitable volume and directory such as `D:\WSUS`. Run Launch Post-Installation tasks and confirm successful completion.
3. Verify WSUS service health and the selected WSUS web ports, commonly 8530/8531. Confirm egress and TLS trust as required. Skip independent approvals and scheduling in the WSUS console when Configuration Manager owns synchronization.
4. Complete Configuration Manager setup before adding the Software Update Point. Control products, classifications, languages and schedules through Configuration Manager.

Expected result: WSUS is initialized and reachable. The SUP and first synchronization are still pending. [Install WSUS](https://learn.microsoft.com/en-us/windows-server/administration/windows-server-update-services/deploy/1-install-the-wsus-server-role) · [Configure SUP](https://learn.microsoft.com/en-us/intune/configmgr/sum/get-started/install-a-software-update-point)

## 13. Configuration Manager installation
1. Download and extract the official Configuration Manager 2509 baseline to a local staging folder on CM01. Verify the media is 2509. Do not seed a new hierarchy from an existing site's CD.Latest folder.
2. Run `SMSSETUP\BIN\X64\Setupdl.exe` from the installation media for offline prerequisites if direct download from Setup is not permitted. Use controlled egress and copy the completed folder to CM01.
3. From the baseline media, start `SMSSETUP\BIN\X64\Setup.exe`. Select Install a Configuration Manager primary site. Choose the evaluation option and accept the applicable terms.
4. On Prerequisite Downloads, select the approved download or previously downloaded files path. Choose the required server and client languages.
5. Under Site and Installation Settings, set Site Code `LAB`, Site Name `SCCM Training Lab` and the planned installation directory. Select Install the primary site as a stand-alone site and confirm.
6. Enter `CM01.corp.example.test` as the SQL Server name and leave the instance field blank for the default instance. Verify database name `CM_LAB` and the SQL data/log path selections. Keep the initial SMS Provider on CM01.
7. Select client communication settings that match your certificate design. Configure enhanced HTTP where supported for the isolated lab or PKI HTTPS when prerequisites have been provisioned. Review the MP/DP options and record which roles Setup will install.
8. On Prerequisite Check, fix errors and review warnings before Begin Install. Follow ConfigMgrPrereq.log and ConfigMgrSetup.log at the root of the system drive. Do not bypass blocking checks.
9. After Core setup complete, open the console and verify LAB, roles and site database. Apply relevant 2509 hotfixes through Administration > Updates and Servicing after checking their requirements.

Expected result: LAB is a functioning standalone primary site. [Setup workflow](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/setup-wizard-central-primary) · [2509 checklist](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/checklist-for-installing-update-2509) · [Enhanced HTTP](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/enhanced-http)

### Run the readiness check before committing the installation
1. In File Explorer open the extracted 2509 baseline media. Confirm the path contains `SMSSETUP\BIN\X64\prereqchk.exe`. Run it elevated with `/LOCAL` for an initial local check. Setup will run prerequisite checks again using the actual site choices. Save the results from `C:\ConfigMgrPrereq.log`.
2. In the setup wizard, verify the primary-site path and confirm the standalone option. For the co-located design, verify SQL FQDN CM01.corp.example.test, default instance, site database CM_LAB and local SMS Provider before the summary. Do not add a central administration site.
3. On the prerequisite results page resolve errors first. If an earlier reboot or driver update is required, finish it, restart and rerun checks. Review warning text and record why proceeding is appropriate. After Core setup complete, verify the site appears in Administration > Site Configuration > Sites and records LAB and the expected version.
4. For enhanced HTTP, follow Microsoft’s setup and configuration sequence. In the console open Administration > Site Configuration > Sites, select LAB > Properties > Communication Security. Select the supported HTTPS or HTTP mode and enable Use Configuration Manager-generated certificates for HTTP site systems where applicable. Verify role configuration and certificate provisioning before client deployment. For PKI HTTPS, provision and validate certificates and trust first.

## 14. Configuration Manager Console
Connect the console to CM01. In Assets and Compliance review Devices and Device Collections. Software Library is for applications, software updates and operating systems. Monitoring shows deployments, distribution and site/component status. Administration contains Sites, Servers and Site System Roles, Discovery Methods, Boundaries and Boundary Groups.

Open Monitoring > System Status > Site Status and Component Status. Investigate persistent errors, not just transient startup messages. Verify the site build and console version against 2509. Treat status messages and logs as evidence of completion. [Console navigation](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/admin-console)

## 15. Site System Roles
![Management Point, Distribution Point and Software Update Point flows](Diagrams/site-role-flows.svg)

1. Management Point. In Administration > Site Configuration > Servers and Site System Roles, select CM01. If Setup installed the MP, verify it instead of adding it again. Otherwise use Add Site System Roles and configure the communication mode to match the site. Validate `mpcontrol.log`. Clients register, request policy and submit status through the management plane.
2. Distribution Point. Verify the DP or add it to CM01 through the same wizard. Select appropriate drives and settings. Track content status in Monitoring > Distribution Status and use `distmgr.log` for distribution errors. Package bytes flow from distributions sources rather than from the MP policy channel.
3. Software Update Point. On CM01 add Software update point after WSUS is ready. Use the matching WSUS ports; set Microsoft Update as the upstream source for this single site. Select narrowly scoped classifications, products such as Windows 11, and languages. Trigger synchronization in Software Library > Software Updates. Verify `WCM.log` and `wsyncmgr.log`. Client scans use update metadata; update binaries are a separate content path.

Expected result: each role is healthy and responsible for a distinct workflow. [Site system roles](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/install-site-system-roles) · [SUP](https://learn.microsoft.com/en-us/intune/configmgr/sum/get-started/install-a-software-update-point)

### Verify roles with observable results
1. **MP.** Administration > Site Configuration > Servers and Site System Roles > CM01. In Site System Roles select Management point and check its properties against the site communication plan. In Monitoring > System Status > Component Status filter for SMS_MP_CONTROL_MANAGER, then check mpcontrol.log. Confirm healthy endpoints and a successful policy request after a pilot client registers.
2. **DP.** From CM01 open the Distribution point role properties. Verify drive and space planning and avoid PXE in this phase. After the role is installed, create a lab-only folder such as `D:\SCCMSource\DP-Test` containing a plain text file. Share it read-only for the site server’s required access. Open Software Library > Application Management > Packages > Create Package. Set the name to DP Test, select This package contains source files, enter the permitted UNC source path, and select Do not create a program. Finish, right-click DP Test > Distribute Content, and add CM01 as the distribution point. Inspect Monitoring > Distribution Status > Content Status. There is no deployment to target clients in this check. Expect Success on CM01. A DP role listing alone does not verify content distribution.
3. **SUP.** Run Add Site System Roles on CM01, select Software update point, match WSUS ports and choose Microsoft Update for the first site. On LAB open Configure Site Components > Software Update Point. Check synchronization source, classifications, products and languages. For a first pass use a narrow test scope such as Windows 11 and Security Updates. Then open Software Library > Software Updates > All Software Updates and choose Synchronize Software Updates. Verify the completion message in wsyncmgr.log before assessing client scan status. Use WUAHandler.log on the pilot client to diagnose scanning separately from download or deployment.
4. Record the role name, host, settings, log timestamp and observed result. An initial WSUS sync can take time. Do not initiate a production update deployment to test synchronization.

## 16. Active Directory System Discovery
1. Navigate to Administration > Hierarchy Configuration > Discovery Methods. Open Active Directory System Discovery and enable it.
2. Add `LDAP://OU=LabClients,DC=corp,DC=example,DC=test`. Use the site server account if it can read this OU, or an approved delegated read-only account.
3. Set an appropriate polling schedule and consider delta discovery. Run Full Discovery Now for the initial check.
4. In Assets and Compliance > Devices verify PC01–PC03 appear. Check `adsysdis.log` if computer names or IP addresses are missing. At this stage the devices can still report Client No.

Expected result: three discovered computer records. Discovery creates records rather than installing software. [Configure discovery](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/configure-discovery-methods)

## 17. Boundaries and Boundary Groups
1. Under Administration > Hierarchy Configuration > Boundaries choose Create Boundary. Set Type to IP address range and enter 192.168.56.101 through 192.168.56.103.
2. Create a boundary group named `LAB Clients`; on General add the range. Under References enable Use this boundary group for site assignment, select LAB and add CM01 as the lab site system reference.
3. Verify each client’s actual address belongs to the range. Document any overlap and avoid overlapping assignment across sites. Do not use a boundary group as a deployment target; use a device collection.
4. After client install inspect `ClientLocation.log` and `LocationServices.log` for assignment and service-location behavior.

Expected result: clients in the example range can find the intended LAB site and configured site systems. [Boundary group procedures](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/boundary-group-procedures)

## 18. SCCM Client Deployment
1. Select a domain identity with administrative access on PC01–PC03 only. Scope SMB and RPC connectivity from CM01 to the clients using Microsoft’s port table. Check DNS and administrative shares with approved credentials. Keep NTLM fallback disabled if the lab supports Kerberos and the chosen workflow.
2. Under Administration > Site Configuration > Sites, select LAB and open Client Installation Settings > Client Push Installation. On Accounts add the dedicated push account. Leave automatic site-wide push disabled for the first run.
3. In Assets and Compliance > Devices select PC01. Choose Install Client and confirm the site assignment options. Wait for success before repeating for PC02 and PC03.
4. On CM01 check `ccm.log`; on PC01 inspect `%windir%\ccmsetup\Logs\ccmsetup.log`. Client push runs setup in the background. Verify SMS Agent Host (`CcmExec`), the Configuration Manager Control Panel applet, LAB assignment, registration evidence and Client Yes after console refresh.
5. For a manual lab test, launch as local administrator on the target using the site client source. Use site-specific HTTPS or certificate parameters when your chosen mode needs them.

```powershell
& '\\CM01\SMS_LAB\Client\ccmsetup.exe' /mp:CM01.corp.example.test SMSSITECODE=LAB
Get-Service CcmExec
```

Use software update-based, Group Policy, or imaging task-sequence client deployment only when their prerequisites and organizational controls fit. Client presence, assignment and communication are separate validation steps. [Deploy Windows clients](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/deploy/deploy-clients-to-windows-computers) · [Client prerequisites](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/deploy/prerequisites-for-deploying-clients-to-windows-computers) · [Logs](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/log-files)

### Verify the first client before repeating
1. Verify PC01 resolves CM01, is domain joined and is within the planned IP range. CM01 should resolve PC01 and reach its scoped SMB endpoint. From CM01 run `Test-NetConnection PC01.corp.example.test -Port 445`. Check documented RPC requirements separately, as a passing SMB probe alone is insufficient.
2. After initiating push for PC01, open ccm.log on CM01 and locate the request for PC01 by hostname and timestamp. Then on PC01 open ccmsetup.log. If the log does not exist, focus on push access and connectivity before trying a different installer.
3. On PC01 confirm CcmExec is Running. Open Control Panel > Configuration Manager and verify LAB. Review ClientIDManagerStartup.log for registration and LocationServices.log for the selected MP. In the console refresh Assets and Compliance > Devices and confirm Client Yes on PC01. Allow time for discovery data and health status to converge.
4. Repeat separately for PC02 and PC03. Add only verified clients to the pilot collection. If manual installation is used, run the documented command on the target, not on CM01, and use the same verification sequence.

## 19. Device Collections
1. Under Assets and Compliance > Device Collections choose Create Device Collection. Name it `Windows 11 Lab Clients`, with All Systems as the limiting collection for this isolated lab.
2. Add a Direct Rule, search for PC01–PC03 and select the exact resources. Complete the wizard and update membership when needed.
3. For an alternative, use a query matched to the lab OU or a tightly controlled naming attribute. Preview and verify members. A query affects future devices when membership reevaluates.
4. Verify exactly three members with Client Yes; exclude DC01 and CM01. Validate membership before any deployment, especially required deployments.

Expected result: the collection contains the intended computers only. [Create collections](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/collections/create-collections)

## 20. Complete lab validation
- DC01 authenticates lab users and resolves the site server and all three client names.
- CM01 can connect to the SQL default instance. Verify x64 Enterprise Evaluation, SQL 2022 build, collation and CM_LAB compatibility level 150.
- LAB is a standalone healthy primary site. Management Point, Distribution Point and Software Update Point roles are installed or documented with a specific deferred action.
- Each device is discovered, inside the IP boundary and assigned to LAB. Check client registration and policy communications.
- Windows 11 Lab Clients contains the expected PC01–PC03 members and no servers.
- First SUP synchronization completes or has a recorded blocker. Confirm update scanning separately from distribution.
- Record date, observed values and pass/fail for every item. An expected result in this guide is not evidence that your lab has passed.

### Record evidence for the final handoff
1. Complete the post-installation worksheet with timestamped results. Capture the site build, SQL query output, role state, and each client name, address, assigned site and client status.
2. Run a policy retrieval action on PC01 from the Configuration Manager client applet and check subsequent policy activity. Check Content Status for the DP pilot package and separate the successful SUP sync from the client scan result.
3. If any check fails, record one change at a time, reference the troubleshooting table and repeat the original check. A successful ping, a discovered device, a role listed in the console and a successful deployment are different states.

## 21. Troubleshooting handbook
| Symptom | Likely cause and diagnostic | Log and location | Correction and expected result |
|---|---|---|---|
| Setup blocks on SQL | Wrong version, edition, driver, collation or inaccessible port; query actual installed engine | ConfigMgrPrereq.log at system-drive root on CM01 | Restore the matrix values and rerun the check. Blocking SQL rules clear. |
| Core site setup fails | SQL connectivity, permissions, download or pending restart | ConfigMgrSetup.log at system-drive root | Fix the first reported prerequisite or setup failure and use supported Setup recovery. Site completes. |
| Devices absent | Wrong LDAP container, permission or DNS | adsysdis.log in CM01 site Logs folder | Validate OU and DNS, rerun discovery. Three records appear. |
| MP unhealthy | IIS, certificates, connectivity or service failure | mpcontrol.log in CM01 site Logs folder | Correct IIS bindings, certificates and site communication mode. Health checks succeed. |
| Client push stalls | Access denied, SMB/RPC blocked or name resolution | ccm.log in CM01 site Logs folder | Verify scoped local admin, firewall and DNS. Push reaches target. |
| ccmsetup fails | Source, certificate, network or MSI error | ccmsetup.log under %windir%\ccmsetup\Logs | Resolve the error and retry the pilot target. Setup exits successfully. |
| Client has no site or service location | Incorrect boundary, group, references or certificate | ClientLocation.log and LocationServices.log under %windir%\CCM\Logs | Correct IP range and site references. Client locates LAB and appropriate services. |
| Client installed but not registered | Assignment, connectivity, certificate or identity failure | ClientIDManagerStartup.log under %windir%\CCM\Logs | Verify site, identity and certificate trust. Client registers. |
| SUP configuration fails | WSUS port, TLS, proxy or post-installation state | WCM.log in CM01 site Logs folder | Align WSUS and SUP settings. Site recognizes SUP. |
| Update sync fails | Upstream egress, TLS or product configuration | wsyncmgr.log in CM01 site Logs folder | Verify upstream, ports and classifications. Synchronization completes. |
| DP content fails | Share rights, source accessibility or capacity | distmgr.log in CM01 site Logs folder | Correct source and space, redistribute only impacted content. Status turns successful. |

A site's Logs folder is normally below the Configuration Manager installation directory. Verify actual paths and roles in your installation. Read log identifiers and timestamps as a chain, starting with the first failure. [Official log reference](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/log-files)

## 22. Production environment considerations
Use entitled media and licenses, separate administrative roles, use managed service accounts where documented, and adopt role-based administration. Apply segmentation and scoped firewall rules. Plan PKI HTTPS or supported enhanced HTTP based on organizational requirements and security review.

Use separate maintenance windows, monitor SQL memory and workload, size disk and distribution capacity, and follow site backup and recovery guidance. Test restore and pilot deployment rings before production use. Document patch maintenance and site recovery media. Multi-site topology, high availability, internet-based management and CMG design are beyond this introductory lab. [Backup and recovery](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/backup-and-recovery) · [Sizing](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/recommended-hardware)

## 23. What's next?
SCCM Practical Implementation will use the prepared site to deploy applications, manage Windows patches, deploy an operating system and monitor or troubleshoot the results. Stop after validation here. Save the worksheet and use a limited pilot collection in the next episode.

## Appendix A. Lab configuration worksheet
| Item | Planned | Observed |
|---|---|---|
| Host | HYPERV01 / Hyper-V | |
| Virtual switch | LAB-Internal | |
| Domain / client OU | corp.example.test / LabClients | |
| DC01 | 192.168.56.10 | |
| CM01 | 192.168.56.20 | |
| PC01 / PC02 / PC03 | 192.168.56.101–103 | |
| Site / name | LAB / SCCM Training Lab | |
| Instance / site database | MSSQLSERVER / CM_LAB | |
| SQL build and collation | 16.0.4325.4 or later supported CU build / SQL_Latin1_General_CP1_CI_AS | |
| Site database compatibility | 150 | |
| ODBC / Native Client | x64 18.6.2.1 / SQL Native Client 11 (TLS 1.2) | |
| Kit | ADK 10.1.26100.9457 and corresponding PE add-on | |
| CM01 RAM / SQL min and max | 24 GB / 8192 MB and 12288 MB | |
| WSUS / SUP | WID / ports and upstream recorded | |
| Evaluation expiry | Record separately for each server, client, SQL, site, and optional Intune tenant | |

Record OS and media builds, patch KBs, permissions scope, egress method, and links to validation evidence. Keep secrets outside this worksheet.

## Appendix B. Installation checklist
- [ ] Verify host virtualization, resources, isolation and official software media.
- [ ] Record evaluation terms, activation and expiry dates.
- [ ] Create the virtual switch, Generation 2 VMs and Windows 11 security settings.
- [ ] Configure DC01, DNS, OU and domain membership.
- [ ] Patch CM01, add role dependencies and install the approved SQL and driver versions.
- [ ] Validate SQL edition, build, instance collation, authentication, static port and memory.
- [ ] Decide whether to extend schema and publish. Scope CM01 permissions.
- [ ] Install the selected ADK, then corresponding Windows PE.
- [ ] Add WSUS and complete post-installation tasks.
- [ ] Run 2509 prerequisite checks and clear errors.
- [ ] Install standalone primary LAB; review setup logs.
- [ ] Configure and verify MP, DP and SUP as appropriate.

## Appendix C. Post-installation validation worksheet
| Check | Evidence | Pass / fail |
|---|---|---|
| Domain and DNS | DC01 SRV and host records, secure channel | |
| SQL and site database | Engine edition/build, collation, CM_LAB level 150 | |
| Site status | LAB, 2509 baseline, console and component status | |
| MP | mpcontrol.log and client policy retrieval | |
| DP | Distribution Status and distmgr.log | |
| SUP | WCM.log and wsyncmgr.log | |
| Discovery | adsysdis.log and three device records | |
| Assignment | Boundary range and LAB references | |
| Client install | ccmsetup.log, CcmExec, Client Yes | |
| Registration | ClientIDManagerStartup.log and LAB assignment | |
| Collection | PC01–PC03 only | |

Document failed checks with timestamp, remediation and retest result.

## Appendix D. Interview questions and answers
1. **What is a standalone primary site?** A primary site with no parent central administration site.
2. **Which source installs the first site?** A full supported baseline, here Configuration Manager 2509.
3. **Can CD.Latest seed the new hierarchy?** No. Use the baseline for the initial site.
4. **Why pin SQL Server 2022?** It is in the supported matrix for 2509. SQL Server 2025 support begins at 2603.
5. **Can Express host LAB?** No. Express is limited to secondary-site use in this context.
6. **Is Evaluation a perpetual license?** No. It is a time-limited evaluation.
7. **Which SQL architecture is required?** 64-bit Database Engine.
8. **What collation should Setup see?** SQL_Latin1_General_CP1_CI_AS on the instance and site database.
9. **Which compatibility level is recommended?** 150 for SQL Server 2022 with Configuration Manager 2509.
10. **Is database level the same as engine version?** No. The 16.x engine can host databases running level 150.
11. **What are the SQL memory starting values?** For the 24 GB co-located lab, 8192 MB minimum and 12288 MB maximum, then monitor.
12. **When is CM_LAB created?** During Configuration Manager site setup.
13. **What does ODBC do?** It provides the SQL connection driver required by Setup and the site.
14. **Which two boot settings matter for Windows 11 VMs?** Secure Boot and virtual TPM on Generation 2.
15. **Why should clients use DC01 DNS?** They need the AD DNS records to locate and use Windows domain services.
16. **Does site installation require schema extension?** No. It is optional for site setup and relevant to AD publishing.
17. **What account needs publishing permissions?** CM01$ on System Management and its descendants.
18. **Why install WinPE separately?** It is distributed as an add-on to the ADK.
19. **Does WSUS post-installation configure SUP?** No. SUP is configured in Configuration Manager after the site is installed.
20. **What does the Management Point provide?** Client policy, registration and status communication.
21. **What does the Distribution Point provide?** Deployment content.
22. **Does SUP supply all update binaries?** No. SUP coordinates WSUS metadata and clients scan using that source; binaries have a separate distribution path.
23. **What does Active Directory System Discovery create?** Resource records for computers in selected AD locations.
24. **Does discovery install clients?** No. Install the client with a separate deployment method.
25. **What describes the network location?** A boundary, here an explicit IP address range.
26. **What handles assignment and service references?** The boundary group.
27. **Why avoid Domain Admin for client push?** Scoped local administrator rights on the intended target computers are sufficient.
28. **Where is client push tracked on CM01?** ccm.log in the site Logs folder.
29. **Where is local setup tracked?** ccmsetup.log in the Windows ccmsetup Logs folder.
30. **What does CcmExec indicate?** SMS Agent Host is installed; verify assignment and registration separately.
31. **Why use a limiting collection?** It bounds membership and controls what a direct or query membership can include.
32. **How do you pilot a deployment safely?** Verify direct membership, exclude servers, and target a small monitored test collection.
33. **Where do prerequisite and site setup errors go?** ConfigMgrPrereq.log and ConfigMgrSetup.log at the system-drive root.
34. **Can you convert an evaluation domain controller in place?** Microsoft documents migration to a licensed DC rather than direct retail conversion.
35. **Is Intune required for this lab?** No. It is optional for a separately eligible co-management exercise.

## Appendix E. Glossary
- **Baseline media.** Full Configuration Manager installation media used to create a new hierarchy.
- **Standalone primary site.** A primary site with no central administration site.
- **CM_LAB.** The database created by Setup for site code LAB.
- **Compatibility level.** A database-level engine behavior setting independent of major SQL version.
- **AD DS and DNS.** Directory services and the name resolution used by the domain.
- **SMS Provider.** The management interface used by the console to read and administer site data.
- **MP, DP and SUP.** The site roles for client policy and status, deployment content, and update metadata synchronization respectively.
- **Boundary group.** Logical grouping of network locations for site assignment and site resource lookup.
- **Device collection.** A selected group of device records for policy or deployment targeting.
- **WinPE.** The minimal boot environment used in operating system deployment.

## Appendix F. Official Microsoft references
- [Hyper — host hardware requirements](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/host-hardware-requirements)
- [Sizing — recommended hardware](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/recommended-hardware)
- [Serveros — supported operating systems for site system servers](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/supported-operating-systems-for-site-system-servers)
- [Cmeval — download microsoft endpoint configuration manager](https://www.microsoft.com/en-us/evalcenter/download-microsoft-endpoint-configuration-manager)
- [Cmevaloverview — evaluate microsoft endpoint configuration manager](https://www.microsoft.com/en-us/evalcenter/evaluate-microsoft-endpoint-configuration-manager)
- [Baseline — updates](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/updates)
- [Cm2509 — checklist for installing update 2509](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/checklist-for-installing-update-2509)
- [Sqlsupport — support for sql server versions](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-sql-server-versions)
- [Sqlbuild — build versions](https://learn.microsoft.com/en-us/troubleshoot/sql/releases/sqlserver-2022/build-versions)
- [Sqlconfig — supported configurations for sql server](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/supported-configurations-for-sql-server)
- [Prereq — list of prerequisite checks](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/list-of-prerequisite-checks)
- [Cmrelease — release notes](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/release-notes)
- [Win11support — support for windows 11](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-windows-11)
- [Adksupport — support for windows adk](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/support-for-windows-adk)
- [Adk — adk install](https://learn.microsoft.com/en-us/windows-hardware/get-started/adk-install)
- [Sup — install a software update point](https://learn.microsoft.com/en-us/intune/configmgr/sum/get-started/install-a-software-update-point)
- [Sqleval — evaluate sql server 2022](https://www.microsoft.com/en-us/evalcenter/evaluate-sql-server-2022)
- [Wseval — evaluate windows server 2022](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-server-2022)
- [Wineval — evaluate windows 11 enterprise](https://www.microsoft.com/en-us/evalcenter/evaluate-windows-11-enterprise)
- [Intunetrial — free trial sign up](https://learn.microsoft.com/en-us/intune/fundamentals/free-trial-sign-up)
- [Cmbranch — learn more editions](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/learn-more-editions)
- [Comgmt — overview](https://learn.microsoft.com/en-us/intune/configmgr/comanage/overview)
- [Cmlic — product and licensing faq](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/product-and-licensing-faq)
- [Cmupgrade — upgrade an evaluation install to a full install](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/upgrade-an-evaluation-install-to-a-full-install)
- [Sqllic — SQL_Server_2022_Licensing_guide.pdf](https://download.microsoft.com/download/9/3/d/93d32de6-f268-45ed-ba25-2f9a6756b6af/SQL_Server_2022_Licensing_guide.pdf)
- [Sqlupgrade — supported version and edition upgrades 2022](https://learn.microsoft.com/en-us/sql/database-engine/install-windows/supported-version-and-edition-upgrades-2022)
- [Wslic — windows server](https://www.microsoft.com/en-us/licensing/product-licensing/windows-server)
- [Wsconvert — upgrade conversion options](https://learn.microsoft.com/en-us/windows-server/get-started/upgrade-conversion-options)
- [Winlic — windows licensing](https://learn.microsoft.com/en-us/windows/whats-new/windows-licensing)
- [Winedition — windows edition upgrades](https://learn.microsoft.com/en-us/windows/deployment/upgrade/windows-edition-upgrades)
- [Intunelic — licensing](https://learn.microsoft.com/en-us/intune/fundamentals/licensing)
- [Terms — ](https://www.microsoft.com/licensing/terms/)
- [Hypervm — create a virtual machine in hyper v](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/get-started/create-a-virtual-machine-in-hyper-v)
- [Hypersec — generation 2 virtual machine security settings for hyper v](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/learn-more/generation-2-virtual-machine-security-settings-for-hyper-v)
- [Checkpoints — checkpoints](https://learn.microsoft.com/en-us/windows-server/virtualization/hyper-v/checkpoints)
- [Adds — install active directory domain services  level 100 ](https://learn.microsoft.com/en-us/windows-server/identity/ad-ds/deploy/install-active-directory-domain-services--level-100-)
- [Siteprereq — site and site system prerequisites](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/site-and-site-system-prerequisites)
- [Ports — ports](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/ports)
- [Precheck — prerequisite checker](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/prerequisite-checker)
- [Ssms — install](https://learn.microsoft.com/en-us/ssms/install/install)
- [Schema — extend the active directory schema](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/network/extend-the-active-directory-schema)
- [Wsus — 1 install the wsus server role](https://learn.microsoft.com/en-us/windows-server/administration/windows-server-update-services/deploy/1-install-the-wsus-server-role)
- [Setup — setup wizard central primary](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/install/setup-wizard-central-primary)
- [Ehttp — enhanced http](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/enhanced-http)
- [Console — admin console](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/admin-console)
- [Roles — install site system roles](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/install-site-system-roles)
- [Discovery — configure discovery methods](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/configure-discovery-methods)
- [Boundary — boundary group procedures](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/boundary-group-procedures)
- [Client — deploy clients to windows computers](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/deploy/deploy-clients-to-windows-computers)
- [Clientprereq — prerequisites for deploying clients to windows computers](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/deploy/prerequisites-for-deploying-clients-to-windows-computers)
- [Logs — log files](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/log-files)
- [Collections — create collections](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/collections/create-collections)
- [Backup — backup and recovery](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/backup-and-recovery)
- [Odbc — download odbc driver for sql server](https://learn.microsoft.com/en-us/sql/connect/odbc/download-odbc-driver-for-sql-server)
- [Buildcu — cumulativeupdate28](https://learn.microsoft.com/en-us/troubleshoot/sql/releases/sqlserver-2022/cumulativeupdate28)
