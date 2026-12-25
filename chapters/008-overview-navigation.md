# General Overview and Navigation {#general-overview-and-navigation}

## General Overview

The developers have built in several aids to explain the functionality of
different settings. Most settings will load based on the device FPP is running on, so
you only see what is relevant and things are less confusing. FPP also has
different **UI Levels** so that more advanced settings and functions do not
clutter the screens (see [FPP Settings → UI](#ui)).

The four levels are **Basic**, **Advanced**, **Developer** and **Experimental**. 

- Basic shows the settings most users need. 
- Advanced exposes most of FPP's features.
- Developer is for beta testers and developers that exposes fine detail settings. 
- Experimental is for experts only and can expose settings that hurt performance or cause problems if misused. 
 
In FPP 10 the level also governs which **FPP Commands** and which menu
entries you see, not just which settings.

> **Tip:** If you only need to configure one setting that requires an Advanced level
> setting, you do not have to change your UI Level permanently. 
> On [FPP Settings → UI](#ui) the **Change to Advanced UI for 15
> Minutes** button temporarily raises the level. While it is
> active, an **unlock** icon appears in the header showing roughly how long is
> left; click it (or **Exit Advanced Mode** on the UI settings page) to drop back
> immediately.

Many settings have a **Help popup**, identified by a blue question‑mark icon.
Hovering over the question mark brings up additional information specific to that
item. Individual **FPP Command arguments** carry these tooltips too.

## Program Settings and Navigation

The following chapters explain each program area and its settings, and how they
work. Depending on your setup or FPP version, the screens may look slightly
different.

The main page is reached from a web browser by entering the IP address or host
name of the device you set up — for example `192.168.1.101` or
`http://YardPi.local/` (yours will differ).

At the top of every page is a status/navigation section:

![The header and navigation section (Status page shown).](images/status-nav.png)

1. **FPP Logo and version** – the current version is shown, and links to the *System
   Upgrade* (About) page to check for updates.
2. **Host name** – this device's host name; it can be used to reach the device
   (e.g. `http://Pi-5-Dev.local/`) and links to the *Host & DNS Settings*
   page. (Not all networks support host‑name access.)
3. **Player status** – the current state. *Idle* when nothing is playing;
   *Playing* (hover to see the current sequence); or a *Stopped* icon when FPP is
   stopped.
4. **Sensors** – if the device has sensors, their readings appear here. Hovering over the sensor
   icon will show all available sensors and their values. Change the units under [FPP Settings → Localization](#localization). With more than one sensor, click to toggle between them.
5. **Network interfaces** – a graphical status of each interface; hover over the icon for
   details. For example:

    - ![Green Ethernet icon](images/status-header-ethernet.png) A live Ethernet connection with an IP address (this does not by itself guarantee the connection is valid).
    - ![Yellow Ethernet icon](images/status-header-ethernetLinkLocal.png) A DHCP Ethernet connection that received **no** address and gave itself a link‑local address (e.g. `169.254.x.x`) — usually because it is connected to a controller or directly to a computer.
    - ![Red Ethernet icon](images/status-header-ethernetDown.png) An Ethernet connection with a **static** IP address whose link is not up — check the cable and the device at the other end.
    - ![Wi‑Fi signal icon](images/status-header-wifi.png) A wlan0 connection with an IP address and signal strength (e.g. −57 dBm), also shown by the number of green bars.
    - ![Access point icon](images/status-header-accessPoint.png) The device operating as a wireless access point.

6. **Date and time** – the current system date and time.
7. **Platform graphic** – the hardware platform and variant (Raspberry, Beagle or other).
8. **Vendor logo** – may show your cape vendor's logo if you opted in for that.
9. **Section indicator** – which area of FPP you are in.
10. **Main navigation toolbar** – on every page; clicking a heading reveals the
    options for that category (each is covered in its own chapter). The headings
    are *Status/Control*, *Content Setup*, *Input/Output Setup* and *Help*.

Some menu entries only appear in certain circumstances:

- **Variables** and **Recurring Tasks** (under *Content Setup*) require the
  **Advanced** UI Level or higher — see [Variables](#variables) and
  [Recurring Tasks](#recurring-tasks).
- **Port Status** (under *Status/Control*) only appears on devices whose cape
  reports current monitoring. It was called *Current Monitor* before FPP 10.
- **Cape Info** (under *Help*) only appears when a cape or hat is fitted.
- Plugins add their own entries at the bottom of whichever menu their author
  chose.

In the upper‑right corner, **Press F1 for help** (or the F1 key) opens help
specific to the current page.

## Bottom control bar

At the bottom of every page are shortcuts to commonly used device functions:

- **Run FPP Command** – opens a popup to run one of the pre‑programmed FPP
  Commands (see [FPP Commands](#fpp-commands)).
- **FPP Mode** – change the FPP mode (see below).
- **Reboot** / **Shutdown** – restart or power down the device.
- **Restart FPPD** – stop and restart the FPP daemon, reloading many
  configuration changes without a full reboot.
- **Stop FPPD** – stop the FPP daemon.

## FPP Mode {#fpp-mode}

FPP runs in one of two primary modes:

1. **Player** – used when this device runs the show itself and/or sends show
   data to other controllers. A player can communicate with other devices in two
   ways:
    - **a. Output E1.31/DDP/ArtNet** to other controllers or FPP devices — sending
      the full pixel data frame by frame. Common on a wired network driving one
      or more controllers that do not support the Multisync protocol. This requires 
      the appropriate **Channel Outputs** to be configured.
    - **b. Send MultiSync packets** — used when you have more than one FPP device
      and want them synchronized via small sync packets (or devices that support MultiSync).
      Each **remote** needs only a copy of the sequence (`.fseq`) files; the **player** holds the
      playlists and schedules.
2. **Remote** – used to synchronize this device (and its attached controller or
   cape) to a player, in one of two ways:
    - **a. MultiSync** — the remote listens for MultiSync packets from a player and
      syncs its output to match. The remote needs a copy of every sequence
      (`.fseq`) that will be played (see the [MultiSync](#multisync) chapter).

        > **Tip:** Use FPP Connect in xLights to upload your sequences using the v2 Sparse format;
        > this will save a lot of space on your SD card.

    - **b. E1.31/DDP/ArtNet** — the remote receives streamed data instead; this
       requires the input to be configured (see [Channel Inputs](#channel-inputs) and
       [Separate Network](#separate-network)).

## Update indicators

FPP tells you when an update is available. What you see depends on the kind of
update:

- **Fixes for your version** – an orange icon appears in the header, beside the
  version number. Click it to go to *System Upgrade* and update.

    ![The update icon beside the version number.](images/status-header-updateIcon.png)

- **Minor upgrade** (a newer release of the same major version, e.g. 10.5 to
  10.6) – the orange icon appears, along with an orange bar offering the upgrade.
  Clicking the button in the bar opens the release notes; click **Upgrade** there
  to install it.

    ![The minor upgrade bar.](images/global-upgradeBanner.png)

- **Major upgrade** (a new major version, e.g. 9.5 to 10.6) – only the orange icon
  appears. A major upgrade might need a new operating system image, so click the icon
  to go to *System Upgrade* and use **Upgrade OS**. Make an [FPP Backup](#fpp-backup) first.
