function passgen -d "Generate a password and insert it into the password store"
    # -d/--diceware: use diceware for generating a password
    # -r/--randstring: use randstring function for generating a password
    # -h/--help: show this help and exit
    argparse -n passgen -x 'diceware,randstring' 'd/diceware' 'r/randstring' 'h/help' -- $argv

    if set -fq _flag_help
        __fish_funchelp (status function)
        return
    end

    if [ -z "$argv" ]
        echo "Specify a password file name." >&2
        return 1
    end

    if set -fq _flag_randstring
        set -f pass_in (randstring)
    else if set -fq _flag_diceware
        set -f pass_in (diceware -d" " -w de) || return 1
    else
        echo "Please specify either --diceware or --randstring." >&2
        return 1
    end

    set -f counter 2
    echo "$(set_color -o)Enter line 1$(set_color normal): **************"
    while true
        read -P "$(set_color -o)Enter line $counter$(set_color normal): " input
        test -z "$input" && break
        set -a pass_in $input
        set counter (math $counter + 1)
    end
    printf "%s\n" $pass_in | pass insert -m $argv
end
