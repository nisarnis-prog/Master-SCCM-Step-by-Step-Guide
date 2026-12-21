# SCCM interview questions and answers

Prepared by Nisar Muhammad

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
