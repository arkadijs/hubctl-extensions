#!./bats/bin/bats

setup() {
    load 'helpers/bats-support/load'
    load 'helpers/bats-assert/load'
    DIR="$( cd "$( dirname "$BATS_TEST_FILENAME" )" >/dev/null 2>&1 && pwd )"
}

@test "dns/new-name: prints a local stack name without calling any service" {
    run "$DIR/../dns/new-name"
    assert_success
    assert_output --regexp '^stack-[0-9a-f]{6}$'
}

@test "dns/new-name: names differ between calls" {
    a="$("$DIR/../dns/new-name")"
    b="$("$DIR/../dns/new-name")"
    [ "$a" != "$b" ]
}
