targetScope = 'subscription'

@minLength(1)
@maxLength(32)
param environmentName string

@metadata({
  azd: {
    type: 'location'
  }
})
param location string

@minLength(1)
@maxLength(20)
param adminUsername string = 'workshopuser'

@secure()
@minLength(12)
@maxLength(123)
@description('VM administrator password. Enter it through the secure azd prompt, and do not save it in files or logs.')
param adminPassword string

@allowed([
  true
])
@description('Set to true only after you confirm your own eligibility for Windows client licensing on Azure.')
param confirmWindowsClientLicense bool

param vmSize string = 'Standard_D8s_v5'
param imageSku string = 'win11-26h2-ent'

@description('Windows VM image version. The default is latest; you can also specify a pinned numeric version.')
param imageVersion string = 'latest'

var token = uniqueString(subscription().id, environmentName, location)
var tags = {
  'azd-env-name': environmentName
  workload: 'copilot-sandbox-workshop'
}

resource group 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: 'rg-${environmentName}'
  location: location
  tags: tags
}

module workstation 'workstation.bicep' = {
  name: 'workstation'
  scope: group
  params: {
    location: location
    token: token
    tags: tags
    adminUsername: adminUsername
    adminPassword: adminPassword
    confirmWindowsClientLicense: confirmWindowsClientLicense
    vmSize: vmSize
    imageSku: imageSku
    imageVersion: imageVersion
  }
}

output AZURE_LOCATION string = location
output AZURE_RESOURCE_GROUP string = group.name
output AZURE_VM_NAME string = workstation.outputs.vmName
output AZURE_VM_ID string = workstation.outputs.vmId
output AZURE_VM_ADMIN_USERNAME string = adminUsername
output AZURE_BASTION_NAME string = workstation.outputs.bastionName
output WORKSHOP_TOOL_HELPER string = '$HOME\\scripts\\install-vm-tools.ps1'
