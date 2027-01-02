function rnm -d "Rename files in bulk using $EDITOR"
    # -n/--dry-run: don't rename anything, only print the expected result
    # -h/--help: show this help and exit
    argparse 'n/dry-run' 'h/help' -- $argv

    if set -fq _flag_help
        __fish_funchelp (status function)
        return
    end

    set -f rnm_file (mktemp)
    set -f file_error 0

    for file in $argv
        if [ ! -f "$file" -a ! -d "$file" ]
            echo "No file $file."
            set file_error 1
        else
            echo "$file" >> "$rnm_file"
        end
    end

    if [ $file_error -eq 0 ]
        $EDITOR "$rnm_file"

        if [ ! (wc -l "$rnm_file" | cut -f1 -d\ ) -eq (count $argv) ]
            echo "Number of file names changed."
            rm $rnm_file
            return 1
        end

        set -l line_num 1
        while read -l new_fname
            set -l fname "$argv[$line_num]"
            set line_num (math $line_num + 1)

            if set -fq _flag_dry_run
                echo "$fname --> $new_fname"
            else if [ "$fname" = "$new_fname" ]
                :
            else if [ -f "$new_fname" ]
                echo "File \"$new_fname\" already exists. Skipping..."
            else
                mv -vn -- "$fname" "$new_fname"
            end

        end < $rnm_file
    end

    rm $rnm_file
    return $file_error
end
