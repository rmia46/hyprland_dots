function tgpt --description "Query tgpt with rendered Markdown output via glow"
    if test (count $argv) -eq 0
        # If run without arguments, enter interactive chat mode natively
        command tgpt
    else
        # When given a prompt or arguments, stream whole response through glow
        command tgpt -w $argv | glow -s dark -
    end
end
