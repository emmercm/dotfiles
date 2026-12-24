__aws_completions() {
    # NOTE: `autoload -Uz compinit && compinit` will need to happen before sourcing any of these!

    if command -v aws &> /dev/null && command -v aws_completer &> /dev/null; then
        aws() {
            unset -f aws
            # https://docs.aws.amazon.com/cli/v1/userguide/cli-configure-completion.html#cli-command-completion-linux
            complete -C "$(command -v aws_completer)" aws
            aws "$@"
        }
    fi
}
__aws_completions


__aws_lazy_install() {
    if ! command -v aws &> /dev/null && command -v brew &> /dev/null; then
        aws() {
            brew install --yes awscli
            unset -f aws
            aws "$@"
        }
    fi

    if ! command -v awslocal &> /dev/null && command -v pipx &> /dev/null; then
        awslocal() {
            pipx install awscli-local
            unset -f awslocal
            awslocal "$@"
        }
    fi
}
__aws_lazy_install
