class Oby < Formula
  desc "Live, per-agent activity feed for Claude Code"
  homepage "https://github.com/brcourt/oby"
  url "https://github.com/brcourt/oby/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "6e75ac100841ef4461b7a7f118805f5f4a2134cbfabc7396e4492135609780a8"
  license "MIT"
  head "https://github.com/brcourt/oby.git", branch: "main"

  depends_on "rust" => :build

  def install
    # Build all three binaries from the workspace and stage them into the
    # Homebrew prefix. The `oby` binary is the wrapper-daemon; oby-hook is
    # invoked by Claude Code via ~/.claude/settings.json; oby-tee is spawned
    # inside the rewritten Bash command line at runtime.
    system "cargo", "install", "--no-track", "--locked", "--root", prefix, "--path", "crates/oby"
    system "cargo", "install", "--no-track", "--locked", "--root", prefix, "--path", "crates/oby-hook"
    system "cargo", "install", "--no-track", "--locked", "--root", prefix, "--path", "crates/oby-tee"
  end

  def caveats
    <<~EOS
      Next steps:
        1. Tell Claude Code about the hook:
             oby install
           This writes Pre/Post/Failure tool-use hooks (Bash, Read) and a
           SubagentStop entry to ~/.claude/settings.json.
        2. Launch claude inside the wrapper:
             oby claude
           Press Ctrl-G to toggle between claude and the activity feed.

      Plain `claude` (no wrapper) still works — oby-hook env-gates itself
      and no-ops outside a wrapped session.
    EOS
  end

  test do
    # `--version` exercises each binary's clap setup without touching any
    # external resources (no socket, no PATH lookups). oby-hook in v0.1.0
    # doesn't implement --version (it's a hand-rolled binary that reads
    # JSON from stdin and never had a CLI parser); the install_receipt
    # check below confirms it's at least present and executable.
    assert_match version.to_s, shell_output("#{bin}/oby --version")
    assert_match version.to_s, shell_output("#{bin}/oby-tee --version")
    assert_predicate bin/"oby-hook", :exist?
    assert_predicate bin/"oby-hook", :executable?
  end
end
