#!/usr/bin/env bash
set -u
hook="$(dirname "$0")/slack-guard.sh"
fail=0

check() {
	local want=$1 json=$2 out got
	out=$(bash "$hook" <<<"$json")
	[[ "$out" == *'"deny"'* ]] && got=deny || got=allow
	if [[ "$got" != "$want" ]]; then
		echo "FAIL want=$want got=$got: $json"
		fail=1
	fi
}

check allow '{"tool_name":"mcp__claude_ai_Slack__authenticate","tool_input":{}}'
check allow '{"tool_name":"mcp__claude_ai_Slack__slack_send_message","tool_input":{"channel_id":"C0B8AU2G961","message":"hi"}}'
check allow '{"tool_name":"mcp__claude_ai_Slack__post_message","tool_input":{"channel":"C0B8AU2G961","text":"hi","thread_ts":"1.2"}}'
check deny '{"tool_name":"mcp__claude_ai_Slack__slack_send_message","tool_input":{"channel_id":"C999","message":"hi"}}'
check deny '{"tool_name":"mcp__claude_ai_Slack__slack_send_message","tool_input":{"user_id":"U123","message":"hi"}}'
check deny '{"tool_name":"mcp__claude_ai_Slack__slack_send_message","tool_input":{"channel_id":"C0B8AU2G961","channel":"C999"}}'
check deny '{"tool_name":"mcp__claude_ai_Slack__slack_send_message_draft","tool_input":{"channel_id":"C0B8AU2G961"}}'
check deny '{"tool_name":"mcp__claude_ai_Slack__slack_read_channel","tool_input":{"channel_id":"C0B8AU2G961"}}'
check deny '{"tool_name":"mcp__claude_ai_Slack__slack_search_public","tool_input":{"query":"x"}}'

((fail)) || echo "all passed"
exit $fail
