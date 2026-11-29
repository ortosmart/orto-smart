# INF-AGR-001 - Motori agronomici

## Metadati

- Proprietario: V1-09
- Riconciliazione: RC13
- Sessione: S046
- Provenienza: STEP 273-274
- Baseline: 20649de7474765bd1c293b20bfcedab0a9493a14
- Stato: implementazione parziale, ricognizione RC13 in corso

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

Il repository Flutter delle consociazioni restituisce liste vuote.
Il riepilogo dell’Aiuola usa regole statiche con identificativi numerici.
Il catalogo PostgreSQL locale non espone `crop_associations` o
`crop_associations_read`. La ricerca per codice e nome non ha rilevato
parametri dedicati alle consociazioni. Il contratto delle asserzioni
identifica una coltura e l’eventuale cultivar associata. Manca
l’identificativo di una seconda coltura.

- **SVILUPPARE (E0).** Definire il modello canonico della coppia di
  colture, la provenienza, gli esiti e il percorso di approvazione.
- **INTEGRARE.** Collegare i motori alla conoscenza approvata,
  preservando gli esiti e la provenienza del Resolver RC12. Valutare
  il collegamento delle finestre agronomiche e delle date alla pipeline.
- **VERIFICARE (NV).** Definire il contributo dei dati mancanti al
  punteggio e validare la regola dei 3 anni, i pesi e i criteri
  temporali prima di un’accettazione operativa.

RC13 resta in corso. Accettazione operativa e riconciliazione
quantitativa restano aperte.
