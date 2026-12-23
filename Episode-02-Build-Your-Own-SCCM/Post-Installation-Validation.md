# Post-installation validation

Prepared by Nisar Muhammad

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
