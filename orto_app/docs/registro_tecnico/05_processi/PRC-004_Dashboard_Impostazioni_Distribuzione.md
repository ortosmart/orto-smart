# PRC-004 - Dashboard, impostazioni e distribuzione

## Metadati

- Sessione: S046
- Provenienza: STEP 273-274
- Macroblocchi: V1-15, V1-16, V1-17, V1-18

## 1. Dashboard - V1-15

Stato rilevato: placeholder.

Responsabilita prevista:

- Riepilogo dell'orto.
- Stagione consultata.
- Occupazione delle aiuole.
- Pianificazioni.
- Coltivazioni.
- Attivita.
- Irrigazione.
- Raccolti.
- Indicatori economici.
- Meteorologia.
- Avvisi e anomalie.

La disponibilita delle sezioni dipende
dal perimetro del rilascio.

Riutilizzare le aggregazioni dei domini.

Le azioni rapide devono utilizzare
i percorsi autoritativi esistenti.

Non implementare mutazioni parallele.

Distinguere zero, dato sconosciuto,
parziale, stimato, obsoleto ed errore.

Un errore meteorologico non deve impedire
la consultazione delle altre informazioni.

## 2. Impostazioni - V1-16

Stato rilevato:

- Catalogo Agronomico.
- Documentazione.

Responsabilita previste:

- Configurazione del profilo.
- Registri pertinenti.
- Preferenze.
- Navigazione amministrativa.
- Gestione delle fonti agronomiche.
- Configurazioni dei domini.
- Correzioni controllate.
- Riconciliazione delle anomalie.

Non concentrare indiscriminatamente
tutti i dati in una tabella universale.

Mantenere distinti registri globali,
configurazioni del profilo,
configurazioni tecniche e preferenze.

Le operazioni amministrative devono utilizzare
i contratti autoritativi dei domini.

### 2.1. Navigazione verificata in RC16 — S049

La barra principale collega Home, Orto, Irrigazione, Attività
e Impostazioni. Home apre Dashboard. Dashboard, Irrigazione
e Attività mostrano schermate segnaposto.

Da Impostazioni si accede al Catalogo Agronomico e alla
Documentazione. Il Manuale utente mostra dieci voci di indice.
Introduzione apre un capitolo. Le altre nove voci sono prive
di collegamento. Manuale tecnico e Diario di sviluppo mostrano
un avviso di contenuto in preparazione.

**RIUTILIZZARE** la barra principale, le rotte e il contesto
profilo nei percorsi verificati. **SVILUPPARE** i contenuti
funzionali dei segnaposto secondo i macroblocchi competenti.
**VERIFICARE** la cronologia del browser e i percorsi sui
dispositivi di destinazione.
[Evidenze RC16](../06_collaudi/TST-RC02-003_Evidenze_Collaudi_Domini.md#82-conclusione-tecnica-rc16--s049)

## 3. Distribuzione - V1-17

Applicazione Flutter Web.

Primo rilascio:

- PC con Edge.
- iPad con Safari.
- Accesso HTTPS.
- Verifica dell'utilizzo sul campo.

Versione definitiva:

- PC.
- iPad.
- iPhone.
- Dispositivi Android.
- Accesso dalla schermata iniziale.

Elementi rilevati:

- Manifest Web con nome predefinito orto_app.
- Orientamento portrait-primary.
- Icone standard.
- Configurazione hosting non individuata
  nei percorsi esaminati.

L'assenza nei percorsi esaminati
non dimostra l'assenza nell'intero repository.

Identificare ogni build mediante:

- Versione.
- Commit.
- Data.
- Compatibilita con lo schema.
- Ambiente di distribuzione.

Conservare una strategia di rollback.

Il rollback della build non equivale
al ripristino del database.

## 4. Accettazione operativa - V1-18

Responsabilita:

- Configurazione reale.
- Verifica dei prerequisiti.
- Collaudo dei percorsi completi.
- Verifica sui dispositivi.
- Gestione delle anomalie.
- Accettazione formale.
- Conservazione dei dati reali.

Percorso principale A:

Profilo
-> Orto
-> Aiuole
-> Stagione
-> Catalogo
-> Pianificazione
-> Conferma
-> Esecuzione reale
-> Coltivazione.

Non creare eventi operativi fittizi
per dimostrare l'accettazione.

Quando un evento reale non e ancora avvenuto,
utilizzare un collaudo equivalente isolato,
distinguendolo dall'accettazione reale.

## 5. Evidenze di rilascio

Registrare:

- Data e ora.
- Versione.
- Commit.
- Build.
- URL.
- Stato delle migrazioni.
- Risultati dei test.
- Dispositivi verificati.
- Backup e recuperabilita.
- Stato del Catalogo.
- Configurazione reale.
- Criticita residue.
- Autorizzazione al rilascio.

### 5.1. Verifica tecnica locale RC17 — S049

Il titolare ha approvato la conclusione tecnica il 30/11/2026.
La build Flutter Web release `0.1.21-alpha+6`, compilata dalla
baseline `d13d8290836fd46b5d651d5e0723167867c7edbe`, ha prodotto
HTML, bootstrap, bundle JavaScript, manifest, metadati di versione,
favicon, quattro icone e service worker. Verificati i riferimenti
HTML al manifest e al bootstrap e la base `/`.

SHA-256 del bundle di prova `main.dart.js`:
`a6b6a9e3c816d5078eca6154f25d31666337b0bb1c72c1dc3088e480fe7f088e`.
La build usava un endpoint locale e una chiave fittizia. Gli
artefatti temporanei sono stati rimossi dopo la verifica.
Il collaudo di navigazione RC16 è riutilizzabile come evidenza
locale dei percorsi provati.
[Evidenze RC16](../06_collaudi/TST-RC02-003_Evidenze_Collaudi_Domini.md#82-conclusione-tecnica-rc16--s049)

**E4** per compilazione e verifica degli artefatti locali.
**RIUTILIZZARE** la procedura di build e identificazione del
pacchetto. **VERIFICARE** hosting HTTPS, compatibilità con lo
schema di destinazione, utilizzo su Edge per Windows e Safari
per iPad. ACC-A13, ACC-A14 e ACC-A15 restano aperte.

## 6. Limiti

Hosting definitivo: NV.

Accettazione operativa complessiva: non acquisita.

Data del primo rilascio: da determinare.

Data del completamento definitivo: da determinare.

Consultare ARC-004 per i vincoli di rilascio.
