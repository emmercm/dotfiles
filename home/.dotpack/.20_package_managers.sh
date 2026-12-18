__mise() {
    # https://mise.jdx.dev/cli/completion.html
    if command -v mise &> /dev/null; then
        mise() {
            unset -f mise
            source <(mise completion "$(basename "${SHELL}")")
            mise "$@"
        }
    fi

    # https://mise.jdx.dev/installing-mise.html
    if ! command -v mise &> /dev/null; then
        mise() {
            curl -fsSL https://mise.run | sh
            unset -f mise
            mise "$@"
        }
    fi
}
__mise
