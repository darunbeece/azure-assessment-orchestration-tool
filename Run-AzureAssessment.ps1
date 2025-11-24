<#
.SYNOPSIS
    Unified Azure Assessment Orchestration Script

.DESCRIPTION
    This script provides an interactive menu to run various Azure assessment tools:
    - Azure Governance Visualizer (AzGovViz)
    - Well-Architected Reliability Assessment (WARA)
    - PSRule for Azure

.PARAMETER OutputPath
    Optional path for assessment outputs. Defaults to current directory.

.PARAMETER ConfigFile
    Optional configuration file path for predefined settings.

.EXAMPLE
    .\Run-AzureAssessment.ps1
    
.EXAMPLE
    .\Run-AzureAssessment.ps1 -OutputPath "C:\Assessments"

.NOTES
    Version: 1.0
    Author: Azure Assessment Team
    Requires: PowerShell 7.0+, Az PowerShell Module
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$OutputPath = (Get-Location).Path,
    
    [Parameter(Mandatory = $false)]
    [string]$ConfigFile
)

#region Functions

function Write-Banner {
    Clear-Host
    Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "    Azure Assessment Orchestration Tool" -ForegroundColor Green
    Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
}

function Write-Log {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Message,
        
        [Parameter(Mandatory = $false)]
        [ValidateSet('Info', 'Success', 'Warning', 'Error')]
        [string]$Level = 'Info'
    )
    
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] [$Level] $Message"
    
    # Console output with colors
    switch ($Level) {
        'Success' { Write-Host $logMessage -ForegroundColor Green }
        'Warning' { Write-Host $logMessage -ForegroundColor Yellow }
        'Error' { Write-Host $logMessage -ForegroundColor Red }
        default { Write-Host $logMessage -ForegroundColor White }
    }
    
    # File logging
    $logFile = Join-Path $OutputPath "Assessment-Log_$(Get-Date -Format 'yyyyMMdd').log"
    Add-Content -Path $logFile -Value $logMessage
}

function Test-Prerequisites {
    Write-Log "Checking prerequisites..." -Level Info
    
    # Check PowerShell version
    if ($PSVersionTable.PSVersion.Major -lt 7) {
        Write-Log "PowerShell 7.0 or higher is required. Current version: $($PSVersionTable.PSVersion)" -Level Error
        return $false
    }
    Write-Log "PowerShell version: $($PSVersionTable.PSVersion) ✓" -Level Success
    
    # Check for Az modules
    $requiredModules = @('Az.Accounts', 'Az.ResourceGraph')
    foreach ($module in $requiredModules) {
        if (-not (Get-Module -ListAvailable -Name $module)) {
            Write-Log "Required module '$module' not found. Please install: Install-Module -Name $module" -Level Error
            return $false
        }
        Write-Log "Module '$module' found ✓" -Level Success
    }
    
    return $true
}

function Connect-AzureAccount {
    Write-Log "Checking Azure connection..." -Level Info
    
    try {
        $context = Get-AzContext -ErrorAction SilentlyContinue
        
        if (-not $context) {
            Write-Log "Not connected to Azure. Initiating login..." -Level Warning
            Connect-AzAccount
            $context = Get-AzContext
        }
        
        Write-Log "Connected to Azure as: $($context.Account.Id)" -Level Success
        Write-Log "Tenant: $($context.Tenant.Id)" -Level Info
        Write-Log "Subscription: $($context.Subscription.Name) ($($context.Subscription.Id))" -Level Info
        
        return $context
    }
    catch {
        Write-Log "Failed to connect to Azure: $($_.Exception.Message)" -Level Error
        return $null
    }
}

function Show-MainMenu {
    Write-Host ""
    Write-Host "Available Assessments:" -ForegroundColor Cyan
    Write-Host "  [1] Azure Governance Visualizer (AzGovViz)" -ForegroundColor White
    Write-Host "  [2] Well-Architected Reliability Assessment (WARA)" -ForegroundColor White
    Write-Host "  [3] PSRule for Azure" -ForegroundColor White
    Write-Host "  [4] Run All Assessments" -ForegroundColor Yellow
    Write-Host "  [0] Exit" -ForegroundColor Red
    Write-Host ""
}

function Start-AzGovVizAssessment {
    param(
        [Parameter(Mandatory = $true)]
        $AzContext
    )
    
    Write-Log "Starting Azure Governance Visualizer Assessment..." -Level Info
    
    $scriptPath = Join-Path $PSScriptRoot "AzGovViz/Azure-Governance-Visualizer/pwsh/AzGovVizParallel.ps1"
    
    if (-not (Test-Path $scriptPath)) {
        Write-Log "AzGovViz script not found at: $scriptPath" -Level Error
        return $false
    }
    
    try {
        Write-Host ""
        Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host "  Azure Governance Visualizer Configuration" -ForegroundColor Green
        Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host ""
        
        # Get Management Group ID
        $mgId = Read-Host "Enter Management Group ID (or press Enter for Tenant Root)"
        if ([string]::IsNullOrWhiteSpace($mgId)) {
            $mgId = $AzContext.Tenant.Id
        }
        
        Write-Log "Running AzGovViz for Management Group: $mgId" -Level Info
        
        $azGovVizOutput = Join-Path $OutputPath "AzGovViz_Output"
        if (-not (Test-Path $azGovVizOutput)) {
            New-Item -ItemType Directory -Path $azGovVizOutput -Force | Out-Null
        }
        
        # Run AzGovViz
        & $scriptPath -ManagementGroupId $mgId -OutputPath $azGovVizOutput
        
        if ($LASTEXITCODE -eq 0 -or $?) {
            Write-Log "AzGovViz assessment completed successfully!" -Level Success
            Write-Log "Output location: $azGovVizOutput" -Level Info
            return $true
        }
        else {
            Write-Log "AzGovViz assessment completed with warnings or errors" -Level Warning
            return $false
        }
    }
    catch {
        Write-Log "Error running AzGovViz: $($_.Exception.Message)" -Level Error
        return $false
    }
}

function Start-WARAAssessment {
    param(
        [Parameter(Mandatory = $true)]
        $AzContext
    )
    
    Write-Log "Starting WARA (Well-Architected Reliability Assessment)..." -Level Info
    
    try {
        # Check if WARA module is installed
        if (-not (Get-Module -ListAvailable -Name WARA)) {
            Write-Log "WARA module not found. Installing from PowerShell Gallery..." -Level Warning
            Install-Module -Name WARA -Scope CurrentUser -Force -AllowClobber
        }
        
        Import-Module WARA -Force
        Write-Log "WARA module loaded successfully" -Level Success
        
        Write-Host ""
        Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host "  WARA Configuration" -ForegroundColor Green
        Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host ""
        
        $tenantId = $AzContext.Tenant.Id
        $subscriptionId = Read-Host "Enter Subscription ID (or press Enter for current: $($AzContext.Subscription.Id))"
        if ([string]::IsNullOrWhiteSpace($subscriptionId)) {
            $subscriptionId = $AzContext.Subscription.Id
        }
        
        Write-Log "Running WARA Collector for Subscription: $subscriptionId" -Level Info
        
        $waraOutput = Join-Path $OutputPath "WARA_Output"
        if (-not (Test-Path $waraOutput)) {
            New-Item -ItemType Directory -Path $waraOutput -Force | Out-Null
        }
        
        Push-Location $waraOutput
        
        try {
            # Run WARA Collector
            Write-Log "Step 1/3: Running WARA Collector..." -Level Info
            Start-WARACollector -TenantID $tenantId -SubscriptionIds "/subscriptions/$subscriptionId"
            
            # Find the generated JSON file (WARA uses hyphens in filename)
            $jsonFiles = Get-ChildItem -Path $waraOutput -Filter "WARA-File-*.json" | Sort-Object LastWriteTime -Descending
            
            if ($jsonFiles.Count -eq 0) {
                Write-Log "No WARA JSON file found. Collector may have failed." -Level Error
                return $false
            }
            
            $jsonFile = $jsonFiles[0].FullName
            Write-Log "WARA data collected: $($jsonFiles[0].Name)" -Level Success
            
            # Run WARA Analyzer
            Write-Log "Step 2/3: Running WARA Analyzer..." -Level Info
            Start-WARAAnalyzer -JSONFile $jsonFile
            
            # Find the generated Excel file
            $excelFiles = Get-ChildItem -Path $waraOutput -Filter "Expert-Analysis-*.xlsx" | Sort-Object LastWriteTime -Descending
            
            if ($excelFiles.Count -gt 0) {
                Write-Log "WARA analysis completed: $($excelFiles[0].Name)" -Level Success
                
                # Optionally run WARA Report (requires Windows with PowerPoint)
                if ($IsWindows) {
                    $runReport = Read-Host "Generate PowerPoint report? (requires Microsoft PowerPoint) [Y/N]"
                    if ($runReport -eq 'Y' -or $runReport -eq 'y') {
                        Write-Log "Step 3/3: Running WARA Report..." -Level Info
                        Start-WARAReport -ExpertAnalysisFile $excelFiles[0].FullName
                        Write-Log "WARA report generated successfully!" -Level Success
                    }
                }
            }
            
            Write-Log "WARA assessment completed successfully!" -Level Success
            Write-Log "Output location: $waraOutput" -Level Info
            return $true
        }
        finally {
            Pop-Location
        }
    }
    catch {
        Write-Log "Error running WARA: $($_.Exception.Message)" -Level Error
        return $false
    }
}

function Start-PSRuleAssessment {
    param(
        [Parameter(Mandatory = $true)]
        $AzContext
    )
    
    Write-Log "Starting PSRule Assessment..." -Level Info
    
    try {
        # Ensure PSRule.Rules.Azure module is available
        if (-not (Get-Module -ListAvailable -Name PSRule.Rules.Azure)) {
            Write-Log "PSRule.Rules.Azure module not found. Installing..." -Level Warning
            Install-Module -Name PSRule.Rules.Azure -Scope CurrentUser -Force -AllowClobber
        }
        Import-Module PSRule.Rules.Azure -Force
        Write-Log "PSRule.Rules.Azure module loaded successfully" -Level Success
        
        Write-Host ""
        Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host "  PSRule Assessment Configuration" -ForegroundColor Green
        Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host ""
        
        Write-Host "Select PSRule scan type:" -ForegroundColor Yellow
        Write-Host "  [1] Azure Resources (Live environment scan)" -ForegroundColor White
        Write-Host "  [2] Terraform Code (Infrastructure as Code scan)" -ForegroundColor White
        Write-Host "  [3] Both" -ForegroundColor White
        $scanType = Read-Host "Select option [1-3]"
        
        $psruleOutput = Join-Path $OutputPath "PSRule_Output"
        if (-not (Test-Path $psruleOutput)) { New-Item -ItemType Directory -Path $psruleOutput -Force | Out-Null }
        
        $success = $true
        
        # Azure Resources Scan
        if ($scanType -eq '1' -or $scanType -eq '3') {
            Write-Host ""
            Write-Host "─────────────────────────────────────────────────────────────" -ForegroundColor Cyan
            Write-Host "  Azure Resources Scan" -ForegroundColor Yellow
            Write-Host "─────────────────────────────────────────────────────────────" -ForegroundColor Cyan
            
            $subscriptionId = Read-Host "Enter Subscription ID (or press Enter for current: $($AzContext.Subscription.Id))"
            if ([string]::IsNullOrWhiteSpace($subscriptionId)) { $subscriptionId = $AzContext.Subscription.Id }
            
            Write-Log "Running PSRule for Azure Resources in Subscription: $subscriptionId" -Level Info
            
            Write-Log "Exporting Azure resources..." -Level Info
            $exportPath = Join-Path $psruleOutput "Azure_Resources_$(Get-Date -Format 'yyyyMMdd_HHmmss').json"
            Export-AzRuleData -Subscription $subscriptionId -OutputPath $exportPath
            
            Write-Log "Running PSRule analysis on Azure resources..." -Level Info
            $azureResultPath = Join-Path $psruleOutput "PSRule_Azure_Results_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
            $exportPath | Assert-PSRule -Module PSRule.Rules.Azure -OutputFormat Csv -OutputPath $azureResultPath
            
            Write-Log "Azure resources assessment completed!" -Level Success
            Write-Log "Results saved to: $azureResultPath" -Level Info
        }
        
        # Terraform Code Scan
        if ($scanType -eq '2' -or $scanType -eq '3') {
            Write-Host ""
            Write-Host "─────────────────────────────────────────────────────────────" -ForegroundColor Cyan
            Write-Host "  Terraform Code Scan" -ForegroundColor Yellow
            Write-Host "─────────────────────────────────────────────────────────────" -ForegroundColor Cyan
            
            $terraformPath = Read-Host "Enter path to Terraform repository (or press Enter for current directory)"
            if ([string]::IsNullOrWhiteSpace($terraformPath)) { $terraformPath = (Get-Location).Path }
            if (-not [System.IO.Path]::IsPathRooted($terraformPath)) { $terraformPath = Join-Path (Get-Location).Path $terraformPath }
            
            if (-not (Test-Path $terraformPath)) {
                Write-Log "Terraform path not found: $terraformPath" -Level Error
                $success = $false
            }
            else {
                $tfFiles = Get-ChildItem -Path $terraformPath -Filter "*.tf" -Recurse -ErrorAction SilentlyContinue
                if ($tfFiles.Count -eq 0) {
                    Write-Log "No Terraform files (*.tf) found in: $terraformPath" -Level Warning
                    Write-Log "Skipping Terraform scan" -Level Warning
                }
                else {
                    Write-Log "Found $($tfFiles.Count) Terraform files" -Level Info
                    Write-Log "Running PSRule analysis on Terraform code..." -Level Info
                    
                    $terraformResultPath = Join-Path $psruleOutput "PSRule_Terraform_Results_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
                    Invoke-PSRule -InputPath $terraformPath -Module PSRule.Rules.Azure -Baseline 'Azure.All' -OutputFormat Csv -OutputPath $terraformResultPath -ErrorAction Continue
                    
                    if (Test-Path $terraformResultPath) {
                        Write-Log "Terraform code assessment completed!" -Level Success
                        Write-Log "Results saved to: $terraformResultPath" -Level Info
                        
                        $results = Import-Csv $terraformResultPath
                        $failCount = ($results | Where-Object { $_.Outcome -eq 'Fail' }).Count
                        $passCount = ($results | Where-Object { $_.Outcome -eq 'Pass' }).Count
                        
                        Write-Host ""
                        Write-Host "Terraform Scan Summary:" -ForegroundColor Cyan
                        Write-Host "  Total Rules Evaluated: $($results.Count)" -ForegroundColor White
                        Write-Host "  Passed: $passCount" -ForegroundColor Green
                        Write-Host "  Failed: $failCount" -ForegroundColor $(if ($failCount -gt 0) { 'Red' } else { 'Green' })
                    }
                    else {
                        Write-Log "Terraform scan did not generate results file" -Level Warning
                        $success = $false
                    }
                }
            }
        }
        
        if ($success) {
            Write-Log "PSRule assessment completed successfully!" -Level Success
            Write-Log "Output location: $psruleOutput" -Level Info
        }
        
        return $success
    }
    catch {
        Write-Log "Error running PSRule: $($_.Exception.Message)" -Level Error
        Write-Log "Stack trace: $($_.ScriptStackTrace)" -Level Error
        return $false
    }
}

function Start-AllAssessments {
    param(
        [Parameter(Mandatory = $true)]
        $AzContext
    )
    
    Write-Log "Starting all assessments..." -Level Info
    
    $results = @{
        AzGovViz = $false
        WARA     = $false
        PSRule   = $false
    }
    
    # Run AzGovViz
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  [1/3] Azure Governance Visualizer" -ForegroundColor Yellow
    Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    $results.AzGovViz = Start-AzGovVizAssessment -AzContext $AzContext
    
    # Run WARA
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  [2/3] Well-Architected Reliability Assessment" -ForegroundColor Yellow
    Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    $results.WARA = Start-WARAAssessment -AzContext $AzContext
    
    # Run PSRule
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  [3/3] PSRule for Azure" -ForegroundColor Yellow
    Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    $results.PSRule = Start-PSRuleAssessment -AzContext $AzContext
    
    # Summary
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "  Assessment Summary" -ForegroundColor Green
    Write-Host "═══════════════════════════════════════════════════════════════" -ForegroundColor Cyan
    
    foreach ($assessment in $results.GetEnumerator()) {
        $status = if ($assessment.Value) { "✓ SUCCESS" } else { "✗ FAILED" }
        $color = if ($assessment.Value) { "Green" } else { "Red" }
        Write-Host "  $($assessment.Key): $status" -ForegroundColor $color
    }
    
    Write-Host ""
}

#endregion

#region Main Script

try {
    Write-Banner
    
    # Check prerequisites
    if (-not (Test-Prerequisites)) {
        Write-Log "Prerequisites check failed. Please install required modules and try again." -Level Error
        exit 1
    }
    
    # Create date-stamped output directory
    $dateFolder = "Assessment_Output_" + (Get-Date -Format "yyyy-MM-dd")
    $OutputPath = Join-Path $OutputPath $dateFolder
    
    if (-not (Test-Path $OutputPath)) {
        New-Item -ItemType Directory -Path $OutputPath -Force | Out-Null
        Write-Log "Created date-stamped output directory: $OutputPath" -Level Success
    }
    else {
        Write-Log "Using existing output directory: $OutputPath" -Level Info
    }
    
    # Connect to Azure
    $azContext = Connect-AzureAccount
    if (-not $azContext) {
        Write-Log "Failed to connect to Azure. Exiting." -Level Error
        exit 1
    }
    
    # Main menu loop
    $exit = $false
    while (-not $exit) {
        Write-Banner
        Write-Host "Current Azure Context:" -ForegroundColor Yellow
        Write-Host "  Account: $($azContext.Account.Id)" -ForegroundColor White
        Write-Host "  Subscription: $($azContext.Subscription.Name)" -ForegroundColor White
        Write-Host "  Output Path: $OutputPath" -ForegroundColor White
        
        Show-MainMenu
        
        $choice = Read-Host "Select an option"
        
        switch ($choice) {
            '1' {
                Start-AzGovVizAssessment -AzContext $azContext
                Read-Host "`nPress Enter to continue"
            }
            '2' {
                Start-WARAAssessment -AzContext $azContext
                Read-Host "`nPress Enter to continue"
            }
            '3' {
                Start-PSRuleAssessment -AzContext $azContext
                Read-Host "`nPress Enter to continue"
            }
            '4' {
                Start-AllAssessments -AzContext $azContext
                Read-Host "`nPress Enter to continue"
            }
            '0' {
                Write-Log "Exiting Azure Assessment Tool. Goodbye!" -Level Info
                $exit = $true
            }
            default {
                Write-Host "Invalid option. Please try again." -ForegroundColor Red
                Start-Sleep -Seconds 2
            }
        }
    }
}
catch {
    Write-Log "Unexpected error: $($_.Exception.Message)" -Level Error
    Write-Log "Stack trace: $($_.ScriptStackTrace)" -Level Error
    exit 1
}

#endregion
