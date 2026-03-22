#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

hash readlink
hash sed
hash xargs

indentlevel=0
kill=0

print_proc() {
	local procpid=$1
	local ppid
	if ppid=$(sed -rn 's/PPid:\s([0-9]+)$/\1/p' "$procpid"/status) && test "$ppid" -gt 0; then
		print_proc "/proc/$ppid"
		: $((indentlevel+=2))
		printf "%*s↳ " "$indentlevel" ""
	fi
	printf "${procpid##*/} "
	xargs -r0 echo < "$procpid"/cmdline || true
}

for arg in "$@"; do
	case $arg in
		--kill=*)
			kill=${arg#*=}
			continue
			;;
		--kill)
			kill=15
			continue
			;;
		--*)
			echo "Usage: mounthogs [--kill[=SIGNAL]] /mnt/mountpoint"
			exit
			;;
	esac
	prefix=$(readlink -f "$arg")
	for procpid in /proc/*; do
		prevpid=
		for fd in "$procpid"/fd/*; do
			if path=$(readlink "$fd"); then
				case $path in
					"$prefix"*)
						if test "$procpid" != "$prevpid"; then
							indentlevel=0
							print_proc "$procpid"
							prevpid=$procpid
						fi
						printf "%*s ↳ " "$indentlevel" ""
						printf "%s\n" "$path"
						;;
				esac
			fi
		done
		if test "$kill" != 0 && test "$prevpid" != ""; then
			kill -"$kill" "${prevpid##*/}"
		fi
	done
done
