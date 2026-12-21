# SCCM learning roadmap and glossary

Prepared by Nisar Muhammad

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
