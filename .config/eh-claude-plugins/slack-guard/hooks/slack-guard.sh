#!/usr/bin/env bash

# The Slack connector authenticates as the user, so it can read every channel
# and DM they can see and post anywhere under their name. Permission rules match
# tool names only, so the channel restriction has to live here.

allowed_channel="C0B8AU2G961"

input=$(cat)
tool=$(jq -r '.tool_name // empty' <<<"$input")

deny() {
	jq -n --arg reason "Blocked by slack-guard: $1" '{
		hookSpecificOutput: {
			hookEventName: "PreToolUse",
			permissionDecision: "deny",
			permissionDecisionReason: $reason
		}
	}'
	exit 0
}

[[ "$tool" =~ __(authenticate|complete_authentication)$ ]] && exit 0

[[ "$tool" =~ __(slack_)?(send|post)_message$ ]] ||
	deny "$tool is not allowed. The only permitted Slack action is sending a message to #baker-pr ($allowed_channel)."

# Every argument whose key mentions "channel" must be the allowed id, and at
# least one must exist, so a DM-by-user-id call can't slip through.
channels=$(jq -r '[.tool_input | to_entries[] | select(.key | test("channel"; "i")) | .value | tostring] | unique | join(",")' <<<"$input")

[[ "$channels" == "$allowed_channel" ]] ||
	deny "messages may only go to #baker-pr ($allowed_channel); got channel '${channels:-none}'."
