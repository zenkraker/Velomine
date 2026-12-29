---
title: Percorsi
description: I tuoi percorsi, quelli condivisi da altri e come trovarne uno in base a come ti senti.
---

Un **percorso** è una linea sulla mappa con distanza e dislivello, e nient'altro su quando o a che velocità qualcuno l'ha percorso. **Percorsi** è una pagina a sé nel menu, aperta anche a chi non è in un club.

## Mappa ed Elenco

**Dove si trova:** Percorsi, poi *Mappa* o *Elenco* in alto.

Due viste, e tre controlli accanto (sul telefono sono sotto *Filtri*):

- **Mappa** trova i percorsi che partono nella parte di mappa che stai guardando (vedi [Cerca sulla mappa](#cerca-sulla-mappa)).
- **Elenco** mostra i percorsi uno per uno, come schede.
- **Fonte** sceglie quali percorsi: *Tutti i percorsi* (la mappa), *I miei percorsi* (tutti quelli di cui sei proprietario), *Percorsi condivisi* (quelli che altri ciclisti hanno mostrato al tuo club o a tutti su questo server, con il nome di chi li ha aggiunti) o *Scelti*, quelli presi con *Pedala questo percorso*.
- Il **fondo** (asfalto, sterrato, montagna, misto) e l'**ordine**.

## Aggiungere e condividere un percorso

**Dove si trova:** Percorsi › *Aggiungi un percorso*, e Percorsi › un percorso › `⋯` › *Condividi percorso*. Aggiungine uno da una tua attività o da un file GPX.

Un percorso ricavato da un'attività è una copia ritagliata per la privacy: le tue zone di privacy e l'inizio e la fine nascosti sono già applicati, e l'anteprima mostra esattamente ciò che vedranno le persone con cui condividi.

**Chi può vederla** ha tre scelte, modificabili in qualsiasi momento dal menu `⋯` del percorso:

- **Solo io** (predefinito).
- **Il mio club**, disattivato finché non entri in uno.
- **Tutti** su questo server. Il tuo nome è visibile a loro.

Un percorso lo condivide sempre un singolo ciclista, mai il club. Scegliere più tardi *Solo io* lo ritira dagli altri, ma resta tuo. Solo il proprietario può modificare o eliminare un percorso.

## La pagina di un percorso

**Dove si trova:** Percorsi › un percorso.

*Pedala questo percorso* e *Scarica il GPX* sono le azioni della pagina. La pagina mostra distanza, dislivello, fondo, chi può vederlo e un **tempo stimato** per te: al ritmo delle tue attività passate oppure, finché non ne hai tre dell'ultimo anno all'aperto e senza motore, a uno sforzo facile da FTP e peso. Senza nessuno dei due è il tempo di un ciclista di riferimento (75 kg, sforzo facile al 65 % dell'FTP), e la pagina lo dice. Una linea senza altimetria non ha stima.

**Pedala questo percorso** sceglie il percorso, e il pulsante diventa *Scelto*; premilo di nuovo per toglierlo. Nell'app Android apre anche il [registratore](/docs/it/activities-and-recording/#registrare-con-lapp-android) con quel percorso.

## Cerca sulla mappa

**Dove si trova:** Percorsi › Mappa. La casella della frase è *Che giro ti va di fare?*

Sposta o ingrandisci la mappa: l'elenco mostra fino a 50 percorsi che partono nella vista, i più vicini al centro per primi. Ogni scheda mostra il tuo tempo, al ritmo delle tue uscite passate. È calcolato ogni volta e mai salvato. Con troppo poche uscite viene da FTP e peso, e senza quelli si mostra il tempo del ciclista di riferimento, e lo si dichiara.

**Controlli esatti:** fondo, distanza massima, tempo massimo e *Fattibile al mio sforzo facile*: nessun tratto del percorso scende sotto i 6 km/h al 65 % del tuo FTP.

**Che giro ti va di fare?** Scrivi una frase in italiano o in inglese, come *una salita ripida e voglio sudare* o *qualcosa di tranquillo*. Velomine la traduce in desideri: facile, impegnativa, salite ripide, pianeggiante, saliscendi, corta, lunga, ad anello, strada, sterrato. Ogni desiderio è un chip che puoi togliere; i desideri filtrano i percorsi e li ordinano per vicinanza al loro obiettivo.

- I desideri in contrasto (facile e impegnativa, pianeggiante e salite ripide, corta e lunga) compaiono come due chip: tocca quello che intendevi.
- Ciò che Velomine non sa misurare, come *panoramico* o *strade tranquille*, viene indicato come *Non ho potuto usare*, e il resto vale ancora.
- Una parola dopo *no*, *not*, *nothing*, *senza* o *niente* viene scartata, quindi *niente di ripido* non chiede salite ripide. Per ora non esclude i percorsi ripidi dai risultati.
- *Impegnativa* ordina anche per quanti chilometri stanno sotto i 6 km/h. Questo ordinamento è sperimentale.

Dietro la casella c'è un piccolo modello linguistico che gira in un suo contenitore sul tuo server. La frase va solo al tuo server e non viene mai registrata né salvata. Se il modello è spento o non risponde, una lista di parole nelle due lingue legge la frase al suo posto, e tutto il resto funziona. Vedi [Ricerca dei percorsi a sensazione](/docs/it/self-hosting/#route-search-by-feel) per avviarlo, dimensionarlo o spegnerlo.

I percorsi si confrontano con un profilo misurato (quanta linea sta a ogni pendenza, le salite più ripide e più lunghe, se è ad anello e il suo tempo stimato), mai con i nomi o le descrizioni. Le attività non vengono mai cercate.

## Segnalazioni e moderazione

**Dove si trova:** Percorsi › un percorso › `⋯` › *Segnala questo percorso*. Per i moderatori: Percorsi › *Percorsi segnalati*.

Ogni ciclista che vede un percorso condiviso può **segnalarlo** dal menu `⋯` con un breve motivo. Il proprietario di un club vede le segnalazioni sui percorsi condivisi con il suo club, e l'amministratore del server quelle sui percorsi condivisi con tutti. Un moderatore può **nascondere** un percorso: esce da elenchi, mappa e ricerca per tutti tranne il proprietario, che lo conserva, viene informato di chi l'ha nascosto e non può condividerlo di nuovo finché non viene mostrato. Non si elimina nulla. La pagina delle segnalazioni elenca ciò che è stato segnalato e ciò che è nascosto.
