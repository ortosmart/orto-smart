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
