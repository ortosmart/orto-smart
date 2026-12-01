# PRC-001 - Orti, aiuole e stagioni

## Metadati

- Sessione: S046
- Data: 26/11/2026
- Provenienza: STEP 273-274
- Baseline: 20649de7474765bd1c293b20bfcedab0a9493a14
- Macroblocchi: V1-05, V1-06, V1-07
- Riconciliazioni pertinenti: RC08, RC09

## 1. Orti - V1-05

Copertura delle operazioni esaminate:

- Backend: 3/3.
- Repository: 2/3.
- UI: 2/3.

RPC autoritative gia individuate:

- create_garden
- update_garden

L'aggiornamento dell'orto dispone del backend,
ma richiede il completamento delle integrazioni
repository e interfaccia.

Non ricreare la RPC senza una necessita dimostrata.

## 2. Aiuole - V1-06

Copertura delle operazioni esaminate:

- Backend: 7/7.
- Repository: 7/7.
- UI: 7/7.

Entita principali:

- beds
- bed_geometries

RPC autoritative gia individuate:

- create_bed
- update_bed
- set_bed_active
- change_bed_geometry

L'elenco non costituisce inventario esaustivo.

Responsabilita del dominio:

- Identita dell'aiuola.
- Appartenenza all'orto.
- Stato attivo.
- Geometria corrente.
- Storico delle geometrie.
- Individuazione della geometria pertinente alla data.
- Superficie coltivabile.

Riutilizzare le geometrie nei domini:

- Motori agronomici.
- Pianificazione.
- Coltivazioni.
- Irrigazione.
- Produttivita.
- Dashboard.

Non creare una seconda fonte autoritativa
delle dimensioni dell'aiuola.

Non modificare automaticamente coltivazioni
incompatibili con una variazione geometrica.

### 2.1. Vincoli, indici e trigger installati — RC08, S048

Il catalogo PostgreSQL locale è stato interrogato in una transazione
di sola lettura, terminata con ROLLBACK. La baseline installata
comprende 48 migrazioni, fino alla 20261125151100.

| Tabella | Vincoli validati | Indici | Trigger abilitati |
|---|---:|---:|---:|
| bed_geometries | 8 | 2 | 1 |
| bed_geometry_corrections | 8 | 2 | 2 |
| Totale | 16 | 4 | 3 |

Su bed_geometries, il vincolo di esclusione GiST differibile evita la
sovrapposizione di intervalli [valid_from, valid_to) per la stessa aiuola.
Il trigger BEFORE UPDATE richiama la funzione comune di versionamento.

Su bed_geometry_corrections, il catalogo conferma l'unicità per aiuola
e versione risultante e il vincolo bed_version_after = bed_version_before + 1.
Due trigger proteggono lo storico da UPDATE, DELETE e TRUNCATE.

La verifica attesta le definizioni installate. Il comportamento a runtime
e lo stato remoto restano NV.

### 2.2. Conclusione tecnica RC08 — S048

Ricognizione tecnica conclusa e approvata. La verifica locale ha
confermato 16 vincoli validati, 4 indici e 3 trigger sulle geometrie
e sullo storico delle correzioni. La riesecuzione Flutter mirata
ha superato 399/399 test, documentati in
[TST-RC02-003](../06_collaudi/TST-RC02-003_Evidenze_Collaudi_Domini.md).
Il livello E4 riguarda i comportamenti specifici collaudati.

Il collaudo integrato con PostgreSQL e lo stato remoto restano NV.
Nel decodificatore Flutter di change_bed_geometry restano aperti
gli esiti blocked_by_plantings e blocked_by_confirmed_plans.

Riconciliazioni tecniche concluse: 8/18. Riconciliazioni quantitative
concluse: 0/18. Punto di ripresa: RC09 — Stagioni e temporalità.

### 2.3. Ristima condizionata RC08 / V1-06 — S049

Ristima approvata dal titolare e applicata in locale nella sessione S049.
Il 01/12/2026 il titolare ha approvato la conclusione quantitativa RC08
per ristima condizionata. Le attività residue, il collaudo integrato e
l'accettazione operativa delle Aiuole restano aperti.
Valori in minuti, PERT = (O + 4M + P) / 6.

| Pacchetto | Milestone | O | M | P | PERT |
|---|---|---:|---:|---:|---:|
| A1 · Prima configurazione, variazione e storico geometrico | A | 60 | 120 | 240 | 130 |
| A2 · Correzione geometrica e aggiornamento della mappa | A | 60 | 120 | 240 | 130 |
| A3 · Rifiuti per incompatibilità con piani e coltivazioni | A | 90 | 180 | 360 | 195 |
| A4 · Diagnosi mirata del caricamento Aiuole | A | 60 | 90 | 180 | 100 |
| B1 · Riuso delle geometrie storiche nei domini B | B | 90 | 150 | 330 | 170 |
| B2 · Disattivazione, raggiungibilità e riattivazione | B | 60 | 120 | 300 | 140 |

- **A1.** O: riuso diretto delle asserzioni e del caso di variazione.
  M: caso rappresentativo con creazione, prima geometria, rilettura in
  mappa e controllo della geometria pertinente dopo una variazione.
  P: diagnosi delle divergenze sui confini temporali e ripetizione mirata.
  Riutilizzare i vincoli e i trigger verificati localmente (§2.1).
  Comportamento integrato NV. RC08 conserva la prova rappresentativa.
  La configurazione delle 15 aiuole reali del §3 appartiene al perimetro
  operativo V1-18. La copertura puntuale nelle 43 h 20 min separate è NV
  e va riconciliata nell'esame quantitativo di V1-18. Nessuna aggiunta
  o duplicazione di ore è autorizzata.
- **A2.** O: riuso del percorso di correzione e verifica diretta.
  M: controllo integrato di correzione, versione, storico e mappa.
  P: diagnosi delle incoerenze tra persistenza e rilettura e ripetizione.
  Riuso dei test Flutter locali e dei criteri comuni RC04 per versione
  e atomicità. Riscontro integrato NV.
- **A3.** O: completare i mapping usando i contratti SQL documentati.
  M: integrare i tre mapping e verificare rifiuto determinato e
  conservazione dei dati. P: adeguare il contratto repository–interfaccia
  e ripetere i casi. Copre blocked_by_plantings e blocked_by_confirmed_plans
  per change_bed_geometry e blocked_by_plantings per correct_bed_geometry.
  L'effetto integrato resta NV. RC14 e RC15 presidiano i rispettivi lifecycle.
- **A4.** O: una riproduzione autorizzata distingue richiesta e decodifica.
  M: acquisire la risposta e verificare la cardinalità delle geometrie.
  P: ripetere in modo mirato per distinguere sessione, Data API e dati.
  RC10 documenta il sintomo remoto. Causa e riproducibilità NV.
  I 100 min coprono esclusivamente la diagnosi. Eventuale correzione
  indispensabile e relativo collaudo sono un rischio condizionato NV
  escluso dal pacchetto. Il lavoro aggiuntivo sarà stimato e attribuito
  dopo l'accertamento della causa. Nessuna correzione applicativa è
  autorizzata in questa attività.
- **B1.** O: riuso diretto del contratto geometrico alla data dell'evento.
  M: inventario incrementale e controlli sui casi B rappresentativi.
  P: adeguamento circoscritto del contratto comune e regressione.
  I 170 min sono una stima condizionata del lavoro comune RC08.
  DUP-B05 identifica sei ambiti: raccolti, lavoro, irrigazione,
  fertilizzazioni, economia e produttività, Dashboard. Il contratto
  comune completo per tutti i consumatori resta NV. Il riuso deve
  preservare la geometria pertinente alla data o al periodo dell'evento.
  Periodi con geometrie differenti o interventi su superfici parziali
  possono richiedere estensioni. Rivalutare B1 se emerge un'estensione
  comune sostanziale. Le regole applicative specifiche restano nei
  rispettivi macroblocchi, senza duplicazioni.
- **B2.** O: percorso utilizzabile, verifica integrata e documentazione.
  M: completamento circoscritto della raggiungibilità delle aiuole inattive
  o dell'aggiornamento della mappa, con verifica del ciclo.
  P: adeguamento di navigazione o stato e più verifiche con piani,
  coltivazioni e storico. La RPC e la riattivazione dal dettaglio sono
  documentate. Raggiungibilità dopo l'uscita dal dettaglio ed effetti
  sulle dipendenze operative restano NV. Rivalutare in caso di modifiche
  sostanziali al percorso o alle regole. Il cambio di stato appartiene a B.

Totale A 555 min, B aggiuntiva 310 min, V1-06 865 min (14 h 25 min).
Attribuire una sola volta ad A1 la preparazione comune dei casi A.
I 399 test locali restano riutilizzabili nei limiti E4 documentati.
PERT originario e quote condivise NV. Le prove integrate e remote
ancora prive di riscontro restano NV; le accettazioni operative
restano aperte.

Fonti: [prove Aiuole](../06_collaudi/TST-RC02-003_Evidenze_Collaudi_Domini.md),
[contratti e cambio di stato](../02_infrastrutture/INF-WA-003_Integrazione_Write_Authority_Domini.md),
[osservazione RC10](../02_infrastrutture/INF-CAT-001_Catalogo_Agronomico.md),
[riuso B](../08_riutilizzo/DUP-B-001_Sovrapposizioni_Milestone_B.md) e
[VAR-V1-005-A/B](../09_programmazione/V1-EST-003_Registro_Variazioni_Quantitative.md).

## 3. Configurazione reale prevista

- Comune: Pasiano di Pordenone.
- Numero aiuole: 15.
- Dimensioni standard: 90 x 700 cm.
- Larghezza passaggi: 50 cm.
- Disposizione: aiuole parallele.

Superficie teorica coltivabile: 94,5 m2.

Superficie teorica dei 14 passaggi: 49 m2.

Superficie complessiva teorica: 143,5 m2,
esclusi passaggi perimetrali e altre aree.

Questi valori descrivono il contesto previsto.
Non attestano il popolamento del database.

## 4. Stagioni - V1-07

Copertura delle operazioni esaminate:

- Backend: 5/5.
- Repository: 5/5.
- UI: 2/5.

RPC autoritative gia individuate:

- create_season
- update_season
- activate_season

Integrazioni UI mancanti:

- Creazione.
- Modifica.
- Attivazione.

Distinguere stagione attiva e stagione consultata.

Deve essere possibile consultare stagioni diverse
senza modificare quella attiva.

L'attivazione deve rispettare il vincolo
di unicita della stagione attiva per orto.

Non concludere automaticamente le coltivazioni
al cambio della stagione.

### 4.1. Struttura installata e verifiche residue — RC09, S048

Il catalogo PostgreSQL locale, con 48 migrazioni fino alla
20261125151100, è stato interrogato in una transazione di sola lettura
terminata con ROLLBACK. Su public.seasons risultano 10 vincoli validati,
4 indici validi e 1 trigger abilitato in modalità ordinaria (O).

Il vincolo sulle date ammette una fine assente o uguale all'inizio.
La coppia (garden_id, year) è univoca. L'indice univoco parziale
seasons_one_active_per_garden_idx consente al massimo una stagione
attiva per orto. Il trigger BEFORE UPDATE richiama la funzione comune
di aggiornamento dei metadati e incremento di row_version.

La RPC activate_season verifica la versione attesa e disattiva
l'eventuale stagione precedente prima di attivare quella scelta,
nella stessa chiamata. In Flutter la stagione consultata in
Pianificazione è quella selezionata. La creazione diretta di una
coltivazione consulta invece la stagione attiva.

L'attivazione concorrente e gli effetti del restringimento delle date
sulle pianificazioni e coltivazioni già collegate restano NV a runtime.

### 4.2. Conclusione tecnica RC09 — S048

Ricognizione tecnica conclusa e approvata. La verifica del catalogo
PostgreSQL locale ha confermato 10 vincoli validati, 4 indici validi
e 1 trigger abilitato su seasons. Le evidenze Flutter comprendono
33/33 test di SeasonRepository e 7/7 test della schermata Stagioni,
documentati in [TST-RC02-003](../06_collaudi/TST-RC02-003_Evidenze_Collaudi_Domini.md).
Il livello E4 riguarda i comportamenti specifici collaudati.

Creazione, modifica e attivazione restano da integrare nella UI.
L'attivazione concorrente e gli effetti del restringimento delle date
sui record collegati restano NV a runtime.

Riconciliazioni tecniche concluse: 9/18. Riconciliazioni quantitative
concluse: 0/18. Punto di ripresa: RC10 — Catalogo e identità canoniche.

## 5. Riutilizzo futuro

RIUTILIZZARE:

- Identita e relazioni di dominio.
- Repository esistenti.
- RPC autoritative.
- Storico delle geometrie.
- Meccanismi di attivazione.

INTEGRARE:

- Aggiornamento dell'orto.
- Gestione completa delle stagioni tramite UI.
- Visualizzazione geometrica condivisa.
- Utilizzo delle geometrie storiche nei domini.

VERIFICARE:

- Contratti esatti delle operazioni.
- Compatibilita delle modifiche geometriche.
- Concorrenza.
- Validita temporale.
- Operativita sui dispositivi previsti.

## 6. Limiti

I conteggi riguardano operazioni selezionate.

Non equivalgono alla completa accettazione
operativa dei tre macroblocchi.

I dettagli tecnici saranno consolidati
nelle rispettive schede di riconciliazione.
