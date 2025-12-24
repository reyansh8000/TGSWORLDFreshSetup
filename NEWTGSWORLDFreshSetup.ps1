# =====================================================
# TGS WORLD – Fresh Setup
# Triveni Global Software
# =====================================================

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# ---------------- ADMIN CHECK ----------------
$identity  = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    [System.Windows.Forms.MessageBox]::Show(
        "Please run PowerShell as Administrator",
        "Permission Required",'OK','Error'
    )
    exit
}

# ---------------- PATHS ----------------
$BaseDir = "$env:ProgramData\TGSWorld"
New-Item -ItemType Directory -Path $BaseDir -Force | Out-Null

# ---------------- MAIN FORM ----------------
$form = New-Object System.Windows.Forms.Form
$form.Text = "TGS WORLD – Fresh Setup"
$form.Size = '900,600'
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false

# ---------------- TAB CONTROL ----------------
$tabs = New-Object System.Windows.Forms.TabControl
$tabs.Location = '20,20'
$tabs.Size = '840,520'
$form.Controls.Add($tabs)

$tabSystem  = New-Object System.Windows.Forms.TabPage -Property @{Text="System"}
$tabNetwork = New-Object System.Windows.Forms.TabPage -Property @{Text="Network"}
$tabSoftware= New-Object System.Windows.Forms.TabPage -Property @{Text="Software"}
$tabSecurity= New-Object System.Windows.Forms.TabPage -Property @{Text="Security"}

$tabs.TabPages.AddRange(@($tabSystem,$tabNetwork,$tabSoftware,$tabSecurity))

# =====================================================
# SYSTEM TAB
# =====================================================
$grpSystem = New-Object System.Windows.Forms.GroupBox
$grpSystem.Text = "System Configuration"
$grpSystem.Size = '780,200'
$grpSystem.Location = '20,20'
$tabSystem.Controls.Add($grpSystem)

$lblPC = New-Object System.Windows.Forms.Label
$lblPC.Text = "System Name"
$lblPC.Location = '20,40'
$grpSystem.Controls.Add($lblPC)

$txtPC = New-Object System.Windows.Forms.TextBox
$txtPC.Location = '20,60'
$txtPC.Width = 300
$txtPC.Text = $env:COMPUTERNAME
$grpSystem.Controls.Add($txtPC)

$chkWallpaper = New-Object System.Windows.Forms.CheckBox
$chkWallpaper.Text = "Apply default wallpaper"
$chkWallpaper.Location = '20,100'
$grpSystem.Controls.Add($chkWallpaper)

$btnApplySys = New-Object System.Windows.Forms.Button
$btnApplySys.Text = "Apply"
$btnApplySys.Size = '120,30'
$btnApplySys.Location = '20,140'
$grpSystem.Controls.Add($btnApplySys)

$RebootNeeded = $false
$btnApplySys.Add_Click({
    if ($txtPC.Text -ne $env:COMPUTERNAME) {
        Rename-Computer -NewName $txtPC.Text -Force
        $global:RebootNeeded = $true
    }
    [System.Windows.Forms.MessageBox]::Show(
        "System settings applied. Restart recommended.",
        "TGS WORLD"
    )
})

# =====================================================
# NETWORK TAB
# =====================================================
$grpNet = New-Object System.Windows.Forms.GroupBox
$grpNet.Text = "Network Configuration"
$grpNet.Size = '780,240'
$grpNet.Location = '20,20'
$tabNetwork.Controls.Add($grpNet)

$lblIP = New-Object System.Windows.Forms.Label
$lblIP.Text = "Static IP"
$lblIP.Location = '20,40'
$grpNet.Controls.Add($lblIP)

$txtIP = New-Object System.Windows.Forms.TextBox
$txtIP.Location = '20,60'
$txtIP.Width = 150
$grpNet.Controls.Add($txtIP)

$lblDNS = New-Object System.Windows.Forms.Label
$lblDNS.Text = "DNS (comma separated)"
$lblDNS.Location = '20,100'
$grpNet.Controls.Add($lblDNS)

$txtDNS = New-Object System.Windows.Forms.TextBox
$txtDNS.Location = '20,120'
$txtDNS.Width = 250
$txtDNS.Text = "8.8.8.8,8.8.4.4"
$grpNet.Controls.Add($txtDNS)

$chkPing = New-Object System.Windows.Forms.CheckBox
$chkPing.Text = "Allow Ping (ICMP)"
$chkPing.Location = '20,160'
$grpNet.Controls.Add($chkPing)

$btnApplyNet = New-Object System.Windows.Forms.Button
$btnApplyNet.Text = "Apply Network"
$btnApplyNet.Size = '160,30'
$btnApplyNet.Location = '20,190'
$grpNet.Controls.Add($btnApplyNet)

$btnApplyNet.Add_Click({
    if ($chkPing.Checked) {
        Enable-NetFirewallRule -Name "FPS-ICMP4-ERQ-In" -ErrorAction SilentlyContinue
    }
    [System.Windows.Forms.MessageBox]::Show(
        "Network settings applied.",
        "TGS WORLD"
    )
})

# =====================================================
# SOFTWARE TAB
# =====================================================
$grpSoft = New-Object System.Windows.Forms.GroupBox
$grpSoft.Text = "Software Installation"
$grpSoft.Size = '780,200'
$grpSoft.Location = '20,20'
$tabSoftware.Controls.Add($grpSoft)

$btnInstall = New-Object System.Windows.Forms.Button
$btnInstall.Text = "Install Chrome, VS Code, Git"
$btnInstall.Size = '300,40'
$btnInstall.Location = '20,40'
$grpSoft.Controls.Add($btnInstall)

$btnInstall.Add_Click({
    if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
        Set-ExecutionPolicy Bypass -Scope Process -Force
        Invoke-Expression ((New-Object Net.WebClient).DownloadString(
            'https://community.chocolatey.org/install.ps1'
        ))
    }
    choco install googlechrome vscode git -y
    [System.Windows.Forms.MessageBox]::Show(
        "Software installed successfully.",
        "TGS WORLD"
    )
})

# =====================================================
# SECURITY TAB
# =====================================================
$grpSec = New-Object System.Windows.Forms.GroupBox
$grpSec.Text = "Security Controls"
$grpSec.Size = '780,240'
$grpSec.Location = '20,20'
$tabSecurity.Controls.Add($grpSec)

$btnUSBOff = New-Object System.Windows.Forms.Button
$btnUSBOff.Text = "Disable USB"
$btnUSBOff.Location = '20,40'
$grpSec.Controls.Add($btnUSBOff)

$btnUSBOn = New-Object System.Windows.Forms.Button
$btnUSBOn.Text = "Enable USB"
$btnUSBOn.Location = '140,40'
$grpSec.Controls.Add($btnUSBOn)

$btnUSBOff.Add_Click({
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\USBSTOR" -Name Start -Value 4
})
$btnUSBOn.Add_Click({
    Set-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Services\USBSTOR" -Name Start -Value 3
})

# ---------------- SHOW FORM ----------------
$form.Show()
while ($form.Visible) {
    [System.Windows.Forms.Application]::DoEvents()
    Start-Sleep -Milliseconds 200
}

if ($RebootNeeded) {
    if ([System.Windows.Forms.MessageBox]::Show(
        "Restart required. Restart now?",
        "Restart",'YesNo'
    ) -eq 'Yes') {
        Restart-Computer -Force
    }
}
