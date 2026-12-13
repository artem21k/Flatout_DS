#!/bin/bash
set -e
mkdir -p out
cp proj/Flatout-DS.nds out/FlatOut_DS_V51_Music.nds
mkdir -p nm/proj
cp -r proj/{Makefile,source,icon.bmp} nm/proj/
cd nm
sed -i 's/-lfilesystem -lfat //g' proj/Makefile
python3 - <<'PY'
from pathlib import Path
p=Path('proj/source/audio.h');s=p.read_text();s=s[:s.index('/* ================================ MUSIC')]+'''static void musStop(void){}
static void musMenu(void){}
static void musPlayRace(void){}
static void musUpdate(void){}
static void musApply(void){musVol=0;}
'''+s[s.index('#else\nstatic void sndInit'):];p.write_text(s)
p=Path('proj/source/main.c');s='#define NO_INTRO_FS 1\n'+p.read_text();s=s[:s.index('    if(nitroFSInit')]+'''    bootMsg("6 NO MUSIC BUILD");
'''+s[s.index('#endif',s.index('    if(nitroFSInit')):];p.write_text(s.replace('musVol=5','musVol=0').replace('"MUSIC VOLUME",musVol','"MUSIC OFF",0').replace('V51 R0','V51 NM'))
PY
make -C proj TARGET=Flatout-DS >build.log 2>&1
ndstool -c proj/Flatout-DS.nds -9 proj/Flatout-DS.elf -7 "$DEVKITPRO/libnds/default.elf" -b proj/icon.bmp 'Flatout DS V51;No Music;Homebrew'
cp proj/Flatout-DS.nds ../out/FlatOut_DS_V51_No_Music.nds
