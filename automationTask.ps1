Param (
    [string] $region ="EU",
    [string] $orgId,
    [string] $IdProject,
    [string] $csvPath
)
Start-Transcript -Path "C:\temp\quest_log.txt" -Append
Import-Module OdmApi
 

# 1. Connessione Interattiva
# Lo script si fermerà qui e aprirà la finestra Microsoft.
# Tu metti password e MFA, poi lui prosegue da solo.
Write-Host -ForegroundColor Cyan
Connect-OdmService -Region $region -UseIntegratedWindowsAuth

# 2. Selezione Organizzazione
# Inserisci l'ID che hai trovato con Get-OdmOrganization
#$orgId = "1d6dcea4-501c-c832-d2ef-76acd531de8e"
Select-OdmOrganization -OrganizationId $orgId
 
# selezione progetto
#$IdProject ="CJQP9ZoBdDB30CHfvpbY"
Select-OdmProject  -ProjectId $IdProject
 
# # id collection pilot wave cut over
# $IdCollection ="6timJ5sBMi1u1xVEl689"
 
# 3. Caricamento del Bulk dal CSV
#$csvPath = "C:\Users\MarcoDiCicco\OneDrive - AGIC\Desktop\exportTask.csv"
 
 
 
if (Test-Path $csvPath) {
    $tasks = Import-Csv -Path $csvPath -Delimiter ";"
    Write-Host "Trovati $($tasks.Count) task da processare nel file CSV." -ForegroundColor Yellow
 
 
    foreach ($row in $tasks) {
        $id = $row.Id
       
   
       
        Write-Host "Avvio task in corso: $id..." -NoNewline
        try {
           
            Start-OdmTask -Task $id
            Write-Host " [COMPLETATO]" -ForegroundColor Green
        } catch {
            Write-Host " [FALLITO]" -ForegroundColor Red
            Write-Warning "Errore sul task $id : $($_.Exception.Message)"
        }
    }
} else {
    Write-Error "File CSV non trovato in $csvPath. Crea il file e riprova."
}
 
Write-Host "Procedura Bulk terminata. Puoi chiudere la finestra." -ForegroundColor White -BackgroundColor DarkGreen
Stop-Transcript
 

