# MASTER SCCM — SCCM Beginner’s Handbook

Episode 01 — Understanding Microsoft Configuration Manager

Prepared by Nisar Muhammad

Microsoft Learn references accessed 21 December 2026.

Independent educational resource. Microsoft product names and trademarks belong to their respective owners. Microsoft documentation is linked for reference. All example organizations, devices, and deployment results are fictional.

## Chapter 1 — Introduction to SCCM

### Where the product fits

Configuration Manager helps an organization administer managed endpoints from a central console. An administrator models the desired action, selects a target, and sets deployment behavior. The client on each eligible device evaluates that policy locally and reports what happened. This is how one change can reach a fleet without a desk-by-desk visit.

## Names you will encounter
* System Center Configuration Manager is the historical name behind SCCM.
* Microsoft Endpoint Configuration Manager is a later product name that still appears in older courses, screenshots, and lab notes.
* Microsoft Configuration Manager is the current name. Microsoft places it within the Microsoft Intune family of products. Configuration Manager and the Intune cloud service remain distinct management products.

## What centralized management buys you

One deployment definition gives every target the same instructions. Collections turn a large estate into administrable groups. Requirements and detection let the client evaluate whether an action applies and whether the desired result already exists. Reporting makes exceptions visible, so administrators spend their time on failures and service improvement.

> A deployment is a desired action, not a guarantee. An offline, unhealthy, or ineligible client can have a different outcome from an online, eligible device.


Microsoft Learn

- [What is Configuration Manager?](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/introduction)

### What you can manage

## Five everyday jobs
* Applications — deliver a tested installer and verify that the expected release is present.
* Updates — assess applicability and compliance, deploy approved updates in rings, and review restart outcomes.
* Provisioning — apply a Windows image and complete setup with a task sequence.
* Inventory — collect configured hardware properties and selected software information for planning and support.
* Remote assistance — help an authorized user on a managed device when permissions, client settings, and network conditions permit.

## Security settings at scale

Configuration Manager also supports compliance settings. A configuration baseline can assess configured settings on eligible clients. Some settings support remediation if the administrator enables it. Decide which management platform owns a setting before rollout, especially if devices also receive policies from Intune or Group Policy.

## Read it as an administrator

For every example, ask who is targeted, how a client gets instructions, where payload files come from, and how you can prove the result. Those four questions apply to the examples throughout this handbook.

## Example outcome

When the service desk says “the reader is installed,” ask for the installed version and the time the device last reported. A Software Center entry showing that the application is available answers a different question from evidence that a specific version is installed.

> The examples use fictional organizations and simplified topologies. Check the current-branch documentation, product support, and local change policies before applying any design to production.


Microsoft Learn

- [What is Configuration Manager?](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/introduction)

## Chapter 2 — Real-world enterprise scenarios

### A thousand computers, many needs

Imagine Northwind Research, a fictional organization with 1,000 Windows computers across a headquarters, two offices, and a training lab. Finance needs a reporting application. The lab has evening maintenance hours. A branch has a slower link. Treating all 1,000 computers as interchangeable would make coordination harder.

## Turn the fleet into meaningful groups
* Departments determine who needs business software. A collection can represent finance devices or eligible users.
* Locations influence content delivery and local maintenance arrangements. Network boundaries and their groups model network location separately from deployment membership.
* Device purpose changes acceptable downtime. A classroom, a shared reception PC, and a staff laptop can have different restart expectations.

## A change plan that scales

Define a pilot collection first. Record the baseline count and the expected result. After a small deployment, inspect success, error, progress, and clients that have yet to report. Expand only if the pilot meets a threshold agreed with the service owner. Keep help-desk instructions and an escalation path ready.

> Record both intended scope and actual membership. A dynamically populated collection can change after approval.


Microsoft Learn

- [What is Configuration Manager?](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/introduction)
- [Introduction to collections](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/collections/introduction-to-collections)

### Match the tool to the job

## A day in endpoint operations
* Install an application — deploy the tested package to a collection. Use detection to distinguish already compliant devices from systems that still need the application.
* Apply a Windows update — synchronize the catalog, test a pilot, then schedule broader deployment alongside the organization’s restart and maintenance rules.
* Provision a replacement PC — run an approved imaging task sequence for verified target hardware. Keep user data and destructive disk actions inside the change plan.
* Improve purchasing decisions — use recent inventory to find low-memory or aging systems. Check inventory dates before interpreting absent records.
* Help a user remotely — confirm the ticket, device identity, permitted actions, and consent configuration before starting a remote session.

## Practice

A branch reports slow downloads. Compare policy receipt, location, content source, and transfer evidence before changing the deployment. A slow transfer and a missing assignment affect different parts of the system. If the installer succeeds when staged locally, the evidence points away from the installer itself.

Microsoft Learn

- [Create applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/create-applications)
- [Introduction to software updates](https://learn.microsoft.com/en-us/intune/configmgr/sum/understand/software-updates-introduction)
- [Introduction to operating system deployment](https://learn.microsoft.com/en-us/intune/configmgr/osd/understand/introduction-to-operating-system-deployment)
- [Introduction to hardware inventory](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/inventory/introduction-to-hardware-inventory)
- [Introduction to remote control](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/remote-control/introduction-to-remote-control)

## Chapter 3 — How SCCM works

### Policy, content, execution, status


![Deployment workflow from policy through reporting](Diagrams/workflow.svg)


## Follow one deployment

An administrator creates and targets a deployment in the console. Through the SMS Provider, the console works with site data. The site makes policy available for managed clients. The management point is a client-facing point for policy and reporting.

The client evaluates applicability and detects existing installations. If work is needed, it obtains content from an eligible source such as a distribution point and executes the deployment according to its policy and conditions. The client reports state back. Monitoring shows the site's received view of the outcome.

> The four arrows describe logical stages. They do not imply that all clients run simultaneously or that a single connection carries every operation.


Microsoft Learn

- [What is Configuration Manager?](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/introduction)
- [Plan site system roles](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/plan-for-site-system-servers-and-site-system-roles)
- [Content management fundamentals](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/fundamental-concepts-for-content-management)

### Reason from the last completed step

## Policy is the instruction

Policy tells a client what deployment applies and how to evaluate it. A missing deployment can come from membership, assignment, or delayed policy retrieval. Check those before touching the installer.

## Content is the payload

Content supplies the files. An application can have current policy and still be unable to download payloads if content is unavailable at the client's eligible location. Confirm content distribution and location behavior before broad rollout.

## Execution is local

The client evaluates requirements, detection, scheduling, and relevant maintenance constraints. The installer or task sequence then runs on the device. A process exit code is evidence, but application detection can still report the desired state missing.

## Status is reported

Monitoring is based on received results. Offline or delayed clients can remain unknown or in progress. Use client-side evidence and timestamps to understand when an apparent discrepancy reflects timing instead of a real failure.

> Troubleshoot in order. Check scope, policy, content, execution, then reporting. Preserve the first relevant failure and its timestamp.


Microsoft Learn

- [Content management fundamentals](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/fundamental-concepts-for-content-management)
- [Create applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/create-applications)
- [Log file reference](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/log-files)

## Chapter 4 — SCCM architecture

### Start with one primary site


![Standalone primary site and client-facing roles](Diagrams/primary.svg)


## Read the picture

The standalone primary site is a self-contained hierarchy with no central administration site. The site server runs core site components. SQL Server hosts the site database, which stores Configuration Manager data. The SMS Provider mediates administrative access to that data for the console.

The management point links clients with policy and site communication. The distribution point serves content. The software update point integrates with WSUS for the software updates feature. Managed endpoints run the Configuration Manager client.

> A role is a function, not necessarily a separate computer. Supported placement and combinations depend on the release and design. This handbook illustrates relationships, not a production sizing recommendation.


Microsoft Learn

- [Fundamentals of sites and hierarchies](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/fundamentals-of-sites-and-hierarchies)
- [Plan site system roles](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/plan-for-site-system-servers-and-site-system-roles)
- [Plan for the SMS Provider](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/plan-for-the-sms-provider)

### When a hierarchy becomes necessary


![Enterprise hierarchy and branch content placement](Diagrams/enterprise.svg)


## Site types and decision boundaries
* Central administration site (CAS) — coordinates a hierarchy of primary sites and provides hierarchy-wide administration. It does not directly manage clients.
* Primary site — directly manages assigned clients. It can stand alone or be a child of a CAS.
* Secondary site — a child of a primary site. It can help control client traffic across a constrained link. Clients remain assigned to the parent primary; a secondary site is not an independent authority.

Start with supported scale, network constraints, administration, and operational costs. A branch may need a local distribution point rather than another site. Verify current supported limits and design guidance before deciding.

In this illustration the branch distribution point belongs to Primary B. The optional secondary under Primary A is a site, not a peer of Primary B. The arrows show affiliation between site systems and their site, rather than the direction of every replication or client connection.

Microsoft Learn

- [Fundamentals of sites and hierarchies](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/fundamentals-of-sites-and-hierarchies)
- [Plan site system roles](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/plan-for-site-system-servers-and-site-system-roles)

## Chapter 5 — Configuration Manager Console

### Find clients and software


![Educational console workspace map](Diagrams/workspaces.svg)


## Assets and Compliance

Use Devices to find an endpoint and Device Collections to inspect targeting groups. The workspace also exposes compliance-related features. Start here when the question is who a deployment will affect.

## Software Library

Use Application Management → Applications to work on application definitions. The workspace also contains Software Updates and Operating Systems nodes. Start here when the question is what to deploy.

> The diagram is an original educational illustration. Node visibility depends on permissions, configured features, and the installed console version.


Microsoft Learn

- [The Configuration Manager console](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/admin-console)
- [Introduction to collections](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/collections/introduction-to-collections)
- [Create applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/create-applications)

### Operate and observe

## Monitoring

Use Deployments to review recorded deployment results. Filter to the intended deployment, inspect status categories, then drill into affected devices. Use distribution status views when the question concerns payload availability.

## Administration

Use Hierarchy Configuration for relevant discovery and boundary nodes. Use Site Configuration for site and site-system work. Start here when the question is how the platform itself is organized.

## Walk through a typical change
1. Open Assets and Compliance and confirm the intended collection.
2. Open Software Library and inspect the application and content.
3. After approval, configure the deployment from the application.
4. Return to Monitoring and compare observed results with the accepted scope and expected state.

## Two views, two questions

If Monitoring shows that content was distributed, the site has evidence about the package at the destination. Check deployment state separately to see whether a client received, evaluated, and installed it. Both views can be correct even when their status differs.

> Use delegated rights. Role-based administration combines security roles, security scopes, and collections to limit administrative access and visibility.


Microsoft Learn

- [The Configuration Manager console](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/admin-console)
- [Deploy applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/deploy-applications)
- [Plan site system roles](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/plan-for-site-system-servers-and-site-system-roles)

## Chapter 6 — Device discovery and organization

### Find a resource and install a client

## Discovery has different purposes

Active Directory System Discovery looks for computer resources in configured Active Directory locations. The resulting discovery records help populate the site. Heartbeat Discovery is generated by installed clients and helps keep discovery data current. It serves a different purpose from scanning directories.

## Discovery is not client installation

A known computer can appear in Configuration Manager without a healthy client. Client installation is a separate process. Supported approaches include client push and manually initiated setup. Compare prerequisites, connectivity, privileges, and the organization's onboarding model before choosing.

## Plan boundaries and boundary groups

A boundary defines a network location, such as an IP address range. A boundary group organizes boundaries and may provide site assignment and access to associated site systems according to configuration. Review a client's current network location and group relationships when it cannot locate content.

> A boundary group describes location and service relationships. Use collections to scope deployments.


Microsoft Learn

- [Configure discovery methods](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/configure-discovery-methods)
- [Deploy clients to Windows](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/deploy/deploy-clients-to-windows-computers)
- [Boundaries and boundary groups](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/define-site-boundaries-and-boundary-groups)

### Collections decide who receives policy

## Device and user collections

A device collection groups computer resources. A user collection groups users. Choose the target type based on how the service should be delivered. A shared computer may need device-targeted software even when different people sign in. A user-centric deployment can serve a specified user population where supported by the configuration.

## Direct and query membership

Direct membership explicitly selects records. This is easy to audit for a small pilot. Query membership evaluates criteria from available site data. It scales better for repeatable conditions, but depends on current discovery or inventory and on collection evaluation schedules.

## Practical exercise

Model a test collection for five lab PCs and a separate collection for the full eligible fleet. Specify a limiting collection, inspect the evaluated membership, and record excluded devices and the reason for each exclusion. If an expected device is missing, inspect its record and the limiting collection before changing the rule.

> A query may be technically correct while returning stale or unintended results. Examine actual membership before targeting Required software.


Microsoft Learn

- [Introduction to collections](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/collections/introduction-to-collections)
- [Boundaries and boundary groups](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/define-site-boundaries-and-boundary-groups)

## Chapter 7 — Application deployment

### Prepare and target 500 computers

Northwind Research plans to deploy a fictional document reader to 500 managed Windows computers. The target collection contains the eligible 500 devices. A separate pilot is a subset of the same population, so its members are not counted twice.

## Steps 1–5
1. Prepare the application. Obtain a trusted installer, vendor documentation, version information, and a supported installation and removal method. Test noninteractive installation in the expected context.
2. Configure a deployment type. Specify installation behavior and requirements such as supported OS or architecture. Set detection to identify the intended installed state.
3. Distribute application content to appropriate distribution points. Verify distribution completes before expecting clients to install.
4. Select the target device collection and verify its membership and limiting conditions.
5. Configure the deployment, including purpose, schedule and applicable user experience. Start with the pilot and follow the change process before broad rollout.

> Choose a detection rule that proves the intended version. Presence of a setup file alone does not prove installation.


Microsoft Learn

- [Create applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/create-applications)
- [Deploy applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/deploy-applications)
- [Software Center user guide](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/software-center)

### From policy to evidence

## Steps 6–8
6. Clients retrieve the policy and evaluate requirements and detection.
7. Eligible clients that need the application obtain content and install according to deployment type, purpose and schedule.
8. Review deployment status. Drill into successful, error, in-progress, or unknown results as appropriate. Do not treat an unknown result as confirmed failure.

## Required, Available and Software Center

Required deployments are enforced according to configured timing and applicable conditions. Available deployments let eligible users initiate an installation through Software Center where supported. Software Center is the local client-facing experience for relevant applications, updates and operating-system deployments.

## Example rollout snapshot
|Reported state|Devices|Next action|
|---|---|---|
|Success|472|Sample the resulting installed version|
|Error|8|Group failures by symptom and review client logs|
|In progress|12|Check timing and content acquisition|
|Unknown|8|Check last contact and policy receipt|

> These counts are illustrative and add to 500. During pilot and rollout, compare trends at comparable times rather than treating every snapshot as final.


Microsoft Learn

- [Deploy applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/deploy-applications)
- [Software Center user guide](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/software-center)
- [Log file reference](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/log-files)

## Chapter 8 — Windows patch management

### From catalog to deployment

## Metadata and payload are different

The software update point works with Windows Server Update Services (WSUS). Synchronization brings supported update metadata into the Configuration Manager workflow based on configured products, classifications and languages. Clients use the configured update scan infrastructure to determine applicability and compliance.

## Groups and packages

A Software Update Group organizes selected updates for administration and deployment. A deployment package organizes update content for distribution. A group is not the payload itself. Download source and content behavior can vary with deployment configuration and client location.

## Typical sequence
1. Synchronize update metadata and confirm synchronization succeeded.
2. Select applicable updates and organize them in a software update group.
3. Stage payloads and verify the intended sources.
4. Deploy to a representative pilot and monitor both installation and restart behavior.
5. Expand by approved rings, reviewing compliance after each change window.

Microsoft Learn

- [Introduction to software updates](https://learn.microsoft.com/en-us/intune/configmgr/sum/understand/software-updates-introduction)
- [Synchronize software updates](https://learn.microsoft.com/en-us/intune/configmgr/sum/get-started/synchronize-software-updates)
- [Content management fundamentals](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/fundamental-concepts-for-content-management)

### Test, schedule, and measure

## Build a meaningful pilot

Include representative hardware, OS versions, business applications and network conditions. Have an owner confirm that critical applications still work after restart. A pilot of only administrator laptops does not represent a shared workstation or a constrained branch.

## Maintenance windows

Maintenance windows establish permitted periods for certain client operations. Enforcement also depends on deployment deadlines, workload settings, restart choices and the configured window. Check the applicable windows and available duration before interpreting delay as a failure.

## Metrics for the next ring

Separate client scan currency from installation compliance. Check timestamps. A current compliance result, a pending restart and no status are different conditions. For repeat failures, look for the common update, operating system, content source or error code.

If one office appears less compliant, compare last scan times before changing the update selection. A mostly offline office may be underreported. If those clients are current and report the same installation error, use that pattern to narrow the investigation.

> Agree on a pilot exit condition before deployment. Track affected application owners and support escalation, and validate your organization’s response and remediation process.


Microsoft Learn

- [Introduction to software updates](https://learn.microsoft.com/en-us/intune/configmgr/sum/understand/software-updates-introduction)
- [Use maintenance windows](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/collections/use-maintenance-windows)
- [Log file reference](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/log-files)

## Chapter 9 — Operating system deployment

### Understand the moving parts

## Image versus boot image

The operating system image is the Windows payload applied to the device. A boot image contains Windows PE and starts the temporary environment that runs relevant task-sequence steps. It must support the networking and storage needed by the target hardware.

## Task sequences

A task sequence defines ordered, conditional actions. It can prepare disks, apply Windows, stage drivers, set up Windows and the Configuration Manager client, and install applications. The exact steps depend on the intended deployment scenario and supported configurations.

## PXE and content

PXE is one way to start a compatible device over the network. A PXE-enabled distribution point responds when the deployment and conditions permit. The boot stage and operating system content are distinct. Bootable media is another supported starting method for suitable scenarios.

> Always verify authorization, targeting, data backup and intended disk behavior before a task sequence that can erase data. Keep experiments isolated from production.


Microsoft Learn

- [Introduction to operating system deployment](https://learn.microsoft.com/en-us/intune/configmgr/osd/understand/introduction-to-operating-system-deployment)
- [Task sequence steps](https://learn.microsoft.com/en-us/intune/configmgr/osd/understand/task-sequence-steps)

### A conceptual provisioning sequence


![An illustrative Windows provisioning sequence](Diagrams/imaging.svg)


## What to observe

The fictional staging group has several eligible replacement PCs. Some are starting Windows PE, others are applying Windows, and others are installing required applications. Staggered progress is normal. Confirm every prerequisite and required content source before starting.

When a failure occurs, establish the last completed step. An inability to start Windows PE and a failure to apply a driver package are separate problems. Task sequence evidence, including the applicable smsts.log location for that stage, helps separate them.

> Episode 01 teaches the sequence and roles. The hands-on build and operational procedures belong to the later implementation material.


Microsoft Learn

- [Introduction to operating system deployment](https://learn.microsoft.com/en-us/intune/configmgr/osd/understand/introduction-to-operating-system-deployment)
- [Task sequence steps](https://learn.microsoft.com/en-us/intune/configmgr/osd/understand/task-sequence-steps)

## Chapter 10 — Inventory and reporting

### Know what each inventory collects

## Hardware inventory

Hardware inventory collects configured information from client devices. It is often used for memory, storage and model data. Configured classes can also provide installed application information from the device. The inventory cycle and configured classes determine what you can see.

## Software inventory

Software inventory in Configuration Manager collects information about configured file types and locations and can collect files when configured. It is different from the installed application information commonly reviewed via hardware inventory. Broad file collection can be costly and may gather unnecessary data.

## Use Resource Explorer

Review the inventory for a selected device and check its timestamps. An inventory record establishes what the client reported at a particular time. It does not guarantee an immediate view of the current state.

> Collect only the attributes or files that serve a defined administrative purpose. Apply organizational privacy and retention controls.


Microsoft Learn

- [Introduction to hardware inventory](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/inventory/introduction-to-hardware-inventory)
- [Introduction to software inventory](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/inventory/introduction-to-software-inventory)

### Turn records into decisions

## Read the right report
* Refresh planning — compare memory and model data against the planning baseline and verify devices with stale or missing inventory.
* Software rollout — compare deployment state for the specific application with installed application evidence when appropriate.
* Update compliance — use recent update evaluation and compliance state for the selected group and target population.
* Support triage — use inventory and deployment states to form a hypothesis, then confirm on the client if the evidence is stale or inconsistent.

## Report for action

State the population, time period, freshness criteria and exceptions. A 95% success rate is ambiguous if some devices are excluded or have not reported. Show the denominator and include a separate unknown count. Keep a link or method for drilling down to the evidence.

## Fictional decision

Suppose 36 of 400 devices report less than 16 GB of memory, but another 23 have stale inventory. Use the 36 as a review list. Follow up separately on the 23 before estimating the total number requiring replacement.

Microsoft Learn

- [Introduction to hardware inventory](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/inventory/introduction-to-hardware-inventory)
- [Introduction to reporting](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/manage/introduction-to-reporting)
- [Deploy applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/deploy-applications)

## Chapter 11 — Remote administration

### Help a managed device safely

Configuration Manager Remote Control can let a permitted support technician view or interact with a managed Windows computer. Client settings, permitted viewers, applicable rights, and network reachability influence whether the session can start. Consent and user notifications depend on the configuration.

## Before a session

Confirm the ticket and the correct endpoint. Check whether the technician is authorized for the device and whether a remote session is necessary. Follow the organization's consent, recording, and data-handling rules. Avoid opening unrelated user data during a troubleshooting session.

## When a connection fails

First establish whether the endpoint is online and the target is correct. Check client health, remote control configuration, authorized viewer membership, and required network paths. A device appearing in inventory is not evidence that it is reachable now.

If another technician can connect to the same endpoint under the same consent conditions, compare delegated access and permitted viewer settings. If neither can connect, investigate the endpoint and path before broadening permissions.

> Remote support access is privileged. Give access to the people who need it and review permissions periodically.


Microsoft Learn

- [Introduction to remote control](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/remote-control/introduction-to-remote-control)
- [Role-based administration fundamentals](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/fundamentals-of-role-based-administration)

### Client health and troubleshooting

## Read the signs of an unhealthy client

Missed policy cycles, stale inventory, or unknown deployment state can reflect health or connectivity issues. Compare multiple indicators instead of assuming that every old record is broken. Review client health dashboards and local client checks.

## Useful evidence by phase
|Question|Example client evidence|
|---|---|
|Did the device receive policy?|PolicyAgent.log and policy timestamps|
|Could it locate content?|LocationServices.log and CAS.log|
|Did application detection run?|AppDiscovery.log|
|Did the installer run?|AppEnforce.log for applicable app deployments|
|Where did imaging stop?|smsts.log at the relevant task sequence stage|

## A disciplined handoff

Record the device, deployment, UTC or agreed local timestamp, exact error, phase and evidence already checked. Compare with a known-good device in the same collection before assuming a site-wide fault.

Microsoft Learn

- [Client health checks](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/client-health-checks)
- [Log file reference](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/log-files)

## Chapter 12 — SCCM vs Microsoft Intune

### Choose by management need

|Dimension|Configuration Manager|Microsoft Intune|
|---|---|---|
|Control plane|Organization-managed site infrastructure|Microsoft cloud service|
|Common fit|Managed Windows estates, distribution points, imaging|Internet-first device management and application delivery|
|Targeting|Collections and site policy|Groups, assignments and applicable filters|
|Reach|Traditional intranet management plus supported cloud-connected models|Cloud service over supported internet connectivity|
|Provisioning example|Windows imaging with task sequences|Cloud-oriented provisioning, for example with Windows Autopilot|

## Choose with context

Consider connectivity, device platforms, legacy applications, content locality, security requirements, and operational ownership. An organization may retain locally distributed content and imaging while moving selected device-management needs to Intune. Check supported features for the device and deployment model in question.

Microsoft Learn

- [What is Configuration Manager?](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/introduction)
- [What is Microsoft Intune?](https://learn.microsoft.com/en-us/intune/fundamentals/what-is-intune)
- [What is co-management?](https://learn.microsoft.com/en-us/intune/configmgr/comanage/overview)

### Co-management in practice

Co-management allows eligible Windows devices to be managed by both Configuration Manager and Intune. A device can have the Configuration Manager client and Intune enrollment. Supported workloads have a designated management authority as configured. Enabling co-management does not automatically move every workload to Intune.

## Fictional pilot

Northwind Research keeps application deployment in Configuration Manager while piloting an Intune-managed compliance workload for a limited set of eligible Windows devices. The team records workload ownership, baseline results, pilot collection membership and test evidence before wider rollout.

## Avoid double ownership

Inventory the policies already applied before moving a workload. Decide responsibility for each workload, scope the pilot, verify results from both admin surfaces, and review conflicts or delayed reporting. Configuration Manager continues managing workloads that remain assigned to it and features outside co-management scope.

> Co-management is a gradual operating model. Validate identity, enrollment, platform requirements, and support for the workloads you choose.


Microsoft Learn

- [What is co-management?](https://learn.microsoft.com/en-us/intune/configmgr/comanage/overview)
- [Co-management workloads](https://learn.microsoft.com/en-us/intune/configmgr/comanage/workloads)

## Chapter 13 — Getting started with SCCM

### Prepare the fundamentals

## Skills to bring into the lab
* Windows Server — roles, services, permissions, event logs and service accounts.
* Active Directory and DNS — domains, computer accounts, name resolution and the difference between authentication and authorization.
* Networking — IP ranges, routing, reachability, firewalls and how a client finds the appropriate service.
* SQL Server — database instances, backups, permissions and the difference between the database service and the management console.
* Virtualization — virtual switches, isolated networks, safe snapshots and resource limits.
* PowerShell — reading help, selecting properties, inspecting logs and testing changes in a disposable environment.

## A practical starting exercise

Sketch the client, site and network, then describe which component answers each question about policy, payload and status. Next, explain how you would confirm DNS and basic reachability between lab systems before configuring a product feature.

Microsoft Learn

- [Supported configurations](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/supported-configurations)
- [What is Configuration Manager?](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/introduction)

### Plan a small isolated lab


![Isolated virtual lab concept](Diagrams/lab.svg)


Use a fictional isolated domain with a domain controller providing DNS, a standalone primary site with a supported SQL Server configuration, and one or more disposable Windows clients. Treat site roles as logical functions. Their actual placement depends on supported versions and the intended lab design.

## First learning milestones
1. Draw the virtual network and establish name resolution.
2. Identify where the console, database and client-facing roles belong.
3. Discover one disposable client and verify managed state.
4. Observe one small deployment from target membership to status.

> Episode 02 will cover building and configuring the infrastructure. Detailed hardware sizing, software installation, and step-by-step configuration are reserved for that implementation guide.


Microsoft Learn

- [Supported configurations](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/supported-configurations)
- [Fundamentals of sites and hierarchies](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/fundamentals-of-sites-and-hierarchies)
- [Plan site system roles](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/plan-for-site-system-servers-and-site-system-roles)

## Chapter 14 — Interview questions and answers

### Beginner


**01. What is SCCM, and what is it called today?**

SCCM stands for System Center Configuration Manager. Microsoft Endpoint Configuration Manager is a later historical name. The current product is Microsoft Configuration Manager, part of the Microsoft Intune family.


**02. Why do organizations use Configuration Manager?**

It lets administrators consistently target software, updates, provisioning and selected settings across many endpoints. Client feedback makes it possible to identify exceptions and investigate them centrally.


**03. What is the Configuration Manager client?**

It is the managed endpoint component that retrieves and evaluates policy, obtains content, carries out eligible actions and reports information. A discovered resource can exist without that client.


**04. What does a management point do?**

It is a client-facing site system role used for policy and client communication. Pointing a client to an available content source is different from delivering the payload itself.


**05. What does a distribution point do?**

It makes distributed content available to clients. Check that the relevant content version reached a point that the affected client can use.


**06. What is a device collection?**

It is a group of device resources used to scope operations such as deployments and client settings. Its limiting collection and membership rules influence the final population.


**07. How does a user collection differ?**

It groups users instead of devices. Use the target type that matches how the application or policy should be delivered, and confirm the documented behavior for that deployment.


**08. What is Software Center?**

It is a client-facing application through which users can see eligible software and other deployments. What appears depends on assignments, policy, client health and deployment configuration.


**09. What is the difference between Required and Available?**

Required sets a client enforcement expectation based on the deployment schedule and conditions. Available allows the eligible user to initiate the action when it appears in Software Center.


**10. What is a task sequence?**

It is an ordered, configurable workflow with conditional steps. A Windows deployment task sequence can apply an OS image, stage drivers, set up the client and install applications.


Microsoft Learn

- [What is Configuration Manager?](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/introduction)
- [Plan site system roles](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/plan-for-site-system-servers-and-site-system-roles)
- [Introduction to collections](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/collections/introduction-to-collections)
- [Deploy applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/deploy-applications)

### Intermediate


**11. When would you choose a standalone primary site?**

Choose it when a single primary meets current supported scale and operational requirements. Adding site tiers adds dependencies, so decide based on documented needs rather than the number of branch offices alone.


**12. Can clients be assigned to a CAS or secondary site?**

Clients are assigned to primary sites. A CAS coordinates child primary sites, while a secondary site extends its parent primary for certain network and service needs.


**13. What is the SMS Provider?**

It is the administrative interface between the console and site data. It is distinct from the management point that serves client-facing functions and from the SQL instance that hosts the database.


**14. How do boundaries differ from collections?**

Boundaries represent network locations and boundary groups relate them to site assignment or resource options as configured. Collections define populations of device or user resources for administration and deployments.


**15. What is the difference between AD System Discovery and Heartbeat Discovery?**

AD System Discovery finds computer records in configured directory locations. Heartbeat Discovery runs on installed clients and helps keep their discovery records current.


**16. When would you use a query rule instead of direct membership?**

Use a query for a repeatable criterion that should track data changes. Use direct membership for individually reviewed targets, such as a small pilot. Verify results after evaluation in either case.


**17. What do requirements and detection do in an application?**

Requirements decide whether the deployment type is applicable. Detection evaluates whether the desired installed state already exists. Test each separately with eligible, ineligible and already-compliant clients.


**18. What is the difference between a Software Update Group and deployment package?**

The group organizes selected update objects for deployment and management. The package organizes update payloads for distribution. Success in creating one does not establish that the other is available.


**19. How do installed application records differ from software inventory?**

Installed application data can be collected through configured hardware inventory classes. Configuration Manager software inventory is primarily file-based and is controlled by its own settings and collection scope.


**20. What happens to workload ownership when co-management is enabled?**

Enabling co-management does not automatically switch supported workloads to Intune. Move selected workloads according to policy, use a pilot where supported, and verify the effective authority before expansion.


Microsoft Learn

- [Fundamentals of sites and hierarchies](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/fundamentals-of-sites-and-hierarchies)
- [Plan for the SMS Provider](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/plan-for-the-sms-provider)
- [Plan site system roles](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/plan-for-site-system-servers-and-site-system-roles)
- [Configure discovery methods](https://learn.microsoft.com/en-us/intune/configmgr/core/servers/deploy/configure/configure-discovery-methods)
- [Create applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/create-applications)
- [Introduction to software updates](https://learn.microsoft.com/en-us/intune/configmgr/sum/understand/software-updates-introduction)
- [Co-management workloads](https://learn.microsoft.com/en-us/intune/configmgr/comanage/workloads)

### Scenario-based


**21. How would you roll out an application to 500 PCs?**

Verify the installer and detection rule, distribute content, check the 500-device collection and pilot a representative subset. Expand in approved rings, tracking success, error, in-progress and unknown results without counting pilot devices twice.


**22. A branch has an unreliable WAN connection. Do you need a secondary site?**

Review site design and content requirements first. A suitably placed distribution point may meet the local content need. Consider a secondary site only if supported design and traffic requirements justify the additional site.


**23. Finance needs a tool on shared PCs. How would you scope it?**

If the tool needs to be present on the shared machines regardless of the person signed in, consider a device collection for those endpoints. Check entitlement, installer context and the required purpose before deployment.


**24. How do you decide if a Windows update pilot succeeded?**

Use a representative population and verify scan freshness, install results, restart completion and key business applications. Define measurable exit criteria in advance and handle devices with unknown results separately.


**25. How would you avoid imaging the wrong computer?**

Keep deployment targeting tightly controlled and confirm device identity, network location, expected task sequence and data handling before enabling destructive steps. Use disposable VMs or an isolated staging environment for tests.


**26. How would you prepare an inventory report for a hardware refresh?**

Define relevant classes and a freshness threshold. Compare eligible systems using recent hardware results, and flag stale and unmanaged devices as separate groups for confirmation.


**27. How would you introduce Intune without moving all management at once?**

Identify endpoints that meet co-management requirements. Pilot a supported workload and document policy ownership, health and outcomes. Leave other workloads with Configuration Manager until a deliberate migration is validated.


**28. How should an administrator assist a user remotely?**

Confirm authorization, the ticket and target identity. Follow organizational consent and privacy procedures, use the minimum access required, and document the action and finish time.


**29. How would you choose a deployment deadline and restart approach?**

Start from the service owner's deadline, user impact and maintenance windows. Test the effective settings with representative client devices. Provide a communication and support plan before broad enforcement.


**30. The rollout reports 472 success, 8 error, 12 in progress and 8 unknown. What next?**

The counts add to 500. Sample successes for verification, group errors by cause, compare in-progress results to timing and content, and check last contact for unknown systems.


Microsoft Learn

- [Deploy applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/deploy-applications)
- [Content management fundamentals](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/fundamental-concepts-for-content-management)
- [Use maintenance windows](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/collections/use-maintenance-windows)
- [Introduction to operating system deployment](https://learn.microsoft.com/en-us/intune/configmgr/osd/understand/introduction-to-operating-system-deployment)
- [What is co-management?](https://learn.microsoft.com/en-us/intune/configmgr/comanage/overview)
- [Introduction to remote control](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/remote-control/introduction-to-remote-control)

### Troubleshooting


**31. An application is missing from Software Center. Where do you start?**

Confirm scope, collection evaluation, assignment, deployment purpose and client policy. Then check requirements and applicable client state. Starting by rerunning the installer misses the most likely earlier phases.


**32. Policy is present but download does not start. What would you check?**

Confirm the correct content version is distributed. Review the client's network location, applicable boundary groups and available sources, then examine content and location logs before changing installation settings.


**33. An installer returned success, but deployment shows an error. Why?**

Application detection may not find the expected result. Compare version, context, executable architecture and the detection rule against a verified successful installation, then review the detection and enforcement logs.


**34. An update is still shown as required after installation. How do you investigate?**

Check the restart state, update identity, last scan and reporting timestamps. A client may need to complete restart or perform a fresh assessment before the site's compliance view changes.


**35. An update never starts inside a maintenance window. What do you inspect?**

Verify deployment deadline, applicable window type and available duration, relevant deployment exceptions, and restart settings. Compare actual client scheduling evidence to the expected behavior.


**36. A device fails before Windows PE starts. What do you check first?**

Confirm the network boot request, expected firmware mode, intended deployment and PXE source. Isolate early network or boot issues before investigating later Windows setup steps.


**37. An imaging task sequence fails while applying drivers. How do you approach it?**

Identify the failed step in smsts.log and check package selection, distribution, hardware applicability and supported driver versions. Compare against a known-good system with the same platform.


**38. What does an unknown deployment result tell you?**

The site has no conclusive reported result in that view. Check client activity, receipt of policy and reporting delay. Unknown is a reason to collect evidence, not a justification for marking a device failed.


**39. Why might several clients suddenly stop reporting inventory?**

Compare the distribution by site, version, location and time. Check client health and policy first, then network changes and site processing. Avoid restarting services across the estate before narrowing the cause.


**40. How do you distinguish a client problem from a site-wide problem?**

Compare affected and unaffected clients with similar policy and content. Inspect shared dependencies and recent change times. A repeatable failure across several independent locations may shift investigation toward a shared service.


Microsoft Learn

- [Log file reference](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/log-files)
- [Client health checks](https://learn.microsoft.com/en-us/intune/configmgr/core/clients/manage/client-health-checks)
- [Deploy applications](https://learn.microsoft.com/en-us/intune/configmgr/apps/deploy-use/deploy-applications)
- [Content management fundamentals](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/fundamental-concepts-for-content-management)
- [Introduction to software updates](https://learn.microsoft.com/en-us/intune/configmgr/sum/understand/software-updates-introduction)
- [Introduction to operating system deployment](https://learn.microsoft.com/en-us/intune/configmgr/osd/understand/introduction-to-operating-system-deployment)

## Chapter 15 — SCCM learning roadmap

### Eight stages from basics to co-management

|Stage|Practice|Evidence you can explain|
|---|---|---|
|1 · Fundamentals|Trace policy, payload and result|A labeled workflow sketch|
|2 · Infrastructure|Design an isolated primary-site lab|Role placement and dependencies|
|3 · Discovery and clients|Discover and manage one lab client|A current healthy client record|
|4 · Application deployment|Test an Available app, then pilot Required|Detection evidence and outcomes|
|5 · Windows updates|Plan a pilot and review scan and compliance|A timed compliance snapshot|
|6 · OS deployment|Trace a task sequence on a disposable VM|The last completed step and result|
|7 · Monitoring and troubleshooting|Investigate one staged failure|A phase-based evidence trail|
|8 · Advanced administration|Plan a delegated or co-managed pilot|An ownership and validation matrix|

## Apply each stage

Explain the design, demonstrate the change in a lab, then show the evidence. Keep a brief journal of mistakes and fixes. When an interview asks how you solved a problem, the journal gives you a specific example with a starting condition and measured result.

Microsoft Learn

- [What is Configuration Manager?](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/introduction)
- [Supported configurations](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/configs/supported-configurations)
- [Co-management workloads](https://learn.microsoft.com/en-us/intune/configmgr/comanage/workloads)

### Glossary and next lessons

|Term|Plain-language meaning|
|---|---|
|Boundary / group|Network location / related locations and site system relationships|
|Client|Managed endpoint software that evaluates policy and reports results|
|Collection|A managed grouping of user or device resources|
|Detection method|Rule that evaluates whether an application is already installed|
|DP / MP / SUP|Content role / policy and client communication role / WSUS-integrated updates role|
|PXE / Windows PE|Network boot mechanism / lightweight Windows deployment environment|
|SMS Provider|Administrative interface used by the console to access site data|
|Task sequence|Ordered, conditional set of deployment actions|
|Workload|Management responsibility that can be assigned in co-management|
|Compliance state|Reported assessment against the applicable desired condition|

## Where the series goes next

Episode 02 — Build Your Own SCCM is coming soon. It covers installation and configuration of the lab infrastructure. A later practical lesson will demonstrate application deployment, Windows patch management and operating system deployment.

Microsoft Learn

- [What is Configuration Manager?](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/introduction)
- [Plan site system roles](https://learn.microsoft.com/en-us/intune/configmgr/core/plan-design/hierarchy/plan-for-site-system-servers-and-site-system-roles)
- [Co-management workloads](https://learn.microsoft.com/en-us/intune/configmgr/comanage/workloads)


## Licensing awareness

Use official evaluation media for an isolated learning lab. Evaluation releases are time-limited and do not grant permanent or production rights.

- **Configuration Manager** and **Intune** have different entitlements. The Configuration Manager evaluation, Intune tenant trial, and co-management eligibility each have their own terms. Confirm any Configuration Manager production rights, Microsoft Entra requirements, and Intune administrator licensing before co-managing devices.
- **Windows Server, Windows 11 and SQL Server** retain their own licensing and evaluation terms in a virtual lab. Hyper-V is part of a qualifying host operating system. Installing Hyper-V does not license the guest VMs.
- **Version compatibility comes first.** A product being available to download does not make it supported in every Configuration Manager release. Check the site, server OS, SQL and ADK combination before creating a lab.

[Configuration Manager licensing FAQ](https://learn.microsoft.com/en-us/intune/configmgr/core/understand/product-and-licensing-faq) · [Microsoft Evaluation Center](https://www.microsoft.com/en-us/evalcenter/) · [Co-management requirements](https://learn.microsoft.com/en-us/intune/configmgr/comanage/overview)

For the pinned lab versions, expiry periods, installation procedures and conversion options, see [Episode 02: Build Your Own SCCM](../Episode-02-Build-Your-Own-SCCM/SCCM-Installation-and-Configuration-Guide.md).
