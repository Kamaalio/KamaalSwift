set export

WORKSPACE := "KamaalSwift.xcworkspace"
EXAMPLE_SCHEME := "Example"

test:
    #!/bin/zsh

    swift --version
    swift test --enable-code-coverage

export-code-coverage:
    #!/bin/zsh

    binaries=(.build/debug/*.xctest/Contents/MacOS/*(N.))
    if (( ! ${#binaries} )); then
        echo "No test bundles found. Run just test first." >&2
        exit 1
    fi
    objects=()
    for binary in "${binaries[@]:1}"; do
        objects+=(-object "$binary")
    done
    xcrun llvm-cov export -format=lcov "$binaries[1]" "${objects[@]}" -instr-profile .build/debug/codecov/default.profdata > coverage.lcov

xcode-test: (xcode "-sdk" (env_var("SDK")) "build" "test")

build-example: (xcode "build")

[private]
[positional-arguments]
xcode +args:
    #!/bin/zsh
    set -o pipefail
    export GEM_HOME="$PWD/.build/gems"
    export PATH="$PWD/.build/bin:$PATH"
    xcodebuild -configuration Debug -workspace "$WORKSPACE" -scheme "$EXAMPLE_SCHEME" -destination "$DESTINATION" "$@" | xcpretty

format:
    swiftformat .

lint:
    swiftlint lint

bootstrap: install_system_dependencies install_node_modules

[private]
install_system_dependencies:
    brew bundle install
    npm install -g "$(node -p 'require("./package.json").packageManager')"
    gem install xcpretty --version 0.4.1 --no-document --install-dir "$PWD/.build/gems" --bindir "$PWD/.build/bin"

[private]
install_node_modules:
    pnpm install --frozen-lockfile
