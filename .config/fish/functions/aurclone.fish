function aurclone -d "Git-clone a package from the AUR"
    # -d/--directory: clone the package to this path, by default this will be a directory with the package name in the current working directory
    # -h/--help: show this help and exit
    argparse -n aurclone 'd/directory=' 'h/help' -- $argv

    if set -fq _flag_help
        __fish_funchelp (status function)
        return
    end

    test (count $argv) -eq 1 || return 1
    set -f pkg $argv[1]

    if [ -z "$(git ls-remote "https://aur.archlinux.org/$pkg.git")" ]
        echo "Package $pkg not found in AUR." >&2
        return 1
    end

    if set -fq _flag_directory
        git clone "https://aur.archlinux.org/$pkg.git" $_flag_directory || return 1
    else
        git clone "https://aur.archlinux.org/$pkg.git" || return 1
    end
end
