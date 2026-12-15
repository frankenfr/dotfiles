function myfuncs --description 'List my custom fish functions with descriptions'
    for f in $__fish_config_dir/functions/*.fish
        set -l name (string replace -r '.*/(.*)\.fish$' '$1' $f)
        set -l desc (string match -rg -- '--description\s+[\'"]([^\'"]*)[\'"]' < $f | head -n 1)
        printf '%-24s %s\n' $name $desc
    end
end

