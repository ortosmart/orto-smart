# INF-AGR-001 - Motori agronomici

## Metadati

- Proprietario: V1-09
- Riconciliazione: RC13
- Sessione: S046
- Provenienza: STEP 273-274
- Baseline: 20649de7474765bd1c293b20bfcedab0a9493a14
- Stato: RC13 conclusa tecnicamente e approvata in S049 nel perimetro E4 del §11.10

Le sezioni 1–5 conservano le osservazioni della ricognizione S046.
Per le verifiche e le correzioni S049 si veda il §11.

## 1. Componenti individuati

| Componente | Responsabilita |
|---|---|
| RotationEngine | Valutazione della rotazione |
| AssociationEngine | Valutazione delle associazioni |
| DecisionEngine | Combinazione delle valutazioni |
| RecommendationPipeline | Coordinamento raccomandazioni |
| CropAssociationRepository | Acquisizione associazioni |

## 2. RotationEngine

Comportamenti rilevati:

- Valore fallback pari a 3.
- Esclusione dei dati privi di famiglia botanica.
- Valutazione basata sulla differenza degli anni.
- Punteggio 100 in assenza di storico.

Questi comportamenti descrivono
l'implementazione rilevata, non nuove regole approvate.

Da approfondire:

- Utilizzo delle identita botaniche canoniche.
- Relazione tra anni, stagioni e date effettive.
- Distinzione tra storico assente e incompleto.
- Gestione delle informazioni non disponibili.

## 3. AssociationEngine

Comportamento rilevato:

- Valore 50 per associazione sconosciuta.

Da verificare rispetto al requisito approvato
di distinguere conoscenza assente da neutralita.

CropAssociationRepository risultava restituire
liste vuote nei percorsi esaminati.

## 4. DecisionEngine

Pesi rilevati:

- 0,4
- 0,3
- 0,3

La corrispondenza esatta dei pesi ai criteri
deve essere acquisita nella scheda RC13.

Non assumere che i pesi siano definitivi
o agronomicamente validati.

## 5. RecommendationPipeline

Comportamenti e limitazioni rilevati:

- familyNeeds non popolato.
- Resolver non integrato.
- Finestre agronomiche non integrate.
- Valutazione temporale per data non integrata.

## 6. Architettura approvata

V1-08 gestisce la conoscenza agronomica.

V1-09 interpreta la conoscenza e produce
valutazioni e raccomandazioni.

V1-10 e V1-11 utilizzano le valutazioni
nei rispettivi processi funzionali.

Non duplicare le regole agronomiche
nei singoli domini o nelle pagine Flutter.

## 7. Funzioni da consolidare

- Valutazione spaziale.
- Valutazione temporale.
- Rotazione botanica.
- Associazioni.
- Finestre agronomiche.
- Successioni.
- Fabbisogni familiari.
- Previsioni produttive.

Fabbisogni familiari e previsioni produttive
appartengono al perimetro aggiuntivo B.

## 8. Vincoli

- Non inventare dati agronomici.
- Non interpretare automaticamente
  un dato sconosciuto come neutrale.
- Non assumere che storico incompleto
  equivalga ad assenza di coltivazioni precedenti.
- Restituire esiti strutturati.
- Conservare la provenienza delle conoscenze.
- Non effettuare mutazioni operative automatiche.

## 9. Indicazioni per lo sviluppo futuro

RIUTILIZZARE:

- Componenti dei motori gia individuati.
- Contratti esistenti, dopo verifica mirata.

INTEGRARE:

- Resolver.
- Identita botaniche canoniche.
- Associazioni approvate.
- Storico effettivo.
- Geometrie e date.

VERIFICARE:

- Fallback.
- Punteggi.
- Pesi.
- Casi di conoscenza incompleta.
- Copertura dei test.

SVILUPPARE:

- Soltanto le capacita effettivamente mancanti
  dopo la riconciliazione RC13.

Non ricostruire integralmente i motori
senza motivazione tecnica documentata.

## 10. Limiti

Questa scheda recupera le evidenze STEP 273-274.

Non sostituisce la verifica dei contratti
e dei sorgenti specifici quando verranno modificati.

Livello complessivo del dominio:
da consolidare in RC13.

## 11. Ricognizione parziale RC13 — S049

Verifiche del 29/11/2026 sulla baseline
`af8eef15ef83b3a60041bbce7fe2d797b04331ce`. Le prove delle
correzioni comprendono le modifiche Flutter locali di S049.

### 11.1. Motori e percorsi applicativi

**RIUTILIZZARE (E4).** 151/151 test Flutter mirati sui motori e
servizi, inclusi spazio, rotazione, consociazioni, finestre e
raccomandazioni. 38/38 test di pagina per Aiuola e Aggiungi coltura.
Queste esecuzioni precedono le correzioni documentate al §11.2.

Aggiungi coltura passa la data selezionata al motore di rotazione.
La pipeline dei suggerimenti dell’Aiuola usa la data corrente.
Il motore confronta gli identificativi canonici della famiglia
botanica e calcola gli intervalli dalla differenza tra gli anni.
`crop_catalog_read` e `Crop.fromMap` non espongono
`rotationSeasons`. Il percorso ordinario usa quindi il valore
predefinito 3 quando deve valutare la rotazione.

Il punteggio di raccomandazione è calcolato con pesi 40% spazio,
30% rotazione e 30% associazioni. Il punteggio 50 dell’esito
`unknown` entra nel calcolo. I dati di `familyNeeds`, il
Resolver di RC12 e il servizio delle finestre agronomiche non
sono collegati al percorso dei suggerimenti dell’Aiuola.

### 11.2. Correzioni e riscontri

| Correzione | Evidenza S049 |
|---|---|
| **Rotazione.** Aiuola e Aggiungi coltura caricano il catalogo completo con paginazione. Le colture disattivate sono disponibili alla valutazione dello storico. La scelta delle candidate è filtrata sulle colture attive. Lo storico recente privo di famiglia produce `unknown` quando i dati disponibili non permettono un esito favorevole. Una ripetizione recente nota continua a motivare l’esito sfavorevole. | **RIUTILIZZARE (E4).** 193/193 test Flutter dopo la prima correzione, poi 80/80 nei cinque file mirati dopo la paginazione. In Flutter Web con Supabase locale, il selettore ha escluso entrambe le colture disattivate. Lo storico noto ha dato Sconsigliata, 35/100, con la coltura disattivata nominata nella motivazione. Lo storico senza famiglia ha dato Dati insufficienti. Rimossi 15 record di prova per identificativo e verificati zero residui. |
| **Consociazioni nel modulo Aggiungi coltura.** Il motore riceve le coltivazioni con intervalli sovrapposti, usando lo stesso filtro temporale della verifica dello spazio. La valutazione si avvia al completamento del caricamento e si aggiorna al cambio della data. | **RIUTILIZZARE (E4).** 26/26 test mirati. Con una relazione simulata, il widget mostra Colture incompatibili durante la sovrapposizione e Dati insufficienti dopo la fine dell’altra coltivazione. Il collegamento ai dati canonici resta NV. |
| **Riepilogo delle consociazioni dell’Aiuola.** Le coppie senza regola producono Dati insufficienti e sono conteggiate a parte. Le coppie con regola neutra restano distinguibili. | **RIUTILIZZARE (E4).** 144/144 test mirati, incluso il widget con due colture identificate da UUID e i conteggi separati. |

I conteggi dei test si riferiscono alle singole esecuzioni e
comprendono suite sovrapposte.

### 11.3. Consociazioni canoniche e decisioni aperte

Nella ricognizione iniziale S049, il repository Flutter delle
consociazioni restituiva liste vuote e il riepilogo dell’Aiuola usava
regole statiche con identificativi numerici. Prima della migrazione
`20261129180000`, il catalogo locale non esponeva `crop_associations`
o `crop_associations_read`. La ricerca per codice e nome non ha rilevato
parametri dedicati alle consociazioni. Il contratto delle asserzioni
identifica una coltura e l’eventuale cultivar associata. Manca
l’identificativo di una seconda coltura.

- **RIUTILIZZARE (E4).** Modello canonico di coppia e lettura
  qualitativa verificati nel perimetro del §11.6.
- **INTEGRARE.** Collegare i motori alla conoscenza approvata,
  preservando gli esiti e la provenienza del Resolver RC12. Valutare
  il collegamento delle finestre agronomiche e delle date alla pipeline.
- **VERIFICARE (NV).** Definire il contributo dei dati mancanti al
  punteggio e validare la regola dei 3 anni, i pesi e i criteri
  temporali prima di un’accettazione operativa.

RC13 resta in corso. Accettazione operativa e riconciliazione
quantitativa restano aperte.

### 11.4. Contratto del modello canonico delle consociazioni

Decisione del titolare del 29/11/2026, conversazione S049.
Baseline Git `48fe42e6058ff683d1f6e45048b21818f35f42ee`.
Livello **E1**, progetto approvato.

| Aspetto | Contratto approvato |
|---|---|
| Identità | Coppia ordinata di UUID del Catalogo. Il primo identifica la coltura valutata, il secondo la coltura associata. |
| Direzione | A → B e B → A sono due chiavi distinte. Ciascuna direzione richiede approvazione esplicita. |
| Revisione pubblicata | Ogni direzione può avere al massimo una revisione pubblicata corrente. Le revisioni sostituite restano consultabili. |
| Esito | Favorevole, neutro o da evitare per una revisione pubblicata. Dati insufficienti quando manca una revisione pubblicata per la direzione richiesta. |
| Provenienza | Riutilizzare fonti, documenti e revisioni del Catalogo. L’evidenza deve identificare entrambe le colture e la direzione valutata. |
| Lettura Flutter | Il riepilogo dell’Aiuola e Aggiungi coltura consultano le stesse revisioni approvate. |

La corrispondenza tra esiti e punteggio rimane da validare.
Il disegno delle tabelle, dei vincoli e del flusso di approvazione
è riportato nel §11.5.

### 11.5. Disegno delle consociazioni canoniche

Proposta S049 del 29/11/2026, sulla baseline
`48fe42e6058ff683d1f6e45048b21818f35f42ee`.
Registrazione autorizzata dal titolare. Livello **E1**.

| Elemento | Disegno |
|---|---|
| Coppia ordinata | Due chiavi esterne verso le colture del Catalogo e un vincolo univoco sulla coppia (coltura valutata, coltura associata). Ogni direzione ha revisioni indipendenti. |
| Candidato ed evidenza | Il candidato propone un esito con evidenze collegate alle revisioni dei documenti sorgente. L’invio conserva una copia immutabile del candidato e delle evidenze presentate, riferite alla direzione valutata. |
| Revisione editoriale | Riutilizzare le capacità di revisione e pubblicazione della Catalog Authority. La decisione editoriale si riferisce alla versione inviata. |
| Pubblicazione | In una transazione, acquisire il blocco della coppia, verificare l’approvazione e rendere corrente la nuova revisione. Un vincolo a livello database garantisce al massimo una revisione corrente per coppia. Il retry dello stesso invio restituisce la revisione già pubblicata. Le revisioni precedenti restano consultabili. |
| Lettura Flutter | Aiuola e Aggiungi coltura leggono dalla stessa fonte pubblicata per la direzione richiesta. In assenza di una revisione corrente, mostrano Dati insufficienti. |

Criteri di collaudo:

1. Una pubblicazione A → B lascia B → A priva di esito finché la
   direzione inversa non viene pubblicata.
2. Candidati e revisioni editoriali pendenti restano esclusi dalla
   lettura pubblicata.
3. Due pubblicazioni concorrenti rispettano il vincolo della singola
   revisione corrente. La cronologia conserva le revisioni sostituite.
4. Ripetere la stessa pubblicazione restituisce l’identificativo già
   pubblicato.

La traduzione degli esiti in punteggi è documentata nel §11.7.

### 11.6. Migrazione e collaudo integrato delle consociazioni canoniche

Verifiche S049 del 29/11/2026 sulla baseline `48fe42e` con
migrazione e sorgenti Flutter locali.

**RIUTILIZZARE (E4).** La migrazione
[`20261129180000`](../../../supabase/migrations/20261129180000_add_canonical_crop_associations.sql)
introduce coppie ordinate, invii con evidenze, revisione, pubblicazione
e viste delle revisioni correnti e storiche. Le operazioni editoriali
sono soggette alle capacità della Catalog Authority.
Nell’istanza Supabase locale isolata, 14/14 verifiche sequenziali hanno
coperto direzione, evidenze, approvazione, visibilità, accesso e retry.
Nel collaudo concorrente, la seconda pubblicazione ha atteso il blocco
sulla coppia e, dopo il primo commit, ha restituito `version_conflict`.
La rilettura ha mostrato una revisione corrente e una sostituita.

La migrazione è stata applicata anche a Supabase locale di sviluppo
con autorizzazione distinta. La verifica in sola lettura ha confermato
49 migrazioni registrate, indice univoco valido e accesso autenticato
alle due viste e alle quattro RPC. Viste e RPC sono precluse ad `anon`.
[Stato delle migrazioni](../03_database/DB-MIG-001_Stato_Migrazioni.md#22-consociazioni-canoniche--rc13-s049)

**RIUTILIZZARE (E4).** 163/163 test Flutter mirati sulle pagine,
sui motori e sul contratto HTTP simulato. In una nuova istanza isolata,
la Data API autenticata ha restituito la revisione neutra A → B.
Flutter Web su `127.0.0.1:54111` ha mostrato nel riepilogo dell’Aiuola
Neutrale per A → B e Dati insufficienti per B → A. Il modulo Aggiungi
coltura ha mostrato la stessa revisione e motivazione per A candidata
con B già presente nel periodo. L’istanza, l’account sintetico e i dati
di prova sono stati rimossi. Verificati zero risorse temporanee residue
e zero consociazioni pubblicate nel database di sviluppo.

**VERIFICARE (NV).** Applicazione e collaudo sul remoto pendenti.

### 11.7. Punteggio e copertura delle raccomandazioni

**RIUTILIZZARE (E4 nel perimetro dei test Flutter mirati).** Regole
approvate in S049 e pubblicate su `main` con il commit `9836250`.

- La valutazione canonica usa la direzione dalla coltura candidata alle
  colture attualmente presenti. Favorevole vale 100, Neutra 50 e Da
  evitare 0. Gli esiti noti concorrono alla media. Un singolo esito Da
  evitare azzera il criterio e la motivazione indica la coltura coinvolta.
- Le relazioni senza evidenza sono escluse dalla media canonica. Il
  percorso numerico preesistente è disponibile quando la valutazione
  canonica è indeterminata e sono stati forniti dati numerici.
- Il punteggio complessivo divide la somma ponderata per il peso dei
  criteri valutabili. La copertura indica la somma di questi pesi e la
  raccomandazione è indicata come parziale quando la copertura è
  inferiore al 100%. A copertura zero il punteggio è assente.

64/64 test Flutter mirati superati per motori, pipeline, pagine e
riepilogo delle consociazioni. Pubblicazione verificata su GitHub e
scheda RC13 riletta in Coordinamento al commit `9836250`.

**VERIFICARE (NV).** Applicazione e collaudo della migrazione sul
remoto e accettazione operativa. Riconciliazione quantitativa aperta.
Per l’integrazione del Resolver vedere il §11.8.

### 11.8. Contratto della soglia di rotazione con il Resolver RC12

**INTEGRARE.** Contratto approvato dal titolare in S049 il 29/11/2026.
Nelle migrazioni e nel seed versionati non è stato individuato un
parametro equivalente a `crops.rotation_seasons`. La verifica in sola
lettura su Supabase locale di sviluppo, alla migrazione
`20261129180000`, ha rilevato zero righe in `agronomic_parameters`
e `measurement_units`. Il catalogo remoto resta NV.

`MIN_ROTATION_SEASONS` rappresenta il numero minimo di stagioni
annuali, contato come differenza tra anni di calendario. Il parametro
è uno scalare numerico intero positivo, a livello Coltura, senza
cultivar né contesti aggiuntivi. L’unità canonica è la stagione
annuale. Il vincolo di intero positivo va verificato alla pubblicazione
e alla lettura applicativa. Il motore riceve l’esito già risolto.

| Esito del Resolver | Comportamento approvato |
|---|---|
| `RESOLVED` con valore valido | Usa la soglia approvata e conserva identificativo, revisione e provenienza dell’asserzione. |
| `NO_APPROVED_VALUE` | Usa `rotationSeasons` della coltura o, se assente, il valore predefinito di tre stagioni. Indica quale valore è stato usato. |
| `NOT_APPLICABLE` | Esclude la rotazione dal punteggio e dalla copertura. Mostra «Non applicabile» e conserva la provenienza. |
| Conflitto, errore o valore invalido | Esclude la rotazione dal punteggio e dalla copertura, con una motivazione distinta per l’esito rilevato. |

**RIUTILIZZARE (E4 nel perimetro SQL collaudato).** La migrazione
`20261129190000` registra il parametro e l’unità `ANNUAL_SEASON`.
Il vincolo sulle asserzioni con valore verifica che il valore canonico
sia finito, intero e positivo.

Lo [script SQL di collaudo](../../../supabase/tests/s049_min_rotation_seasons.sql)
ha verificato metadati e vincolo su Supabase locale isolato. Con ruolo
`authenticated` e identità sintetica di Catalog Authority, il flusso
editoriale ha pubblicato 3 stagioni e il Resolver ha restituito unità,
identificativo e revisione 1. Il tentativo di sostituzione con 2,5
stagioni ha restituito `invalid_input`. La rilettura ha confermato
la stessa asserzione e la stessa revisione. Per una seconda coltura,
il Resolver ha restituito `NOT_APPLICABLE`, con identificativo e
revisione e senza valore numerico. Dopo il rollback sono stati rilevati
zero utenti, fonti e asserzioni di prova. Il progetto isolato è stato
rimosso.

L’integrazione del Resolver RC12 nei suggerimenti dell’Aiuola è
documentata nel §11.9. Per l’applicazione della migrazione vedere
[DB-MIG-001 §2.3](../03_database/DB-MIG-001_Stato_Migrazioni.md#23-soglia-minima-di-rotazione--rc13-s049).

### 11.9. Distanza sulla fila e collaudo integrato dei suggerimenti

**INTEGRARE.** Il primo collaudo Web di S049 ha riprodotto l’assenza
di candidati anche con spazio libero. Il catalogo corrente
`crop_catalog_read` non espone la distanza sulla fila richiesta dal
motore. La migrazione `20261129214500` registra
`IN_ROW_PLANT_SPACING`, scalare contestuale a livello Coltura, con
contesto di produzione ammesso e centimetro (`CM`) come unità canonica.
Il flusso Aiuola richiede la chiave esatta senza cultivar né contesti.
Il valore canonico pubblicato deve essere finito, intero e positivo.

**RIUTILIZZARE (E4 nel perimetro collaudato).** In Supabase locale
isolato lo [script SQL](../../../supabase/tests/s049_in_row_plant_spacing.sql)
ha pubblicato 0,30 m come 30 cm. La sostituzione con 0,305 m è stata
respinta con `invalid_input`, preservando la revisione precedente.
Verificati anche `NOT_APPLICABLE`, rollback e assenza di dati di
prova residui. Per l’applicazione in sviluppo vedere DB-MIG-001 §2.4.

La pipeline usa la distanza approvata per dimensionare il candidato e
conserva identificativo e revisione dell’asserzione. L’Aiuola distingue
le colture con distanza non valutabile da quelle con distanza
approvata e spazio insufficiente. L’azione Aggiungi coltura precompila
la distanza proposta.

Superati 109/109 test Flutter mirati. Flutter Web ha aperto la
pagina Aiuola reale con account sintetico, repository di produzione
e Data API autenticata in Supabase locale isolato. Verificati
suggerimenti a 30 cm, una coltura con distanza non valutabile e
una con spazio insufficiente. Lo storico conteneva una coltura
della stessa famiglia avviata nella stagione precedente.

| Esito di rotazione | Punteggio del criterio | Copertura complessiva |
|---|---:|---:|
| Soglia pubblicata di 1 stagione | 95/100 | 70% |
| Fallback a 3 stagioni | 35/100 | 70% |
| Non applicabile | Escluso | 40% |

Rimozione di ambiente, dati e file temporanei verificata. Il collaudo
Web copre la lettura e il calcolo dei suggerimenti nella pagina Aiuola.
Il collaudo remoto e i limiti dell’accettazione sono documentati nel
§11.10.

### 11.10. Conclusione tecnica e collaudo remoto — S049

Conclusione tecnica approvata dal titolare il 29/11/2026 sulla
baseline pubblicata `06074c2`. **RIUTILIZZARE (E4 nel perimetro
verificato).** Evidenze locali e applicative nei §§11.6–11.9.

Sul progetto Supabase collegato, tutte le 51 versioni registrate
coincidono con `main`. I due parametri e le relative unità sono
attivi. I due vincoli numerici e l’indice univoco delle consociazioni
sono validi. Viste e RPC delle consociazioni accessibili al ruolo
`authenticated` e precluse ad `anon`. Vedere DB-MIG-001 §2.5.

Nel collaudo SQL remoto con ruolo `authenticated` e identità
sintetica sono state verificate la pubblicazione per entrambe le
direzioni, la revisione corrente, lo storico e l’evidenza delle
consociazioni. Il Resolver ha restituito la soglia di 3 stagioni e
la non applicabilità. La pubblicazione della distanza ha convertito
0,30 m in 30 cm. Le sostituzioni frazionarie sono state respinte
e le revisioni precedenti conservate. Tutte le transazioni sono
terminate con rollback. La rilettura separata ha rilevato zero
utenti, autorità, taxa, colture, fonti e unità sintetici e zero
asserzioni o revisioni per il perimetro provato.

Flutter Web in sola lettura con account esistente e Data API remota
ha caricato Aiuola 1 con 700 cm liberi e analizzato una coltura.
L’app ha indicato la distanza sulla fila come non valutabile e ha
mostrato l’assenza di suggerimenti con distanze approvate. Scheda
di prova chiusa e build temporanea rimossa.

**VERIFICARE (NV).** Suggerimenti popolati in Flutter Web sul remoto
quando saranno disponibili distanze approvate. Il caso popolato è
verificato in Supabase isolato al §11.9. Accettazione operativa,
equivalenza funzionale generale e riconciliazione quantitativa
restano aperte.
