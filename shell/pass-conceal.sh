# pass-conceal: keep pass's clipboard copies out of macOS clipboard history.
#
# Source it from ~/.zshrc or ~/.bashrc:
#   source /opt/homebrew/share/pass-conceal/pass-conceal.sh
#
# It defines a pass() function that runs pass with the concealing pbcopy first
# on PATH. Subcommands listed in PASS_CONCEAL_VISIBLE use the normal pbcopy,
# so what they copy stays in clipboard history (e.g. usernames via an extension):
#   PASS_CONCEAL_VISIBLE=(meta)
#
# PASS_CONCEAL_DIR: folder holding the concealing pbcopy. Found automatically
# for `make install` layouts; set it before sourcing to override.

if [ -z "${PASS_CONCEAL_DIR-}" ]; then
	if [ -n "${ZSH_VERSION-}" ]; then
		eval '_pass_conceal_here=${${(%):-%x}:A:h}'
	else
		_pass_conceal_here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
	fi
	# <prefix>/share/pass-conceal/pass-conceal.sh -> <prefix>/libexec/pass-conceal
	PASS_CONCEAL_DIR=$(cd "$_pass_conceal_here/../../libexec/pass-conceal" 2>/dev/null && pwd -P)
	unset _pass_conceal_here
fi

if [ ! -x "${PASS_CONCEAL_DIR-}/pbcopy" ]; then
	echo "pass-conceal: no pbcopy in '${PASS_CONCEAL_DIR-}', copies are NOT concealed" >&2
fi

unalias pass 2>/dev/null

pass() {
	local visible
	for visible in ${PASS_CONCEAL_VISIBLE[@]+"${PASS_CONCEAL_VISIBLE[@]}"}; do
		if [ "${1-}" = "$visible" ]; then
			command pass "$@"
			return
		fi
	done
	PATH="$PASS_CONCEAL_DIR:$PATH" command pass "$@"
}
