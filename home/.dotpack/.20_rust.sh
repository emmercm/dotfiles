__rust_setup() {
    if [[ -d "$HOME/.cargo" ]]; then
        source "$HOME/.cargo/env"
    fi
}

__rustup_lazy_install() {
    if ! command -v cargo &> /dev/null; then
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
        unset -f cargo
        cargo "$@"
    fi
}
__rustup_lazy_install
