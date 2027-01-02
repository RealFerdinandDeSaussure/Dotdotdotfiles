function arch-pkg-clean -d "Remove all but the most recent packages from the Arch package cache"
    # -d/--directory: path to a directory containing pacman packages to monitor, can be specified more than once; by default all directories in /var/cache/pacman will be checked
    # -i/--interactive: prompt before deleting
    # -k/--keep: number of most recent packages to retain, must be an integer
    # -o/--orphans: how to process cached files for packages not installed on the system; 0: delete all, 1: only keep most recent cache file (default), 2: skip processing orphaned files, 3: handle the same as all other cache files
    # -v/--verbose: print all remove operations
    # -h/--help: show this help and e
    argparse -n arch-pkg-clean 'd/directory=*' i/interactive 'k/keep=!_validate_int --min 1' 'o/orphans=!_validate_int --min 0 --max 3' 'v/verbose' 'h/help' -- $argv

    if set -fq _flag_help
        __fish_funchelp (status function)
        return
    end

    set -fq _flag_keep || set -f _flag_keep 3
    set -fq _flag_directory || set -f _flag_directory /var/cache/pacman/*
    set -fq _flag_orphans || set _flag_orphans 1
    test "$_flag_orphans" -lt 2 && set -f inst_pkgs (pacman -Qq)

    for d in $_flag_directory
        test -d $d || continue
        set -l cache_files (string split -r -m3 -f1 -- "-" $d/*.pkg* | sort -u)
        set -l orphan_files

        # if orphan mode is < 3, process orphaned cache files separately
        if [ "$_flag_orphans" -lt 3 ]
            set -fq _flag_verbose && set_color -o; echo "Scanning for orphaned cache files in $d..." >&2; set_color normal
            for f in $cache_files
                contains (path basename $f) $inst_pkgs && continue  # skips files installed on the system
                set -a orphan_files $f  # for _flag_orphans=2 this is all that is needed, so:
                test $_flag_orphans -eq 2 && continue
                # for _flag_orphans=1, keep the most recent orphan
                set -l versions (string match -gr '('(string escape --style=regex $f)'(?:-[^\-]+){3}.pkg)' $f-* | sort -uV)
                test $_flag_orphans -eq 1 && set -e versions[-1]
                # continue if at this point no delete candidates are left, continue the loop
                test (count $versions) -eq 0 && continue

                # finally, delete the candidates
                sudo rm $_flag_interactive $_flag_verbose $versions* || return 1
            end
        end

        set -fq _flag_verbose && set_color -o; echo "Scanning for non-orphaned cache files in $d..." >&2; set_color normal
        for f in $cache_files
            # if $f is in $orphan_files, the package is an orphan and has already
            # been processed in the previous loop
            
            contains $f $orphan_files && continue
            set -l versions (string match -gr '('(string escape --style=regex $f)'(?:-[^\-]+){3}.pkg)' $f-* | sort -uV)
            set -l pkg_num (count $versions)
            set -fq _flag_verbose && echo "$(path basename $f) has $pkg_num local package files." >&2
            test "$pkg_num" -le $_flag_keep && continue

            set -e versions[-$_flag_keep..]
            sudo rm $_flag_interactive $_flag_verbose $versions* || return 1
        end
    end
end
