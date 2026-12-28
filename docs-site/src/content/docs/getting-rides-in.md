---
title: Getting activities in
description: Upload files, import a Strava export or record with the Android app.
---

## From files

**Find it:** Activities › Logbook › *Upload activity*.

*Upload activity* takes FIT, GPX and TCX files, gzipped or not. On the web you can also drop files, or a whole folder, on the page: a bike computer's folder, or Zwift's Activities folder, goes in as one job with one report, not a message per file. A FIT file that holds several activities becomes one activity each. Any other kind of file is refused, whatever its name says, and is not kept.

When the job ends you see counts: new activities, ones that were already here, files that could not be read (with their names and reasons) and files skipped because they are not activity files.

## From Strava

**Find it:** Activities › Logbook › `⋯` › *Import from Strava*.

Request your export from Strava, choose *Import from Strava* and pick the ZIP. The server reads it, one activity for each Strava activity, and a progress page counts what was imported, already here, unreadable or skipped. Importing a newer export later skips what is already here. Activities that are not cycling are skipped and counted, photos and the other files are ignored, and the archive is deleted when the import finishes.

## From a connected service

**Find it:** Profile › Connected services › *Connect Wahoo*, *Connect Hammerhead* or *Connect Garmin*, when the operator has [set it up](/docs/configuration/#connected-services).

You approve Velomine on the service's own page, and your past and new activities then arrive by themselves. Garmin sends only the ones you record after connecting: upload older ones as files. From the Android app, this opens Velomine in your browser: sign in and connect there. Activities that are not cycling are skipped. *Disconnect*, in the `⋯` menu, stops it; the activities already here stay.

## From a watch folder

On a self-hosted server the operator can give each member a folder: activity files saved there come in by themselves. See [Self-hosting](/docs/self-hosting/#watch-folder).

## From Hammerhead

**Find it:** Profile › Connected services › *Connect Hammerhead*, when the operator has [set it up](/docs/configuration/#connected-services).

You approve Velomine on Hammerhead's own page, and the past and new activities from your Karoo then arrive by themselves. From the Android app, this opens Velomine in your browser: sign in and connect there. *Disconnect* stops it; the activities already here stay.

## From the Android app

**Find it:** Activities › Next › *Just ride* (or *Start* on a card). See [Activities and recording](/docs/activities-and-recording/#recording-with-the-android-app).

The APK is attached to every [release](https://github.com/zenkraker/Velomine/releases/latest). On an iPhone, use the web app in the browser; the iOS recorder is not built yet.

## What Velomine does with an activity

- **Duplicates.** The same activity from another app or device is recognised (same file, or nearly the same start, time and distance) and kept hidden. A single upload tells you; an import counts it. If you delete the activity that was kept, its hidden copy is read again.
- **Speed** comes from the file's own speed when most samples carry it, otherwise from the GPS positions. Every activity records which.
- **The original file** is kept as received, forever. When Velomine's reading improves, your older activities are read again from their own files. Download it from the activity's `⋯` menu.
- **No power meter?** The effort score comes from power, otherwise from heart rate, otherwise from how hard it felt, otherwise from watts estimated from speed and slope. Estimated numbers are always marked as estimated.

The formulas are in [the training models](https://github.com/zenkraker/Velomine/blob/main/docs/training-models.md).
