function chksum -d "Check a file against a hash provided on the command line"
    # -s/--hash: type of hash, this must match an executable named ${hash}sum in $PATH (default: sha256)
    # -h/--help: show this help and exit
    argparse -n 'chksum' 'h/hash=' 'h/help' -- $argv || return

    if set -fq _flag_help
        __fish_funchelp (status function)
        return
    end


    if [ ! (count $argv) -eq 2  -o ! -f "$argv[-1]" ]
        echo "syntax: chksum [-h HASH_TYPE] CHECKSUM FILE"
        return
    end

    test -z "$_flag_hash" && set -f _flag_hash sha256
    set -f hash_exc {$_flag_hash}sum
    if not command -q "$hash_exc"
        echo "No program $hash_exc found in \$PATH." >/dev/stderr
        return 1
    end

    set -f filehash ($_flag_hash[1]sum "$argv[-1]" | awk '{print $1}') || return

    if [ (string lower "$filehash") = (string lower "$argv[-2]") ]
        echo "OK: Checksum matches." > /dev/stderr
        return 0
    else
        echo "FAIL: Checksum does not match." > /dev/stderr
        return 1
    end
end
