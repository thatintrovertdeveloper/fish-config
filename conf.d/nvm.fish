# nvm.fish is vendored in functions/ without its upstream conf.d defaults.
set --query XDG_DATA_HOME || set --local XDG_DATA_HOME "$HOME/.local/share"
set --query nvm_data || set --global nvm_data "$XDG_DATA_HOME/nvm"
set --query nvm_mirror || set --global nvm_mirror "https://nodejs.org/dist"
