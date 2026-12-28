---
title: Portare dentro le attività
description: Carica file, importa un export di Strava o registra con l'app Android.
---

## Da file

**Dove si trova:** Attività › Diario › *Carica attività*.

*Carica attività* accetta file FIT, GPX e TCX, compressi con gzip o no. Sul web puoi anche trascinare nella pagina file, o un'intera cartella: la cartella di un ciclocomputer, o la cartella *Activities* di Zwift, entra come un unico lavoro con un solo rapporto, non un messaggio per ogni file. Un file FIT che contiene più attività diventa un'attività per ciascuna. Ogni altro tipo di file viene rifiutato, qualunque sia il suo nome, e non viene conservato.

A fine lavoro vedi dei conteggi: attività nuove, attività già presenti, file che non è stato possibile leggere (con nomi e motivi) e file saltati perché non sono file di attività.

## Da Strava

**Dove si trova:** Attività › Diario › `⋯` › *Importa da Strava*.

Richiedi il tuo export da Strava, scegli *Importa da Strava* e seleziona lo ZIP. Il server lo legge, un'attività per ogni attività di Strava, e una pagina di avanzamento conta quelle importate, quelle già presenti, quelle non leggibili e quelle saltate. Importando più avanti un export più recente, si saltano quelle già presenti. Le attività che non sono ciclismo vengono saltate e conteggiate, le foto e gli altri file vengono ignorati, e l'archivio viene eliminato a importazione conclusa.

## Da un servizio collegato

**Dove si trova:** Profilo › Servizi collegati › *Collega Wahoo*, *Collega Hammerhead* o *Collega Garmin*, quando chi gestisce il server lo ha [configurato](/docs/it/configuration/#connected-services).

Approvi Velomine sulla pagina del servizio, e le tue attività passate e nuove arrivano poi da sole. Garmin invia solo quelle che registri dopo il collegamento: carica le precedenti come file. Dall'app Android si apre Velomine nel browser: accedi e collega il servizio lì. Le attività che non sono ciclismo vengono saltate. *Scollega*, nel menu `⋯`, interrompe il collegamento; le attività già arrivate restano.

## Da una cartella monitorata

Su un server self-hosted chi lo gestisce può dare a ogni membro una cartella: i file di attività salvati lì entrano da soli. Vedi [Self-hosting](/docs/it/self-hosting/#watch-folder).

## Da Hammerhead

**Dove si trova:** Profilo › Servizi collegati › *Collega Hammerhead*, quando chi gestisce il server lo ha [configurato](/docs/it/configuration/#connected-services).

Approvi Velomine sulla pagina di Hammerhead, e le attività passate e nuove del tuo Karoo arrivano poi da sole. Dall'app Android si apre Velomine nel browser: accedi e collega il servizio lì. *Scollega* interrompe il collegamento; le attività già arrivate restano.

## Dall'app Android

**Dove si trova:** Attività › Prossime › *Pedala e basta* (o *Inizia* su una scheda). Vedi [Attività e registrazione](/docs/it/activities-and-recording/#registrare-con-lapp-android).

L'APK è allegato a ogni [release](https://github.com/zenkraker/Velomine/releases/latest). Su iPhone usa la web app nel browser; il registratore per iOS non è ancora pronto.

## Cosa fa Velomine con un'attività

- **Duplicati.** La stessa attività proveniente da un'altra app o da un altro dispositivo viene riconosciuta (stesso file, oppure partenza, durata e distanza quasi uguali) e tenuta nascosta. Un singolo caricamento te lo segnala; un'importazione la conta. Se elimini l'attività tenuta, la sua copia nascosta viene letta di nuovo.
- **Velocità** viene dal dato di velocità del file quando la maggior parte dei campioni lo contiene, altrimenti dalle posizioni GPS. Ogni attività registra quale dei due.
- **Il file originale** viene conservato così come ricevuto, per sempre. Quando la lettura di Velomine migliora, le tue attività più vecchie vengono rilette dai loro file. Scaricalo dal menu `⋯` dell'attività.
- **Niente misuratore di potenza?** Il punteggio di sforzo viene dalla potenza, altrimenti dalla frequenza cardiaca, altrimenti da quanto è sembrata dura, altrimenti dai watt stimati da velocità e pendenza. I numeri stimati sono sempre indicati come stimati.

Le formule sono nei [modelli di allenamento](https://github.com/zenkraker/Velomine/blob/main/docs/training-models.md).
