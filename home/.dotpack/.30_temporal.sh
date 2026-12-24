##### https://docs.temporal.io/tctl-v1/

# Reset back to non-beta functionality
#if command -v tctl &> /dev/null; then
#    tctl config set version current
#fi

if [[ -d "${HOME}/.temporalio/bin" ]]; then
    export PATH="${PATH}:${HOME}/.temporalio/bin"
fi


__temporal_completions() {
    # NOTE: `autoload -Uz compinit && compinit` will need to happen before sourcing any of these!

    if command -v tctl &> /dev/null; then
        tctl() {
            unset -f tctl
            # shellcheck disable=SC1090
            source <(tctl completion "$(basename "${SHELL}")")
            tctl "$@"
        }
    fi

    if command -v temporal &> /dev/null; then
        temporal() {
            unset -f temporal
            # shellcheck disable=SC1090
            source <(temporal completion "$(basename "${SHELL}")")
            temporal "$@"
        }
    fi
}
__temporal_completions


__temporal_lazy_install() {
    if ! command -v tctl &> /dev/null && command -v brew &> /dev/null; then
        tctl() {
            brew install --yes tctl
            unset -f tctl
            tctl "$@"
        }
    fi

    if ! command -v temporal &> /dev/null && command -v brew &> /dev/null; then
        temporal() {
            brew install --yes temporal
            unset -f temporal
            temporal "$@"
        }
    fi
}
__temporal_lazy_install


__tctl_funcs() {
    __tctl_rows_to_table() {
        local columns=$1
        local column_count
        column_count=$(echo "${columns}" | tr '|' '\n' | wc -l | awk '{print $1}')

        tctl_output=$(cat)
        # v2.0.0-beta massaging: keys with two leading spaces, and values that span multiple lines (requires gsed)
        tctl_output=$(echo "${tctl_output}" | sed 's/^\s\s//m' | sed -e ':a' -e 'N' -e '$!ba' -e 's/ *\n  */ /g')
        # Only the keys we care about
        local tctl_output_filtered
        tctl_output_filtered=$(echo "${tctl_output}" | grep -E "^([a-zA-Z]+\.)?(${columns}):?\s")
        if [[ "${tctl_output_filtered}" ==  "" ]]; then
            echo "${tctl_output}"
            return 1
        fi
        tctl_output=${tctl_output_filtered}

        local temp_sep=';'
        local column_headers
        column_headers=$(echo "${tctl_output}" | head "-${column_count}" | awk '{print $1}')
        {
            echo "${column_headers}"
            echo "${tctl_output}" | sed 's/^[^ ]*\s*//g' | sed 's/ *$//g'
        } | awk "{printf(\"%s%s\", \$0,NR%${column_count} ? \"${temp_sep}\" : \"\n\")}" | column -t -s "${temp_sep}" | awk 'NR<2{print $0;next}{print $0 | "sort"}' 
    }

    __tctl_json_to_table() {
        local columns=$1

        tctl_output=$(cat)
        if ! echo "${tctl_output}" | jq &> /dev/null; then
            echo "${tctl_output}"
            return 1
        fi

        local default_value=' // "-"'
        echo "${tctl_output}" | jq --raw-output "[[$(echo "\"${columns}\"" | sed 's/|/", "/g')]], [.[] | [$(echo ".${columns}${default_value}" | sed "s@|@${default_value}, .@g")]] | .[] | @tsv" | column -t -s $'\t'
    }

    # List all Temporal clusters, outputting in a table format
    # @param {...string} $@ Additional flags to pass tctl
    tcluster() {
        tctl  "$@" admin cluster list | __tctl_json_to_table "cluster_name|cluster_id|cluster_address|version_info.current.version|is_connection_enabled|is_global_namespace_enabled"
    }
    alias tcl=tcluster

    # List all namespaces in a Temporal cluster, outputting in a table format
    # @param {...string} $@ Additional flags to pass tctl
    tnamespace() {
        tctl "$@" namespace list | __tctl_rows_to_table "Name|Id|.*Retention.*|ActiveClusterName|Clusters|IsGlobalNamespace|FailoverVersion"
    }
    alias tns=tnamespace
}
__tctl_funcs
