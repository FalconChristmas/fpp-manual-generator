# File Manager {#file-manager}

The **File Manager** is where you manage the personalized files on your FPP —
uploading, downloading and, in some cases, editing them. Open **Content Setup →
File Manager**. 

![The File Manager.](images/fileManager.png)

> **Note:** The available options depend on the FPP mode (Player or Remote).

The upper‑right of the screen shows the number of items of the file type you
are viewing and total size of those files. With the filter turned on, the count is
labelled **Filtered items** and covers only the files the filter is showing. Tabs with no files in them can be
hidden with **Hide Empty Tabs**; that switch and **Enable Filter** are repeated at
the bottom of the page (and live on [FPP Settings → UI](#ui)).
You can sort the columns by clicking on the up or down arrows above the column or 
you can filter the list entering the search criteria in the boxes above the columns.

## File categories

Files are grouped into tabs. Most tabs share **Clear**, **Download**, **Rename**
and **Delete**; the type‑specific options are noted below.
You can multi-select files using shift-click or cmd/ctrl-click.
**Clear** will clear your selection.

- **Sequences** – your `.fseq` files. Additional options include:
  -  **Play** / **Play Here** (Player mode only) both will start the sequence. 
  -  **Sequence Info** shows a plain‑English summary of the file: its format, what
     created it and when, its media (and whether that media is on this device),
     length, frame rate and the channels it holds. **Raw data** shows the full
     header.
  -  **Add To Playlist** appends to the selected playlist without checking for duplicates.
- **Audio** – audio files. Additional options include:
  - **Listen** plays the file on your computer, in a player on the page that you
    can skip through. Closing the player stops it.
  - **Normalize** makes the selected songs play equally loud (see
    [Normalizing loudness](#normalize)).
  - **Add To Playlist** appends to the selected playlist without checking for duplicates.
- **Video** – video files. Additional options include:
  - **View** plays the file on your computer, in a player on the page. For a format
    your browser cannot decode (some MKV and AVI files) it offers a download
    instead; the file still plays on FPP.
  - **Normalize** matches the video's sound to your normalized songs (see
    [Normalizing loudness](#normalize)). Videos without sound are skipped.
  - **Video info** shows codec, aspect ratio, duration, etc. 
  - **Add To Playlist** appends to the selected playlist without checking for duplicates.
- **Images** – image files. This will also display a thumbnail of the image and animated gifs will be animated. Additional options include: 
  - **View** this will allow you to see the image with an option to view full size.
  
![The File Manager-Images.](images/fileManager-images.png)

- **Effects** – effect sequences (`.eseq`), Additional options include: 
  - **Sequence Info** shows a summary of the effect: format, length, frame rate and
    the channels it draws on.
- **Scripts** – shell scripts, Additional options include: 
  - **View** allows you to view the script text 
  - **Run** useful for testing
  - **Edit** edit the code in the browser 
  - **Copy** duplicate the script under a new name 
  - **Add To Playlist**.
  
> **Note:** Scripts will be deprecated in v11
 
- **Logs** – system logs for troubleshooting. Additional options include:
  - **Diagnostic Report** opens the [Diagnostic Report](#diagnostic-report)
    wizard, which builds a report of settings, configuration, the main logs and
    system diagnostics that you can download or send. (It replaces the old
    **Zip** button; to keep a copy of one log, select it and use **Download**.)
  - **View** shows the log. 
  - **Tail** shows just the last 50 lines.
  - **Tail Follow** shows the last 50 lines and a live update as entries are added.
- **Uploads** – files that do not fit the standard formats, including `.fppos`
  upgrade files; Additional options include:
  - **Copy** duplicate the file under a new name
- **Crash Reports** – crash reports FPP has generated, plus any
  [Diagnostic Report](#diagnostic-report) you built but did not send (their names
  end in `-manual`). FPP keeps crash reports on the device even when you have
  chosen not to send crash data to the developers (see
  [FPP Settings → Privacy](#privacy)), so you can inspect one yourself. Additional
  options include:
  - **Upload and Delete** sends the selected reports to the developers, then
    removes them from the player. The confirmation shows who receives them and
    what they contain.
  - **Delete** discards reports without sending them.
- **Backups** – any manual backups you have created (see [Backup and Restore](#backup-restore)).
- **Config** – FPP's own configuration files. Additional options include:
  - **View** shows the file.
  - **Edit** opens it in an in‑browser editor to change and save directly. This is the same
  content the JSON configuration backup captures.

> **Warning:** Editing configuration files by hand bypasses every check the
> normal settings pages make, and a malformed file can cause catastrophic results. Take
> an [FPP Backup](#fpp-backup) first.

> **Tip:** **Add To Playlist** pairs a sequence with its matching audio or video
> file, and the other way round. At the Advanced UI level the dialog has a **Don't
> automatch media files** box (**Don't automatch sequence files** when adding audio
> or video). Tick it to build a playlist of only sequences, only audio or only
> video. FPP remembers your choice.

## Normalizing loudness {#normalize}

Songs from different sources are often mastered at very different volumes.
**Normalize**, on the **Audio** and **Video** tabs, evens them out so you do not
have to ride the volume control during a show. It replaces the **MP3Gain** button
of earlier FPP 10 releases.

![The File Manager's Audio tab, with the Normalize button.](images/fileManager-audio.png)

FPP measures how loud each selected file is and stores a volume change for it,
which it applies whenever that file plays. **The files themselves are never
changed**, so their quality, timing and sync are untouched, and it works with any
format FPP can play.

Select the files, click **Normalize**, and choose:

- **Loudness** – the level to aim for. **‑18 LUFS** is recommended, because almost
  every commercial song can reach it. A song is never turned up so far that its
  peaks would clip, so at a louder setting quiet songs may fall short. Make up the
  overall level with your amplifier, FM transmitter or FPP's volume.
- **Match songs by** – **How they sound on show speakers / FM** (recommended)
  allows for deep bass that outdoor speakers barely reproduce. **Standard loudness
  (LUFS)** uses the standard measurement.

**Remove Normalization**, in the same dialog, makes the selected files play as
recorded again.

> **Tip:** Use the same **Loudness** for every song and video in the show. When you
> normalize several songs together, the summary at the end tells you the loudest
> level that all of them can reach.

> **Note:** Renaming or copying a file in the File Manager keeps its setting. If you
> upload a new version of a song, normalize it again. Measuring is quick on a
> multi‑core Pi, but on a single‑core board such as a BeagleBone Black it can take
> about as long as the song itself.

## Uploading files

Upload files by dragging them from your computer's file manager onto the **Drag &
Drop or Select Files to upload** area. FPP shows each file on the tab appropriate
to its type; anything that does not match a standard type appears on the
**Uploads** tab. 

> **Tip:** xLights **FPP Connect** is a more efficient method to upload sequences since
> is supports the sparse format. and media directly, so for
> everyday sequencing you often will not need the File Manager by hand. 

> **Tip:** Watch free space (shown in the header warnings and on *FPP Settings →
> Storage*). Large video files and many sequences can fill smaller SD cards.
