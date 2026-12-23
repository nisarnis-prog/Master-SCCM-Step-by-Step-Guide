# Troubleshooting Guide

Prepared by Nisar Muhammad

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
