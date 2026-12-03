function toggle_aerospace_padding --description "Toggle AeroSpace outer.top padding between 20 and 50"
    set config_file ~/.aerospace.toml
    
    # Get current padding value more precisely
    set current_padding (grep "^outer\.top" $config_file | grep -o "[0-9]\+")
    
    echo "Current outer.top padding: $current_padding"
    
    if test "$current_padding" = "20"
        # Change to 50
        sed -i.bak 's/^outer\.top.*$/outer.top =        50/' $config_file
        or return 1
        echo "Switched outer.top padding to 50"
    else
        # Change to 20 (default for any other value)
        sed -i.bak 's/^outer\.top.*$/outer.top =        20/' $config_file
        or return 1
        echo "Switched outer.top padding to 20"
    end
    
    command rm -f "$config_file.bak"
    # Reload AeroSpace config to apply changes
    aerospace reload-config
    echo "AeroSpace config reloaded"
end
