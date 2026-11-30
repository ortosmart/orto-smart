# DB-MIG-001 - Baseline delle migrazioni

## Metadati

- Sessione: S046
- Data: 26/11/2026
- Provenienza: STEP 271
- Commit: 20649de7474765bd1c293b20bfcedab0a9493a14

## 1. Stato iniziale

| Indicatore | Quantita |
|---|---:|
| Migrazioni nel repository | 48 |
| Migrazioni applicate localmente | 48 |
| Migrazioni applicate sul remoto | 34 |
| Migrazioni da applicare sul remoto | 14 |
| Migrazioni presenti soltanto sul remoto | 0 |

Allineamento numerico remoto: 34/48.

Il rapporto numerico delle migrazioni non rappresenta
la percentuale di completamento funzionale della V1.

Ultima migrazione remota rilevata:
20261014200459

### 1.1. Confronto delle versioni locali — RC07, S048

Verifica in sola lettura del 27/11/2026 sulla baseline Git
d1de8f659b52605aa52941ea33e920db5d684bd7.

Le 48 versioni ricavate dai nomi dei file in supabase/migrations
coincidono una per una con le versioni registrate in
supabase_migrations.schema_migrations nel PostgreSQL locale.
Differenze: 0. Ultima versione locale: 20261125151100.

La corrispondenza delle versioni attesta l'allineamento del registro
locale. L'equivalenza funzionale degli schemi richiede verifiche
dedicate.

### 1.2. Verifica del registro remoto — RC07, S048

La consultazione del progetto Supabase collegato con
`supabase migration list --linked` è terminata con codice 0.

| Riscontro | Valore |
|---|---:|
| Versioni locali | 48 |
| Versioni remote, tutte presenti anche in locale | 34 |
| Versioni presenti soltanto in locale | 14 |
| Versioni presenti soltanto sul remoto | 0 |
| Ultima versione remota | 20261014200459 |

Il riscontro conferma la rilevazione precedente. Restano pendenti
11 migrazioni di S039 e 3 di S045, come indicato nel §2.
La verifica riguarda le versioni registrate. L'equivalenza funzionale
degli schemi resta da verificare. Nessuna migrazione è stata applicata.

### 1.3. Conclusione tecnica RC07 — S048

Ricognizione tecnica conclusa e approvata. Il confronto delle versioni
registrate conferma 48/48 in locale, 34 sul remoto, 14 pendenti
e zero versioni presenti soltanto sul remoto.

L'equivalenza funzionale degli schemi resta NV. La distribuzione
delle 14 migrazioni resta aperta e richiede autorizzazione separata.

Riconciliazioni tecniche concluse: 7/18. Riconciliazioni quantitative
concluse: 0/18. Punto di ripresa: RC08 — Geometrie e storico.

### 1.4. Ristima condizionata RC07 / V1-04 — S049

Decisione del titolare del 30/11/2026. Residuo ordinario adottato in locale.
RC07 è conclusa esclusivamente sotto il profilo quantitativo per decisione
del titolare in S049. La stima resta condizionata.
Valori in minuti, PERT = (O + 4M + P) / 6.

| Pacchetto | O | M | P | PERT | Attribuzione |
|---|---:|---:|---:|---:|---|
| A1 · Conferma della baseline operativa | 10 | 20 | 30 | 20 | A ordinaria |
| A2 · Verifica mirata dei contratti database A | 90 | 180 | 360 | 195 | A ordinaria |
| A3 · Percorso di allineamento | 60 | 120 | 300 | 140 | Rischio inattivo, escluso |
| B1 · Allineamento incrementale B | 120 | 240 | 540 | 270 | B aggiuntiva |

- **A1.** O: associare il riscontro alla decisione già definita. M: verificare
  riferimenti definitivi, registrare il criterio e controllare la tracciabilità.
  P: chiarire riferimenti o limiti documentali. I 20 min sostituiscono i
  70 min preliminari perché il confronto degli identificativi è acquisito.
  L'esportazione da SQL Editor del candidato `szjcriybaioyzsyelrfo` coincide
  con i 51 identificativi Git, da `20260817103916` a `20261129214500`,
  senza differenze o duplicati. Il riscontro riguarda il registro delle
  versioni. Equivalenza funzionale e approvazione operativa sono distinte.
  Il residuo presuppone che destinazione e release confermate coincidano
  con la baseline verificata; altrimenti va rivalutato.
- **A2.** O: ampio riuso dei riscontri RC10/RC13. M: delimitare e verificare
  i contratti ancora scoperti della release selezionata. P: analizzare
  differenze di configurazione o dipendenza e ripetere i controlli mirati.
  Dipende dalla scelta della release A. Le evidenze RC10/RC13 (§§2.1 e 2.5)
  valgono per i perimetri collaudati; equivalenza funzionale generale NV.
  Rivalutare se i contratti scoperti richiedono un perimetro più ampio.
- **A3.** O: scostamento circoscritto e percorso documentato. M: definire
  ordine e prerequisiti e verificare il percorso, con eventuale prova
  isolata da autorizzare. P: rivedere il percorso per dipendenze incoerenti.
  Inattivo; rivalutare solo dopo uno scostamento rilevante accertato.
- **B1.** O: estensioni circoscritte e riuso del percorso A. M: inventario
  incrementale, ordine, prerequisiti e verifica della continuità dei dati A.
  P: percorso più articolato per dipendenze incrociate o divergenze di schema.
  Subordinato al riuso della procedura A e all'inventario B, ancora NV.
  Rivalutare per più ondate di rilascio, trasformazioni, incompatibilità
  o ulteriori dipendenze strutturali.

Totale ordinario: 215 min A, 270 min B, 485 min V1-04 (8 h 05 min).
PERT originario e quote condivise NV. Le 17 migrazioni già attestate
come applicate in RC10/RC13 sono evidenze acquisite. La ristima riguarda
il residuo, distinto dal lavoro già eseguito e dal consuntivo.

RC06 presidia backup e ripristino, V1-17 la compatibilità build–schema
e la distribuzione, V1-18 il collaudo operativo integrato. RC08 presidia
l'eventuale diagnosi applicativa dell'osservazione Aiuole, ancora aperta.
ACC-A03, ACC-A04 e NC-RC01-001 restano aperte. Rettifica tecnica RC06 sospesa.
[Registro delle variazioni](../09_programmazione/V1-EST-003_Registro_Variazioni_Quantitative.md).

## 2. Migrazioni remote pendenti

- 11 migrazioni provenienti dalla S039.
- 3 migrazioni provenienti dalla S045.

Identificativi S045:

- 20261125150900
- 20261125151000
- 20261125151100

Applicazione locale confermata.

Applicazione remota eseguita in S048. Vedere §2.1.

### 2.1. Allineamento Supabase remoto — RC10, S048

Il 28/11/2026 sulla baseline `d1de8f6`, il dry run ha confermato
le 14 versioni pendenti, da `20261104190000` a `20261125151100`.
Il backup logico pre-migrazione del remoto è conservato in
`C:/Sviluppo/orto-smart-backups/S048-RC10-remoto-20261128`.
Comprende schema, ruoli, dati, schemi gestiti e storico migrazioni.
L'esportazione dati esclude le due tabelle degli upload multipart
di Storage.

Il ripristino in PostgreSQL isolato senza rete ha recuperato le 34
versioni pre-migrazione e i conteggi di catalogo attesi (3 taxa,
1 coltura e 0 cultivar). Le 14 migrazioni sono state provate sulla
copia ripristinata. Il container di prova è stato rimosso.

Il titolare ha autorizzato l'applicazione sul remoto. La CLI ha
completato tutte le 14 migrazioni e il controllo PostgreSQL ha
confermato 48 versioni registrate, ultima `20261125151100`, e il
vincolo `planned_plantings_cultivar_crop_fk` validato.
I riscontri funzionali sono in
[INF-CAT-001 §2.14](../02_infrastrutture/INF-CAT-001_Catalogo_Agronomico.md#214-collaudo-della-pianificazione-su-supabase-remoto--rc10-s048).

### 2.2. Consociazioni canoniche — RC13, S049

Il 29/11/2026 la migrazione
[`20261129180000`](../../../supabase/migrations/20261129180000_add_canonical_crop_associations.sql)
è stata applicata a Supabase locale di sviluppo con autorizzazione
esplicita. Il confronto preliminare con i file del repository ha
individuato questa sola versione pendente.

| Ambiente | Versioni registrate | Ultima versione | Fonte |
|---|---:|---|---|
| Locale di sviluppo | 49 | `20261129180000` | Rilettura del registro PostgreSQL locale in S049 dopo l’applicazione. |
| Remoto collegato | 48 | `20261125151100` | Ultimo conteggio remoto verificato, S048 §2.1. |

Localmente risultano due viste e quattro RPC con accesso al ruolo
`authenticated`, senza accesso per `anon`. Le operazioni editoriali
verificano le capacità della Catalog Authority. L’indice univoco per la
revisione corrente è valido. Le viste di sviluppo contengono zero
consociazioni pubblicate. Il collaudo della migrazione e di Flutter è
documentato in [INF-AGR-001 §11.6](../02_infrastrutture/INF-AGR-001_Motori_Agronomici.md#116-migrazione-e-collaudo-integrato-delle-consociazioni-canoniche).

Alla rilevazione l’applicazione remota era pendente. Vedere §2.5
per l’allineamento successivo.

### 2.3. Soglia minima di rotazione — RC13, S049

Il 29/11/2026, su baseline Git `d6f1226`, il confronto tra file
locali e registro del database di sviluppo ha confermato 49 versioni
allineate e la sola migrazione
[`20261129190000`](../../../supabase/migrations/20261129190000_add_min_rotation_seasons.sql)
pendente. Applicazione su Supabase locale di sviluppo autorizzata
ed eseguita con `supabase migration up --local`.

| Ambiente | Versioni registrate | Ultima versione | Fonte |
|---|---:|---|---|
| Locale di sviluppo | 50 | `20261129190000` | Registro PostgreSQL riletto dopo l’applicazione in S049. |
| Remoto collegato | 48 | `20261125151100` | Ultimo riscontro verificato, §2.1 (S048). |

In sviluppo sono attivi `MIN_ROTATION_SEASONS` e la sua unità
canonica `ANNUAL_SEASON`. Il parametro è numerico scalare, a
livello Coltura e senza contesti. Il vincolo
`agronomic_assertions_min_rotation_seasons_check` è validato e
risultano zero asserzioni per il parametro. Il collaudo del flusso
RPC è documentato in INF-AGR-001 §11.8.

Alla rilevazione le migrazioni `20261129180000` e `20261129190000`
erano pendenti sul remoto. Vedere §2.5 per l’allineamento successivo.

### 2.4. Distanza sulla fila — RC13, S049

La migrazione
[`20261129214500`](../../../supabase/migrations/20261129214500_add_in_row_plant_spacing.sql)
è stata applicata il 29/11/2026 a Supabase locale di sviluppo con
autorizzazione distinta. Il confronto preliminare ha confermato
50 versioni allineate e questa sola versione pendente.

| Ambiente | Versioni registrate | Ultima versione | Fonte |
|---|---:|---|---|
| Locale di sviluppo | 51 | `20261129214500` | Registro PostgreSQL riletto dopo l’applicazione in S049. |
| Remoto collegato | 48 | `20261125151100` | Ultimo riscontro verificato, §2.1 (S048). |

`IN_ROW_PLANT_SPACING` e `CM` risultano attivi. Il parametro
ammette il livello Coltura e il contesto di produzione. Il vincolo
`agronomic_assertions_in_row_plant_spacing_check` è validato.
Risultano zero asserzioni per il parametro in sviluppo. Collaudi
SQL e Flutter Web su ambiente isolato documentati in INF-AGR-001
§11.9. Per l’applicazione e il collaudo remoto vedere §2.5.

### 2.5. Allineamento e collaudo remoto — RC13, S049

Il 29/11/2026, sulla baseline `06074c2`, il controllo in sola
lettura e il dry run hanno identificato le sole tre versioni
pendenti. Il backup logico pre-migrazione è conservato in
`C:/Sviluppo/orto-smart-backups/S049-RC13-remoto-20261129`, con
ruoli, schemi, dati e storico. Verificati leggibilità, struttura e
storico di 48 versioni. L’esportazione dati esclude le due tabelle
Storage degli upload multipart. Ripristino di questo backup NV.

Con autorizzazione esplicita sono state applicate
`20261129180000`, `20261129190000` e `20261129214500`. Il registro
remoto contiene 51 versioni, identiche a quelle pubblicate su
`main`. Confermati due parametri e unità attivi, due vincoli
validati, indice univoco delle consociazioni valido, due viste e
quattro RPC riservate all’accesso autenticato rispetto ad `anon`.

Verificate tre prove SQL con rollback e assenza di dati di prova
residui, oltre al comportamento Flutter Web in sola lettura
nel catalogo remoto corrente. Per i risultati e i limiti vedere
INF-AGR-001 §11.10. Equivalenza funzionale generale NV.

## 3. Backup precedente alle migrazioni S045

File:

C:\Sviluppo\OrtoSmart_Checkpoint\Sviluppo\S045\orto_s045_268_pre_migrazioni_20261125_213844.dump

Dimensione: 1480696 byte.

SHA256:
7665D6FE737292625B5D18B0F1A3A662E4E86B0AA5B2959D4B603250048825E3

Hash acquisito il 26/11/2026.

Lettura del backup mediante pg_restore verificata.

Ripristino funzionale completo: non ancora verificato.

Non disponibile un hash precedente per confronto.

### 3.1. Verifica di integrità RC06 — S048

Il 27/11/2026 è stata verificata in sola lettura la copia del backup
S045 indicata nel §3. La dimensione rilevata è 1.480.696 byte.
Lo SHA-256 calcolato coincide con quello registrato il 26/11/2026:

`7665D6FE737292625B5D18B0F1A3A662E4E86B0AA5B2959D4B603250048825E3`

La leggibilità mediante pg_restore è documentata nella verifica
precedente. Il ripristino funzionale resta NV. ACC-A03 richiede un
collaudo di ripristino in ambiente isolato.

### 3.2. Collaudo del ripristino PostgreSQL isolato — RC06, S048

Il 27/11/2026 pg_restore 17.6 ha letto l'indice del backup S045
(1.780 voci, 89 voci TABLE DATA). Il dump è stato prodotto da
PostgreSQL 17.6.

Il ripristino è stato eseguito in un cluster nuovo con l'immagine
locale public.ecr.aws/supabase/postgres:17.6.1.127. Il container aveva
dati temporanei separati, rete disabilitata e nessuna porta pubblicata.
La preparazione ha richiesto ruoli locali e il precaricamento delle
estensioni PostgreSQL. Il tentativo con ripristino dei proprietari
si è fermato sul cambio di proprietario di un event trigger.

L'esecuzione con --exit-on-error, --single-transaction e --no-owner
ha completato il ripristino di schema e dati con codice di uscita 0.
Le interrogazioni successive in sola lettura hanno rilevato:

| Controllo | Valore |
|---|---:|
| Tabelle public | 38 |
| Tabelle auth | 23 |
| Tabelle storage | 10 |
| Tabelle supabase_migrations | 2 |
| Migrazioni registrate | 45 |
| Ultima migrazione registrata | 20261105000000 |
| Righe profiles | 1 |
| Righe gardens | 1 |
| Righe seasons | 0 |
| Righe planned_plantings | 0 |

Il container e lo spazio dati temporaneo sono stati rimossi.
Il file di backup e lo stack Orto Smart sono rimasti invariati.
Il ripristino PostgreSQL di schema e dati è verificato nel perimetro
descritto. La fedeltà dei proprietari originali, il collaudo funzionale
dell'app e della Data API restano NV. L'accettazione ACC-A03 resta aperta.

### 3.3. Conclusione tecnica RC06 — S048

Ricognizione tecnica conclusa e approvata il 27/11/2026.
Le evidenze dei §§3.1–3.2 attestano integrità, leggibilità e ripristino
PostgreSQL di schema e dati del backup S045 in ambiente isolato.
La fedeltà dei proprietari originali e il funzionamento dell'app
e della Data API restano NV. ACC-A03 resta aperta.

Riconciliazioni tecniche concluse: 6/18. Riconciliazioni quantitative
concluse: 0/18. Punto di ripresa alla conclusione di RC06: RC07 — Migrazioni e ambienti.

### 3.4. Ristima condizionata RC06 / V1-03 — S049

Decisione del titolare del 30/11/2026. La stima misura il lavoro
residuo. RC06 è conclusa esclusivamente sotto il profilo quantitativo
su decisione del titolare del 30/11/2026, sessione S049. PERT originario e quote
condivise NV. Valori in minuti, PERT = (O + 4M + P) / 6.

| Pacchetto | Milestone | O | M | P | PERT |
|---|---|---:|---:|---:|---:|
| A1 · Ripetibilità del recupero storico S045 | A | 90 | 150 | 270 | 160 |
| A2 · Campione rappresentativo, backup e fedeltà dei dati | A | 180 | 300 | 540 | 320 |
| A3 · Proprietari, ruoli, privilegi, RLS e autorizzazioni | A | 90 | 180 | 390 | 200 |
| A4 · Auth, Data API e Flutter sulla copia recuperata | A | 120 | 240 | 480 | 260 |
| B1 · Recupero incrementale dei dati relazionali PostgreSQL | B | 180 | 360 | 720 | 390 |
| B2 · Recupero degli allegati e riconciliazione dei riferimenti | B | 120 | 240 | 480 | 260 |

- **A1.** O: immagine e prerequisiti S048 disponibili, ripetizione diretta.
  M: ricostituzione dell'ambiente storico e confronto dei riscontri PostgreSQL.
  P: diagnosi su estensioni o librerie da precaricare e ripetizione.
  Riuso delle evidenze §§3.1–3.3, PostgreSQL e pg_restore 17.6.
  La coppia 45 migrazioni / Flutter `5527aa8` resta NV dopo ripristino.
  Il campione storico non documenta il recupero di stagioni e pianificazioni popolate.
- **A2.** O: coppia a 51 migrazioni utilizzabile e procedura riusabile.
  M: due istanze isolate, inventario prima del backup, ripristino e verifica
  delle relazioni. P: adeguamento per dipendenze persistenti A, nuova
  acquisizione e ripetizione. La coppia 51 migrazioni / Flutter `1d53e84`
  riusa le prove RC14 nel perimetro di Pianificazione. Inventario effettivo,
  recupero integrato e necessità di Storage o intenti persistiti restano NV.
  I dati sintetici saranno confinati alle istanze isolate.
- **A3.** O: mappa disponibile e confronto mirato. M: verifica di proprietà e
  privilegi con identità autorizzata e senza accesso. P: analisi del problema
  dell'event trigger, definizione di una mappa equivalente e ripetizione mirata.
  Riuso del riscontro S048 e dei criteri RC01–RC03. Fedeltà dei proprietari
  originali ed equivalenza funzionale sono esiti distinti, entrambi ancora NV
  sulla copia rappresentativa.
- **A4.** O: servizi e build compatibili, verifica diretta con nuove sessioni.
  M: configurazione isolata e riscontro API, RPC e Flutter sui dati recuperati.
  P: diagnosi di divergenze tra Auth, gateway, PostgREST o build e ripetizione.
  Riuso dei contratti e delle prove RC14 nel perimetro documentato. Sessioni,
  Data API e Flutter sulla copia recuperata NV.
- **B1.** O: estensioni circoscritte e riuso della procedura A.
  M: inventario incrementale, prova di recupero B e continuità dei dati A.
  P: adeguamento della procedura e ripetizione per più dipendenze relazionali.
  Dipende dal riuso effettivo della procedura PostgreSQL di A. Inventario
  puntuale di schema e flussi B NV.
- **B2.** O: copia e recupero direttamente supportati, riferimenti stabili
  e riuso dell'inventario B1. M: procedure distinte per database e contenuti,
  verifica di coerenza, integrità e accessi. P: adattamenti a riferimenti,
  proprietà, autorizzazioni o coerenza delle copie, con ripetizione mirata.
  Gli allegati sono un requisito B. Si assume un archivio privato e una
  procedura utilizzabile di copia e recupero dei contenuti effettivi.
  Servizio, bucket, riferimenti e modalità di recupero dei permessi NV.

Totale A 940 min, B aggiuntiva 650 min, V1-03 1590 min (26 h 30 min).
A2 comprende la preparazione comune del campione rappresentativo. A3 e A4
riusano la copia recuperata. B2 riusa metadati, identità e ambiente di B1,
che presidia il ripristino PostgreSQL. RC07 presidia eventuali migrazioni,
V1-17 la compatibilità build–schema e V1-18 l'accettazione integrata.
Le garanzie indispensabili al primo utilizzo restano in A.

Rivalutare B1/B2 se emergono estensioni, servizi o meccanismi di recupero
non coperti. Rivalutare anche in presenza di incompatibilità significative
di ruoli, estensioni o schema–build. ACC-A03 resta aperta fino ai cinque
controlli obbligatori, inclusi Data API e Flutter sui dati presenti nel
backup. La rettifica tecnica RC06 in Coordinamento resta sospesa.

Fonti: [prove RC14](../06_collaudi/TST-RC02-003_Evidenze_Collaudi_Domini.md),
[autorizzazioni](DB-SEC-001_Autorizzazioni_Profilo.md),
[sovrapposizioni backup](../08_riutilizzo/DUP-A-001_Sovrapposizioni_Milestone_A.md),
[allegati B](../08_riutilizzo/DUP-B-001_Sovrapposizioni_Milestone_B.md),
[condizioni di accettazione](../09_programmazione/V1-ACC-001_Condizioni_Accettazione.md)
e [VAR-V1-003-A/B](../09_programmazione/V1-EST-003_Registro_Variazioni_Quantitative.md).

## 4. Procedura remota approvata come metodo

Prima di qualsiasi applicazione:

- Verificare lo stato effettivo del remoto.
- Predisporre il backup richiesto.
- Verificare la recuperabilita del backup.
- Esaminare le migrazioni pendenti.
- Eseguire il dry-run.
- Acquisire autorizzazione esplicita.

Comando previsto per il dry-run:

supabase db push --linked --dry-run --skip-vault

Comando previsto per l'applicazione autorizzata:

supabase db push --linked --skip-vault

Non utilizzare automaticamente:

- --include-all
- --include-roles
- --include-seed
- --yes

La procedura non costituisce autorizzazione
all'esecuzione delle migrazioni.

## 5. Gestione delle anomalie

In caso di errore durante una migrazione:

- Interrompere la procedura.
- Acquisire l'errore effettivo.
- Verificare lo stato delle migrazioni.
- Verificare eventuali modifiche parziali.
- Non presumere atomicita dell'intero insieme.
- Definire il recupero prima di procedere.

## 6. Dipendenze

- RC06: backup e ripristino.
- RC07: migrazioni.
- V1-03: protezione e recupero dei dati.
- V1-04: allineamento e distribuzione database.

Le verifiche dettagliate dei singoli file
saranno consolidate nelle rispettive riconciliazioni.
