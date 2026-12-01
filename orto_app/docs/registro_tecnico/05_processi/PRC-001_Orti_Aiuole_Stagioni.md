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

### 4.3. Decisioni e ristima condizionata A di RC09/V1-07 — S049, 01/12/2026

Il titolare ha approvato RC09-D01–D07 e la ristima di A da 1.005 a 1.445 min (+440 min). B conserva 1.215 min. RC09 resta quantitativamente aperta. L'attestazione tecnica S048 del §4.2 conserva il proprio perimetro. I collaudi integrati e ACC-A06 restano aperti. Riferimento architetturale: [ARC-003 §§2 e 4](../01_architettura/ARC-003_Principi_Gestione_Dati.md).

| Decisione | Regola approvata |
|---|---|
| RC09-D01 · Periodo stagionale | Consentire ampliamento e restringimento compatibile. Rifiutare il restringimento incompatibile secondo le regole temporali di Coltivazioni e Pianificazioni. Preservare le coltivazioni con inizio compatibile che proseguono oltre la fine della stagione. Conservare identità, dati e riferimenti senza riscritture automatiche. Il controllo è autoritativo nel database e restituisce un esito gestibile dalla UI. |
| RC09-D02 · Anno stagionale | Conservare l'unicità di (garden_id, year). Consentire il cambio d'anno soltanto per una stagione con mancato utilizzo accertato. Bloccarlo dopo l'uso o con storico NV. Preservare identità e storico. Una futura procedura amministrativa eccezionale resta fuori dal perimetro corrente. |
| RC09-D03 · Eventi qualificanti e conservazione dell'uso | Costituiscono utilizzo l'attivazione esplicita, la creazione o riassegnazione di coltivazioni e la creazione di intestazioni o righe di pianificazione. Creazione della stagione, consultazione e modifica dei metadati lasciano invariato lo stato d'uso. Cancellazione, rimozione, disattivazione e perdita dei collegamenti preservano l'utilizzo acquisito. |
| RC09-D04 · Atomicità e irreversibilità | Registrare l'uso nella stessa transazione dell'evento qualificante. Lo stato utilizzata è irreversibile attraverso le operazioni applicative ordinarie. Nessun reset ordinario del marcatore. |
| RC09-D05 · Marcatore privato | Tabella privata separata, con una chiave per stagione e scrittura limitata ai percorsi autoritativi. Le scritture del marcatore non incrementano indirettamente row_version della stagione. Gli aggiornamenti effettivi della stagione mantengono il proprio versionamento. |
| RC09-D06 · Classificazione dello storico | Distinguere mai_utilizzata, utilizzata e storico_nv. Classificare le stagioni preesistenti sulla base delle evidenze. L'assenza di collegamenti correnti lascia lo storico NV se manca prova di mancato utilizzo. In tal caso bloccare il cambio d'anno. Una data del primo uso sconosciuta resta assente. |
| RC09-D07 · Protocollo comune di concorrenza | Usare il lock comune sulla riga della stagione per serializzare cambio d'anno, cambio di periodo ed eventi qualificanti. Nei flussi con ricevuta preservare l'ordine registro → Write Authority → lock di dominio. Bloccare le stagioni coinvolte in ordine deterministico. Dopo l'attesa rivalidare contesto, collegamenti, versioni e limiti e verificare la visibilità dello stato commesso al livello di isolamento effettivo. Il rifiuto lascia integri stagione, record collegati e marcatore. Il replay restituisce l'esito acquisito senza ripetere l'evento. Sicurezza runtime NV. |

[NC-RC09-001](../07_criticita/NC-RC09-001_Compatibilita_Periodo_Stagionale.md) e [NC-RC09-002](../07_criticita/NC-RC09-002_Modifica_Anno_Stagione_Utilizzata.md) sono aperte, P1 bloccanti per il rilascio A. Gli scostamenti D01/D02 sono verificati staticamente. Il correttivo e le prove integrate restano da realizzare.

| Rischio | Trattamento |
|---|---|
| RIS-RC09-001 · Inversione lock stagione–coltivazione | La riassegnazione blocca oggi la coltivazione prima della destinazione. A5 allinea il protocollo e A4 verifica l'effetto con scritture concorrenti. Deadlock effettivo NV. |
| RIS-RC09-002 · Inversione lock stagione–registro | Pianificazione acquisisce il registro prima della stagione. A5 preserva l'ordine e mantiene il marcatore indipendente dal registro delle ricevute. |
| RIS-RC09-003 · Visibilità dei dati dopo attesa del lock | A4 prova la rivalidazione per entrambi gli ordini di commit al livello di isolamento effettivo. Esito runtime NV. |
| RIS-RC09-004 · Copertura writer privilegiati | Grant effettivi, strumenti esterni e uso storico restano NV. A5 definisce invarianti e writer supportati. RC07 verifica lo schema e i privilegi sulla destinazione autorizzata. |
| RIS-RC09-005 · Atomicità, rifiuti e replay | A5 presidia l'esito atomico di evento e marcatore. A4 verifica rollback, rifiuti senza effetti parziali e replay dopo risposta persa. |
| RIS-RC09-006 · Incompletezza dello storico d'uso | A5 classifica da evidenze. Le lacune restano storico_nv. RC06 presidia la recuperabilità del marcatore. |
| RIS-RC09-007 · Build, schema e destinazione A4 | Il riuso dell'impostazione isolata RC14 è un'ipotesi di stima. Coppia finale e destinazione autorizzata NV. Rivalutare se il riuso viene meno, emergono incompatibilità o l'osservazione Aiuole ostacola il flusso. |
| RIS-RC09-008 · Ulteriori estensioni comuni B | B1 verifica il riuso documentato. Rivalutare se emerge un limite concreto del contratto comune. Estensioni e quote condivise NV. |

PERT in minuti, (O + 4M + P) / 6. Risultati interi, senza arrotondamento. PERT originario e quote storiche per pacchetto NV.

| Pacchetto | O | M | P | PERT | Motivazione e risultato atteso |
|---|---:|---:|---:|---:|---|
| A1 · UI creazione e modifica | 120 | 195 | 360 | 210 | O: riuso diretto di repository e componenti. M: moduli, validazione, rifiuti e test widget. P: adeguamento dello stato e regressioni mirate. I due flussi devono essere raggiungibili e la vista deve gestire gli esiti. |
| A2 · UI attivazione esplicita | 60 | 110 | 220 | 120 | O: riuso di azione e ricaricamento. M: conferma, aggiornamento della vista, rifiuti e test widget. P: sincronizzazione tra schermate o rilettura dopo un esito incerto. La consultazione conserva il proprio contesto. |
| A3 · Continuità e compatibilità temporale | 60 | 120 | 270 | 135 | O: contratti e decisioni sufficienti. M: esiti per periodo, assenza di stagione attiva e lifecycle. P: chiarimenti su storico, piani confermati e cambio di metadati. Consegna i risultati attesi per A4/A5. |
| A4 · Collaudi integrati Stagioni | 210 | 330 | 630 | 360 | O: impostazione isolata RC14 riutilizzabile e prove al primo passaggio. M: dati rappresentativi, SEA residui e casi D01–D07. P: diagnosi e ripetizioni per concorrenza, rollback, esito incerto o incompatibilità circoscritte. Identificare build, schema, ambiente e dati. L'ipotesi RC14 vale per la stima. L'esecuzione richiede autorizzazione distinta. |
| A5 · Presidio autoritativo D01–D07 | 360 | 600 | 960 | 620 | O: presidio comune circoscritto ai writer censiti. M: marcatore, classificazione, protezioni, lock, esiti tipizzati e test mirati. P: revisione più ampia di lock e writer supportati con regressioni circoscritte. Le prove integrate restano in A4. |
| B1 · Verifica incrementale del riuso | 60 | 120 | 240 | 130 | O: riuso diretto del contratto e delle prove A4. M: verifica del contesto consultato in Dashboard e dei riferimenti di Pianificazioni e Coltivazioni nei flussi B documentati. P: chiarire divergenze di selezione, periodo o attribuzione e documentare lacune. I 130 min sono compresi nei 1.215 min B. |

A1/A2 coprono UI e test widget, A3 i risultati attesi, A5 il contratto autoritativo e i test mirati, A4 le [prove integrate](../06_collaudi/TST-RC02-003_Evidenze_Collaudi_Domini.md). RC02–RC05 forniscono infrastrutture condivise. RC06 presidia il recupero, RC07 schema e destinazione, V1-17 build e compatibilità, V1-18 configurazione reale e ACC-A06. V1-08/V1-09 mantengono finestre e regole agronomiche. V1-10/V1-11 mantengono regole e lifecycle dei record collegati. V1-15 e gli altri consumatori B mantengono integrazioni, filtri e aggregazioni proprie. Quote condivise NV.

A 1.445 min, B 1.215 min, totale contabile 2.660 min. I pacchetti delimitati sommano 1.575 min, di cui 130 min B1 interni alla baseline B conservata. Nessuna RST B e nessuna deduzione per estensioni comuni NV.

### 4.4. Ricognizione quantitativa B e verifica B1 — S049, 01/12/2026

Le attività 01–08 hanno esaminato dodici macroblocchi consumatori, sei responsabilità comuni RC09 e nove aree di sovrapposizione, SOV-01–SOV-09. Sono state individuate sovrapposizioni funzionali, responsabilità complementari e possibilità di riuso delle prove. Le duplicazioni quantitative dimostrate sono zero. PERT originario e quote storiche per pacchetto restano NV. Il metodo M1, basato sulla deduzione di quote storiche documentate, non è applicabile con le evidenze disponibili.

Il titolare ha approvato M2 parziale per verificare la congruità del solo B1. L’attività 07 ha esito **E3**. La congruità definitiva resta NV. Si conserva la terna **O/M/P 60/120/240 min**, con PERT **130 min**. B1 è l’unico pacchetto B attualmente delimitabile. Nessun ulteriore pacchetto comune risulta concretamente giustificato dalle evidenze consultate. La sufficienza complessiva B resta NV.

Nell’attività 09 il titolare ha approvato l’alternativa A: consolidare documentalmente la ricognizione e l’esito E3, mantenendo la baseline B e RC09 quantitativamente aperta. B conserva **1.215 min**, inclusi i **130 min di B1**. I **1.085 min** di differenza aritmetica restano privi di attribuzione a un pacchetto, a una riserva approvata o a una riduzione.

#### Perimetro funzionale B1

B1 verifica il riuso incrementale del contratto stagionale V1-07. I riferimenti seguenti identificano le attività di verifica e non comportano assegnazioni di minuti per singola attività.

| Riferimento | Verifica e risultato atteso |
|---|---|
| **B1.01 · Preparazione delle evidenze riutilizzabili** | Associare a ogni proprietà del contratto una prova riutilizzabile oppure un caso incrementale ancora scoperto. Registrare build, schema, ambiente, dati, asserzione ed esito. |
| **B1.02 · Identità stagionale e appartenenza all’orto** | Verificare che il contesto trasmesso conservi `seasonId`, orto e periodo e distingua la stagione consultata da quella attiva. |
| **B1.03 · Riuso in Pianificazioni** | Verificare i riferimenti stagionali nei flussi B documentati, inclusi i punti di scambio fra previsto ed effettivo. Calendario, lifecycle e confronto specifico appartengono a V1-10. |
| **B1.04 · Riuso in Coltivazioni** | Verificare il riferimento pertinente nei casi B documentati, distinguendo stagione attiva, stagione del record e riferimento dal piano. Il lifecycle della coltivazione e le regole degli eventi appartengono ai domini proprietari. |
| **B1.05 · Contratto stagionale utilizzabile dalla Dashboard** | Verificare se il contratto comune rappresenta la stagione consultata con identità, orto e periodo corretti. Selezione nella vista, composizione e integrazione delle sezioni appartengono a V1-15. |
| **B1.06 · Registrazione degli esiti e delle lacune** | Registrare per ogni caso la prova riusata o incrementale, l’esito e il proprietario dell’eventuale lacuna. Distinguere il limite riproducibile del contratto comune dalle lacune del consumatore. |

#### Validità, completamento e riesame

L’esecuzione richiede i correttivi A1–A5 pertinenti, flussi B disponibili o evidenze equivalenti per le proprietà da verificare, esiti attesi documentati e una combinazione build–schema–ambiente compatibile e autorizzata. Le prove A4 sono riusabili quando disponibili e rappresentative della stessa proprietà, con dati e condizioni equivalenti. Il precedente RC14 vale per le proprietà effettivamente attestate. I criteri di prova sono in TST-RC02-003 §11.6.

B1 si completa quando tutti i casi incrementali del perimetro hanno un esito tracciabile e ogni lacuna ha un proprietario identificato o esplicitamente NV. Sospendere il caso interessato se mancano il flusso o un riscontro equivalente, l’esito atteso, la coppia compatibile o l’evidenza indispensabile. L’attesa dei prerequisiti resta separata dal lavoro netto B1.

Riesaminare il PERT B1 se cambia il perimetro adottato, il riuso effettivo è inferiore alle assunzioni oppure i casi scoperti eccedono le ripetizioni circoscritte previste dallo scenario pessimistico. Un ulteriore pacchetto comune B richiede un requisito B esplicito, un consumatore, un limite riproducibile di V1-07 e un risultato verificabile, con perimetro distinto da A1–A5, B1 e dai domini proprietari.

RIS-RC09-008 resta aperto. Q01–Q06 conservano il ruolo di quesiti di lavoro: attribuzione degli eventi oltre periodo, propagazione della consultata, periodi di report e indicatori, confronto simultaneo, persistenza della selezione e regole comuni sull’attiva. Le questioni restano NV dove manca una decisione documentata e rinviabili al dominio proprietario quando il comportamento è specifico. Una scelta trasversale richiede decisione del titolare.

La quadratura di 21 macroblocchi, 12 raggruppamenti e 11 RST è verificata. La ricognizione B lascia aperta la riconciliazione quantitativa RC09. Il riscontro di pubblicazione e sincronizzazione della ristima parziale A è in STATO_CORRENTE §7.12.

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
