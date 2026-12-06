#!./bats/bin/bats
# Copyright (c) 2026 EPAM Systems, Inc.
#
# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at http://mozilla.org/MPL/2.0/.

setup() {
    load 'helpers/bats-support/load'
    load 'helpers/bats-assert/load'
    CURRDIR="$( cd "$( dirname "$BATS_TEST_FILENAME" )" >/dev/null 2>&1 && pwd )"
    PATH="$CURRDIR/..:$CURRDIR/../bin:$PATH"
    export PATH
    # a stray SaaS token must not switch hubctl-ls into the removed `hubctl api` mode
    export HUB_TOKEN=stale
    mkdir -p "$BATS_RUN_TMPDIR/bin"
    printf '#!/bin/sh\nexit 0\n' > "$BATS_RUN_TMPDIR/bin/kubectl"
    chmod +x "$BATS_RUN_TMPDIR/bin/kubectl"
    PATH="$BATS_RUN_TMPDIR/bin:$PATH"
}

@test "hubctl-ls lists local platform configurations and ignores HUB_TOKEN" {
    cd "$BATS_RUN_TMPDIR"
    run hubctl-ls
    assert_success
    assert_line --partial "List of platform configurations"
    refute_output --partial "api instance"
}
