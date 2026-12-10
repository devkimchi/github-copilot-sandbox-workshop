# Prepare the lab Windows VM

Create a Windows VM in Azure to use instead of your personal computer.

## Default VM configuration

| Setting | Default |
| --- | --- |
| VM size | `Standard_D8s_v5` |
| Operating system | Windows 11 Enterprise Gen2 (`win11-26h2-ent`) |
| Image version | The latest version at deployment time (`latest`) |
| OS disk | 256 GiB Premium SSD |
| Administrator account | `workshopuser` |
| Security | Trusted Launch, Secure Boot, vTPM |
| Connection | Azure Bastion Developer. No public IP address is assigned to the VM |
| Outbound traffic | NAT Gateway and a dedicated Standard public IP address |
| Auto-shutdown | Deallocates the VM every day at 00:00 Korea Standard Time. Doesn't delete resources |

## Prerequisites

- [Azure Developer CLI](https://learn.microsoft.com/azure/developer/azure-developer-cli/install-azd)
- Windows: [PowerShell 7](https://learn.microsoft.com/powershell/scripting/install/install-powershell-on-windows)

## Provision the Windows VM

If you run the commands in a terminal of the GitHub Copilot app, run the following command first. On Windows, the app's terminal opens Windows PowerShell 5.1, so run `pwsh` before it, and check that `$PSVersionTable.PSVersion` shows 7.x. Some versions of the Azure Developer CLI (`azd`) recognize the app's terminal as an AI-agent environment and run without prompts, so `azd up` stops with an error instead of asking for the required information.

```bash
# zsh/bash
export AZD_NON_INTERACTIVE=false
```

```powershell
# PowerShell
$env:AZD_NON_INTERACTIVE = "false"
```

Run the following commands to provision the Windows VM in Azure.

```bash
cd ./windows-vm
azd auth login
azd up
```

Follow the prompts to enter the required information.

## Install tools on the Windows VM

When the deployment finishes, select **Connect > Bastion** for the VM in the Azure portal. The default administrator account is `workshopuser`, and the password is the one that you entered during deployment.

After you sign in to the VM, open **PowerShell as an administrator** and run the following script.

```powershell
& "$HOME/scripts/install-vm-tools.ps1"
```

Alternatively, use the `-Yes` switch to run it right away without confirmation prompts.

```powershell
& "$HOME/scripts/install-vm-tools.ps1" -Yes
```

The installation might restart the Windows VM several times. Follow the on-screen instructions to restart, and then run the `install-vm-tools.ps1` script again.

### Installed tools

The script installs the following tools in order.

| Group | Tools and components |
| --- | --- |
| Common development environment | Git, GitHub CLI, nvm-windows, PowerShell, Microsoft Visual C++ Redistributable (x64, if `vcruntime140.dll` is missing), Node.js 24.x |
| Copilot CLI | Copilot CLI |
| GitHub Copilot app | GitHub Copilot app (installed for the current user) |
| Azure Container Apps Sandboxes | Azure CLI, ACA CLI |
| Docker Sandboxes | Windows Hypervisor Platform (enabled when you specify `-EnableHypervisorPlatform`), `sbx` (Docker Sandboxes CLI) |
| Docker Desktop and Linux development environment | WSL2, Ubuntu, Docker Desktop |

After the installation finishes, run the following commands to check the installed tools. The GitHub Copilot app is a desktop app, so check for it in the WinGet list of installed packages. For the Visual C++ Redistributable, check that the `vcruntime140.dll` file exists (`True`).

```powershell
git --version
gh --version
pwsh --version
Test-Path "$env:WINDIR/System32/vcruntime140.dll"
nvm --version
node --version
npm --version
copilot --version
winget list --id GitHub.CopilotApp --exact --source winget
az --version
aca --version
sbx --version
wsl --version
docker --version
```
