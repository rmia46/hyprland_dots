function fish_greeting
    echo -ne '\x1b[38;5;16m'  # Set colour to primary
    echo '                __        __  _               '
    echo '   __________  / /_____ _/ /_(_)___  ____     '
    echo '  / ___/ ___/ / __/ __ `/ __/ / __ \/ __ \    '
    echo ' / /  (__  ) / /_/ /_/ / /_/ / /_/ / / / /    '
    echo '/_/  /____/  \__/\__,_/\__/_/\____/_/ /_/     '
    set_color normal
    command -v fastfetch &> /dev/null && fastfetch --key-padding-left 5
end
