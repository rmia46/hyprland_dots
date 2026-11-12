function tgptm --description "Interactive tgpt session with glow markdown rendering"
    if test (count $argv) -gt 0
        command tgpt -w $argv | glow -s dark -
    else
        ~/.local/bin/tgptm
    end
end
