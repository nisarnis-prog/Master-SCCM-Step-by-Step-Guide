# Interview questions and answers

Prepared by Nisar Muhammad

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
