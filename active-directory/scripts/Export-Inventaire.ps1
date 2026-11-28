# Export-Inventaire.ps1
# Exporte un instantane des utilisateurs et des groupes de l'OU GTRtech vers deux CSV dates,
# pour garder une trace auditable de l'etat de l'annuaire a un instant donne.

$dateExport = Get-Date -Format "yyyy-MM-dd"

# --- Utilisateurs ---
Get-ADUser -Filter * -SearchBase "OU=GTRtech,DC=gtrtech,DC=test" -Properties Enabled, DistinguishedName |
    Select-Object Name, SamAccountName, Enabled, DistinguishedName |
    Export-Csv -Path "C:\Scripts\inventaire-utilisateurs-$dateExport.csv" -NoTypeInformation -Encoding UTF8

# --- Groupes ---
Get-ADGroup -Filter * -SearchBase "OU=Groupes,OU=GTRtech,DC=gtrtech,DC=test" -Properties Members |
    ForEach-Object {
        [PSCustomObject]@{
            Nom     = $_.Name
            Etendue = $_.GroupScope
            Membres = ($_.Members | ForEach-Object { ($_ -split ',')[0] -replace '^CN=', '' }) -join '; '
        }
    } |
    Export-Csv -Path "C:\Scripts\inventaire-groupes-$dateExport.csv" -NoTypeInformation -Encoding UTF8

Write-Host "Export termine : inventaire-utilisateurs-$dateExport.csv et inventaire-groupes-$dateExport.csv dans C:\Scripts" -ForegroundColor Green
