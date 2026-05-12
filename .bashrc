stty -ixon

_osc133_start() {
    printf "\033]133;A\007"
}

# Add to the existing PROMPT_COMMAND array/string
if [[ -z "$PROMPT_COMMAND" ]]; then
    PROMPT_COMMAND="_osc133_start"
else
    # This appends it so Starship still runs its logic
    PROMPT_COMMAND="$PROMPT_COMMAND;_osc133_start"
fi

eval "$(zoxide init bash)"
