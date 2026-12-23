# About This Manual {-}

This manual covers **Falcon Player (FPP) version 10.6**. FPP 10 introduced a
significant number of changes over the 9.x series, including a refreshed user
interface, a reorganized Settings page, a new audio/video pipeline based on
PipeWire and GStreamer, and expanded MultiSync and health‑monitoring features.
There were also some significant changes in the User Interface since version 10.0
was released, so if you are not on version 10.6, the screenshots could be a bit different.

If you need a manual for an older version, see the [Falcon Christmas.github repository](https://github.com/FalconChristmas/FalconChristmas.github.io).

The screenshots in this manual were taken from a running FPP 10.6 system. Your
screens may differ slightly depending on your hardware platform (Raspberry Pi,
BeagleBone, or a generic Linux/Docker host), the capes or hats you have
installed, and your **UI Level** setting (see the [FPP Settings → UI](#ui) section).
Screens that require specialised cape hardware are noted where they appear.

> **Tip:** Press **F1** on any FPP page to open context‑sensitive help.

## Conventions used in this manual {-}

- **Bold** text indicates on‑screen buttons, menu items, tab names, and settings.
- Menu paths are written as **Menu → Sub‑item**, e.g. **Status/Control → FPP Settings**.
- Notes and warnings are called out in indented blocks.

## What's new in FPP 10 {#whatsnew -} 

The most visible and important changes since 9.x include:

- **Redesigned UI** – a new top navigation bar grouped into *Status/Control*,
  *Content Setup*, *Input/Output Setup*, and *Help*, with a persistent header
  showing host name, player state, CPU temperature, IP addresses and time.
- **Reorganized FPP Settings** – settings are now split across clearly labelled
  tabs (Playback, Audio/Video, Localization, UI, Email, MQTT, Privacy,
  Input/Output, Logging, Services, Storage, System, Developer). Each setting is
  tagged with a *UI Level* marker so you can choose how much detail to see.
- **New audio/video pipeline** – audio and video routing is now handled by
  **PipeWire** with **GStreamer**, adding audio output groups (per‑output delay
  and EQ), a routing matrix, a live audio mixer, AES67, Opus and VBAN network
  audio, video output/input groups and RTSP video outputs. This is significant enough to have its own chapter, *The PipeWire Audio
  & Video Pipeline*.
- **Pixel Overlay Model improvements** – a model **preview**, plus support for
  xLights **submodels** and **model groups**, all addressable by name through the
  overlay commands.
- **Improved MultiSync** – faster remote discovery, clearer remote status, and
  more reliable synchronised playback across players and remotes.
- **System Health Check** – a consolidated health page that provides warnings
  about storage, services, audio/video, temperature and configuration issues.
- **Expanded plugin and package management** – a reworked Plugin Manager and a
  Packages page for installing optional software.
- **Interactive API explorer** – a built‑in, browsable reference for FPP's REST
  API (**Help → REST API**), letting you inspect and try every endpoint on the
  device. It replaces the old static API help page, and plugins can now document
  their own HTTP routes alongside FPP's. See the *Protocols, Ports and the API*
  appendix.
- **Variables and Recurring Tasks** – FPP can now store named **Variables** and
  act on them: a **Set Variable** command stores values (fixed, counter, random,
  or a calculated expression), an **If** command branches on them, and any
  command's text field can substitute one with `%VAR:name%`. **Recurring Tasks**
  run a command or preset on a repeating interval and can capture its result into
  a variable. Both are on the *Content Setup* menu at the **Advanced** UI level
  and have their own chapters, [Variables](#variables) and [Recurring Tasks](#recurring-tasks).
- **Categorized FPP Commands** – the command list is now grouped (Audio, Effects,
  Events, Media, Playlist, Pixel Overlay, Outputs, System) and each command is
  tied to a UI Level, so the Basic level shows only everyday commands. Command
  arguments now carry their own help tooltips.
- **Temporary Advanced UI level** – you no longer have to change your UI Level
  permanently to reach one Advanced setting. A button on [FPP Settings → UI](#ui)
  unlocks the Advanced UI for 15 minutes, with an unlock icon in the header while
  it is active.
- **Reworked Plugins page** – a card/grid layout with plugin icons, categories,
  popularity, live counters and filtering, an *Installed / Available / Updates*
  tab strip, and a single search box that also accepts a `pluginInfo.json` URL.
  Plugins can now be loaded and unloaded without restarting FPP.
- **Playlist improvements** – the entry editor has been redesigned into labelled
  sections with help tooltips, and a media entry can now carry **companion
  media** that lives and dies with it.
- **Calendar view of the schedule** – alongside the weekly preview, the Scheduler
  offers a month/calendar view of what will actually run.
- **Diagnostic Report** – press **F8** on any page to build a report of the
  device's logs, configuration and health‑check data, review it, send it to the
  developers and open a pre‑filled GitHub issue — see [Diagnostic
  Report](#diagnostic-report).
- **Keyboard shortcuts and settings search** – **F1** opens help for the current
  page, custom shortcuts can trigger presets, commands or pages
  ([Keyboard Shortcuts](#keyboard-shortcuts)), and a search box on FPP Settings
  finds a setting without knowing its tab.
- **Plugin privacy lights** – every plugin card shows six lights summarising
  what its author says it sends, collects and changes, and FPP keeps a history of
  plugin installs — see [Plugins](#plugins).
- **Guided first‑time setup** – a four‑step setup wizard (location, privacy,
  password, network) — see [Initial Configuration](#initial-configuration).

### Added in FPP 10.4 to 10.6 {-}

- **Normalize** – evens out the loudness of your songs and videos without changing
  the files. It replaces **MP3Gain** — see [Normalizing loudness](#normalize).
- **Smoother playback** – no gap in the sound between songs, and the display stays
  on between videos.
- **Model groups in more places** – test an xLights model group on [Display
  Testing](#display-testing), or send a playlist's video or images to one.
- **Testing chosen ports** – test only the pixel ports you tick, and open a
  controller's web page straight from [Channel Outputs](#channel-outputs).
- **ArtSync is off by default** *(10.6)* – if your ArtNet controllers rely on it, turn
  it on after upgrading — see [Channel Outputs](#channel-outputs).
- **Wi‑Fi recovery** – a player that fell back to its own access point rejoins your
  Wi‑Fi when it returns — see [Tethering](#tethering).
- **Scheduler warnings** – entries that will never run are flagged — see
  [Scheduler](#scheduler).
- **HDMI Display settings** – forced resolutions suited to each board, and a timing
  choice for displays that show no picture — see [Audio/Video](#audio-video).
- **Restoring one area** – a File Copy restore can bring back just the schedule, for
  example — see [Backup and Restore](#backup-restore).

Each of these areas is covered in detail in the relevant chapter.

> **Note:** FPP 10 continues to be developed after release, so a very recent
> build may show items this manual does not yet describe. The version you are
> running is shown at the top-left of every page and on *Help → System Upgrade*.
