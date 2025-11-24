# 🚀 Quick Start Guide - Azure Assessment Tool

## ⚡ 5-Minute Setup

### Step 1: Prerequisites Check
```bash
# Verify PowerShell 7+ is installed
pwsh --version

# If not installed on macOS:
brew install --cask powershell
```

### Step 2: Install Required Modules
```powershell
# Launch PowerShell
pwsh

# Install Azure modules
Install-Module -Name Az.Accounts -Scope CurrentUser
Install-Module -Name Az.ResourceGraph -Scope CurrentUser
```

### Step 3: Run the Assessment Tool
```bash
cd /Users/arund/Downloads/Repo/Assessment_Folder
pwsh ./Run-AzureAssessment.ps1
```

## 📱 Interactive Menu Guide

When you run the script, you'll see:

```
═══════════════════════════════════════════════════════════════
    Azure Assessment Orchestration Tool
═══════════════════════════════════════════════════════════════

Available Assessments:
  [1] Azure Governance Visualizer (AzGovViz)
  [2] Well-Architected Reliability Assessment (WARA)
  [3] PSRule for Azure
  [4] Run All Assessments
  [0] Exit

Select an option:
```

### Option 1: Azure Governance Visualizer
- **Input Required:** Management Group ID (or press Enter for Tenant Root)
- **Duration:** 5-15 minutes (depending on tenant size)
- **Output:** HTML reports, CSV exports, JSON data
- **Best For:** Governance overview, policy compliance, RBAC analysis

### Option 2: WARA Assessment
- **Input Required:** Subscription ID
- **Duration:** 10-30 minutes (depending on resources)
- **Output:** JSON data, Excel action plan, PowerPoint report
- **Best For:** Reliability analysis, resiliency recommendations

### Option 3: PSRule for Azure
- **Input Required:** Subscription ID
- **Duration:** 5-10 minutes
- **Output:** CSV results with pass/fail status
- **Best For:** Quick compliance check, best practice validation

### Option 4: Run All Assessments
- Runs all three assessments sequentially
- **Duration:** 20-55 minutes total
- **Best For:** Comprehensive analysis

## 📂 Where to Find Results

All outputs are organized under a date-stamped folder:

```
Assessment_Folder/
└── Assessment_Output_2025-11-23/      ← Date-stamped folder (auto-created)
    ├── Assessment-Log_20251123.log    ← Today's log
    ├── AzGovViz_Output/               ← HTML, CSV, JSON reports
    ├── WARA_Output/                   ← Excel & PowerPoint reports
    └── PSRule_Output/                 ← CSV validation results
```

## 🎯 Common Usage Scenarios

### Scenario 1: Quick Governance Check
```
Select: [1] AzGovViz
Input: [Press Enter] (uses Tenant Root)
Review: Open AzGovViz_Output/*.html
```

### Scenario 2: Workload Reliability Review
```
Select: [2] WARA
Input: Your subscription ID
Review: Open WARA_Output/Expert-Analysis-*.xlsx
```

### Scenario 3: Compliance Validation
```
Select: [3] PSRule
Input: Your subscription ID
Review: Open PSRule_Output/PSRule_Results_*.csv
```

### Scenario 4: Complete Assessment
```
Select: [4] Run All
Follow prompts for each tool
Review all output directories
```

## 🔧 Troubleshooting Quick Fixes

### "Not connected to Azure"
```powershell
Connect-AzAccount
# Then run the script again
```

### "Module not found"
```powershell
Install-Module -Name Az -Scope CurrentUser
```

### "Access Denied"
- You need Reader role on the subscription/management group
- Contact your Azure administrator

## 💡 Pro Tips

1. **Run during off-hours** - Assessments query Azure APIs extensively
2. **Start with one subscription** - Test WARA/PSRule on a single sub first
3. **Review logs** - Check `Assessment-Log_*.log` if something fails
4. **Keep outputs organized** - Use `-OutputPath` to specify custom location
5. **WARA reporting requires Windows** - PowerPoint generation needs Windows + Office

## 📞 Need Help?

- Check the full [README.md](README.md) for detailed documentation
- Review log files for error details
- Verify Azure permissions (Reader role minimum)
- Ensure PowerShell 7+ and Az modules are installed

---

**Ready to start?** Run: `pwsh ./Run-AzureAssessment.ps1` 🚀
