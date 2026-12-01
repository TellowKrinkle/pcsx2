#!/bin/sh

if [ -z "$CONFIG" ] || [ -z "$MODE" ] || [ -z "$BIOS" ] || [ -z "$PCSX2" ] || [ $# -ne 2 ]; then
	echo "Usage: MODE=mode CONFIG=dir BIOS=bios PCSX2=pcsx2 $0 tests output" >&2
	exit 1
fi

mkdir -p "$CONFIG/PCSX2/inis"

cat <<-EOF > "$CONFIG/PCSX2/inis/PCSX2.ini"
[UI]
SettingsVersion = 1

[Folders]
Bios = $(dirname "$BIOS")

[Filenames]
BIOS = $(basename "$BIOS")

[Logging]
EnableEEConsole = true
EnableIOPConsole = true

[EmuCore]
HostFs = true

EOF

case $MODE in
	recompiler)
		# Renderer 12 is OpenGL
		cat <<-EOF >> "$CONFIG/PCSX2/inis/PCSX2.ini"
			[EmuCore/CPU/Recompiler]
			EnableEE = true
			EnableIOP = true
			EnableVU0 = true
			EnableVU1 = true

			[EmuCore/GS]
			Renderer = 12
		EOF
		;;
	interpreter)
		# Renderer 13 is Software
		cat <<-EOF >> "$CONFIG/PCSX2/inis/PCSX2.ini"
			[EmuCore/CPU/Recompiler]
			EnableEE = false
			EnableIOP = false
			EnableVU0 = false
			EnableVU1 = false

			[EmuCore/GS]
			Renderer = 13
		EOF
		;;
	*)
		echo "Unrecognized mode $MODE" >&2
		exit 1
		;;
esac

"$1/run.sh" "$PCSX2" "$2"
