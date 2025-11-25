# Azure Governance Visualizer - Management Group Hierarchy

23-Nov-2025 22:20:09 (EST5EDT)

## HierarchyMap (Mermaid)

::: mermaid
    graph TD;
TenantRoot("TenantRoot") --> 01c9c0cb-6231-4021-89ef-3f15739368de("Tenant Root Group<br/>01c9c0cb-6231-4021-89ef-3f15739368de")
01c9c0cb-6231-4021-89ef-3f15739368de("Tenant Root Group<br/>01c9c0cb-6231-4021-89ef-3f15739368de") --> IndrasolCorp("Indrasol Corporate Group<br/>IndrasolCorp")

IndrasolCorp("Indrasol Corporate Group<br/>IndrasolCorp") --> SubsOfIndrasolCorp("1")

 classDef mgr fill:#D9F0FF,stroke:#56595E,color:#000000,stroke-width:1px;
 classDef subs fill:#EEEEEE,stroke:#56595E,color:#000000,stroke-width:1px; classDef mgrprnts fill:#FFFFFF,stroke:#56595E,color:#000000,stroke-width:1px;
 class 01c9c0cb-6231-4021-89ef-3f15739368de,IndrasolCorp mgr;
 class SubsOfIndrasolCorp subs;class ''01c9c0cb-6231-4021-89ef-3f15739368de'','01c9c0cb-6231-4021-89ef-3f15739368de' mgrprnts;
:::
## Summary

Total Management Groups: 2 (depth 1)\
Total Subscriptions: 1\
Total Custom Policy definitions: 1\
Total Custom PolicySet definitions: 0\
Total Policy assignments: 0\
Total Policy assignments ManagementGroups 0\
Total Policy assignments Subscriptions 0\
Total Policy assignments ResourceGroups: 0\
Total Custom Role definitions: 1\
Total Role assignments: 90\
Total Role assignments (Tenant): 2\
Total Role assignments (ManagementGroups): 2\
Total Role assignments (Subscriptions): 13\
Total Role assignments (ResourceGroups and Resources): 73\
Total Blueprint definitions: 0\
Total Blueprint assignments: 0\
Total Resources: 52\
Total Resource Types: 23

## Hierarchy Table

| **MgLevel** | **MgName** | **MgId** | **MgParentName** | **MgParentId** | **SubName** | **SubId** |
|-------------|-------------|-------------|-------------|-------------|-------------|-------------|
| 0 | Tenant Root Group | 01c9c0cb-6231-4021-89ef-3f15739368de | TenantRoot | TenantRoot | none | none |
| 1 | Indrasol Corporate Group | IndrasolCorp | Tenant Root Group | 01c9c0cb-6231-4021-89ef-3f15739368de | Indrasol | 9e23ff7c-2eb1-4521-9d68-b76331cb4d92 |

