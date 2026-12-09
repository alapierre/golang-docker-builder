#!/bin/sh
set -eu

nfpm --version
goreleaser --version
govulncheck -version

cd "$(mktemp -d)"
go mod init example.com/builder-smoke
cat > builder_test.go <<'EOF'
//go:build race

package builder

import "testing"

func TestBuilderRace(t *testing.T) {}
EOF

mkdir -p test-results
gotestsum --format pkgname --junitfile test-results/unit-tests.xml -- -race -coverprofile=coverage.out ./...
grep -q 'name="TestBuilderRace"' test-results/unit-tests.xml
test -s coverage.out
