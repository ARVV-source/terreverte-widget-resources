<h1 align="center">Terreverte Resources</h1>

<p align="center">CPU, RAM, GPU and disk in big numbers for the KDE Plasma 6 desktop.</p>

<p align="center">
  <img alt="KDE Plasma 6" src="https://img.shields.io/badge/KDE_Plasma-6-8f9f5c?style=flat-square&logo=kde&logoColor=white">
  <a href="LICENSE"><img alt="License: GPL-3.0" src="https://img.shields.io/badge/license-GPL--3.0-8f9f5c?style=flat-square"></a>
</p>

<p align="center">
  <img src="screenshots/resources.png" width="424" alt="CPU, RAM, GPU and disk, each with its number and a thin bar">
</p>

- **A number and a bar** for CPU, RAM, GPU and disk, with temperatures. The bar turns yellow and red when it gets serious.
- **Click** it to open System Monitor.
- It pauses when a maximized window covers the desktop.
- An NVIDIA GPU is only read while the computer is plugged in: reading it all the time keeps it from powering off and drains the battery. On battery it shows the other GPU.

## Usage

    git clone https://github.com/ARVV-source/terreverte-widget-resources
    cd terreverte-widget-resources
    ./install.sh      # install, or update if you changed something
    ./uninstall.sh    # remove it

To move it or resize it: right-click the desktop → Enter Edit Mode.

The interface is in English, with a Spanish translation. To add a language, copy `po/es.po` to `po/<code>.po` and translate it.

The big numbers use [Outfit](https://github.com/Outfitio/Outfit-Fonts), by the Outfit Project Authors (SIL Open Font License 1.1): only its medium weight. The license is next to the font.

## More from Terreverte

Small pieces for a calm KDE desktop. Each one works on its own.

| | |
|---|---|
| [Style](https://github.com/ARVV-source/terreverte-style) | rounded corners and transparency |
| [Top Bar](https://github.com/ARVV-source/terreverte-top-bar) | active app, clock and system monitor |
| [Dock](https://github.com/ARVV-source/terreverte-dock) | a short dock with a wave |
| [Launcher](https://github.com/ARVV-source/terreverte-launcher) | full-screen app menu |
| [Clock](https://github.com/ARVV-source/terreverte-widget-clock) | big clock and date |
| [Music](https://github.com/ARVV-source/terreverte-widget-music) | what is playing |
| [Battery](https://github.com/ARVV-source/terreverte-widget-battery) | charge, time and health |
| [Notes](https://github.com/ARVV-source/terreverte-widget-notes) | quick notes |
| [Comics](https://github.com/ARVV-source/terreverte-widget-comics) | a random comic panel |
| [World Loading](https://github.com/ARVV-source/terreverte-world-splash) | login splash with chunks |

License: GPL-3.0-or-later
