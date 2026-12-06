#!./bats/bin/bats

# check-tools must accept mikefarah/yq v4 and reject the other `yq` (Python jq-wrapper, v3.x)
# that Debian/Ubuntu and `pip install yq` provide. Fake tools keep the test hermetic.
# Real mikefarah output looks like: yq (https://<code host>/mikefarah/yq/) version v4.44.3

setup() {
    load 'helpers/bats-support/load'
    load 'helpers/bats-assert/load'

    DIR="$( cd "$( dirname "$BATS_TEST_FILENAME" )" >/dev/null 2>&1 && pwd )"
    FAKEBIN="$BATS_TEST_TMPDIR/bin"
    mkdir -p "$FAKEBIN"
    printf '#!/bin/sh\necho "kubectl version"\n' > "$FAKEBIN/kubectl"
    chmod +x "$FAKEBIN/kubectl"
    ln -sf "$(command -v jq)" "$FAKEBIN/jq"
    PATH="$FAKEBIN:$PATH"
}

fake_yq() {
    printf '#!/bin/sh\necho "%s"\n' "$1" > "$FAKEBIN/yq"
    chmod +x "$FAKEBIN/yq"
}

@test "check-tools: mikefarah yq v4 is accepted" {
    fake_yq "yq (https://example.org/mikefarah/yq/) version v4.44.3"
    run "$DIR/../check-tools" --omit-optional
    assert_success
    refute_output --partial "yq"
    refute_output --partial "YQ"
}

@test "check-tools: Python jq-wrapper yq 3.x is rejected with a clear message" {
    fake_yq "yq 3.1.0"
    run "$DIR/../check-tools" --omit-optional
    assert_failure
    assert_output --partial "mikefarah/yq v4"
    assert_output --partial "Python jq-wrapper"
}

@test "check-tools: mikefarah yq v3 is rejected" {
    fake_yq "yq (https://example.org/mikefarah/yq/) version 3.4.1"
    run "$DIR/../check-tools" --omit-optional
    assert_failure
    assert_output --partial "v4 is required"
}

@test "check-tools: old mikefarah yq v4 only gets an update hint" {
    fake_yq "yq (https://example.org/mikefarah/yq/) version v4.9.8"
    run "$DIR/../check-tools" --omit-optional
    assert_success
    assert_output --partial "recommend to update YQ"
}
