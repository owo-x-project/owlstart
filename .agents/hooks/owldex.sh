#!/bin/sh
# agy のフックから owldex を呼び、入出力を agy の形に直す。
# 使い方: owldex.sh session-start | post-edit （フックの入力を標準入力で受け取る）
cd "$(dirname "$0")/../.." || exit 1
input=$(cat)

case "$1" in
session-start)
	# owldex の案内を、会話の始めに入れる。
	printf '{"hook_event_name":"SessionStart","source":"startup"}' |
		mise exec -- owldex hook session-start |
		mise exec -- jq '{injectSteps: [{systemMessage: {systemMessage: .hookSpecificOutput.additionalContext}}]}'
	;;
post-edit)
	# docs/ を編集したときだけ検査し、問題があれば編集の結果に足して返す。
	path=$(printf '%s' "$input" | mise exec -- jq -r '.toolCall.args.Path // empty')
	case "$path" in
	docs/* | "$PWD"/docs/*) ;;
	*) echo '{}'; exit 0 ;;
	esac
	if found=$(mise exec -- owldex check 2>&1) && [ -z "$found" ]; then
		echo '{}'
	else
		printf '%s' "$input" | mise exec -- jq --arg found "$found" \
			'{overwriteResult: ((.result // "") + "\n\nowldex check の結果:\n" + $found)}'
	fi
	;;
esac
