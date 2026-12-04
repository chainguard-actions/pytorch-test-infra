# Stubs for Windows-only CIM cmdlets so the action's PowerShell can run on a
# Linux act runner. They report "no ssh sessions", so the drain loop ends at once.
function Get-CimInstance { }
function Get-CimAssociatedInstance { }
