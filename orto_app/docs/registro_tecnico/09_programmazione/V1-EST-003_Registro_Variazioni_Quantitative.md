# V1-EST-003 - Registro delle variazioni quantitative

## 1. Identificazione

- Versione: 1.0.
- Sessione di istituzione: S046.
- Data: 26/11/2026.
- Baseline: V1-EST-001.
- Metodo: V1-MET-001.
- Origine: STEP 275.6.

## 2. Baseline di riferimento

| Indicatore | Ore e minuti | Minuti |
|---|---:|---:|
| Milestone A | 678:33 | 40713 |
| Milestone B | 2055:45 | 123345 |
| V1 complessiva | 2734:18 | 164058 |
| Configurazione reale A | 43:20 | 2600 |
| A con configurazione | 721:53 | 43313 |
| V1 con configurazione A | 2777:38 | 166658 |

Configurazione aggiuntiva B: NV.

Correttezza aritmetica verificata
nella sessione S046.

Riconciliazione delle stime PERT
originarie non ancora conclusa.

## 3. Finalita

Registrare ogni variazione delle stime
residue in maniera verificabile.

Preservare la baseline originaria.

Evitare riduzioni arbitrarie,
duplicazioni e perdita dello storico.

Distinguere le ore stimate residue
dalle ore effettivamente lavorate.

## 4. Tipologie di variazione

- RID: riduzione documentata.
- INC: incremento documentato.
- RIC: riclassificazione senza variazione netta.
- RST: ristima motivata.
- COR: correzione documentale.

Una correzione di trascrizione
non modifica la stima approvata.

Una riclassificazione non riduce
automaticamente il totale V1.

## 5. Contenuto obbligatorio

Per ogni proposta registrare:

- Identificativo univoco VAR-V1.
- Sessione e data.
- Macroblocco interessato.
- Milestone A oppure B.
- Pacchetto di lavoro originario.
- Riferimenti DUP e RC.
- Tipologia della variazione.
- Stima precedente.
- Riduzione proposta in minuti.
- Incremento proposto in minuti.
- Stima risultante.
- Evidenza tecnica.
- Motivazione.
- Dipendenze.
- Verifica di assenza di doppio conteggio.
- Stato della proposta.
- Approvazione.
- Data di applicazione.

## 6. Stati delle variazioni

PROPOSTA:

Variazione individuata ma non approvata.

VERIFICATA:

Evidenze e calcoli controllati,
in attesa di approvazione.

APPROVATA:

Variazione autorizzata esplicitamente.

APPLICATA:

Variazione approvata incorporata
nella baseline quantitativa corrente.

RESPINTA:

Variazione non accettata.

SUPERATA:

Variazione sostituita da una successiva
registrazione, mantenendo lo storico.

## 7. Regole di calcolo

Utilizzare i minuti interi
come unita di riconciliazione.

Residuo aggiornato:

Residuo precedente
meno riduzioni approvate
piu incrementi approvati.

Applicare ciascuna variazione
una sola volta.

Non modificare la baseline corrente
per una semplice proposta.

Non sottrarre automaticamente
le ore effettivamente lavorate.

Le ore lavorate e le ore residue
misurano grandezze differenti.

Non ridurre il lavoro residuo
per la sola disponibilita di codice.

Verificare le integrazioni
e i collaudi ancora necessari.

## 8. Registro delle variazioni

| ID | Sessione | Macroblocco | Milestone | DUP/RC | Tipo | Riduzione min | Incremento min | Stato |
|---|---|---|---|---|---|---:|---:|---|

| VAR-V1-001-A | S049 | V1-01 | A | DUP-A01, RC01 | RST | 135 | 0 | APPLICATA |
| VAR-V1-001-B | S049 | V1-01 | B | DUP-B01, RC01 | RST | 695 | 0 | APPLICATA |
| VAR-V1-002-A | S049 | V1-02 | A | DUP-A01, RC02–RC05 | RST | 0 | 1235 | APPLICATA |
| VAR-V1-002-B | S049 | V1-02 | B | RC02–RC05 | RST | 395 | 0 | APPLICATA |
| VAR-V1-003-A | S049 | V1-03 | A | DUP-A02, RC06 | RST | 0 | 120 | APPLICATA |
| VAR-V1-003-B | S049 | V1-03 | B | DUP-B11, RC06 | RST | 1575 | 0 | APPLICATA |
| VAR-V1-004-A | S049 | V1-04 | A | RC07 | RST | 533 | 0 | APPLICATA |
| VAR-V1-004-B | S049 | V1-04 | B | RC07 | RST | 1290 | 0 | APPLICATA |
| VAR-V1-005-A | S049 | V1-06 | A | DUP-A03, RC08 | RST | 270 | 0 | APPLICATA |
| VAR-V1-005-B | S049 | V1-06 | B | DUP-B05, RC08 | RST | 1085 | 0 | APPLICATA |
| VAR-V1-006-A | S049 | V1-07 | A | DUP-A05, RC09 | RST | 0 | 440 | APPLICATA |

### VAR-V1-001 — Ristima del residuo RC01

- Sessione S049, 30/11/2026. Ripartizione A/B e ristima approvate
  dal titolare nella conversazione S049. Applicazione locale autorizzata
  separatamente e registrata il 30/11/2026.
- V1-01 A: da 785 a 650 minuti. V1-01 B: da 1735 a 1040 minuti.
- I pacchetti PERT originari sono indisponibili secondo il titolare
  e la loro composizione resta NV. Le differenze derivano dalla
  ristima approvata del perimetro residuo.
- [Scheda RC01 §8.1](../08_riutilizzo/RC01_Conclusione_Tecnica.md)
  documenta pacchetti sostitutivi, evidenze, dipendenze e attribuzione univoca.
- L'accettazione operativa e la NC-RC01-001 restano aperte.

### VAR-V1-002 — Ristima cumulativa V1-02

Sessione S049, 30/11/2026. Ristima approvata dal titolare e applicata
localmente il 30/11/2026 previa autorizzazione distinta.
A da 660 a 1895 minuti, B da 1495 a 1100 minuti. Saldo +840 minuti.
PERT originario per pacchetto NV. Quote condivise per ambiente, dati,
preparazione ed esecuzione dei collaudi NV, senza deduzioni.

Pacchetti sostitutivi ed evidenze:
[RC02 §7.1](../08_riutilizzo/RC02_Stato_Parziale.md),
[RC03 §11.4](../03_database/DB-SEC-001_Autorizzazioni_Profilo.md),
[RC04 §7.3](../03_database/DB-VER-001_Trigger_Versionamento.md) e
[RC05 §3.3](../05_processi/PRC-002_Pianificazioni_Coltivazioni.md).
I 150 minuti A per la schermata di Pianificazione sono attribuiti a
RC14/V1-10, con copertura NV e rinvio a PRC-002 §9.
Scenario prudenziale di pianificazione: 2736:58.
Riconciliazioni quantitative RC02–RC05 concluse su decisione del
titolare del 30/11/2026, dopo verifica finale della ristima pubblicata
e sincronizzata sul commit `77a2047`. La decisione riguarda le ore
residue. Collaudi, riscontri NV e accettazioni operative restano aperti.

### VAR-V1-003 — Ristima condizionata V1-03

Sessione S049, 30/11/2026. Ristima approvata dal titolare e applicata in
locale il 30/11/2026 previa autorizzazione distinta. A da 820 a 940 min,
B aggiuntiva da 2225 a 650 min, saldo −1455 min. La variazione aggiorna
la stima del lavoro residuo. PERT originario e quote condivise NV.

I sei pacchetti e le condizioni B1/B2 sono in
[DB-MIG-001 §3.4](../03_database/DB-MIG-001_Stato_Migrazioni.md).
RC06 conclusa esclusivamente sotto il profilo quantitativo su decisione
del titolare del 30/11/2026. La ristima condizionata è pubblicata e
sincronizzata sul commit `d4e0d80`. ACC-A03 e le accettazioni operative
restano aperte. La quota RC14/V1-10 A di 150 min conserva copertura
storica NV ed è esclusa dai totali.

### VAR-V1-004 — Ristima ordinaria condizionata V1-04

Sessione S049, 30/11/2026. Ristima approvata dal titolare e applicata in
locale previa autorizzazione distinta. A da 748 a 215 min, B da 1560
a 270 min, saldo −1823 min. A3 inattivo ed escluso dal residuo ordinario.
La variazione riguarda la stima del lavoro residuo. PERT originario
e quote condivise NV. RC07 conclusa esclusivamente sotto il profilo
quantitativo per decisione del titolare in S049. Ristima pubblicata e
sincronizzata sul commit `7aceef6`. ACC-A04 resta aperta.

[DB-MIG-001 §1.4](../03_database/DB-MIG-001_Stato_Migrazioni.md)
conserva i quattro PERT, il confronto acquisito e le condizioni.
RC14/V1-10 A: 150 min a copertura storica NV, esclusi dai totali.

### VAR-V1-005 — Ristima condizionata V1-06

S049, 30/11/2026. Ristima approvata dal titolare e applicata in locale
previa autorizzazione distinta. A da 825 a 555 min, B da 1395 a 310 min,
saldo −1355 min. Variazione della stima del residuo.
[PRC-001 §2.3](../05_processi/PRC-001_Orti_Aiuole_Stagioni.md) contiene i
sei PERT, le condizioni e le dipendenze. RC08 conclusa quantitativamente
per ristima condizionata, con decisione del titolare del 01/12/2026.
Le due RST restano APPLICATE agli importi registrati.
PERT originario e quote condivise NV. RC14/V1-10 A: 150 min a copertura
storica NV, esclusi dai totali.

### VAR-V1-006 — Ristima condizionata parziale A di V1-07

Decisione del titolare del 01/12/2026. A passa da 1.005 a 1.445 min (+440 min). B resta 1.215 min, comprensivi del pacchetto B1 da 130 min. Ulteriori estensioni B, PERT originario e quote condivise NV. Residuo contabile V1-07 pari a 2.660 min. RC09 quantitativamente aperta. Dettaglio, rischi e condizioni in [PRC-001 §4.3](../05_processi/PRC-001_Orti_Aiuole_Stagioni.md). Saldo cumulativo V1 pari a −4.183 min rispetto alla baseline storica.

## 9. Correzioni documentali

COR-S046-001:

Correzione della precedente segnalazione
errata di una differenza di 20 minuti
nella trascrizione della baseline.

Verifica automatica delle 21 righe:

- Differenza A: 0 minuti.
- Differenza B: 0 minuti.
- Coerenza complessiva: True.
- Esito: PASS.

Riferimento: V1-EST-001.

Impatto sulle stime approvate: 0 minuti.

## 10. Riepilogo quantitativo corrente

| Indicatore | Baseline | Riduzioni | Incrementi | Residuo corrente |
|---|---:|---:|---:|---:|
| A | 678:33 | 15:38 | 29:55 | 692:50 |
| B | 2055:45 | 84:00 | 0:00 | 1971:45 |
| V1 | 2734:18 | 99:38 | 29:55 | 2664:35 |
| Configurazione A | 43:20 | 0:00 | 0:00 | 43:20 |
| V1 con configurazione A | 2777:38 | 99:38 | 29:55 | 2707:55 |

Configurazione aggiuntiva B: NV.

## 11. Controlli prima dell'approvazione

Verificare:

- Esistenza della stima originaria.
- Pertinenza dell'evidenza.
- Lavoro gia escluso dalla baseline.
- Eventuali sovrapposizioni.
- Dipendenze residue.
- Integrazioni ancora necessarie.
- Collaudi ancora necessari.
- Assenza di doppio conteggio.
- Correttezza aritmetica.
- Motivazione della variazione.

La riduzione deve riferirsi
a lavoro realmente ancora stimato.

## 12. Aggiornamento del Registro

Aggiornare questo documento
quando viene individuata o approvata
una variazione quantitativa.

Conservare il collegamento
alla relativa scheda RC.

Aggiornare i riepiloghi derivati
soltanto dopo l'approvazione.

Non alterare retroattivamente
i consuntivi delle sessioni concluse.

Non duplicare le motivazioni:
utilizzare riferimenti alle evidenze
e alle schede tecniche autorevoli.

## 13. Collegamenti e limiti

- ARC-REG-001.
- V1-MET-001.
- V1-EST-001.
- V1-EST-002.
- DUP-A-001.
- DUP-B-001.
- RC-REG-001.

La struttura del Registro delle variazioni
e' introdotta nella sessione S046
come strumento organizzativo permanente.

Non costituisce una nuova stima PERT.

Non costituisce autorizzazione
a modificare le stime approvate.

Alla data di istituzione non risultavano variazioni quantitative.
