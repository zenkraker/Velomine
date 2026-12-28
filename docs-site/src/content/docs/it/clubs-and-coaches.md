---
title: Club e allenatori
description: Entrare in un club o avviarne uno, pianificare le attività e cosa può vedere un allenatore.
---

Puoi pedalare da solo e unirti a un club quando vuoi. Puoi uscirne in qualsiasi momento, e le tue attività restano tue. Chi non è in un club vede una riga discreta sopra le sue attività, *Pedala al tuo ritmo*, con *Vedi i club* e *Non ora* (che la nasconde per sempre).

## Entrare

**Dove si trova:** Club (quando non ne sei in nessuno). La voce del menu è solo *Club* finché non entri in un club; dopo porta il nome del tuo club.

La pagina si chiama *Entra in un club* e riunisce i tre modi per entrare. *Continua senza club* porta alla Home. In alto ci sono *Sfoglia* (l'elenco in un foglio) e *Crea*.

- **Con un codice.** Scrivi il codice nel modulo in alto e tocca *Entra*. Il proprietario condivide un codice di accesso o un link; aprilo e sei dentro.
- **Sfoglia i club.** Sotto il modulo, oppure Home › Attività › *Vedi i club*. I club entro 200 km dalla tua posizione o da un luogo salvato (tocca *Entro 200 km* per cambiare luogo), dal più vicino, fino a 50. Cerchi per nome e filtri per *Strada*, *Gravel*, *Mountain bike* o *Pista*. Ogni riga mostra la sede del club, la disciplina, i ciclisti, le uscite del club pianificate a settimana e la distanza. La tua posizione serve solo a ordinare l'elenco e non viene conservata. Il pulsante dipende da come si entra nel club: *Entra* (aperto: sei dentro subito), *Richiedi* (decide il proprietario; puoi aggiungere una parola, e la riga diventa *Richiesto*) o *Entra con un codice* (nessun pulsante: chiedi il codice al proprietario). Un club pieno, con il piano scaduto o che ha chiuso le porte te lo dice. Puoi avere una sola richiesta aperta. La riga del club mostra *Richiesto*; toccala e conferma per ritirare la richiesta. Chiederne un altro ritira la precedente. Se l'ingresso non riesce, il riquadro sopra il modulo dice perché (*Questo club è al completo.*, il piano è scaduto, oppure *Sei già in un club.*); chiudilo con la ✕.
- **Crea un club.** **› *Crea***: un nome, una sede (facoltativa, fino a 100 caratteri), una disciplina principale (facoltativa) e come si entra (*Aperto*, *Su richiesta* o *Con codice*; *Su richiesta* di default). Ne diventi il proprietario. Il club si trova sfogliando quando ne imposti il luogo e attivi *Mostra questo club ai corridori vicini* nella sua pagina. Su un server self-hosted è disponibile quando `VELOMINE__ACCOUNTS__CLUBCREATIONENABLED` è attivo.

Il proprietario decide su ogni richiesta (**Club › Richieste di ingresso**). Un nuovo membro entra come ciclista.

## La pagina del tuo club

**Dove si trova:** Club. La pagina mostra il nome del club con il tuo ruolo e il numero dei membri, e sotto una riga con sede, disciplina e come si entra (per esempio *Vancouver, BC · Strada · Aperto a tutti*). Per proprietari e allenatori il numero dei membri apre la pagina Membri. Poi una scheda per ogni parte, ognuna collegata alla sua pagina completa: attività del club, percorsi, atleti e ciò che condividi. Proprietari e allenatori vedono anche il piano (per esempio *24 di 50* membri), il codice di accesso, le richieste di ingresso, i membri e la posizione.

- **Club › `⋯`** contiene *Modifica club* per il proprietario (sede, disciplina e come si entra; *Annulla* o *Salva*), poi *Esci dal club* per un membro, o *Rigenera il codice di accesso* per il proprietario (il proprietario non può uscire). Uscire e il nuovo codice chiedono conferma.

## Ruoli

**Dove si trova:** Club › *N membri →* (proprietari e allenatori). L'*Elenco del club* mostra ogni membro con il ruolo e il giorno di ingresso, e *N attivi*. Per il proprietario ogni riga ha un menu per cambiare il ruolo, e *Copia il link d'invito* (*Copia invito* su telefono) copia un link per entrare nel club.

| Ruolo | Può |
|-------|-----|
| **Corridore** | Vedere le attività del club, parteciparvi, condividere ciò che sceglie. |
| **Allenatore** | Inoltre pianificare le attività del club e leggere ciò che gli atleti condividono con lui. |
| **Proprietario** | Inoltre gestire i membri, i loro ruoli e le richieste di ingresso, e moderare i percorsi condivisi con il club. |

Il proprietario non ha accesso ai dati di un ciclista oltre a ciò che il ciclista condivide.

## Attività del club e percorsi

**Dove si trova:** Club › Attività del club.

- La pagina è il calendario del club: ogni attività ha data, orario e luogo di ritrovo, un ritmo, e può avere un percorso. Mostra se ci sei, se è al completo o se è annullata.
- **Club › Attività del club › *Programma un'attività del club*** (*Pianifica* sul telefono; proprietari e allenatori) è un modulo con i dettagli, il ritmo, il numero di posti e un percorso facoltativo.
- **Club › Attività del club › un'attività › *Ci sono* / *Non vengo più*** iscrive o cancella. La pagina mostra anche ritmo, no-drop e posti, il punto di ritrovo, il percorso, le note e chi partecipa. Chi pianifica ha il menu `⋯` con *Modifica l'attività* e *Annulla l'attività*, entrambe con conferma.
- Un'attività a cui hai aderito compare nella [Home](/docs/it/activities-and-recording/#home) nel suo giorno. Ciò che registri è tuo; il club non apprende nulla dal fatto che tu l'abbia avviata.
- **Club › Attività del club › `⋯` › Abbonamento al calendario** dà un indirizzo privato che la tua app di calendario può seguire. L'indirizzo viene mostrato una sola volta ed è un segreto: *Sostituisci* termina il vecchio, e *Ferma l'indirizzo* lo rimuove.
- **Percorsi** è una tua pagina nel menu, non quella del club: ogni ciclista sceglie se mostrare un percorso al club, e il club lo vede con il nome del ciclista. Vedi [Percorsi](/docs/it/routes/).

## Allenatori e atleti

**Dove si trova:** Club › Atleti (proprietari e allenatori).

Un allenatore vede solo ciò che ogni ciclista condivide, e solo in lettura. L'elenco mostra i membri che condividono con te; aprirne uno mostra dei chip per ciò che è condiviso e una scheda per ogni parte: attività, allenamento, percorsi, benessere (punteggi e RPE, mai le note). Con le attività condivise e l'allenamento automatico attivo, una scheda **Piano** mostra l'obiettivo e le sessioni della settimana, pianificate accanto a quelle fatte. **Atleti › un atleta › un'attività** apre un'attività condivisa; senza una concessione per il percorso non ha la mappa.

Tutto ciò che apri viene registrato per il ciclista, che può leggerlo. Vedi [Privacy e condivisione](/docs/it/privacy-and-sharing/).
