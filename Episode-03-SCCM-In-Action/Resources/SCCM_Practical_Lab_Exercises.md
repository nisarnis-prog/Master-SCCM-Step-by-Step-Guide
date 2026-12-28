# SCCM practical lab exercises

### L01. Deploy VLC as Available
**Objective and prerequisites.** Validate user-initiated installation on PC01. Use the verified VLC MSI, healthy PC01, installed SCCM client and distributed content.
1. Confirm LAB VLC Available contains PC01 only. Deploy VLC Install/Available and set a current available time.
2. Retrieve policy, open Software Center and choose Install. Record start and result.
3. Verify the installed version and MSI detection, then compare console status.
**Expected result.** PC01 reports the expected version and Installed. **Troubleshooting.** Check assignment, policy, DP and AppDiscovery in that order. **Cleanup.** Retire the pilot deployment separately from uninstalling the app.

### L02. Deploy VLC as Required
**Objective and prerequisites.** Verify automatic enforcement on PC02 with an eligible window.
1. Verify the required collection has PC02 and does not intersect the Available/uninstall exercises.
2. Set Install/Required, a near-term lab deadline and a suitable maintenance window. Review Summary.
3. Leave the client online and inspect enforcement, reboot status if applicable, and final app detection.
**Expected result.** Automatic installation reaches Success. **Troubleshooting.** Check deadline, policy, window length and max run time. **Cleanup.** Remove the assignment after evidence. Uninstall under a separate approved action if needed.

### L03. Compare detection states
**Objective and prerequisites.** Understand exact-state detection using PC01 and the verified MSI.
1. Record product version before installation. Find the imported ProductCode in the deployment type.
2. Install and match the resulting AppDiscovery status against the actual installed ProductCode/version.
3. Compare with a separate file/version rule on a cloned lab deployment type.
**Expected result.** The rule tracks the intended version. **Troubleshooting.** Check file path, 32-bit context and MSI metadata. **Cleanup.** Remove the cloned exercise or restore the snapshot.

### L04. Investigate a controlled detection mismatch
**Objective and prerequisites.** Observe incorrect detection without leaving a recurring Required error. Use a disposable PC01 snapshot and a cloned app.
1. Configure a file detection path that is absent in the snapshot, using a lab-only cloned deployment.
2. Deploy Available, initiate installation once and compare successful installer exit with failed post-install detection.
3. Read AppEnforce and AppDiscovery, then correct the rule and confirm reevaluation.
**Expected result.** Evidence explains the detection discrepancy, often 0x87D00324. **Troubleshooting.** If the installer fails first, fix the actual installer outcome before diagnosing detection. **Cleanup.** Remove the cloned deployment and restore the snapshot.

### L05. Build an update group
**Objective and prerequisites.** Confirm metadata, applicability and content at separate checkpoints. SUP sync and PC01 scan must be healthy.
1. Filter approved Windows 11 security updates by actual inventory and release date.
2. Select a small set, create LAB Monthly Windows 11 Updates, then download into the lab package and distribute.
3. Check group membership and CM01 Content Status separately.
**Expected result.** Reviewed group and successful DP package status. **Troubleshooting.** Check wsyncmgr, PatchDownloader and distmgr as appropriate. **Cleanup.** Keep evidence. Remove the test group/package only after confirming no dependencies.

### L06. Patch the pilot
**Objective and prerequisites.** Install the reviewed update group on PC01. Confirm backup and window.
1. Target LAB Windows Update Pilot, confirm PC01, set availability and deadline, and review restart behavior.
2. Allow policy and scanning, install in the window and restart according to policy.
3. Check post-reboot compliance and compare actual OS/build as applicable.
**Expected result.** PC01 reports the expected update result. **Troubleshooting.** Read WUAHandler, UpdatesDeployment and UpdatesHandler. **Cleanup.** Retire the assignment after approval. Use vendor rollback guidance or snapshot restoration when required.

### L07. Configure a narrowly scoped ADR
**Objective and prerequisites.** Practice safe selection and pilot deployment. Use a synchronized SUP.
1. Create LAB Monthly Security Updates with Windows 11, approved classification and a recent revision interval.
2. Preview the matches. Choose the lab pilot group, deployment package and delayed deadline.
3. Evaluate within the lab change window and review ruleengine and group membership before enforcement.
**Expected result.** Rule targets only approved pilot updates. **Troubleshooting.** Compare criteria and evaluation timestamps with synchronization. **Cleanup.** Disable future tests and separately retire any test deployments that were created.

### L08. Stage OSD content
**Objective and prerequisites.** Prepare safe and supported imaging content. Use licensed Windows media and matching ADK/PE.
1. Verify the WIM edition/index, import it and validate the x64 boot image.
2. Import verified network/storage drivers only where required and distribute references to CM01.
3. Verify DP Content Status and collect package IDs.
**Expected result.** WIM, boot image and relevant drivers are available. **Troubleshooting.** Compare package versions and review distribution logs. **Cleanup.** Remove only test revisions without dependents.

### L09. Build and review a task sequence
**Objective and prerequisites.** Create a reusable lab OS sequence. Use L08 content, delegated join permissions and confirmed disk layout.
1. Use the existing image template and add the reviewed steps in Chapter 21.
2. Verify UEFI/GPT target, image index, OS settings, driver conditions, correct OU and VLC application.
3. Review all references and distribute content. Do not deploy until the separate targeting gate passes.
**Expected result.** A peer can trace all steps and content. **Troubleshooting.** Verify each reference and condition independently. **Cleanup.** Archive the approved settings and remove unpublished test copies.

### L10. Perform one controlled PXE deployment
**Objective and prerequisites.** Image one disposable VM. Ensure a snapshot, no attached production disk and the exact known identity in LAB OSD Pilot.
1. Enable approved lab-only PXE and verify DHCP/relay configuration and boot image.
2. Deploy Available for media/PXE only to the one-member lab collection and recheck disk identity.
3. In WinPE select the authorized task sequence. Confirm Windows, domain join, LAB client and VLC after reboot.
**Expected result.** Windows 11 joins the lab and reports task success. **Troubleshooting.** Start with SMSPXE pre-boot, smsts in sequence and NetSetup/ccmsetup at setup. **Cleanup.** Retire deployment and restore the VM or snapshot.

### L11. Reconcile deployment monitoring
**Objective and prerequisites.** Differentiate state, policy and content. Use completed lab assignments.
1. Select one app deployment and one update deployment in Monitoring, then check each device's category and last timestamp.
2. Compare one successful and one still-unreported or failed case against actual client evidence.
3. Record collection scope, time basis and evidence without exporting identifiers beyond fictional PCs.
**Expected result.** Reports distinguish stale or unreported status from actual failure. **Troubleshooting.** Recheck policy state and boundaries before retrying. **Cleanup.** Close the issue log with evidence, without deleting useful status records.

### L12. Trace a failure in CMTrace
**Objective and prerequisites.** Build an incident timeline. Use lab copies of logs from L04, L06 or L10.
1. Start with the first visible error and note time/component.
2. Compare the prior stage, then correlate the same object ID or device across applicable server and client logs.
3. Write a diagnosis, least-impact test and a verification point. Compare the next run with the original.
**Expected result.** One defensible root-cause hypothesis supported by evidence. **Troubleshooting.** Reconcile clock/timezone and rolling log files. **Cleanup.** Retain redacted copies under lab retention and remove temporary copies.
