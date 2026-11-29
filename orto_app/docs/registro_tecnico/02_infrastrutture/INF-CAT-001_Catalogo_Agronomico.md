# INF-CAT-001 - Catalogo Agronomico

## Metadati

- Proprietario: V1-08
- Riconciliazioni: RC10, RC11, RC12
- Sessione: S046
- Provenienza: STEP 273-274
- Baseline: 20649de7474765bd1c293b20bfcedab0a9493a14
- Stato: infrastruttura disponibile, integrazioni incomplete

## 1. Responsabilita

Gestire identita agronomiche canoniche,
tassonomia botanica, colture, cultivar,
registri tecnici e conoscenza agronomica approvata.

Separare i dati candidati provenienti dalle fonti
esterne dai dati ufficialmente approvati.

## 2. Consistenza acquisita nella ricognizione S046

| Elemento | Quantita |
|---|---:|
| Tabelle del Catalogo | 26 |
| RPC editoriali rilevate, incluso Resolver | 26 |
| Registri tecnici backend | 7/7 |
| RPC dei registri | 21 |
| Registri con modello e repository Flutter | 6/7 |
| Registri con pagina Flutter | 3/7 |
| Registri raggiungibili dalla navigazione | 1/7 |

I conteggi devono essere consolidati
nelle riconciliazioni specifiche.

Non sommare automaticamente gruppi di RPC
senza verificare eventuali sovrapposizioni.

### 2.1. Identità canoniche e alias — RC10, S048

Baseline sorgenti: d1de8f659b52605aa52941ea33e920db5d684bd7.
Il catalogo PostgreSQL locale è stato interrogato in una transazione
di sola lettura, terminata con ROLLBACK. Risultano 48 migrazioni
registrate, fino alla 20261125151100.

| Tabella | Vincoli validati |
|---|---:|
| botanical_taxa | 9 |
| crops | 6 |
| crop_cultivars | 8 |
| taxon_aliases | 8 |
| crop_aliases | 8 |
| cultivar_aliases | 8 |
| Totale | 47 |

I taxa hanno una chiave esterna verso il padre e un vincolo di unicità
su rango, nome scientifico normalizzato e autore normalizzato.
Il nome canonico normalizzato è univoco per le colture e, per le
cultivar, all'interno della coltura. Gli alias sono univoci per entità,
alias normalizzato e lingua, con NULLS NOT DISTINCT.

Plantings e planned_plantings referenziano crops e usano una chiave
esterna composta (cultivar_id, crop_id) per garantire l'appartenenza
della cultivar alla coltura indicata.

Le migrazioni definiscono nove RPC di scrittura per gli alias.
Nei sorgenti Flutter esaminati non sono emersi percorsi di consultazione
o modifica degli alias. La verifica riguarda le definizioni installate
e i sorgenti esaminati. Il comportamento a runtime e lo stato remoto
restano da verificare per questo perimetro.

### 2.2. Evidenze Flutter riutilizzabili — RC10, S048

Baseline sorgenti: d1de8f659b52605aa52941ea33e920db5d684bd7.
Il confronto riusa la riesecuzione locale S048 documentata
in TST-RC02-003 §8.1.
I 251/251 PASS riguardano l'intero blocco Catalogo e Impostazioni
(12 file), che include i tre repository riportati di seguito.

| Percorso | Test di repository | Copertura riutilizzabile (E4) |
|---|---|---|
| Taxa | `botanical_taxon_repository_test.dart` | Lettura e filtro per stato, creazione, aggiornamento, cambio di stato, gestione delle risposte per conflitto di versione e dipendenze attive. |
| Colture | `crop_repository_test.dart` | Lettura del catalogo globale e filtro per stato, creazione, aggiornamento, cambio di stato, gestione delle risposte per nome canonico duplicato, conflitto di versione e dipendenze attive. |
| Cultivar | `crop_cultivar_repository_test.dart` | Lettura per coltura e stato, invio dell'identificativo della coltura in creazione, aggiornamento e cambio di stato, gestione delle risposte per nome canonico duplicato e conflitto di versione. |

**RIUTILIZZARE.** I test di pagina `botanical_classification_page_test.dart`
e `crops_and_cultivars_page_test.dart` rientrano nella suite generale di
apertura S048 (1.956/1.956 PASS). La riesecuzione mirata del §8.1 non
include questi due file. Il confronto non ha comportato nuove esecuzioni.

I test del repository verificano il trattamento delle risposte simulate.
Le prove locali sui vincoli di unicità e appartenenza sono riportate nel
§2.3. Il collaudo integrato dei percorsi di lettura è riportato nel §2.5.
Per gli alias si vedano le evidenze strutturali del §2.1 e il collaudo
SQL delle RPC del §2.4.

### 2.3. Prove transazionali PostgreSQL locale — RC10, S048

Baseline sorgenti: d1de8f659b52605aa52941ea33e920db5d684bd7.
Ambiente: Supabase locale, container `supabase_db_orto_app`.
Le prove SQL sono state eseguite con `psql` sullo schema installato,
con dati temporanei e `ROLLBACK` finale.

| Prova | Casi superati | Esito |
|---|---:|---|
| Unicità canonica di taxa, colture e cultivar | 3 | Le varianti maiuscole sono state respinte dai rispettivi vincoli di unicità. |
| Ambito del nome canonico della cultivar | 1 | Lo stesso nome è stato accettato per due colture distinte. |
| Unicità degli alias di taxa, colture e cultivar | 3 | Le varianti maiuscole dello stesso alias per la stessa entità, con lingua `NULL`, sono state respinte dai rispettivi vincoli. |
| Appartenenza della cultivar in `plantings` e `planned_plantings` | 2 | Entrambe le tabelle hanno accettato la coppia valida e respinto la coppia incoerente tramite le chiavi esterne composte `plantings_cultivar_crop_fkey` e `planned_plantings_cultivar_crop_fk`. |

**RIUTILIZZARE (E4).** Nove prove superate sui vincoli PostgreSQL locali.
I due casi di appartenenza, inizialmente saltati per assenza di righe,
sono stati completati con orto, stagione, aiuola, piano e catalogo
temporanei. Le due esecuzioni con esito positivo sono terminate con
`ROLLBACK`.

Il collaudo SQL delle RPC degli alias è riportato nel §2.4.

### 2.4. Collaudo SQL delle RPC degli alias — RC10, S048

Baseline sorgenti: d1de8f659b52605aa52941ea33e920db5d684bd7.
Ambiente: Supabase locale, container `supabase_db_orto_app`.
Le chiamate da `psql` sono state eseguite con ruolo `authenticated`
e identità simulata dell'utente locale associato alla Catalog Authority
con `can_manage_identity`. La transazione con dati di prova temporanei
si è conclusa con `ROLLBACK`.

| Entità | RPC collaudate | Esito |
|---|---|---:|
| Taxon | `create_taxon_alias`, `update_taxon_alias`, `set_taxon_alias_active` | 6/6 PASS |
| Coltura | `create_crop_alias`, `update_crop_alias`, `set_crop_alias_active` | 6/6 PASS |
| Cultivar | `create_cultivar_alias`, `update_cultivar_alias`, `set_cultivar_alias_active` | 6/6 PASS |

**RIUTILIZZARE (E4).** 18/18 verifiche SQL superate. Per ogni entità
sono stati verificati creazione con ricevuta, rifiuto del duplicato
normalizzato con lingua `NULL`, aggiornamento, conflitto con versione
obsoleta al cambio di stato, disattivazione e riattivazione. Nelle tre
mutazioni successive alla creazione riuscite è stato verificato
l'incremento della versione.

Il collaudo SQL ha esercitato le RPC con la Catalog Authority locale.
Il §2.5 documenta il collaudo via Data API per i percorsi di lettura
delle identità canoniche.

### 2.5. Collaudo integrato Flutter–Supabase locale — RC10, S048

Data del collaudo: 28/11/2026. Baseline sorgenti:
d1de8f659b52605aa52941ea33e920db5d684bd7.
Ambiente: Flutter Web in Edge (`localhost:54110`) e Supabase locale
(`127.0.0.1:54321)), con sessione autenticata e Catalog Authority
attiva per la gestione delle identità.

| Percorso | Esito osservato |
|---|---|
| Classificazione botanica | Stato vuoto iniziale. Dopo il caricamento dei dati di prova, visualizzazione del taxon con rango `SPECIES`. |
| Colture e Cultivar | Stato vuoto iniziale. Dopo il caricamento dei dati di prova, visualizzazione della coltura con il taxon associato. |
| Selezione coltura → elenco cultivar | La selezione della coltura di prova ha mostrato la cultivar associata, indicata come provvisoria. |

**RIUTILIZZARE (E4).** Collaudo integrato locale superato per i
percorsi di lettura osservati. Le tre voci sono state inserite via SQL,
lette tramite l'app e poi rimosse per identificativo esatto. Il
controllo PostgreSQL successivo ha restituito zero righe residue.

Il collaudo locale delle mutazioni Flutter e delle RPC degli alias
via Data API è riportato nel §2.10. La verifica strutturale remota
è riportata nel §2.6.

### 2.6. Verifica strutturale Supabase remoto — RC10, S048

Data della verifica: 28/11/2026. Baseline di confronto:
d1de8f659b52605aa52941ea33e920db5d684bd7.
Sul progetto Supabase remoto collegato sono state eseguite query
`SELECT` con `supabase db query --linked` sul catalogo PostgreSQL
e sul registro delle migrazioni.

| Oggetto | Esito |
|---|---|
| Vincoli di identità canonica e alias | 10 degli 11 vincoli selezionati sono presenti e validati, inclusi unicità normalizzata e chiave esterna composta cultivar–coltura in `plantings`. |
| Pianificazione | `planned_plantings` è assente sul remoto. La chiave esterna composta `planned_plantings_cultivar_crop_fk` è stata verificata a runtime solo in locale (§2.3). |
| Viste di lettura | `crop_catalog_read` e `crop_cultivar_catalog_read` sono presenti. |
| RPC degli alias | 9/9 presenti con le firme rilevate e ritorno `jsonb`. Il privilegio effettivo `EXECUTE` risulta disponibile per `authenticated` e assente per `anon` in tutti i casi. |
| Registro delle migrazioni | Al momento della verifica, 34 versioni sul remoto, ultima `20261014200459`, rispetto alle 48 della baseline locale. Per l'allineamento successivo vedere [DB-MIG-001 §2.1](../03_database/DB-MIG-001_Stato_Migrazioni.md#21-allineamento-supabase-remoto--rc10-s048). |

**RIUTILIZZARE (E4).** Evidenza tecnica per i soli metadati PostgreSQL
osservati nell'ambiente remoto.

### 2.7. Prova SQL di lettura su Supabase remoto — RC10, S048

Sul progetto remoto collegato, una transazione SQL `READ ONLY` con
`SET LOCAL ROLE authenticated` ha restituito i soli conteggi aggregati
visibili al ruolo: 3 taxa da `botanical_taxa`, 1 coltura da
`crop_catalog_read` e 0 cultivar da `crop_cultivar_catalog_read`.
La transazione si è conclusa con `ROLLBACK`.

**RIUTILIZZARE (E4).** Accesso SQL in lettura verificato per il ruolo
`authenticated` sulle tre relazioni interrogate.

La prova ha utilizzato il ruolo PostgreSQL. Il collaudo con una
sessione utente in Flutter è riportato nel §2.8.

### 2.8. Collaudo Flutter–Supabase remoto in lettura — RC10, S048

Data del collaudo: 28/11/2026. Baseline sorgenti di riferimento:
d1de8f659b52605aa52941ea33e920db5d684bd7. Ambiente: Flutter Web in
Edge (`localhost:56263`) collegato a Supabase remoto, con sessione
autenticata e Catalog Authority attiva.

| Percorso | Esito osservato |
|---|---|
| Classificazione botanica | Visualizzati tre taxa: Amaryllidaceae, Allium e Allium sativum. |
| Colture e Cultivar | Visualizzata la coltura Aglio bianco, associata ad Allium sativum e ad Amaryllidaceae. |
| Selezione coltura → elenco cultivar | La selezione di Aglio bianco ha mostrato «Nessuna cultivar presente». |

**RIUTILIZZARE (E4).** I percorsi di lettura osservati in Flutter
sono coerenti con i conteggi SQL del §2.7. Un elenco con una cultivar
associata è stato verificato nell'ambiente locale (§2.5). Le
operazioni del collaudo remoto sono state di sola lettura.

La verifica con un elenco cultivar popolato e il collaudo SQL
delle RPC degli alias sul remoto sono riportati nel §2.9.

### 2.9. Elenco cultivar popolato e RPC degli alias su Supabase remoto — RC10, S048

Data del collaudo: 28/11/2026. Baseline sorgenti di riferimento:
d1de8f659b52605aa52941ea33e920db5d684bd7.

| Percorso | Esito osservato |
|---|---|
| RPC degli alias via SQL | 18/18 verifiche su nove RPC, con ruolo `authenticated` e identità simulata di una Catalog Authority remota. Per taxa, colture e cultivar sono stati verificati creazione, duplicato con lingua `NULL`, aggiornamento, conflitto di versione, disattivazione e riattivazione. La transazione si è conclusa con `ROLLBACK`. |
| Lettura cultivar via Flutter–Data API | In Edge, riaprendo l'elenco di Aglio bianco, è stata visualizzata la cultivar di prova associata, indicata come provvisoria. |
| Rimozione dei dati di prova | La cultivar inserita via SQL per la prova Flutter è stata rimossa per UUID e nome esatti. La query successiva ha restituito zero righe di prova residue tra taxa, colture e cultivar. |

**RIUTILIZZARE (E4).** Collaudo remoto dei comportamenti SQL
osservati per le RPC degli alias e della lettura di un elenco
cultivar popolato tramite Flutter.

### 2.10. Mutazioni Flutter e RPC degli alias via Data API locale — RC10, S048

Data del collaudo: 28/11/2026. Baseline sorgenti di riferimento:
d1de8f659b52605aa52941ea33e920db5d684bd7. Ambiente: Flutter Web in
modalità release (`127.0.0.1:54111`) e Supabase locale
(`127.0.0.1:54321`).

| Percorso | Esito |
|---|---|
| Mutazioni da Flutter | 12/12 PASS. Con una sessione autenticata e Catalog Authority attiva, creazione, modifica, disattivazione e riattivazione di taxon, coltura e cultivar. PostgreSQL ha confermato tutte e tre le voci attive alla versione 4. |
| RPC degli alias via Data API | 18/18 PASS sulle nove RPC. Per ciascuna entità: creazione, rifiuto del duplicato, aggiornamento, conflitto con versione obsoleta, disattivazione e riattivazione. Verificato l'incremento di versione nelle tre mutazioni riuscite successive alla creazione. Chiamate HTTP con ruolo `authenticated` e token di test locale a breve scadenza tenuto in memoria. |
| Ripristino dei dati | Rimosse le sei voci di prova dal database locale. Il controllo per identificativi e relazioni ha restituito zero righe residue. |

**RIUTILIZZARE (E4).** Collaudo integrato locale superato per i
comportamenti osservati.

**VERIFICARE (NV).** Le mutazioni da Flutter e le RPC degli alias
via Data API sono state collaudate in locale. Sul remoto valgono
le evidenze dei §§2.6–2.9 e resta assente `planned_plantings`.
L'equivalenza funzionale complessiva resta da verificare. RC10
resta aperta.

### 2.11. Confronto delle definizioni SQL locale–remoto — RC10, S048

Baseline sorgenti di riferimento: d1de8f659b52605aa52941ea33e920db5d684bd7.
Le definizioni installate sono state lette con `psql` su Supabase
locale e con `supabase db query --linked` sul progetto remoto.
Il confronto ha usato le impronte MD5 del testo restituito da
`pg_get_functiondef` e `pg_get_viewdef`, abbinate per oggetto.

| Oggetti confrontati | Impronte coincidenti |
|---|---:|
| RPC di creazione, aggiornamento e cambio di stato per taxa, colture, cultivar e relativi alias | 18/18 |
| Viste `crop_catalog_read` e `crop_cultivar_catalog_read` | 2/2 |
| Totale | 20/20 |

**RIUTILIZZARE (E4).** Corrispondenza delle definizioni SQL estratte
per i venti oggetti confrontati.

La differenza relativa a `planned_plantings` è documentata nel §2.6.
Il collaudo delle mutazioni Flutter sul remoto è riportato nel §2.12.

### 2.12. Mutazioni Flutter e RPC degli alias su Supabase remoto — RC10, S048

Baseline sorgenti di riferimento: d1de8f659b52605aa52941ea33e920db5d684bd7.
Ambiente: Flutter Web in modalità release (`127.0.0.1:54112`),
Supabase remoto e sessione autenticata con Catalog Authority attiva.

**RIUTILIZZARE (E4).** 12/12 mutazioni superate. Dall'interfaccia
sono stati eseguiti creazione, modifica, disattivazione e riattivazione
di un taxon, una coltura e una cultivar associati e contrassegnati
per il collaudo. PostgreSQL ha confermato tutte e tre le voci attive
alla versione 4. La rimozione ha riguardato le sole tre voci di prova
e il controllo successivo ha restituito zero righe residue.

**RIUTILIZZARE (E4).** Il 28/11/2026, in S048 e sulla stessa
baseline, il titolare ha eseguito da PowerShell il collaudo delle nove
RPC degli alias via Data API remota con sessione autenticata e
`can_manage_identity = true`. Esito riportato in sessione: 18/18 PASS,
6/6 per ciascuna entità. Sono stati verificati creazione, rifiuto del
duplicato con lingua `NULL`, aggiornamento, conflitto con versione
obsoleta, disattivazione e riattivazione. Le tre mutazioni successive
alla creazione hanno incrementato ciascuna la versione di una unità.

Il titolare ha eseguito la pulizia nel SQL Editor con il marcatore
univoco della prova e ha riportato zero righe residue in ciascuna
delle tre tabelle degli alias e delle tre tabelle delle identità.

### 2.13. Impatto sulla pianificazione stagionale — RC10, S048

Valutazione del 28/11/2026 sulla baseline di §2.12, basata sul
codice Flutter, sulle migrazioni e sulle verifiche già acquisite.
Il percorso di lettura per stagione interroga direttamente
`planned_plantings` in
[`PlannedPlantingRepository`](../../../lib/data/repositories/planned_planting_repository.dart).
La migrazione
[`20261104190000`](../../../supabase/migrations/20261104190000_add_seasonal_planting_plans.sql)
vincola la coppia `(cultivar_id, crop_id)` alla coppia canonica
`(id, crop_id)` in `crop_cultivars`.

**RIUTILIZZARE (E4).** Il controllo di coerenza della coppia nella
pianificazione è stato collaudato a runtime in locale (§2.3).
Per le coltivazioni effettive, il vincolo composto di `plantings`
risultava presente e validato sul remoto (§2.6). Le evidenze remote
su identità e alias restano applicabili ai comportamenti collaudati
nei §§2.8–2.9 e 2.12.

Nel remoto osservato in §2.6, l'assenza di `planned_plantings`
impediva la lettura Flutter dei piani e la verifica a runtime del
vincolo. Il collaudo successivo all'allineamento è riportato in §2.14.

### 2.14. Collaudo della pianificazione su Supabase remoto — RC10, S048

Data 28/11/2026, baseline sorgenti `d1de8f6`, remoto alla versione
`20261125151100`. PostgreSQL ha confermato il vincolo
`planned_plantings_cultivar_crop_fk` validato.

| Prova | Esito |
|---|---|
| SQL transazionale | 2/2 PASS. La coppia cultivar–coltura valida è stata accettata e la coppia incoerente è stata respinta dal vincolo atteso. Una query separata ha confermato zero righe residue dopo `ROLLBACK`. |
| Lettura Flutter Web | PASS. Dall'orto e dalla stagione di prova, la sessione autenticata ha visualizzato il piano del 01/05/2026 in stato Bozza. |
| Pulizia dopo Flutter | PostgreSQL ha confermato zero righe residue per il marcatore di prova dopo la rimozione. |

**RIUTILIZZARE (E4).** RC10 conclusa tecnicamente nel perimetro
verificato di identità, alias e utilizzo della coppia cultivar–coltura
in pianificazione. Accettazione operativa e riconciliazione
quantitativa restano aperte.

**VERIFICARE (NV).** Durante la navigazione nell'orto temporaneo,
la sezione Aiuole ha mostrato un errore di caricamento. La lettura del
piano è riuscita. Causa e riproducibilità dell'errore restano da accertare.

## 3. Autorita

Catalog Authority distinta dalla Profile Write Authority.

La gestione delle identita globali e della conoscenza
approvata non deve essere confusa con la gestione
operativa del singolo orto.

Nessuna fonte esterna puo sovrascrivere
automaticamente il Catalogo approvato.

## 4. Processo editoriale

Fonte
-> Documento e revisione
-> Acquisizione
-> Osservazione
-> Normalizzazione
-> Candidato
-> Evidenza
-> Presentazione per revisione
-> Revisione
-> Pubblicazione
-> Resolver

Il processo rappresenta l'architettura approvata.
La completezza delle singole integrazioni
deve essere verificata separatamente.

## 5. Resolver e acquisizione conoscenza — RC12, S049

Verifiche del 29/11/2026 sulla baseline
`becb08a92420551efe487839b436e263f6d850b2`.

### 5.1. Contratto e integrazione Flutter

**RIUTILIZZARE (E4).** La RPC `resolve_agronomic_knowledge` cerca
un’asserzione approvata per la chiave esatta composta da parametro,
coltura, eventuale cultivar e quattro contesti. Il valore a livello
coltura non viene restituito per una richiesta a livello cultivar.
In locale la RPC è `STABLE SECURITY DEFINER` ed è eseguibile dal ruolo
`authenticated`. Il ruolo `anon` è privo del privilegio.

Il repository Flutter `AgronomicKnowledgeRepository` invia i sette
identificativi e verifica la corrispondenza della risposta quando
prevista dal contratto. I 69/69 test mirati di modello e repository
sono passati con risposte simulate. Gli esiti tipizzati sono:

| Esito | Interpretazione |
|---|---|
| `RESOLVED` | Asserzione approvata con valore numerico singolo, intervallo, booleano o enumerato. |
| `NO_APPROVED_VALUE` | Nessuna asserzione approvata per la chiave richiesta. |
| `NOT_APPLICABLE` | Asserzione approvata di non applicabilità, con metadati e senza valore. |
| `RESOLUTION_CONFLICT` | Incoerenza individuata dal Resolver. Ramo verificato con payload simulati, esecuzione SQL NV. |
| `AgronomicResolverFailure` | Tipo Flutter per gli errori di contratto restituiti dalla RPC, come `invalid_input` e `parameter_not_found`. |

**INTEGRARE.** Dai sorgenti della baseline non risultano chiamate al
repository da motori agronomici o pagine. L’integrazione nei motori
rientra nelle valutazioni RC13.

### 5.2. Collaudo SQL locale e remoto

**RIUTILIZZARE (E4).** 40/40 verifiche in ciascun ambiente, con ruolo
`authenticated` e identità simulata di Catalog Authority. Il percorso
copre fonte, documento, acquisizione manuale e revisione della fonte,
osservazione, normalizzazione, candidato, evidenza, invio, revisione
editoriale e pubblicazione. Sono state create un’asserzione booleana
per una coltura e un’asserzione di non applicabilità per una cultivar.

Sono passati i controlli su assenza del valore prima della pubblicazione,
risoluzione esatta, input non valido, parametro assente, evidenza di
supporto obbligatoria, idempotenza della pubblicazione e rifiuto di una
seconda pubblicazione per la stessa chiave. L’indice locale sulle
asserzioni approvate è univoco e valido, con `NULLS NOT DISTINCT`.
Entrambe le prove si sono concluse con rollback e controllo separato
di zero record marcati residui.

Le prove con rollback verificano gli esiti delle RPC durante la
transazione. Il comportamento al commit è stato esercitato nell’istanza
locale isolata descritta al §5.3.

### 5.3. Data API e controlli al commit

**RIUTILIZZARE (E4).** I dati di prova sono stati preparati in un’istanza
Supabase locale isolata, con migrazioni della baseline. Un unico commit
dopo invio, revisione e pubblicazione è stato respinto dal controllo
differito `private.check_candidate_submission_complete`, che ha
trovato il candidato in stato `PUBLISHED` mentre attendeva `ACCEPTED`.
La riesecuzione con commit distinti per operazione ha completato il
flusso. Questo è il perimetro del comportamento verificato al commit.

Con una sessione Auth di prova, la Data API ha restituito
`RESOLVED`, `NOT_APPLICABLE`, `NO_APPROVED_VALUE` e `invalid_input`
nei casi attesi. La chiamata anonima è stata respinta con HTTP 401
e codice PostgreSQL `42501`, per un totale di 5/5 controlli.
Al termine sono stati rimossi e verificati container, volumi, rete e
directory dell’istanza isolata.

Sul remoto la Data API ha respinto la chiamata anonima con HTTP 401
e `42501`. Il controllo in sola lettura ha rilevato una coltura attiva,
zero parametri attivi e zero asserzioni approvate.

### 5.4. Esito e verifiche residue

RC12 conclusa tecnicamente nel perimetro documentato in S049 e
approvata dal titolare nella conversazione del 29/11/2026.
**VERIFICARE (NV).** Restano da verificare a runtime i rami
`RESOLUTION_CONFLICT` e gli esiti funzionali via Data API autenticata
sul remoto. L’acquisizione da sistemi esterni e il percorso Flutter
integrato nei motori richiedono verifiche dedicate. Accettazione
operativa e riconciliazione quantitativa restano aperte.

## 6. Registri, unità e parametri — RC11, S049

Verifiche del 29/11/2026 sulla baseline Git `647f8c9bc55683b41cee52074fbd61e591f96861`.
I collaudi delle nuove voci di navigazione includono le modifiche locali
ad `agronomic_catalog_page.dart` e `agronomic_catalog_page_test.dart`.

| Registro | Tabella PostgreSQL | Integrazione Flutter verificata |
|---|---|---|
| Unità di misura | `measurement_units` | Modello, repository e pagina. Accesso dal Catalogo aggiunto in S049. |
| Parametri agronomici | `agronomic_parameters` | Modello, repository e pagina. Accesso dal Catalogo aggiunto in S049. |
| Valori enumerati | `parameter_enum_values` | Modello e repository dedicati assenti nell’inventario Flutter. |
| Contesti di produzione | `production_contexts` | Modello e repository. |
| Contesti di protezione | `protection_contexts` | Modello e repository. |
| Contesti di allevamento | `training_contexts` | Modello e repository. |
| Finalità di raccolta | `harvest_purposes` | Modello, repository e pagina accessibile dal Catalogo. |

Totale verificato nei sorgenti S049: sei registri con modello e repository,
tre con pagina e tre raggiungibili dal Catalogo dopo l’integrazione locale.

### 6.1. Schema installato e contratti SQL

**RIUTILIZZARE (E4).** Nei cataloghi locale e remoto sono presenti
7/7 tabelle con RLS attiva, 7/7 policy coincidenti e 21/21 RPC pubbliche
di scrittura. Le RPC sono definite nella migrazione `20260922165844`,
con aggiornamenti per il congelamento semantico nella `20261014200459`.
Il confronto di `pg_get_functiondef` ha rilevato 18 definizioni identiche
e una riga vuota con spazi in più in ciascuna delle tre definizioni locali
di `update_measurement_unit`, `update_agronomic_parameter` e
`update_parameter_enum_value`.

**RIUTILIZZARE (E4).** Con ruolo `authenticated` e identità simulata
di Catalog Authority, sono passate 35/35 prove SQL in locale e 35/35 sul
remoto. Per ognuno dei sette registri sono stati verificati creazione,
modifica, conflitto con versione obsoleta, disattivazione e riattivazione.
Le mutazioni successive alla creazione hanno incrementato la versione.
Entrambe le esecuzioni sono terminate con rollback e controllo separato
di zero righe residue.

**RIUTILIZZARE (E4).** Lo script
[`s036_catalog_registry_55000.sql`](../../../supabase/tests/s036_catalog_registry_55000.sql)
ha superato 6/6 prove in locale. Ciascuna delle tre RPC di aggiornamento
interessate ha restituito `semantics_frozen` per l’errore atteso e ha propagato
l’altro errore `55000`. Il controllo dopo il rollback ha rilevato zero
righe e trigger di prova e l’assenza della funzione temporanea. La prova
specifica sul congelamento semantico remoto resta **NV**.

### 6.2. Flutter e Data API locale

**RIUTILIZZARE (E4).** I 48/48 test mirati con repository simulati
comprendono la navigazione dal Catalogo verso entrambe le nuove voci e
la presenza o assenza dei comandi di creazione secondo
`canManageIdentity`. I collaudi dei repository S048 restano consultabili
in TST-RC02-003 §8.1.

**RIUTILIZZARE (E4).** Flutter Web release su `127.0.0.1:54110`
e Supabase locale su `127.0.0.1:54321`, con sessione autenticata e
Catalog Authority attiva. Verificati accesso dal Catalogo e caricamento
degli elenchi per Finalità di raccolta, Unità di misura e Parametri
agronomici. Per ciascuna pagina sono passate creazione, modifica,
disattivazione e riattivazione, per un totale di 12/12 operazioni.
Per unità e parametro, PostgreSQL ha confermato il legame canonico,
le descrizioni aggiornate e lo stato attivo alla versione 4.
Le tre righe di prova sono state rimosse per identificativo e i
controlli successivi hanno restituito zero residui.

### 6.3. Esito e verifiche residue

RC11 conclusa tecnicamente nel perimetro verificato, con approvazione
del titolare in S049 nella conversazione del 29/11/2026.
**VERIFICARE (NV).** Restano aperti il percorso Flutter–Supabase remoto
e l’accettazione operativa. Restano da valutare le ulteriori integrazioni
Flutter dei registri senza pagina e l’uso nei domini. La riconciliazione
quantitativa rimane aperta.

## 7. Popolamento

Nell'insieme delle 18 tabelle locali
esaminate per il popolamento:

- 17 risultavano vuote.
- 1 conteneva la Catalog Authority.

I due seed esaminati risultavano vuoti.

Stato dei dati remoti: NV.

Non introdurre dati fittizi permanenti.

## 8. Riutilizzo

Domini utilizzatori previsti:

- V1-09 Motori agronomici.
- V1-10 Pianificazioni.
- V1-11 Coltivazioni.
- V1-12 Raccolti.
- V1-14 Irrigazione.
- V1-19 Gestione economica.
- V1-21 Fertilizzazioni e trattamenti.

Il riutilizzo dei registri canonici non implica
che tutte le integrazioni siano gia implementate.

## 9. Vincoli permanenti

- Identita canoniche stabili.
- Fonti tracciabili.
- Revisioni conservate.
- Dati candidati separati.
- Pubblicazione controllata.
- Nessuna sovrascrittura automatica.
- Conservazione della storia.
- Nessun valore agronomico inventato.

## 10. Attivita residue

- Consolidare inventario e contratti.
- Completare integrazioni Flutter.
- Completare navigazione dei registri.
- Integrare Resolver nei motori e nei domini.
- Verificare popolamento e fonti.
- Collaudare i percorsi editoriali e operativi.
- Verificare ambiente remoto.

Le ore residue sono gestite nella programmazione V1.
