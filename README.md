# Azure Assessment Orchestration Tool

An interactive PowerShell-based orchestration tool for running comprehensive Azure assessments using multiple industry-standard tools.

## 🎯 Overview

This tool provides a unified interface to run three powerful Azure assessment tools:

1. **Azure Governance Visualizer (AzGovViz)** - Comprehensive Azure governance reporting including Policy, RBAC, Blueprints, and more
2. **Well-Architected Reliability Assessment (WARA)** - Detailed reliability and resiliency analysis based on Azure Well-Architected Framework
3. **PSRule for Azure** - Automated validation of Azure resources against 260+ best practice rules

## 📋 Prerequisites

### Required Software
- **PowerShell 7.0+** - [Download here](https://github.com/PowerShell/PowerShell#get-powershell)
- **Azure PowerShell Module** - Install with: `Install-Module -Name Az`

### Required Azure PowerShell Modules
```powershell
Install-Module -Name Az.Accounts
Install-Module -Name Az.ResourceGraph
```

### Azure Permissions
- **Reader** role at the Management Group level (for AzGovViz)
- **Reader** role at the Subscription level (for WARA and PSRule)
- Optional: **Directory Readers** role in Microsoft Entra ID (for enhanced AzGovViz reporting)

## 🚀 Quick Start

### 1. Clone or Download
```bash
cd /Users/arund/Downloads/Repo/Assessment_Folder
```

### 2. Run the Script
```powershell
pwsh ./Run-AzureAssessment.ps1
```

### 3. Follow the Interactive Menu
The script will:
- Check prerequisites
- Connect you to Azure (if not already connected)
- Display an interactive menu to select assessments
- Guide you through each assessment configuration

## 📖 Usage Examples

### Basic Usage (Interactive Menu)
```powershell
./Run-AzureAssessment.ps1
```

### Specify Custom Output Directory
```powershell
./Run-AzureAssessment.ps1 -OutputPath "C:\Azure-Assessments"
```

### Using Configuration File (Future Enhancement)
```powershell
./Run-AzureAssessment.ps1 -ConfigFile "./assessment-config.json"
```

## 🔧 Assessment Tools Details

### Azure Governance Visualizer (AzGovViz)
**What it does:**
- Creates visual hierarchy maps of Management Groups
- Analyzes Azure Policy assignments and compliance
- Reviews RBAC role assignments and permissions
- Identifies security risks and governance gaps
- Generates comprehensive HTML, CSV, and JSON reports

**Outputs:**
- `AzGovViz_Output/` - HTML reports, CSV exports, JSON data

**Location:** `./Azure-Governance-Visualizer/`

---

### Well-Architected Reliability Assessment (WARA)
**What it does:**
- Assesses workload reliability and resiliency
- Identifies single points of failure
- Provides actionable recommendations
- Generates detailed Excel action plans
- Creates PowerPoint executive summaries

**Outputs:**
- `WARA_Output/WARA-File-*.json` - Collected resource data
- `WARA_Output/Expert-Analysis-*.xlsx` - Detailed action plan
- `WARA_Output/WARA-Report-*.pptx` - Executive summary (Windows only)

**Location:** `./WARA/Well-Architected-Reliability-Assessment/`

---

### PSRule for Azure
**What it does:**
- Validates resources against 260+ best practice rules
- Checks Well-Architected Framework alignment
- Identifies security, performance, and cost issues
- Provides remediation guidance

**Outputs:**
- `PSRule_Output/Resources_*.json` - Exported resource data
- `PSRule_Output/PSRule_Results_*.csv` - Analysis results

**Location:** Installed as PowerShell module

## 📁 Output Structure

All outputs are organized under a date-stamped folder for easy tracking:

```
Assessment_Folder/
├── Run-AzureAssessment.ps1                    # Main orchestration script
├── README.md                                  # Documentation
├── QUICKSTART.md                              # Quick start guide
└── Assessment_Output_2025-11-23/              # Date-stamped output folder
    ├── Assessment-Log_20251123.log            # Daily log file
    ├── AzGovViz_Output/                       # AzGovViz results
    │   ├── *.html                             # Interactive reports
    │   ├── *.csv                              # Data exports
    │   └── JSON/                              # Detailed JSON data
    ├── WARA_Output/                           # WARA results
    │   ├── WARA-File-*.json                   # Collected data
    │   ├── Expert-Analysis-*.xlsx             # Action plan
    │   └── WARA-Report-*.pptx                 # Executive summary
    └── PSRule_Output/                         # PSRule results
        ├── Resources_*.json                   # Resource export
        └── PSRule_Results_*.csv               # Analysis results
```

**Benefits:**
- Automatic date organization (e.g., `Assessment_Output_2025-11-23/`)
- Historical tracking of assessment runs
- Clean separation by date

## 🎮 Interactive Menu Options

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
```

## 📝 Logging

All script activities are logged to:
- **Console** - Real-time colored output
- **Log File** - `Assessment-Log_YYYYMMDD.log` in the output directory

Log levels:
- `[Info]` - General information (White)
- `[Success]` - Successful operations (Green)
- `[Warning]` - Warnings and non-critical issues (Yellow)
- `[Error]` - Errors and failures (Red)

## ⚙️ Configuration

### Assessment-Specific Settings

#### AzGovViz Configuration
- Management Group ID (defaults to Tenant Root)
- Output path
- Optional parameters (modify script for advanced options)

#### WARA Configuration
- Tenant ID (auto-detected from context)
- Subscription ID(s)
- Resource Groups (optional)
- Tags (optional filtering)

#### PSRule Configuration
- Subscription ID
- Resource export scope

## 🔍 Troubleshooting

### Common Issues

**Issue:** "PowerShell 7.0 or higher is required"
```powershell
# Install PowerShell 7
brew install --cask powershell  # macOS
```

**Issue:** "Module not found"
```powershell
# Install missing modules
Install-Module -Name Az.Accounts -Scope CurrentUser
Install-Module -Name Az.ResourceGraph -Scope CurrentUser
```

**Issue:** "Not connected to Azure"
```powershell
# Connect manually
Connect-AzAccount
```

**Issue:** "Insufficient permissions"
- Ensure you have Reader role at the appropriate scope
- For AzGovViz: Reader at Management Group level
- For WARA/PSRule: Reader at Subscription level

## 🛡️ Security Considerations

- Assessment outputs may contain sensitive information
- Restrict access to output directories
- Review generated reports before sharing
- Use appropriate Azure RBAC roles (Reader is recommended)
- Avoid running with Owner/Contributor unless necessary

## 🤝 Contributing

Contributions are welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Test thoroughly
4. Submit a pull request

## 📚 Additional Resources

- [Azure Governance Visualizer Documentation](https://github.com/Azure/Azure-Governance-Visualizer)
- [WARA Documentation](https://azure.github.io/Azure-Proactive-Resiliency-Library-v2/tools/)
- [PSRule for Azure Documentation](https://azure.github.io/PSRule.Rules.Azure/)
- [Azure Well-Architected Framework](https://learn.microsoft.com/azure/architecture/framework/)

## 📄 License

This orchestration tool is provided as-is. Individual assessment tools maintain their own licenses:
- AzGovViz: MIT License
- WARA: MIT License
- PSRule for Azure: MIT License

## 🆘 Support

For issues specific to:
- **This orchestration tool**: Open an issue in this repository
- **AzGovViz**: https://github.com/Azure/Azure-Governance-Visualizer/issues
- **WARA**: https://github.com/Azure/Well-Architected-Reliability-Assessment/issues
- **PSRule**: https://github.com/Azure/PSRule.Rules.Azure/issues

---

**Version:** 1.0  
**Last Updated:** 2025-11-23  
**Maintained By:** Azure Assessment Team
