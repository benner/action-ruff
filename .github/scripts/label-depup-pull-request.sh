#!/usr/bin/env bash
set -euo pipefail

MAJOR_UPDATE_MARKER='<!-- depup-major-update -->'

if [[ -z "${CURRENT_VERSION:-}" || -z "${LATEST_VERSION:-}" ]]; then
    exit 0
fi

if [[ "${CURRENT_VERSION}" == "${LATEST_VERSION}" ]]; then
    exit 0
fi

IFS=. read -r current_major current_minor _ <<<"${CURRENT_VERSION}"
IFS=. read -r latest_major latest_minor _ <<<"${LATEST_VERSION}"

if [[ "${current_major}" != "${latest_major}" ]]; then
    already_asked=$(
        gh pr view "${PULL_REQUEST_BRANCH}" --json comments \
            --jq "[.comments[].body | select(contains(\"${MAJOR_UPDATE_MARKER}\"))] | length"
    )
    if [[ "${already_asked}" != "0" ]]; then
        exit 0
    fi
    gh pr edit "${PULL_REQUEST_BRANCH}" --remove-label 'bump:patch,bump:minor'
    gh pr comment "${PULL_REQUEST_BRANCH}" --body "${MAJOR_UPDATE_MARKER}
This is a major update (${CURRENT_VERSION} → ${LATEST_VERSION}), so no \`bump:*\` label was added.
Review the upstream changes and add \`bump:major\`, \`bump:minor\` or \`bump:patch\` by hand before merging."
elif [[ "${current_minor}" != "${latest_minor}" ]]; then
    gh pr edit "${PULL_REQUEST_BRANCH}" --add-label 'bump:minor' --remove-label 'bump:patch'
else
    gh pr edit "${PULL_REQUEST_BRANCH}" --add-label 'bump:patch' --remove-label 'bump:minor'
fi
