# Import-Utilisateurs.ps1
# Cree les comptes AD listes dans un CSV (prenom, nom, service), sans jamais stocker
# de mot de passe dans un fichier. Gere les doublons et les erreurs sans interrompre le lot.

$cheminCsv = "C:\Scripts\nouveaux-utilisateurs.csv"
$utilisateurs = Import-Csv -Path $cheminCsv

foreach ($u in $utilisateurs) {
    $prenom  = $u.Prenom
    $nom     = $u.Nom
    $service = $u.Service
    $sam     = ("$prenom.$nom").ToLower()
    $nomComplet = "$prenom $nom"
    $ouCible = "OU=$service,OU=Utilisateurs,OU=GTRtech,DC=gtrtech,DC=test"

    try {
        if (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue) {
            Write-Warning "Le compte $sam existe deja - ignore."
            continue
        }

        # Mot de passe temporaire aleatoire, genere en memoire, jamais ecrit dans un fichier
        $motDePasseTemp = -join ((48..57) + (65..90) + (97..122) + (33,35,36,37) | Get-Random -Count 14 | ForEach-Object { [char]$_ })
        $securePwd = ConvertTo-SecureString $motDePasseTemp -AsPlainText -Force

        New-ADUser -Name $nomComplet `
            -GivenName $prenom `
            -Surname $nom `
            -SamAccountName $sam `
            -UserPrincipalName "$sam@gtrtech.test" `
            -Path $ouCible `
            -AccountPassword $securePwd `
            -Enabled $true `
            -ChangePasswordAtLogon $true

        $groupeCible = "GG_$service"
        Add-ADGroupMember -Identity $groupeCible -Members $sam

        Write-Host "Cree avec succes : $sam ($service)" -ForegroundColor Green
    }
    catch {
        Write-Warning "Erreur pour $prenom $nom : $($_.Exception.Message)"
    }
}
